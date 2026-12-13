<?php
namespace App\Services;

use App\Core\BusinessRuleException;
use App\Core\Database as DB;

/**
 * Google Cloud Translation (Basic, v2). The API key stays on the server. Requests are capped per visitor and per day
 * so the site cannot run up an unexpected bill.
 */
class TranslationService
{
    public const LANGUAGES = ['en' => 'English', 'ar' => 'Arabic', 'ur' => 'Urdu', 'hi' => 'Hindi', 'es' => 'Spanish', 'fr' => 'French'];
    public const MAX_CHARS = 2000;

    public static function configured(): bool
    {
        return trim((string) config('app.translate_key')) !== '';
    }

    /** @return array{text: string, detected: ?string} */
    public static function translate(string $text, string $source, string $target, string $ip): array
    {
        if (!self::configured()) {
            throw new BusinessRuleException(__('The translator is not set up yet. Please try again later.'));
        }
        $text = trim($text);
        $len = mb_strlen($text);
        if ($len === 0) {
            throw new BusinessRuleException(__('Type or paste some text to translate.'));
        }
        if ($len > self::MAX_CHARS) {
            throw new BusinessRuleException(__('Translate up to :n characters at a time.', ['n' => num(self::MAX_CHARS)]));
        }
        if (!isset(self::LANGUAGES[$target]) || ($source !== 'auto' && !isset(self::LANGUAGES[$source]))) {
            throw new BusinessRuleException(__('Choose languages from the list.'));
        }
        if ($source === $target) {
            throw new BusinessRuleException(__('Choose two different languages.'));
        }

        $dayAgo = date('Y-m-d H:i:s', time() - 86400);
        $tenMin = date('Y-m-d H:i:s', time() - 600);
        $recent = (int) DB::value('SELECT COUNT(*) FROM translation_usage WHERE ip_address=? AND created_at>?', [$ip, $tenMin]);
        $mine = (int) DB::value('SELECT COALESCE(SUM(characters),0) FROM translation_usage WHERE ip_address=? AND created_at>?', [$ip, $dayAgo]);
        $all = (int) DB::value('SELECT COALESCE(SUM(characters),0) FROM translation_usage WHERE created_at>?', [$dayAgo]);
        if ($recent >= 20 || $mine + $len > (int) config('app.translate_ip_daily')) {
            throw new BusinessRuleException(__('You have reached the translation limit for now. Please try again later.'));
        }
        if ($all + $len > (int) config('app.translate_daily')) {
            throw new BusinessRuleException(__('The translator has reached its daily limit. Please try again tomorrow.'));
        }

        $body = ['q' => $text, 'target' => $target, 'format' => 'text'];
        if ($source !== 'auto') {
            $body['source'] = $source;
        }
        $ch = curl_init('https://translation.googleapis.com/language/translate/v2?key=' . rawurlencode((string) config('app.translate_key')));
        curl_setopt_array($ch, [
            CURLOPT_POST => true, CURLOPT_POSTFIELDS => json_encode($body), CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 15,
            CURLOPT_HTTPHEADER => ['Content-Type: application/json; charset=utf-8'],
        ]);
        $raw = curl_exec($ch);
        $status = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $err = curl_error($ch);
        curl_close($ch);
        $data = is_string($raw) ? json_decode($raw, true) : null;
        if ($status !== 200 || !isset($data['data']['translations'][0]['translatedText'])) {
            error_log(sprintf('[%s] Translation API failed: HTTP %d %s %s', date('c'), $status, $err, is_string($raw) ? substr($raw, 0, 300) : ''));
            throw new BusinessRuleException(__('The translation service did not respond. Please try again in a moment.'));
        }
        DB::insert('translation_usage', ['ip_address' => $ip, 'characters' => $len, 'created_at' => date('Y-m-d H:i:s')]);
        $t = $data['data']['translations'][0];
        return ['text' => $t['translatedText'], 'detected' => $t['detectedSourceLanguage'] ?? null];
    }
}

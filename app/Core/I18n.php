<?php
namespace App\Core;

/**
 * Languages, translations and regional formats. Catalogs in resources/lang map the English text to the translation,
 * so untranslated text simply shows in English.
 */
class I18n
{
    private static ?string $locale = null;
    private static array $catalogs = [];
    private static string $routePath = '/';

    public static function locales(): array
    {
        return config('locales')['locales'];
    }

    public static function default(): string
    {
        return config('locales')['default'];
    }

    public static function set(string $code): void
    {
        if (isset(self::locales()[$code])) {
            self::$locale = $code;
        }
    }

    public static function locale(): string
    {
        return self::$locale ?? self::default();
    }

    public static function info(?string $code = null): array
    {
        return self::locales()[$code ?? self::locale()];
    }

    public static function isRtl(): bool
    {
        return self::info()['dir'] === 'rtl';
    }

    public static function valid(?string $code): bool
    {
        return $code !== null && isset(self::locales()[$code]);
    }

    /** Splits a language prefix off a public path: '/ar/blog' gives ['ar', '/blog']. */
    public static function split(string $path): array
    {
        $first = strtolower(explode('/', ltrim($path, '/'), 2)[0]);
        foreach (self::locales() as $code => $l) {
            if ($l['prefix'] !== '' && $first === $l['prefix']) {
                $rest = substr(ltrim($path, '/'), strlen($first));
                return [$code, '/' . ltrim($rest, '/')];
            }
        }
        return [null, $path];
    }

    public static function setRoutePath(string $p): void
    {
        self::$routePath = $p;
    }

    /** The path the router matched, without any language prefix. */
    public static function routePath(): string
    {
        return self::$routePath;
    }

    public static function translate(string $text, array $params = []): string
    {
        $out = self::catalog(self::locale())[$text] ?? $text;
        if ($params) {
            $out = preg_replace_callback('/:([a-z_]+)/', fn ($m) => array_key_exists($m[1], $params) ? (string) $params[$m[1]] : $m[0], $out);
        }
        return $out;
    }

    /** The text in a given language, whatever the current one is (used to preview other languages side by side). */
    public static function translateIn(string $code, string $text): string
    {
        return self::valid($code) ? (self::catalog($code)[$text] ?? $text) : $text;
    }

    public static function has(string $text, ?string $code = null): bool
    {
        return isset(self::catalog($code ?? self::locale())[$text]);
    }

    private static function catalog(string $code): array
    {
        if (!isset(self::$catalogs[$code])) {
            $file = BASE_PATH . '/resources/lang/' . $code . '.php';
            self::$catalogs[$code] = is_file($file) ? require $file : [];
        }
        return self::$catalogs[$code];
    }

    /** A public URL in a language. */
    public static function url(string $path = '', ?string $code = null): string
    {
        $prefix = self::info($code)['prefix'];
        $path = ltrim($path, '/');
        return $prefix === '' ? url($path) : url($prefix . ($path === '' ? '' : '/' . $path));
    }

    public static function formatNumber(float $n, int $decimals): string
    {
        $l = self::info();
        $raw = number_format(abs($n), $decimals, '.', '');
        [$int, $frac] = array_pad(explode('.', $raw), 2, '');
        if ($l['group'] === 'indian' && strlen($int) > 3) {
            $last = substr($int, -3);
            $rest = substr($int, 0, -3);
            $int = ltrim(strrev(chunk_split(strrev($rest), 2, $l['thou'])), $l['thou']) . $l['thou'] . $last;
        } else {
            $int = ltrim(strrev(chunk_split(strrev($int), 3, $l['thou'])), $l['thou']);
        }
        return ($n < 0 && (float) $raw != 0.0 ? '-' : '') . $int . ($decimals > 0 ? $l['dec'] . $frac : '');
    }

    public static function formatDate(?string $d): string
    {
        if (!$d) {
            return '—';
        }
        $ts = strtotime($d);
        $l = self::info();
        $month = $l['months'][(int) date('n', $ts) - 1];
        return strtr($l['date'], ['j' => date('j', $ts), 'M' => $month, 'Y' => date('Y', $ts)]);
    }
}

<?php
namespace App\Services;

use App\Core\Auth;

/**
 * Google AdSense. Nothing loads until a real publisher ID is entered and ads are switched on in
 * Website content > Advertising. Ads are only placed on public educational pages, never in the dashboard.
 */
class Ads
{
    public const SLOTS = ['article' => 'adsense_slot_article', 'article_end' => 'adsense_slot_article_end', 'listing' => 'adsense_slot_listing'];

    public static function client(): ?string
    {
        $c = trim(setting('adsense_client'));
        return preg_match('/^ca-pub-\d{16}$/', $c) ? $c : null;
    }

    public static function enabled(): bool
    {
        return setting('adsense_enabled') === '1' && self::client() !== null && Features::enabled('advertising');
    }

    /** The line Google expects in ads.txt, or null until a real publisher ID is set. */
    public static function adsTxtLine(): ?string
    {
        $c = self::client();
        return $c ? 'google.com, ' . substr($c, 3) . ', DIRECT, f08c47fec0942fa0' : null;
    }

    public static function head(bool $eligible): string
    {
        if (!$eligible || !self::enabled()) {
            return '';
        }
        return '<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=' . e(self::client()) . '" crossorigin="anonymous"></script>';
    }

    /** One responsive ad, clearly labelled and spaced apart from links and buttons. */
    public static function unit(string $slot): string
    {
        $slotId = trim(setting(self::SLOTS[$slot] ?? ''));
        if (self::enabled() && preg_match('/^\d{6,20}$/', $slotId)) {
            return '<aside class="ad-slot" aria-label="' . e(__('Advertisement')) . '"><div class="ad-label">' . e(__('Advertisement')) . '</div>'
                . '<ins class="adsbygoogle" style="display:block" data-ad-client="' . e(self::client()) . '" data-ad-slot="' . e($slotId) . '" data-ad-format="auto" data-full-width-responsive="true"></ins>'
                . '<script>(adsbygoogle = window.adsbygoogle || []).push({});</script></aside>';
        }
        // Website editors see where ads will go. Visitors see nothing until ads are live.
        if (Auth::check() && Auth::can('cms.view')) {
            return '<aside class="ad-slot ad-preview" aria-hidden="true"><div class="ad-label">' . e(__('Ad space')) . ': ' . e($slot) . '</div><p>' . e(__('Only website editors see this box. It stays empty for visitors until AdSense is set up.')) . '</p></aside>';
        }
        return '';
    }
}

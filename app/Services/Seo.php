<?php
namespace App\Services;

use App\Core\I18n;

/** Canonical URLs, language alternates and structured data for public pages. */
class Seo
{
    /** Absolute URL of a public page in a language. */
    public static function url(string $path, ?string $locale = null): string
    {
        return rtrim(site_origin(), '/') . I18n::url($path, $locale);
    }

    /** hreflang alternates for a page that exists in every language. */
    public static function alternates(string $path): array
    {
        $out = [];
        foreach (I18n::locales() as $code => $l) {
            $out[$l['html']] = self::url($path, $code);
        }
        $out['x-default'] = self::url($path, I18n::default());
        return $out;
    }

    public static function organisation(): array
    {
        $social = array_values(array_filter([setting('social_facebook'), setting('social_instagram'), setting('social_youtube'), setting('social_linkedin'), setting('social_x')]));
        $org = [
            '@type' => 'Organization',
            '@id' => self::url('') . '#organization',
            'name' => setting('company_name', 'PoultryPro'),
            'url' => self::url(''),
            'logo' => rtrim(site_origin(), '/') . url('assets/images/brand/icon-512.png'),
        ];
        if ($email = public_email()) {
            $org['contactPoint'] = ['@type' => 'ContactPoint', 'contactType' => 'customer support', 'email' => $email, 'availableLanguage' => ['English', 'Arabic', 'Urdu', 'Hindi', 'Spanish', 'French']];
        }
        if ($social) {
            $org['sameAs'] = $social;
        }
        return $org;
    }

    public static function breadcrumbs(array $items): array
    {
        $list = [];
        foreach ($items as $i => [$name, $url]) {
            $list[] = ['@type' => 'ListItem', 'position' => $i + 1, 'name' => $name, 'item' => $url];
        }
        return ['@type' => 'BreadcrumbList', 'itemListElement' => $list];
    }

    /** Everything the page's JSON-LD block holds. */
    public static function graph(array $extra): string
    {
        $graph = [self::organisation(), ['@type' => 'WebSite', '@id' => self::url('') . '#website', 'url' => self::url(''), 'name' => setting('company_name', 'PoultryPro'), 'publisher' => ['@id' => self::url('') . '#organization'], 'inLanguage' => I18n::info()['html']]];
        foreach ($extra as $node) {
            $graph[] = $node;
        }
        return json_encode(['@context' => 'https://schema.org', '@graph' => $graph], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP);
    }
}

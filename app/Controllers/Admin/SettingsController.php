<?php
namespace App\Controllers\Admin;

use App\Core\Activity;
use App\Core\Database as DB;
use App\Core\Uploader;
use App\Core\ValidationException;

/** Key/value settings: website content for the CMS and system options for Super Admin. */
class SettingsController extends AdminController
{
    public const WEBSITE = [
        'Brand' => [
            'company_name' => ['Website name', 'text'], 'company_tagline' => ['Tagline', 'text'], 'public_email' => ['Public contact email', 'text', 'Shown on the contact page and in the footer. Forms never send email; submissions are stored in the admin.'], 'logo' => ['Logo symbol (replaces the built-in one)', 'image'], 'favicon' => ['Browser icon', 'image'],
        ],
        'SEO' => [
            'seo_title' => ['Default page title', 'text'], 'seo_description' => ['Default description', 'textarea'],
            'google_site_verification' => ['Google Search Console verification code', 'text', 'Only the content value of the HTML tag Google gives you.'],
        ],
        'Social' => [
            'social_facebook' => ['Facebook', 'text'], 'social_instagram' => ['Instagram', 'text'], 'social_youtube' => ['YouTube', 'text'], 'social_linkedin' => ['LinkedIn', 'text'], 'social_x' => ['X (Twitter)', 'text'],
        ],
        'Advertising' => [
            'adsense_enabled' => ['Show Google AdSense ads on the guides', 'toggle'],
            'adsense_client' => ['AdSense publisher ID', 'text', 'From your AdSense account, for example ca-pub-1234567890123456. Ads and ads.txt stay off until a real ID is entered.'],
            'adsense_slot_article' => ['Ad unit ID: inside guides', 'text'], 'adsense_slot_article_end' => ['Ad unit ID: end of guides', 'text'], 'adsense_slot_listing' => ['Ad unit ID: guide lists', 'text'],
            'ads_txt_extra' => ['Extra ads.txt lines', 'textarea', 'Only lines given to you by an ad network.'],
        ],
        'Pricing' => [
            'price_currency' => ['Price currency', 'text', 'GBP, SAR, AED, PKR or USD.'], 'price_starter' => ['Starter price per month', 'number', 'Leave blank to show "Price on request".'],
            'price_professional' => ['Professional price per month', 'number'], 'price_enterprise' => ['Enterprise price per month', 'number'],
        ],
        'Content' => [
            'editorial_name' => ['Byline on guides', 'text'], 'show_testimonials' => ['Show published testimonials on the homepage', 'toggle'],
        ],
    ];

    public const SYSTEM = [
        'Finance' => [
            'currency' => ['Currency code', 'text'], 'default_tax_rate' => ['Default sales tax (%)', 'number'],
        ],
        'Alerts' => [
            'mortality_alert_pct' => ['Mortality alert: batch above (%)', 'number'], 'vaccination_reminder_days' => ['Vaccination reminder: days ahead', 'number'], 'expiry_alert_days' => ['Medicine expiry alert: days ahead', 'number'],
        ],
    ];

    public function website(): void
    {
        $this->view('admin/settings/edit', ['title' => 'Website content', 'groups' => self::WEBSITE, 'action' => 'admin/website', 'preview' => true]);
    }

    public function saveWebsite(): void
    {
        $this->save(self::WEBSITE);
        flash('success', __('Website content saved.'));
        redirect('admin/website');
    }

    public function system(): void
    {
        $this->view('admin/settings/edit', ['title' => 'System settings', 'groups' => self::SYSTEM, 'action' => 'admin/settings', 'preview' => false]);
    }

    public function saveSystem(): void
    {
        $this->save(self::SYSTEM);
        flash('success', __('Settings saved.'));
        redirect('admin/settings');
    }

    private function save(array $groups): void
    {
        $errors = [];
        foreach ($groups as $fields) {
            foreach ($fields as $key => $def) {
                $type = $def[1];
                $value = null;
                if ($type === 'image') {
                    if (Uploader::hasFile($key)) {
                        try {
                            Uploader::deletePublic(setting($key) ?: null);
                            $value = Uploader::image($key, 'site');
                        } catch (ValidationException $e) {
                            $errors += $e->errors;
                            continue;
                        }
                    } elseif (isset($_POST["_remove_$key"])) {
                        Uploader::deletePublic(setting($key) ?: null);
                        $value = '';
                    } else {
                        continue;
                    }
                } elseif ($type === 'toggle') {
                    $value = isset($_POST[$key]) ? '1' : '0';
                    if ($key === 'adsense_enabled' && $value === '1' && !preg_match('/^ca-pub-\d{16}$/', trim((string) ($_POST['adsense_client'] ?? '')))) {
                        $errors[$key] = __('Enter your real AdSense publisher ID before switching ads on.');
                        $value = '0';
                    }
                } else {
                    $value = trim((string) ($_POST[$key] ?? ''));
                    if ($type === 'number' && $value !== '' && !is_numeric($value)) {
                        $errors[$key] = "{$def[0]} must be a number.";
                        continue;
                    }
                    if ($value !== '' && (str_starts_with($key, 'social_') || $key === 'contact_map_embed') && !preg_match('#^https://#i', $value)) {
                        $errors[$key] = __(':field must be a link starting with https://.', ['field' => __($def[0])]);
                        continue;
                    }
                    $bad = match (true) {
                        $value === '' => false,
                        $key === 'adsense_client' => !preg_match('/^ca-pub-\d{16}$/', $value),
                        str_starts_with($key, 'adsense_slot_') => !preg_match('/^\d{6,20}$/', $value),
                        $key === 'google_site_verification' => !preg_match('/^[A-Za-z0-9_-]{10,100}$/', $value),
                        $key === 'price_currency' => !in_array(strtoupper($value), ['GBP', 'SAR', 'AED', 'PKR', 'USD'], true),
                        $key === 'ads_txt_extra' => (bool) array_filter(preg_split('/\R/u', $value), fn ($l) => trim($l) !== '' && !str_starts_with(trim($l), '#') && !preg_match('/^[a-z0-9.-]+\.[a-z]{2,},\s*[A-Za-z0-9_-]+,\s*(DIRECT|RESELLER)(,\s*[A-Za-z0-9]+)?$/i', trim($l))),
                        default => false,
                    };
                    if ($bad) {
                        $errors[$key] = __(':field is not in the expected format.', ['field' => __($def[0])]);
                        continue;
                    }
                    if ($key === 'price_currency') {
                        $value = strtoupper($value);
                    }
                }
                DB::query('INSERT INTO website_settings (setting_key, setting_value) VALUES (?,?) ON DUPLICATE KEY UPDATE setting_value=VALUES(setting_value)', [$key, $value]);
            }
        }
        settings_all(true);
        Activity::log('update', 'settings');
        if ($errors) {
            throw new ValidationException($errors);
        }
    }
}

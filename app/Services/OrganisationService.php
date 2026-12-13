<?php
namespace App\Services;

use App\Core\Database as DB;

/** Creating organisations and the reference data each one needs to start working. */
class OrganisationService
{
    public const CURRENCIES = ['GBP' => 'GBP: British pound', 'SAR' => 'SAR: Saudi riyal', 'AED' => 'AED: UAE dirham', 'PKR' => 'PKR: Pakistani rupee', 'USD' => 'USD: US dollar'];

    /** Units, mortality reasons and expense categories. The code relies on 'Employee Salaries' and 'Other Expenses' by name. */
    public static function ensureDefaults(int $orgId): void
    {
        $add = function (string $table, array $row, string $key) use ($orgId) {
            if (!DB::value("SELECT COUNT(*) FROM `$table` WHERE organisation_id=? AND `$key`=?", [$orgId, $row[$key]])) {
                DB::insert($table, [...$row, 'organisation_id' => $orgId]);
            }
        };
        foreach ([['Kilogram', 'kg', 1], ['Bag (50 kg)', 'bag50', 50], ['Bag (25 kg)', 'bag25', 25], ['Tonne', 't', 1000]] as [$n, $s, $f]) {
            $add('units', ['name' => $n, 'symbol' => $s, 'kg_factor' => $f], 'symbol');
        }
        foreach (['Disease', 'Heat stress', 'Injury', 'Predator', 'Culled', 'Unknown'] as $r) {
            $add('mortality_reasons', ['name' => $r], 'name');
        }
        foreach ([
            ['Feed', 'operational', 'Feed costs not held in stock, such as delivery. Stocked feed belongs in Purchases.'], ['Medicine', 'operational', 'Medicine costs not held in stock. Stocked medicine belongs in Purchases.'],
            ['Electricity', 'operational', null], ['Water', 'operational', null], ['Employee Salaries', 'operational', 'Filled automatically when a salary is paid.'], ['Transportation', 'operational', null],
            ['Maintenance', 'operational', null], ['Equipment', 'capital', 'Long-lasting equipment. Recorded as capital, not in profit.'], ['Veterinary', 'operational', 'Vet visits and services.'], ['Other Expenses', 'operational', null],
        ] as [$n, $t, $d]) {
            $add('expense_categories', ['name' => $n, 'expense_type' => $t, 'description' => $d], 'name');
        }
    }

    /** Settings the public website needs. Existing values are never overwritten. */
    public static function ensureWebsiteDefaults(): void
    {
        $defaults = [
            'company_name' => 'PoultryPro', 'public_email' => 'contact@webixcore.com', 'company_tagline' => 'Poultry farm management software', 'logo' => '', 'favicon' => '',
            'social_facebook' => '', 'social_instagram' => '', 'social_youtube' => '', 'social_linkedin' => '', 'social_x' => '',
            'seo_title' => '', 'seo_description' => '', 'google_site_verification' => '',
            'adsense_enabled' => '0', 'adsense_client' => '', 'adsense_slot_article' => '', 'adsense_slot_article_end' => '', 'adsense_slot_listing' => '', 'ads_txt_extra' => '',
            'show_testimonials' => '1', 'editorial_name' => 'PoultryPro Editorial Team',
            'price_starter' => '', 'price_professional' => '', 'price_enterprise' => '', 'price_currency' => 'GBP',
        ];
        foreach ($defaults as $k => $v) {
            DB::query('INSERT IGNORE INTO website_settings (setting_key, setting_value) VALUES (?,?)', [$k, $v]);
        }
        // The public site now markets the software, so its brand name is the product name.
        DB::query("UPDATE website_settings SET setting_value='PoultryPro' WHERE setting_key='company_name' AND setting_value='PoultryPro Farms'");
    }
}

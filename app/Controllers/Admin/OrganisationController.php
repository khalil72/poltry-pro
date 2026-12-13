<?php
namespace App\Controllers\Admin;

use App\Core\Activity;
use App\Core\Auth;
use App\Core\BusinessRuleException;
use App\Core\Database as DB;
use App\Core\Request;
use App\Core\Tenant;
use App\Core\Validator;
use App\Services\OrganisationService;

class OrganisationController extends AdminController
{
    /** Super Admin only: work inside another organisation. */
    public function switch(): void
    {
        $id = Request::int('organisation_id');
        if (!DB::value('SELECT 1 FROM organisations WHERE id=? AND deleted_at IS NULL', [$id])) {
            throw new BusinessRuleException(__('That organisation does not exist.'));
        }
        $_SESSION['active_org'] = $id;
        Tenant::set($id);
        Activity::log('switch', 'organisation', $id);
        flash('success', __('You are now working in :name.', ['name' => Tenant::org()['name']]));
        redirect('admin/dashboard');
    }

    public function settings(): void
    {
        $this->view('admin/organisation/settings', ['title' => __('Organisation settings'), 'org' => Tenant::org(), 'locales' => config('locales')['locales']]);
    }

    public function save(): void
    {
        Auth::authorize('settings.manage');
        $codes = implode(',', array_keys(config('locales')['locales']));
        $d = Validator::check($_POST, [
            'name' => 'required|max:160', 'country' => 'max:2', 'currency' => 'required|in:' . implode(',', array_keys(OrganisationService::CURRENCIES)),
            'locale' => "required|in:$codes", 'default_tax_rate' => 'numeric|min:0', 'mortality_alert_pct' => 'numeric|min:0',
            'vaccination_reminder_days' => 'int|min:0', 'expiry_alert_days' => 'int|min:0',
        ], ['name' => __('Organisation name')]);
        $d['country'] = $d['country'] ? strtoupper($d['country']) : null;
        foreach (['default_tax_rate' => 0, 'mortality_alert_pct' => 5, 'vaccination_reminder_days' => 7, 'expiry_alert_days' => 30] as $k => $v) {
            $d[$k] ??= $v;
        }
        DB::update('organisations', $d, (int) Tenant::id());
        Activity::log('update', 'organisation', Tenant::id());
        flash('success', __('Settings saved.'));
        redirect('admin/organisation');
    }
}

<?php
namespace App\Controllers\Admin;

use App\Core\Activity;
use App\Core\Auth;
use App\Core\NotFoundException;
use App\Services\BackupService;
use App\Services\DemoAccount;
use App\Services\Features;

/** Super Admin only: global feature switches, the live demo account and database backups. */
class PlatformController extends AdminController
{
    public function index(): void
    {
        $groups = [];
        foreach (Features::all() as $key => $f) {
            $groups[$f['group']][$key] = $f + ['enabled' => Features::enabled($key)];
        }
        $this->view('admin/platform/index', [
            'title' => __('Platform'), 'groups' => $groups, 'demo' => DemoAccount::summary(), 'backups' => BackupService::list(),
        ]);
    }

    public function saveFeatures(): void
    {
        $on = (array) ($_POST['features'] ?? []);
        $changed = [];
        foreach (Features::all() as $key => $f) {
            $want = isset($on[$key]);
            if (Features::enabled($key) !== $want) {
                Features::set($key, $want, Auth::id());
                $changed[] = $key . '=' . ($want ? 'on' : 'off');
            }
        }
        if ($changed) {
            Activity::log('updated', 'platform_features', null, implode(', ', $changed));
        }
        flash('success', $changed ? __('Feature settings saved.') : __('Nothing changed.'));
        redirect('admin/platform#features');
    }

    public function demo(): void
    {
        $action = (string) ($_POST['action'] ?? '');
        match ($action) {
            'create' => DemoAccount::create((int) Auth::id()),
            'rebuild' => DemoAccount::rebuild((int) Auth::id()),
            'delete' => DemoAccount::delete(),
            default => throw new NotFoundException(),
        };
        Activity::log($action, 'demo_account', null, 'Live demo organisation');
        flash('success', match ($action) {
            'create' => __('The demo account was created with fresh sample data.'),
            'rebuild' => __('The demo account was rebuilt with fresh sample data.'),
            default => __('The demo account and all its sample data were deleted.'),
        });
        redirect('admin/platform#demo');
    }

    public function backup(): void
    {
        $name = BackupService::create('admin');
        Activity::log('created', 'backup', null, $name);
        flash('success', __('Backup created: :name', ['name' => $name]));
        redirect('admin/platform#backups');
    }

    public function download(string $name): void
    {
        $path = BackupService::path($name) ?? throw new NotFoundException();
        Activity::log('downloaded', 'backup', null, $name);
        header('Content-Type: application/gzip');
        header('Content-Disposition: attachment; filename="' . $name . '"');
        header('Content-Length: ' . filesize($path));
        header('Cache-Control: no-store');
        readfile($path);
        exit;
    }

    public function deleteBackup(string $name): void
    {
        BackupService::path($name) ?? throw new NotFoundException();
        BackupService::delete($name);
        Activity::log('deleted', 'backup', null, $name);
        flash('success', __('Deleted: :item.', ['item' => $name]));
        redirect('admin/platform#backups');
    }
}

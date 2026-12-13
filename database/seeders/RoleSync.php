<?php
use App\Core\Database as DB;

/**
 * The roles and permissions the code expects. New permissions are added to existing roles that should hold them,
 * without removing changes an administrator made under Roles.
 */
class RoleSync
{
    public static function modules(): array
    {
        return [
            'dashboard' => ['Dashboard', ['view']], 'farms' => ['Farms', ['view', 'manage']], 'sheds' => ['Sheds', ['view', 'manage']], 'batches' => ['Batches', ['view', 'manage']],
            'birds' => ['Bird inventory', ['view', 'manage']], 'feed' => ['Feed stock and products', ['view', 'manage']], 'feed_consumption' => ['Feed consumption', ['view', 'manage']],
            'eggs' => ['Egg production', ['view', 'manage']], 'mortality' => ['Mortality', ['view', 'manage']], 'weights' => ['Weight tracking', ['view', 'manage']],
            'medicines' => ['Medicines and treatments', ['view', 'manage']], 'vaccinations' => ['Vaccinations', ['view', 'manage']],
            'purchases' => ['Purchases', ['view', 'manage']], 'sales' => ['Sales and products', ['view', 'manage']], 'expenses' => ['Expenses', ['view', 'manage']], 'customers' => ['Customers', ['view', 'manage']], 'suppliers' => ['Suppliers', ['view', 'manage']],
            'employees' => ['Employees and attendance', ['view', 'manage']], 'salaries' => ['Salaries', ['view', 'manage']], 'payments' => ['Payments', ['view', 'manage']], 'accounts' => ['Cash and bank accounts', ['view', 'manage']],
            'finance' => ['Financial figures', ['view']], 'reports' => ['Operational reports', ['view']], 'reports_financial' => ['Financial reports', ['view']],
            'users' => ['Users', ['view', 'manage']], 'roles' => ['Roles and permissions', ['view', 'manage']], 'settings' => ['Organisation settings', ['view', 'manage']], 'activity_logs' => ['Activity log', ['view']],
            'cms' => ['Public website', ['view', 'manage']], 'organisations' => ['All organisations (platform)', ['view', 'manage']],
            'submissions' => ['Website form submissions', ['view', 'manage']], 'platform' => ['Platform features, demo and backups', ['manage']],
        ];
    }

    public static function roles(): array
    {
        $both = fn (array $m) => array_merge(...array_map(fn ($x) => ["$x.view", "$x.manage"], $m));
        $all = [];
        foreach (self::modules() as $slug => [, $actions]) {
            foreach ($actions as $a) {
                $all[] = "$slug.$a";
            }
        }
        $platformOnly = ['cms.view', 'cms.manage', 'organisations.view', 'organisations.manage', 'roles.manage', 'submissions.view', 'submissions.manage', 'platform.manage'];
        return [
            'super_admin' => ['Super Admin', 1, 'Runs the platform: every organisation, the public website and roles.', []],
            'organisation_owner' => ['Organisation Owner', 1, 'Full control of one organisation: all its farms, users, money and settings.', array_values(array_diff($all, $platformOnly))],
            'farm_manager' => ['Farm Manager', 0, 'Runs the assigned farms: sheds, batches, stock, production, health and mortality.', [
                'dashboard.view', 'farms.view', 'employees.view', 'reports.view', ...$both(['sheds', 'batches', 'birds', 'feed', 'feed_consumption', 'eggs', 'mortality', 'weights', 'medicines', 'vaccinations']),
            ]],
            'supervisor' => ['Supervisor', 0, 'Leads daily work at the assigned farms: feed, eggs, weights and mortality.', [
                'dashboard.view', 'farms.view', 'sheds.view', 'batches.view', 'birds.view', 'feed.view', 'medicines.view', 'vaccinations.view', 'employees.view', 'reports.view',
                ...$both(['feed_consumption', 'eggs', 'mortality', 'weights']),
            ]],
            'veterinarian' => ['Veterinarian', 0, 'Flock health at the assigned farms: treatments, vaccinations, mortality and weights.', [
                'dashboard.view', 'farms.view', 'batches.view', 'birds.view', 'mortality.view', 'feed.view', 'eggs.view', 'reports.view',
                ...$both(['medicines', 'vaccinations', 'weights']),
            ]],
            'accountant' => ['Accountant', 1, 'Purchases, sales, expenses, payments and financial reports.', [
                'dashboard.view', 'finance.view', 'reports_financial.view', 'reports.view', 'farms.view', 'batches.view', 'birds.view', 'feed.view', 'eggs.view', 'medicines.view', 'employees.view',
                ...$both(['purchases', 'sales', 'expenses', 'payments', 'accounts', 'salaries', 'customers', 'suppliers']),
            ]],
            'farm_staff' => ['Staff', 0, 'Daily entries at the assigned farms: feed, eggs, weights and mortality.', [
                'dashboard.view', 'eggs.view', 'eggs.manage', 'feed_consumption.view', 'feed_consumption.manage', 'mortality.view', 'mortality.manage', 'weights.view', 'weights.manage',
            ]],
            'viewer' => ['Viewer', 1, 'Read-only access to one organisation.', array_values(array_filter($all, fn ($p) => str_ends_with($p, '.view') && !in_array(explode('.', $p)[0], ['users', 'roles', 'settings', 'activity_logs', 'cms', 'organisations', 'submissions', 'platform'], true)))],
        ];
    }

    /** Returns how many permission grants were added. */
    public static function sync(): int
    {
        $new = [];
        foreach (self::modules() as $slug => [$label, $actions]) {
            foreach ($actions as $a) {
                $perm = "$slug.$a";
                if (!DB::value('SELECT id FROM permissions WHERE slug=?', [$perm])) {
                    DB::insert('permissions', ['slug' => $perm, 'module' => $slug, 'label' => ($a === 'view' ? 'View ' : 'Manage ') . strtolower($label)]);
                    $new[$perm] = true;
                }
            }
        }
        $grants = 0;
        foreach (self::roles() as $slug => [$name, $all, $desc, $perms]) {
            $role = DB::one('SELECT id, name FROM roles WHERE slug=?', [$slug]);
            if (!$role) {
                $id = DB::insert('roles', ['slug' => $slug, 'name' => $name, 'all_farms' => $all, 'description' => $desc]);
                $wanted = $perms;
            } else {
                $id = (int) $role['id'];
                // Only permissions created just now reach a role that already exists.
                $wanted = array_filter($perms, fn ($p) => isset($new[$p]));
                if ($slug === 'farm_staff' && $role['name'] === 'Farm Staff') {
                    DB::update('roles', ['name' => $name, 'description' => $desc], $id);
                }
            }
            foreach ($wanted as $p) {
                $grants += DB::query('INSERT IGNORE INTO role_permissions (role_id, permission_id) SELECT ?, id FROM permissions WHERE slug=?', [$id, $p])->rowCount();
            }
        }
        return $grants;
    }
}

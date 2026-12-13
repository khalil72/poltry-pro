<?php
use App\Core\Database as DB;
use App\Services\OrganisationService;

require_once __DIR__ . '/RoleSync.php';

/** What every installation needs: roles and permissions, the first organisation's reference data, website settings and the first admin. */
class BaseSeeder
{
    public const ADMIN_EMAIL = 'admin@poultrypro.test';
    public const ADMIN_PASSWORD = 'Admin@12345';

    public static function run(): int
    {
        RoleSync::sync();
        OrganisationService::ensureDefaults(1);
        OrganisationService::ensureWebsiteDefaults();
        $roleId = (int) DB::value("SELECT id FROM roles WHERE slug='super_admin'");
        return DB::insert('users', [
            'role_id' => $roleId, 'organisation_id' => 1, 'name' => 'System Administrator', 'email' => self::ADMIN_EMAIL,
            'password_hash' => password_hash(self::ADMIN_PASSWORD, PASSWORD_DEFAULT), 'must_change_password' => 1,
        ]);
    }
}

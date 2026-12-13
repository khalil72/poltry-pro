<?php
// Brings an existing database up to date: runs new migrations, adds new roles and permissions,
// and fills in organisation defaults. Safe to run more than once. Back up the database first.
// Also loads the editorial guides into the blog (matched by slug; posts edited in the admin are kept).
// Usage: php database/upgrade.php [--database=name] [--skip-articles]
if (PHP_SAPI !== 'cli') {
    exit('Run this from the command line.');
}
require dirname(__DIR__) . '/app/bootstrap.php';
// After bootstrap, which loads .env into $_ENV and would otherwise overwrite this.
foreach ($argv as $a) {
    if (str_starts_with($a, '--database=')) {
        $_ENV['DB_DATABASE'] = substr($a, 11);
    }
}
echo 'Database: ' . config('database.database') . "\n";
require __DIR__ . '/seeders/RoleSync.php';
require __DIR__ . '/seeders/ArticleSeeder.php';

use App\Core\Database as DB;
use App\Core\Migrator;
use App\Services\OrganisationService;

$n = Migrator::run(DB::pdo(), fn ($m) => print("$m\n"));
echo "$n migration(s) applied.\n";
$added = RoleSync::sync();
echo "Roles and permissions synced ($added new permission grants).\n";
foreach (DB::all('SELECT id FROM organisations WHERE deleted_at IS NULL') as $o) {
    OrganisationService::ensureDefaults((int) $o['id']);
}
OrganisationService::ensureWebsiteDefaults();
if (!in_array('--skip-articles', $argv, true)) {
    $author = DB::value("SELECT u.id FROM users u JOIN roles r ON r.id=u.role_id WHERE r.slug='super_admin' AND u.deleted_at IS NULL ORDER BY u.id LIMIT 1");
    [$ins, $upd, $skip] = ArticleSeeder::run($author ? (int) $author : null);
    echo "Guides: $ins added, $upd updated, $skip unchanged or edited in the admin.\n";
}
echo "Done.\n";

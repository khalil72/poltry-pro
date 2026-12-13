<?php
namespace App\Services;

use App\Core\Database as DB;

/**
 * The public live demo: a separate organisation flagged is_demo, filled with sample data, with one Viewer login.
 *
 * Isolation comes from three places:
 *  - Tenant scoping: every query is limited to the signed-in user's organisation, so the demo login only
 *    ever sees the demo organisation's sample farms.
 *  - Auth::can(): inside a demo organisation only ".view" permissions are granted, whatever the role.
 *  - Router: any non-GET admin request from a demo user is refused (except sign out and language).
 * The demo user has the Viewer role, which has no users, roles, settings, activity log or platform access.
 */
class DemoAccount
{
    public const ORG_SLUG = 'live-demo';
    public const USER_EMAIL = 'demo@demo.poultrypro.invalid';

    public static function org(): ?array
    {
        return DB::one('SELECT * FROM organisations WHERE is_demo=1 ORDER BY id LIMIT 1');
    }

    public static function user(): ?array
    {
        $org = self::org();
        return $org ? DB::one("SELECT u.* FROM users u WHERE u.organisation_id=? AND u.deleted_at IS NULL AND u.status='active' ORDER BY u.id LIMIT 1", [$org['id']]) : null;
    }

    /** Counts shown on the Platform screen. */
    public static function summary(): ?array
    {
        $org = self::org();
        if (!$org) {
            return null;
        }
        $id = (int) $org['id'];
        return [
            'org' => $org,
            'farms' => (int) DB::value('SELECT COUNT(*) FROM farms WHERE organisation_id=? AND deleted_at IS NULL', [$id]),
            'batches' => (int) DB::value('SELECT COUNT(*) FROM batches b JOIN farms f ON f.id=b.farm_id WHERE f.organisation_id=? AND b.deleted_at IS NULL', [$id]),
            'sales' => (int) DB::value('SELECT COUNT(*) FROM sales WHERE organisation_id=?', [$id]),
            'user' => self::user(),
        ];
    }

    /** Creates the demo organisation and its sample data (about a minute: five months of activity are posted). */
    public static function create(int $adminId): int
    {
        if (self::org()) {
            throw new \App\Core\BusinessRuleException(__('The demo account already exists. Rebuild it instead.'));
        }
        if (!class_exists('DemoSeeder')) {
            require_once BASE_PATH . '/database/seeders/DemoSeeder.php';
        }
        @set_time_limit(600);
        $orgId = DB::insert('organisations', [
            'name' => 'PoultryPro Live Demo', 'slug' => self::ORG_SLUG, 'country' => 'PK', 'currency' => 'PKR', 'locale' => 'en-GB',
            'is_demo' => 1, 'plan' => 'professional', 'subscription_status' => 'active',
        ]);
        OrganisationService::ensureDefaults($orgId);
        $previous = \App\Core\Tenant::id();
        try {
            (new \DemoSeeder())->run($adminId, $orgId, false);
        } finally {
            \App\Core\Auth::actAs($adminId);
            if ($previous) {
                \App\Core\Tenant::set($previous);
            }
        }
        DB::insert('users', [
            'organisation_id' => $orgId, 'role_id' => DB::value("SELECT id FROM roles WHERE slug='viewer'"),
            'name' => 'Demo visitor', 'email' => self::USER_EMAIL,
            // Nobody knows this password: the demo is opened with the one-click button, never by typing it.
            'password_hash' => password_hash(bin2hex(random_bytes(24)), PASSWORD_DEFAULT),
        ]);
        return $orgId;
    }

    public static function rebuild(int $adminId): int
    {
        self::delete();
        return self::create($adminId);
    }

    /**
     * Removes the demo organisation and every row that belongs to it, by walking the foreign keys down from
     * organisations. Rows in shared tables that merely point at a demo row (a website message about a demo
     * product, for example) are kept and unlinked rather than deleted.
     */
    public static function delete(): void
    {
        $org = self::org();
        if (!$org || empty($org['is_demo'])) {
            return;
        }
        $db = DB::value('SELECT DATABASE()');
        $fks = [];
        foreach (DB::all('SELECT TABLE_NAME t, COLUMN_NAME c, REFERENCED_TABLE_NAME p FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=? AND REFERENCED_TABLE_NAME IS NOT NULL', [$db]) as $r) {
            $fks[$r['p']][] = [$r['t'], $r['c']];
        }
        $hasId = array_flip(array_column(DB::all("SELECT TABLE_NAME t FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=? AND COLUMN_NAME='id'", [$db]), 't'));
        $unlinkOnly = ['contact_messages', 'blog_posts', 'platform_features', 'organisations'];

        $doomed = ['organisations' => [(int) $org['id'] => true]];
        $queue = [['organisations', [(int) $org['id']]]];
        $leafDeletes = [];
        $unlinks = [];
        while ($queue) {
            [$table, $ids] = array_shift($queue);
            foreach ($fks[$table] ?? [] as [$child, $col]) {
                foreach (array_chunk($ids, 500) as $chunk) {
                    $in = implode(',', array_map('intval', $chunk));
                    if (in_array($child, $unlinkOnly, true)) {
                        $unlinks[] = "UPDATE `$child` SET `$col`=NULL WHERE `$col` IN ($in)";
                    } elseif (!isset($hasId[$child])) {
                        $leafDeletes[] = "DELETE FROM `$child` WHERE `$col` IN ($in)";
                    } else {
                        $new = [];
                        foreach (DB::all("SELECT id FROM `$child` WHERE `$col` IN ($in)") as $r) {
                            if (!isset($doomed[$child][(int) $r['id']])) {
                                $doomed[$child][(int) $r['id']] = true;
                                $new[] = (int) $r['id'];
                            }
                        }
                        if ($new) {
                            $queue[] = [$child, $new];
                        }
                    }
                }
            }
        }
        // Stock and ledger rows that are linked by farm but also carry other keys are all reached above.
        // Foreign key checks are paused only for this connection, so rows can go in any order.
        DB::query('SET FOREIGN_KEY_CHECKS=0');
        try {
            DB::transaction(function () use ($unlinks, $leafDeletes, $doomed) {
                foreach ($unlinks as $sql) {
                    DB::query($sql);
                }
                foreach ($leafDeletes as $sql) {
                    DB::query($sql);
                }
                foreach ($doomed as $table => $ids) {
                    foreach (array_chunk(array_keys($ids), 500) as $chunk) {
                        DB::query("DELETE FROM `$table` WHERE id IN (" . implode(',', $chunk) . ')');
                    }
                }
            });
        } finally {
            DB::query('SET FOREIGN_KEY_CHECKS=1');
        }
    }
}

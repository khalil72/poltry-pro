<?php
namespace App\Core;

/**
 * The organisation whose data the current request works on. Every query on business data is limited to it.
 * Users belong to one organisation. A platform Super Admin can switch between organisations.
 */
class Tenant
{
    private static ?int $id = null;
    private static bool $resolved = false;
    private static ?array $farms = null;
    private static ?array $org = null;

    public static function id(): ?int
    {
        if (!self::$resolved) {
            self::$resolved = true;
            $u = Auth::user();
            if ($u) {
                $active = $_SESSION['active_org'] ?? null;
                self::$id = $u['role_slug'] === 'super_admin' && $active ? (int) $active : ($u['organisation_id'] !== null ? (int) $u['organisation_id'] : null);
            }
        }
        return self::$id;
    }

    /** Used by the CLI seeder, tests and the organisation switcher. */
    public static function set(?int $id): void
    {
        self::$id = $id;
        self::$resolved = true;
        self::$farms = null;
        self::$org = null;
    }

    public static function org(): ?array
    {
        if (self::$org === null && self::id()) {
            self::$org = Database::one('SELECT * FROM organisations WHERE id=?', [self::id()]);
        }
        return self::$org;
    }

    /** SQL fragment limiting an organisation column. The id is a cast int, so inlining is safe. */
    public static function sql(string $column): string
    {
        $id = self::id();
        return $id ? " AND $column = " . $id : ' AND 1=0';
    }

    /** Every farm of the organisation, deleted ones included so history stays visible. */
    public static function farmIds(): array
    {
        if (self::$farms === null) {
            self::$farms = self::id()
                ? array_map('intval', array_column(Database::all('SELECT id FROM farms WHERE organisation_id=?', [self::id()]), 'id'))
                : [];
        }
        return self::$farms;
    }

    public static function farmSql(string $column): string
    {
        $ids = self::farmIds();
        return $ids ? " AND $column IN (" . implode(',', $ids) . ')' : ' AND 1=0';
    }

    public static function ownsFarm(int $farmId): bool
    {
        return in_array($farmId, self::farmIds(), true);
    }

    /** True when the row exists and belongs to this organisation. Table names come from code, never from input. */
    public static function owns(string $table, int $id): bool
    {
        return self::id() !== null && (bool) Database::value("SELECT 1 FROM `$table` WHERE id=? AND organisation_id=?", [$id, self::id()]);
    }

    public static function assertOwns(string $table, ?int $id, string $what): void
    {
        if (!$id || !self::owns($table, $id)) {
            throw new BusinessRuleException(__('Choose :what from your organisation.', ['what' => __($what)]));
        }
    }

    public static function setting(string $key, mixed $default = null): mixed
    {
        return self::org()[$key] ?? $default;
    }
}

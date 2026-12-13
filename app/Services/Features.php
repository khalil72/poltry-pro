<?php
namespace App\Services;

use App\Core\Database as DB;
use App\Core\ForbiddenException;
use App\Core\NotFoundException;

/** Global feature switches. Every feature is on unless the Super Admin turned it off. */
class Features
{
    private static ?array $state = null;
    private static ?array $moduleMap = null;

    public static function all(): array
    {
        return config('features');
    }

    public static function enabled(string $key): bool
    {
        if (self::$state === null) {
            try {
                self::$state = array_map('intval', array_column(DB::all('SELECT feature_key, enabled FROM platform_features'), 'enabled', 'feature_key'));
            } catch (\Throwable) {
                self::$state = []; // Table not migrated yet: everything stays on.
            }
        }
        return (self::$state[$key] ?? 1) === 1;
    }

    /** True when the permission module (e.g. "eggs" from "eggs.manage") belongs to a feature that is switched off. */
    public static function moduleDisabled(string $module): bool
    {
        if (self::$moduleMap === null) {
            self::$moduleMap = [];
            foreach (self::all() as $key => $f) {
                foreach ($f['modules'] ?? [] as $m) {
                    self::$moduleMap[$m] = $key;
                }
            }
        }
        return isset(self::$moduleMap[$module]) && !self::enabled(self::$moduleMap[$module]);
    }

    /** Stops a public request for a feature that is off. */
    public static function require(string $key, bool $public = true): void
    {
        if (!self::enabled($key)) {
            throw $public ? new NotFoundException() : new ForbiddenException(__('This feature has been switched off by the platform administrator.'));
        }
    }

    public static function set(string $key, bool $on, ?int $by): void
    {
        if (!isset(self::all()[$key])) {
            throw new \InvalidArgumentException('Unknown feature');
        }
        DB::query('INSERT INTO platform_features (feature_key, enabled, updated_by) VALUES (?,?,?) ON DUPLICATE KEY UPDATE enabled=VALUES(enabled), updated_by=VALUES(updated_by)', [$key, $on ? 1 : 0, $by]);
        self::$state = null;
    }

    public static function reset(): void
    {
        self::$state = null;
    }
}

<?php
namespace App\Core;

/** Applies the SQL files in database/migrations that this database has not run yet, in name order. */
class Migrator
{
    /** Already part of schema.sql when the migration table was introduced. */
    private const BASELINE = ['2026_11_02_password_resets'];

    public static function run(\PDO $pdo, callable $log): int
    {
        $pdo->exec('CREATE TABLE IF NOT EXISTS schema_migrations (name VARCHAR(120) PRIMARY KEY, applied_at DATETIME NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci');
        $done = array_flip($pdo->query('SELECT name FROM schema_migrations')->fetchAll(\PDO::FETCH_COLUMN));
        $hasResets = (bool) $pdo->query("SHOW TABLES LIKE 'password_resets'")->fetchColumn();
        foreach (self::BASELINE as $b) {
            if ($hasResets && !isset($done[$b])) {
                $pdo->prepare('INSERT INTO schema_migrations (name, applied_at) VALUES (?, NOW())')->execute([$b]);
                $done[$b] = true;
            }
        }
        $count = 0;
        $files = glob(BASE_PATH . '/database/migrations/*.sql');
        sort($files);
        foreach ($files as $file) {
            $name = basename($file, '.sql');
            if (isset($done[$name])) {
                continue;
            }
            $log("Applying $name");
            $sql = preg_replace('/^\s*--.*$/m', '', file_get_contents($file));
            foreach (array_filter(array_map('trim', explode(";\n", str_replace("\r\n", "\n", $sql)))) as $stmt) {
                $pdo->exec($stmt);
            }
            $pdo->prepare('INSERT INTO schema_migrations (name, applied_at) VALUES (?, NOW())')->execute([$name]);
            $count++;
        }
        return $count;
    }
}

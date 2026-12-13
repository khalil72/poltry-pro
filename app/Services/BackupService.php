<?php
namespace App\Services;

use App\Core\Database as DB;

/**
 * Full database backups written in plain PHP, so they work on shared hosting without mysqldump.
 * Files go to storage/backups (not web-reachable) as gzipped SQL. Restoring is a command-line job:
 *   php database/restore.php storage/backups/<file> --yes
 */
class BackupService
{
    public static function dir(): string
    {
        $dir = BASE_PATH . '/storage/backups';
        if (!is_dir($dir)) {
            mkdir($dir, 0750, true);
        }
        return $dir;
    }

    /** @return list<array{name:string,size:int,time:int}> newest first */
    public static function list(): array
    {
        $out = [];
        foreach (glob(self::dir() . '/*.sql.gz') ?: [] as $f) {
            $out[] = ['name' => basename($f), 'size' => filesize($f), 'time' => filemtime($f)];
        }
        usort($out, fn ($a, $b) => $b['time'] <=> $a['time']);
        return $out;
    }

    /** Resolves a backup name from a request to a real file in the backup folder, or null. */
    public static function path(string $name): ?string
    {
        if (!preg_match('/^[A-Za-z0-9_.-]+\.sql\.gz$/', $name)) {
            return null;
        }
        $p = self::dir() . '/' . $name;
        return is_file($p) ? $p : null;
    }

    public static function create(string $label = 'manual'): string
    {
        @set_time_limit(600);
        $db = (string) DB::value('SELECT DATABASE()');
        $name = 'backup-' . preg_replace('/[^a-z0-9]+/i', '-', $db) . '-' . date('Ymd-His') . '-' . preg_replace('/[^a-z0-9]+/i', '', $label) . '.sql.gz';
        $path = self::dir() . '/' . $name;
        $gz = gzopen($path . '.part', 'wb6');
        if (!$gz) {
            throw new \RuntimeException('Cannot write to storage/backups.');
        }
        $pdo = DB::pdo();
        $w = fn (string $s) => gzwrite($gz, $s);
        $w("-- PoultryPro database backup\n-- Database: $db\n-- Created: " . date('c') . "\n\n");
        $w("SET NAMES utf8mb4;\nSET FOREIGN_KEY_CHECKS=0;\nSET SQL_MODE='NO_AUTO_VALUE_ON_ZERO';\n\n");
        foreach (DB::all("SELECT TABLE_NAME t, TABLE_TYPE k FROM information_schema.TABLES WHERE TABLE_SCHEMA=? ORDER BY TABLE_NAME", [$db]) as $t) {
            $table = $t['t'];
            if ($t['k'] !== 'BASE TABLE') {
                continue;
            }
            $create = DB::one("SHOW CREATE TABLE `$table`")['Create Table'];
            $w("DROP TABLE IF EXISTS `$table`;\n$create;\n\n");
            $stmt = $pdo->query("SELECT * FROM `$table`", \PDO::FETCH_NUM);
            $batch = [];
            $cols = null;
            while ($row = $stmt->fetch(\PDO::FETCH_ASSOC)) {
                $cols ??= '(`' . implode('`,`', array_keys($row)) . '`)';
                $batch[] = '(' . implode(',', array_map(fn ($v) => $v === null ? 'NULL' : $pdo->quote((string) $v), $row)) . ')';
                if (count($batch) >= 200) {
                    $w("INSERT INTO `$table` $cols VALUES\n" . implode(",\n", $batch) . ";\n");
                    $batch = [];
                }
            }
            if ($batch) {
                $w("INSERT INTO `$table` $cols VALUES\n" . implode(",\n", $batch) . ";\n");
            }
            $w("\n");
        }
        $w("SET FOREIGN_KEY_CHECKS=1;\n-- End of backup\n");
        gzclose($gz);
        rename($path . '.part', $path);
        return $name;
    }

    public static function delete(string $name): void
    {
        if ($p = self::path($name)) {
            unlink($p);
        }
    }

    /** Runs a backup file against the current database. Used by database/restore.php only. */
    public static function restore(string $file, ?callable $progress = null): int
    {
        $pdo = DB::pdo();
        $h = str_ends_with($file, '.gz') ? gzopen($file, 'rb') : fopen($file, 'rb');
        if (!$h) {
            throw new \RuntimeException("Cannot open $file");
        }
        $read = str_ends_with($file, '.gz') ? fn () => gzgets($h) : fn () => fgets($h);
        $buf = '';
        $n = 0;
        $inString = false;
        while (($line = $read()) !== false) {
            if ($buf === '' && (str_starts_with($line, '-- ') || trim($line) === '')) {
                continue;
            }
            $buf .= $line;
            // A statement ends at a semicolon at the end of a line that is not inside a quoted value.
            $inString = self::toggleQuotes($line, $inString);
            if (!$inString && str_ends_with(rtrim($line), ';')) {
                $pdo->exec($buf);
                $buf = '';
                if ($progress && ++$n % 50 === 0) {
                    $progress($n);
                }
            }
        }
        if (trim($buf) !== '') {
            $pdo->exec($buf);
        }
        str_ends_with($file, '.gz') ? gzclose($h) : fclose($h);
        return $n;
    }

    /** Tracks whether a line leaves us inside a single-quoted SQL string (PDO::quote escapes with backslashes). */
    private static function toggleQuotes(string $line, bool $in): bool
    {
        $len = strlen($line);
        for ($i = 0; $i < $len; $i++) {
            $c = $line[$i];
            if ($in && $c === '\\') {
                $i++;
                continue;
            }
            if ($c === "'") {
                $in = !$in;
            }
        }
        return $in;
    }
}

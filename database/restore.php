<?php
// Restores a backup made by database/backup.php or Admin > Platform > Backups.
// This REPLACES every table in the target database. A safety backup of the current data is taken first.
// Usage: php database/restore.php <file.sql.gz> --yes [--database=name] [--no-safety-backup]
if (PHP_SAPI !== 'cli') {
    exit('Run this from the command line.');
}
require dirname(__DIR__) . '/app/bootstrap.php';
use App\Services\BackupService;

$file = null;
foreach (array_slice($argv, 1) as $a) {
    if (str_starts_with($a, '--database=')) {
        $_ENV['DB_DATABASE'] = substr($a, 11); // after bootstrap, which reloads .env
    } elseif (!str_starts_with($a, '--')) {
        $file = $a;
    }
}
if (!$file || !is_file($file)) {
    exit("Usage: php database/restore.php <file.sql.gz> --yes [--database=name]\n");
}
$db = App\Core\Database::value('SELECT DATABASE()');
if (!in_array('--yes', $argv, true)) {
    exit("This replaces all data in database '$db' with the contents of $file.\nRun again with --yes to continue.\n");
}
if (!in_array('--no-safety-backup', $argv, true)) {
    echo 'Safety backup of current data: storage/backups/' . BackupService::create('before-restore') . "\n";
}
echo "Restoring into $db ...\n";
$n = BackupService::restore($file, fn ($i) => print("  $i statements\r"));
echo "\nDone: $n statements run.\n";

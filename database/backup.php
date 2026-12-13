<?php
// Writes a gzipped SQL backup of the whole database to storage/backups.
// Usage: php database/backup.php [--database=name]
if (PHP_SAPI !== 'cli') {
    exit('Run this from the command line.');
}
require dirname(__DIR__) . '/app/bootstrap.php';
foreach ($argv as $a) {
    if (str_starts_with($a, '--database=')) {
        $_ENV['DB_DATABASE'] = substr($a, 11); // after bootstrap, which reloads .env
    }
}
$name = App\Services\BackupService::create('cli');
echo "Backup written: storage/backups/$name (" . number_format(filesize(App\Services\BackupService::path($name)) / 1024, 1) . " KB)\n";

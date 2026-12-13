<?php
$kb = fn (int $b) => num(round($b / 1024, 1), 1) . ' KB';
?>
<div class="page-head">
  <div>
    <h1 class="page-title"><i class="bi bi-toggles" aria-hidden="true"></i> <?= e(__('Platform')) ?></h1>
    <div class="text-body-secondary small"><?= e(__('Settings here apply to every organisation. Only the Super Admin can see this page.')) ?></div>
  </div>
</div>

<nav class="nav nav-pills mb-3 gap-1 small" aria-label="<?= e(__('Sections')) ?>">
  <a class="nav-link border" href="#features"><?= e(__('Features')) ?></a>
  <a class="nav-link border" href="#demo"><?= e(__('Live demo account')) ?></a>
  <a class="nav-link border" href="#backups"><?= e(__('Backups')) ?></a>
</nav>

<form method="post" action="<?= e(url('admin/platform/features')) ?>" class="card mb-4" id="features">
  <?= csrf_field() ?>
  <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
    <h2 class="h6 mb-0"><?= e(__('Features')) ?></h2>
    <button class="btn btn-primary btn-sm"><?= e(__('Save changes')) ?></button>
  </div>
  <div class="card-body">
    <p class="small text-body-secondary"><?= e(__('A feature that is off disappears from menus, its pages and actions are refused on the server, and public pages for it return “not found”. The Super Admin keeps access so data can still be checked.')) ?></p>
    <?php foreach ($groups as $group => $items): ?>
      <h3 class="h6 mt-4 mb-2"><?= e(__($group)) ?></h3>
      <div class="row g-2">
        <?php foreach ($items as $key => $f): ?>
          <div class="col-md-6 col-xl-4">
            <div class="form-check form-switch border rounded p-3 ps-5 h-100">
              <input class="form-check-input" type="checkbox" role="switch" id="f_<?= e($key) ?>" name="features[<?= e($key) ?>]" value="1" <?= $f['enabled'] ? 'checked' : '' ?>>
              <label class="form-check-label fw-semibold" for="f_<?= e($key) ?>"><?= e(__($f['label'])) ?></label>
              <div class="small text-body-secondary"><?= e(__($f['description'])) ?></div>
            </div>
          </div>
        <?php endforeach; ?>
      </div>
    <?php endforeach; ?>
  </div>
</form>

<div class="card mb-4" id="demo">
  <div class="card-header"><h2 class="h6 mb-0"><?= e(__('Live demo account')) ?></h2></div>
  <div class="card-body">
    <p class="small text-body-secondary"><?= e(__('A separate organisation filled with sample farms, flocks, feed, vaccinations, production, sales and expenses. Visitors open it with the “Try the live demo” button on the website. It is read-only, cannot see any other organisation, and has no access to users, roles, settings or this page.')) ?></p>
    <?php if ($demo): ?>
      <dl class="row small mb-3">
        <dt class="col-sm-3"><?= e(__('Organisation')) ?></dt><dd class="col-sm-9"><?= e($demo['org']['name']) ?></dd>
        <dt class="col-sm-3"><?= e(__('Sample data')) ?></dt><dd class="col-sm-9"><?= e(__(':farms farms, :batches flocks, :sales sales invoices', ['farms' => num($demo['farms']), 'batches' => num($demo['batches']), 'sales' => num($demo['sales'])])) ?></dd>
        <dt class="col-sm-3"><?= e(__('Created')) ?></dt><dd class="col-sm-9"><?= e(fdate($demo['org']['created_at'])) ?></dd>
        <dt class="col-sm-3"><?= e(__('Visitor login')) ?></dt><dd class="col-sm-9"><?= $demo['user'] ? e(__('Viewer role, read-only')) : '<span class="text-danger">' . e(__('Missing: rebuild the demo account.')) . '</span>' ?></dd>
        <dt class="col-sm-3"><?= e(__('Website button')) ?></dt><dd class="col-sm-9"><?= App\Services\Features::enabled('demo_login') ? '<span class="badge text-bg-success">' . e(__('On')) . '</span>' : '<span class="badge text-bg-secondary">' . e(__('Off')) . '</span> ' . e(__('Switch on “Live demo login” above.')) ?></dd>
      </dl>
      <div class="d-flex flex-wrap gap-2">
        <form method="post" action="<?= e(url('admin/platform/demo')) ?>" data-confirm="<?= e(__('Delete the demo data and build it again? This takes about a minute.')) ?>"><?= csrf_field() ?><input type="hidden" name="action" value="rebuild"><button class="btn btn-outline-primary btn-sm"><i class="bi bi-arrow-repeat me-1"></i><?= e(__('Rebuild with fresh data')) ?></button></form>
        <form method="post" action="<?= e(url('admin/platform/demo')) ?>" data-confirm="<?= e(__('Delete the demo organisation and all its sample data?')) ?>"><?= csrf_field() ?><input type="hidden" name="action" value="delete"><button class="btn btn-outline-danger btn-sm"><i class="bi bi-trash me-1"></i><?= e(__('Delete demo account')) ?></button></form>
      </div>
    <?php else: ?>
      <form method="post" action="<?= e(url('admin/platform/demo')) ?>"><?= csrf_field() ?><input type="hidden" name="action" value="create"><button class="btn btn-primary btn-sm"><i class="bi bi-plus-lg me-1"></i><?= e(__('Create demo account')) ?></button> <span class="small text-body-secondary ms-2"><?= e(__('Takes about a minute.')) ?></span></form>
    <?php endif; ?>
  </div>
</div>

<div class="card mb-4" id="backups">
  <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
    <h2 class="h6 mb-0"><?= e(__('Backups')) ?></h2>
    <form method="post" action="<?= e(url('admin/platform/backups')) ?>"><?= csrf_field() ?><button class="btn btn-primary btn-sm"><i class="bi bi-database-down me-1"></i><?= e(__('Back up now')) ?></button></form>
  </div>
  <div class="card-body">
    <p class="small text-body-secondary mb-2"><?= e(__('A backup is a compressed copy of the whole database. Download it and keep it somewhere safe, away from this server. To restore, run this on the server (it takes a safety backup first):')) ?></p>
    <pre class="small bg-body-tertiary border rounded p-2 mb-3" dir="ltr"><code>php database/restore.php storage/backups/&lt;file&gt; --yes</code></pre>
    <?php if ($backups): ?>
    <div class="table-responsive">
      <table class="table table-sm align-middle mb-0">
        <thead><tr><th><?= e(__('File')) ?></th><th><?= e(__('Created')) ?></th><th class="text-end"><?= e(__('Size')) ?></th><th class="text-end"><span class="visually-hidden"><?= e(__('Actions')) ?></span></th></tr></thead>
        <tbody>
        <?php foreach ($backups as $b): ?>
          <tr>
            <td class="text-break" dir="ltr"><?= e($b['name']) ?></td>
            <td class="text-nowrap"><?= e(fdate(date('Y-m-d', $b['time'])) . ' ' . date('H:i', $b['time'])) ?></td>
            <td class="text-end text-nowrap"><?= e($kb($b['size'])) ?></td>
            <td class="text-end text-nowrap">
              <a class="btn btn-sm btn-action" href="<?= e(url('admin/platform/backups/' . rawurlencode($b['name']))) ?>" title="<?= e(__('Download')) ?>" aria-label="<?= e(__('Download')) ?>"><i class="bi bi-download"></i></a>
              <form class="d-inline" method="post" action="<?= e(url('admin/platform/backups/' . rawurlencode($b['name']) . '/delete')) ?>" data-confirm="<?= e(__('Delete this record?')) ?>"><?= csrf_field() ?><button class="btn btn-sm btn-action text-danger" title="<?= e(__('Delete')) ?>" aria-label="<?= e(__('Delete')) ?>"><i class="bi bi-trash"></i></button></form>
            </td>
          </tr>
        <?php endforeach; ?>
        </tbody>
      </table>
    </div>
    <?php else: ?>
      <p class="small mb-0"><?= e(__('No backups yet.')) ?></p>
    <?php endif; ?>
  </div>
</div>

<?php
use App\Controllers\Admin\SubmissionController as S;
use App\Core\Request;

$isDemo = $k['types'] === ['demo'];
$active = array_filter(array_diff_key($_GET, ['page' => 1]), fn ($v) => $v !== '');
$manage = can('submissions.manage');
$exportUrl = url("admin/$slug/export") . ($active ? '?' . http_build_query($active) : '');
$typeLabels = ['contact' => 'Contact', 'quote' => 'Quote', 'inquiry' => 'Product inquiry', 'demo' => 'Demo'];
?>
<div class="page-head">
  <div>
    <h1 class="page-title"><i class="bi <?= e($k['icon']) ?>" aria-hidden="true"></i> <?= e($title) ?></h1>
    <div class="text-body-secondary small"><?= e($active ? ($table->total === 1 ? __('1 record matches your filters') : __(':n records match your filters', ['n' => num($table->total)])) : ($table->total === 1 ? __('1 record') : __(':n records', ['n' => num($table->total)]))) ?></div>
  </div>
  <div class="d-flex flex-wrap gap-2">
    <a class="btn btn-outline-secondary btn-sm" href="<?= e($exportUrl) ?>"><i class="bi bi-filetype-csv me-1" aria-hidden="true"></i><?= e(__('Export CSV')) ?></a>
  </div>
</div>
<div class="alert alert-light border small py-2"><i class="bi bi-info-circle me-1" aria-hidden="true"></i><?= e(__('Submissions are stored here only. No email is sent automatically: reply from your own mailbox, then update the status.')) ?></div>

<div class="row g-3 mb-3 sub-stats">
  <div class="col-6 col-md"><a class="stat-chip <?= $filters['status'] === '' ? 'is-active' : '' ?>" href="<?= e(list_url(['status' => null, 'page' => null])) ?>"><span><?= e(__('Total')) ?></span><strong><?= e(num($all)) ?></strong></a></div>
  <?php foreach (S::STATUSES as $s => $label): ?>
    <div class="col-6 col-md"><a class="stat-chip <?= $filters['status'] === $s ? 'is-active' : '' ?>" href="<?= e(list_url(['status' => $s, 'page' => null])) ?>"><span><?= e(__($label)) ?></span><strong><?= e(num($counts[$s])) ?></strong></a></div>
  <?php endforeach; ?>
</div>

<div class="card">
  <form class="filter-bar" method="get">
    <div class="filter-search"><i class="bi bi-search"></i><input class="form-control form-control-sm" type="search" name="q" value="<?= e($table->search) ?>" placeholder="<?= e(__('Search')) ?>" aria-label="<?= e(__('Search')) ?>"></div>
    <select class="form-select form-select-sm filter-input" name="status" aria-label="<?= e(__('Status')) ?>">
      <option value=""><?= e(__(':label: all', ['label' => __('Status')])) ?></option>
      <?php foreach (S::STATUSES as $v => $l): ?><option value="<?= e($v) ?>" <?= $filters['status'] === $v ? 'selected' : '' ?>><?= e(__($l)) ?></option><?php endforeach; ?>
    </select>
    <label class="filter-date"><span><?= e(__('From')) ?></span><input class="form-control form-control-sm" type="date" name="from" value="<?= e($filters['from']) ?>"></label>
    <label class="filter-date"><span><?= e(__('To')) ?></span><input class="form-control form-control-sm" type="date" name="to" value="<?= e($filters['to']) ?>"></label>
    <button class="btn btn-sm btn-primary"><?= e(__('Apply')) ?></button>
    <?php if ($active): ?><a class="btn btn-sm btn-link" href="<?= e(url("admin/$slug")) ?>"><?= e(__('Clear')) ?></a><?php endif; ?>
  </form>

  <?php if ($table->rows): ?>
  <div class="table-responsive">
    <table class="table table-hover align-middle mb-0 data-table">
      <thead><tr>
        <th><?= e(__('Reference')) ?></th>
        <th><?= e(__('Received')) ?></th>
        <th><?= e(__('From')) ?></th>
        <?php if ($isDemo): ?>
          <th><?= e(__('Business or farm name')) ?></th><th><?= e(__('Country')) ?></th><th><?= e(__('Farm type')) ?></th><th class="text-end"><?= e(__('Birds')) ?></th>
        <?php else: ?>
          <th><?= e(__('Type')) ?></th><th><?= e(__('Subject')) ?></th>
        <?php endif; ?>
        <th><?= e(__('Status')) ?></th>
        <th class="text-end"><span class="visually-hidden"><?= e(__('Actions')) ?></span></th>
      </tr></thead>
      <tbody>
      <?php foreach ($table->rows as $row): $link = url("admin/$slug/{$row['id']}"); ?>
        <tr class="<?= $row['is_read'] ? '' : 'fw-semibold' ?>">
          <td class="text-nowrap"><a href="<?= e($link) ?>"><?= e($row['reference']) ?></a><?php if (!$row['is_read']): ?> <span class="badge rounded-pill text-bg-danger"><?= e(__('Unread')) ?></span><?php endif; ?></td>
          <td class="text-nowrap"><?= e(fdate($row['created_at']) . ' ' . substr((string) $row['created_at'], 11, 5)) ?></td>
          <td><?= e($row['name']) ?><div class="small text-body-secondary fw-normal"><?= e($row['email']) ?></div></td>
          <?php if ($isDemo): ?>
            <td><?= e($row['company'] ?? '—') ?></td>
            <td><?= e($row['country'] ?? '—') ?></td>
            <td><?= e(isset(App\Controllers\Site\SiteController::FARM_TYPES[$row['farm_type'] ?? '']) ? __(App\Controllers\Site\SiteController::FARM_TYPES[$row['farm_type']]) : '—') ?></td>
            <td class="text-end"><?= $row['bird_count'] !== null && $row['bird_count'] !== '' ? e(num((int) $row['bird_count'])) : '—' ?></td>
          <?php else: ?>
            <td><?= e(__($typeLabels[$row['message_type']] ?? $row['message_type'])) ?></td>
            <td class="text-truncate" style="max-width:22rem"><?= e($row['subject'] ?: '—') ?></td>
          <?php endif; ?>
          <td><span class="badge <?= e(S::STATUS_BADGE[$row['status']] ?? 'text-bg-secondary') ?>"><?= e(__(S::STATUSES[$row['status']] ?? $row['status'])) ?></span></td>
          <td class="text-end text-nowrap actions">
            <a class="btn btn-sm btn-action" href="<?= e($link) ?>" title="<?= e(__('View')) ?>" aria-label="<?= e(__('View')) ?>"><i class="bi bi-eye"></i></a>
            <?php if ($manage): ?><form class="d-inline" method="post" action="<?= e(url("admin/$slug/{$row['id']}/delete")) ?>" data-confirm="<?= e(__('Delete this record?')) ?>"><?= csrf_field() ?><button class="btn btn-sm btn-action text-danger" title="<?= e(__('Delete')) ?>" aria-label="<?= e(__('Delete')) ?>"><i class="bi bi-trash"></i></button></form><?php endif; ?>
          </td>
        </tr>
      <?php endforeach; ?>
      </tbody>
    </table>
  </div>
  <?= App\Core\View::capture('components/pagination', ['table' => $table]) ?>
  <?php else: ?>
    <div class="empty-state">
      <i class="bi <?= e($k['icon']) ?>" aria-hidden="true"></i>
      <?php if ($active): ?>
        <p><?= e(__('Nothing matches these filters.')) ?></p><a class="btn btn-sm btn-outline-secondary" href="<?= e(url("admin/$slug")) ?>"><?= e(__('Clear filters')) ?></a>
      <?php else: ?>
        <p><?= e(__('No records yet.')) ?></p>
      <?php endif; ?>
    </div>
  <?php endif; ?>
</div>

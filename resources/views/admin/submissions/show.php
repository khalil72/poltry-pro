<?php
use App\Controllers\Admin\SubmissionController as S;
use App\Controllers\Site\SiteController;

$isDemo = $row['message_type'] === 'demo';
$typeLabels = ['contact' => 'Contact', 'quote' => 'Quote', 'inquiry' => 'Product inquiry', 'demo' => 'Demo'];
$stamp = fn ($v) => $v ? fdate($v) . ' ' . substr((string) $v, 11, 5) : '—';
$langs = App\Core\I18n::locales();
$details = [
    'Reference' => $row['reference'],
    'Received' => $stamp($row['created_at']),
    'Type' => __($typeLabels[$row['message_type']] ?? $row['message_type']),
    'Full name' => $row['name'],
    'Business or farm name' => $isDemo ? $row['company'] : null,
    'Phone number' => $row['phone'],
    'Country' => $row['country'],
    'Farm type' => $isDemo && isset(SiteController::FARM_TYPES[$row['farm_type'] ?? '']) ? __(SiteController::FARM_TYPES[$row['farm_type']]) : null,
    'Number of birds' => $isDemo && $row['bird_count'] !== null && $row['bird_count'] !== '' ? num((int) $row['bird_count']) : null,
    'Subject' => $row['subject'],
    'Product' => $product,
    'Language' => isset($langs[$row['locale'] ?? '']) ? $langs[$row['locale']]['native'] : $row['locale'],
];
?>
<div class="page-head">
  <div>
    <h1 class="page-title"><i class="bi <?= e($k['icon']) ?>" aria-hidden="true"></i> <?= e($row['reference']) ?></h1>
    <div class="text-body-secondary small"><?= e(__($k['singular'])) ?> · <span class="badge <?= e(S::STATUS_BADGE[$row['status']] ?? 'text-bg-secondary') ?>"><?= e(__(S::STATUSES[$row['status']] ?? $row['status'])) ?></span></div>
  </div>
  <div class="d-flex gap-2">
    <a class="btn btn-outline-secondary btn-sm" href="<?= e(url("admin/$slug")) ?>"><i class="bi bi-arrow-left me-1"></i><?= e(__('Back to :list', ['list' => lc(__($k['title']))])) ?></a>
    <a class="btn btn-primary btn-sm" href="mailto:<?= e($row['email']) ?>?subject=<?= rawurlencode('Re: ' . ($row['subject'] ?: $row['reference'])) ?>"><i class="bi bi-reply me-1"></i><?= e(__('Reply by email')) ?></a>
  </div>
</div>

<div class="row g-3">
  <div class="col-lg-7">
    <div class="card mb-3"><div class="card-body">
      <dl class="row mb-0">
        <?php foreach ($details as $label => $value): if ($value === null || $value === '') { continue; } ?>
          <dt class="col-sm-4"><?= e(__($label)) ?></dt><dd class="col-sm-8"><?= e($value) ?></dd>
        <?php endforeach; ?>
        <dt class="col-sm-4"><?= e(__('Email address')) ?></dt><dd class="col-sm-8"><a href="mailto:<?= e($row['email']) ?>" dir="ltr"><?= e($row['email']) ?></a></dd>
      </dl>
    </div></div>
    <div class="card"><div class="card-body">
      <h2 class="h6 text-body-secondary"><?= e(__('Message')) ?></h2>
      <div style="white-space:pre-wrap" dir="auto"><?= $row['message'] !== '' && $row['message'] !== null ? e($row['message']) : '<span class="text-body-secondary">' . e(__('No message.')) . '</span>' ?></div>
    </div></div>
  </div>
  <div class="col-lg-5">
    <div class="card"><div class="card-body">
      <h2 class="h6"><?= e(__('Follow-up')) ?></h2>
      <?php if (can('submissions.manage')): ?>
      <form method="post" action="<?= e(url("admin/$slug/{$row['id']}")) ?>">
        <?= csrf_field() ?>
        <div class="mb-3"><label class="form-label" for="s_status"><?= e(__('Status')) ?></label>
          <select class="form-select" id="s_status" name="status">
            <?php foreach (S::STATUSES as $v => $l): ?><option value="<?= e($v) ?>" <?= $row['status'] === $v ? 'selected' : '' ?>><?= e(__($l)) ?></option><?php endforeach; ?>
          </select>
        </div>
        <div class="mb-3"><label class="form-label" for="s_notes"><?= e(__('Internal notes')) ?></label>
          <textarea class="form-control" id="s_notes" name="internal_notes" rows="6" maxlength="10000" aria-describedby="s_notes_help"><?= e((string) $row['internal_notes']) ?></textarea>
          <div class="form-text" id="s_notes_help"><?= e(__('Only your team can see these notes.')) ?></div>
        </div>
        <button class="btn btn-primary"><?= e(__('Save changes')) ?></button>
      </form>
      <?php else: ?>
        <p class="mb-1"><?= e(__('Internal notes')) ?>:</p><p style="white-space:pre-wrap"><?= e((string) $row['internal_notes'] ?: '—') ?></p>
      <?php endif; ?>
      <hr>
      <dl class="row small mb-0 text-body-secondary">
        <dt class="col-6"><?= e(__('Status changed')) ?></dt><dd class="col-6"><?= e($stamp($row['status_updated_at'])) ?></dd>
        <dt class="col-6"><?= e(__('Last updated by')) ?></dt><dd class="col-6"><?= e($handler ?: '—') ?></dd>
      </dl>
    </div></div>
  </div>
</div>

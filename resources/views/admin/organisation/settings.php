<?php
use App\Services\OrganisationService;

$manage = can('settings.manage');
$countries = ['' => __('Not set'), 'GB' => __('United Kingdom'), 'SA' => __('Saudi Arabia'), 'AE' => __('United Arab Emirates'), 'PK' => __('Pakistan'), 'IN' => __('India'), 'US' => __('United States'), 'ES' => __('Spain'), 'FR' => __('France')];
$v = fn ($k) => old($k, $org[$k] ?? '');
?>
<div class="page-head"><h1 class="page-title"><i class="bi bi-building-gear"></i> <?= e($title) ?></h1></div>
<form method="post" action="<?= e(url('admin/organisation')) ?>" data-once class="card"><div class="card-body">
  <?= csrf_field() ?>
  <div class="row g-3">
    <div class="col-md-6"><label class="form-label" for="o_name"><?= e(__('Organisation name')) ?></label><input class="form-control" id="o_name" name="name" value="<?= e($v('name')) ?>" required maxlength="160" <?= $manage ? '' : 'disabled' ?>></div>
    <div class="col-md-6"><label class="form-label" for="o_country"><?= e(__('Country')) ?></label><select class="form-select" id="o_country" name="country" <?= $manage ? '' : 'disabled' ?>><?php foreach ($countries as $c => $l): ?><option value="<?= e($c) ?>" <?= (string) $v('country') === $c ? 'selected' : '' ?>><?= e($l) ?></option><?php endforeach; ?></select></div>
    <div class="col-md-6"><label class="form-label" for="o_cur"><?= e(__('Accounting currency')) ?></label><select class="form-select" id="o_cur" name="currency" <?= $manage ? '' : 'disabled' ?>><?php foreach (OrganisationService::CURRENCIES as $c => $l): ?><option value="<?= e($c) ?>" <?= $v('currency') === $c ? 'selected' : '' ?>><?= e(__($l)) ?></option><?php endforeach; ?></select>
      <div class="form-text"><?= e(__('Every amount you record is in this currency. Changing it does not convert amounts already recorded.')) ?></div></div>
    <div class="col-md-6"><label class="form-label" for="o_loc"><?= e(__('Default language and formats')) ?></label><select class="form-select" id="o_loc" name="locale" <?= $manage ? '' : 'disabled' ?>><?php foreach ($locales as $c => $l): ?><option value="<?= e($c) ?>" <?= $v('locale') === $c ? 'selected' : '' ?>><?= e($l['native']) ?></option><?php endforeach; ?></select>
      <div class="form-text"><?= e(__('Used for new users. Each person can still choose their own language.')) ?></div></div>
    <div class="col-md-3"><label class="form-label" for="o_tax"><?= e(__('Default sales tax (%)')) ?></label><input class="form-control" type="number" step="0.001" min="0" id="o_tax" name="default_tax_rate" value="<?= e($v('default_tax_rate')) ?>" <?= $manage ? '' : 'disabled' ?>></div>
    <div class="col-md-3"><label class="form-label" for="o_mort"><?= e(__('Mortality alert above (%)')) ?></label><input class="form-control" type="number" step="0.01" min="0" id="o_mort" name="mortality_alert_pct" value="<?= e($v('mortality_alert_pct')) ?>" <?= $manage ? '' : 'disabled' ?>></div>
    <div class="col-md-3"><label class="form-label" for="o_vac"><?= e(__('Vaccination reminder (days ahead)')) ?></label><input class="form-control" type="number" min="0" id="o_vac" name="vaccination_reminder_days" value="<?= e($v('vaccination_reminder_days')) ?>" <?= $manage ? '' : 'disabled' ?>></div>
    <div class="col-md-3"><label class="form-label" for="o_exp"><?= e(__('Medicine expiry alert (days ahead)')) ?></label><input class="form-control" type="number" min="0" id="o_exp" name="expiry_alert_days" value="<?= e($v('expiry_alert_days')) ?>" <?= $manage ? '' : 'disabled' ?>></div>
  </div>
  <?php if ($manage): ?><button class="btn btn-primary mt-4"><i class="bi bi-check-lg me-1"></i><?= e(__('Save changes')) ?></button><?php endif; ?>
</div></form>

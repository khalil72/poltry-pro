<?php
use App\Services\Features;
use App\Services\Lookup;

$money = can('finance.view');
$charts = Features::enabled('dashboard_charts');
$card = fn (string $id, string $title, string $sub, string $aria, string $col = 'col-lg-6') =>
    '<div class="' . $col . '"><div class="card chart-card"><div class="card-header">' . e(__($title)) . ($sub !== '' ? ' <span class="chart-sub">' . e(__($sub)) . '</span>' : '') . '</div><div class="card-body"><canvas id="' . $id . '" role="img" aria-label="' . e(__($aria)) . '"></canvas></div></div></div>';
?>
<div class="page-head">
  <div><h1 class="page-title"><?= e(__('Dashboard')) ?></h1><div class="small text-body-secondary"><?= e(__('Live figures from your farm records.')) ?></div></div>
</div>
<form class="card mb-3" id="dashFilters"><div class="filter-bar border-0">
  <label class="filter-date"><span><?= e(__('From')) ?></span><input class="form-control form-control-sm" type="date" name="from" value="<?= e($from) ?>"></label>
  <label class="filter-date"><span><?= e(__('To')) ?></span><input class="form-control form-control-sm" type="date" name="to" value="<?= e($to) ?>"></label>
  <select class="form-select form-select-sm filter-input" name="farm_id" aria-label="<?= e(__('Farm')) ?>"><option value=""><?= e(__('All farms')) ?></option><?php foreach (Lookup::options('farms') as $o): ?><option value="<?= e($o['value']) ?>"><?= e($o['label']) ?></option><?php endforeach; ?></select>
  <button class="btn btn-sm btn-primary"><?= e(__('Apply')) ?></button>
  <span class="small text-body-secondary ms-auto" id="dashStatus" role="status"></span>
</div></form>
<div class="stat-grid mb-4" id="statGrid" data-url="<?= e(url('admin/dashboard/data')) ?>" data-money="<?= $money ? '1' : '0' ?>"
  data-i18n="<?= e(json_encode([
      'loading' => __('Loading…'), 'failed' => __('The figures could not be loaded: :error'),
      'Revenue' => __('Revenue'), 'Operating expenses' => __('Operating expenses'), 'Direct costs' => __('Direct costs'), 'Sales' => __('Sales'), 'Purchases' => __('Purchases'),
      'Good eggs' => __('Good eggs'), 'Damaged and broken' => __('Damaged and broken'), 'Dead birds' => __('Dead birds'), 'Feed used (kg)' => __('Feed used (kg)'),
      'Birds placed' => __('Birds placed'), 'Birds now' => __('Birds now'),
      ':n good eggs in stock' => __(':n good eggs in stock'),
      'Active batches' => __('Active batches'),
      'Active batches: dead ÷ initial birds' => __('Active batches: dead ÷ initial birds'),
      'Customers' => __('Customers'),
      'Eggs today' => __('Eggs today'),
      'Feed stock' => __('Feed stock'),
      'In selected period' => __('In selected period'),
      'In selected period, before tax' => __('In selected period, before tax'),
      'Mortality rate' => __('Mortality rate'),
      'Net profit' => __('Net profit'),
      'Operating. Direct costs: :n' => __('Operating. Direct costs: :n'),
      'Suppliers' => __('Suppliers'),
      'Total birds' => __('Total birds'),
      'Total expenses' => __('Total expenses'),
      'Total farms' => __('Total farms'),
      'Total sales' => __('Total sales'),
      'Total sheds' => __('Total sheds'),
  ], JSON_UNESCAPED_UNICODE)) ?>"></div>
<?php if ($charts): ?>
<div class="row g-3">
  <?php if ($money): ?>
    <?= $card('cRevenue', 'Monthly revenue', '', 'Bar chart of revenue per month') ?>
    <?= $card('cExpenses', 'Monthly expenses', '', 'Stacked bar chart of operating expenses and direct costs per month') ?>
    <?= $card('cSalesPurchases', 'Sales and purchases', '', 'Bar chart comparing sales and purchases per month') ?>
  <?php endif; ?>
  <?= $card('cEggs', 'Egg production', 'per day', 'Line chart of eggs collected per day') ?>
  <?= $card('cMortality', 'Bird mortality', 'birds per month', 'Bar chart of dead birds per month') ?>
  <?= $card('cFeed', 'Feed consumption', 'kg per month', 'Bar chart of feed used per month') ?>
  <?= $card('cBatches', 'Batch performance', 'birds placed and birds now, active batches', 'Bar chart comparing initial and current birds for each active batch', 'col-12') ?>
</div>
<?php endif; ?>
<?php if (can('reports.view') || can('reports_financial.view')): ?><p class="small text-body-secondary mt-3"><?= __h('Want these figures as a table? See :link.', ['link' => '<a href="' . e(url('admin/reports')) . '">' . e(__('Reports')) . '</a>']) ?></p><?php endif; ?>

<?php $kv = fn ($l, $v) => App\Core\View::capture('admin/partials/kv', ['label' => $l, 'value' => $v]); $showMoney = can('finance.view'); ?>
<div class="kv-grid mb-4">
  <?= $kv(__('Batch ID'), e($row['batch_code'])) ?><?= $kv(__('Farm'), e($row['farm_name'])) ?><?= $kv(__('Type / breed'), e(label_of($row['batch_type'])) . ($row['breed'] ? ' · ' . e($row['breed']) : '')) ?><?= $kv(__('Status'), status_badge($row['status'])) ?>
  <?= $kv(__('Age'), e($perf['age_days']) . ' days') ?><?= $kv(__('Current birds'), '<strong>' . e(num($perf['current'])) . '</strong>') ?><?= $kv(__('Mortality'), e(num($perf['dead'])) . ' (' . e($perf['mortality_pct']) . '%)') ?><?= $kv(__('Feed used'), e(num($perf['feed_kg'])) . ' kg') ?>
  <?php if ($perf['avg_weight_g']): ?><?= $kv(__('Average weight'), e(num($perf['avg_weight_g'])) . ' g <small class="text-body-secondary">' . e(fdate($perf['weighed_on'])) . '</small>') ?><?php endif; ?>
  <?php if ($perf['fcr'] && $row['batch_type'] === 'broiler'): ?><?= $kv(__('Estimated FCR'), e(num($perf['fcr'], 2))) ?><?php endif; ?>
</div>
<div class="row g-4 mb-4">
  <div class="col-lg-5"><div class="card h-100"><div class="card-header"><?= e(__('Bird count')) ?></div><div class="card-body">
    <table class="table table-sm mb-0">
      <tr><td><?= e(__('Opening birds')) ?></td><td class="text-end"><?= e(num($perf['opening'])) ?></td></tr>
      <tr><td><?= e(__('+ Purchases')) ?></td><td class="text-end"><?= e(num($perf['purchased'])) ?></td></tr>
      <tr><td><?= e(__('+ Transfers in')) ?></td><td class="text-end"><?= e(num($perf['transfers_in'])) ?></td></tr>
      <tr><td><?= e(__('− Transfers out')) ?></td><td class="text-end"><?= e(num($perf['transfers_out'])) ?></td></tr>
      <tr><td><?= e(__('− Mortality')) ?></td><td class="text-end"><?= e(num($perf['dead'])) ?></td></tr>
      <tr><td><?= e(__('− Sales')) ?></td><td class="text-end"><?= e(num($perf['sold'])) ?></td></tr>
      <tr><td><?= e(__('+ Stock increases')) ?></td><td class="text-end"><?= e(num($perf['adjust_in'])) ?></td></tr>
      <tr><td><?= e(__('− Approved reductions')) ?></td><td class="text-end"><?= e(num($perf['reductions'])) ?></td></tr>
      <tr class="fw-bold"><td><?= e(__('Current birds')) ?></td><td class="text-end"><?= e(num($perf['current'])) ?></td></tr>
    </table>
    <?php if ($flocks): ?><div class="small text-body-secondary mt-3"><?= e(__('Now in:')) ?> <?= e(implode(', ', array_map(fn ($f) => $f['shed_name'] . ' (' . num($f['quantity']) . ')', $flocks))) ?></div><?php endif; ?>
  </div></div></div>
  <?php if ($showMoney): ?>
  <div class="col-lg-7"><div class="card h-100"><div class="card-header"><?= e(__('Batch profit and loss')) ?></div><div class="card-body">
    <table class="table table-sm mb-0">
      <tr><td><?= e(__('Revenue')) ?><?= $perf['eggs_good'] ? ' (birds and eggs)' : '' ?></td><td class="text-end"><?= e(money($perf['revenue'])) ?></td></tr>
      <tr><td><?= e(__('− Bird purchase cost')) ?></td><td class="text-end"><?= e(money($perf['bird_cost'])) ?></td></tr>
      <tr><td><?= e(__('− Feed consumed')) ?></td><td class="text-end"><?= e(money($perf['feed_cost'])) ?></td></tr>
      <tr><td><?= e(__('− Medicine and vaccines')) ?></td><td class="text-end"><?= e(money($perf['medicine_cost'])) ?></td></tr>
      <tr><td><?= e(__('− Expenses charged to this batch')) ?></td><td class="text-end"><?= e(money($perf['other_cost'])) ?></td></tr>
      <tr class="fw-bold <?= $perf['profit'] < 0 ? 'text-danger' : 'text-success' ?>"><td><?= e($perf['profit'] < 0 ? __('Loss to date') : __('Profit to date')) ?></td><td class="text-end"><?= e(money($perf['profit'])) ?></td></tr>
    </table>
    <?php if ($perf['eggs_total']): ?><div class="small text-body-secondary mt-3"><?= e(__(':total eggs collected, :good good.', ['total' => num($perf['eggs_total']), 'good' => num($perf['eggs_good'])])) ?></div><?php endif; ?>
    <?php if ($perf['current'] > 0): ?><div class="small text-body-secondary mt-1"><?= e(__('The :n birds still in stock are not valued here, so this improves as they are sold.', ['n' => num($perf['current'])])) ?></div><?php endif; ?>
  </div></div></div>
  <?php endif; ?>
</div>
<div class="row g-4">
  <div class="col-lg-7"><div class="card"><div class="card-header"><?= e(__('Recent bird transactions')) ?></div><div class="table-responsive"><table class="table table-sm mb-0"><thead><tr><th><?= e(__('Date')) ?></th><th><?= e(__('Type')) ?></th><th><?= e(__('Shed')) ?></th><th class="text-end"><?= e(__('Change')) ?></th><th class="text-end"><?= e(__('Shed balance')) ?></th></tr></thead><tbody>
    <?php foreach ($history as $h): ?><tr><td><?= e(fdate($h['txn_date'])) ?></td><td><?= e(label_of($h['txn_type'])) ?><?= $h['reversal_of'] ? ' (reversal)' : '' ?></td><td><?= e($h['shed_name']) ?></td><td class="text-end <?= $h['quantity'] < 0 ? 'text-danger' : 'text-success' ?>"><?= $h['quantity'] > 0 ? '+' : '' ?><?= e(num($h['quantity'])) ?></td><td class="text-end"><?= e(num($h['balance_after'])) ?></td></tr><?php endforeach; ?>
  </tbody></table></div></div></div>
  <div class="col-lg-5"><div class="card"><div class="card-header"><?= e(__('Vaccinations')) ?></div><div class="table-responsive"><table class="table table-sm mb-0"><thead><tr><th><?= e(__('Due')) ?></th><th><?= e(__('Vaccination')) ?></th><th><?= e(__('Status')) ?></th></tr></thead><tbody>
    <?php foreach ($vaccinations as $v): ?><tr><td><?= e(fdate($v['scheduled_date'])) ?></td><td><?= e($v['vaccine_name']) ?></td><td><?= status_badge($v['status']) ?></td></tr><?php endforeach; ?>
    <?php if (!$vaccinations): ?><tr><td colspan="3" class="text-body-secondary"><?= e(__('None scheduled.')) ?></td></tr><?php endif; ?>
  </tbody></table></div></div></div>
</div>

<?php
use App\Core\View;

$solutions = [
    ['bi-feather', __('Broiler farms'), __('Short cycles leave little room for mistakes. PoultryPro tracks each batch from placement to the final sale, so you can see how it is doing while there is still time to act.'), [
        __('Daily feed and mortality per shed'), __('Weekly weighings with uniformity and estimated feed conversion'), __('Vaccinations scheduled by bird age'), __('Batch profit and loss once the birds are sold'),
    ], 'batch.jpg', __('Batch page with bird count and profit and loss')],
    ['bi-egg', __('Layer and egg farms'), __('Laying flocks are kept for many months, so small daily losses add up. Record collections every day and watch production per flock.'), [
        __('Good, damaged and broken eggs per flock, every day'), __('Egg stock that follows collections, sales and breakages'), __('Egg sales on printed invoices, with customer balances'), __('Daily production charts on the dashboard'),
    ], 'eggs.jpg', __('Egg production records by flock')],
    ['bi-diagram-3', __('Multi-farm businesses'), __('When you run several farms, you need each site\'s figures and the whole business in one view.'), [
        __('Several farms in one organisation, each with its own sheds'), __('Managers and staff limited to their own farms'), __('Dashboard and reports filtered by farm, or for the whole business'), __('Birds moved between sheds and farms with capacity checks'),
    ], 'dashboard.jpg', __('Dashboard filtered by farm')],
    ['bi-calculator', __('Owners and accountants'), __('Get the financial picture without retyping figures from the farm.'), [
        __('Purchases, sales, expenses and salaries in one ledger'), __('Customer and supplier balances, with statements of account'), __('Profit and loss by period, farm and batch'), __('Cash and bank balances, and PDF or Excel exports for your accountant'),
    ], 'reports.jpg', __('Profit and loss report')],
];
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Solutions'), 'title' => __('Poultry farming solutions for the way you farm'), 'lead' => __('The same platform, used differently by broiler growers, egg producers, multi-farm businesses and the people who manage their money.')]) ?>
<?php foreach ($solutions as $i => [$icon, $t, $d, $points, $img, $alt]): ?>
<section class="sec area <?= $i % 2 ? 'area-flip sec-tint' : '' ?>">
  <div class="container-xl area-grid">
    <div class="area-copy">
      <span class="feature-icon"><i class="bi <?= e($icon) ?>" aria-hidden="true"></i></span>
      <h2 class="sec-title"><?= e($t) ?></h2>
      <p class="lead-text"><?= e($d) ?></p>
      <ul class="check-list"><?php foreach ($points as $p): ?><li><?= e($p) ?></li><?php endforeach; ?></ul>
    </div>
    <div class="area-visual"><?= View::capture('website/partials/screen', ['file' => $img, 'alt' => $alt]) ?></div>
  </div>
</section>
<?php endforeach; ?>
<?= View::capture('website/partials/cta') ?>

<?php
use App\Core\View;

$currency = setting('price_currency', 'GBP');
$plans = [
    ['starter', __('Starter'), __('For a single farm getting its records in order.'), __('Suggested for 1 farm and up to 5 users'), [
        __('Farms, sheds, batches and bird stock'), __('Feed, eggs, weights and mortality'), __('Vaccination and medicine records'), __('Purchases, sales and expenses'), __('Dashboard and all 15 reports'),
    ]],
    ['professional', __('Professional'), __('For growing businesses with several farms and a team.'), __('Suggested for up to 5 farms and 20 users'), [
        __('Everything in Starter'), __('Several farms in one organisation'), __('Roles for managers, supervisors, veterinarians and accountants'), __('Staff limited to their own farms'), __('Profit and loss by farm and batch'),
    ]],
    ['enterprise', __('Enterprise'), __('For larger groups that need room to grow.'), __('For more farms and users'), [
        __('Everything in Professional'), __('As many farms and users as you need'), __('Several organisations, if you run separate businesses'), __('Setup planned with you during your quote'),
    ]],
];
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Pricing'), 'title' => __('Plans that grow with your farms'), 'lead' => __('Every plan includes the full software. Plans differ in how many farms and users they are meant for. Request a quote and we will reply with a price for your business.')]) ?>
<section class="sec">
  <div class="container-xl">
    <div class="plan-grid">
      <?php foreach ($plans as $i => [$key, $name, $desc, $size, $items]):
          $price = trim(setting('price_' . $key)); ?>
        <div class="plan <?= $i === 1 ? 'plan-featured' : '' ?>">
          <?php if ($i === 1): ?><span class="plan-tag"><?= e(__('Recommended for growing farms')) ?></span><?php endif; ?>
          <h2><?= e($name) ?></h2>
          <p class="plan-desc"><?= e($desc) ?></p>
          <p class="plan-price"><?php if ($price !== '' && is_numeric($price)): ?><span class="amount"><?= e($currency . ' ' . num($price, (float) $price == (int) $price ? 0 : 2)) ?></span> <span class="per"><?= e(__('per month')) ?></span><?php else: ?><span class="on-request"><?= e(__('Price on request')) ?></span><?php endif; ?></p>
          <p class="plan-size"><?= e($size) ?></p>
          <ul class="check-list"><?php foreach ($items as $it): ?><li><?= e($it) ?></li><?php endforeach; ?></ul>
          <a class="btn <?= $i === 1 ? 'btn-brand' : 'btn-outline' ?> w-100" href="<?= e(demo_url('?intent=start')) ?>"><?= e(__('Request a quote')) ?></a>
        </div>
      <?php endforeach; ?>
    </div>
    <p class="fine-print"><?= e(__('The farm and user numbers are guidance to help you choose. Your quote confirms what is included and the price.')) ?></p>
  </div>
</section>
<section class="sec sec-tint"><div class="container-xl faq-wrap">
  <div><h2 class="sec-title"><?= e(__('Pricing questions')) ?></h2></div>
  <?= View::capture('website/partials/faq_list', ['faqs' => [
      [__('Is every feature included in every plan?'), __('Yes. All plans include the full software. Plans differ in the number of farms and users they are designed for.')],
      [__('Which currencies can I pay in?'), __('Ask in your quote request. Your accounts inside PoultryPro can be kept in GBP, SAR, AED, PKR or USD.')],
      [__('Can I change plan later?'), __('Yes. Tell us when your farms or team grow and we will update your plan.')],
  ]]) ?>
</div></section>
<?= View::capture('website/partials/cta') ?>

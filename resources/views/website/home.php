<?php
use App\Core\View;

$features = [
    ['bi-collection', __('Flocks and batches'), __('Place batches in sheds, follow their age, and see live bird counts that update with every entry.')],
    ['bi-basket', __('Feed'), __('Record purchases in bags or kilograms, daily use per flock, and wastage. Low stock is flagged before you run out.')],
    ['bi-egg', __('Eggs'), __('Daily collections split into good, damaged and broken eggs, with stock that rises with collections and falls with sales.')],
    ['bi-speedometer', __('Weights'), __('Sample weighings with average, range and uniformity, plus an estimated feed conversion ratio for broilers.')],
    ['bi-shield-plus', __('Health and vaccination'), __('A vaccination programme that schedules each batch automatically, treatment records and medicine expiry alerts.')],
    ['bi-receipt', __('Sales and purchases'), __('Invoices and purchase orders that move stock and money together, with printable PDF documents.')],
    ['bi-graph-up-arrow', __('Profit and loss'), __('Profit worked out from what you actually bought, used and sold, by farm and by batch.')],
    ['bi-people', __('Roles and permissions'), __('Owners, managers, supervisors, veterinarians, accountants and staff each see only what they need.')],
];
$areas = [
    ['farm', __('Farm management'), __('Every farm, shed and batch in one place.'), [__('Multiple farms, each with its own sheds and capacity limits'), __('Batches tracked from placement to sale, with age in days'), __('Bird transfers between sheds, with capacity checked first'), __('A full history behind every bird count')], 'batch.jpg', __('Batch page showing bird count, mortality, feed used and batch profit')],
    ['production', __('Production management'), __('Eggs and growth, recorded where the work happens.'), [__('Daily egg collection by flock: good, damaged and broken'), __('Egg stock that updates with every collection and sale'), __('Sample weighings with uniformity and estimated FCR'), __('Mortality by cause, with alerts when it climbs')], 'eggs.jpg', __('Egg production records listed by date, farm, shed and batch')],
    ['feed', __('Feed management'), __('Know what each flock eats and what it costs.'), [__('Feed bought in bags, tonnes or kilograms and stored in kilograms'), __('Daily consumption and wastage per flock'), __('Average cost per kilogram, updated with each delivery'), __('Low-stock alerts per farm and product')], 'feed.jpg', __('Feed stock by farm and product, with cost per kilogram and low-stock alerts')],
    ['health', __('Health and vaccination management'), __('Stay ahead of vaccinations and treatments.'), [__('A vaccination programme applied to each new batch'), __('Reminders for doses due and overdue'), __('Treatment history with the veterinarian\'s name'), __('Medicine stock by lot, used in order of expiry')], 'vaccinations.jpg', __('Vaccination schedule with due dates and status for each batch')],
    ['analytics', __('Farm analytics'), __('Numbers you can trust, because they come from your records.'), [__('A dashboard of birds, eggs, feed, sales and profit'), __('15 reports, from mortality to profit and loss'), __('Filters by date, farm, batch, customer and supplier'), __('Downloads as PDF or Excel, or print')], 'dashboard.jpg', __('Farm dashboard with revenue, expenses, egg production and mortality charts')],
];
$benefits = [
    ['bi-eye', __('See problems early'), __('Mortality alerts, overdue vaccinations and low feed show up on the dashboard instead of being found too late.')],
    ['bi-calculator', __('Know your real costs'), __('Feed, medicine and bird costs are charged when they are used, so each batch shows what it really earned.')],
    ['bi-journal-check', __('One record instead of many'), __('A single entry updates stock, costs and reports, replacing scattered notebooks and spreadsheets.')],
    ['bi-shield-lock', __('Control who sees what'), __('Staff see only their farms and tasks. Money stays with the people who manage it.')],
];
?>
<section class="hero">
  <div class="container-xl">
    <div class="hero-copy">
      <p class="eyebrow"><?= e(__('Poultry farm management software')) ?></p>
      <h1><?= e(__('Manage Your Poultry Farm Smarter with One Powerful Platform.')) ?></h1>
      <p class="hero-sub"><?= e(__('Monitor flock performance, manage feed consumption, track production, control expenses, and make smarter farm management decisions with one powerful platform.')) ?></p>
      <div class="hero-cta">
        <a class="btn btn-brand btn-lg" href="<?= e(demo_url()) ?>"><?= e(__('Request a Demo')) ?></a>
        <?php if (App\Controllers\Site\SiteController::demoAvailable()): ?><?= App\Core\View::capture('website/partials/demo_button', ['btn' => 'btn-outline btn-lg']) ?><?php else: ?><a class="btn btn-outline btn-lg" href="<?= e(lurl('features')) ?>"><?= e(__('Explore Features')) ?></a><?php endif; ?>
        <a class="link-arrow" href="<?= e(demo_url('?intent=start')) ?>"><?= e(__('Get Started')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
      </div>
      <ul class="hero-points">
        <li><i class="bi bi-check2" aria-hidden="true"></i><?= e(__('Broiler, layer and multi-farm operations')) ?></li>
        <li><i class="bi bi-check2" aria-hidden="true"></i><?= e(__('7 languages, including Arabic and Urdu')) ?></li>
        <li><i class="bi bi-check2" aria-hidden="true"></i><?= e(__('GBP, SAR, AED, PKR and USD accounting')) ?></li>
      </ul>
    </div>
    <div class="hero-visual">
      <?= View::capture('website/partials/screen', ['file' => 'dashboard.jpg', 'alt' => __('PoultryPro dashboard with farm figures and charts'), 'eager' => true, 'class' => 'screen-hero']) ?>
      <figure class="phone" aria-hidden="true"><img src="<?= e(asset('images/screens/mobile.jpg')) ?>" alt="" width="390" height="780" loading="lazy"></figure>
    </div>
  </div>
</section>

<section class="sec overview">
  <div class="container-xl">
    <div class="overview-grid">
      <div><h2 class="sec-title"><?= e(__('One system, from placement to profit')) ?></h2></div>
      <p class="lead-text"><?= e(__('PoultryPro connects the daily work on your farm with the business behind it. When staff record feed, eggs, weights or mortality, stock levels, batch costs and reports update straight away, so managers and owners always look at the same numbers.')) ?></p>
    </div>
  </div>
</section>

<section class="sec sec-tint" id="features">
  <div class="container-xl">
    <div class="sec-head"><p class="eyebrow"><?= e(__('Feature highlights')) ?></p><h2 class="sec-title"><?= e(__('Everything a poultry farm records, in one place')) ?></h2></div>
    <div class="feature-grid">
      <?php foreach ($features as [$icon, $t, $d]): ?>
        <div class="feature"><span class="feature-icon"><i class="bi <?= e($icon) ?>" aria-hidden="true"></i></span><h3><?= e($t) ?></h3><p><?= e($d) ?></p></div>
      <?php endforeach; ?>
    </div>
    <p class="text-center mt-4"><a class="link-arrow" href="<?= e(lurl('features')) ?>"><?= e(__('See every feature')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a></p>
  </div>
</section>

<?php foreach ($areas as $i => [$id, $t, $sub, $points, $img, $alt]): ?>
<section class="sec area <?= $i % 2 ? 'area-flip' : '' ?>" id="<?= e($id) ?>">
  <div class="container-xl area-grid">
    <div class="area-copy">
      <h2 class="sec-title"><?= e($t) ?></h2>
      <p class="lead-text"><?= e($sub) ?></p>
      <ul class="check-list"><?php foreach ($points as $p): ?><li><?= e($p) ?></li><?php endforeach; ?></ul>
    </div>
    <div class="area-visual"><?= View::capture('website/partials/screen', ['file' => $img, 'alt' => $alt]) ?></div>
  </div>
</section>
<?php endforeach; ?>

<section class="sec sec-pine">
  <div class="container-xl">
    <div class="sec-head"><p class="eyebrow eyebrow-light"><?= e(__('Benefits')) ?></p><h2 class="sec-title"><?= e(__('What changes when the farm runs on one system')) ?></h2></div>
    <div class="benefit-grid">
      <?php foreach ($benefits as [$icon, $t, $d]): ?>
        <div class="benefit"><i class="bi <?= e($icon) ?>" aria-hidden="true"></i><h3><?= e($t) ?></h3><p><?= e($d) ?></p></div>
      <?php endforeach; ?>
    </div>
  </div>
</section>

<?php if ($testimonials): ?>
<section class="sec">
  <div class="container-xl">
    <div class="sec-head"><h2 class="sec-title"><?= e(__('What customers say')) ?></h2></div>
    <div class="row g-4">
      <?php foreach ($testimonials as $t): ?>
        <div class="col-md-4"><figure class="quote">
          <div class="stars" role="img" aria-label="<?= e(__(':n out of 5 stars', ['n' => (int) $t['rating']])) ?>"><?php for ($s = 1; $s <= 5; $s++): ?><i class="bi bi-star<?= $s <= $t['rating'] ? '-fill' : '' ?>"></i><?php endfor; ?></div>
          <blockquote><?= e($t['feedback']) ?></blockquote>
          <figcaption><strong><?= e($t['customer_name']) ?></strong><?= $t['customer_title'] ? '<br>' . e($t['customer_title']) : '' ?></figcaption>
        </figure></div>
      <?php endforeach; ?>
    </div>
  </div>
</section>
<?php endif; ?>

<section class="sec sec-tint">
  <div class="container-xl faq-wrap">
    <div><p class="eyebrow"><?= e(__('Questions')) ?></p><h2 class="sec-title"><?= e(__('Frequently asked questions')) ?></h2><a class="link-arrow" href="<?= e(lurl('faq')) ?>"><?= e(__('All questions')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a></div>
    <?= View::capture('website/partials/faq_list', ['faqs' => $faqs, 'openFirst' => true]) ?>
  </div>
</section>

<?php if ($posts): ?>
<section class="sec">
  <div class="container-xl">
    <div class="sec-head sec-head-row"><div><p class="eyebrow"><?= e(__('From the blog')) ?></p><h2 class="sec-title"><?= e(__('Poultry farming guides')) ?></h2></div><a class="link-arrow" href="<?= e(url('blog')) ?>"><?= e(__('All guides')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a></div>
    <?php if (locale() !== 'en-GB' && locale() !== 'en-US'): ?><p class="note-lang"><?= e(__('Our guides are currently published in English.')) ?></p><?php endif; ?>
    <div class="post-grid"><?php foreach ($posts as $post): ?><?= View::capture('website/partials/post_card', ['post' => $post]) ?><?php endforeach; ?></div>
  </div>
</section>
<?php endif; ?>

<?= View::capture('website/partials/cta') ?>

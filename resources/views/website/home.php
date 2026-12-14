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
    ['farm', __('Flock and farm management'), __('Every farm, shed and batch in one place.'), [__('Multiple farms, each with its own sheds and capacity limits'), __('Batches tracked from placement to sale, with age in days'), __('Bird transfers between sheds, with capacity checked first'), __('A full history behind every bird count')], 'batch.jpg', __('Batch page showing bird count, mortality, feed used and batch profit')],
    ['feed', __('Feed management'), __('Know what each flock eats and what it costs.'), [__('Feed bought in bags, tonnes or kilograms and stored in kilograms'), __('Daily consumption and wastage per flock'), __('Average cost per kilogram, updated with each delivery'), __('Low-stock alerts per farm and product')], 'feed.jpg', __('Feed stock by farm and product, with cost per kilogram and low-stock alerts')],
    ['health', __('Health and vaccination management'), __('Stay ahead of vaccinations and treatments.'), [__('A vaccination programme applied to each new batch'), __('Reminders for doses due and overdue'), __('Treatment history with the veterinarian\'s name'), __('Medicine stock by lot, used in order of expiry')], 'vaccinations.jpg', __('Vaccination schedule with due dates and status for each batch')],
    ['production', __('Egg production'), __('Eggs and growth, recorded where the work happens.'), [__('Daily egg collection by flock: good, damaged and broken'), __('Egg stock that updates with every collection and sale'), __('Sample weighings with uniformity and estimated FCR'), __('Mortality by cause, with alerts when it climbs')], 'eggs.jpg', __('Egg production records listed by date, farm, shed and batch')],
    ['inventory', __('Inventory management'), __('Stock that is always up to date, because every entry moves it.'), [__('Birds by farm, shed and batch, after every mortality, transfer and sale'), __('Feed in kilograms with an average cost per kilogram'), __('Egg stock by farm, updated by collections and sales'), __('Medicine lots with expiry dates, used oldest first')], 'inventory.jpg', __('Bird inventory report by farm, shed and batch')],
    ['finance', __('Financial reports'), __('See where the money comes from and where it goes.'), [__('Profit and loss by farm and by batch'), __('Cash and bank balances with every payment recorded'), __('Customer and supplier ledgers with amounts still owed'), __('Sales, purchase and expense reports in PDF or Excel')], 'finance.jpg', __('Financial overview with income, expenses and account balances')],
    ['analytics', __('Analytics dashboard'), __('Numbers you can trust, because they come from your records.'), [__('A dashboard of birds, eggs, feed, sales and profit'), __('15 reports, from mortality to profit and loss'), __('Filters by date, farm, batch, customer and supplier'), __('Downloads as PDF or Excel, or print')], 'dashboard.jpg', __('Farm dashboard with revenue, expenses, egg production and mortality charts')],
];
$benefits = [
    ['bi-eye', __('See problems early'), __('Mortality alerts, overdue vaccinations and low feed show up on the dashboard instead of being found too late.')],
    ['bi-calculator', __('Know your real costs'), __('Feed, medicine and bird costs are charged when they are used, so each batch shows what it really earned.')],
    ['bi-journal-check', __('One record instead of many'), __('A single entry updates stock, costs and reports, replacing scattered notebooks and spreadsheets.')],
    ['bi-shield-lock', __('Control who sees what'), __('Staff see only their farms and tasks. Money stays with the people who manage it.')],
];
// The same welcome in each language, shown in turn on the hero (decorative; the page itself is in one language).
$greetings = [['en-GB', 'Welcome'], ['ar', 'أهلاً بك'], ['ur', 'خوش آمدید'], ['hi', 'स्वागत है'], ['es', 'Bienvenido'], ['fr', 'Bienvenue']];
$showcase = ['en-GB', 'ar', 'ur', 'hi', 'es', 'fr'];
$first = max(0, (int) array_search(locale() === 'en-US' ? 'en-GB' : locale(), $showcase, true)); // opens on the visitor's own language
?>
<section class="hero">
  <div class="hero-bg" aria-hidden="true"><span class="orb orb-1"></span><span class="orb orb-2"></span><span class="orb orb-3"></span><span class="hero-floor"></span></div>
  <div class="container-xl">
    <div class="hero-copy">
      <p class="eyebrow eyebrow-pill"><span class="pulse-dot" aria-hidden="true"></span><?= e(__('Poultry farm management software')) ?></p>
      <h1 data-split><?= e(__('Manage Your Poultry Farm Smarter with One Powerful Platform.')) ?></h1>
      <p class="hero-sub"><?= e(__('Monitor flock performance, manage feed consumption, track production, control expenses, and make smarter farm management decisions with one powerful platform.')) ?></p>
      <div class="hero-cta">
        <a class="btn btn-yolk btn-lg btn-glow" href="<?= e(demo_url()) ?>"><?= e(__('Request a Demo')) ?></a>
        <?php if (App\Controllers\Site\SiteController::demoAvailable()): ?><?= App\Core\View::capture('website/partials/demo_button', ['btn' => 'btn-ghost btn-lg']) ?><?php else: ?><a class="btn btn-ghost btn-lg" href="<?= e(lurl('features')) ?>"><?= e(__('Explore Features')) ?></a><?php endif; ?>
        <a class="link-arrow" href="<?= e(demo_url('?intent=start')) ?>"><?= e(__('Get Started')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
      </div>
      <ul class="hero-points">
        <li><i class="bi bi-check2-circle" aria-hidden="true"></i><?= e(__('Broiler, layer and multi-farm operations')) ?></li>
        <li><i class="bi bi-check2-circle" aria-hidden="true"></i><?= e(__('7 languages, including Arabic and Urdu')) ?></li>
        <li><i class="bi bi-check2-circle" aria-hidden="true"></i><?= e(__('GBP, SAR, AED, PKR and USD accounting')) ?></li>
      </ul>
    </div>
    <div class="hero-visual" data-tilt>
      <div class="hero-stage">
        <?= View::capture('website/partials/screen', ['file' => 'dashboard.jpg', 'alt' => __('PoultryPro dashboard with farm figures and charts'), 'eager' => true, 'class' => 'screen-hero']) ?>
        <figure class="phone" aria-hidden="true"><img src="<?= e(asset('images/screens/mobile.jpg')) ?>" alt="" width="390" height="780" loading="lazy"></figure>
        <div class="float-chip chip-lang" aria-hidden="true"><i class="bi bi-translate"></i><span class="chip-cycle" data-cycle><?php foreach ($greetings as $k => [$code, $word]): ?><span lang="<?= e(App\Core\I18n::info($code)['html']) ?>" dir="<?= e(App\Core\I18n::info($code)['dir']) ?>" class="<?= $k === 0 ? 'is-on' : '' ?>"><?= e($word) ?></span><?php endforeach; ?></span></div>
        <div class="float-chip chip-a" aria-hidden="true"><i class="bi bi-egg-fill"></i><span><?= e(__('Egg production')) ?></span></div>
        <div class="float-chip chip-b" aria-hidden="true"><i class="bi bi-shield-check"></i><span><?= e(__('Health and vaccination')) ?></span></div>
        <div class="float-chip chip-c" aria-hidden="true"><i class="bi bi-graph-up-arrow"></i><span><?= e(__('Profit and loss')) ?></span></div>
        <span class="egg3d egg3d-1" aria-hidden="true"></span><span class="egg3d egg3d-2" aria-hidden="true"></span>
      </div>
    </div>
  </div>
  <a class="hero-scroll" href="#overview" aria-hidden="true" tabindex="-1"><i class="bi bi-chevron-down" aria-hidden="true"></i></a>
</section>

<section class="sec overview" id="overview">
  <div class="container-xl">
    <div class="overview-grid" data-reveal>
      <div><h2 class="sec-title"><?= e(__('One system, from placement to profit')) ?></h2></div>
      <p class="lead-text"><?= e(__('PoultryPro connects the daily work on your farm with the business behind it. When staff record feed, eggs, weights or mortality, stock levels, batch costs and reports update straight away, so managers and owners always look at the same numbers.')) ?></p>
    </div>
  </div>
</section>

<section class="sec video-sec" id="tour">
  <div class="container-xl">
    <div class="sec-head" data-reveal><p class="eyebrow"><?= e(__('Product tour')) ?></p><h2 class="sec-title"><?= e(__('See PoultryPro in under a minute')) ?></h2><p class="lead-text"><?= e(__('A short walkthrough of real screens with sample farm data: the website, the dashboard in six languages, and the main parts of the software.')) ?></p></div>
    <div class="video-frame" data-reveal>
      <video controls preload="none" playsinline poster="<?= e(asset('video/poultrypro-tour.jpg')) ?>" width="1280" height="720" aria-describedby="tourText">
        <source src="<?= e(asset('video/poultrypro-tour.webm')) ?>" type="video/webm">
      </video>
    </div>
    <p class="small text-muted text-center mt-3" id="tourText"><?= e(__('The video has no sound. Captions on screen, in English, name each part of the software as it switches between English, Arabic, Urdu, Hindi, Spanish and French.')) ?></p>
    <div class="text-center mt-2 d-flex flex-wrap justify-content-center gap-2">
      <a class="btn btn-brand" href="<?= e(demo_url()) ?>"><?= e(__('Request a Demo')) ?></a>
      <?= App\Core\View::capture('website/partials/demo_button', ['btn' => 'btn-outline']) ?>
    </div>
  </div>
</section>

<section class="sec lang-sec" id="languages">
  <div class="container-xl lang-grid">
    <div class="lang-copy" data-reveal>
      <p class="eyebrow eyebrow-light"><?= e(__('Multilingual')) ?></p>
      <h2 class="sec-title"><?= e(__('Switch language in one click')) ?></h2>
      <p class="lead-text"><?= e(__('Every screen, form and report is available in English, Arabic, Urdu, Hindi, Spanish and French. Arabic and Urdu read right to left, with the whole layout mirrored.')) ?></p>
      <div class="lang-tabs" role="tablist" aria-label="<?= e(__('Language')) ?>" data-lang-tabs>
        <?php foreach ($showcase as $k => $code): $info = App\Core\I18n::info($code); ?>
          <button type="button" role="tab" class="lang-tab" id="lt-<?= e($code) ?>" aria-controls="lp-<?= e($code) ?>" aria-selected="<?= $k === $first ? 'true' : 'false' ?>" tabindex="<?= $k === $first ? '0' : '-1' ?>"><span lang="<?= e($info['html']) ?>" dir="<?= e($info['dir']) ?>"><?= e($code === 'en-GB' ? 'English' : $info['native']) ?></span><small><?= e($info['dir'] === 'rtl' ? __('Right to left') : __('Left to right')) ?></small></button>
        <?php endforeach; ?>
      </div>
      <button type="button" class="lang-pause" data-lang-pause aria-pressed="false" data-pause="<?= e(__('Pause')) ?>" data-play="<?= e(__('Play')) ?>" hidden><i class="bi bi-pause-fill" aria-hidden="true"></i><span><?= e(__('Pause')) ?></span></button>
    </div>
    <div class="lang-stage" data-reveal>
      <?php foreach ($showcase as $k => $code): $info = App\Core\I18n::info($code); $t = fn ($s) => App\Core\I18n::translateIn($code, $s); ?>
      <div class="lang-panel <?= $k === $first ? 'is-active' : '' ?>" role="tabpanel" id="lp-<?= e($code) ?>" aria-labelledby="lt-<?= e($code) ?>" lang="<?= e($info['html']) ?>" dir="<?= e($info['dir']) ?>">
        <div class="mock-top"><?= brand_mark(false, 'mock-mark') ?><strong><?= e($t('Dashboard')) ?></strong><span class="mock-pill"><i class="bi bi-globe2" aria-hidden="true"></i> <?= e($info['native']) ?></span></div>
        <div class="mock-body">
          <div class="mock-side" aria-hidden="true"><i class="bi bi-speedometer2 on"></i><i class="bi bi-collection"></i><i class="bi bi-basket"></i><i class="bi bi-egg"></i><i class="bi bi-receipt"></i></div>
          <div class="mock-main">
            <div class="mock-kpis">
              <?php foreach ([['bi-collection', 'Active batches', 72], ['bi-egg', 'Egg production', 88], ['bi-basket', 'Feed stock', 54], ['bi-heart-pulse', 'Mortality rate', 18]] as [$ic, $label, $w]): ?>
                <div class="mock-kpi"><i class="bi <?= e($ic) ?>" aria-hidden="true"></i><span><?= e($t($label)) ?></span><b style="--w:<?= (int) $w ?>%"></b></div>
              <?php endforeach; ?>
            </div>
            <div class="mock-chart"><div class="mock-legend"><span class="in"><?= e($t('Revenue')) ?></span><span class="out"><?= e($t('Expenses')) ?></span></div>
              <div class="mock-bars" aria-hidden="true"><?php foreach ([[46, 30], [58, 34], [52, 31], [70, 38], [64, 36], [82, 41]] as [$a, $b2]): ?><span><i style="--h:<?= $a ?>%"></i><i style="--h:<?= $b2 ?>%"></i></span><?php endforeach; ?></div>
            </div>
            <span class="mock-btn"><?= e($t('Request a Demo')) ?></span>
          </div>
        </div>
      </div>
      <?php endforeach; ?>
      <p class="mock-note"><?= e(__('Preview')) ?></p>
    </div>
  </div>
</section>

<section class="sec sec-tint" id="features">
  <div class="container-xl">
    <div class="sec-head" data-reveal><p class="eyebrow"><?= e(__('Feature highlights')) ?></p><h2 class="sec-title"><?= e(__('Everything a poultry farm records, in one place')) ?></h2></div>
    <div class="feature-grid">
      <?php foreach ($features as [$icon, $t, $d]): ?>
        <div class="feature" data-reveal><span class="feature-icon"><i class="bi <?= e($icon) ?>" aria-hidden="true"></i></span><h3><?= e($t) ?></h3><p><?= e($d) ?></p></div>
      <?php endforeach; ?>
    </div>
    <p class="text-center mt-4"><a class="link-arrow" href="<?= e(lurl('features')) ?>"><?= e(__('See every feature')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a></p>
  </div>
</section>

<?php foreach ($areas as $i => [$id, $t, $sub, $points, $img, $alt]): ?>
<section class="sec area <?= $i % 2 ? 'area-flip' : '' ?>" id="<?= e($id) ?>">
  <div class="container-xl area-grid" data-reveal>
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
    <div class="sec-head" data-reveal><p class="eyebrow eyebrow-light"><?= e(__('Benefits')) ?></p><h2 class="sec-title"><?= e(__('What changes when the farm runs on one system')) ?></h2></div>
    <div class="benefit-grid">
      <?php foreach ($benefits as [$icon, $t, $d]): ?>
        <div class="benefit" data-reveal><i class="bi <?= e($icon) ?>" aria-hidden="true"></i><h3><?= e($t) ?></h3><p><?= e($d) ?></p></div>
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
        <div class="col-md-4" data-reveal><figure class="quote">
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
  <div class="container-xl faq-wrap" data-reveal>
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

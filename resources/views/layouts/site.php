<?php
use App\Core\Database as DB;
use App\Core\I18n;
use App\Controllers\Site\SiteController;
use App\Services\Ads;
use App\Services\Seo;
use App\Services\Features;

$company = setting('company_name', 'PoultryPro');
$l = I18n::info();
$rtl = is_rtl();
$title = $seo['path'] === '' ? $company . ' | ' . $seo['title'] : $seo['title'] . ' | ' . $company;
$canonical = $seo['translated'] ? Seo::url($seo['path']) : Seo::url($seo['path'], I18n::default());
$flash = App\Core\Session::pull('_flash', []);
$hasBlog = Features::enabled('blog');
$hasDemo = Features::enabled('demo_form');
$hasTranslator = Features::enabled('translator') && App\Services\TranslationService::configured();
$publicEmail = public_email();
$nav = array_values(array_filter([['features', __('Features')], ['solutions', __('Solutions')], ['pricing', __('Pricing')], $hasBlog ? ['blog', __('Blog')] : null, ['about', __('About')], ['contact', __('Contact')]]));
$active = fn ($p) => $navPath === $p || str_starts_with($navPath, $p . '/');
$ogImage = rtrim(site_origin(), '/') . url('assets/' . ($seo['image'] ?: 'images/screens/dashboard.jpg'));
$social = array_filter(['facebook' => setting('social_facebook'), 'instagram' => setting('social_instagram'), 'youtube' => setting('social_youtube'), 'linkedin' => setting('social_linkedin'), 'twitter-x' => setting('social_x')]);
$fontFamily = in_array(locale(), ['ar', 'ur'], true) ? 'script-arabic' : (locale() === 'hi' ? 'script-devanagari' : 'script-latin');
?>
<!doctype html>
<html lang="<?= e($l['html']) ?>" dir="<?= $rtl ? 'rtl' : 'ltr' ?>">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#0b241a">
<script>document.documentElement.classList.add('js')</script>
<title><?= e($title) ?></title>
<meta name="description" content="<?= e($seo['description']) ?>">
<?php if (!empty($seo['noindex'])): ?><meta name="robots" content="noindex,follow"><?php endif; ?>
<link rel="canonical" href="<?= e($canonical) ?>">
<?php if ($seo['translated']): foreach (Seo::alternates($seo['path']) as $lang => $href): ?><link rel="alternate" hreflang="<?= e($lang) ?>" href="<?= e($href) ?>">
<?php endforeach; endif; ?>
<meta property="og:site_name" content="<?= e($company) ?>">
<meta property="og:title" content="<?= e($seo['title']) ?>">
<meta property="og:description" content="<?= e($seo['description']) ?>">
<meta property="og:type" content="<?= e($seo['type']) ?>">
<meta property="og:url" content="<?= e($canonical) ?>">
<meta property="og:image" content="<?= e($ogImage) ?>">
<meta property="og:locale" content="<?= e($l['og']) ?>">
<meta name="twitter:card" content="summary_large_image">
<?php if ($v = setting('google_site_verification')): ?><meta name="google-site-verification" content="<?= e($v) ?>"><?php endif; ?>
<?= favicon_links() ?>
<link rel="stylesheet" href="<?= e(asset('fonts/fonts.css')) ?>">
<link rel="stylesheet" href="<?= e(asset($rtl ? 'vendor/bootstrap/css/bootstrap.rtl.min.css' : 'vendor/bootstrap/css/bootstrap.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('vendor/bi/bootstrap-icons.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('css/site.css')) ?>">
<script type="application/ld+json"><?= Seo::graph($seo['schema']) ?></script>
<?= Ads::head(!empty($seo['ads'])) ?>
</head>
<body class="<?= e($fontFamily) ?>" id="top">
<a class="visually-hidden-focusable skip" href="#main"><?= e(__('Skip to content')) ?></a>
<header class="topnav" id="topnav">
  <nav class="navbar navbar-expand-lg" aria-label="<?= e(__('Main')) ?>">
    <div class="container-xl">
      <a class="navbar-brand brand" href="<?= e(lurl('')) ?>"><?= brand_mark(false, 'brand-mark') ?><span><?= e($company) ?></span></a>
      <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav" aria-controls="mainNav" aria-expanded="false" aria-label="<?= e(__('Open menu')) ?>"><i class="bi bi-list"></i></button>
      <div class="collapse navbar-collapse" id="mainNav">
        <ul class="navbar-nav mx-lg-auto">
          <?php foreach ($nav as [$p, $label]): $href = $p === 'blog' ? url('blog') : lurl($p); ?>
            <li class="nav-item"><a class="nav-link <?= $active($p) ? 'active' : '' ?>" <?= $active($p) ? 'aria-current="page"' : '' ?> href="<?= e($href) ?>"><?= e($label) ?></a></li>
          <?php endforeach; ?>
        </ul>
        <div class="nav-actions">
          <div class="dropdown">
            <button class="btn-lang" type="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="<?= e(__('Language')) ?>"><i class="bi bi-globe2" aria-hidden="true"></i><span><?= e($l['native']) ?></span></button>
            <ul class="dropdown-menu dropdown-menu-end lang-menu">
              <?php foreach (I18n::locales() as $code => $info): $to = $seo['translated'] ? lurl($seo['path'], $code) : lurl('', $code); ?>
                <li><a class="dropdown-item <?= $code === locale() ? 'active' : '' ?>" href="<?= e($to) ?>" hreflang="<?= e($info['html']) ?>" lang="<?= e($info['html']) ?>" data-locale="<?= e($code) ?>"><?= e($info['native']) ?></a></li>
              <?php endforeach; ?>
            </ul>
          </div>
          <a class="link-signin" href="<?= e(url('admin/login')) ?>" rel="nofollow"><?= e(__('Sign in')) ?></a>
          <?php if ($hasDemo): ?><a class="btn btn-brand btn-sm" href="<?= e(lurl('demo')) ?>"><?= e(__('Request a Demo')) ?></a><?php endif; ?>
        </div>
      </div>
    </div>
  </nav>
</header>

<?php if ($flash): ?>
<div class="site-flash" role="status">
  <?php foreach ($flash as $f): ?><div class="alert alert-<?= $f['type'] === 'error' ? 'danger' : 'success' ?> alert-dismissible shadow-sm mb-2"><?= e($f['message']) ?><button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="<?= e(__('Close')) ?>"></button></div><?php endforeach; ?>
</div>
<?php endif; ?>

<main id="main"><?= $content ?></main>

<footer class="site-footer">
  <div class="foot-glow" aria-hidden="true"></div>
  <div class="foot-orb" aria-hidden="true"></div>
  <div class="container-xl">
    <div class="foot-top">
      <div class="foot-brand">
        <a class="brand brand-light" href="<?= e(lurl('')) ?>"><?= brand_mark(true, 'brand-mark') ?><span><?= e($company) ?></span></a>
        <p class="foot-intro"><?= e(__('Poultry farm management software for broiler, layer and multi-farm businesses, with free, sourced guides on poultry farming.')) ?></p>
        <?php if ($publicEmail): ?><a href="mailto:<?= e($publicEmail) ?>" class="foot-mail"><i class="bi bi-envelope-paper" aria-hidden="true"></i><span><small><?= e(__('Email us')) ?></small><bdi dir="ltr"><?= e($publicEmail) ?></bdi></span></a><?php endif; ?>
        <?php if ($social): ?><div class="foot-socials"><?php foreach ($social as $net => $link): ?><a class="foot-social" href="<?= e($link) ?>" target="_blank" rel="noopener" aria-label="<?= e(ucfirst(str_replace('twitter-', '', $net))) ?>"><i class="bi bi-<?= e($net) ?>"></i></a><?php endforeach; ?></div><?php endif; ?>
      </div>
      <nav class="foot-cols" aria-label="<?= e(__('Footer')) ?>">
        <div>
          <h2 class="foot-h"><?= e(__('Product')) ?></h2>
          <ul class="foot-list">
            <li><a href="<?= e(lurl('features')) ?>"><?= e(__('Features')) ?></a></li>
            <li><a href="<?= e(lurl('solutions')) ?>"><?= e(__('Solutions')) ?></a></li>
            <li><a href="<?= e(lurl('pricing')) ?>"><?= e(__('Pricing')) ?></a></li>
            <?php if ($hasDemo): ?><li><a href="<?= e(lurl('demo')) ?>"><?= e(__('Request a Demo')) ?></a></li><?php endif; ?>
            <li><a href="<?= e(url('admin/login')) ?>" rel="nofollow"><?= e(__('Sign in')) ?></a></li>
          </ul>
        </div>
        <div>
          <h2 class="foot-h"><?= e(__('Resources')) ?></h2>
          <ul class="foot-list">
            <?php if ($hasBlog): ?><li><a href="<?= e(url('blog')) ?>"><?= e(__('Poultry farming guides')) ?></a></li><?php endif; ?>
            <?php if ($hasTranslator): ?><li><a href="<?= e(lurl('tools/translator')) ?>"><?= e(__('Language translator')) ?></a></li><?php endif; ?>
            <li><a href="<?= e(lurl('faq')) ?>"><?= e(__('FAQ')) ?></a></li>
            <li><a href="<?= e(url('editorial-policy')) ?>"><?= e(__('Editorial policy')) ?></a></li>
          </ul>
        </div>
        <div>
          <h2 class="foot-h"><?= e(__('Company')) ?></h2>
          <ul class="foot-list">
            <li><a href="<?= e(lurl('about')) ?>"><?= e(__('About us')) ?></a></li>
            <li><a href="<?= e(lurl('contact')) ?>"><?= e(__('Contact us')) ?></a></li>
          </ul>
        </div>
        <div>
          <h2 class="foot-h"><?= e(__('Legal')) ?></h2>
          <ul class="foot-list">
            <li><a href="<?= e(url('privacy-policy')) ?>"><?= e(__('Privacy Policy')) ?></a></li>
            <li><a href="<?= e(url('terms')) ?>"><?= e(__('Terms and Conditions')) ?></a></li>
            <li><a href="<?= e(url('disclaimer')) ?>"><?= e(__('Disclaimer')) ?></a></li>
            <li><a href="<?= e(url('cookie-policy')) ?>"><?= e(__('Cookie Policy')) ?></a></li>
            <li><button type="button" class="link-button" id="cookieSettings"><?= e(__('Cookie settings')) ?></button></li>
          </ul>
        </div>
      </nav>
    </div>
    <div class="foot-langs">
      <span class="foot-langs-label"><i class="bi bi-translate" aria-hidden="true"></i> <?= e(__('Available in')) ?></span>
      <?php foreach (I18n::locales() as $code => $info): ?><a href="<?= e(lurl('', $code)) ?>" hreflang="<?= e($info['html']) ?>" lang="<?= e($info['html']) ?>" data-locale="<?= e($code) ?>" class="<?= $code === locale() ? 'is-current' : '' ?>"<?= $code === locale() ? ' aria-current="true"' : '' ?>><?= e($info['native']) ?></a><?php endforeach; ?>
    </div>
    <div class="foot-base">
      <span class="foot-copy"><bdi dir="ltr">© <?= date('Y') ?> WebixCore.</bdi> <?= e(__('All Rights Reserved.')) ?></span>
      <span class="foot-note"><?= e(__('Farm advice on this site is general information, not veterinary advice.')) ?></span>
      <a class="foot-top-btn" href="#top" data-to-top><i class="bi bi-arrow-up" aria-hidden="true"></i><span><?= e(__('Back to top')) ?></span></a>
    </div>
  </div>
  <div class="foot-word" aria-hidden="true"><?= e($company) ?></div>
</footer>

<div class="modal fade" id="cookieModal" tabindex="-1" aria-labelledby="cookieModalTitle" aria-hidden="true"><div class="modal-dialog modal-dialog-centered"><div class="modal-content">
  <div class="modal-header"><h2 class="modal-title h5" id="cookieModalTitle"><?= e(__('Cookie settings')) ?></h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<?= e(__('Close')) ?>"></button></div>
  <div class="modal-body"><p><?= e(__('This website only uses cookies that it needs to work: one keeps forms secure and you signed in, and one remembers the language you chose. There are no advertising or tracking cookies to switch on or off right now.')) ?></p><a href="<?= e(url('cookie-policy')) ?>"><?= e(__('Read the Cookie Policy')) ?></a></div>
</div></div></div>

<script src="<?= e(asset('vendor/bootstrap/js/bootstrap.bundle.min.js')) ?>"></script>
<script>window.PP = {ads: <?= Ads::enabled() ? 'true' : 'false' ?>, cookiePath: <?= json_encode(base_path_url() . '/') ?>};</script>
<script src="<?= e(asset('js/site.js')) ?>"></script>
</body>
</html>

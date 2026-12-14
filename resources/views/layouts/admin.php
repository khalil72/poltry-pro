<?php
use App\Core\Auth;
use App\Core\Csrf;
use App\Services\AlertService;

$user = Auth::user();
$flash = App\Core\Session::pull('_flash', []);
$alerts = AlertService::all();
$current = '/' . trim(App\Core\Request::path(), '/');
$org = App\Core\Tenant::org();
$isSuper = ($user['role_slug'] ?? '') === 'super_admin';
$script = in_array(locale(), ['ar', 'ur'], true) ? 'script-arabic' : (locale() === 'hi' ? 'script-devanagari' : 'script-latin');
?>
<!doctype html>
<html lang="<?= e(App\Core\I18n::info()['html']) ?>" dir="<?= is_rtl() ? 'rtl' : 'ltr' ?>" class="<?= $script ?>" data-bs-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex,nofollow">
<meta name="csrf-token" content="<?= e(Csrf::token()) ?>">
<title><?= e(isset($title) ? __($title) : __('Admin')) ?> | <?= e(setting('company_name', config('app.name'))) ?></title>
<script>try{document.documentElement.setAttribute('data-bs-theme',localStorage.getItem('pp-theme')||'light')}catch(e){}</script>
<link rel="stylesheet" href="<?= e(asset('fonts/fonts.css')) ?>">
<link rel="stylesheet" href="<?= e(asset(is_rtl() ? 'vendor/bootstrap/css/bootstrap.rtl.min.css' : 'vendor/bootstrap/css/bootstrap.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('vendor/bi/bootstrap-icons.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('css/admin.css')) ?>">
<?= favicon_links() ?>
</head>
<body>
<div class="app-shell" id="appShell">
  <aside class="sidebar" id="sidebar" aria-label="<?= e(__('Main navigation')) ?>">
    <a class="brand" href="<?= e(url('admin/dashboard')) ?>">
      <?= brand_mark(true) ?>
      <span class="brand-name"><?= e(setting('company_name', config('app.name'))) ?></span>
    </a>
    <nav class="side-nav">
      <?php foreach (config('navigation') as $group):
          $items = array_filter($group['items'], fn ($i) => nav_allowed($i[3]));
          if (!$items) { continue; } ?>
        <div class="nav-group-label"><?= e(__($group['label'])) ?></div>
        <?php foreach ($items as [$label, $href, $icon]):
            $active = $current === '/' . $href || str_starts_with($current, '/' . $href . '/'); ?>
          <a class="side-link <?= $active ? 'active' : '' ?>" href="<?= e(url($href)) ?>" title="<?= e(__($label)) ?>" <?= $active ? 'aria-current="page"' : '' ?>>
            <i class="bi <?= e($icon) ?>" aria-hidden="true"></i><span><?= e(__($label)) ?></span>
          </a>
        <?php endforeach; ?>
      <?php endforeach; ?>
    </nav>
  </aside>
  <div class="sidebar-backdrop" id="sidebarBackdrop"></div>

  <div class="main">
    <header class="topbar">
      <button class="btn btn-icon" id="sidebarToggle" type="button" aria-label="<?= e(__('Toggle navigation')) ?>"><i class="bi bi-list"></i></button>
      <div class="topbar-title"><?= e(isset($title) ? __($title) : '') ?></div>
      <div class="ms-auto d-flex align-items-center gap-1">
        <?php if ($org): ?>
          <?php if ($isSuper): ?>
            <div class="dropdown">
              <button class="btn org-chip" data-bs-toggle="dropdown" type="button" aria-label="<?= e(__('Switch organisation')) ?>"><i class="bi bi-building" aria-hidden="true"></i><span class="d-none d-lg-inline"><?= e($org['name']) ?></span><i class="bi bi-chevron-down small" aria-hidden="true"></i></button>
              <div class="dropdown-menu dropdown-menu-end org-menu">
                <div class="dropdown-header"><?= e(__('Work in organisation')) ?></div>
                <?php foreach (App\Services\Lookup::options('organisations') as $o): ?>
                  <form method="post" action="<?= e(url('admin/organisation/switch')) ?>"><?= csrf_field() ?><input type="hidden" name="organisation_id" value="<?= (int) $o['value'] ?>"><button class="dropdown-item <?= (int) $o['value'] === (int) $org['id'] ? 'active' : '' ?>"><?= e($o['label']) ?></button></form>
                <?php endforeach; ?>
                <div class="dropdown-divider"></div>
                <a class="dropdown-item" href="<?= e(url('admin/organisations')) ?>"><i class="bi bi-diagram-3 me-2"></i><?= e(__('All organisations')) ?></a>
              </div>
            </div>
          <?php else: ?>
            <span class="org-chip org-chip-static d-none d-lg-inline-flex"><i class="bi bi-building" aria-hidden="true"></i><?= e($org['name']) ?></span>
          <?php endif; ?>
        <?php endif; ?>
        <div class="dropdown">
          <button class="btn btn-icon" data-bs-toggle="dropdown" type="button" aria-label="<?= e(__('Language')) ?>" title="<?= e(__('Language')) ?>"><i class="bi bi-translate"></i></button>
          <div class="dropdown-menu dropdown-menu-end">
            <?php foreach (App\Core\I18n::locales() as $code => $info): ?>
              <form method="post" action="<?= e(url('admin/locale')) ?>"><?= csrf_field() ?><input type="hidden" name="locale" value="<?= e($code) ?>"><button class="dropdown-item <?= $code === locale() ? 'active' : '' ?>" lang="<?= e($info['html']) ?>"><?= e($info['native']) ?></button></form>
            <?php endforeach; ?>
          </div>
        </div>
        <a class="btn btn-icon d-none d-sm-inline-flex" href="<?= e(url('')) ?>" target="_blank" rel="noopener" title="<?= e(__('View website')) ?>" aria-label="<?= e(__('View website')) ?>"><i class="bi bi-box-arrow-up-right"></i></a>
        <button class="btn btn-icon" id="themeToggle" type="button" aria-label="<?= e(__('Switch between light and dark mode')) ?>"><i class="bi bi-moon-stars"></i></button>
        <div class="dropdown">
          <button class="btn btn-icon position-relative" data-bs-toggle="dropdown" type="button" aria-label="<?= e(__('Alerts')) ?>">
            <i class="bi bi-bell"></i>
            <?php if ($alerts): ?><span class="bell-dot"><?= count($alerts) > 9 ? '9+' : count($alerts) ?></span><?php endif; ?>
          </button>
          <div class="dropdown-menu dropdown-menu-end alert-menu">
            <div class="dropdown-header"><?= e(__('Alerts')) ?></div>
            <?php foreach (array_slice($alerts, 0, 12) as $a): ?>
              <a class="dropdown-item alert-item" href="<?= e(url($a['url'])) ?>">
                <i class="bi <?= e($a['icon']) ?> text-<?= e($a['level']) ?>"></i><span><?= e($a['text']) ?></span>
              </a>
            <?php endforeach; ?>
            <?php if (!$alerts): ?><div class="px-3 py-2 text-body-secondary small"><?= e(__('Nothing needs attention right now.')) ?></div><?php endif; ?>
          </div>
        </div>
        <div class="dropdown">
          <button class="btn user-chip" data-bs-toggle="dropdown" type="button">
            <span class="avatar"><?= e(mb_strtoupper(mb_substr($user['name'], 0, 1))) ?></span>
            <span class="d-none d-md-inline text-start lh-sm"><span class="d-block fw-semibold small"><?= e($user['name']) ?></span><span class="d-block text-body-secondary" style="font-size:.72rem"><?= e(__($user['role_name'])) ?></span></span>
          </button>
          <div class="dropdown-menu dropdown-menu-end">
            <a class="dropdown-item" href="<?= e(url('admin/profile')) ?>"><i class="bi bi-person me-2"></i><?= e(__('My profile')) ?></a>
            <form method="post" action="<?= e(url('admin/logout')) ?>"><?= csrf_field() ?><button class="dropdown-item"><i class="bi bi-box-arrow-right me-2"></i><?= e(__('Sign out')) ?></button></form>
          </div>
        </div>
      </div>
    </header>
    <main class="content">
      <?php if (App\Core\Auth::isDemo()): ?>
        <div class="alert alert-info d-flex flex-wrap align-items-center gap-2 py-2" role="status"><i class="bi bi-eye" aria-hidden="true"></i><div class="flex-grow-1"><strong><?= e(__('Live demo')) ?>:</strong> <?= e(__('You are looking at sample data in read-only mode. Nothing you do here changes any real farm.')) ?></div><a class="btn btn-sm btn-primary" href="<?= e(demo_url()) ?>"><?= e(__('Request a Demo')) ?></a></div>
      <?php endif; ?>
      <?php if (!empty($user['must_change_password'])): ?>
        <div class="alert alert-warning d-flex align-items-center gap-2"><i class="bi bi-shield-exclamation"></i><div><?= __h('You are using the default password. :link before going live.', ['link' => '<a href="' . e(url('admin/profile')) . '" class="alert-link">' . e(__('Change it now')) . '</a>']) ?></div></div>
      <?php endif; ?>
      <?= $content ?>
    </main>
  </div>
</div>
<div class="toast-container position-fixed top-0 end-0 p-3" id="toasts" style="z-index:1090" aria-live="polite"></div>
<script id="flashData" type="application/json"><?= json_encode($flash, JSON_HEX_TAG | JSON_HEX_AMP) ?></script>
<script src="<?= e(asset('vendor/bootstrap/js/bootstrap.bundle.min.js')) ?>"></script>
<script src="<?= e(asset('vendor/swal/sweetalert2.all.min.js')) ?>"></script>
<script src="<?= e(asset('js/admin.js')) ?>"></script>
<script src="<?= e(asset('js/password-toggle.js')) ?>"></script>
<?php foreach ($scripts ?? [] as $s): ?><script src="<?= e(asset($s)) ?>"></script><?php endforeach; ?>
</body>
</html>

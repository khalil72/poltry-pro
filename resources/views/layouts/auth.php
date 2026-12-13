<?php $flash = App\Core\Session::pull('_flash', []); ?>
<!doctype html>
<html lang="<?= e(App\Core\I18n::info()['html']) ?>" dir="<?= is_rtl() ? 'rtl' : 'ltr' ?>" class="<?= in_array(locale(), ['ar', 'ur'], true) ? 'script-arabic' : (locale() === 'hi' ? 'script-devanagari' : 'script-latin') ?>">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex,nofollow">
<title><?= e($title) ?> | <?= e(setting('company_name', config('app.name'))) ?></title>
<link rel="stylesheet" href="<?= e(asset('fonts/fonts.css')) ?>">
<link rel="stylesheet" href="<?= e(asset(is_rtl() ? 'vendor/bootstrap/css/bootstrap.rtl.min.css' : 'vendor/bootstrap/css/bootstrap.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('vendor/bi/bootstrap-icons.min.css')) ?>">
<link rel="stylesheet" href="<?= e(asset('css/admin.css')) ?>">
<?= favicon_links() ?>
</head>
<body class="login-page">
  <div class="login-photo" style="background-image:url('<?= e(asset('images/site/layer-house.jpg')) ?>')" aria-hidden="true"></div>
  <main class="login-panel">
    <a class="brand brand-dark mb-4" href="<?= e(url('')) ?>"><?= brand_mark() ?><span class="brand-name"><?= e(setting('company_name', config('app.name'))) ?></span></a>
    <h1 class="login-title"><?= e($heading) ?></h1>
    <?php foreach ($flash as $f): ?>
      <div class="alert alert-<?= ['error' => 'danger', 'success' => 'success'][$f['type']] ?? 'info' ?> py-2" role="alert"><?= e($f['message']) ?></div>
    <?php endforeach; ?>
    <?= $content ?>
  </main>
  <script src="<?= e(asset('js/password-toggle.js')) ?>"></script>
</body>
</html>

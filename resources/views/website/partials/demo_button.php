<?php if (App\Controllers\Site\SiteController::demoAvailable()): ?>
<form method="post" action="<?= e(url('demo/live')) ?>" class="<?= e($class ?? 'd-inline') ?>"><?= csrf_field() ?>
  <button class="btn <?= e($btn ?? 'btn-outline') ?>" type="submit"><i class="bi bi-play-circle me-1" aria-hidden="true"></i><?= e(__('Try the live demo')) ?></button>
  <?php if (!empty($note)): ?><p class="small text-muted mt-2 mb-0"><?= e(__('Read-only, with sample data. No sign-up needed.')) ?></p><?php endif; ?>
</form>
<?php endif; ?>

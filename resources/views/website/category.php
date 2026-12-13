<?php
use App\Core\View;
use App\Services\Ads;
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Blog'), 'title' => __($cat['name']), 'lead' => __($cat['description'] ?? '')]) ?>
<section class="sec"><div class="container-xl">
  <nav class="chip-nav" aria-label="<?= e(__('Categories')) ?>">
    <a class="chip" href="<?= e(url('blog')) ?>"><?= e(__('All')) ?></a>
    <?php foreach ($categories as $c): if (!$c['post_count']) { continue; } ?><a class="chip <?= $c['id'] === $cat['id'] ? 'active' : '' ?>" href="<?= e(url('blog/category/' . $c['slug'])) ?>"><?= e(__($c['name'])) ?> <span>(<?= (int) $c['post_count'] ?>)</span></a><?php endforeach; ?>
  </nav>
  <div class="post-grid"><?php foreach ($posts as $post): ?><?= View::capture('website/partials/post_card', ['post' => $post]) ?><?php endforeach; ?></div>
  <?= Ads::unit('listing') ?>
</div></section>

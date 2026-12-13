<?php
use App\Core\View;
use App\Services\Ads;
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Blog'), 'title' => __('Poultry farming guides'), 'lead' => __('Practical guides for poultry farmers, written from published veterinary, extension and industry sources. General information only: always involve your veterinarian in animal health decisions.')]) ?>
<section class="sec"><div class="container-xl">
  <nav class="chip-nav" aria-label="<?= e(__('Categories')) ?>">
    <a class="chip active" href="<?= e(url('blog')) ?>"><?= e(__('All')) ?></a>
    <?php foreach ($categories as $c): if (!$c['post_count']) { continue; } ?><a class="chip" href="<?= e(url('blog/category/' . $c['slug'])) ?>"><?= e(__($c['name'])) ?> <span>(<?= (int) $c['post_count'] ?>)</span></a><?php endforeach; ?>
  </nav>
  <div class="post-grid"><?php foreach ($posts as $i => $post): ?><?= View::capture('website/partials/post_card', ['post' => $post]) ?><?php endforeach; ?></div>
  <?= Ads::unit('listing') ?>
  <?php if ($pages > 1): ?><nav class="mt-5" aria-label="<?= e(__('Pages')) ?>"><ul class="pagination justify-content-center"><?php for ($i = 1; $i <= $pages; $i++): ?><li class="page-item <?= $i === $page ? 'active' : '' ?>"><a class="page-link" href="<?= e(url('blog') . ($i > 1 ? '?page=' . $i : '')) ?>"><?= $i ?></a></li><?php endfor; ?></ul></nav><?php endif; ?>
</div></section>

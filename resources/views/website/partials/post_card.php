<article class="post-card">
  <a class="post-img" href="<?= e(url('blog/' . $post['slug'])) ?>" tabindex="-1" aria-hidden="true"><img src="<?= e(media($post['image'], 'images/site/hens-field.jpg')) ?>" alt="" loading="lazy" width="600" height="400"></a>
  <div class="post-meta"><?php if (!empty($post['category_name'])): ?><span><?= e(__($post['category_name'])) ?></span> · <?php endif; ?><time datetime="<?= e(date('Y-m-d', strtotime($post['published_at']))) ?>"><?= e(fdate($post['published_at'])) ?></time></div>
  <h3 lang="en"><a href="<?= e(url('blog/' . $post['slug'])) ?>"><?= e($post['title']) ?></a></h3>
  <?php if (!empty($post['excerpt'])): ?><p lang="en"><?= e($post['excerpt']) ?></p><?php endif; ?>
</article>

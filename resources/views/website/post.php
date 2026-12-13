<?php
use App\Core\View;
use App\Services\Ads;

// The in-article ad goes after the second section heading, well away from the title and links.
$body = sanitize_html($post['body']);
// Guides link to other pages with root-relative paths (/blog/..., /features); point them at this installation's base path.
$base = rtrim(url(''), '/');
if ($base !== '') {
    $body = preg_replace('#href="/(?!/)(?!' . preg_quote(ltrim($base, '/'), '#') . '/)#', 'href="' . $base . '/', $body);
}
$parts = preg_split('/(?=<h2)/i', $body);
$ad = Ads::unit('article');
if ($ad !== '' && count($parts) > 3) {
    $parts[2] = $ad . $parts[2];
}
$body = implode('', $parts);
$words = str_word_count(strip_tags($post['body']));
?>
<article class="article" lang="en">
  <header class="article-head"><div class="container-xl narrow">
    <nav class="crumbs" aria-label="<?= e(__('Breadcrumb')) ?>"><a href="<?= e(lurl('')) ?>"><?= e(__('Home')) ?></a> <span aria-hidden="true">/</span> <a href="<?= e(url('blog')) ?>"><?= e(__('Blog')) ?></a><?php if ($post['category_slug']): ?> <span aria-hidden="true">/</span> <a href="<?= e(url('blog/category/' . $post['category_slug'])) ?>"><?= e(__($post['category_name'])) ?></a><?php endif; ?></nav>
    <h1><?= e($post['title']) ?></h1>
    <?php if ($post['excerpt']): ?><p class="lead-text"><?= e($post['excerpt']) ?></p><?php endif; ?>
    <div class="byline">
      <span><?= e(__('By')) ?> <a href="<?= e(url('editorial-policy')) ?>"><?= e($editor) ?></a></span>
      <span><?= e(__('Published')) ?> <time datetime="<?= e(date('Y-m-d', strtotime($post['published_at']))) ?>"><?= e(fdate($post['published_at'])) ?></time></span>
      <?php if ($post['content_updated_at'] && substr($post['content_updated_at'], 0, 10) !== substr($post['published_at'], 0, 10)): ?><span><?= e(__('Updated')) ?> <time datetime="<?= e(date('Y-m-d', strtotime($post['content_updated_at']))) ?>"><?= e(fdate($post['content_updated_at'])) ?></time></span><?php endif; ?>
      <span><?= e(__(':n min read', ['n' => max(1, (int) round($words / 220))])) ?></span>
    </div>
  </div></header>
  <?php if ($post['image']): ?><div class="container-xl narrow"><img class="article-img" src="<?= e(asset($post['image'])) ?>" alt="" width="1200" height="675" fetchpriority="high"></div><?php endif; ?>
  <div class="container-xl narrow">
    <?php if (!in_array(locale(), ['en-GB', 'en-US'], true)): ?><p class="note-lang" lang="<?= e(App\Core\I18n::info()['html']) ?>"><?= e(__('This guide is currently available in English only.')) ?></p><?php endif; ?>
    <div class="article-body"><?= $body ?></div>
    <?php if ($faqs): ?>
      <section class="article-faq"><h2><?= e(__('Common questions')) ?></h2><?= View::capture('website/partials/faq_list', ['faqs' => $faqs]) ?></section>
    <?php endif; ?>
    <?php if ($sources): ?>
      <section class="sources"><h2><?= e(__('Sources')) ?></h2><ol><?php foreach ($sources as [$t, $u]): ?><li><a href="<?= e($u) ?>" target="_blank" rel="noopener"><?= e($t) ?></a></li><?php endforeach; ?></ol></section>
    <?php endif; ?>
    <aside class="disclosure">
      <p><strong><?= e(__('About this guide.')) ?></strong> <?= __h('It was drafted with the help of AI writing tools from the sources listed above and is general information, not veterinary, legal or financial advice. Rules, vaccines and medicines differ between countries: check with your veterinarian and local authorities. Read our :link.', ['link' => '<a href="' . e(url('editorial-policy')) . '">' . e(__('editorial policy')) . '</a>']) ?></p>
    </aside>
    <?= Ads::unit('article_end') ?>
  </div>
</article>
<?php if ($related): ?>
<section class="sec sec-tint"><div class="container-xl">
  <h2 class="sec-title mb-4"><?= e(__('Keep reading')) ?></h2>
  <div class="post-grid"><?php foreach ($related as $r): ?><?= View::capture('website/partials/post_card', ['post' => $r]) ?><?php endforeach; ?></div>
</div></section>
<?php endif; ?>

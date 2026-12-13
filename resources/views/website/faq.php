<?php use App\Core\View; ?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('FAQ'), 'title' => __('Frequently asked questions'), 'lead' => __('Short answers about what PoultryPro does and how to start. If your question is not here, contact us.')]) ?>
<section class="sec"><div class="container-xl narrow">
  <?= View::capture('website/partials/faq_list', ['faqs' => $faqs]) ?>
  <p class="mt-4"><a class="link-arrow" href="<?= e(lurl('contact')) ?>"><?= e(__('Ask us something else')) ?> <i class="bi bi-arrow-right" aria-hidden="true"></i></a></p>
</div></section>

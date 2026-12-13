<?php
use App\Core\View;

$contactLink = '<a href="' . e(lurl('contact')) . '">' . e(__('contact form')) . '</a>';
?>
<?= View::capture('website/partials/legal_head', ['title' => __('Editorial policy'), 'updated' => $updated]) ?>
<section class="sec"><div class="container-xl narrow prose">
  <p><?= e(__('Our poultry farming guides aim to be practical, accurate and honest about their limits. This page explains how we write them.')) ?></p>

  <h2><?= e(__('Who writes the guides')) ?></h2>
  <p><?= e(__(':team publishes the guides. Where a guide covers animal health, it tells you to involve a veterinarian, because decisions about your flock need someone who can examine it.', ['team' => setting('editorial_name', 'PoultryPro Editorial Team')])) ?></p>

  <h2><?= e(__('How the guides are made')) ?></h2>
  <ul>
    <li><?= e(__('Each guide is based on published sources, such as government animal health agencies, veterinary references, university extension services and breeding companies\' management guides. Those sources are listed at the end of the guide.')) ?></li>
    <li><?= e(__('We use AI writing tools to help draft guides from those sources. We say so on every guide drafted this way.')) ?></li>
    <li><?= e(__('Before publishing, we check the guide against its sources and remove claims we cannot support.')) ?></li>
    <li><?= e(__('We do not give medicine doses or treatment instructions. Those belong with your veterinarian and the product label.')) ?></li>
  </ul>

  <h2><?= e(__('Independence')) ?></h2>
  <p><?= e(__('Guides are not paid for by advertisers or suppliers. When ads appear on a guide, they are clearly labelled and kept separate from the text, and advertisers have no say in what we write.')) ?></p>

  <h2><?= e(__('Updates and corrections')) ?></h2>
  <p><?= __h('We review guides when sources or rules change, and show the date of the last update. If you find a mistake, tell us through our :contact and we will check it and correct the guide.', ['contact' => $contactLink]) ?></p>
</div></section>

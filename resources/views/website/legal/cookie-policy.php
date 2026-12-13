<?php
use App\Core\View;

$ext = fn ($href, $text) => '<a href="' . e($href) . '" target="_blank" rel="noopener">' . e($text) . '</a>';
?>
<?= View::capture('website/partials/legal_head', ['title' => __('Cookie Policy'), 'updated' => $updated]) ?>
<section class="sec"><div class="container-xl narrow prose">
  <p><?= e(__('Cookies are small files a website stores in your browser. This page lists the cookies this website uses and how you can control them.')) ?></p>

  <h2><?= e(__('Cookies we use')) ?></h2>
  <div class="table-responsive"><table class="table legal-table">
    <thead><tr><th><?= e(__('Cookie')) ?></th><th><?= e(__('Category')) ?></th><th><?= e(__('Purpose')) ?></th><th><?= e(__('Duration')) ?></th></tr></thead>
    <tbody>
      <tr><td><code>poultrypro_sid</code></td><td><?= e(__('Strictly necessary')) ?></td><td><?= e(__('Keeps forms secure against forgery and keeps you signed in to the software.')) ?></td><td><?= e(__('Until you close your browser')) ?></td></tr>
      <tr><td><code>pp_locale</code></td><td><?= e(__('Functional')) ?></td><td><?= e(__('Remembers the language you chose.')) ?></td><td><?= e(__('1 year')) ?></td></tr>
      <tr><td><?= e(__('Google advertising cookies')) ?></td><td><?= e(__('Advertising (third party)')) ?></td><td><?= e(__('Only when ads are shown on our guides: used by Google to show and measure ads and, with consent where required, to personalise them.')) ?></td><td><?= e(__('Set by Google')) ?></td></tr>
    </tbody>
  </table></div>
  <p><?= e(__('The software also stores your light or dark display choice and the state of its side menu in your browser\'s local storage. This information never leaves your device.')) ?></p>
  <p><?= e(__('Our fonts are served from our own website, so loading a page does not send your information to a font provider.')) ?></p>

  <h2><?= e(__('Consent')) ?></h2>
  <p><?= e(__('Strictly necessary and functional cookies do not need consent. When ads are shown, visitors in the United Kingdom, the European Economic Area and Switzerland are asked for consent through Google\'s certified consent message before personalised advertising is used.')) ?></p>

  <h2><?= e(__('Managing cookies')) ?></h2>
  <ul>
    <li><?= e(__('Use the Cookie settings link at the bottom of every page to review or change your choices.')) ?></li>
    <li><?= __h('Turn off personalised Google ads in :link.', ['link' => $ext('https://adssettings.google.com', __('Google Ads Settings'))]) ?></li>
    <li><?= e(__('Block or delete cookies in your browser settings. If you block strictly necessary cookies, forms and sign-in will not work.')) ?></li>
  </ul>
</div></section>

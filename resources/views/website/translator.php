<?php
use App\Core\View;
use App\Services\TranslationService;

$langs = TranslationService::LANGUAGES;
$cur = substr(locale(), 0, 2);
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Free tool'), 'title' => __('Language translator'), 'lead' => __('Translate short texts between English, Arabic, Urdu, Hindi, Spanish and French, for example a feed label, a message to a supplier or an instruction for staff.')]) ?>
<section class="sec"><div class="container-xl">
  <?php if (!$configured): ?>
    <div class="alert alert-warning"><?= e(__('The translator is not set up yet. Please try again later.')) ?></div>
  <?php endif; ?>
  <div class="tool" id="translator" data-endpoint="<?= e(url('tools/translate')) ?>" data-csrf="<?= e(App\Core\Csrf::token()) ?>" data-max="<?= TranslationService::MAX_CHARS ?>">
    <div class="tool-bar">
      <label class="visually-hidden" for="t_source"><?= e(__('From')) ?></label>
      <select class="form-select" id="t_source"><option value="auto"><?= e(__('Detect language')) ?></option><?php foreach ($langs as $c => $n): ?><option value="<?= e($c) ?>"><?= e(__($n)) ?></option><?php endforeach; ?></select>
      <button type="button" class="btn btn-outline btn-icon" id="t_swap" aria-label="<?= e(__('Swap languages')) ?>" title="<?= e(__('Swap languages')) ?>"><i class="bi bi-arrow-left-right" aria-hidden="true"></i></button>
      <label class="visually-hidden" for="t_target"><?= e(__('To')) ?></label>
      <select class="form-select" id="t_target"><?php foreach ($langs as $c => $n): ?><option value="<?= e($c) ?>" <?= $c === ($cur === 'en' ? 'ar' : 'en') ? 'selected' : '' ?>><?= e(__($n)) ?></option><?php endforeach; ?></select>
    </div>
    <div class="tool-panes">
      <div class="tool-pane">
        <label class="visually-hidden" for="t_input"><?= e(__('Text to translate')) ?></label>
        <textarea id="t_input" class="form-control" rows="8" maxlength="<?= TranslationService::MAX_CHARS ?>" placeholder="<?= e(__('Type or paste text here')) ?>" dir="auto"></textarea>
        <div class="tool-foot"><span id="t_count" aria-live="polite">0 / <?= num(TranslationService::MAX_CHARS) ?></span><button type="button" class="btn btn-link" id="t_clear"><?= e(__('Clear')) ?></button></div>
      </div>
      <div class="tool-pane">
        <label class="visually-hidden" for="t_output"><?= e(__('Translation')) ?></label>
        <textarea id="t_output" class="form-control" rows="8" readonly dir="auto" placeholder="<?= e(__('Translation')) ?>"></textarea>
        <div class="tool-foot"><span id="t_status" role="status" aria-live="polite"></span><button type="button" class="btn btn-link" id="t_copy"><i class="bi bi-clipboard" aria-hidden="true"></i> <?= e(__('Copy')) ?></button></div>
      </div>
    </div>
    <button type="button" class="btn btn-brand btn-lg" id="t_go" <?= $configured ? '' : 'disabled' ?>><?= e(__('Translate')) ?></button>
    <p class="form-text mt-3"><?= __h('Text you translate is sent to Google Cloud Translation to produce the result. Do not enter personal or confidential information. See our :link.', ['link' => '<a href="' . e(url('privacy-policy')) . '">' . e(__('Privacy Policy')) . '</a>']) ?></p>
    <p class="form-text"><?= e(__('Machine translation can be wrong. Check important wording, such as medicine instructions, with a fluent speaker.')) ?></p>
  </div>
  <div class="d-none" id="t_msgs" data-busy="<?= e(__('Translating…')) ?>" data-copied="<?= e(__('Copied')) ?>" data-failed="<?= e(__('Something went wrong. Please try again.')) ?>" data-empty="<?= e(__('Type or paste some text to translate.')) ?>"></div>
</div></section>

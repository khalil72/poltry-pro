<?php
use App\Core\View;
use App\Controllers\Site\SiteController;

$countries = config('countries');
$byLocale = ['en-GB' => 'GB', 'en-US' => 'US', 'ar' => 'SA', 'ur' => 'PK', 'hi' => 'IN', 'es' => 'ES', 'fr' => 'FR'];
$guess = $byLocale[locale()] ?? 'GB';
$dial = old('dial', $guess);
$country = old('country', '');
$field = function (string $name, string $id) {
    $err = field_error($name);
    return [$err ? ' is-invalid' : '', '<div class="invalid-feedback" data-error-for="' . e($name) . '" id="' . e($id) . '_err">' . e((string) $err) . '</div>'];
};
$sorted = $countries;
uasort($sorted, fn ($a, $b) => strcmp($a[0], $b[0]));
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => $intent === 'start' ? __('Get Started') : __('Request a Demo'), 'title' => $intent === 'start' ? __('Get started with PoultryPro') : __('See PoultryPro working'), 'lead' => __('Tell us a little about your farm. We will contact you to arrange a walkthrough, answer your questions and, when you are ready, set up your account.')]) ?>
<section class="sec" id="form"><div class="container-xl">
  <div class="row g-5">
    <div class="col-lg-7">
      <form method="post" action="<?= e(url('contact')) ?>" class="form-card" data-ajax-form novalidate data-failed="<?= e(__('Something went wrong. Please try again.')) ?>" data-offline="<?= e(__('We could not reach the server. Check your connection and try again.')) ?>">
        <?= csrf_field() ?><?= View::capture('website/partials/form_traps') ?>
        <input type="hidden" name="message_type" value="demo"><input type="hidden" name="intent" value="<?= e($intent) ?>">
        <div class="form-alert alert alert-danger py-2" role="alert" hidden></div>
        <div class="row g-3">
          <?php [$c, $fb] = $field('name', 'd_name'); ?>
          <div class="col-md-6"><label class="form-label" for="d_name"><?= e(__('Full name')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" id="d_name" name="name" value="<?= e(old('name')) ?>" required maxlength="120" autocomplete="name" aria-describedby="d_name_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('company', 'd_company'); ?>
          <div class="col-md-6"><label class="form-label" for="d_company"><?= e(__('Business or farm name')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" id="d_company" name="company" value="<?= e(old('company')) ?>" required maxlength="160" autocomplete="organization" aria-describedby="d_company_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('email', 'd_email'); ?>
          <div class="col-md-6"><label class="form-label" for="d_email"><?= e(__('Email address')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" type="email" id="d_email" name="email" value="<?= e(old('email')) ?>" required maxlength="160" autocomplete="email" dir="ltr" aria-describedby="d_email_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('phone', 'd_phone'); [$c2, $fb2] = $field('dial', 'd_dial'); ?>
          <div class="col-md-6"><label class="form-label" for="d_phone"><?= e(__('Phone number')) ?> <span class="req" aria-hidden="true">*</span></label>
            <div class="input-group phone-group" dir="ltr">
              <select class="form-select dial-select<?= $c2 ?>" id="d_dial" name="dial" aria-label="<?= e(__('Country code')) ?>" autocomplete="tel-country-code">
                <?php foreach ($sorted as $iso => [$cname, $code]): ?><option value="<?= e($iso) ?>" <?= $dial === $iso ? 'selected' : '' ?>><?= e($iso . ' +' . $code) ?></option><?php endforeach; ?>
              </select>
              <input class="form-control<?= $c ?>" type="tel" id="d_phone" name="phone" value="<?= e(old('phone')) ?>" required maxlength="30" inputmode="tel" autocomplete="tel-national" aria-describedby="d_phone_err">
            </div><?= $fb2 ?><?= $fb ?>
          </div>
          <?php [$c, $fb] = $field('country', 'd_country'); ?>
          <div class="col-md-6"><label class="form-label" for="d_country"><?= e(__('Country')) ?> <span class="req" aria-hidden="true">*</span></label><select class="form-select<?= $c ?>" id="d_country" name="country" required autocomplete="country" aria-describedby="d_country_err">
            <option value=""><?= e(__('Choose…')) ?></option>
            <?php foreach ($sorted as $iso => [$cname]): ?><option value="<?= e($iso) ?>" <?= $country === $iso ? 'selected' : '' ?>><?= e($cname) ?></option><?php endforeach; ?>
          </select><?= $fb ?></div>
          <?php [$c, $fb] = $field('farm_type', 'd_type'); ?>
          <div class="col-md-6"><label class="form-label" for="d_type"><?= e(__('Farm type')) ?> <span class="req" aria-hidden="true">*</span></label><select class="form-select<?= $c ?>" id="d_type" name="farm_type" required aria-describedby="d_type_err">
            <option value=""><?= e(__('Choose…')) ?></option>
            <?php foreach (SiteController::FARM_TYPES as $v => $lbl): ?><option value="<?= e($v) ?>" <?= old('farm_type') === $v ? 'selected' : '' ?>><?= e(__($lbl)) ?></option><?php endforeach; ?>
          </select><?= $fb ?></div>
          <?php [$c, $fb] = $field('bird_count', 'd_birds'); ?>
          <div class="col-md-6"><label class="form-label" for="d_birds"><?= e(__('Number of birds')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" type="number" id="d_birds" name="bird_count" value="<?= e(old('bird_count')) ?>" required min="1" max="100000000" step="1" inputmode="numeric" aria-describedby="d_birds_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('message', 'd_msg'); ?>
          <div class="col-12"><label class="form-label" for="d_msg"><?= e(__('Message')) ?> <span class="text-muted small">(<?= e(__('optional')) ?>)</span></label><textarea class="form-control<?= $c ?>" id="d_msg" name="message" rows="4" maxlength="5000" aria-describedby="d_msg_err"><?= e(old('message')) ?></textarea><?= $fb ?></div>
        </div>
        <p class="form-text mt-3"><?= __h('We use your details only to arrange your demo or account. See our :link.', ['link' => '<a href="' . e(url('privacy-policy')) . '">' . e(__('Privacy Policy')) . '</a>']) ?></p>
        <button class="btn btn-brand btn-lg" type="submit"><span class="spinner-border spinner-border-sm me-2" aria-hidden="true" hidden></span><span class="btn-label"><?= e($intent === 'start' ? __('Send') : __('Request a Demo')) ?></span></button>
      </form>
      <?= View::capture('website/partials/form_success', ['title' => __('Request received'), 'again' => __('Send another request')]) ?>
    </div>
    <div class="col-lg-5">
      <div class="side-card">
        <?php if (App\Controllers\Site\SiteController::demoAvailable()): ?><div class="mb-4 pb-3 border-bottom"><h2 class="h5"><?= e(__('Prefer to look around first?')) ?></h2><?= App\Core\View::capture('website/partials/demo_button', ['btn' => 'btn-outline', 'class' => 'd-block', 'note' => true]) ?></div><?php endif; ?>
        <h2 class="h5"><?= e(__('What happens next')) ?></h2>
        <ol class="steps">
          <li><?= e(__('We read your request and reply by email.')) ?></li>
          <li><?= e(__('We agree a time for a walkthrough of the software.')) ?></li>
          <li><?= e(__('If PoultryPro suits you, we send a quote.')) ?></li>
          <li><?= e(__('We set up your organisation, farms and users.')) ?></li>
        </ol>
        <p class="small text-muted mb-0"><i class="bi bi-envelope me-1" aria-hidden="true"></i><a href="mailto:<?= e(public_email()) ?>" dir="ltr"><?= e(public_email()) ?></a></p>
      </div>
    </div>
  </div>
</div></section>

<?php
use App\Core\View;
use App\Services\Features;

$email = public_email();
$formOn = Features::enabled('contact_form');
$field = function (string $name, string $id) {
    $err = field_error($name);
    return [$err ? ' is-invalid' : '', '<div class="invalid-feedback" data-error-for="' . e($name) . '" id="' . e($id) . '_err">' . e((string) $err) . '</div>'];
};
?>
<?= View::capture('website/partials/page_head', ['eyebrow' => __('Contact'), 'title' => __('Contact us'), 'lead' => __('Send us a message about the software, your account or our guides. We reply by email.')]) ?>
<section class="sec" id="form"><div class="container-xl">
  <div class="row g-5">
    <div class="col-lg-7">
      <?php if ($formOn): ?>
      <form method="post" action="<?= e(url('contact')) ?>" class="form-card" data-ajax-form novalidate data-failed="<?= e(__('Something went wrong. Please try again.')) ?>" data-offline="<?= e(__('We could not reach the server. Check your connection and try again.')) ?>">
        <?= csrf_field() ?><?= View::capture('website/partials/form_traps') ?>
        <input type="hidden" name="message_type" value="contact">
        <div class="form-alert alert alert-danger py-2" role="alert" hidden></div>
        <div class="row g-3">
          <?php [$c, $fb] = $field('name', 'c_name'); ?>
          <div class="col-md-6"><label class="form-label" for="c_name"><?= e(__('Full name')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" id="c_name" name="name" value="<?= e(old('name')) ?>" required maxlength="120" autocomplete="name" aria-describedby="c_name_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('email', 'c_email'); ?>
          <div class="col-md-6"><label class="form-label" for="c_email"><?= e(__('Email address')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" type="email" id="c_email" name="email" value="<?= e(old('email')) ?>" required maxlength="160" autocomplete="email" dir="ltr" aria-describedby="c_email_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('subject', 'c_subject'); ?>
          <div class="col-12"><label class="form-label" for="c_subject"><?= e(__('Subject')) ?> <span class="req" aria-hidden="true">*</span></label><input class="form-control<?= $c ?>" id="c_subject" name="subject" value="<?= e(old('subject')) ?>" required maxlength="200" aria-describedby="c_subject_err"><?= $fb ?></div>
          <?php [$c, $fb] = $field('message', 'c_msg'); ?>
          <div class="col-12"><label class="form-label" for="c_msg"><?= e(__('Message')) ?> <span class="req" aria-hidden="true">*</span></label><textarea class="form-control<?= $c ?>" id="c_msg" name="message" rows="6" required maxlength="5000" aria-describedby="c_msg_err"><?= e(old('message')) ?></textarea><?= $fb ?></div>
        </div>
        <p class="form-text mt-3"><?= __h('We use your details only to reply. See our :link.', ['link' => '<a href="' . e(url('privacy-policy')) . '">' . e(__('Privacy Policy')) . '</a>']) ?></p>
        <button class="btn btn-brand btn-lg" type="submit"><span class="spinner-border spinner-border-sm me-2" aria-hidden="true" hidden></span><span class="btn-label"><?= e(__('Send message')) ?></span></button>
      </form>
      <?= View::capture('website/partials/form_success', ['title' => __('Message sent'), 'again' => __('Send another message')]) ?>
      <?php else: ?>
      <div class="form-card"><p class="mb-0"><?= e(__('Please email us and we will reply as soon as we can.')) ?> <a href="mailto:<?= e($email) ?>" dir="ltr"><?= e($email) ?></a></p></div>
      <?php endif; ?>
    </div>
    <div class="col-lg-5">
      <div class="side-card">
        <h2 class="h5"><?= e(__('Other ways to reach us')) ?></h2>
        <p><i class="bi bi-envelope me-2" aria-hidden="true"></i><a href="mailto:<?= e($email) ?>" dir="ltr"><?= e($email) ?></a></p>
        <?php if (Features::enabled('demo_form')): ?><p><?= e(__('Want to see the software working?')) ?> <a href="<?= e(lurl('demo')) ?>"><?= e(__('Request a demo')) ?></a>.</p><?php endif; ?>
        <p class="mb-0"><?= e(__('We cannot give veterinary advice by message. For sick or dying birds, contact a local veterinarian straight away.')) ?></p>
      </div>
    </div>
  </div>
</div></section>

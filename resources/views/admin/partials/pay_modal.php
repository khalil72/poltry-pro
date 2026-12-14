<div class="modal fade" id="payModal" tabindex="-1" aria-labelledby="payTitle" aria-hidden="true"><div class="modal-dialog"><form class="modal-content" method="post" action="<?= e(url('admin/payments/record')) ?>" data-once>
  <?= csrf_field() ?>
  <input type="hidden" name="doc_type" id="payDocType"><input type="hidden" name="doc_id" id="payDocId">
  <div class="modal-header"><h2 class="modal-title h5" id="payTitle"><?= e(__('Record a payment')) ?></h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<?= e(__('Close')) ?>"></button></div>
  <div class="modal-body">
    <div class="mb-3"><label class="form-label"><?= e(__('Amount')) ?></label><input class="form-control" type="number" step="0.01" min="0.01" name="amount" id="payAmount" required><div class="form-text" id="payDue"></div></div>
    <div class="row g-3 mb-3">
      <div class="col-6"><label class="form-label"><?= e(__('Date')) ?></label><input class="form-control" type="date" name="payment_date" value="<?= e(date('Y-m-d')) ?>" required></div>
      <div class="col-6"><label class="form-label"><?= e(__('Method')) ?></label><select class="form-select" name="method"><option value="cash"><?= e(__('Cash')) ?></option><option value="bank_transfer"><?= e(__('Bank transfer')) ?></option><option value="cheque"><?= e(__('Cheque')) ?></option><option value="card"><?= e(__('Card')) ?></option><option value="mobile_wallet"><?= e(__('Mobile wallet')) ?></option></select></div>
    </div>
    <div class="mb-3"><label class="form-label"><?= e(__('Account')) ?></label><select class="form-select" name="account_id" required><option value=""><?= e(__('Choose…')) ?></option><?php foreach ($accounts as $a): ?><option value="<?= e($a['value']) ?>"><?= e($a['label']) ?></option><?php endforeach; ?></select></div>
    <div class="mb-0"><label class="form-label"><?= e(__('Reference')) ?></label><input class="form-control" name="reference_no" maxlength="80" placeholder="<?= e(__('Cheque or transaction number')) ?>"></div>
  </div>
  <div class="modal-footer"><button type="button" class="btn btn-link" data-bs-dismiss="modal"><?= e(__('Close')) ?></button><button class="btn btn-primary"><?= e(__('Record payment')) ?></button></div>
</form></div></div>

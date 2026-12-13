<?php
$operator = config('app.company_legal_name') ?: setting('company_name', 'PoultryPro');
?>
<section class="page-head page-head-legal">
  <div class="container-xl narrow">
    <p class="eyebrow"><?= e(__('Legal')) ?></p>
    <h1><?= e($title) ?></h1>
    <p class="updated"><?= e(__('Last updated: :date', ['date' => fdate($updated)])) ?></p>
  </div>
</section>

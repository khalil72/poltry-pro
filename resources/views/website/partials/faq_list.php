<div class="faq-list">
  <?php foreach ($faqs as $i => [$q, $a]): ?>
    <details class="faq-item" <?= $i === 0 && !empty($openFirst) ? 'open' : '' ?>>
      <summary><?= e($q) ?></summary>
      <p><?= e($a) ?></p>
    </details>
  <?php endforeach; ?>
</div>

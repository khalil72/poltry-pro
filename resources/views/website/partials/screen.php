<figure class="screen <?= e($class ?? '') ?>">
  <div class="screen-bar" aria-hidden="true"><span></span><span></span><span></span></div>
  <img src="<?= e(asset('images/screens/' . $file)) ?>" alt="<?= e($alt) ?>" width="<?= (int) ($w ?? 1440) ?>" height="<?= (int) ($h ?? 900) ?>" <?= empty($eager) ? 'loading="lazy"' : 'fetchpriority="high"' ?> decoding="async">
</figure>

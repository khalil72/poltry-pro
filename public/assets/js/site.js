(function () {
  'use strict';
  var nav = document.getElementById('topnav');
  function onScroll() { if (nav) nav.classList.toggle('scrolled', window.scrollY > 8); }
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();

  var calm = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Hero heading: each word rises in turn. The text itself is unchanged, only wrapped.
  document.querySelectorAll('[data-split]').forEach(function (h) {
    if (calm || h.children.length) return;
    var words = h.textContent.trim().split(/\s+/);
    h.textContent = '';
    words.forEach(function (w, i) {
      var s = document.createElement('span'); s.className = 'w'; s.style.setProperty('--i', i); s.textContent = w;
      h.appendChild(s);
      if (i < words.length - 1) h.appendChild(document.createTextNode(' '));
    });
    h.classList.add('is-split');
  });

  // Sections fade up as they scroll into view; items in the same grid follow one another.
  var reveal = document.querySelectorAll('[data-reveal]');
  if (calm || !('IntersectionObserver' in window)) {
    reveal.forEach(function (el) { el.classList.add('is-in'); });
  } else {
    reveal.forEach(function (el) {
      var sibs = Array.prototype.filter.call(el.parentNode.children, function (c) { return c.hasAttribute('data-reveal'); });
      if (sibs.length > 2) el.style.setProperty('--d', (sibs.indexOf(el) % 4) * 0.08 + 's');
    });
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) { if (en.isIntersecting) { en.target.classList.add('is-in'); io.unobserve(en.target); } });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
    reveal.forEach(function (el) { io.observe(el); });
    // Anything already above the fold or jumped past (links to #anchors, fast scrolling) shows at once.
    var pending = 0;
    function sweep() {
      pending = 0;
      reveal.forEach(function (el) { if (!el.classList.contains('is-in') && el.getBoundingClientRect().top < window.innerHeight) { el.classList.add('is-in'); io.unobserve(el); } });
    }
    window.addEventListener('scroll', function () { if (!pending) pending = requestAnimationFrame(sweep); }, { passive: true });
    window.addEventListener('load', sweep);
    window.addEventListener('beforeprint', function () { reveal.forEach(function (el) { el.classList.add('is-in'); }); });
  }

  // Hero picture leans gently toward the pointer (mouse and pen only).
  var tilt = document.querySelector('[data-tilt]');
  if (tilt && !calm && window.matchMedia('(hover: hover) and (pointer: fine) and (min-width: 992px)').matches) {
    var stage = tilt.querySelector('.hero-stage'), rtl = document.documentElement.dir === 'rtl', raf = 0;
    tilt.addEventListener('pointermove', function (ev) {
      var r = tilt.getBoundingClientRect(), x = (ev.clientX - r.left) / r.width - 0.5, y = (ev.clientY - r.top) / r.height - 0.5;
      cancelAnimationFrame(raf);
      raf = requestAnimationFrame(function () {
        stage.style.setProperty('--ry', ((rtl ? 10 : -10) + x * 12).toFixed(2) + 'deg');
        stage.style.setProperty('--rx', (5 - y * 10).toFixed(2) + 'deg');
      });
    });
    tilt.addEventListener('pointerleave', function () { stage.style.removeProperty('--ry'); stage.style.removeProperty('--rx'); });
  }

  // "Welcome" in each language on the hero; goes round twice, then rests on the first.
  var cycle = document.querySelector('[data-cycle]');
  if (cycle && !calm) {
    var words = cycle.children, at = 0, steps = 0;
    var timer = setInterval(function () {
      if (document.hidden) return;
      words[at].classList.remove('is-on'); at = (at + 1) % words.length; words[at].classList.add('is-on');
      if (++steps >= words.length * 2) clearInterval(timer);
    }, 2200);
  }

  // Language preview: tabs with arrow keys, plays through the languages while in view until someone takes over.
  var tabsBox = document.querySelector('[data-lang-tabs]');
  if (tabsBox) {
    var tabs = Array.prototype.slice.call(tabsBox.querySelectorAll('[role=tab]')), pauseBtn = document.querySelector('[data-lang-pause]');
    var cur = Math.max(0, tabs.findIndex(function (t) { return t.getAttribute('aria-selected') === 'true'; })), dwell = 3600, auto = !calm, seen = false, loop = 0;
    function show(i, focus) {
      cur = (i + tabs.length) % tabs.length;
      tabs.forEach(function (t, k) {
        var on = k === cur, panel = document.getElementById(t.getAttribute('aria-controls'));
        t.setAttribute('aria-selected', on ? 'true' : 'false'); t.tabIndex = on ? 0 : -1;
        panel.classList.toggle('is-active', on);
      });
      if (focus) tabs[cur].focus();
    }
    function stopAuto() {
      auto = false; clearInterval(loop); tabsBox.classList.remove('is-auto');
      if (pauseBtn) { pauseBtn.setAttribute('aria-pressed', 'true'); pauseBtn.querySelector('span').textContent = pauseBtn.dataset.play; pauseBtn.querySelector('i').className = 'bi bi-play-fill'; }
    }
    function startAuto() {
      auto = true; clearInterval(loop);
      tabsBox.style.setProperty('--dwell', dwell / 1000 + 's');
      tabsBox.classList.remove('is-auto'); void tabsBox.offsetWidth; tabsBox.classList.add('is-auto');
      loop = setInterval(function () {
        if (document.hidden || !seen) return;
        show(cur + 1);
        tabsBox.classList.remove('is-auto'); void tabsBox.offsetWidth; tabsBox.classList.add('is-auto');
      }, dwell);
      if (pauseBtn) { pauseBtn.setAttribute('aria-pressed', 'false'); pauseBtn.querySelector('span').textContent = pauseBtn.dataset.pause; pauseBtn.querySelector('i').className = 'bi bi-pause-fill'; }
    }
    tabs.forEach(function (t, k) {
      t.addEventListener('click', function () { stopAuto(); show(k); });
      t.addEventListener('keydown', function (ev) {
        var step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[ev.key];
        if (document.documentElement.dir === 'rtl' && (ev.key === 'ArrowRight' || ev.key === 'ArrowLeft')) step = -step;
        if (ev.key === 'Home') { ev.preventDefault(); stopAuto(); show(0, true); }
        else if (ev.key === 'End') { ev.preventDefault(); stopAuto(); show(tabs.length - 1, true); }
        else if (step) { ev.preventDefault(); stopAuto(); show(cur + step, true); }
      });
    });
    if (pauseBtn && !calm) {
      pauseBtn.hidden = false;
      pauseBtn.addEventListener('click', function () { if (auto) stopAuto(); else startAuto(); });
    }
    if (auto && 'IntersectionObserver' in window) {
      new IntersectionObserver(function (en) { seen = en[0].isIntersecting; }, { threshold: 0.3 }).observe(tabsBox.closest('section'));
      startAuto();
    }
  }

  // Back to top, smoothly when motion is welcome.
  var up = document.querySelector('[data-to-top]');
  if (up) up.addEventListener('click', function (ev) { ev.preventDefault(); window.scrollTo({ top: 0, behavior: calm ? 'auto' : 'smooth' }); var s = document.querySelector('.skip'); if (s) s.focus({ preventScroll: true }); });

  // Remembers the language picked from the menu, for the dashboard sign-in page.
  document.querySelectorAll('.lang-menu [data-locale], .foot-langs [data-locale]').forEach(function (a) {
    a.addEventListener('click', function () {
      document.cookie = 'pp_locale=' + encodeURIComponent(a.dataset.locale) + ';path=' + (window.PP ? PP.cookiePath : '/') + ';max-age=31536000;samesite=lax';
    });
  });

  // Cookie settings: Google's consent message when ads are live, otherwise a short explanation.
  var cs = document.getElementById('cookieSettings');
  if (cs) cs.addEventListener('click', function () {
    if (window.PP && PP.ads && window.googlefc && googlefc.callbackQueue) {
      googlefc.callbackQueue.push(googlefc.showRevocationMessage);
    } else if (window.bootstrap) {
      new bootstrap.Modal(document.getElementById('cookieModal')).show();
    }
  });

  // Website forms (Request a Demo, Contact): sent in the background with loading, error and success states.
  // Without JavaScript the same forms post normally and the page shows the result.
  function hexId() { var a = new Uint8Array(12); (window.crypto || window.msCrypto).getRandomValues(a); return Array.prototype.map.call(a, function (b) { return ('0' + b.toString(16)).slice(-2); }).join(''); }
  document.querySelectorAll('form[data-ajax-form]').forEach(function (form) {
    var btn = form.querySelector('button[type=submit]'), spin = btn.querySelector('.spinner-border');
    var alertBox = form.querySelector('.form-alert'), done = form.parentNode.querySelector('.form-success');
    function busy(on) { btn.disabled = on; spin.hidden = !on; form.setAttribute('aria-busy', on ? 'true' : 'false'); }
    function clearErrors() {
      alertBox.hidden = true; alertBox.textContent = '';
      form.querySelectorAll('.is-invalid').forEach(function (el) { el.classList.remove('is-invalid'); el.removeAttribute('aria-invalid'); });
      form.querySelectorAll('[data-error-for]').forEach(function (el) { el.textContent = ''; });
    }
    function showErrors(errors, message) {
      var first = null;
      Object.keys(errors || {}).forEach(function (name) {
        var input = form.querySelector('[name="' + name + '"]'), box = form.querySelector('[data-error-for="' + name + '"]');
        if (input) { input.classList.add('is-invalid'); input.setAttribute('aria-invalid', 'true'); first = first || input; }
        if (box) { box.textContent = errors[name]; box.style.display = 'block'; }
      });
      if (message) { alertBox.textContent = message; alertBox.hidden = false; }
      (first || alertBox).focus();
    }
    form.addEventListener('submit', function (ev) {
      if (!window.fetch || !window.FormData) return;
      ev.preventDefault();
      if (btn.disabled) return;
      clearErrors();
      if (!form.checkValidity()) {
        var errs = {};
        Array.prototype.forEach.call(form.elements, function (el) { if (el.name && el.willValidate && !el.validity.valid) errs[el.name] = el.validationMessage; });
        showErrors(errs, '');
        return;
      }
      var once = form.querySelector('[name=_once]');
      if (once) once.value = hexId(); // a new one-time token for every attempt, so a corrected form can be sent again
      busy(true);
      fetch(form.action, { method: 'POST', body: new FormData(form), credentials: 'same-origin', headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' } })
        .then(function (r) { return r.json().catch(function () { return { ok: false }; }); })
        .then(function (res) {
          busy(false);
          if (!res.ok) { showErrors(res.errors, res.message || form.dataset.failed || 'Something went wrong. Please try again.'); return; }
          form.reset();
          form.hidden = true;
          done.querySelector('.success-message').textContent = res.message || '';
          var ref = done.querySelector('.success-ref');
          ref.hidden = !res.reference; ref.querySelector('strong').textContent = res.reference || '';
          done.hidden = false; done.focus();
        })
        .catch(function () { busy(false); showErrors({}, form.dataset.offline || 'We could not reach the server. Check your connection and try again.'); });
    });
    if (done) done.querySelector('[data-form-again]').addEventListener('click', function () { done.hidden = true; form.hidden = false; clearErrors(); form.querySelector('input:not([type=hidden]),select,textarea').focus(); });
  });

  // Prevents a double click from sending a form twice.
  document.addEventListener('submit', function (ev) {
    var form = ev.target;
    if (form.method.toLowerCase() !== 'post' || form.hasAttribute('data-ajax-form')) return;
    setTimeout(function () { form.querySelectorAll('button:not([type=button])').forEach(function (b) { b.disabled = true; }); }, 0);
  });

  // Translator
  var tool = document.getElementById('translator');
  if (!tool) return;
  var $ = function (id) { return document.getElementById(id); };
  var input = $('t_input'), output = $('t_output'), src = $('t_source'), tgt = $('t_target'), go = $('t_go'), status = $('t_status'), count = $('t_count');
  var msgs = $('t_msgs').dataset, max = parseInt(tool.dataset.max, 10);
  function updateCount() { count.textContent = input.value.length.toLocaleString() + ' / ' + max.toLocaleString(); }
  input.addEventListener('input', updateCount);
  $('t_clear').addEventListener('click', function () { input.value = ''; output.value = ''; status.textContent = ''; updateCount(); input.focus(); });
  $('t_swap').addEventListener('click', function () {
    var from = src.value === 'auto' ? '' : src.value;
    if (!from) return;
    var to = tgt.value;
    tgt.value = from; src.value = to;
    if (output.value) { input.value = output.value; output.value = ''; updateCount(); }
  });
  $('t_copy').addEventListener('click', function () {
    if (!output.value) return;
    navigator.clipboard.writeText(output.value).then(function () { status.textContent = msgs.copied; });
  });
  go.addEventListener('click', function () {
    var text = input.value.trim();
    if (!text) { status.textContent = msgs.empty; input.focus(); return; }
    go.disabled = true; status.textContent = msgs.busy; output.setAttribute('aria-busy', 'true');
    fetch(tool.dataset.endpoint, {
      method: 'POST', credentials: 'same-origin',
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json', 'X-CSRF-Token': tool.dataset.csrf },
      body: JSON.stringify({ text: text, source: src.value, target: tgt.value })
    }).then(function (r) { return r.json(); }).then(function (j) {
      if (j.ok) { output.value = j.text; status.textContent = ''; } else { status.textContent = j.message || msgs.failed; }
    }).catch(function () { status.textContent = msgs.failed; }).then(function () { go.disabled = false; output.removeAttribute('aria-busy'); });
  });
  updateCount();
})();

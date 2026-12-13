(function () {
  'use strict';
  var nav = document.getElementById('topnav');
  function onScroll() { if (nav) nav.classList.toggle('scrolled', window.scrollY > 8); }
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();

  // Remembers the language picked from the menu, for the dashboard sign-in page.
  document.querySelectorAll('.lang-menu [data-locale]').forEach(function (a) {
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

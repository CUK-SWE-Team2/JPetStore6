/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
/* Shared progressive enhancements. Server validation remains authoritative. */
(function () {
  'use strict';

  var categoryDialog = document.getElementById('categoryDialog');
  var categoryTrigger = document.getElementById('openCategoryDialog');
  if (categoryDialog && categoryTrigger) {
    categoryTrigger.addEventListener('click', function () {
      if (!categoryDialog.open) {
        categoryDialog.showModal();
        document.body.classList.add('category-modal-open');
      }
    });
    document.getElementById('closeCategoryDialog').addEventListener('click', function () {
      categoryDialog.close();
    });
    // Native dialog handles Escape and makes background content inert.
    categoryDialog.addEventListener('close', function () {
      document.body.classList.remove('category-modal-open');
      categoryTrigger.focus();
    });
    categoryDialog.addEventListener('keydown', function (event) {
      if (event.key !== 'Tab') { return; }
      var controls = categoryDialog.querySelectorAll('button, a[href]');
      var first = controls[0];
      var last = controls[controls.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    });
    categoryDialog.addEventListener('click', function (event) {
      var bounds = categoryDialog.getBoundingClientRect();
      if (event.target === categoryDialog && (event.clientX < bounds.left || event.clientX > bounds.right ||
          event.clientY < bounds.top || event.clientY > bounds.bottom)) {
        categoryDialog.close();
      }
    });
    window.addEventListener('pageshow', function () {
      if (!categoryDialog.open) { document.body.classList.remove('category-modal-open'); }
    });
  }

  var purchase = document.getElementById('purchaseConfirmation');
  if (purchase) {
    var accepted = document.getElementById('responsibilityAccepted');
    var confirm = purchase.querySelector('input[value="Confirm"]');
    var status = document.getElementById('purchaseStatus');
    var submitting = false;
    function sync() { confirm.disabled = !accepted.checked; }
    accepted.addEventListener('change', sync);
    sync();
    purchase.addEventListener('submit', function (event) {
      if (submitting) { event.preventDefault(); return; }
      var cancel = event.submitter && event.submitter.hasAttribute('formnovalidate');
      if (!cancel && !accepted.checked) {
        event.preventDefault();
        accepted.focus();
        return;
      }
      submitting = true;
      confirm.disabled = true;
      // Keep the cancel submitter enabled: its formaction must reach the server.
      status.textContent = cancel ? '구매를 취소하고 있습니다…' : '주문을 처리하고 있습니다. 잠시 기다려 주세요…';
      purchase.setAttribute('aria-busy', 'true');
    });
    window.addEventListener('pageshow', function () {
      submitting = false;
      purchase.removeAttribute('aria-busy');
      status.textContent = '';
      sync();
    });
  }

  document.querySelectorAll('#Recommendation form').forEach(function (form) {
    var busy = false;
    var status = document.createElement('p');
    status.className = 'loading-status';
    status.setAttribute('role', 'status');
    status.setAttribute('aria-live', 'polite');
    form.appendChild(status);
    form.addEventListener('submit', function (event) {
      if (busy) { event.preventDefault(); return; }
      busy = true;
      form.setAttribute('aria-busy', 'true');
      status.textContent = (form.getAttribute('action') || '').indexOf('/recommendation/chat/') >= 0
        ? 'AI가 답변을 준비하고 있어요. 10초 이상 걸릴 수 있어요…' : '답변을 처리하고 있어요. 잠시 기다려 주세요…';
      form.querySelectorAll('button[type="submit"]').forEach(function (button) { button.disabled = true; });
    });
    window.addEventListener('pageshow', function () {
      busy = false;
      status.textContent = '';
      form.removeAttribute('aria-busy');
      form.querySelectorAll('button[type="submit"]').forEach(function (button) { button.disabled = false; });
    });
  });

  // Review save/delete: ignore repeated clicks while the request is in flight.
  document.querySelectorAll('form[action$="/review/save"], form[action$="/review/delete"]').forEach(function (form) {
    var busy = false;
    form.addEventListener('submit', function (event) {
      if (busy) { event.preventDefault(); return; }
      busy = true;
      form.setAttribute('aria-busy', 'true');
      form.querySelectorAll('button[type="submit"]').forEach(function (button) { button.disabled = true; });
    });
    window.addEventListener('pageshow', function () {
      busy = false;
      form.removeAttribute('aria-busy');
      form.querySelectorAll('button[type="submit"]').forEach(function (button) { button.disabled = false; });
    });
  });

  // Chat answer: Enter sends, Shift+Enter inserts a newline. Enter that confirms IME composition (Korean) must not send.
  var answerBox = document.querySelector('#Recommendation form[action$="/chat/answer"] textarea');
  if (answerBox) {
    answerBox.addEventListener('keydown', function (event) {
      if (event.key !== 'Enter' || event.shiftKey || event.isComposing || event.keyCode === 229) { return; }
      event.preventDefault();
      answerBox.form.requestSubmit();
    });
  }

  // Legacy table-based forms gain accessible names without changing their bindings.
  document.querySelectorAll('#Catalog input:not([type="hidden"]), #Catalog select').forEach(function (input) {
    if (input.labels && input.labels.length || input.hasAttribute('aria-label') ||
        /^(submit|checkbox|radio)$/.test(input.type)) { return; }
    var row = input.closest('tr');
    var label = row && row.querySelector('td');
    input.setAttribute('aria-label', label ? label.textContent.trim() : input.name);
  });
}());

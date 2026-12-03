(() => {
  const toggle = document.querySelector('.newsletter-toggle');
  const panel = document.querySelector('#newsletter-panel');
  const close = panel?.querySelector('.newsletter-close');
  if (!toggle || !panel || !close) return;

  function setOpen(open) {
    panel.hidden = !open;
    toggle.setAttribute('aria-expanded', String(open));
    toggle.querySelector('span').textContent = open ? '\u2212' : '+';
    if (open) panel.querySelector('input[type="email"]').focus();
    else toggle.focus();
  }

  panel.classList.add('newsletter-drawer');
  panel.hidden = true;
  toggle.hidden = false;
  close.hidden = false;
  toggle.addEventListener('click', () => setOpen(panel.hidden));
  close.addEventListener('click', () => setOpen(false));
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape' && !panel.hidden) setOpen(false);
  });
})();

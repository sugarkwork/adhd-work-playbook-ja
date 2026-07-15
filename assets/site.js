(() => {
  const root = document.documentElement;
  const button = document.querySelector('.menu-button');
  const closeNav = () => {
    root.classList.remove('nav-open');
    if (button) button.setAttribute('aria-expanded', 'false');
  };

  button?.addEventListener('click', () => {
    const isOpen = root.classList.toggle('nav-open');
    button.setAttribute('aria-expanded', String(isOpen));
  });
  document.querySelectorAll('[data-close-nav], .toc a, .sidebar-foot a').forEach((element) => {
    element.addEventListener('click', closeNav);
  });
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') closeNav();
  });

  const markerLabels = new Set(['30秒で結論', '2分実験', '合わないとき', '1つだけやる', '根拠メモ', '最後の2分実験']);
  document.querySelectorAll('article h2').forEach((heading) => {
    const label = heading.textContent.replace(/\s+/g, ' ').trim();
    if (markerLabels.has(label) || label.startsWith('2分実験')) heading.classList.add('chapter-marker');
  });

  document.querySelectorAll('article a[href^="http"]').forEach((link) => {
    link.target = '_blank';
    link.rel = 'noopener noreferrer';
  });
})();

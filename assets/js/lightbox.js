// Lightbox tylko dla obrazków oznaczonych w markdownie: ![opis](x.png){: .zoom}
// Kliknięcie otwiera pełny obrazek na cały ekran (z przewijaniem); zamknięcie:
// kliknięcie, Esc lub przycisk ×.
(function () {
  var images = document.querySelectorAll('img.zoom');
  if (!images.length) return;

  var overlay = document.createElement('div');
  overlay.className = 'lightbox';
  overlay.setAttribute('role', 'dialog');
  overlay.setAttribute('aria-modal', 'true');
  overlay.hidden = true;

  var close = document.createElement('button');
  close.className = 'lightbox-close';
  close.type = 'button';
  close.setAttribute('aria-label', 'Zamknij');
  close.textContent = '×';

  var prev = document.createElement('button');
  prev.className = 'lightbox-nav lightbox-prev';
  prev.type = 'button';
  prev.setAttribute('aria-label', 'Poprzedni');
  prev.textContent = '\u2039';

  var next = document.createElement('button');
  next.className = 'lightbox-nav lightbox-next';
  next.type = 'button';
  next.setAttribute('aria-label', 'Następny');
  next.textContent = '\u203a';

  var full = document.createElement('img');
  overlay.appendChild(full);
  overlay.appendChild(prev);
  overlay.appendChild(next);
  overlay.appendChild(close);
  document.body.appendChild(overlay);

  var opener = null;
  var group = [];

  // Obrazki z tym samym data-group tworzą galerię (strzałki, klawisze ←/→).
  function groupOf(img) {
    var name = img.dataset.group;
    if (!name) return [img];
    return Array.prototype.filter.call(images, function (i) {
      return i.dataset.group === name;
    });
  }

  function step(delta) {
    if (group.length < 2) return;
    var n = (group.indexOf(opener) + delta + group.length) % group.length;
    show(group[n]);
  }

  function show(img) {
    opener = img;
    full.src = img.currentSrc || img.src;
    full.alt = img.alt;
    overlay.scrollTop = 0;
  }

  function open(img) {
    group = groupOf(img);
    prev.hidden = next.hidden = group.length < 2;
    opener = img;
    full.src = img.currentSrc || img.src;
    full.alt = img.alt;
    overlay.hidden = false;
    overlay.scrollTop = 0;
    document.body.classList.add('lightbox-open');
    close.focus();
  }

  function hide() {
    overlay.hidden = true;
    full.removeAttribute('src');
    document.body.classList.remove('lightbox-open');
    if (opener) opener.focus();
  }

  images.forEach(function (img) {
    img.tabIndex = 0;
    img.addEventListener('click', function () { open(img); });
    img.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); open(img); }
    });
  });

  prev.addEventListener('click', function (e) { e.stopPropagation(); step(-1); });
  next.addEventListener('click', function (e) { e.stopPropagation(); step(1); });
  overlay.addEventListener('click', hide);
  document.addEventListener('keydown', function (e) {
    if (overlay.hidden) return;
    if (e.key === 'Escape') hide();
    else if (e.key === 'ArrowLeft') step(-1);
    else if (e.key === 'ArrowRight') step(1);
  });
})();

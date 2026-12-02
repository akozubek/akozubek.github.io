/* Dołącz ten skrypt na końcu każdego pliku sekcji (tuż przed </body>):
     <script src="../shared/auto-wysokosc.js"></script>

   Co robi, gdy plik jest osadzony w index.html:
   1. wysyła swoją wysokość do index.html, żeby ramka nie ucinała treści
      (działa także przy otwieraniu plików z dysku, file://),
   2. zmienia tło wokół „kartki” na białe i zdejmuje cień,
      żeby sekcja zlewała się ze stroną.
   Gdy otwierasz plik samodzielnie, nic się nie zmienia. */
(function () {
  if (window.parent === window) return; // plik otwarty samodzielnie

  // --- wygląd w ramce ---
  var css = document.createElement("style");
  css.textContent =
    "html,body{background:#fff !important;}" +
    ".page{box-shadow:none !important;}";
  (document.head || document.documentElement).appendChild(css);
  document.documentElement.classList.add("w-ramce"); // możesz tego użyć we własnym CSS

  // --- wysokość ---
  var ostatnia = 0;
  function wyslij() {
    if (!document.body) return;
    // mierzymy samą treść (body), a nie okno ramki – dzięki temu ramka może się też zmniejszyć
    var h = Math.ceil(document.body.getBoundingClientRect().height);
    if (h && h !== ostatnia) {
      ostatnia = h;
      window.parent.postMessage({ typ: "badam-wysokosc", wysokosc: h }, "*");
    }
  }

  window.addEventListener("load", wyslij);
  window.addEventListener("resize", wyslij);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(wyslij);
  if (window.ResizeObserver) {
    var obserwuj = function () { new ResizeObserver(wyslij).observe(document.body); };
    if (document.body) obserwuj(); else document.addEventListener("DOMContentLoaded", obserwuj);
  }
  // index.html prosi o ponowny pomiar po przełączeniu zakładki
  window.addEventListener("message", function (e) {
    if (e.data && e.data.typ === "badam-zmierz") { ostatnia = 0; wyslij(); }
  });
  wyslij();
})();

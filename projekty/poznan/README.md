# Poznań w danych – szkielet strony

## Struktura
```
index.html               ← zakładki + lista plików (stała PROPOZYCJE na górze)
shared/sekcja.css        ← wspólne style sekcji (kolory BADAM, Open Sans)
shared/auto-wysokosc.js  ← dopasowuje wysokość ramki do treści
propozycja-1/*.html      ← Poznań w pigułce
propozycja-2/*.html      ← Doba w Poznaniu
propozycja-3/*.html      ← Poznań jako centrum aglomeracji
```

## Jak dodać / zmienić sekcję
1. Skopiuj dowolny plik sekcji, zmień nazwę i treść.
2. Dopisz ścieżkę do listy `pliki` w `index.html` (kolejność = kolejność na stronie).
3. Zostaw na końcu pliku `<script src="../shared/auto-wysokosc.js"></script>`.

Każdy plik sekcji możesz też otworzyć samodzielnie w przeglądarce.

## Uruchamianie
- Najprościej: dwuklik w `index.html`.
- Pewniej (np. gdy sekcja wczytuje CSV/JSON): w folderze uruchom
  `python -m http.server` i wejdź na http://localhost:8000
- Działa bez zmian na GitHub Pages / Netlify.

## Uwagi
- Nie używaj w sekcjach `height: 100vh` – ramka dopasowuje się do treści.
- Link do konkretnej propozycji: `index.html#pigulka`, `#doba`, `#aglomeracja`.
- Zakładki obsługują klawiaturę (strzałki, Home, End) i czytniki ekranu.

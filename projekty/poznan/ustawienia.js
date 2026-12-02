/* =====================================================================
   TWÓJ PLIK USTAWIEŃ – tylko tu wpisujesz imię i listę plików.
   index.html możesz podmieniać na nowsze wersje, ten plik zostaje.
   ===================================================================== */
const AUTOR = "Agnieszka Kozubek-Krycuń";   // ← wpisz tu swoje imię i nazwisko

const PROPOZYCJE = [
  {
    id: "pigulka",
    tytul: "Poznań w pigułce",
    pliki: [
      "propozycja-1/01-podstawowe-informacje.html",
      "propozycja-1/02-mieszkancy.html",
      "propozycja-1/03-praca.html",
      "propozycja-1/edukacja_poznan_szkoly.html",
      "propozycja-1/edukacja_poznan_uczelnie_v2.html"
    ],
    karuzela: true,
    komentarz: [ "W tej propozycji slajdy są oparte głównie na danych z 2025 roku. Pomysł jest taki, żeby pokazać stan miasta w wybranym momencie. Na niektórych slajdach dane pochodzą z roku szkolnego 2024/2025 albo są starsze, bo nowsze nie były dostępne."]
  },
  {
    id: "doba",
    tytul: "Doba w Poznaniu",
    pliki: [
      "propozycja-2/doba-w-poznaniu.html"
    ],
    komentarz: [ "Propozycja: Typowy dzień z życia miasta. Wartości z życia miasta przeliczone na jeden dzień i ułożone wedłgu godzin. Zestaw danych można zmieniać: zespół Badam może dobrać je do tematu, który chce wyróżnić albo bieżącego miesiąca, np. we wrześniu skupić się szkołach, w pażdzierniku na studentach."]
  },
  {
    id: "aglomeracja",
    tytul: "Poznań jako centrum aglomeracji",
    pliki: [
      "propozycja-3/poznan-makieta-2.html"
    ],
    komentarz: [ "Tym, co najbardziej uderzyło mnie w danych miejskich Poznania, jest wpływ miasta na cały region i przyciąganie do miasta ludzi z całego regionu. Poznań świadczy usługi nie tylko dla mieszkańcóœ miasta, ale także dla mieszkańców okolicznych gmin, a często dla całej Wielkopolski.","Pomysł jest taki, że charakterystyczne budynki w Poznaniu (Collegium Maius, biurowiec Bałtyk, szpital na Prostej, itp.) symbolizują różne funkcje, jakie miasto pełni wobec regionu.  To tylko makieta zrobiona z pomocą AI. Właściwą wersję powinien przygotować grafik (nie ja), który umie to narysować w mniej schematycznych sposób niż AI."]
  }
];

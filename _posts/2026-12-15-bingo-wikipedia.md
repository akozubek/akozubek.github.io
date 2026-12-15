---
layout: post
title: "Jak stworzyłam oś czasu Wikipedii z pomocą AI"
categories: journal
tags: [ai, bingo, wikipedia]
lightbox: true
image: /assets/img/2026-12-15-bingo-wikipedia/cover-kolaz.jpg
---



We wrześniu wzięłam udział w trzeciej edycji wolontariatu [BINGO](https://bingo.jezykdanych.pl/) organizowanego przez Klaudię Stano. Moja praca dostała wyróżnienie (jupi!). Można ją zobaczyć tutaj: [Oś czasu Wikipedii](/projekty/wikipedia)


## Co to jest BINGO

BINGO to wolontariat dla analityków danych. Nazwa „BINGO” to połączenie BI (*Business Intelligence*) i NGO (*non-governmental organization*, czyli organizacja pozarządowa). Każda edycja BINGO wspiera inną organizację pozarządową.  Organizacja dostarcza swoje dane, identyfikację wizualną i wskazuje swoje potrzeby w zakresie analizy danych. Zadaniem uczestników jest przygotowanie materiałów odpowiadających na potrzeby organizacji, np. wykonanie analizy danych, przygotowanie prezentacji dla sponsorów, przygotowanie materiałów edukacyjnych opartych na danych.

Chciałam wziąć udział w tej akcji, od kiedy pierwszy raz o niej usłyszałam, i we wrześniu wreszcie się udało.


## Trzecia edycja BINGO: 25-lecie polskiej Wikipedii

Trzecia edycja BINGO pomagała organizacji **Wikimedia Polska**. Zadanie polegało na przygotowaniu wizualizacji z okazji **25-lecia polskiej Wikipedii**. 

Wikimedia Polska dostarczyła historyczne statystyki polskiej Wikipedii. Pokazują one, jak zmieniała się w czasie liczba nowych artykułów, wyświetleń, edycji poszczególnych artykułów oraz nowych i aktywnych edytorów. Dokładne dane można zobaczyć w [repozytorium GitHub projektu](https://github.com/bi-ngo-wolontariat/BI_NGO-2026-Wikimedia-Polska).

Oczywiście można było również uwzględnić dodatkowe dane spoza zestawu przygotowanego przez organizatorów.


## Pomysł na wizualizację: oś czasu

Wrzuciłam dane do Postgresa i zaczęłam je oglądać. W zasadzie od początku miałam pomysł na oś czasu, która pokaże **wydarzenia w polskiej Wikipedii na tle wydarzeń na świecie.** 


## Koncepcja graficzna

Samodzielne przygotowanie ładnej osi czasu od zera przekracza moje zdolności graficzne. Dlatego postanowiłam zobaczyć, co uda mi się osiągnąć z AI. 

Najpierw zwróciłam się do Gemini. Mam apkę Gemini na telefonie, więc to było szybkie zapytanie. Wynik poniżej. Graficznie typowo „ejajowe” paskudztwo. Ale powiedzmy, że duch jest właściwy: oś czasu jest wzbogacona wykresami i elementami graficznymi. 



![Pionowa infografika „Timeline polskiej Wikipedii” wygenerowana przez Gemini: oś czasu z ikonami i datami od 2001 roku oraz dwoma wykresami, liczby haseł i aktywnych redaktorów](/assets/img/2026-12-15-bingo-wikipedia/1-gemini.png "Pierwsza próba: propozycja Gemini – kliknij, aby powiększyć"){: .zoom .wide}


Kolejnym narzędziem, którego spróbowałam, był Claude. Podeszłam do zadania bardziej systematycznie. Wrzuciłam do niego identyfikację wizualną Wikipedii dostarczoną przez Wikimedia Polska, opisałam z grubsza swój pomysł na oś czasu i poprosiłam o wygenerowanie propozycji. Trochę porozmawialiśmy i w ciągu kilku minut Claude zaproponował **trzy koncepcje graficzne** (klasyczna oś czasu, lista, bloki) **w dwóch wersjach kolorystycznych**, Core i Legacy.




<style>
/* Pojedyncze obrazki, które mają być większe niż domyślne miniatury (1 i 4) */
img.zoom.wide {
  width: 400px;
}

/* Rząd miniatur: trzy układy prototypu obok siebie (tylko ten artykuł) */
.gallery-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1rem;
  margin: 1.5em 0;
}

.gallery-row figure {
  margin: 0;
}

.gallery-row .crop {
  position: relative;
  overflow: hidden;
  border-radius: 12px;
  border: 1px solid #e5e7eb;
}

/* Ramka na wspólnym nagłówku (pierwsze ok. 33% wysokości zrzutu) */
.gallery-row.shared-header .crop::after {
  content: "";
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 32.8%;
  border-bottom: 2px dashed #1d4ed8;
  pointer-events: none;
}

.gallery-row img.zoom {
  display: block;
  width: 100%;
  max-height: none;
  margin: 0;
  border-radius: 0;
}

.gallery-row figcaption {
  margin-top: 0.4em;
  text-align: center;
  font-size: 0.9em;
  color: #6b7280;
}

@media (max-width: 30em) {
  .gallery-row { grid-template-columns: 1fr; }
}
</style>

<div class="gallery-row"><!-- kreska wyłączona tymczasowo: dodaj klasę shared-header do gallery-row -->
<figure>
<div class="crop"><img class="zoom" data-group="uklady" src="/assets/img/2026-12-15-bingo-wikipedia/2a.png" alt="Układ klasyczny: pionowa oś czasu, karty z wydarzeniami z lat 2001, 2003, 2005 i 2006 naprzemiennie po lewej i prawej stronie" title="Klasyczny układ osi czasu (paleta Legacy) – kliknij, aby powiększyć"></div>
<figcaption>Klasyczny</figcaption>
</figure>
<figure>
<div class="crop"><img class="zoom" data-group="uklady" src="/assets/img/2026-12-15-bingo-wikipedia/2b.png" alt="Układ lista: oś czasu po lewej stronie, karty z wydarzeniami ułożone jedna pod drugą" title="Układ „lista” (paleta Legacy) – kliknij, aby powiększyć"></div>
<figcaption>Lista</figcaption>
</figure>
<figure>
<div class="crop"><img class="zoom" data-group="uklady" src="/assets/img/2026-12-15-bingo-wikipedia/2c.png" alt="Układ bloki: jasnozielone pasy, w każdym rok i tytuł wydarzenia obok siebie, opis w wąskiej kolumnie" title="Układ „bloki” (paleta Legacy) – kliknij, aby powiększyć"></div>
<figcaption>Bloki</figcaption>
</figure>
</div>

Wow, mnie przygotowanie takiego interaktywnego menu zajęłoby co najmniej godzinę. Graficznie poprawnie. Podoba mi się koncepcja bloków, ale to nie do końca to, co mam w głowie. Próbujemy dalej.

Podejście numer 2 to też trzy wersje: krzywa wzrostu, almanach, rozdziały. Ta z rozdziałami nawet mi się podoba, ale to nadal nie to, co chciałabym pokazać.




<div class="gallery-row">
<figure>
<div class="crop"><img class="zoom" data-group="wersje" src="/assets/img/2026-12-15-bingo-wikipedia/3a.png" alt="Wersja A, krzywa wzrostu: tytuł „25 lat wspólnego pisania”, pod nim krzywa wzrostu i oś czasu z wydarzeniami oraz wykresem słupkowym liczby redaktorów" title="Wersja A: krzywa wzrostu – kliknij, aby powiększyć"></div>
<figcaption>Krzywa wzrostu</figcaption>
</figure>
<figure>
<div class="crop"><img class="zoom" data-group="wersje" src="/assets/img/2026-12-15-bingo-wikipedia/3b.png" alt="Wersja B, almanach: tytuł „Almanach 25-lecia”, trzy kluczowe liczby i wydarzenia zapisane jak wpisy w roczniku, z cytatem w środku" title="Wersja B: almanach – kliknij, aby powiększyć"></div>
<figcaption>Almanach</figcaption>
</figure>
<figure>
<div class="crop"><img class="zoom" data-group="wersje" src="/assets/img/2026-12-15-bingo-wikipedia/3c.png" alt="Wersja C, rozdziały: tytuł „Trzy rozdziały ćwierćwiecza” i kolorowe sekcje na całą szerokość – zielone „Początki” i niebieski „Wzrost” z wykresami kołowymi" title="Wersja C: rozdziały – kliknij, aby powiększyć"></div>
<figcaption>Rozdziały</figcaption>
</figure>
</div>


Podejście numer 3. Dałam Claude’owi Geminiowe paskudztwo jako inspirację. Gemini złapał ducha tego, co chciałam pokazać – klasyczna oś czasu, ale wzbogacona elementami interaktywnymi. I wreszcie Claude wypluł z siebie coś w miarę interesującego. Jest ładne i dość bliskie koncepcji, którą miałam w głowie.




![Podejście numer 3: oś czasu „25 lat polskiej Wikipedii” z wydarzeniami z lat 2001–2012 po obu stronach osi, ikonami w kółkach oraz wykresami liczby haseł i aktywnych redaktorów](/assets/img/2026-12-15-bingo-wikipedia/4.png "Podejście numer 3: oś czasu z ikonami i wykresami – kliknij, aby powiększyć"){: .zoom .wide}



## Dopracowanie wyglądu: mniej znaczy lepiej

Ta koncepcja graficzna w miarę mi się podoba. Popracujmy nad nią. Chciałam pokazywać wydarzenia w Wikipedii na tle wydarzeń na świecie. To od początku miała być myśl przewodnia, a w tej koncepcji w ogóle nie ma tego elementu. Kilka podejść później ustaliło się, że wydarzenia na świecie są po lewej, wydarzenia z Wikipedii są po prawej. Te na świecie są szare, a te z Wikipedii są granatowo-czarne. Dla mnie najbardziej przełomowym momentem było **wyrzucenie ikon przy wpisach**. Nagle projekt zyskał na lekkości wizualnej i stracił „ejajowość”. A ja wreszcie nie muszę się zastanawiać, jaka ikona symbolizuje „tworzenie artykułów przez boty”, a jaka „milion artykułów.”

![Wersja końcowa osi czasu „25 lat polskiej Wikipedii”](/assets/img/2026-12-15-bingo-wikipedia/5-final.png "Wersja końcowa – kliknij, aby powiększyć"){: .zoom .wide}

Jak teraz porównuję pierwsze szkice z wersją końcową, to na tym etapie **głównie usuwałam:** ikony, ramki wokół wykresów, tło wykresów.


## Co pokazać? Wybór wydarzeń

Równolegle z koncepcją graficzną pracowałam nad **właściwą treścią osi czasu**. Musiałam wybrać, jakie wydarzenia z historii Wikipedii pokażę i jakimi wykresami je zilustruję. Początki Wikipedii są ciekawe: kolejne kamienie milowe, wzrost liczby artykułów, czwarte miejsce na świecie. Około 2010 roku status Wikipedii się ustabilizował. Nie ma tak wielu przełomowych momentów, ot „nudny” stabilny wzrost.

Wybrałam też wydarzenia do części „na świecie”. To mój subiektywny wybór: wydarzenia ważne w ciągu ostatnich 25 lat, takie, do których później się odnoszę, oraz takie, które kilka, kilkanaście lat później wpłynęły na Wikipedię (np. premiera iPhone’a). 

Przy okazji musiałam odpierać zarzuty Claude’a, że przecież zamach na WTC nie ma nic wspólnego z historią polskiej Wikipedii. Słusznie, w zasadzie nie ma. Tylko że polska Wikipedia ruszyła kilkanaście dni po nim, a ja pamiętam, jak wstrząsający dla całego świata zachodniego był ten zamach. To bardzo mocno osadza jej początek we „wtedy”, w tym przełomowym momencie, gdy nasz świat się zmienił. (I żeby narzędzie się wymądrzało? Kto to widział, żeby ołówek krytykował rysunek, który za jego pomocą zrobiono.)


## Diabeł tkwi w tooltipach

Końcówka pracy nad tą osią czasu była najbardziej **żmudna**. Koncepcja graficzna i szkielet historii wymagały kilku iteracji, ale dopiero na końcu okazało się, ile jest szczegółów, które trzeba dopilnować. 

Każdy wykres miał być interaktywny, więc przy każdym trzeba było zadbać o tooltipy: co się wyświetla po najechaniu, w jakim formacie, z jaką jednostką. Tooltip miał w ogóle się wyświetlać, a przy niziutkich wykresach nie można wymagać od czytelnika, żeby trafił dokładnie w linię. Każdy wykres miał być minihistoryjką – trzeba było zadbać o tytuł, dopiski i legendę. AI nie jest najmądrzejszym redaktorem tekstu, więc każdy tekst musiałam napisać ręcznie. Trzeba było też zadbać o spójne zaokrąglanie liczb na różnych wykresach.

W którymś momencie zauważyłam, że oś nie przerysowuje się poprawnie przy zmianie rozmiaru ekranu i że źle wyświetla się na ekranie telefonu. Układ „świat po lewej, Wikipedia po prawej” na wąskim ekranie przestawał się mieścić, a wpisy nachodziły na siebie. Claude sam tego nie zauważył, poprawił dopiero, gdy mu kazałam. Nie poprawiałam tego ręcznie, tylko wytykałam błędy tak długo, aż moim zdaniem było OK.

Żadna z tych rzeczy nie jest trudna, ale było ich bardzo dużo i każda zabierała czas. **W dopilnowaniu szczegółów AI pomagało mi najmniej** – albo nie umiałam odpowiednio z niego skorzystać.


## Podsumowanie

Ludzkiej perspektywy nic nie zastąpi. Zazwyczaj mąż jest recenzentem moich wizualizacji, ale tym razem temat go w ogóle nie zainteresował, więc zostały mi tylko komentarze Claude’a. Ostatnie poprawki wprowadziłam już po udostępnieniu pracy na kanale Klubu Języka Danych. Ludzie podpowiedzieli mi, żeby zaznaczyć, że wykresy są interaktywne – świetny pomysł, na który sama bym nie wpadła. 

Bez AI nie przygotowałabym tak estetycznej pracy. Po prostu brakuje mi umiejętności graficznych. Z AI zaczynam od czegoś na niezłym poziomie i mogę wybrzydzać: zimno, ciepło, bliżej, może być, a kolejne wersje powstają szybko. Ale też AI musi mieć wskazówkę w postaci identyfikacji wizualnej. To kotwiczy projekt w jakiejś określonej estetyce. Kolejne iteracje są z tej samej bajki.

Z AI zmiany w wykresach iteruje się bardzo szybko. Nie byłabym w stanie tak szybko zmieniać ich ani w kodzie, ani w narzędziu wizualnym. AI nie pomaga natomiast w dopilnowaniu szczegółów.

Moja praca dostała wyróżnienie w BINGO. To najładniejsza wizualizacja, jaką kiedykolwiek zrobiłam, i jestem z niej bardzo dumna.

Prace innych uczestników można obejrzeć na [nagraniu z finału](https://www.youtube.com/watch?v=wp-FFKQoOIE). 

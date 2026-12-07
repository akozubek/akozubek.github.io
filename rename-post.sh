#!/usr/bin/env bash
# Zmienia slug i/lub datę artykułu: nazwę pliku w _posts, katalog z obrazkami
# i odwołania do tego katalogu. Opcja -l poprawia też linki do artykułu.
set -euo pipefail

usage() {
  cat >&2 <<EOF
Użycie: $0 [-s nowy-slug] [-d RRRR-MM-DD] [-l] [-y] [stary-slug]
  bez argumentów: tryb interaktywny (wybór artykułu z listy i pytania)
  -s  nowy slug (staje się adresem URL artykułu)
  -d  nowa data
  -l  popraw też linki do artykułu (/stary-slug -> /nowy-slug) w innych plikach
  -y  nie pytaj o potwierdzenie
EOF
  exit 1
}

cd "$(dirname "$0")"

new_slug=""; new_date=""; fix_links=0; yes=0
while getopts "s:d:lyh" opt; do
  case $opt in
    s) new_slug=$OPTARG ;;
    d) new_date=$OPTARG ;;
    l) fix_links=1 ;;
    y) yes=1 ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -le 1 ]] || usage

slug_re='^[a-z0-9]+(-[a-z0-9]+)*$'
date_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
interactive=0

# --- wybór artykułu ---
if [[ $# -eq 1 ]]; then
  old_slug=$1
else
  interactive=1
  mapfile -t posts < <(ls _posts/*.md 2>/dev/null | sed 's#^_posts/##; s#\.md$##')
  [[ ${#posts[@]} -gt 0 ]] || { echo "Brak artykułów w _posts." >&2; exit 1; }
  for i in "${!posts[@]}"; do echo "  $((i + 1))) ${posts[$i]}"; done
  read -r -p "Numer artykułu: " n
  [[ $n =~ ^[0-9]+$ && n -ge 1 && n -le ${#posts[@]} ]] || { echo "Błędny numer." >&2; exit 1; }
  chosen=${posts[$((n - 1))]}
  old_slug=${chosen:11}
fi

matches=(_posts/????-??-??-"$old_slug".md)
[[ ${#matches[@]} -eq 1 && -e ${matches[0]} ]] || { echo "Nie znaleziono artykułu o slugu: $old_slug" >&2; exit 1; }
old_post=${matches[0]}
old_name=$(basename "$old_post" .md)
old_date=${old_name:0:10}

if [[ $interactive -eq 1 ]]; then
  read -r -p "Nowy slug [$old_slug]: " new_slug
  read -r -p "Nowa data [$old_date]: " new_date
fi
new_slug=${new_slug:-$old_slug}
new_date=${new_date:-$old_date}

[[ $new_slug =~ $slug_re ]] || { echo "Błędny slug: $new_slug" >&2; exit 1; }
[[ $new_date =~ $date_re ]] || { echo "Błędna data: $new_date" >&2; exit 1; }

new_name="$new_date-$new_slug"
if [[ $new_name == "$old_name" ]]; then
  echo "Nic do zmiany."
  exit 0
fi

new_post="_posts/$new_name.md"
old_img="assets/img/$old_name"
new_img="assets/img/$new_name"

[[ ! -e $new_post ]] || { echo "Już istnieje: $new_post. Nic nie zrobiono." >&2; exit 1; }
if [[ $new_slug != "$old_slug" ]]; then
  clash=(_posts/????-??-??-"$new_slug".md)
  [[ ! -e ${clash[0]} ]] || { echo "Slug już używany przez ${clash[0]} (ten sam adres URL). Nic nie zrobiono." >&2; exit 1; }
fi
[[ ! -e $new_img ]] || { echo "Już istnieje: $new_img. Nic nie zrobiono." >&2; exit 1; }

# Pliki tekstowe do przeszukania (bez wygenerowanej strony, obrazków i gita).
search() {
  grep -rIP "$1" . --exclude-dir=.git --exclude-dir=_site --exclude-dir=.jekyll-cache \
    --exclude-dir=assets --exclude-dir=vendor --exclude-dir=.bundle --exclude=Gemfile.lock "${@:2}" || true
}
# Pomija ścieżki /assets/... (plik obrazka może nazywać się tak jak slug).
link_re="/assets/\\S*(*SKIP)(*FAIL)|/$old_slug(?![A-Za-z0-9_-])"
slug_changed=0
[[ $new_slug != "$old_slug" ]] && slug_changed=1

# --- podsumowanie ---
echo "Zmiany:"
echo "  $old_post -> $new_post"
if [[ -d $old_img ]]; then
  echo "  $old_img/ -> $new_img/"
else
  echo "  (brak katalogu $old_img, pomijam)"
fi
echo "  odwołania do /assets/img/$old_name/ zostaną zmienione we wszystkich plikach"

if [[ $slug_changed -eq 1 ]]; then
  echo
  echo "UWAGA: adres artykułu zmieni się z /$old_slug na /$new_slug,"
  echo "stare linki zewnętrzne przestaną działać."
  link_hits=$(search "$link_re" -n)
  if [[ -n $link_hits ]]; then
    echo "Miejsca zawierające /$old_slug:"
    sed 's/^/  /' <<<"$link_hits"
    if [[ $fix_links -eq 0 && $interactive -eq 1 ]]; then
      read -r -p "Poprawić te linki? [t/N] " a
      [[ $a =~ ^[tTyY]$ ]] && fix_links=1
    fi
    if [[ $fix_links -eq 1 ]]; then echo "Zostaną poprawione na /$new_slug."
    else echo "Nie zostaną zmienione (użyj -l, aby je poprawić)."; fi
  else
    echo "Nie znaleziono linków do /$old_slug w innych plikach."
  fi
fi

if [[ $yes -eq 0 ]]; then
  read -r -p "Kontynuować? [t/N] " a
  [[ $a =~ ^[tTyY]$ ]] || { echo "Przerwano."; exit 1; }
fi

# --- wykonanie ---
mv "$old_post" "$new_post"
if [[ -d $old_img ]]; then
  mv "$old_img" "$new_img"
fi

export OLD_NAME=$old_name NEW_NAME=$new_name OLD_SLUG=$old_slug NEW_SLUG=$new_slug
mapfile -t img_files < <(search "/assets/img/\\Q$old_name\\E(?=/)" -l)
for f in "${img_files[@]}"; do
  perl -pi -e 's{/assets/img/\Q$ENV{OLD_NAME}\E(?=/)}{/assets/img/$ENV{NEW_NAME}}g' "$f"
done

if [[ $slug_changed -eq 1 && $fix_links -eq 1 ]]; then
  mapfile -t link_files < <(search "$link_re" -l)
  for f in "${link_files[@]}"; do
    perl -pi -e 's{/assets/\S*(*SKIP)(*FAIL)|/\Q$ENV{OLD_SLUG}\E(?![A-Za-z0-9_-])}{/$ENV{NEW_SLUG}}g' "$f"
  done
  echo "Poprawiono linki w ${#link_files[@]} plikach."
fi

echo "Gotowe: $new_post"

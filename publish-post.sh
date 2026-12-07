#!/usr/bin/env bash
# Publikuje szkic: przenosi _drafts/<szkic>.md do _posts/RRRR-MM-DD-slug.md,
# zmienia nazwę katalogu z obrazkami i poprawia do niego odwołania.
# Niczego nie zmienia w gicie.
set -euo pipefail

usage() {
  cat >&2 <<EOF
Użycie: $0 [-d RRRR-MM-DD] [-y] [slug-szkicu]
  bez argumentów: wybór szkicu z listy
  -d  data publikacji (domyślnie dzisiaj)
  -y  nie pytaj o potwierdzenie
EOF
  exit 1
}

cd "$(dirname "$0")"

date=$(date +%F); yes=0
while getopts "d:yh" opt; do
  case $opt in
    d) date=$OPTARG ;;
    y) yes=1 ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -le 1 ]] || usage
[[ $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { echo "Błędna data: $date" >&2; exit 1; }

# --- wybór szkicu ---
if [[ $# -eq 1 ]]; then
  arg=${1%.md}
  draft=""
  for c in "_drafts/$arg.md" _drafts/????-??-??-"$arg".md; do
    [[ -e $c ]] && { draft=$c; break; }
  done
  [[ -n $draft ]] || { echo "Nie znaleziono szkicu: $arg" >&2; exit 1; }
else
  mapfile -t drafts < <(ls _drafts/*.md 2>/dev/null | sed 's#^_drafts/##; s#\.md$##')
  [[ ${#drafts[@]} -gt 0 ]] || { echo "Brak szkiców w _drafts." >&2; exit 1; }
  for i in "${!drafts[@]}"; do echo "  $((i + 1))) ${drafts[$i]}"; done
  read -r -p "Numer szkicu: " n
  [[ $n =~ ^[0-9]+$ && n -ge 1 && n -le ${#drafts[@]} ]] || { echo "Błędny numer." >&2; exit 1; }
  draft="_drafts/${drafts[$((n - 1))]}.md"
  read -r -p "Data publikacji [$date]: " d
  date=${d:-$date}
  [[ $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { echo "Błędna data: $date" >&2; exit 1; }
fi

old_name=$(basename "$draft" .md)
# Slug = nazwa szkicu bez ewentualnego prefiksu z datą.
if [[ $old_name =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-(.+)$ ]]; then slug=${BASH_REMATCH[1]}; else slug=$old_name; fi
[[ $slug =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "Slug szkicu ($slug) ma niedozwolone znaki. Zmień nazwę pliku." >&2; exit 1; }

new_name="$date-$slug"
new_post="_posts/$new_name.md"
old_img="assets/img/$old_name"
new_img="assets/img/$new_name"

clash=(_posts/????-??-??-"$slug".md)
[[ ! -e ${clash[0]} ]] || { echo "Slug już używany przez ${clash[0]} (ten sam adres URL). Nic nie zrobiono." >&2; exit 1; }
[[ ! -e $new_post ]] || { echo "Już istnieje: $new_post. Nic nie zrobiono." >&2; exit 1; }
[[ ! -e $new_img ]] || { echo "Już istnieje: $new_img. Nic nie zrobiono." >&2; exit 1; }

echo "Kontrola szkicu:"
./check.sh "$draft" | sed 's/^/  /' || true
echo
echo "Publikacja:"
echo "  $draft -> $new_post"
if [[ -d $old_img ]]; then
  echo "  $old_img/ -> $new_img/ (i poprawa odwołań do niego)"
else
  echo "  (brak katalogu $old_img, pomijam)"
fi
echo "Adres artykułu: /$slug"

if [[ $yes -eq 0 ]]; then
  read -r -p "Kontynuować? [t/N] " a
  [[ $a =~ ^[tTyY]$ ]] || { echo "Przerwano."; exit 1; }
fi

mv "$draft" "$new_post"
if [[ -d $old_img ]]; then
  mv "$old_img" "$new_img"
  export OLD_NAME=$old_name NEW_NAME=$new_name
  # Odwołania do katalogu obrazków w plikach tekstowych (bez wygenerowanej strony i gita).
  mapfile -t files < <(grep -rIlP "/assets/img/\\Q$old_name\\E(?=/)" . --exclude-dir=.git --exclude-dir=_site \
    --exclude-dir=.jekyll-cache --exclude-dir=assets --exclude-dir=vendor --exclude-dir=.bundle \
    --exclude=Gemfile.lock || true)
  for f in "${files[@]}"; do
    perl -pi -e 's{/assets/img/\Q$ENV{OLD_NAME}\E(?=/)}{/assets/img/$ENV{NEW_NAME}}g' "$f"
  done
fi

echo "Gotowe: $new_post"

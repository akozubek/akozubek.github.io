#!/usr/bin/env bash
# Tworzy pliki .webp obok .png/.jpg/.jpeg (oryginały zostają). Layout zamienia
# potem takie obrazki na <picture> z .webp (patrz _includes/picture.html).
# Niczego nie zmienia w gicie.
set -euo pipefail
shopt -s nullglob nocaseglob

usage() {
  cat >&2 <<EOF
Użycie: $0 [-n] [-f] [-c] [-q JAKOŚĆ] [katalog-lub-plik ...]
  bez argumentów: wszystkie katalogi artykułów w assets/img/*/
  -n  tylko pokaż, co zostałoby zrobione
  -f  nadpisz istniejące .webp (domyślnie są pomijane)
  -c  uwzględnij też okładki (cover.*); domyślnie pomijane, bo okładki
      nie są jeszcze podmieniane na <picture>
  -q  jakość WebP 1-100 (domyślnie 80)
EOF
  exit 1
}

dry=0; force=0; covers=0; quality=80
while getopts "nfcq:h" opt; do
  case $opt in
    n) dry=1 ;;
    f) force=1 ;;
    c) covers=1 ;;
    q) quality=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $quality =~ ^[0-9]+$ && quality -ge 1 && quality -le 100 ]] || { echo "Błędna jakość: $quality" >&2; exit 1; }

if command -v magick >/dev/null; then im=(magick)
elif command -v convert >/dev/null; then im=(convert)
else echo "Brak ImageMagick (magick/convert)." >&2; exit 1; fi

root=$(cd "$(dirname "$0")" && pwd)
targets=("$@")
[[ ${#targets[@]} -gt 0 ]] || targets=("$root"/assets/img/*/)

images=()
for t in "${targets[@]}"; do
  if [[ -d $t ]]; then
    for f in "$t"/*.png "$t"/*.jpg "$t"/*.jpeg; do images+=("$f"); done
  elif [[ -f $t ]]; then
    images+=("$t")
  else
    echo "Pomijam (nie istnieje): $t" >&2
  fi
done

human() { numfmt --to=iec --suffix=B "$1" 2>/dev/null || echo "${1}B"; }

made=0; skipped=0; saved=0
for img in "${images[@]}"; do
  base=${img%.*}; name=$(basename "$img"); out="$base.webp"
  if [[ $covers -eq 0 && ${name,,} == cover.* ]]; then skipped=$((skipped + 1)); continue; fi
  if [[ -e $out && $force -eq 0 ]]; then skipped=$((skipped + 1)); continue; fi
  if [[ $dry -eq 1 ]]; then echo "utworzyłabym: $out"; made=$((made + 1)); continue; fi

  "${im[@]}" "$img" -quality "$quality" "$out"
  before=$(stat -c %s "$img"); after=$(stat -c %s "$out")
  if [[ $after -ge $before ]]; then
    rm "$out"
    echo "pominięto (webp nie jest mniejszy): $img"
    skipped=$((skipped + 1))
  else
    echo "$out: $(human "$before") -> $(human "$after")"
    made=$((made + 1)); saved=$((saved + before - after))
  fi
done

echo
if [[ $dry -eq 1 ]]; then echo "Do utworzenia: $made, pominięte: $skipped"
else echo "Utworzono: $made, pominięto: $skipped, oszczędność: $(human "$saved")"; fi

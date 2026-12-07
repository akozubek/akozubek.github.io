#!/usr/bin/env bash
# Tworzy szkielet nowego artykułu: plik w _posts, katalog na obrazki i okładkę.
set -euo pipefail

usage() {
  echo "Użycie: $0 [-d RRRR-MM-DD] <slug> [\"Tytuł\"]" >&2
  echo "  slug: małe litery, cyfry i myślniki (staje się adresem URL artykułu)" >&2
  exit 1
}

date=$(date +%F)
while getopts "d:h" opt; do
  case $opt in
    d) date=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

[[ $# -le 2 ]] || usage

# Slug z tytułu: polskie znaki -> ASCII, małe litery, myślniki.
slugify() {
  printf '%s' "${1,,}" | sed 'y/ąćęłńóśźż/acelnoszz/' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

if [[ $# -ge 1 ]]; then
  slug=$1
  title=${2:-$slug}
else
  read -r -p "Tytuł: " title
  [[ -n $title ]] || { echo "Tytuł nie może być pusty." >&2; exit 1; }
  suggested=$(slugify "$title")
  read -r -p "Slug [$suggested]: " slug
  slug=${slug:-$suggested}
fi

[[ -n $slug ]] || { echo "Brak sluga." >&2; usage; }
[[ $slug =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "Błędny slug: $slug" >&2; usage; }
[[ $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { echo "Błędna data: $date" >&2; usage; }

cd "$(dirname "$0")"

name="$date-$slug"
post="_posts/$name.md"
imgdir="assets/img/$name"
default_cover="assets/img/forest.jpg"

clash=(_posts/????-??-??-"$slug".md)
if [[ -e ${clash[0]} ]]; then
  echo "Slug już używany przez ${clash[0]} (ten sam adres URL). Nic nie zrobiono." >&2
  exit 1
fi

if [[ -e $post || -e $imgdir ]]; then
  echo "Już istnieje: $post lub $imgdir. Nic nie zrobiono." >&2
  exit 1
fi

mkdir -p "$imgdir"
cp "$default_cover" "$imgdir/cover.jpg"

escaped_title=${title//\\/\\\\}
escaped_title=${escaped_title//\"/\\\"}

cat > "$post" <<EOF
---
layout: post
title: "$escaped_title"
categories: journal
tags: []
image: /assets/img/$name/cover.jpg
---

EOF

echo "Utworzono:"
echo "  $post"
echo "  $imgdir/cover.jpg"

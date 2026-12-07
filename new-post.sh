#!/usr/bin/env bash
# Tworzy szkielet nowego artykułu: plik w _posts, katalog na obrazki i okładkę.
set -euo pipefail

usage() {
  echo "Użycie: $0 [-D] [-d RRRR-MM-DD] <slug> [\"Tytuł\"]" >&2
  echo "  slug: małe litery, cyfry i myślniki (staje się adresem URL artykułu)" >&2
  echo "  -D  szkic: _drafts/slug.md bez daty (publikacja: ./publish-post.sh)" >&2
  exit 1
}

date=$(date +%F)
draft=0
while getopts "d:Dh" opt; do
  case $opt in
    d) date=$OPTARG ;;
    D) draft=1 ;;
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

if [[ $draft -eq 1 ]]; then
  name="$slug"
  post="_drafts/$name.md"
  mkdir -p _drafts
else
  name="$date-$slug"
  post="_posts/$name.md"
fi
imgdir="assets/img/$name"
default_cover="assets/img/forest.jpg"

# Ten sam slug = ten sam adres URL, więc nie może się powtórzyć ani w _posts, ani w _drafts.
clash=(_posts/????-??-??-"$slug".md _drafts/"$slug".md _drafts/????-??-??-"$slug".md)
for c in "${clash[@]}"; do
  if [[ -e $c ]]; then
    echo "Slug już używany przez $c (ten sam adres URL). Nic nie zrobiono." >&2
    exit 1
  fi
done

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

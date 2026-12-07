#!/usr/bin/env bash
# Sprawdza spójność artykułów i obrazków. Niczego nie zmienia, tylko raportuje.
#   ./check.sh               opublikowane artykuły (_posts) + obrazki
#   ./check.sh --drafts      dodatkowo szkice (_drafts)
#   ./check.sh plik.md ...   tylko podane pliki (bez kontroli całego repo)
# Kod wyjścia: 1 jeśli są błędy (BŁĄD), 0 jeśli są tylko uwagi lub nic.
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")"

errors=0; warnings=0
err()  { echo "BŁĄD:  $*"; errors=$((errors + 1)); }
warn() { echo "UWAGA: $*"; warnings=$((warnings + 1)); }

with_drafts=0; files=()
for a in "$@"; do
  case $a in
    --drafts) with_drafts=1 ;;
    -*) echo "Użycie: $0 [--drafts] [plik.md ...]" >&2; exit 1 ;;
    *) files+=("$a") ;;
  esac
done

all_posts=(_posts/*.md _drafts/*.md)   # do szukania użytych obrazków i nazw katalogów
if [[ ${#files[@]} -gt 0 ]]; then
  checked=("${files[@]}"); global=0
elif [[ $with_drafts -eq 1 ]]; then
  checked=(_posts/*.md _drafts/*.md); global=1
else
  checked=(_posts/*.md); global=1
fi

scan=("${all_posts[@]}" menu projekty index.html _layouts _includes)
scan_existing=(); for s in "${scan[@]}"; do [[ -e $s ]] && scan_existing+=("$s"); done

asset_re="(?<![\\w/.-])/?assets/[^\\s)\"'<>\\]]+"
# Ścieżka z linku -> ścieżka pliku (bez ?query i #fragmentu, z odkodowanym %20).
to_file() { local p=${1%%[?#]*}; p=${p//%20/ }; echo ".$p"; }

# --- 1. Obrazki w każdym sprawdzanym pliku: istnienie, front matter, ścieżki ---
for f in "${checked[@]}"; do
  image=$(awk '/^---$/{c++; next} c==1 && /^image:/{sub(/^image:[ \t]*/,""); gsub(/^["'"'"']|["'"'"']$/,""); print; exit}' "$f")
  if [[ -z $image ]]; then
    warn "$f: brak image: we front matter (nie będzie okładki)"
  elif [[ $image != /* ]]; then
    err "$f: image: '$image' powinno zaczynać się od / (np. /assets/img/...)"
  fi
  relative=0; relative_example=""
  while IFS= read -r ref; do
    [[ $ref == *"{{"* || $ref == */ ]] && continue
    if [[ $ref != /* ]]; then
      relative=$((relative + 1)); [[ -n $relative_example ]] || relative_example=$ref
      ref=/$ref
    fi
    [[ -e $(to_file "$ref") ]] || err "$f: brak pliku $ref"
  done < <(grep -oP "$asset_re" "$f" | sort -u || true)
  [[ $relative -eq 0 ]] || warn "$f: $relative ścieżek względnych do obrazków (np. $relative_example), lepiej zaczynać od /"
done

# --- 2. Nieużywane pliki i katalogi bez artykułu ---
if [[ $global -eq 1 ]]; then
  refs=$(grep -rIohP "$asset_re" "${scan_existing[@]}" 2>/dev/null | sed 's/[?#].*$//; s/%20/ /g; s#^assets/#/assets/#' | sort -u || true)
  names=()
  for f in "${all_posts[@]}"; do names+=("$(basename "$f" .md)"); done

  for d in assets/img/*/; do
    d=${d%/}; dn=$(basename "$d")
    found=0; for n in "${names[@]}"; do [[ $n == "$dn" ]] && found=1; done
    [[ $found -eq 1 ]] || warn "$d/: brak artykułu o tej nazwie (osierocony katalog?)"
    unused=()
    for img in "$d"/*; do
      [[ -f $img ]] || continue
      [[ $img == *.txt ]] && continue
      grep -qxF "/$img" <<<"$refs" && continue
      # Wariant .webp (lub inny) pomijamy, jeśli ten sam obrazek jest użyty w innym formacie.
      if [[ $img == *.* ]]; then
        base=${img%.*}; sibling_used=0
        for other in "$base".*; do
          [[ $other != "$img" ]] && grep -qxF "/$other" <<<"$refs" && sibling_used=1
        done
        [[ $sibling_used -eq 1 ]] && continue
      fi
      unused+=("$(basename "$img")")
    done
    if [[ ${#unused[@]} -gt 0 ]]; then
      list=$(printf '%s, ' "${unused[@]}"); warn "$d/: nieużywane pliki: ${list%, }"
    fi
  done

  # --- 3. Powtórzone slugi (ten sam adres URL) ---
  declare -A seen
  for f in "${checked[@]}"; do
    n=$(basename "$f" .md)
    s=$n; [[ $n =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-(.+)$ ]] && s=${BASH_REMATCH[1]}
    if [[ -n ${seen[$s]:-} ]]; then err "slug '$s' użyty dwa razy: ${seen[$s]} i $f"; else seen[$s]=$f; fi
  done
fi

# --- 4. Linki do artykułów, które nie istnieją ---
known=" "
for f in "${all_posts[@]}"; do
  n=$(basename "$f" .md)
  s=$n; [[ $n =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-(.+)$ ]] && s=${BASH_REMATCH[1]}
  [[ $f == _posts/* ]] && known+="$s "
done
for p in menu/*.md projekty/*; do known+="$(basename "${p%.*}") "; done
for f in "${checked[@]}"; do
  while IFS= read -r l; do
    s=${l#/}
    [[ $known == *" $s "* ]] || warn "$f: link do /$s, ale nie ma takiego artykułu ani strony"
  done < <(grep -oP '\]\(\K/[a-z0-9-]+(?=[)#])' "$f" | sort -u || true)
done

echo
echo "Błędy: $errors, uwagi: $warnings"
[[ $errors -eq 0 ]]

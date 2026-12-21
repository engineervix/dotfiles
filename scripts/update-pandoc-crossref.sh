#!/bin/sh
# Install the pandoc-crossref release built for the system pandoc (run by topgrade).
# Each release targets one pandoc version, so "latest" is wrong whenever zypper's
# pandoc is behind or ahead of it.
set -eu

repo=lierdakil/pandoc-crossref
dest=$HOME/bin/pandoc-crossref

pv=$(pandoc --version | sed -n '1s/^pandoc //p')
case $pv in
  '' | *[!0-9.]*) echo "can't read the pandoc version (got '$pv')" >&2; exit 1 ;;
esac
have=$("$dest" --version 2>/dev/null | sed -n 's/.*built with Pandoc v\([0-9.]*\),.*/\1/p' || true)
if [ "$have" = "$pv" ]; then
  echo "pandoc-crossref already built for pandoc $pv"
  exit 0
fi

# Release notes have a line per platform: "... built with Pandoc v3.14, pandoc-types ...".
# curl, not gh: a fresh machine has no `gh auth login` yet. Fetched into a variable
# first, because `curl | jq` would hide a curl failure.
releases=$(curl -fsSL "https://api.github.com/repos/$repo/releases")
tag=$(printf '%s\n' "$releases" | jq -r --arg want "built with Pandoc v$pv," \
  'first(.[] | select(.body | contains($want)) | .tag_name) // empty')
if [ -z "$tag" ]; then
  echo "no pandoc-crossref release for pandoc $pv yet; keeping the one built for ${have:-unknown}"
  exit 0
fi

d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
curl -fsSL -o "$d/pandoc-crossref-Linux-X64.tar.xz" \
  "https://github.com/$repo/releases/download/$tag/pandoc-crossref-Linux-X64.tar.xz"
tar -xJf "$d/pandoc-crossref-Linux-X64.tar.xz" -C "$d"
mkdir -p "${dest%/*}"
install -m 755 "$d/pandoc-crossref" "$dest"
echo "pandoc-crossref $tag installed (built for pandoc $pv)"

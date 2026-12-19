#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../bring-mcp"
mode=${1:---check}
case "$mode" in --check|--apply) ;; *) exit 2 ;; esac
version=$(gh api repos/openai/tunnel-client/releases/latest --jq .tag_name)
[[ $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Unexpected release tag" >&2; exit 1; }
current=$(grep -Eo 'v[0-9]+\.[0-9]+\.[0-9]+' Dockerfile | sort -u)
[[ $current =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
echo "Pinned $current, upstream $version"
if [[ $version != "$current" ]]; then
  [[ $(printf '%s\n' "$current" "$version" | sort -V | tail -1) == "$version" ]] || exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base="https://github.com/openai/tunnel-client/releases/download/$version"
curl -fsSL --retry 3 "$base/SHA256SUMS.txt" -o "$tmp/sums"
for arch in amd64 arm64; do
  file="tunnel-client-$version-linux-$arch.zip"
  hash=$(awk -v file="$file" '$2 == file { print $1 }' "$tmp/sums")
  [[ $hash =~ ^[a-f0-9]{64}$ ]] || exit 1
  printf '%s  %s\n' "$hash" "$file" >> "$tmp/tunnel.sha256"
  if [[ $current != "$version" ]]; then
    curl -fsSL --retry 3 "$base/$file" -o "$tmp/$file"
  fi
done
if [[ $current == "$version" ]]; then
  diff -u tunnel.sha256 "$tmp/tunnel.sha256"
  exit 0
fi
(cd "$tmp" && shasum -a 256 -c tunnel.sha256)
sed "s/$current/$version/g" Dockerfile > "$tmp/Dockerfile"
if [[ "$mode" == --apply ]]; then
  git diff --quiet HEAD -- Dockerfile tunnel.sha256 || { echo "Commit local changes first" >&2; exit 1; }
  cp "$tmp/Dockerfile" Dockerfile
  cp "$tmp/tunnel.sha256" tunnel.sha256
else
  for f in Dockerfile tunnel.sha256; do
    diff -u -L "a/bring-mcp/$f" -L "b/bring-mcp/$f" "$f" "$tmp/$f" || test $? = 1
  done
fi
if [[ -n ${GITHUB_OUTPUT:-} ]]; then echo "version=$version" >> "$GITHUB_OUTPUT"; fi

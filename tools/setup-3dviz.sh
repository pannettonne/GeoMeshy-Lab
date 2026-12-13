#!/usr/bin/env bash
set -euo pipefail
rev="${1:?Supply a reviewed upstream commit SHA}"
[[ "$rev" =~ ^[0-9a-f]{40}$ ]] || { echo "Expected a full commit SHA" >&2; exit 1; }
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone --filter=blob:none --no-checkout https://github.com/viettranx/3dviz-pro-max.git "$tmp/upstream"
git -C "$tmp/upstream" sparse-checkout init --cone
git -C "$tmp/upstream" sparse-checkout set skills/3dviz-pro-max
git -C "$tmp/upstream" checkout --detach "$rev"
mkdir -p .local
dest=".local/3dviz-pro-max"
test ! -e "$dest" || { echo "Destination already exists; review and move it before updating" >&2; exit 1; }
cp -R "$tmp/upstream/skills/3dviz-pro-max" "$dest"
printf '%s\n' "$rev" > "$dest/UPSTREAM_REVISION"
echo "Skill files available at $dest; no upstream scripts executed."

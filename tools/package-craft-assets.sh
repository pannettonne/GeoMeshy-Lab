#!/usr/bin/env bash
set -euo pipefail
dest="${1:?output directory required}"
mkdir -p "$dest/craft"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone --filter=blob:none --no-checkout https://github.com/viettranx/3dviz-pro-max.git "$tmp/upstream"
git -C "$tmp/upstream" sparse-checkout init --cone
git -C "$tmp/upstream" sparse-checkout set examples/shared/breadth/src
git -C "$tmp/upstream" checkout --detach d077e0e68915c25be8e71d74684d3144fd1c2aca
for file in craft-forms.js crafted-architecture.js crafted-props.js; do
  cp "$tmp/upstream/examples/shared/breadth/src/$file" "$dest/craft/"
done
cp "$tmp/upstream/LICENSE" "$dest/craft/LICENSE.txt"

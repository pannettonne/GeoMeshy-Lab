#!/usr/bin/env bash
set -euo pipefail
mkdir -p site
cp viewer/index.html site/
if ! command -v cargo >/dev/null; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal
  export PATH="$HOME/.cargo/bin:$PATH"
fi
git clone https://github.com/LucasLuchetta/GeoMeshy.git /tmp/geomeshy-upstream
cd /tmp/geomeshy-upstream
git checkout 4a89316fbc9710dec71f8b72186e88f4c46d797c
cargo build --release --locked -p geomeshy-cli --bin geomeshy
target/release/geomeshy build examples/island/island.rhai --out /tmp/geomeshy-output
cd -
cp /tmp/geomeshy-output/island.png /tmp/geomeshy-output/island.glb site/
npx --yes @gltf-transform/cli@4.2.1 optimize /tmp/geomeshy-output/island.glb site/optimized.glb --compress meshopt --texture-compress false && mv site/optimized.glb site/island.glb || rm -f site/optimized.glb

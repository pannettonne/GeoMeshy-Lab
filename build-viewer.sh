#!/usr/bin/env bash
set -euo pipefail
mkdir -p site
cp viewer/*.html site/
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
target="$PWD"
cd /tmp/geomeshy-upstream
target/release/geomeshy build "$target/worlds/naturals.rhai" --out /tmp/geomeshy-naturals
cd "$target"
cp /tmp/geomeshy-naturals/naturals.png /tmp/geomeshy-naturals/naturals.glb site/
npx --yes @gltf-transform/cli@4.2.1 optimize /tmp/geomeshy-naturals/naturals.glb site/naturals-optimized.glb --compress meshopt --texture-compress false && mv site/naturals-optimized.glb site/naturals.glb || rm -f site/naturals-optimized.glb

python3 tools/generate-world.py worlds/manifests/naturals-valley.json /tmp/naturals-valley.rhai
/tmp/geomeshy-upstream/target/release/geomeshy build /tmp/naturals-valley.rhai --out /tmp/geomeshy-valley
cp /tmp/geomeshy-valley/naturals-valley.glb /tmp/geomeshy-valley/naturals-valley.png site/
cp worlds/manifests/naturals-valley.json site/
# Compress geometry without flattening or joining named terrain and landmark meshes.
npx --yes @gltf-transform/cli@4.2.1 meshopt site/naturals-valley.glb site/naturals-valley-optimized.glb && mv site/naturals-valley-optimized.glb site/naturals-valley.glb || rm -f site/naturals-valley-optimized.glb

bash tools/package-craft-assets.sh site

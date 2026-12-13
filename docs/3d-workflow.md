# World creation workflow

Upstream: https://github.com/viettranx/3dviz-pro-max
Canonical skill: https://github.com/viettranx/3dviz-pro-max/tree/main/skills/3dviz-pro-max
Use the complete upstream skill directory, not just SKILL.md. The upstream code is MIT; individual external assets may have separate terms.

## Responsibilities
- GeoMeshy: authored procedural environments, named terrain and collision geometry, deterministic seeds, GLB export.
- 3Dviz Pro Max: design direction, object craft, reusable recipes, lighting rigs, motion and visual review.
- Three.js: interactive rendering, camera, controls, animation and authoritative game state.

## Acceptance gates for new worlds
1. Define distinctive art direction, scale, intended viewing distances and educational objective.
2. Select recipes and kits after reviewing their source and asset licenses; adapt to the intended scene.
3. Build one representative landmark and character before scaling up.
4. Keep walkable terrain separate from roofs, vegetation and decorative meshes; provide explicit safe spawn and reset.
5. Check every mission can be reached from spawn with touch controls; check camera occlusion and collision.
6. Measure GLB transfer, frame time, draw calls and memory on mobile; do not infer performance from file size.
7. Capture actual overview, ground-level, character close-up and mission interaction in browser; inspect them before claiming visual approval.
8. For anatomy, use documented sources and distinguish illustrative models from simulations.
9. Record build status separately from browser and physical-device observations.

## Bootstrap
Run `bash tools/setup-3dviz.sh <reviewed-upstream-commit>` from the repository root to obtain the complete skill in .local/3dviz-pro-max. The script does not execute upstream code or install dependencies. Review upstream scripts before running catalog or capture tools. Capture requires Playwright and Chromium.

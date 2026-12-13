# GeoMeshy Lab

Laboratorio experimental de mundos educativos sin personaje, con navegación por etapas.

## Studio cloud
Create a two-core Codespace only within available GitHub free quota. Set a blocking zero spending budget in GitHub billing before use. Stop the instance when not needed; delete unused instances after preserving work. No paid media provider is enabled by this repository.

The devcontainer installs pinned OhMyGame and 3Dviz Pro Max. Private forwarded port 43120 serves the studio. Port 8000 is reserved for world previews. Never expose the daemon port or tokens. The existing Codespace must pull the current branch and rebuild its container. Use `bash .devcontainer/autostart-studio.sh` for diagnostics; logs are in `.local/ohmygame-studio.log`.

## World factory
```bash
python3 tests/world-generator-test.py
python3 tools/generate-world.py worlds/manifests/naturals-valley.json .local/naturals-valley.rhai
```
The manifest describes stage order and locations. GeoMeshy generates terrain, paths and landmarks. The World factory validation workflow builds the real GLB and captures a PNG using pinned upstream code. Download the workflow artifacts to inspect the world before approving it.

## Integration gates
- OhMyGame upstream build/runtime: passed in CI.
- Codespaces startup: pending live verification.
- Stage manifest and GeoMeshy generator: CI verification required.
- 3Dviz artistic resources: available in the studio workspace; not automatically applied to generated GLBs.
- OhMyGame generation: requires an actual configured free provider and project. Do not silently fall back to a billable API. Do not store credentials in Git.
- The upstream external MCP launcher depends on desktop lifecycle; this repository does not claim a working remote MCP connection.
- Playtest: inspect actual mobile and desktop screenshots and complete all stages before publishing. Compilation alone does not establish visual quality.

Published games stay separate from the development studio. No automatic publication of experimental worlds.

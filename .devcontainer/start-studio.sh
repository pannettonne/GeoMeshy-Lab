#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)/.local/ohmygame"
export PATH="$HOME/.bun/bin:$PATH"
# Keep daemon on loopback; Codespaces forwards only the renderer.
bun run dev

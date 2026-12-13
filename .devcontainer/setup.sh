#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
root="$PWD"
mkdir -p .local
grep -qxF '/.local/' .git/info/exclude || printf '\n/.local/\n' >> .git/info/exclude
export PATH="$HOME/.bun/bin:$PATH"
if ! command -v bun >/dev/null || [[ "$(bun --version)" != "1.4.5" ]]; then
  curl -fsSL https://bun.sh/install | bash -s -- bun-v1.4.5
fi
rev=12f7e671c7db48ec2e55f2d1d1e81435d21e82ed
if [[ ! -d .local/ohmygame/.git ]]; then
  git clone --no-checkout https://github.com/WhiteTowerAI/ohmygame.git .local/ohmygame
  git -C .local/ohmygame checkout --detach "$rev"
fi
test "$(git -C .local/ohmygame rev-parse HEAD)" = "$rev"
if [[ ! -d .local/3dviz-pro-max ]]; then
  bash tools/setup-3dviz.sh d077e0e68915c25be8e71d74684d3144fd1c2aca
fi
cd "$root/.local/ohmygame"
bun install --frozen-lockfile
bun run prepare:preinstalled-plugins
printf '\nStudio ready to start: bash .devcontainer/start-studio.sh\n'

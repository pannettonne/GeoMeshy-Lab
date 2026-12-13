#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
root="$PWD"
mkdir -p .local
export PATH="$HOME/.bun/bin:$PATH"
if [[ ! -d .local/ohmygame/node_modules ]]; then
  bash .devcontainer/setup.sh
fi
# Serialize launches and avoid duplicate daemons on reconnect.
exec 9>"$root/.local/ohmygame-start.lock"
flock 9
pidfile="$root/.local/ohmygame-studio.pid"
logfile="$root/.local/ohmygame-studio.log"
if [[ -f "$pidfile" ]] && kill -0 "$(cat "$pidfile")" 2>/dev/null && curl -fsS --max-time 3 http://127.0.0.1:43120/ >/dev/null 2>&1; then
  echo "OhMyGame is already running on port 43120."
  exit 0
fi
if [[ -f "$pidfile" ]] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
  echo "OhMyGame is still starting. See $logfile."
  exit 0
fi
if curl -fsS --max-time 3 http://127.0.0.1:43120/ >/dev/null 2>&1; then
  echo "Port 43120 is already serving; no duplicate process started."
  exit 0
fi
cd "$root/.local/ohmygame"
# Close the lock descriptor in the child so subsequent starts can acquire it.
nohup bun run dev >"$logfile" 2>&1 </dev/null 9>&- &
echo "$!" >"$pidfile"
for attempt in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:43120/ >/dev/null 2>&1 && [[ "$(curl -sS --max-time 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:43110/health)" =~ ^(200|401)$ ]]; then
    echo "OhMyGame renderer reachable and daemon responding. Open private port 43120; authenticated functionality still requires verification."
    exit 0
  fi
  if ! kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    echo "OhMyGame exited. See $logfile." >&2
    exit 1
  fi
  sleep 2
done
echo "Startup not yet verified; inspect $logfile." >&2
exit 1

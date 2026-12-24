#!/usr/bin/env bash
# The gate. "Done" means this exits 0.
#   (none) : everything
#   web    : types, unit, build and smoke | rust : the Rust tests. CI runs these two side by side.
set -euo pipefail
part="${1:-all}"
case "$part" in all|web|rust) ;; *) echo "usage: verify.sh [web|rust]" >&2; exit 2 ;; esac
cd "$(dirname "$0")/.."

if ! command -v cargo >/dev/null && command -v brew >/dev/null; then
  PATH="$(brew --prefix rustup)/bin:$PATH"
fi

if [ "$part" != rust ]; then
  echo "== types";  npx tsc --noEmit
  echo "== unit";   npx vitest run
  echo "== build";  npx vite build --logLevel warn
  echo "== smoke";  node scripts/smoke.mjs
fi
if [ "$part" != web ]; then
  echo "== rust";   (cd src-tauri && cargo test --quiet)
fi
echo "verify: ok"

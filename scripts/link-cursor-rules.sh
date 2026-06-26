#!/usr/bin/env bash
# cursorrules.md -> .cursorrules (Obsidian). Windows: link-cursor-rules.ps1
set -euo pipefail
if [[ "$(uname -s)" == MINGW* || "$(uname -s)" == MSYS* ]]; then
  exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(dirname "$0")/link-cursor-rules.ps1"
fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
for dir in . backend frontend backend/apps/titanic/_docs; do
  [ -f "$dir/cursorrules.md" ] || [ -f "$dir/.cursorrules" ] || continue
  if [ -L "$dir/.cursorrules" ]; then content=$(cat "$dir/.cursorrules"); elif [ -f "$dir/.cursorrules" ]; then content=$(cat "$dir/.cursorrules"); else content=$(cat "$dir/cursorrules.md"); fi
  rm -f "$dir/cursorrules.md" "$dir/.cursorrules"
  printf '%s' "$content" > "$dir/.cursorrules"
  (cd "$dir" && ln -sf .cursorrules cursorrules.md)
  echo "ln -s: $dir/cursorrules.md -> .cursorrules"
done
echo "Done."

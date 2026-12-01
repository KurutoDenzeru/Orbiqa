#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
out="$root/build"
mkdir -p "$out"
rm -f "$out"/orbiqa-windows.zip "$out"/orbiqa-linux.zip "$out"/orbiqa-web.zip

if [[ -f "$out/orbiqa-windows.exe" ]]; then
  (cd "$out" && zip -9 -q -r orbiqa-windows.zip orbiqa-windows.exe orbiqa-windows.pck)
fi
if [[ -f "$out/orbiqa-linux.x86_64" ]]; then
  (cd "$out" && zip -9 -q -r orbiqa-linux.zip orbiqa-linux.x86_64 orbiqa-linux.pck)
fi
if [[ -f "$out/index.html" ]]; then
  (cd "$out" && zip -9 -q -r orbiqa-web.zip \
    index.html index.js index.pck index.wasm \
    index.audio.worklet.js index.audio.position.worklet.js \
    index.png index.icon.png index.apple-touch-icon.png)
fi

echo "Release files:"
du -h "$out"/* 2>/dev/null | sort -h

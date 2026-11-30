#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
out="build/archives"
mkdir -p "$out"
rm -f "$out"/orbiqa-windows.zip "$out"/orbiqa-linux.zip "$out"/orbiqa-web.zip
rm -f "$out"/orbiqa-macos-universal.zip "$out"/orbiqa-android.apk

if [[ -f build/windows/orbiqa-blast.exe ]]; then
  (cd build/windows && zip -9 -q -r "$root/$out/orbiqa-windows.zip" orbiqa-blast.exe orbiqa-blast.pck)
fi
if [[ -f build/linux/orbiqa-blast.x86_64 ]]; then
  (cd build/linux && zip -9 -q -r "$root/$out/orbiqa-linux.zip" orbiqa-blast.x86_64 orbiqa-blast.pck)
fi
if [[ -f build/web/index.html ]]; then
  (cd build/web && zip -9 -q -r "$root/$out/orbiqa-web.zip" .)
fi
if [[ -f build/macos/orbiqa-blast.zip ]]; then
  cp build/macos/orbiqa-blast.zip "$out/orbiqa-macos-universal.zip"
fi
if [[ -f build/orbiqa-blast.apk ]]; then
  cp build/orbiqa-blast.apk "$out/orbiqa-android.apk"
fi

echo "Distribution archives:"
du -h "$out"/* 2>/dev/null | sort -h

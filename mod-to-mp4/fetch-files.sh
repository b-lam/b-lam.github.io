#!/bin/sh
# Downloads the pinned converter files next to index.html.
# Run from the repo root: sh fetch-files.sh
set -e
J=https://cdn.jsdelivr.net/npm
mkdir -p ffmpeg core core-mt

for f in classes const errors index types utils worker; do
  curl -fsSL -o "ffmpeg/$f.js" "$J/@ffmpeg/ffmpeg@0.12.15/dist/esm/$f.js"
done
for f in ffmpeg-core.js ffmpeg-core.wasm; do
  curl -fsSL -o "core/$f" "$J/@ffmpeg/core@0.12.10/dist/esm/$f"
done
# Optional: multi-threaded engine (needs coi-serviceworker.js as well).
for f in ffmpeg-core.js ffmpeg-core.wasm ffmpeg-core.worker.js; do
  curl -fsSL -o "core-mt/$f" "$J/@ffmpeg/core-mt@0.12.10/dist/esm/$f"
done
curl -fsSL -o coi-serviceworker.js "$J/coi-serviceworker@0.1.7/coi-serviceworker.js"

echo "Done."

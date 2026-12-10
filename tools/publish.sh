#!/usr/bin/env bash
# Builds the place with Rojo and publishes it through Roblox Open Cloud (Place Publishing API).
# Usage: UNIVERSE_ID=... PLACE_ID=... tools/publish.sh [Saved|Published]
# The API key is never stored in the repo: in the competition environment the network proxy injects
# the real x-api-key header for apis.roblox.com. Elsewhere, export ROBLOX_API_KEY.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${UNIVERSE_ID:?set UNIVERSE_ID}"; : "${PLACE_ID:?set PLACE_ID}"
VERSION_TYPE="${1:-Published}"
ROJO="${ROJO:-$(command -v rojo || echo "$HOME/.cargo/bin/rojo")}"
mkdir -p build
"$ROJO" build default.project.json -o build/MeteorMerge.rbxl
curl -sS --fail-with-body -X POST \
  "https://apis.roblox.com/universes/v1/${UNIVERSE_ID}/places/${PLACE_ID}/versions?versionType=${VERSION_TYPE}" \
  -H "x-api-key: ${ROBLOX_API_KEY:-placeholder-injected-by-proxy}" \
  -H "Content-Type: application/octet-stream" \
  --data-binary @build/MeteorMerge.rbxl
echo

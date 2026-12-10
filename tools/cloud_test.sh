#!/usr/bin/env bash
# Saves (does NOT publish) the current build as a new place version, then runs tests/smoke.server.luau
# against it with the Open Cloud Luau Execution API. Same isolation guard as publish.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
U=$(python3 -c "import json;print(json.load(open('tools/authorized_target.json'))['universe_id'])")
P=$(python3 -c "import json;print(json.load(open('tools/authorized_target.json'))['place_id'])")
[ "$U" != "None" ] || { echo "no authorized target"; exit 3; }
V=$(UNIVERSE_ID=$U PLACE_ID=$P tools/publish.sh Saved | tail -1 | python3 -c "import json,sys;print(json.load(sys.stdin)['versionNumber'])")
echo "saved version $V"
BODY=$(python3 -c "import json;print(json.dumps({'script':open('tests/smoke.server.luau').read(),'timeout':'60s'}))")
TASK=$(curl -sS -m 60 -X POST "https://apis.roblox.com/cloud/v2/universes/$U/places/$P/versions/$V/luau-execution-session-tasks" \
  -H "x-api-key: ${ROBLOX_API_KEY:-proxy-injected}" -H "Content-Type: application/json" -d "$BODY" | python3 -c "import json,sys;print(json.load(sys.stdin)['path'])")
for i in $(seq 1 30); do
  R=$(curl -sS -m 30 "https://apis.roblox.com/cloud/v2/$TASK" -H "x-api-key: ${ROBLOX_API_KEY:-proxy-injected}")
  S=$(echo "$R" | python3 -c "import json,sys;print(json.load(sys.stdin).get('state'))")
  if [ "$S" = "COMPLETE" ] || [ "$S" = "FAILED" ] || [ "$S" = "CANCELLED" ]; then break; fi
  sleep 3
done
echo "state: $S"
echo "$R" | python3 -c "import json,sys;d=json.load(sys.stdin);o=d.get('output',{}).get('results',['']);print(o[0] if o else '');print(d.get('error') or '')"
curl -sS -m 30 "https://apis.roblox.com/cloud/v2/$TASK/logs" -H "x-api-key: ${ROBLOX_API_KEY:-proxy-injected}" | python3 -c "import json,sys;[print(m) for l in json.load(sys.stdin).get('luauExecutionSessionTaskLogs',[]) for m in l.get('messages',[])]"
echo "$R" | grep -q '"FAIL ' && exit 1 || true
[ "$S" = "COMPLETE" ]

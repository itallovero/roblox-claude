"""Reads the game's own anonymous aggregate telemetry (DataStore MeteorMerge_Stats) and the
number of saved player profiles (count only, no IDs) for the authorized universe via Open Cloud.
Writes metrics/game_stats_snapshot.json. Usage: python3 tools/game_stats.py"""
import json, os, urllib.request, urllib.error, urllib.parse, datetime

ROOT = os.path.join(os.path.dirname(__file__), "..")
U = json.load(open(os.path.join(ROOT, "tools", "authorized_target.json")))["universe_id"]
assert U, "no authorized target"
KEY = os.environ.get("ROBLOX_API_KEY", "proxy-injected")
B = f"https://apis.roblox.com/cloud/v2/universes/{U}/data-stores"

def get(url):
    req = urllib.request.Request(url, headers={"x-api-key": KEY})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        return {"http_error": e.code}

out = {"universe_id": U, "queried_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
       "source": "In-game aggregate telemetry (DataStore MeteorMerge_Stats) via Open Cloud; robuxGross is in-game recorded gross price, NOT official revenue"}
g = get(f"{B}/MeteorMerge_Stats/entries/global")
out["global"] = g.get("value", g)
days = {}
today = datetime.datetime.now(datetime.timezone.utc).date()
for i in range(8):
    d = (today - datetime.timedelta(days=i)).isoformat()
    r = get(f"{B}/MeteorMerge_Stats/entries/day_{d}")
    if "value" in r:
        days[d] = r["value"]
out["days"] = days
# Count saved profiles (players who ever loaded data) — count only.
count, token = 0, ""
for _ in range(100):
    r = get(f"{B}/MeteorMerge_v1/entries?maxPageSize=256" + (f"&pageToken={urllib.parse.quote(token, safe='')}" if token else ""))
    count += len(r.get("dataStoreEntries", []))
    token = r.get("nextPageToken", "")
    if not token:
        break
out["saved_profiles"] = count
os.makedirs(os.path.join(ROOT, "metrics"), exist_ok=True)
json.dump(out, open(os.path.join(ROOT, "metrics", "game_stats_snapshot.json"), "w"), indent=2)
print(json.dumps(out, indent=1))

"""Pulls Roblox Analytics Query API metrics for the authorized universe ONLY and writes
metrics/analytics_snapshot.json. Key is injected by the environment proxy (never stored).
Usage: python3 tools/metrics.py"""
import json, os, time, urllib.request, datetime

ROOT = os.path.join(os.path.dirname(__file__), "..")
target = json.load(open(os.path.join(ROOT, "tools", "authorized_target.json")))
U = target["universe_id"]
assert U, "no authorized target"
BASE = f"https://apis.roblox.com/analytics-query-api/v1/universes/{U}"
KEY = os.environ.get("ROBLOX_API_KEY", "proxy-injected")
METRICS = ["DailyActiveUsers", "Visits", "AverageSessionLengthMinutes", "D1Retention", "D7Retention",
           "PayingUsers", "DailyRevenue", "AverageRevenuePerPayingUser"]
START = "2026-12-10T00:00:00Z"

def call(url, body=None):
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body else None,
                                 headers={"x-api-key": KEY, "Content-Type": "application/json"},
                                 method="POST" if body else "GET")
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)

def query(metric, granularity="OneDay"):
    end = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(days=1)).strftime("%Y-%m-%dT00:00:00Z")
    res = call(BASE + "/metrics", {"metric": metric, "granularity": granularity, "startTime": START, "endTime": end})
    for _ in range(20):
        if res.get("done"):
            break
        time.sleep(3)
        res = call(f"https://apis.roblox.com/analytics-query-api/{res['path']}")
    return res.get("response", res.get("error"))

out = {"universe_id": U, "queried_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
       "source": "Roblox Open Cloud Analytics Query API (beta), granularity OneDay", "metrics": {}}
for m in METRICS:
    try:
        out["metrics"][m] = query(m)
    except Exception as e:
        out["metrics"][m] = {"error": str(e)}
    time.sleep(1.5)
os.makedirs(os.path.join(ROOT, "metrics"), exist_ok=True)
json.dump(out, open(os.path.join(ROOT, "metrics", "analytics_snapshot.json"), "w"), indent=2)
print(json.dumps(out, indent=1)[:3000])

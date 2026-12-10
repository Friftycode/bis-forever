import json, os, re, sys, time, urllib.request, html

root = sys.argv[1]          # repo root
cache_path = os.path.join(root, ".research", "tooltips.json")
cache = json.load(open(cache_path, encoding="utf-8")) if os.path.exists(cache_path) else {}

ids = set()
for f in ["ForeverBiS/Data/Items.lua", "ForeverBiS/Data/Classes.lua"]:
    t = open(os.path.join(root, f), encoding="utf-8").read()
    ids |= {int(x) for x in re.findall(r"id\s*=\s*(\d{4,6})", t)}
    ids |= {int(x) for x in re.findall(r'\{\s*"[^"]+",\s*(\d{4,6}),\s*"', t)}
for x in json.load(open(os.path.join(root, ".research", "raid-items.json"), encoding="utf-8")):
    ids.add(x["id"])
lgs = open(sys.argv[2], encoding="utf-8").read()
ids |= {int(x) for x in re.findall(r"\{\s*(\d{5,6}),\s*\"", lgs)}

todo = sorted(i for i in ids if str(i) not in cache)
print("ids", len(ids), "todo", len(todo))
for n, i in enumerate(todo):
    url = f"https://nether.wowhead.com/forever/tooltip/item/{i}"
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        data = json.loads(urllib.request.urlopen(req, timeout=20).read().decode("utf-8"))
        cache[str(i)] = data
    except Exception as e:
        cache[str(i)] = {"error": str(e)}
    if n % 25 == 0:
        json.dump(cache, open(cache_path, "w", encoding="utf-8"))
        print(n, i)
    time.sleep(0.15)
json.dump(cache, open(cache_path, "w", encoding="utf-8"))
print("done", len(cache))

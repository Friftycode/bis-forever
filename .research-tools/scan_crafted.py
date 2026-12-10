import json, os, sys, time, urllib.request
root = sys.argv[1]
ranges = [(int(a), int(b)) for a, b in (r.split("-") for r in sys.argv[2:])]
path = os.path.join(root, ".research", "tooltips.json")
cache = json.load(open(path, encoding="utf-8"))
found = []
for a, b in ranges:
    for i in range(a, b + 1):
        if str(i) not in cache:
            try:
                req = urllib.request.Request(f"https://nether.wowhead.com/forever/tooltip/item/{i}", headers={"User-Agent": "Mozilla/5.0"})
                cache[str(i)] = json.loads(urllib.request.urlopen(req, timeout=20).read().decode("utf-8"))
            except Exception as e:
                cache[str(i)] = {"error": str(e)}
            time.sleep(0.12)
        t = cache[str(i)].get("tooltip") or ""
        if "Artisan" in t:
            found.append((i, cache[str(i)].get("name")))
json.dump(cache, open(path, "w", encoding="utf-8"))
for f in found:
    print(*f)
print("found", len(found))

import html, json, re, sys

src, out = sys.argv[1], sys.argv[2]
c = open(src, encoding="utf-8", errors="replace").read()
items = []
for li in re.findall(r'<li class="flex flex-col gap-1 border-t.*?</li>', c, re.S):
    m = re.search(r'wowhead\.com/forever/item=(\d+)"[^>]*>([^<]+)</a>', li)
    if not m:
        continue
    ps = [html.unescape(re.sub(r"<[^>]+>", "", p)).strip() for p in re.findall(r"<p[^>]*>(.*?)</p>", li, re.S)]
    ps = [p for p in ps if p]
    meta = ps[1] if len(ps) > 1 else ""
    parts = [x.strip() for x in re.split(r"\s*[·�]\s*", meta) if x.strip()]
    ilvl = None
    for x in parts:
        mm = re.match(r"Item level (\d+)", x)
        if mm:
            ilvl = int(mm.group(1))
    parts = [x for x in parts if not x.startswith("Item level")]
    status = re.findall(r'<span class="shrink-0[^>]*>([^<]+)</span>', li)
    items.append({
        "id": int(m.group(1)), "name": html.unescape(m.group(2)),
        "slot": parts[0] if parts else "", "type": parts[1] if len(parts) > 1 else "",
        "ilvl": ilvl, "lines": ps[2:], "status": status[0] if status else "",
    })
seen, uniq = set(), []
for it in items:
    if it["id"] in seen:
        continue
    seen.add(it["id"]); uniq.append(it)
json.dump(uniq, open(out, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(len(uniq))

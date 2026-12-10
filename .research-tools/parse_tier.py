import html, json, re, sys, glob, os

out = []
for f in sorted(glob.glob(os.path.join(sys.argv[1], "tier-*.html"))):
    cls = os.path.basename(f)[5:-5]
    c = open(f, encoding="utf-8", errors="replace").read()
    for li in re.findall(r'<li><span class="font-semibold"[^>]*>(.*?)</li>', c, re.S):
        spans = re.findall(r"(?:^|<span[^>]*>)(.*?)</span>", li, re.S)
        txt = [html.unescape(re.sub(r"<!--.*?-->|<[^>]+>", "", s)).strip() for s in spans]
        if len(txt) < 3:
            continue
        name = txt[0]
        meta = [x.strip() for x in re.split(r"\s*[·�]\s*", txt[1]) if x.strip()]
        lines = [x.strip() for x in re.split(r"\s*[·�]\s*", txt[2]) if x.strip()]
        out.append({"class": cls, "name": name, "meta": meta, "lines": lines})
json.dump(out, open(sys.argv[2], "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(len(out))
for o in out:
    if o["class"] == "warlock":
        print(o)

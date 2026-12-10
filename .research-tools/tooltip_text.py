import html, json, re

def lines(tip):
    t = tip or ""
    t = re.sub(r"<!--.*?-->", "", t)
    t = re.sub(r"<br\s*/?>|</tr>|</td>|</th>|</div>|</table>", "\n", t)
    t = re.sub(r"<[^>]+>", "", t)
    t = html.unescape(t)
    out = []
    for l in t.split("\n"):
        l = re.sub(r"\s+", " ", l).strip()
        if l:
            out.append(l)
    return out

if __name__ == "__main__":
    import sys
    c = json.load(open(sys.argv[1], encoding="utf-8"))
    for i in sys.argv[2:]:
        d = c.get(i, {})
        print(i, d.get("name"), d.get("error"))
        for l in lines(d.get("tooltip")):
            print("   ", l)

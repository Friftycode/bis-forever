import sys
p = sys.argv[1]
raw = open(p, "rb").read().decode("utf-8")
nl = "\r\n" if "\r\n" in raw else "\n"
lines = raw.split(nl)
for i in range(3895, 3965):
    l = lines[i]
    l = l.replace('"Loot (15)"', '"Loot (18)"').replace("#list == 15", "#list == 18").replace("all fifteen", "all eighteen")
    l = l.replace("#page.loot.list < 15", "#page.loot.list < 18").replace('" of 15"', '" of 18"').replace("#page.loot.list == 15", "#page.loot.list == 18")
    l = l.replace("278614", "278663").replace("278607", "278667")
    lines[i] = l
open(p, "wb").write(nl.join(lines).encode("utf-8"))

import sys, re
import build_raid as B

mis, newboss = [], []
for iid, (n, s) in B.LGS_SRC.items():
    it = B.DB.get(iid)
    if not it or not it["boss"]:
        continue
    m = re.match(r"(Hyjal Summit|Barrow Deeps|Onyxia's Lair)(?:, (.+))?$", s)
    if not m:
        continue
    b = B.BOSS_ALIAS.get(it["boss"], it["boss"])
    if m.group(2) and m.group(2) not in (b, "trash"):
        mis.append((n, m.group(2), b))
    if not m.group(2) and m.group(1) != "Onyxia's Lair":
        newboss.append((iid, n, m.group(1), b))
print("mismatch", mis)
print("LGS lacks boss, Wowhead has:", len(newboss))
for x in newboss:
    print(x)

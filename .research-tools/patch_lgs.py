# python patch_lgs.py <bis-forever root> <LGS Data.lua to patch>
# Adds the boss Wowhead Forever names ("Dropped by") to raid loot that the list knows only by raid,
# and adds raid drops with a known boss that the list lacks. Nothing else is changed.
import re, sys
sys.argv = [sys.argv[0], sys.argv[1], sys.argv[2]]
import build_raid as B

path = sys.argv[2]
txt = open(path, encoding="utf-8").read()
nl = "\r\n" if "\r\n" in txt else "\n"

def wow_boss(iid):
    it = B.DB.get(iid)
    if not it or not it["boss"]:
        return None, None
    b = B.BOSS_ALIAS.get(it["boss"], it["boss"])
    if b == "Onyxia":
        return "Onyxia's Lair", None
    r = B.BOSS_RAID.get(b)
    return (r, b) if r else (None, None)

changed = 0
def fix(m):
    global changed
    iid, name, src = int(m.group(1)), m.group(2), m.group(3)
    if src not in ("Hyjal Summit", "Barrow Deeps"):
        return m.group(0)
    raid, boss = wow_boss(iid)
    if raid == src and boss:
        changed += 1
        return m.group(0).replace(f'"{src}"', f'"{src}, {boss}"')
    return m.group(0)

txt = re.sub(r'\{ (\d{5,6}), "((?:[^"\\]|\\.)*)", "([^"]+)" \}', fix, txt)

known = {int(x) for x in re.findall(r"\{ (\d{5,6}), \"", txt)}
gone = {int(x) for x in re.findall(r"\[(\d{5,6})\] = true", txt)}
added = []
for iid, it in sorted(B.DB.items()):
    if iid in known or iid in gone or it["name"].startswith("Corrupted ") or it["quality"] != 4:
        continue
    raid, boss = wow_boss(iid)
    if raid in ("Hyjal Summit", "Barrow Deeps") and boss:
        name = it["name"].replace('"', '\\"')
        added.append(f'\t{{ {iid}, "{name}", "{raid}, {boss}" }},')

if added:
    anchor = '\t{ 279028, "Corrupted Pauldrons of the Warden"'
    i = txt.index(anchor)
    txt = txt[:i] + nl.join(added) + nl + txt[i:]

m = re.search(r"ns\.SEED_VERSION = (\d+)", txt)
txt = txt.replace(m.group(0), f"ns.SEED_VERSION = {int(m.group(1)) + 1}")
open(path, "w", encoding="utf-8", newline="").write(txt)
print("boss added", changed, "items added", len(added))
for a in added:
    print(a)

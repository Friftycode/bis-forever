import json, re, sys, os, collections
import items as IT
import boss_sources as BS
from guide_bis import GUIDE

ROOT = sys.argv[1]
LGS = sys.argv[2]
OUT = os.path.join(ROOT, "ForeverBiS", "Data", "Raid.lua")
R = lambda p: os.path.join(ROOT, ".research", p)

DB = IT.load_all(R("tooltips.json"))
SPECS = json.load(open(R("specs.json"), encoding="utf-8"))
TS = {x["id"]: x for x in json.load(open(R("raid-items.json"), encoding="utf-8"))}

# ---------------------------------------------------------------- sources per item
lgs_txt = open(LGS, encoding="utf-8").read()
LGS_SRC = {}
for iid, name, src in re.findall(r'\{\s*(\d{5,6}),\s*"((?:[^"\\]|\\.)*)",\s*"([^"]+)"', lgs_txt):
    LGS_SRC[int(iid)] = (name, src)

RAIDS = ["Hyjal Summit", "Barrow Deeps", "Onyxia's Lair"]
BOSS_RAID = dict(BS.RAID_OF)
for b in ["Del'lynar Songwood", "Ravus and Darlissa", "Sonya Darkhallow"]:
    BOSS_RAID[b] = "Barrow Deeps"
BOSS_ALIAS = {"Bandalar, Summit Guardian": "Bandalar", "Kathris": "Kathris the Haunted", "Barrow Deeps trash": None,
              "Vaelorian": "Time-Lost Battalion", "Basaltus": "Time-Lost Battalion", "Astraea": "Time-Lost Battalion",
              "Time-Lost Battalion Controller": "Time-Lost Battalion", "Stormwraith": "Sylvestris Dusksong",
              "Arrax": "Khalith the Dreadspinner", "Lady Starsong": "Council of Thorns",
              "Mave Whisperwind": "Council of Thorns", "Valdrus Blackthorne": "Council of Thorns"}

NAME_TO_ID = {}
for i, it in DB.items():
    NAME_TO_ID.setdefault(it["name"], set()).add(i)

def votes_for(iid):
    v = collections.Counter()
    srcs = collections.defaultdict(list)
    it = DB.get(iid)
    name = it["name"] if it else (LGS_SRC.get(iid, ("",))[0])
    if it and it["boss"]:
        b = BOSS_ALIAS.get(it["boss"], it["boss"])
        if b:
            v[b] += 2; srcs[b].append("wowhead")
    for sname, table in BS.SOURCES.items():
        for boss, lst in table.items():
            if name in lst.split("|"):
                b = BOSS_ALIAS.get(boss, boss)
                if b:
                    v[b] += 1; srcs[b].append(sname)
    if iid in LGS_SRC:
        s = LGS_SRC[iid][1]
        m = re.match(r"(Hyjal Summit|Barrow Deeps|Onyxia's Lair), (.+)", s)
        if m and m.group(2) != "trash":
            v[m.group(2)] += 1; srcs[m.group(2)].append("lgs")
    return v, srcs

def raid_of(iid):
    v, _ = votes_for(iid)
    if v:
        boss = v.most_common(1)[0][0]
        return BOSS_RAID.get(boss), boss
    s = LGS_SRC.get(iid, ("", ""))[1]
    for r in RAIDS:
        if s.startswith(r):
            return r, "trash" if "trash" in s else None
    if iid in DB and DB[iid]["boss"] == "Onyxia":
        return "Onyxia's Lair", "Onyxia"
    return None, None

# ---------------------------------------------------------------- tier pieces
TOKEN_GROUP = {"WARRIOR": "Harbinger", "SHAMAN": "Harbinger", "WARLOCK": "Harbinger",
               "PALADIN": "Sentinel", "ROGUE": "Sentinel", "PRIEST": "Sentinel",
               "HUNTER": "Warden", "MAGE": "Warden", "DRUID": "Warden"}
TOKEN_SLOT = {"Head": ("Helm", "Onyxia"), "Shoulders": ("Pauldrons", "Kathris the Haunted"),
              "Chest": ("Chestguard", "The Wild King"), "Hands": ("Gloves", None),
              "Legs": ("Leggings", None), "Feet": ("Boots", "Tracker Stillwind")}
cls_txt = open(os.path.join(ROOT, "ForeverBiS", "Data", "Classes.lua"), encoding="utf-8").read()
TIER_KEY_OF_SPEC = {
    "DRUID_BAL": "GROVE_BAL", "DRUID_FERAL": "GROVE_FERAL", "DRUID_TANK": "GROVE_TANK", "DRUID_RESTO": "GROVE_RESTO",
    "HUNTER_BM": "WILDSTALKER", "HUNTER_MM": "WILDSTALKER", "HUNTER_SV": "WILDSTALKER",
    "PALADIN_HOLY": "JUSTICE_HOLY", "PALADIN_PROT": "JUSTICE_PROT", "PALADIN_RET": "JUSTICE_RET",
    "PALADIN_SHOCK": "JUSTICE_HOLY", "PALADIN_HOLYPROT": "JUSTICE_PROT", "PALADIN_RETPROT": "JUSTICE_PROT",
    "SHAMAN_ELE": "SPIRIT_ELE", "SHAMAN_ENH": "SPIRIT_ENH", "SHAMAN_RESTO": "SPIRIT_RESTO", "SHAMAN_ELEHANCE": "SPIRIT_ELE",
    "WARRIOR_ARMS": "GLORY_DPS", "WARRIOR_FURY": "GLORY_DPS", "WARRIOR_PROT": "GLORY_TANK", "WARRIOR_FURYPROT": "GLORY_TANK",
}
for k in ["MAGE_ARCANE", "MAGE_FIRE", "MAGE_FROST", "MAGE_FROSTFIRE"]:
    TIER_KEY_OF_SPEC[k] = "MANAFLARE"
for k in ["PRIEST_DISC", "PRIEST_HOLY"]:
    TIER_KEY_OF_SPEC[k] = "CONV_HEAL"
for k in ["PRIEST_SHADOW", "PRIEST_SMITE"]:
    TIER_KEY_OF_SPEC[k] = "CONV_SHADOW"
for k in ["ROGUE_ASSA", "ROGUE_COMBAT", "ROGUE_SUB"]:
    TIER_KEY_OF_SPEC[k] = "GRIMSTITCH"
for k in ["WARLOCK_AFF", "WARLOCK_DEMO_S", "WARLOCK_DEMO_F", "WARLOCK_DESTRO"]:
    TIER_KEY_OF_SPEC[k] = "DEMONHEART"
TIER_SETS = {}
for key, setname, body in re.findall(r'\n\t([A-Z_]+) = \{ "([^"]+)", \{(.*?)\} \},', cls_txt):
    TIER_SETS[key] = (setname, [(s, int(i)) for s, i, _ in re.findall(r'\{ "([^"]+)", (\d+), "([^"]+)" \}', body)])

# ---------------------------------------------------------------- weights
def caster(school, crit=9, spi=0.05, hit=13, heal=0.0, holy=0):
    w = dict(sp=1, int=0.45, spi=spi, hit=hit, crit=crit, spellcrit=crit, haste=10, pen=0.25, sta=0.05, heal_only=heal)
    for s, f in school.items():
        w[s] = f
    return w
def healer(spi, crit=6, int_=0.6):
    return dict(heal=1, sp=0.05, int=int_, spi=spi, mp5=2.5, crit=crit, spellcrit=crit, haste=8, sta=0.05)
def phys(str_, agi, ap=1, crit=25, hit=20, haste=18, exp=18, sp=0, int_=0):
    return dict(ap=ap, str=str_, agi=agi, crit=crit, physcrit=crit, hit=hit, haste=haste, exp=exp, sta=0.05, sp=sp, int=int_)
def tank(druid=False, pal=False):
    w = dict(sta=1.5, defe=1.6, dodge=20, parry=16, block=10, armor=0.06 if druid else 0.03, str=0.5,
             agi=1.0 if druid else 0.6, hit=10, exp=10, ap=0.05)
    if pal:
        w.update(sp=0.5, int=0.3)
    return w

W = {
    "DRUID_BAL": caster({"arcane": 0.5, "nature": 0.5}), "DRUID_FERAL": phys(2.4, 1.6, haste=10),
    "DRUID_TANK": tank(druid=True), "DRUID_RESTO": healer(0.5),
    "HUNTER_BM": phys(0.1, 2.2, int_=0.3), "HUNTER_MM": phys(0.1, 2.2, int_=0.3), "HUNTER_SV": phys(0.1, 2.3, int_=0.3),
    "MAGE_ARCANE": caster({"arcane": 1}), "MAGE_FIRE": caster({"fire": 1}, crit=12), "MAGE_FROST": caster({"frost": 1}),
    "MAGE_FROSTFIRE": caster({"fire": 0.5, "frost": 0.5}, crit=11),
    "PALADIN_HOLY": healer(0.1, crit=10, int_=0.7), "PALADIN_PROT": tank(pal=True),
    "PALADIN_RET": phys(2, 1.1, crit=22, hit=18, haste=15, exp=15, sp=0.35, int_=0.25),
    "PALADIN_SHOCK": caster({"holy": 1}, crit=10), "PALADIN_HOLYPROT": tank(pal=True), "PALADIN_RETPROT": tank(pal=True),
    "PRIEST_DISC": healer(0.5), "PRIEST_HOLY": healer(0.5),
    "PRIEST_SHADOW": caster({"shadow": 1}, crit=7, spi=0.25, hit=12), "PRIEST_SMITE": caster({"holy": 1}, crit=10),
    "ROGUE_ASSA": phys(1, 1.9, hit=22, haste=20), "ROGUE_COMBAT": phys(1, 1.9, hit=22, haste=20), "ROGUE_SUB": phys(1, 1.9, hit=22, haste=20),
    "SHAMAN_ELE": caster({"nature": 1}), "SHAMAN_ENH": phys(2, 1.2, crit=22, hit=18, sp=0.3, int_=0.25),
    "SHAMAN_RESTO": healer(0.2, crit=7), "SHAMAN_ELEHANCE": caster({"nature": 1}),
    "WARLOCK_AFF": caster({"shadow": 1}, crit=5), "WARLOCK_DEMO_S": caster({"shadow": 1}, crit=9),
    "WARLOCK_DEMO_F": caster({"fire": 1}, crit=11), "WARLOCK_DESTRO": caster({"fire": 1}, crit=11),
    "WARRIOR_ARMS": phys(2, 1.25), "WARRIOR_FURY": phys(2, 1.25), "WARRIOR_PROT": tank(), "WARRIOR_FURYPROT": tank(),
}
SET_BONUS = {"caster": 5, "healer": 6, "physical": 8, "hunter": 8, "tank": 4}

ARMOR = {"WARRIOR": ["Plate", "Mail", "Leather", "Cloth"], "PALADIN": ["Plate", "Mail", "Leather", "Cloth"],
         "HUNTER": ["Mail", "Leather", "Cloth"], "SHAMAN": ["Mail", "Leather", "Cloth"], "ROGUE": ["Leather", "Cloth"],
         "DRUID": ["Leather", "Cloth"], "PRIEST": ["Cloth"], "MAGE": ["Cloth"], "WARLOCK": ["Cloth"]}
TANK_ARMOR = {"WARRIOR": ["Plate"], "PALADIN": ["Plate"], "DRUID": ["Leather"]}
WEAPONS = {"WARRIOR": "Sword Axe Mace Dagger Fist Weapon Polearm Staff Shield Bow Gun Crossbow Thrown",
           "PALADIN": "Sword Axe Mace Polearm Shield Libram",
           "HUNTER": "Sword Axe Polearm Staff Dagger Fist Weapon Bow Gun Crossbow",
           "ROGUE": "Dagger Sword Mace Fist Weapon Bow Gun Crossbow Thrown",
           "PRIEST": "Dagger Mace Staff Wand Held", "SHAMAN": "Axe Mace Staff Dagger Fist Weapon Shield Totem Held",
           "MAGE": "Dagger Sword Staff Wand Held", "WARLOCK": "Dagger Sword Staff Wand Held",
           "DRUID": "Dagger Mace Staff Fist Weapon Idol Held"}
DUAL = {"WARRIOR_FURY", "ROGUE_ASSA", "ROGUE_COMBAT", "ROGUE_SUB"}
TWO_H = {"WARRIOR_ARMS", "PALADIN_RET", "SHAMAN_ENH", "DRUID_FERAL", "DRUID_TANK", "HUNTER_BM", "HUNTER_MM", "HUNTER_SV"}
SHIELD = {"WARRIOR_PROT", "WARRIOR_FURYPROT", "PALADIN_PROT", "PALADIN_HOLYPROT", "PALADIN_RETPROT",
          "PALADIN_HOLY", "PALADIN_SHOCK", "SHAMAN_RESTO", "SHAMAN_ELE", "SHAMAN_ELEHANCE"}

def weapon_type(it):
    t = it["type"] or ""
    return t

def addon_slot(spec, it):
    """Which list of the addon an item goes in for this spec, or None."""
    cls, key, role = spec["class"], spec["key"], spec["role"]
    s, t = it["slot"], weapon_type(it)
    allowed = WEAPONS[cls].split()
    slots = [g["slot"] for g in spec["gear"]]
    ranged = "Wand" if "Wand" in slots else "Ranged"
    if s in ("Head", "Shoulders", "Chest", "Wrist", "Hands", "Waist", "Legs", "Feet"):
        types = TANK_ARMOR.get(cls) if role == "tank" else ARMOR[cls]
        return s if t in (types or ARMOR[cls]) else None
    if s in ("Neck", "Back", "Rings", "Trinkets"):
        return s
    if s == "Two-Hand":
        if not any(a in t for a in allowed):
            return None
        if role in ("caster", "healer"):
            return "Main Hand" if "Staff" in t else None
        if key in TWO_H or (role == "tank" and cls == "DRUID"):
            return "Main Hand"
        return None
    if s in ("One-Hand", "Main Hand"):
        if not any(a in t for a in allowed):
            return None
        if key == "DRUID_FERAL" or key == "DRUID_TANK":
            return None
        if key in TWO_H and cls == "HUNTER":
            return None
        return "Main Hand"
    if s == "Off Hand":
        if "Shield" in t:
            return "Off Hand" if key in SHIELD and "Shield" in allowed else None
        return "Off Hand" if key in DUAL else None
    if s == "Held":
        return "Off Hand" if "Held" in allowed and role in ("caster", "healer") else None
    if s in ("Ranged", "Thrown"):
        if t == "Wand":
            return ranged if "Wand" in allowed else None
        if s == "Thrown" or t in ("Bow", "Gun", "Crossbow"):
            return "Ranged" if t in allowed or (s == "Thrown" and "Thrown" in allowed) else None
        return None
    if s == "Relic":
        return "Ranged" if t in allowed else None
    return None

def score(spec, it, slot, tier=False):
    w = W[spec["key"]]
    st = it["stats"]
    v = 0.0
    role = spec["role"]
    for k, x in st.items():
        if k == "heal":
            if role == "healer":
                v += x * w.get("heal", 0)
            elif role == "caster":
                v += x * w.get("heal_only", 0)
            continue
        if k == "sp":
            if role == "healer":
                continue  # healing part already counted
            v += x * w.get("sp", 0)
            continue
        if k == "def":
            v += x * w.get("defe", 0); continue
        if k == "dps":
            continue
        v += x * w.get(k, 0)
    d = st.get("dps", 0)
    if d and role in ("physical", "hunter", "tank"):
        t = it["type"] or ""
        ranged = t in ("Bow", "Gun", "Crossbow") or it["slot"] == "Thrown"
        if role == "hunter":
            v += d * (14 if ranged else 2)
        elif ranged:
            v += d * 1
        elif slot == "Off Hand":
            v += d * 7
        elif role == "tank":
            v += d * 4
        else:
            v += d * 14
    if tier:
        v += SET_BONUS.get(role, 5)
    return round(v, 1)

SUFFIX = {"Head": 40, "Chest": 40, "Legs": 40, "Shoulders": 30, "Hands": 30, "Feet": 30, "Waist": 30, "Back": 22, "Wrist": 20}
def baseline(spec, group):
    """Best pre-raid score in the slot (the second best for rings and trinkets)."""
    vals = []
    for e in group["items"]:
        it = DB.get(e["id"])
        if not it:
            continue
        sc = score(spec, it, group["slot"])
        if sc <= 0 and group["slot"] in SUFFIX and spec["role"] in ("caster", "healer"):
            sc = SUFFIX[group["slot"]] * 1.0  # random-suffix base item: rough value of a good suffix
        vals.append(sc)
    vals.sort(reverse=True)
    if not vals:
        return 0
    if group["slot"] in ("Rings", "Trinkets"):
        return vals[1] if len(vals) > 1 else vals[0]
    return vals[0]

# ---------------------------------------------------------------- candidates
# Head of Onyxia quest rewards; 13000 has no Forever source
QUEST_REWARD = {18403, 18404, 18406}
EXCLUDE = {13000}
SKIP_TYPES = {"Junk", "Quest", "Container", "Reagent"}
RAID_IDS = {}
pool = set(TS) | set(LGS_SRC) | {i for k in GUIDE.values() for i in k} | \
       {i for i, it in DB.items() if BOSS_ALIAS.get(it["boss"], it["boss"]) in BOSS_RAID or it["boss"] == "Onyxia"}
for iid in pool:
    it = DB.get(iid)
    if not it or not it["slot"] or it["name"].startswith("Corrupted ") or iid in EXCLUDE:
        continue
    if it["quality"] is not None and it["quality"] < 3:
        continue
    raid, boss = raid_of(iid)
    if raid:
        RAID_IDS[iid] = (raid, boss)

CLASSIC_ONLY = {int(i) for i in re.findall(r'\{\s*(\d{5,6}),\s*"(?:[^"\\]|\\.)*",\s*"Onyxia\'s Lair",\s*true\s*\}', lgs_txt)}

def src_text(iid):
    raid, boss = RAID_IDS[iid]
    if iid in QUEST_REWARD:
        return "Head of Onyxia quest - Onyxia's Lair"
    if raid == "Onyxia's Lair":
        boss = "Onyxia"
    if boss and boss != "trash":
        return f"{boss} - {raid}"
    if boss == "trash":
        return f"Trash - {raid}"
    return f"Boss not known yet - {raid}"

TIER_ENTRY = {}
def tier_src(cls, slot):
    word, boss = TOKEN_SLOT[slot]
    token = f"Corrupted {word} of the {TOKEN_GROUP[cls]}"
    if boss:
        return f"{boss} - {BOSS_RAID.get(boss, 'Hyjal Summit')}", token
    return "Boss not known yet", token

# Crafted Artisan's Tier pieces (item level 60, BoE), by the set their tooltip names
import json as _json
_raw = _json.load(open(R("tooltips.json"), encoding="utf-8"))
CRAFTED = collections.defaultdict(dict)   # set name -> slot -> id
PROF = {"Cloth": "Tailoring", "Leather": "Leatherworking", "Mail": "Leatherworking", "Plate": "Blacksmithing"}
for k, v in _raw.items():
    t = v.get("tooltip") or ""
    if "Artisan" not in t or (v.get("name") or "").startswith(("Pattern", "Plans")):
        continue
    it = DB.get(int(k))
    m = re.search(r">([A-Z][A-Za-z' ]+?)</a> \(0/6\)", t) or re.search(r"([A-Z][A-Za-z' ]+?) \(0/6\)", " ".join(IT.tip_lines(t)))
    if it and m and it["slot"]:
        CRAFTED[m.group(1).strip()][it["slot"]] = int(k)

report = {}
out_specs = {}
for spec in SPECS:
    key, cls = spec["key"], spec["class"]
    groups = {g["slot"]: g for g in spec["gear"]}
    cands = collections.defaultdict(list)
    guide = GUIDE.get(key, {})
    setkey = TIER_KEY_OF_SPEC.get(key)
    setname, pieces = TIER_SETS.get(setkey, (None, []))
    for slot, iid in pieces:
        it = DB.get(iid)
        if not it or slot not in groups:
            continue
        src, token = tier_src(cls, slot)
        cands[slot].append(dict(id=iid, name=it["name"], src=src, note="Token: " + token, kind="tier",
                                score=score(spec, it, slot, tier=True), guide=len(guide.get(iid, []))))
    for iid, (raid, boss) in RAID_IDS.items():
        it = DB[iid]
        if it["classes"] and cls not in it["classes"]:
            continue
        slot = addon_slot(spec, it)
        if not slot or slot not in groups:
            continue
        sc = score(spec, it, slot)
        if sc <= 0 and iid not in guide:
            continue
        note = []
        if it["slot"] == "Two-Hand":
            note.append("2H")
        if it["chance"]:
            note.append(f"{it['chance']:.0f}% drop")
        elif iid in QUEST_REWARD:
            note.append("Quest reward")
        elif iid in CLASSIC_ONLY and not it["boss"]:
            note.append("Classic Onyxia loot, not seen in Forever yet")
        cands[slot].append(dict(id=iid, name=it["name"], src=src_text(iid), note=", ".join(note) or None,
                                kind=raid, score=sc, guide=len(guide.get(iid, []))))
    entries = []
    rep = {}
    for slot in [g["slot"] for g in spec["gear"]]:
        lst = sorted(cands.get(slot, []), key=lambda e: (-e["guide"], -e["score"]))
        guided = any(e["guide"] for e in lst)
        if not lst:
            continue
        base = baseline(spec, groups[slot])
        multi = slot in ("Rings", "Trinkets")
        nbis = 2 if multi else 1
        floor = 0.6 * base if base > 0 else 10
        lst = [e for e in lst if e["score"] >= floor or e["kind"] == "tier" or e["guide"]]
        keep = lst[: (4 if multi else 3)]
        keep += [e for e in lst if e["guide"] and e not in keep]
        keep += [e for e in lst if e["kind"] == "tier" and e not in keep]
        given = 0
        for e in keep:
            # A slot whose pre-raid list has no readable value (procs, use effects) never gets a raid BiS by guess
            unseen = "not seen in Forever" in (e.get("note") or "")
            if guided:
                ok = given < nbis and e["guide"] > 0
            else:
                ok = given < nbis and base > 0 and e["score"] > base and not unseen
            e["tag"] = "BiS" if ok else "Alt"
            given += 1 if ok else 0
            entries.append(dict(slot=slot, **e))
        cid = CRAFTED.get(setname, {}).get(slot)
        if cid and cid in DB:
            cit = DB[cid]
            prof = PROF.get(cit["type"], "Crafted")
            entries.append(dict(slot=slot, id=cid, name=cit["name"], tag="Alt", kind="Crafted", score=0,
                                src=f"{prof} 300 - Guardians of Hyjal reputation, BoE",
                                note="Artisan's Tier, item level 60: wear 1, or 2 with the Rousing Seed Pod"))
        rep[slot] = (base, [(e["name"], e["score"], e["tag"]) for e in keep])
    out_specs[key] = dict(set=setname, entries=entries)
    report[key] = rep

# ---------------------------------------------------------------- write Lua
def q(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'

used = {}
for key, d in out_specs.items():
    for e in d["entries"]:
        used[e["id"]] = (e["name"], e["src"])

L = []
L.append("-- Generated by .research-tools/build_raid.py on 15 Dec 2026. Do not edit by hand: rerun the script.")
L.append("-- Stats: Wowhead Forever item tooltips. Bosses: Wowhead's \"Dropped by\", Mobalytics, CoachCarry, FullBoosts,")
L.append("-- classicwowforever, Method, ConquestCapped, Leather Gear Solid's loot list. Tier tokens: Method, Wowhead,")
L.append("-- Mobalytics, FullBoosts. BiS picks: Wowhead, ConquestCapped and Icy Veins guides where they exist (guide_bis.py).")
L.append("local _, ns = ...")
L.append("local D = ns.Data")
L.append("")
L.append("-- id = { name, source }")
L.append("local ITEM = {")
for iid in sorted(used):
    n, s = used[iid]
    L.append(f"\t[{iid}] = {{ {q(n)}, {q(s)} }},")
L.append("}")
L.append("")
L.append("-- spec = { tier set name, { slot, id, tag, note }, ... }")
L.append("local SPEC = {")
for key in sorted(out_specs):
    d = out_specs[key]
    L.append(f"\t{key} = {{ set = {q(d['set'] or '')},")
    for e in d["entries"]:
        note = q(e["note"]) if e.get("note") else "nil"
        kind = "Tier" if e["kind"] == "tier" else e["kind"]
        L.append(f"\t\t{{ {q(e['slot'])}, {e['id']}, {q(e['tag'])}, {note}, {q(kind)} }},")
    L.append("\t},")
L.append("}")
L.append("")
L.append('local INTRO = "Raids opened 9 Dec 2026: Barrow Deeps (10), Hyjal Summit (20) and Onyxia\'s Lair (40)."')
L.append('local SECTIONS = { "Tier", "Crafted", "Hyjal Summit", "Barrow Deeps", "Onyxia\'s Lair" }')
L.append("")
L.append("D.raidBySpec = {}")
L.append("for key, spec in pairs(SPEC) do")
L.append("\tlocal by = {}")
L.append("\tfor _, e in ipairs(spec) do")
L.append("\t\tlocal item = ITEM[e[2]]")
L.append("\t\tby[e[5]] = by[e[5]] or {}")
L.append("\t\ttable.insert(by[e[5]], { slot = e[1], id = e[2], name = item[1], src = item[2], tag = e[3], note = e[4] })")
L.append("\tend")
L.append("\tlocal sections = {}")
L.append("\tfor _, name in ipairs(SECTIONS) do")
L.append("\t\tif by[name] then")
L.append("\t\t\tlocal title = name == \"Tier\" and (\"Tier 1: \" .. spec.set .. \" (raid, item level 65)\")")
L.append("\t\t\t\tor name == \"Crafted\" and (\"Crafted \" .. spec.set .. \" (Artisan's Tier, item level 60)\") or name")
L.append("\t\t\tsections[#sections + 1] = { title = title, items = by[name] }")
L.append("\t\tend")
L.append("\tend")
L.append("\tD.raidBySpec[key] = { intro = INTRO, sections = sections }")
L.append("end")
open(OUT, "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")
json.dump(report, open(R("raid-report.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print("specs", len(out_specs), "items", len(used), "raid pool", len(RAID_IDS))

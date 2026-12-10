import html, json, re
from tooltip_text import lines as tip_lines

SLOTMAP = {"Head": "Head", "Neck": "Neck", "Shoulder": "Shoulders", "Back": "Back", "Chest": "Chest", "Robe": "Chest",
           "Wrist": "Wrist", "Hands": "Hands", "Waist": "Waist", "Legs": "Legs", "Feet": "Feet", "Finger": "Rings",
           "Trinket": "Trinkets", "One-Hand": "One-Hand", "Main Hand": "Main Hand", "Off Hand": "Off Hand",
           "Two-Hand": "Two-Hand", "Held In Off-hand": "Held", "Ranged": "Ranged", "Thrown": "Thrown", "Relic": "Relic"}

def parse(iid, data):
    tip = data.get("tooltip") or ""
    it = {"id": iid, "name": data.get("name"), "quality": data.get("quality"), "stats": {}, "raw": [], "classes": None,
          "slot": None, "type": "", "boss": None, "chance": None, "ilvl": None, "unique": "Unique" in tip}
    m = re.search(r'<table width="100%"><tr><td>([^<]+)</td><th>(.*?)</th>', tip, re.S)
    if m:
        it["slot"] = SLOTMAP.get(m.group(1).strip(), m.group(1).strip())
        it["type"] = re.sub(r"<[^>]+>|<!--.*?-->", "", m.group(2)).strip()
    else:
        for s in ["Finger", "Neck", "Trinket", "Back", "Relic", "Held In Off-hand", "Thrown"]:
            if re.search(r">" + re.escape(s) + r"<", tip) or re.search(r"(Unique-Equipped|picked up|equipped|Unique)" + re.escape(s) + r"\b", " ".join(tip_lines(tip))):
                it["slot"] = SLOTMAP[s]; break
    ls = tip_lines(tip)
    st = it["stats"]
    def add(k, v):
        st[k] = st.get(k, 0) + v
    hit_pct = crit_pct = False
    for l in ls:
        l2 = l
        mm = re.search(r"Item Level (\d+)", l2)
        if mm and it["ilvl"] is None:
            it["ilvl"] = int(mm.group(1))
        mm = re.search(r"Classes: (.+?)(Requires|$)", l2)
        if mm:
            it["classes"] = [c.strip().upper() for c in mm.group(1).split(",")]
        mm = re.match(r"Dropped by: (.+)", l2)
        if mm:
            it["boss"] = mm.group(1).strip()
        mm = re.match(r"Drop Chance: ([\d.]+)%", l2)
        if mm:
            it["chance"] = float(mm.group(1))
        for k, pat in [("sta", "Stamina"), ("int", "Intellect"), ("str", "Strength"), ("agi", "Agility"), ("spi", "Spirit")]:
            for v in re.findall(r"([+-]\d+) " + pat + r"\b", l2):
                if "Set :" in l2 or "Resistance" in l2 and pat not in l2:
                    continue
                add(k, int(v))
        mm = re.search(r"^(\d+) Armor", l2)
        if mm:
            add("armor", int(mm.group(1)))
        mm = re.search(r"\(([\d.]+) damage per second\)", l2)
        if mm:
            add("dps", float(mm.group(1)))
        if not l2.startswith("Equip:"):
            continue
        cond = re.search(r"while in|in (Snowy|Forest|Swamp|Wasteland|Haunted|Mountainous)|against|vs |to (Undead|Demons|Elementals|Beasts|Humanoids|Dragonkin|Giants)|when fighting|below \d+% Health|carrying", l2)
        mm = re.search(r"Increases healing done by up to (\d+) and damage done by up to (\d+)", l2)
        if mm and not cond:
            add("heal", int(mm.group(1))); add("sp", int(mm.group(2))); continue
        mm = re.search(r"Increases damage and healing done by magical spells and effects by up to (\d+)", l2) or \
             re.search(r"Increases damage and healing done by up to (\d+) for all magical", l2)
        if mm and not cond:
            add("sp", int(mm.group(1))); add("heal", int(mm.group(1))); continue
        mm = re.search(r"Increases healing done by (?:spells and effects )?by up to (\d+)", l2) or re.search(r"Increases healing done by up to (\d+)\.", l2)
        if mm and not cond:
            add("heal", int(mm.group(1))); continue
        mm = re.search(r"Increases damage done by (Shadow|Fire|Frost|Nature|Arcane|Holy) spells and effects by up to (\d+)", l2)
        if mm and not cond:
            add(mm.group(1).lower(), int(mm.group(2))); continue
        mm = re.search(r"Improves your chance to hit(?: with spells| with all spells and attacks)? by ([\d.]+)%", l2)
        if mm and "Off Hand" not in l2:
            add("hit", float(mm.group(1))); continue
        mm = re.search(r"Improves your chance to get a critical strike(?: with spells)? by ([\d.]+)%", l2)
        if mm and not re.search(r"below|against", l2):
            add("crit", float(mm.group(1))); continue
        mm = re.search(r"Critical Strike with Spells by ([\d.]+)%", l2)
        if mm:
            add("spellcrit", float(mm.group(1))); continue
        mm = re.search(r"Critical Strike with Melee and Ranged attacks by ([\d.]+)%", l2)
        if mm:
            add("physcrit", float(mm.group(1))); continue
        mm = re.search(r"Increases spell damage and healing by up to (\d+)", l2)
        if mm:
            add("sp", int(mm.group(1))); add("heal", int(mm.group(1))); continue
        mm = re.search(r"^Equip: \+(\d+) Attack Power\.", l2)
        if mm:
            add("ap", int(mm.group(1))); continue
        mm = re.search(r"Increased Defense \+(\d+)", l2)
        if mm:
            add("def", int(mm.group(1))); continue
        mm = re.search(r"chance to Dodge an attack by ([\d.]+)%", l2)
        if mm:
            add("dodge", float(mm.group(1))); continue
        mm = re.search(r"chance to Parry an attack by ([\d.]+)%", l2)
        if mm:
            add("parry", float(mm.group(1))); continue
        mm = re.search(r"chance to Block attacks with a shield by ([\d.]+)%", l2)
        if mm:
            add("block", float(mm.group(1)) * (1 if "doubled" not in l2 else 1)); continue
        mm = re.search(r"Reduces chance to be Dodged or Parried by ([\d.]+)%", l2)
        if mm:
            add("exp", float(mm.group(1))); continue
        mm = re.search(r"attack speed and casting speed by ([\d.]+)%", l2)
        if mm:
            add("haste", float(mm.group(1))); continue
        mm = re.search(r"Your spells pierce (\d+)", l2)
        if mm:
            add("pen", int(mm.group(1))); continue
        mm = re.search(r"Restores (\d+) mana per 5 sec", l2, re.I)
        if mm and not cond:
            add("mp5", int(mm.group(1))); continue
        mm = re.search(r"Increased (Swords|Axes|Maces|Daggers|Fist Weapons|Two-handed \w+) \+(\d+)", l2)
        if mm:
            add("wskill", int(mm.group(2))); continue
        it["raw"].append(l2)
    return it

def load_all(path):
    c = json.load(open(path, encoding="utf-8"))
    return {int(k): parse(int(k), v) for k, v in c.items() if "tooltip" in v}

local _, ns = ...
local D = {}
ns.Data = D

D.updated = "30 Nov 2026"

D.specs = {
	{ key = "AFF",    name = "Affliction",          short = "Affliction",  icon = "Interface\\Icons\\Spell_Shadow_DeathCoil" },
	{ key = "DEMO_S", name = "Demonology (Shadow)", short = "Demo Shadow", icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis" },
	{ key = "DEMO_F", name = "Demonology (Fire)",   short = "Demo Fire",   icon = "Interface\\Icons\\Spell_Fire_FelFlameRing" },
	{ key = "DESTRO", name = "Destruction",         short = "Destruction", icon = "Interface\\Icons\\Spell_Shadow_RainOfFire" },
}

-- Sources
local PIX      = "Pix Xizzix, Stranglethorn Vale"
local GANDLING = "Darkmaster Gandling - Scholomance"
local VALTH    = "Lord Valthalak - Upper Blackrock Spire"

-- name is a fallback until the client has cached the item
local I = {
	-- Head
	turban      = { id = 22267,  name = "Spellweaver's Turban",       src = "General Drakkisath - Upper Blackrock Spire", note = "+1% Hit" },
	feltHat     = { id = 18727,  name = "Crimson Felt Hat",           src = "Magistrate Barthilas - Stratholme" },
	mHatSW      = { id = 10250,  name = "Master's Hat",               src = "World drop / Auction House", note = "Get 'of Shadow Wrath'" },
	mHatMagic   = { id = 10250,  name = "Master's Hat",               src = "World drop / Auction House", note = "Get 'of Magic'" },
	-- Neck
	nacreous    = { id = 22403,  name = "Nacreous Shell Necklace",    src = "Cannon Master Willey - Stratholme", note = "+1% Hit" },
	darkAdvisor = { id = 18691,  name = "Dark Advisor's Pendant",     src = "Vectus - Scholomance", note = "Shadow only" },
	orbDMF      = { id = 19426,  name = "Orb of the Darkmoon",        src = "Darkmoon Faire - 1200 Prize Tickets", note = "Expensive" },
	mystaria    = { id = 12103,  name = "Star of Mystaria",           src = "Grand Crusader Dathrohan - Stratholme", note = "+1.3% Hit" },
	-- Shoulders
	timbermaw   = { id = 19050,  name = "Mantle of the Timbermaw",    src = "Tailoring 290 (Timbermaw Hold Revered) - BoE, Auction House", note = "+1% Crit" },
	argentSh    = { id = 19059,  name = "Argent Shoulders",           src = "Tailoring 290 (Argent Dawn Revered)" },
	burial      = { id = 18681,  name = "Burial Shawl",               src = "Several bosses - Scholomance" },
	feltShould  = { id = 14112,  name = "Felcloth Shoulders",         src = "Tailoring 265 - BoE, Auction House", note = "Shadow only" },
	mMantleSW   = { id = 10253,  name = "Master's Mantle",            src = "World drop / Auction House", note = "Get 'of Shadow Wrath'" },
	mMantleMag  = { id = 10253,  name = "Master's Mantle",            src = "World drop / Auction House", note = "Get 'of Magic'" },
	-- Back
	arcanoweave = { id = 272411, name = "Arcanoweave Cloak",          src = PIX .. " - 75 Tarnished Undermine Real", note = "+1% Hit" },
	archivist   = { id = 13386,  name = "Archivist Cape",             src = "Archivist Galford - Stratholme", note = "Get 'of Shadow Wrath'" },
	mCloak      = { id = 10249,  name = "Master's Cloak",             src = "World drop / Auction House", note = "Get 'of Magic'" },
	-- Chest
	robeVoid    = { id = 14153,  name = "Robe of the Void",           src = "Tailoring 295 - Bind on Pickup (pattern: " .. GANDLING .. ")" },
	darkSummons = { id = 280057, name = "Robes of Dark Summons",      src = "Impaan the Imprisoner - Blackmaw Hold", note = "+1.8% Hit" },
	winterNight = { id = 14136,  name = "Robe of Winter Night",       src = "Tailoring 245 - BoE, Auction House", note = "Shadow only" },
	-- Wrist
	sublime     = { id = 18497,  name = "Sublime Wristguards",        src = "Guard Mol'dar / Guard Slip'kik - Dire Maul North" },
	dryad       = { id = 19595,  name = "Dryad's Wrist Bindings",     src = "Warsong Outriders / Silverwing Sentinels - Exalted" },
	hcBracers   = { id = 10136,  name = "High Councillor's Bracers",  src = "World drop / Auction House", note = "Get 'of Shadow Wrath' or 'of Magic'" },
	-- Hands
	deathmistW  = { id = 22077,  name = "Deathmist Wraps",            src = "Quest 'Just Compensation' (Tier 0.5 chain)", note = "+1% Hit" },
	feltGloves  = { id = 18407,  name = "Felcloth Gloves",            src = "Tailoring 280 - BoE, Auction House", note = "Shadow only" },
	infernoGl   = { id = 18408,  name = "Inferno Gloves",             src = "Tailoring 280 - BoE, Auction House", note = "Fire only" },
	spellMast   = { id = 14146,  name = "Gloves of Spell Mastery",    src = "Tailoring 295 - BoE, Auction House", note = "+2% Crit" },
	handsPower  = { id = 13253,  name = "Hands of Power",             src = "Quartermaster Zigris - Lower Blackrock Spire" },
	-- Waist
	archmage    = { id = 18405,  name = "Belt of the Archmage",       src = "Tailoring 295 - BoE, Auction House", note = "+1% Crit" },
	banthok     = { id = 11662,  name = "Ban'thok Sash",              src = "Ok'thor the Breaker - Blackrock Depths", note = "+1% Hit" },
	magCord     = { id = 272393, name = "Magician's Cord",            src = PIX .. " - 100 Tarnished Undermine Real" },
	mBeltSW     = { id = 10255,  name = "Master's Belt",              src = "World drop / Auction House", note = "Get 'of Shadow Wrath'" },
	-- Legs
	torment     = { id = 22342,  name = "Leggings of Torment",        src = VALTH, note = "Shadow only" },
	skyshroud   = { id = 13170,  name = "Skyshroud Leggings",         src = "Highlord Omokk - Lower Blackrock Spire" },
	outrider    = { id = 22747,  name = "Outrider's Silk Leggings",   src = "Warsong Outriders - Exalted (Horde)" },
	sentinel    = { id = 22752,  name = "Sentinel's Silk Leggings",   src = "Silverwing Sentinels - Exalted (Alliance)" },
	hcPantsSW   = { id = 10141,  name = "High Councillor's Pants",    src = "World drop / Auction House (very rare)", note = "Get 'of Shadow Wrath'" },
	-- Feet
	kayser      = { id = 22231,  name = "Kayser's Boots of Precision",src = "War Master Voone - Lower Blackrock Spire", note = "+1% Hit" },
	omnicast    = { id = 11822,  name = "Omnicast Boots",             src = "Golem Lord Argelmach - Blackrock Depths" },
	mBootsSW    = { id = 10247,  name = "Master's Boots",             src = "World drop / Auction House", note = "Get 'of Shadow Wrath'" },
	mBootsMag   = { id = 10247,  name = "Master's Boots",             src = "World drop / Auction House", note = "Get 'of Magic'" },
	blackSand   = { id = 254113, name = "Black Sandals",              src = "Tailoring 235 - Bind on Pickup", note = "Shadow only" },
	-- Rings
	runeBand    = { id = 22339,  name = "Rune Band of Wizardry",      src = VALTH, note = "+1% Hit" },
	channeler   = { id = 272406, name = "Channeler's Ring",           src = PIX .. " - 75 Tarnished Undermine Real", note = "+1% Hit" },
	blessedBand = { id = 272407, name = "Blessed Band of Light",      src = PIX .. " - 75 Tarnished Undermine Real", note = "+1% Hit" },
	emperorSeal = { id = 11934,  name = "Emperor's Seal",             src = "Emperor Dagran Thaurissan - Blackrock Depths", note = "Get 'of Shadow Wrath'" },
	eyeOrg      = { id = 12545,  name = "Eye of Orgrimmar",           src = "Quest reward (Horde)" },
	songstone   = { id = 12543,  name = "Songstone of Ironforge",     src = "Quest reward (Alliance)" },
	-- Trinkets
	weakness    = { id = 272438, name = "Weakness Analyzer",          src = PIX .. " - 125 Tarnished Undermine Real" },
	eyeBeast    = { id = 13968,  name = "Eye of the Beast",           src = "Quest 'For The Horde!' / 'General Drakkisath's Demise'", note = "On-use Hit" },
	royalSeal   = { id = 18467,  name = "Royal Seal of Eldre'Thalas", src = "Quest 'Harnessing Shadows' - Dire Maul", note = "Extra vs Demons" },
	briarwood   = { id = 12930,  name = "Briarwood Reed",             src = "Jed Runewatcher - Upper Blackrock Spire" },
	draconic    = { id = 22268,  name = "Draconic Infused Emblem",    src = "General Drakkisath - Upper Blackrock Spire", note = "Use for Onyxia" },
	-- Weapons
	sageblade   = { id = 22383,  name = "Sageblade",                  src = "Blacksmithing 300 - BoE, Auction House", note = "+1% Hit" },
	witchblade  = { id = 13964,  name = "Witchblade",                 src = GANDLING },
	newMoon     = { id = 18372,  name = "Blade of the New Moon",      src = "Immol'thar - Dire Maul West", note = "Shadow only" },
	sorrow      = { id = 280082, name = "Staff of Sorrow",            src = "Mopes (rare) - Blackmaw Hold", note = "2H, +1.5% Hit" },
	headmaster  = { id = 13937,  name = "Headmaster's Charge",        src = GANDLING .. " (very low drop rate)", note = "2H" },
	ogreMagi    = { id = 18534,  name = "Rod of the Ogre Magi",       src = "Gordok Tribute chest - Dire Maul", note = "2H" },
	valthStaff  = { id = 22335,  name = "Lord Valthalak's Staff of Command", src = VALTH, note = "2H, +1% Hit" },
	-- Off hand
	shadowForce = { id = 19309,  name = "Tome of Shadow Force",       src = "Alterac Valley - Exalted", note = "Shadow only" },
	fieryArcana = { id = 19311,  name = "Tome of Fiery Arcana",       src = "Alterac Valley - Exalted", note = "Fire only" },
	therazane   = { id = 19315,  name = "Therazane's Touch",          src = "Alterac Valley - Exalted" },
	obsidian    = { id = 18316,  name = "Obsidian Bauble",            src = "Pusillin - Dire Maul East" },
	aquementas  = { id = 11904,  name = "Spirit of Aquementas",       src = "Quest 'It's Dangerous to Go Alone' - Un'Goro Crater" },
	tomeLost    = { id = 22253,  name = "Tome of the Lost",           src = "General Drakkisath - Upper Blackrock Spire" },
	-- Wand
	bonecreeper = { id = 13938,  name = "Bonecreeper Stylus",         src = GANDLING },
	skul        = { id = 13396,  name = "Skul's Ghastly Touch",       src = "Skul (rare) - Stratholme", note = "Shadow only" },
}

local function Slot(entry, slot) entry.slot = slot; return entry end

local function E(key, tag)
	local s = I[key]
	assert(s, "WarlockBiS: unknown item " .. tostring(key))
	return { id = s.id, name = s.name, src = s.src, note = s.note, tag = tag }
end

-- inv = inventory slot ids used to show what you wear now
local function S(slot, inv, items, hint)
	return { slot = slot, inv = inv, items = items, hint = hint }
end

local OH_HINT = "Only with a one-hand weapon."

D.preraid = {}

D.preraid.AFF = {
	S("Head",      {1},      { E("turban","BiS"), E("mHatSW","Alt"), E("feltHat","Alt") }),
	S("Neck",      {2},      { E("darkAdvisor","BiS"), E("orbDMF","Alt"), E("nacreous","Alt") }),
	S("Shoulders", {3},      { E("timbermaw","BiS"), E("feltShould","Realistic"), E("burial","Alt") }),
	S("Back",      {15},     { E("arcanoweave","BiS"), E("archivist","Alt") }),
	S("Chest",     {5},      { E("robeVoid","BiS"), E("winterNight","Realistic") }),
	S("Wrist",     {9},      { E("dryad","BiS"), E("sublime","Realistic"), E("hcBracers","Alt") }),
	S("Hands",     {10},     { E("feltGloves","BiS"), E("spellMast","Alt") }),
	S("Waist",     {6},      { E("archmage","BiS"), E("magCord","Realistic"), E("mBeltSW","Alt") }),
	S("Legs",      {7},      { E("torment","BiS"), E("hcPantsSW","Alt") }),
	S("Feet",      {8},      { E("mBootsSW","BiS"), E("omnicast","Realistic"), E("blackSand","Alt") }),
	S("Rings",     {11, 12}, { E("emperorSeal","BiS"), E("runeBand","BiS"), E("eyeOrg","Realistic"), E("songstone","Realistic"), E("channeler","Alt") }),
	S("Trinkets",  {13, 14}, { E("weakness","BiS"), E("royalSeal","BiS"), E("eyeBeast","Alt"), E("briarwood","Alt") }),
	S("Main Hand", {16},     { E("sageblade","BiS"), E("ogreMagi","Realistic"), E("newMoon","Realistic") }),
	S("Off Hand",  {17},     { E("shadowForce","BiS"), E("obsidian","Realistic"), E("aquementas","Alt") }, OH_HINT),
	S("Wand",      {18},     { E("skul","BiS"), E("bonecreeper","Alt") }),
}

D.preraid.DEMO_S = {
	S("Head",      {1},      { E("turban","BiS"), E("mHatSW","Alt"), E("feltHat","Alt") }),
	S("Neck",      {2},      { E("nacreous","BiS"), E("darkAdvisor","Alt"), E("mystaria","Alt") }),
	S("Shoulders", {3},      { E("timbermaw","BiS"), E("burial","Realistic"), E("feltShould","Alt") }),
	S("Back",      {15},     { E("arcanoweave","BiS"), E("archivist","Alt") }),
	S("Chest",     {5},      { E("robeVoid","BiS"), E("darkSummons","Realistic"), E("winterNight","Alt") }),
	S("Wrist",     {9},      { E("dryad","BiS"), E("sublime","Realistic"), E("hcBracers","Alt") }),
	S("Hands",     {10},     { E("deathmistW","BiS"), E("feltGloves","Realistic"), E("spellMast","Alt") }),
	S("Waist",     {6},      { E("archmage","BiS"), E("banthok","Realistic"), E("magCord","Alt") }),
	S("Legs",      {7},      { E("torment","BiS"), E("outrider","Alt"), E("sentinel","Alt") }),
	S("Feet",      {8},      { E("kayser","BiS"), E("omnicast","Alt"), E("mBootsSW","Alt") }),
	S("Rings",     {11, 12}, { E("runeBand","BiS"), E("channeler","BiS"), E("blessedBand","Alt") }),
	S("Trinkets",  {13, 14}, { E("weakness","BiS"), E("eyeBeast","BiS"), E("royalSeal","Alt"), E("briarwood","Alt") }),
	S("Main Hand", {16},     { E("sageblade","BiS"), E("sorrow","Realistic"), E("witchblade","Realistic"), E("headmaster","Alt") }),
	S("Off Hand",  {17},     { E("shadowForce","BiS"), E("obsidian","Realistic"), E("aquementas","Alt") }, OH_HINT),
	S("Wand",      {18},     { E("bonecreeper","BiS"), E("skul","Alt") }),
}

D.preraid.DEMO_F = {
	S("Head",      {1},      { E("turban","BiS"), E("mHatMagic","Alt"), E("feltHat","Alt") }),
	S("Neck",      {2},      { E("nacreous","BiS"), E("orbDMF","Alt"), E("mystaria","Alt") }),
	S("Shoulders", {3},      { E("timbermaw","BiS"), E("burial","Realistic"), E("mMantleMag","Alt") }),
	S("Back",      {15},     { E("arcanoweave","BiS"), E("mCloak","Alt") }),
	S("Chest",     {5},      { E("robeVoid","BiS"), E("darkSummons","Realistic") }),
	S("Wrist",     {9},      { E("dryad","BiS"), E("sublime","Realistic"), E("hcBracers","Alt") }),
	S("Hands",     {10},     { E("deathmistW","BiS"), E("infernoGl","Realistic"), E("spellMast","Alt") }),
	S("Waist",     {6},      { E("archmage","BiS"), E("banthok","Realistic"), E("magCord","Alt") }),
	S("Legs",      {7},      { E("skyshroud","BiS"), E("outrider","Alt"), E("sentinel","Alt") }),
	S("Feet",      {8},      { E("omnicast","BiS"), E("mBootsMag","Alt") }),
	S("Rings",     {11, 12}, { E("runeBand","BiS"), E("channeler","BiS"), E("blessedBand","Alt") }),
	S("Trinkets",  {13, 14}, { E("weakness","BiS"), E("royalSeal","BiS"), E("briarwood","Alt") }),
	S("Main Hand", {16},     { E("sageblade","BiS"), E("headmaster","Alt"), E("sorrow","Realistic"), E("witchblade","Realistic") }),
	S("Off Hand",  {17},     { E("fieryArcana","BiS"), E("obsidian","Realistic"), E("aquementas","Alt") }, OH_HINT),
	S("Wand",      {18},     { E("bonecreeper","BiS") }),
}

D.preraid.DESTRO = {
	S("Head",      {1},      { E("turban","BiS"), E("mHatMagic","Alt"), E("feltHat","Alt") }),
	S("Neck",      {2},      { E("orbDMF","BiS"), E("nacreous","Realistic") }),
	S("Shoulders", {3},      { E("timbermaw","BiS"), E("burial","Realistic"), E("argentSh","Alt"), E("mMantleMag","Alt") }),
	S("Back",      {15},     { E("arcanoweave","BiS"), E("mCloak","Alt") }),
	S("Chest",     {5},      { E("robeVoid","BiS"), E("darkSummons","Realistic") }),
	S("Wrist",     {9},      { E("dryad","BiS"), E("sublime","Realistic"), E("hcBracers","Alt") }),
	S("Hands",     {10},     { E("spellMast","BiS"), E("deathmistW","Alt"), E("handsPower","Realistic") }),
	S("Waist",     {6},      { E("archmage","BiS"), E("magCord","Realistic") }),
	S("Legs",      {7},      { E("outrider","BiS"), E("sentinel","BiS"), E("skyshroud","Realistic") }),
	S("Feet",      {8},      { E("omnicast","BiS"), E("mBootsMag","Alt") }),
	S("Rings",     {11, 12}, { E("runeBand","BiS"), E("channeler","BiS"), E("eyeOrg","Alt"), E("songstone","Alt") }),
	S("Trinkets",  {13, 14}, { E("weakness","BiS"), E("royalSeal","BiS"), E("draconic","Alt") }),
	S("Main Hand", {16},     { E("sageblade","BiS"), E("sorrow","Realistic"), E("witchblade","Realistic"), E("headmaster","Alt") }),
	S("Off Hand",  {17},     { E("fieryArcana","BiS"), E("therazane","Alt"), E("obsidian","Realistic") }, OH_HINT),
	S("Wand",      {18},     { E("bonecreeper","BiS") }),
}

-- Raid (Hyjal Summit, Barrow Deeps, Onyxia's Lair open 9 Dec 2026). Same for every spec.
D.raid = {
	intro = "Raids open 9 Dec 2026: Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40). Loot tables are hidden until then, and item stats stay hidden until an item drops on your realm.",
	sections = {
		{
			title = "Tier 1: Demonheart Raiment (raid, item level 65)",
			text = "Which boss drops which piece is not known yet. Set: (2) +1% Hit, (3) Banish 1.5 sec faster, (4) up to +21 spell damage vs Demons, (5) Life Tap gives 20% more mana.",
			items = {
				{ slot = "Head", id = 280887, name = "Demonheart Skullcap",  src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
				{ slot = "Shoulders", id = 280882, name = "Demonheart Spaulders", src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
				{ slot = "Chest", id = 280883, name = "Demonheart Robes",     src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
				{ slot = "Hands", id = 280888, name = "Demonheart Gloves",    src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
				{ slot = "Legs", id = 280886, name = "Demonheart Leggings",  src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
				{ slot = "Feet", id = 280889, name = "Demonheart Boots",     src = "Raid drop (Hyjal Summit / Barrow Deeps)", tag = "Tier" },
			},
		},
		{
			title = "Crafted Demonheart (Tailoring 300, item level 61, BoE)",
			text = "Needs Malleable Essence of Nature (disenchanted raid loot) and Guardians of Hyjal reputation. Unique-Equipped: 1 crafted piece, 2 with the Rousing Seed Pod (Revered).",
			items = {
				{ slot = "Shoulders", id = 273942, name = "Demonheart Spaulders", src = "Tailoring 300 - Guardians of Hyjal", tag = "Crafted" },
				{ slot = "Hands", id = 273941, name = "Demonheart Gloves",    src = "Tailoring 300 - Guardians of Hyjal", tag = "Crafted" },
				{ slot = "Legs", id = 273940, name = "Demonheart Leggings",  src = "Tailoring 300 - Guardians of Hyjal (Friendly)", tag = "Crafted" },
				{ slot = "Feet", id = 273943, name = "Demonheart Boots",     src = "Tailoring 300 - Guardians of Hyjal", tag = "Crafted" },
			},
		},
		{
			title = "Onyxia's Lair",
			text = "Blizzard has not revealed Onyxia's caster loot for Forever. Wear the trinket below for the fight: its effect is doubled against dragonkin.",
			items = {
				Slot(E("draconic", "Onyxia"), "Trinkets"),
			},
		},
	},
}

-- Stats
D.stats = {
	AFF = {
		priority = { "Hit (to 17%)", "Spell Power / Shadow Damage", "Critical Strike", "Haste", "Intellect" },
		lines = {
			"Hit cap is 17% against level 63 raid bosses. Suppression 5/5 gives 5%, so you need 12% from gear.",
			"Hit above the cap is worth nothing.",
			"Shadow Damage counts fully for every Affliction spell.",
			"Haste speeds up drains and casts, but DoTs do not tick faster.",
			"Spirit adds mana to Life Tap. Spell Power does not.",
		},
	},
	DEMO_S = {
		priority = { "Spell Penetration", "Hit (to 17%)", "Spell Power", "Haste", "Shadow Damage", "Critical Strike" },
		weights = {
			{ "Hit (per 1%)", "11.59" }, { "Critical Strike (per 1%)", "9.72" }, { "Haste (per 1%)", "7.91" },
			{ "Spell Penetration", "1.30" }, { "Spell Power", "1.00" }, { "Shadow Damage", "0.76" },
			{ "Intellect", "0.34" }, { "Mana per 5 sec", "0.31" },
		},
		lines = {
			"Hit cap is 17% against level 63 raid bosses. The build has 0-1% from talents, so nearly all Hit comes from gear.",
			"Your demon gets 8/17 of your spell Hit as melee Hit.",
			"Shadow Damage is worth about 3/4 of plain Spell Power (it does nothing for Fire spells).",
			"Spell Penetration also works on targets with no resistance.",
			"Sacrifice the Imp, keep the Sayaad out, Shadow Bolt as filler.",
		},
	},
	DEMO_F = {
		priority = { "Spell Penetration", "Hit (to 17%)", "Spell Power", "Fire Damage", "Critical Strike", "Haste" },
		weights = {
			{ "Hit (per 1%)", "10.82" }, { "Critical Strike (per 1%)", "8.06" }, { "Haste (per 1%)", "5.55" },
			{ "Spell Penetration", "1.40" }, { "Spell Power", "1.00" }, { "Fire Damage", "0.75" },
			{ "Intellect", "0.33" }, { "Mana per 5 sec", "0.34" },
		},
		lines = {
			"Hit cap is 17% against level 63 raid bosses. The build has 0-1% from talents, so nearly all Hit comes from gear.",
			"Fire Damage is worth about 3/4 of plain Spell Power.",
			"Imp out, Searing Pain as filler.",
		},
	},
	DESTRO = {
		priority = { "Hit (to 17%)", "Spell Power / Fire Damage", "Critical Strike", "Haste", "Intellect" },
		lines = {
			"Hit cap is 17% against level 63 raid bosses. Suppression gives up to 5%.",
			"With Ruin, your crits deal 200% damage, so Crit is worth more than for the other specs.",
			"Fire and Shadow both matter (Shadow and Flame), so plain Spell Power beats school-only gear.",
		},
	},
}

-- Enchants. kind: "spell" (spell id), "item" (item id) or "text"
local ARCANUM   = { kind = "item",  id = 18330,   name = "Arcanum of Focus" }
local NECK_SP   = { kind = "spell", id = 1249057, name = "Enchant Necklace - Spell Power", value = "+6 Spell Power" }
local ARMOR_KIT = { kind = "item",  id = 252487,  name = "Mystic Rugged Armor Kit", src = "Leatherworking", value = "Spell Power and Armor" }
local CHEST_INT = { kind = "spell", id = 20028,   name = "Enchant Chest - Major Intellect", value = "+10 Intellect" }
local WRIST_SP  = { kind = "spell", id = 1220624, name = "Enchant Bracer - Greater Spellpower", value = "+16 Spell Power" }
local GLOVE_HST = { kind = "spell", id = 13948,   name = "Enchant Gloves - Minor Haste" }
local GLOVE_SHD = { kind = "text",  name = "Enchant Gloves - Shadow Power", value = "up to +20 Shadow damage" }
local GLOVE_FIR = { kind = "text",  name = "Enchant Gloves - Fire Power", value = "up to +20 Fire damage" }
local BOOT_SPD  = { kind = "spell", id = 1328948, name = "Enchant Boots - Speed" }
local WEP_REV   = { kind = "spell", id = 1248805, name = "Enchant Weapon - Revelation", value = "Crit boost on your next spell" }
local WEP_SP    = { kind = "text",  name = "Enchant Weapon - Spell Power", value = "up to +30 spell damage" }
local TWOH_SB   = { kind = "spell", id = 1219580, name = "Enchant 2H Weapon - Spellblasting", value = "+65 Spell Power" }
local TWOH_MSP  = { kind = "spell", id = 1248607, name = "Enchant 2H Weapon - Mighty Spell Power", value = "up to +55 damage and healing" }
local OH_WIS    = { kind = "text",  name = "Enchant Off-Hand - Wisdom", value = "+6 Intellect, +5 Spirit" }
local BACK_RES  = { kind = "text",  name = "Enchant Cloak - Greater Resistance", value = "+5 all resistances (no Spell Power enchant exists)" }

local function enchants(gloves, gloveAlt)
	return {
		{ slot = "Head",            best = ARCANUM },
		{ slot = "Neck",            best = NECK_SP },
		{ slot = "Back",            best = BACK_RES },
		{ slot = "Chest",           best = ARMOR_KIT, alt = CHEST_INT },
		{ slot = "Wrist",           best = WRIST_SP },
		{ slot = "Hands",           best = gloves, alt = gloveAlt },
		{ slot = "Legs",            best = ARCANUM, alt = ARMOR_KIT },
		{ slot = "Feet",            best = BOOT_SPD, alt = ARMOR_KIT },
		{ slot = "One-hand weapon", best = WEP_REV, alt = WEP_SP },
		{ slot = "Two-hand weapon", best = TWOH_SB, alt = TWOH_MSP },
		{ slot = "Off Hand",        best = OH_WIS },
	}
end

D.enchants = {
	AFF    = enchants(ARMOR_KIT, GLOVE_SHD),
	DEMO_S = enchants(GLOVE_HST, GLOVE_SHD),
	DEMO_F = enchants(GLOVE_HST, GLOVE_FIR),
	DESTRO = enchants(GLOVE_HST, ARMOR_KIT),
}
D.enchantNote = "Shoulders: no caster enchant is known in Forever yet."

-- Consumables
local FLASK   = { kind = "item", id = 13512, name = "Flask of Supreme Power",  value = "+150 spell damage, lasts through death" }
local GAE     = { kind = "item", id = 13454, name = "Greater Arcane Elixir",   value = "+35 spell damage" }
local SHADOWE = { kind = "item", id = 9264,  name = "Elixir of Shadow Power",  value = "+40 Shadow damage" }
local BWO     = { kind = "item", id = 20749, name = "Brilliant Wizard Oil",    value = "+36 spell power, +1% crit" }
local SPELLST = { kind = "text", name = "Spellstone (your own)",               value = "Weapon: Shadow damage and Haste" }
local FIREST  = { kind = "text", name = "Firestone (your own)",                value = "Weapon: Fire damage and Crit" }
local SPBLAST = { kind = "text", name = "Major Spellblasting Potion",           value = "+47 spell damage for 30 sec" }
local MANAPOT = { kind = "item", id = 13444, name = "Major Mana Potion",       value = "1350-2250 mana" }
local SALMON  = { kind = "text", name = "Baked Salmon",                        value = "+28 spell damage (food)" }
local NIGHTF  = { kind = "item", id = 13931, name = "Nightfin Soup",           value = "+22 spell damage (food)" }
local MAGEB   = { kind = "text", name = "Greater Mageblood Elixir",            value = "20 mana per 5 sec" }

D.consumables = {
	AFF    = { FLASK, GAE, SHADOWE, BWO, SPELLST, SPBLAST, MANAPOT, SALMON, NIGHTF, MAGEB },
	DEMO_S = { FLASK, GAE, SHADOWE, BWO, SPELLST, SPBLAST, MANAPOT, SALMON, NIGHTF, MAGEB },
	DEMO_F = { FLASK, GAE, BWO, FIREST, SPBLAST, MANAPOT, SALMON, NIGHTF, MAGEB },
	DESTRO = { FLASK, GAE, SHADOWE, BWO, FIREST, SPBLAST, MANAPOT, SALMON, NIGHTF, MAGEB },
}
D.consumableNote = "Elixirs and food are lost on death; flasks are not. Potions share one cooldown."

D.places = {
	["Stratholme"] = { inside = true, pts = {
		{ map = 1423, zone = "Eastern Plaguelands", x = 26.52, y = 10.36, label = "Main gate (Live side)" },
		{ map = 1423, zone = "Eastern Plaguelands", x = 41.45, y = 17.74, label = "Service entrance (Undead side)" },
	} },
	["Scholomance"] = { inside = true, pts = {
		{ map = 1422, zone = "Western Plaguelands", x = 69.7, y = 73.2, label = "Caer Darrow" },
	} },
	["Blackrock Spire"] = { inside = true, pts = {
		{ map = 1428, zone = "Burning Steppes", x = 29.4, y = 38.3, label = "Blackrock Mountain" },
		{ map = 1427, zone = "Searing Gorge", x = 34.8, y = 85.3, label = "Blackrock Mountain" },
	} },
	["Blackrock Depths"] = { inside = true, pts = {
		{ map = 1428, zone = "Burning Steppes", x = 29.4, y = 38.3, label = "Blackrock Mountain" },
		{ map = 1427, zone = "Searing Gorge", x = 34.8, y = 85.3, label = "Blackrock Mountain" },
	} },
	["Dire Maul"] = { inside = true, pts = {
		{ map = 1444, zone = "Feralas", x = 59.2, y = 45.1, label = "Dire Maul" },
	} },
	["Blackmaw Hold"] = { inside = true, pts = {
		{ map = 1447, zone = "Azshara", x = 38.6, y = 33.4, label = "Tunnel entrance" },
	} },
	["Booty Bay"] = { inside = false, pts = {
		{ map = 1434, zone = "Stranglethorn Vale", x = 28.4, y = 75.8, label = "Booty Bay" },
	} },
	["Temple of Atal'Hakkar"] = { inside = true, pts = {
		{ map = 1435, zone = "Swamp of Sorrows", x = 69.9, y = 53.5, label = "Sunken Temple" },
	} },
	["Onyxia's Lair"] = { inside = true, pts = {
		{ map = 1445, zone = "Dustwallow Marsh", x = 52.6, y = 76.8, label = "Onyxia's Lair" },
	} },
}

D.placeAlias = {
	["Upper Blackrock Spire"] = "Blackrock Spire",
	["Lower Blackrock Spire"] = "Blackrock Spire",
	["Dire Maul North"] = "Dire Maul",
	["Dire Maul East"] = "Dire Maul",
	["Dire Maul West"] = "Dire Maul",
	["Stranglethorn Vale"] = "Booty Bay",
}

-- QuestieDB area id to uiMapID
D.areaToMap = {
	[8] = 1435, [15] = 1445, [16] = 1447, [28] = 1422, [33] = 1434, [46] = 1428, [51] = 1427,
	[139] = 1423, [357] = 1444, [440] = 1446, [490] = 1449, [618] = 1452,
}

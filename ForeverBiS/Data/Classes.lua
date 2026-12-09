local _, ns = ...
local D = ns.Data

local PIX = "Pix Xizzix, Stranglethorn Vale"
local T05 = " (Tier 0.5 quest)"

local SLOT_INV = {
	Head = { 1 }, Neck = { 2 }, Shoulders = { 3 }, Back = { 15 }, Chest = { 5 }, Wrist = { 9 },
	Hands = { 10 }, Waist = { 6 }, Legs = { 7 }, Feet = { 8 }, Rings = { 11, 12 }, Trinkets = { 13, 14 },
	["Main Hand"] = { 16 }, ["Off Hand"] = { 17 }, Ranged = { 18 },
}
local SLOT_ORDER = { "Head", "Neck", "Shoulders", "Back", "Chest", "Wrist", "Hands", "Waist", "Legs", "Feet",
	"Rings", "Trinkets", "Main Hand", "Off Hand", "Ranged" }
D.SLOT_INV = SLOT_INV

-- e = { slot, id, name, source, tag, note, faction }
local function Gear(list)
	local by = {}
	for _, e in ipairs(list) do
		local slot = e[1]
		by[slot] = by[slot] or {}
		local tag = e[5]
		if not tag then tag = (#by[slot] == 0 or ((slot == "Rings" or slot == "Trinkets") and #by[slot] == 1)) and "BiS" or "Alt" end
		table.insert(by[slot], { id = e[2], name = e[3], src = e[4], tag = tag, note = e[6], faction = e[7] })
	end
	local out = {}
	for _, slot in ipairs(SLOT_ORDER) do
		if by[slot] then
			out[#out + 1] = { slot = slot, inv = SLOT_INV[slot], items = by[slot],
				hint = slot == "Off Hand" and "Only with a one-hand weapon." or nil }
		end
	end
	return out
end

local function Copy(list, changes)
	local out = {}
	for _, e in ipairs(list) do out[#out + 1] = e end
	for _, c in ipairs(changes or {}) do
		for i = #out, 1, -1 do
			if out[i][1] == c[1] and (not c.keep) then table.remove(out, i) end
		end
	end
	for _, c in ipairs(changes or {}) do out[#out + 1] = c end
	return out
end

-- Enchant helpers
local function S(id, name, value) return { kind = "spell", id = id, name = name, value = value } end
local function I(id, name, value) return { kind = "item", id = id, name = name, value = value } end
local function T(name, value) return { kind = "text", name = name, value = value } end
local function En(list) local o = {} for _, e in ipairs(list) do o[#o + 1] = { slot = e[1], best = e[2], alt = e[3] } end return o end

local ARCANUM_FOCUS = I(18330, "Arcanum of Focus")
local VORACITY_STR  = I(11647, "Lesser Arcanum of Voracity", "Strength")
local VORACITY_SPI  = I(11649, "Lesser Arcanum of Voracity", "Spirit")
local KIT           = I(252487, "Mystic Rugged Armor Kit", "Spell Power and Armor")
local NECK_SP       = S(1249057, "Enchant Necklace - Spell Power")
local NECK_HEAL     = S(1249058, "Enchant Necklace - Healing Power")
local NECK_AGI      = S(1249059, "Enchant Necklace - Agility")
local WRIST_SP      = S(1220624, "Enchant Bracer - Greater Spellpower")
local WRIST_HEAL    = S(23802, "Enchant Bracer - Healing Power")
local WRIST_AGI     = S(1248599, "Enchant Bracer - Superior Agility")
local CHEST_SINT    = S(13917, "Enchant Chest - Superior Intellect")
local CHEST_MINT    = S(20028, "Enchant Chest - Major Intellect")
local CHEST_STATS   = S(20025, "Enchant Chest - Greater Stats")
local GLOVE_HASTE   = S(13948, "Enchant Gloves - Minor Haste")
local GLOVE_AGI     = S(20012, "Enchant Gloves - Greater Agility")
local BACK_AGI      = S(1219587, "Enchant Cloak - Agility")
local BACK_RES      = S(20014, "Enchant Cloak - Greater Resistance")
local BOOT_SPEED    = S(1328948, "Enchant Boots - Speed")
local WEP_REV       = S(1248805, "Enchant Weapon - Revelation")
local WEP_INSIGHT   = S(1248757, "Enchant Weapon - Insight")
local WEP_CRUSADER  = S(20034, "Enchant Weapon - Crusader")
local TWOH_SB       = S(1219580, "Enchant 2H Weapon - Spellblasting")
local TWOH_MSP      = S(1248607, "Enchant 2H Weapon - Mighty Spell Power")
local OH_WISDOM     = S(1219579, "Enchant Off-Hand - Wisdom")
local OH_SPIRIT     = S(1219578, "Enchant Off-Hand - Excellent Spirit")

local PHYS_ENCH = En({
	{ "Head", VORACITY_STR }, { "Neck", NECK_AGI }, { "Back", BACK_AGI }, { "Chest", CHEST_STATS },
	{ "Wrist", WRIST_AGI }, { "Hands", GLOVE_AGI }, { "Legs", VORACITY_STR }, { "Feet", BOOT_SPEED },
	{ "One-hand weapon", WEP_CRUSADER },
})

-- Consumables by role
local C = {
	caster = {
		I(13512, "Flask of Supreme Power", "+150 spell damage, lasts through death"),
		I(13454, "Greater Arcane Elixir", "+35 spell damage"),
		I(20749, "Brilliant Wizard Oil", "+36 spell power, +1% crit"),
		T("Major Spellblasting Potion", "+47 spell damage for 30 sec"),
		I(13444, "Major Mana Potion", "1350-2250 mana"),
		T("Baked Salmon", "+28 spell damage (food)"),
		I(13931, "Nightfin Soup", "+22 spell damage (food)"),
	},
	healer = {
		I(13511, "Flask of Distilled Wisdom", "+2000 maximum mana"),
		T("Greater Cleric's Elixir", "up to +40 healing"),
		T("Greater Mageblood Elixir", "20 mana per 5 sec"),
		I(20748, "Brilliant Mana Oil", "15 mana per 5 sec, up to +30 healing"),
		T("Major Mender's Potion", "+88 spell healing for 30 sec"),
		I(13444, "Major Mana Potion", "1350-2250 mana"),
		I(249870, "Sage's Tea", "+44 healing power (food)"),
		T("Sunny Tea", "+33 healing power (food)"),
	},
	physical = {
		T("Flask of Natural Aggression", "+4% crit, 60 Stamina (Hyjal / Barrow Deeps only)"),
		I(13452, "Elixir of the Mongoose", "+25 Agility, +2% crit"),
		T("Elixir of the Grizzly", "+25 Strength, +2% crit"),
		T("Major Frenzy Potion", "+80 Attack Power for 30 sec"),
		I(18262, "Elemental Sharpening Stone", "+2% crit"),
		I(12404, "Dense Sharpening Stone", "+8 weapon damage (sharp)"),
		I(12643, "Dense Weightstone", "+8 weapon damage (blunt)"),
		T("Mightfish Steak", "+40 Attack Power (food)"),
		I(13928, "Grilled Squid", "+1% crit (food)"),
		I(13446, "Major Healing Potion", "1050-1750 health"),
	},
	hunter = {
		T("Flask of Natural Accuracy", "+5% hit, 60 Stamina (Hyjal / Barrow Deeps only)"),
		I(13452, "Elixir of the Mongoose", "+25 Agility, +2% crit"),
		T("Elixir of Cunning", "+25 Agility and Intellect"),
		T("Major Frenzy Potion", "+80 Attack Power for 30 sec"),
		T("Biznick's 247x128 Accurascope", "+3% hit (scope)"),
		T("Swiftstrike Steak", "+20 Agility (food)"),
		I(13928, "Grilled Squid", "+1% crit (food)"),
		I(13444, "Major Mana Potion", "1350-2250 mana"),
	},
	tank = {
		I(13510, "Flask of the Titans", "+1200 maximum health"),
		T("Elixir of the Phalanx", "+400 health, +500 armor"),
		I(13453, "Elixir of Brute Force", "+18 Strength and Stamina"),
		I(13455, "Greater Stoneshield Potion", "+2000 armor for 2 min"),
		I(13442, "Mighty Rage Potion", "+45-75 rage, +60 Strength"),
		I(3387, "Limited Invulnerability Potion", "Immune to physical attacks for 6 sec"),
		T("Savory Turtle Stew", "+20 Stamina (food)"),
		I(13446, "Major Healing Potion", "1050-1750 health"),
	},
}
local CONS_NOTE = "Elixirs and food are lost on death; flasks are not. Potions share one cooldown."

-- Raid info per class
local RAID_INTRO = "Raids open 9 Dec 2026: Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40). Loot is hidden until then, and item stats stay hidden until an item drops on your realm."
-- Tier 1 sets: the six raid pieces of each (item level 65). Which boss drops which piece is learned from the first
-- kills. The set bonuses are left to the item tooltip: Blizzard changed them in early December and may again.
local TIER = {
	GLORY_DPS = { "Battlegear of Glory", { { "Head", 280904, "Helm of Glory" }, { "Shoulders", 280903, "Shoulders of Glory" }, { "Chest", 280902, "Breastplate of Glory" }, { "Hands", 280899, "Gauntlets of Glory" }, { "Legs", 280901, "Legplates of Glory" }, { "Feet", 280900, "Greaves of Glory" } } },
	GLORY_TANK = { "Battleplate of Glory", { { "Head", 280910, "Greathelm of Glory" }, { "Shoulders", 280909, "Pauldrons of Glory" }, { "Chest", 280908, "Chestguard of Glory" }, { "Hands", 280905, "Handguards of Glory" }, { "Legs", 280907, "Legguards of Glory" }, { "Feet", 280906, "Sabatons of Glory" } } },
	DEMONHEART = { "Demonheart Raiment", { { "Head", 280887, "Demonheart Skullcap" }, { "Shoulders", 280882, "Demonheart Spaulders" }, { "Chest", 280883, "Demonheart Robes" }, { "Hands", 280888, "Demonheart Gloves" }, { "Legs", 280886, "Demonheart Leggings" }, { "Feet", 280889, "Demonheart Boots" } } },
	GRIMSTITCH = { "Grimstitch Armor", { { "Head", 280877, "Grimstitch Mask" }, { "Shoulders", 280876, "Grimstitch Spaulders" }, { "Chest", 280879, "Grimstitch Chestpiece" }, { "Hands", 280875, "Grimstitch Gloves" }, { "Legs", 280872, "Grimstitch Pants" }, { "Feet", 280878, "Grimstitch Boots" } } },
	JUSTICE_HOLY = { "Justice Armor", { { "Head", 280936, "Justice Headpiece" }, { "Shoulders", 280935, "Justice Epaulets" }, { "Chest", 280934, "Justice Tunic" }, { "Hands", 280931, "Justice Gloves" }, { "Legs", 280933, "Justice Legplates" }, { "Feet", 280932, "Justice Treads" } } },
	JUSTICE_RET = { "Justice Battlegear", { { "Head", 280930, "Justice Crown" }, { "Shoulders", 280929, "Justice Spaulders" }, { "Chest", 280928, "Justice Breastplate" }, { "Hands", 280925, "Justice Gauntlets" }, { "Legs", 280927, "Justice Leggings" }, { "Feet", 280926, "Justice Greaves" } } },
	JUSTICE_PROT = { "Justice Battleplate", { { "Head", 280937, "Justice Greathelm" }, { "Shoulders", 280942, "Justice Pauldrons" }, { "Chest", 280941, "Justice Chestguard" }, { "Hands", 280938, "Justice Handguards" }, { "Legs", 280940, "Justice Legguards" }, { "Feet", 280939, "Justice Sabatons" } } },
	MANAFLARE = { "Manaflare Regalia", { { "Head", 280455, "Manaflare Crown" }, { "Shoulders", 280454, "Manaflare Mantle" }, { "Chest", 280450, "Manaflare Robes" }, { "Hands", 280451, "Manaflare Gloves" }, { "Legs", 280453, "Manaflare Pants" }, { "Feet", 280452, "Manaflare Boots" } } },
	CONV_SHADOW = { "Raiments of Conviction", { { "Head", 280924, "Crown of Conviction" }, { "Shoulders", 280923, "Mantle of Conviction" }, { "Chest", 280919, "Garb of Conviction" }, { "Hands", 280920, "Gloves of Conviction" }, { "Legs", 280922, "Pants of Conviction" }, { "Feet", 280921, "Treads of Conviction" } } },
	CONV_HEAL = { "Vestments of Conviction", { { "Head", 280918, "Halo of Conviction" }, { "Shoulders", 280917, "Pauldrons of Conviction" }, { "Chest", 280912, "Robes of Conviction" }, { "Hands", 280913, "Handguards of Conviction" }, { "Legs", 280915, "Leggings of Conviction" }, { "Feet", 280914, "Boots of Conviction" } } },
	SPIRIT_RESTO = { "The Spiritcaller", { { "Head", 280951, "Spiritcaller Helmet" }, { "Shoulders", 280944, "Spiritcaller Epaulets" }, { "Chest", 280950, "Spiritcaller Breastplate" }, { "Hands", 280949, "Spiritcaller Gauntlets" }, { "Legs", 280947, "Spiritcaller Pants" }, { "Feet", 280945, "Spiritcaller Greaves" } } },
	SPIRIT_ENH = { "The Spiritcaller's Rage", { { "Head", 280957, "Spiritcaller Crown" }, { "Shoulders", 280956, "Spiritcaller Spaulders" }, { "Chest", 280955, "Spiritcaller Armor" }, { "Hands", 280952, "Spiritcaller Grips" }, { "Legs", 280954, "Spiritcaller Leggings" }, { "Feet", 280953, "Spiritcaller Treads" } } },
	SPIRIT_ELE = { "The Spiritcaller's Storm", { { "Head", 280963, "Spiritcaller Headdress" }, { "Shoulders", 280962, "Spiritcaller Mantle" }, { "Chest", 280961, "Spiritcaller Embrace" }, { "Hands", 280958, "Spiritcaller Gloves" }, { "Legs", 280960, "Spiritcaller Kilt" }, { "Feet", 280959, "Spiritcaller Boots" } } },
	WILDSTALKER = { "Wildstalker Armor", { { "Head", 280898, "Wildstalker's Helm" }, { "Shoulders", 280897, "Wildstalker's Spaulders" }, { "Chest", 280896, "Wildstalker's Breastplate" }, { "Hands", 280893, "Wildstalker's Gauntlets" }, { "Legs", 280895, "Wildstalker's Legguards" }, { "Feet", 280894, "Wildstalker's Greaves" } } },
	GROVE_RESTO = { "Grovekeeper Raiment", { { "Head", 280977, "Grovekeeper Cover" }, { "Shoulders", 280976, "Grovekeeper Pauldrons" }, { "Chest", 280974, "Grovekeeper Chestguard" }, { "Hands", 280965, "Grovekeeper Handguards" }, { "Legs", 280971, "Grovekeeper Legguards" }, { "Feet", 280967, "Grovekeeper Boots" } } },
	GROVE_BAL = { "Grovekeeper Eclipse", { { "Head", 280998, "Grovekeeper Eclipse head (Balance)" }, { "Shoulders", 280999, "Grovekeeper Shoulderpads" }, { "Chest", 281000, "Grovekeeper Eclipse chest (Balance)" }, { "Hands", 281003, "Grovekeeper Grips" }, { "Legs", 281001, "Grovekeeper Trousers" }, { "Feet", 281002, "Grovekeeper Stompers" } } },
	GROVE_FERAL = { "Grovekeeper Ferocity", { { "Head", 280992, "Grovekeeper Ferocity head (Feral)" }, { "Shoulders", 280993, "Grovekeeper Mantle" }, { "Chest", 280994, "Grovekeeper Ferocity chest (Feral)" }, { "Hands", 280997, "Grovekeeper Mitts" }, { "Legs", 280995, "Grovekeeper Kilt" }, { "Feet", 280996, "Grovekeeper Sandals" } } },
	GROVE_TANK = { "Grovekeeper Rage", { { "Head", 280986, "Grovekeeper Rage head (Guardian)" }, { "Shoulders", 280987, "Grovekeeper Spaulders" }, { "Chest", 280988, "Grovekeeper Rage chest (Guardian)" }, { "Hands", 280991, "Grovekeeper Gauntlets" }, { "Legs", 280989, "Grovekeeper Leggings" }, { "Feet", 280990, "Grovekeeper Treads" } } },
}
local TIER_SRC = "Raid drop - boss not known yet"
local function Raid(key, extraItems)
	local sections = {}
	local set = key and TIER[key]
	if set then
		local items = {}
		for _, e in ipairs(set[2]) do items[#items + 1] = { slot = e[1], id = e[2], name = e[3], src = TIER_SRC, tag = "Tier" } end
		sections[1] = { title = "Tier 1: " .. set[1] .. " (raid, item level 65)",
			text = "Set bonuses at 2, 3, 4 and 5 pieces: hover a piece. Blizzard changed them in early December and they may still change.", items = items }
	end
	sections[#sections + 1] = { title = "Onyxia's Lair", text = "Onyxia's loot for Forever has not been revealed.", items = extraItems or {} }
	return { intro = RAID_INTRO, sections = sections }
end

---------------------------------------------------------------------------
-- MAGE
---------------------------------------------------------------------------
local MAGE_BASE = {
	{ "Head", 226935, "Sorcerer's Crown", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 226936, "Sorcerer's Mantle", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 14152, "Robe of the Archmage", "Tailoring" },
	{ "Wrist", 226929, "Sorcerer's Bindings", "Quest 'An Earnest Proposition'" .. T05 },
	{ "Hands", 226930, "Sorcerer's Gauntlets", "Quest 'Just Compensation'" .. T05 },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 226933, "Sorcerer's Leggings", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Feet", 226931, "Sorcerer's Sandals", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 12543, "Songstone of Ironforge", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "A" },
	{ "Rings", 12545, "Eye of Orgrimmar", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "H" },
	{ "Trinkets", 13968, "Eye of the Beast", "Quest 'General Drakkisath's Demise' - Upper Blackrock Spire" },
	{ "Trinkets", 22268, "Draconic Infused Emblem", "General Drakkisath - Upper Blackrock Spire" },
	{ "Main Hand", 22383, "Sageblade", "Blacksmithing 300 - BoE, Auction House" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted" },
	{ "Ranged", 13938, "Bonecreeper Stylus", "Darkmaster Gandling - Scholomance" },
}
local MAGE_FIRE = Copy(MAGE_BASE, {
	{ "Waist", 11662, "Ban'thok Sash", "Ok'thor the Breaker - Blackrock Depths", "BiS", "+1% Hit" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real", "BiS" },
	{ "Rings", 22339, "Rune Band of Wizardry", "Lord Valthalak - Upper Blackrock Spire", "BiS" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real", "BiS" },
	{ "Trinkets", 13968, "Eye of the Beast", "Quest 'General Drakkisath's Demise' - Upper Blackrock Spire", "BiS" },
	{ "Main Hand", 944, "Elemental Mage Staff", "World drop / Auction House", "BiS", "2H" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted", "Alt", "Only with a 1H" },
})
local MAGE_FROST = Copy(MAGE_BASE, {
	{ "Main Hand", 944, "Elemental Mage Staff", "World drop / Auction House", "BiS", "2H" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted", "Alt", "Only with a 1H" },
	{ "Ranged", 19108, "Wand of Biting Cold", "Quest 'Hero of the Stormpike' / 'Hero of the Frostwolf' - Alterac Valley", "BiS" },
})
local MAGE_STATS = { priority = { "Hit (to 17%, talents included)", "Spell Power" },
	lines = { "Wowhead recommends a mix of high Spell Power and high Hit, up to 17% with talents.", "No full stat priority is published yet; simulate your own character." } }
local MAGE_ENCH = En({
	{ "Head", ARCANUM_FOCUS }, { "Neck", NECK_SP }, { "Chest", CHEST_SINT, KIT }, { "Wrist", WRIST_SP },
	{ "Hands", GLOVE_HASTE, KIT }, { "Legs", ARCANUM_FOCUS }, { "Feet", KIT },
	{ "One-hand weapon", WEP_REV }, { "Two-hand weapon", TWOH_SB, TWOH_MSP }, { "Off Hand", OH_WISDOM },
})
local MAGE_RAID = Raid("MANAFLARE")

---------------------------------------------------------------------------
-- PRIEST
---------------------------------------------------------------------------
local PRIEST_SHADOW = {
	{ "Head", 22267, "Spellweaver's Turban", "General Drakkisath - Upper Blackrock Spire", nil, "+1% Hit" },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 226955, "Virtuous Epaulets", "Tier 0.5 quest" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 14136, "Robe of Winter Night", "Tailoring 245 - BoE, Auction House", nil, "Shadow only" },
	{ "Wrist", 13409, "Tearfall Bracers", "The Unforgiven - Stratholme", nil, "Get 'of Shadow Wrath'" },
	{ "Hands", 14146, "Gloves of Spell Mastery", "Tailoring 295 - BoE, Auction House" },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 10252, "Master's Leggings", "World drop / Auction House", nil, "Get 'of Shadow Wrath'" },
	{ "Feet", 10247, "Master's Boots", "World drop / Auction House", nil, "Get 'of Shadow Wrath'" },
	{ "Rings", 12543, "Songstone of Ironforge", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "A" },
	{ "Rings", 12545, "Eye of Orgrimmar", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "H" },
	{ "Rings", 22339, "Rune Band of Wizardry", "Lord Valthalak - Upper Blackrock Spire", "BiS" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 13968, "Eye of the Beast", "Quest 'General Drakkisath's Demise' - Upper Blackrock Spire" },
	{ "Main Hand", 13937, "Headmaster's Charge", "Darkmaster Gandling - Scholomance", nil, "2H" },
	{ "Ranged", 13396, "Skul's Ghastly Touch", "Skul (rare) - Stratholme" },
}
local PRIEST_HOLY = {
	{ "Head", 260212, "Bad Hat", "Quest 'Deadliest Catch' - Azshara" },
	{ "Neck", 1443, "Jeweled Amulet of Cainwyn", "Drop" },
	{ "Shoulders", 14139, "Mooncloth Shoulders", "Tailoring" },
	{ "Back", 18510, "Hide of the Wild", "Leatherworking" },
	{ "Chest", 14154, "Truefaith Vestments", "Tailoring" },
	{ "Wrist", 13958, "Wyrmthalak's Shackles", "Quest - Lower Blackrock Spire" },
	{ "Hands", 12554, "Hands of the Exalted Herald", "Zone drop - Blackrock Depths" },
	{ "Waist", 19047, "Wisdom of the Timbermaw", "Tailoring" },
	{ "Legs", 18386, "Padre's Trousers", "Illyanna Ravenoak - Dire Maul East" },
	{ "Feet", 13282, "Ogreseer Tower Boots", "Spirestone Lord Magus - Lower Blackrock Spire" },
	{ "Rings", 16058, "Fordring's Seal", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Rings", 22334, "Band of Mending", "Zone drop - Stratholme" },
	{ "Trinkets", 272439, "Serenity Field", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 18469, "Royal Seal of Eldre'Thalas", "Quest 'Holy Bologna' - Dire Maul" },
	{ "Main Hand", 13360, "Gift of the Elven Magi", "Zone drop - Stratholme" },
	{ "Off Hand", 15805, "Penelope's Rose", "Kirtonos the Herald - Scholomance" },
	{ "Ranged", 22254, "Wand of Eternal Light", "Secret Safe - Blackrock Depths" },
}
local PRIEST_DISC = {
	{ "Head", 226947, "Virtuous Crown", "Tier 0.5 quest" },
	{ "Neck", 18723, "Animated Chain Necklace", "Ramstein the Gorger - Stratholme" },
	{ "Shoulders", 226951, "Virtuous Mantle", "Tier 0.5 quest" },
	{ "Back", 18510, "Hide of the Wild", "Leatherworking" },
	{ "Chest", 14154, "Truefaith Vestments", "Tailoring" },
	{ "Wrist", 226949, "Virtuous Bracers", "Tier 0.5 quest" },
	{ "Hands", 226950, "Virtuous Mitts", "Tier 0.5 quest" },
	{ "Waist", 272394, "Penitent's Cinch", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Legs", 226946, "Virtuous Skirt", "Tier 0.5 quest" },
	{ "Feet", 226952, "Virtuous Sandals", "Tier 0.5 quest" },
	{ "Rings", 272407, "Blessed Band of Light", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 16058, "Fordring's Seal", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Trinkets", 18469, "Royal Seal of Eldre'Thalas", "Quest 'Holy Bologna' - Dire Maul" },
	{ "Trinkets", 272439, "Serenity Field", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Main Hand", 13360, "Gift of the Elven Magi", "Balnazzar - Stratholme" },
	{ "Main Hand", 812, "Glowing Brightwood Staff", "World drop / Auction House", "Alt", "2H" },
	{ "Off Hand", 15805, "Penelope's Rose", "Kirtonos the Herald - Scholomance" },
	{ "Ranged", 22254, "Wand of Eternal Light", "Secret Safe - Blackrock Depths" },
}
local HEAL_ENCH = En({
	{ "Head", ARCANUM_FOCUS }, { "Neck", NECK_HEAL }, { "Back", BACK_RES }, { "Chest", CHEST_MINT },
	{ "Wrist", WRIST_HEAL }, { "Hands", T("Enchant Gloves - Healing Power"), KIT }, { "Legs", ARCANUM_FOCUS },
	{ "Feet", KIT }, { "One-hand weapon", WEP_INSIGHT, WEP_REV }, { "Off Hand", OH_SPIRIT, OH_WISDOM },
})
local SHADOW_ENCH = En({
	{ "Head", ARCANUM_FOCUS }, { "Neck", NECK_SP }, { "Shoulders", I(20076, "Zandalar Signet of Mojo") },
	{ "Back", BACK_RES }, { "Chest", KIT }, { "Wrist", WRIST_SP }, { "Hands", KIT }, { "Legs", KIT },
	{ "Feet", KIT }, { "Two-hand weapon", TWOH_SB },
})
local PRIEST_RAID = Raid("CONV_HEAL")
local PRIEST_DPS_RAID = Raid("CONV_SHADOW")

---------------------------------------------------------------------------
-- ROGUE
---------------------------------------------------------------------------
local ROGUE_COMBAT = {
	{ "Head", 22005, "Darkmantle Cap", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Shoulders", 22008, "Darkmantle Spaulders", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Back", 272414, "Howler's Furs", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 252483, "Dawn Armor", "Leatherworking" },
	{ "Wrist", 226830, "Darkmantle Bracers", "Quest 'An Earnest Proposition'" .. T05 },
	{ "Hands", 15063, "Devilsaur Gauntlets", "Leatherworking - BoE, Auction House" },
	{ "Waist", 272395, "Assassin's Waistguard", PIX .. " - 100 Tarnished Undermine Real", nil, "+2% Hit" },
	{ "Legs", 15062, "Devilsaur Leggings", "Leatherworking - BoE, Auction House" },
	{ "Feet", 22003, "Darkmantle Boots", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 272408, "Cutthroat's Signet", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 260205, "Highborne Research Tablet", "Quest 'Your Final Reward' - Azshara" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Main Hand", 1728, "Teebu's Blazing Longsword", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Off Hand", 871, "Flurry Axe", "World drop / Auction House" },
	{ "Ranged", 2100, "Precisely Calibrated Boomstick", "World drop / Auction House" },
}
local ROGUE_SUB = Copy(ROGUE_COMBAT, {
	{ "Head", 226829, "Darkmantle Cap", "Quest 'Saving the Best for Last'" .. T05, "BiS" },
	{ "Shoulders", 226826, "Darkmantle Spaulders", "Quest 'Anthion's Parting Words'" .. T05, "BiS" },
	{ "Feet", 226831, "Darkmantle Footpads", "Quest 'Anthion's Parting Words'" .. T05, "BiS" },
	{ "Main Hand", 12590, "Felstriker", "Warchief Rend Blackhand - Upper Blackrock Spire", "BiS" },
	{ "Off Hand", 18392, "Distracting Dagger", "Prince Tortheldrin - Dire Maul West", "BiS" },
})
local ROGUE_RAID = Raid("GRIMSTITCH")

---------------------------------------------------------------------------
-- DRUID
---------------------------------------------------------------------------
local FH = "Tier 0.5 - Deliana (A) / Mokvar (H)"
local DRUID_BAL = {
	{ "Head", 226773, "Feralheart Cowl", FH },
	{ "Neck", 19426, "Orb of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 226778, "Feralheart Spaulders", FH },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 226776, "Feralheart Vest", FH },
	{ "Wrist", 226775, "Feralheart Wraps", FH },
	{ "Hands", 226777, "Feralheart Hands", FH },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 252486, "Ironfeather Leggings", "Leatherworking" },
	{ "Feet", 226774, "Feralheart Galoshes", FH },
	{ "Rings", 12543, "Songstone of Ironforge", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "A" },
	{ "Rings", 12545, "Eye of Orgrimmar", "Quest 'The Princess's Surprise' - Blackrock Depths", "BiS", nil, "H" },
	{ "Rings", 22339, "Rune Band of Wizardry", "Lord Valthalak - Upper Blackrock Spire", "BiS" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 13968, "Eye of the Beast", "Quest 'General Drakkisath's Demise' - Upper Blackrock Spire" },
	{ "Main Hand", 20069, "Ironbark Staff", "League of Arathor - Exalted", "BiS", "2H", "A" },
	{ "Main Hand", 20220, "Ironbark Staff", "Defilers - Exalted", "BiS", "2H", "H" },
	{ "Main Hand", 20070, "Sageclaw", "League of Arathor - Exalted", "Alt", "1H, for trash", "A" },
	{ "Main Hand", 20214, "Mindfang", "Defilers - Exalted", "Alt", "1H, for trash", "H" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted" },
	{ "Ranged", 272430, "Swarming Idol", PIX .. " - 50 Tarnished Undermine Real" },
}
local DRUID_FERAL = {
	{ "Head", 12587, "Eye of Rend", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 22241, "Dark Warder's Pauldrons", "Warder Stilgiss - Blackrock Depths" },
	{ "Back", 13340, "Cape of the Black Baron", "Baron Rivendare - Stratholme" },
	{ "Chest", 252484, "Timbermaw Tunic", "Leatherworking" },
	{ "Wrist", 270124, "Warpwood Bracers", "Quest 'Lethtendris's Web' - Dire Maul" },
	{ "Hands", 19049, "Timbermaw Brawlers", "Leatherworking" },
	{ "Waist", 272396, "Shifter's Belt", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Legs", 15065, "Warbear Woolies", "Leatherworking" },
	{ "Feet", 12553, "Swiftwalker Boots", "Zone drop - Blackrock Depths" },
	{ "Rings", 272408, "Cutthroat's Signet", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Trinkets", 280065, "Behemoth Bones", "Blackmaw Behemoth - Blackmaw Hold" },
	{ "Main Hand", 19323, "The Unstoppable Force", "Alterac Valley - Exalted", nil, "2H" },
	{ "Ranged", 220606, "Idol of the Dream", "Enchanting" },
}
local DRUID_TANK = {
	{ "Head", 226801, "Feralheart Faceguard", "Tier 0.5 quest" },
	{ "Neck", 275736, "Horn of Ve'han", "Quest 'Work Well Done'", nil, "Hit" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets", "Alt", "When hit is not needed" },
	{ "Shoulders", 226798, "Feralheart Pauldrons", "Tier 0.5 quest" },
	{ "Back", 272415, "Stalwart Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 226804, "Feralheart Armor", "Tier 0.5 quest" },
	{ "Wrist", 226796, "Feralheart Wristguards", "Tier 0.5 quest" },
	{ "Hands", 13258, "Slaghide Gauntlets", "Urok Doomhowl - Upper Blackrock Spire" },
	{ "Waist", 287040, "Dinosaur Hide Belt", "Zone drop - The Shaper's Terrace (BoE)" },
	{ "Legs", 226799, "Feralheart Legguards", "Tier 0.5 quest" },
	{ "Feet", 226803, "Feralheart Treads", "Tier 0.5 quest" },
	{ "Rings", 15855, "Ring of Protection", "Quest 'Hidden Treasures'" },
	{ "Rings", 260216, "Ouroboros Ring", "Quest 'Blackmaw Reclamation'" },
	{ "Rings", 12544, "Thrall's Resolve", "Quest 'The Princess Saved?'", "Alt", nil, "H" },
	{ "Trinkets", 272437, "Adaptive Combat Assistant", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Main Hand", 18531, "Unyielding Maul", "Gordok Tribute chest - Dire Maul", "BiS", "Defensive" },
	{ "Main Hand", 280059, "Tuskblade Halberd", "Bonesnout the Unbroken", "Alt", "Offensive" },
	{ "Ranged", 23198, "Idol of Brutality", "Magistrate Barthilas - Stratholme" },
	{ "Ranged", 272428, "Enraged Idol", PIX .. " - 50 Tarnished Undermine Real", "Alt" },
}
local DRUID_RESTO = {
	{ "Head", 252561, "Living Crown", "Leatherworking" },
	{ "Neck", 18723, "Animated Chain Necklace", "Ramstein the Gorger - Stratholme" },
	{ "Shoulders", 226785, "Feralheart Mantle", "Tier 0.5 quest" },
	{ "Back", 18510, "Hide of the Wild", "Leatherworking" },
	{ "Chest", 12462, "Embrace of the Wind Serpent", "Shade of Hakkar - Temple of Atal'Hakkar" },
	{ "Wrist", 13208, "Bleak Howler Armguards", "Gizrul the Slavener - Lower Blackrock Spire" },
	{ "Hands", 226784, "Feralheart Gauntlets", "Tier 0.5 quest" },
	{ "Waist", 14553, "Sash of Mercy", "World drop / Auction House" },
	{ "Legs", 226787, "Feralheart Pants", "Tier 0.5 quest" },
	{ "Feet", 226781, "Feralheart Sandals", "Tier 0.5 quest" },
	{ "Rings", 22334, "Band of Mending", "Zone drop - Stratholme" },
	{ "Rings", 272407, "Blessed Band of Light", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 272439, "Serenity Field", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 18470, "Royal Seal of Eldre'Thalas", "Quest 'The Emerald Dream' - Dire Maul" },
	{ "Main Hand", 13360, "Gift of the Elven Magi", "Zone drop - Stratholme" },
	{ "Off Hand", 19312, "Lei of the Lifegiver", "Alterac Valley - Exalted" },
	{ "Ranged", 272429, "Idol of Synthesis", PIX .. " - 50 Tarnished Undermine Real" },
}
local BAL_ENCH = En({
	{ "Head", ARCANUM_FOCUS }, { "Neck", NECK_SP }, { "Chest", T("Mystic Thick Armor Kit") },
	{ "Hands", T("Enchant Gloves - Arcane Power") }, { "Legs", ARCANUM_FOCUS }, { "Feet", T("Mystic Thick Armor Kit") },
	{ "One-hand weapon", WEP_REV }, { "Two-hand weapon", TWOH_SB, TWOH_MSP },
})
local FERAL_ENCH = En({
	{ "Head", VORACITY_STR }, { "Neck", NECK_AGI }, { "Back", BACK_AGI }, { "Chest", CHEST_STATS },
	{ "Wrist", WRIST_AGI }, { "Hands", S(1248640, "Enchant Gloves - Superior Strength") }, { "Legs", VORACITY_STR },
	{ "Feet", S(20023, "Enchant Boots - Greater Agility") }, { "Two-hand weapon", WEP_CRUSADER },
})
local DRESTO_ENCH = En({
	{ "Head", VORACITY_SPI }, { "Neck", NECK_HEAL }, { "Back", BACK_RES }, { "Chest", CHEST_STATS },
	{ "Wrist", WRIST_HEAL }, { "Hands", KIT }, { "Legs", VORACITY_SPI }, { "Feet", BOOT_SPEED },
	{ "One-hand weapon", WEP_INSIGHT }, { "Off Hand", OH_SPIRIT },
})

---------------------------------------------------------------------------
-- HUNTER
---------------------------------------------------------------------------
local HUNTER_BM = {
	{ "Head", 252605, "Black Dragonscale Helm", "Leatherworking" },
	{ "Neck", 22340, "Pendant of Celerity", "Lord Valthalak - Upper Blackrock Spire" },
	{ "Shoulders", 271956, "Theramore Epaulets", "Theramore Expeditionary Force - Exalted", "BiS", nil, "A" },
	{ "Shoulders", 272106, "Darkspear Epaulets", "Darkspear Raiders - Exalted", "BiS", nil, "H" },
	{ "Back", 13340, "Cape of the Black Baron", "Baron Rivendare - Stratholme" },
	{ "Chest", 252483, "Dawn Armor", "Leatherworking" },
	{ "Wrist", 22011, "Beastmaster's Bindings", "Tier 0.5 quest" },
	{ "Hands", 15063, "Devilsaur Gauntlets", "Leatherworking - BoE, Auction House" },
	{ "Waist", 22232, "Marksman's Girdle", "Urok Doomhowl - Upper Blackrock Spire" },
	{ "Legs", 15062, "Devilsaur Leggings", "Leatherworking - BoE, Auction House" },
	{ "Feet", 226881, "Beastmaster's Treads", "Tier 0.5 quest" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 272408, "Cutthroat's Signet", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Main Hand", 250619, "Legionite Glaive", "Blacksmithing", nil, "2H" },
	{ "Ranged", 13023, "Eaglehorn Long Bow", "World drop / Auction House", "BiS", "Single target" },
	{ "Ranged", 19107, "Bloodseeker", "Quest - Alterac Valley", "Alt", "AoE" },
}
local HUNTER_MM = Copy(HUNTER_BM, {
	{ "Waist", 272397, "Ranger's Belt", PIX .. " - 100 Tarnished Undermine Real", "BiS" },
	{ "Feet", 13967, "Windreaver Greaves", "Kirtonos the Herald - Scholomance", "BiS" },
})
local HUNTER_SV = {
	{ "Head", 252605, "Black Dragonscale Helm", "Leatherworking" },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Shoulders", 271956, "Theramore Epaulets", "Theramore Expeditionary Force - Exalted", "BiS", nil, "A" },
	{ "Shoulders", 272106, "Darkspear Epaulets", "Darkspear Raiders - Exalted", "BiS", nil, "H" },
	{ "Back", 13340, "Cape of the Black Baron", "Baron Rivendare - Stratholme" },
	{ "Chest", 252483, "Dawn Armor", "Leatherworking" },
	{ "Wrist", 18375, "Bracers of the Eclipse", "Prince Tortheldrin - Dire Maul West" },
	{ "Hands", 15063, "Devilsaur Gauntlets", "Leatherworking - BoE, Auction House" },
	{ "Waist", 272397, "Ranger's Belt", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Legs", 15062, "Devilsaur Leggings", "Leatherworking - BoE, Auction House" },
	{ "Feet", 22061, "Beastmaster's Boots", "Tier 0.5 quest" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 13098, "Painweaver Band", "General Drakkisath - Upper Blackrock Spire" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Trinkets", 19289, "Darkmoon Card: Maelstrom", "Darkmoon Faire - Elementals Deck" },
	{ "Main Hand", 1728, "Teebu's Blazing Longsword", "World drop / Auction House" },
	{ "Off Hand", 18392, "Distracting Dagger", "Prince Tortheldrin - Dire Maul West" },
	{ "Ranged", 18323, "Satyr's Bow", "Zevrim Thornhoof - Dire Maul East" },
}
local HUNTER_STATS = { priority = { "Agility", "Hit (to 8%)", "Critical Strike" },
	lines = { "Reach the 8% hit cap.", "Set bonuses that raise damage or cut cooldowns come before raw stats." } }

---------------------------------------------------------------------------
-- PALADIN
---------------------------------------------------------------------------
local PAL_RET = {
	{ "Head", 12640, "Lionheart Helm", "Blacksmithing - BoE, Auction House" },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 226969, "Soulforge Spaulders", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 252484, "Timbermaw Tunic", "Leatherworking" },
	{ "Chest", 226973, "Soulforge Breastplate", "Tier 0.5 quest", "Alt", "Tied with Timbermaw Tunic" },
	{ "Wrist", 226970, "Soulforge Bracers", "Quest 'An Earnest Proposition'" .. T05 },
	{ "Hands", 226975, "Soulforge Gauntlets", "Quest 'Just Compensation'" .. T05 },
	{ "Waist", 226971, "Soulforge Belt", "Quest 'Just Compensation'" .. T05 },
	{ "Legs", 252606, "Pristine Scorpid Leggings", "Leatherworking" },
	{ "Feet", 226974, "Soulforge Warboots", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Trinkets", 272437, "Adaptive Combat Assistant", PIX .. " - 125 Tarnished Undermine Real", "Alt" },
	{ "Main Hand", 647, "Destiny", "World drop / Auction House", nil, "2H" },
	{ "Ranged", 23203, "Libram of Fervor", "World drop / Auction House" },
}
local PAL_HOLY = {
	{ "Head", 260212, "Bad Hat", "Quest 'Deadliest Catch' - Azshara" },
	{ "Neck", 18723, "Animated Chain Necklace", "Ramstein the Gorger - Stratholme" },
	{ "Shoulders", 272855, "Premier Luminous Shoulders", "PvP vendor" },
	{ "Back", 272413, "Drape of Recovery", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 280027, "Crownroar Chestplate", "Drop" },
	{ "Wrist", 13969, "Loomguard Armbraces", "Kirtonos the Herald - Scholomance" },
	{ "Hands", 273363, "Premier Luminous Gauntlets", "PvP vendor" },
	{ "Waist", 18327, "Whipvine Cord", "Alzzin the Wildshaper - Dire Maul East" },
	{ "Legs", 18386, "Padre's Trousers", "Illyanna Ravenoak - Dire Maul East" },
	{ "Feet", 13954, "Verdant Footpads", "Stonespine (rare) - Stratholme" },
	{ "Rings", 22334, "Band of Mending", "Zone drop - Stratholme" },
	{ "Rings", 16058, "Fordring's Seal", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Trinkets", 272439, "Serenity Field", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 11819, "Second Wind", "Golem Lord Argelmach - Blackrock Depths" },
	{ "Main Hand", 276404, "Masterwork Crimson Hammer", "Crimson Hammersmith - Stratholme" },
	{ "Off Hand", 19312, "Lei of the Lifegiver", "Alterac Valley - Exalted" },
	{ "Ranged", 272436, "Libram of Economy", PIX .. " - 50 Tarnished Undermine Real" },
}
local PAL_PROT = {
	{ "Head", 250599, "Stalwart Helm", "Blacksmithing" },
	{ "Neck", 275736, "Horn of Ve'han", "Quest 'Work Well Done'" },
	{ "Shoulders", 14552, "Stockade Pauldrons", "World drop / Auction House" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 226992, "Soulforge Chestguards", "Tier 0.5 quest" },
	{ "Wrist", 226985, "Soulforge Wristguards", "Tier 0.5 quest" },
	{ "Hands", 226990, "Soulforge Handguards", "Tier 0.5 quest" },
	{ "Waist", 250573, "Warder's Waistguard", "Blacksmithing", "BiS", "Defensive" },
	{ "Waist", 272404, "Vindicator's Belt", PIX .. " - 100 Tarnished Undermine Real", "Alt", "Offensive" },
	{ "Legs", 22753, "Sentinel's Lamellar Legguards", "Silverwing Sentinels - Exalted" },
	{ "Feet", 226974, "Soulforge Warboots", "Tier 0.5 quest" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 272409, "Ring of Awareness", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 14557, "The Lion Horn of Stormwind", "World drop / Auction House", "BiS", "Defensive" },
	{ "Trinkets", 272437, "Adaptive Combat Assistant", PIX .. " - 125 Tarnished Undermine Real", "BiS", "Offensive" },
	{ "Main Hand", 22383, "Sageblade", "Blacksmithing 300 - BoE, Auction House" },
	{ "Main Hand", 2243, "Hand of Edward the Odd", "World drop / Auction House", "Alt" },
	{ "Off Hand", 19321, "The Immovable Object", "Alterac Valley - Exalted", nil, "Shield" },
	{ "Ranged", 23203, "Libram of Fervor", "World drop / Auction House" },
}
local PAL_CAPS = { "Melee hit cap: 8%", "Spell hit cap: 17%", "Expertise: 6.5% stops dodges, 14% stops parries" }
local PAL_HOLY_ENCH = En({
	{ "Head", ARCANUM_FOCUS }, { "Neck", NECK_HEAL }, { "Shoulders", I(18182, "Chromatic Mantle of the Dawn") },
	{ "Back", BACK_RES }, { "Chest", CHEST_MINT }, { "Wrist", WRIST_HEAL }, { "Hands", KIT }, { "Legs", ARCANUM_FOCUS },
	{ "Feet", S(13890, "Enchant Boots - Minor Speed") }, { "One-hand weapon", WEP_REV }, { "Off Hand", OH_WISDOM },
})
local PAL_PROT_ENCH = En({
	{ "Head", ARCANUM_FOCUS, I(11642, "Lesser Arcanum of Constitution", "Defensive") },
	{ "Shoulders", I(18182, "Chromatic Mantle of the Dawn") }, { "Back", BACK_AGI },
	{ "Chest", KIT, S(20026, "Enchant Chest - Major Stamina", "Defensive") },
	{ "Wrist", WRIST_SP, S(1248665, "Enchant Bracer - Superior Deflection", "Defensive") },
	{ "Hands", T("Enchant Gloves - Holy Power"), T("Enchant Gloves - Greater Agility", "Defensive") },
	{ "Legs", ARCANUM_FOCUS, I(11642, "Lesser Arcanum of Constitution", "Defensive") },
	{ "Feet", KIT, S(13827, "Enchant Boots - Greater Stamina", "Defensive") },
})

---------------------------------------------------------------------------
-- SHAMAN
---------------------------------------------------------------------------
local SHAMAN_ELE = {
	{ "Head", 227002, "Coif of The Five Thunders", "Tier 0.5 quest" },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 227003, "Pauldrons of The Five Thunders", "Tier 0.5 quest" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 280057, "Robes of Dark Summons", "Impaan the Imprisoner - Blackmaw Hold" },
	{ "Wrist", 227001, "Bindings of The Five Thunders", "Tier 0.5 quest" },
	{ "Wrist", 19595, "Dryad's Wrist Bindings", "Warsong Gulch - Exalted", "Alt" },
	{ "Hands", 227006, "Gauntlets of The Five Thunders", "Tier 0.5 quest" },
	{ "Waist", 227008, "Cord of The Five Thunders", "Tier 0.5 quest" },
	{ "Legs", 252486, "Ironfeather Leggings", "Leatherworking" },
	{ "Feet", 227007, "Slippers of The Five Thunders", "Tier 0.5 quest" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 22339, "Rune Band of Wizardry", "Lord Valthalak - Upper Blackrock Spire" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 18471, "Royal Seal of Eldre'Thalas", "Quest 'Frost Shock and You' - Dire Maul" },
	{ "Main Hand", 20070, "Sageclaw", "League of Arathor - Exalted", "BiS", "1H", "A" },
	{ "Main Hand", 20214, "Mindfang", "Defilers - Exalted", "BiS", "1H", "H" },
	{ "Main Hand", 20069, "Ironbark Staff", "League of Arathor - Exalted", "Alt", "2H", "A" },
	{ "Main Hand", 20220, "Ironbark Staff", "Defilers - Exalted", "Alt", "2H", "H" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted" },
	{ "Ranged", 23199, "Totem of the Storm", "World drop / Auction House" },
}
local SHAMAN_ENH = {
	{ "Head", 227002, "Coif of The Five Thunders", "Tier 0.5 quest" },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Shoulders", 227003, "Pauldrons of The Five Thunders", "Tier 0.5 quest" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 227024, "Chain of The Five Thunders", "Tier 0.5 quest" },
	{ "Wrist", 227017, "Bands of The Five Thunders", "Tier 0.5 quest" },
	{ "Hands", 227022, "Fists of The Five Thunders", "Tier 0.5 quest" },
	{ "Waist", 227018, "Girdle of The Five Thunders", "Tier 0.5 quest" },
	{ "Legs", 252486, "Ironfeather Leggings", "Leatherworking" },
	{ "Feet", 14616, "Bloodmail Boots", "Drop - Scholomance" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Main Hand", 19323, "The Unstoppable Force", "Alterac Valley - Exalted", nil, "2H" },
	{ "Ranged", 22395, "Totem of Rage", "Magmus - Blackrock Depths" },
}
local SHAMAN_RESTO = {
	{ "Head", 252561, "Living Crown", "Leatherworking" },
	{ "Neck", 18723, "Animated Chain Necklace", "Ramstein the Gorger - Stratholme" },
	{ "Shoulders", 274222, "Premier Linkmail Pauldrons", "PvP vendor" },
	{ "Back", 18510, "Hide of the Wild", "Leatherworking" },
	{ "Chest", 13346, "Robes of the Exalted", "Baron Rivendare - Stratholme" },
	{ "Chest", 15047, "Red Dragonscale Breastplate", "Leatherworking", "Alt" },
	{ "Wrist", 13969, "Loomguard Armbraces", "Kirtonos the Herald - Scholomance" },
	{ "Hands", 12554, "Hands of the Exalted Herald", "Zone drop - Blackrock Depths" },
	{ "Waist", 14553, "Sash of Mercy", "World drop / Auction House" },
	{ "Legs", 18386, "Padre's Trousers", "Illyanna Ravenoak - Dire Maul East" },
	{ "Feet", 274217, "Premier Linkmail Walkers", "PvP vendor" },
	{ "Rings", 16058, "Fordring's Seal", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Rings", 22334, "Band of Mending", "Zone drop - Stratholme" },
	{ "Trinkets", 272439, "Serenity Field", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 11819, "Second Wind", "Golem Lord Argelmach - Blackrock Depths" },
	{ "Main Hand", 13360, "Gift of the Elven Magi", "Zone drop - Stratholme" },
	{ "Main Hand", 812, "Glowing Brightwood Staff", "World drop / Auction House", "Alt", "2H" },
	{ "Off Hand", 19312, "Lei of the Lifegiver", "Alterac Valley - Exalted" },
	{ "Ranged", 249398, "Polished Driftwood Icon", "Enchanting" },
}

---------------------------------------------------------------------------
-- WARRIOR
---------------------------------------------------------------------------
local WARRIOR_ARMS = {
	{ "Head", 12640, "Lionheart Helm", "Blacksmithing - BoE, Auction House" },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets", "Alt" },
	{ "Shoulders", 22241, "Dark Warder's Pauldrons", "Warder Stilgiss - Blackrock Depths" },
	{ "Back", 272414, "Howler's Furs", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 252484, "Timbermaw Tunic", "Leatherworking" },
	{ "Wrist", 13400, "Vambraces of the Sadist", "Timmy the Cruel - Stratholme" },
	{ "Hands", 15063, "Devilsaur Gauntlets", "Leatherworking - BoE, Auction House" },
	{ "Hands", 271940, "Theramore Gauntlets", "Theramore Expeditionary Force - Exalted", "Alt", nil, "A" },
	{ "Hands", 272095, "Raider Gauntlets", "Darkspear Raiders - Exalted", "Alt", nil, "H" },
	{ "Waist", 272403, "Valiant's Waistguard", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Legs", 15062, "Devilsaur Leggings", "Leatherworking - BoE, Auction House" },
	{ "Legs", 22672, "Sentinel's Plate Legguards", "Silverwing Sentinels - Exalted", "Alt", nil, "A" },
	{ "Legs", 22651, "Outrider's Plate Legguards", "Warsong Outriders - Exalted", "Alt", nil, "H" },
	{ "Feet", 21995, "Boots of Heroism", "Tier 0.5 quest" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 272408, "Cutthroat's Signet", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Trinkets", 11815, "Hand of Justice", "Emperor Dagran Thaurissan - Blackrock Depths", "Alt", "Situational" },
	{ "Main Hand", 647, "Destiny", "World drop / Auction House", nil, "2H" },
	{ "Ranged", 19107, "Bloodseeker", "Quest 'Hero of the Stormpike' - Alterac Valley" },
}
local WARRIOR_FURY = {
	{ "Head", 12640, "Lionheart Helm", "Blacksmithing - BoE, Auction House" },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets", "Alt" },
	{ "Shoulders", 22241, "Dark Warder's Pauldrons", "Warder Stilgiss - Blackrock Depths" },
	{ "Back", 272414, "Howler's Furs", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 252484, "Timbermaw Tunic", "Leatherworking" },
	{ "Wrist", 12936, "Battleborn Armbraces", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Wrist", 19578, "Berserker Bracers", "Warsong Gulch vendor", "Alt" },
	{ "Hands", 15063, "Devilsaur Gauntlets", "Leatherworking - BoE, Auction House" },
	{ "Hands", 272095, "Raider Gauntlets", "Darkspear Raiders - Exalted", "Alt", nil, "H" },
	{ "Waist", 272403, "Valiant's Waistguard", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Waist", 16482, "Marshal's Plate Girdle", "PvP Rank 9", "Alt", nil, "A" },
	{ "Waist", 16547, "General's Plate Girdle", "PvP Rank 9", "Alt", nil, "H" },
	{ "Legs", 15062, "Devilsaur Leggings", "Leatherworking - BoE, Auction House" },
	{ "Legs", 22672, "Sentinel's Plate Legguards", "Silverwing Sentinels - Exalted", "Alt", nil, "A" },
	{ "Legs", 22651, "Outrider's Plate Legguards", "Warsong Outriders - Exalted", "Alt", nil, "H" },
	{ "Feet", 287033, "Furbolg Berserker's Boots", "Drop - Blackmaw Hold", nil, "Expertise" },
	{ "Feet", 226857, "Battleboots of Heroism", "Tier 0.5 quest", "Alt" },
	{ "Rings", 272408, "Cutthroat's Signet", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire" },
	{ "Main Hand", 22384, "Persuader", "Blacksmithing" },
	{ "Main Hand", 11684, "Ironfoe", "Emperor Dagran Thaurissan - Blackrock Depths", "Alt" },
	{ "Main Hand", 647, "Destiny", "World drop / Auction House", "Alt", "2H" },
	{ "Main Hand", 12592, "Blackblade of Shahram", "General Drakkisath - Upper Blackrock Spire", "Alt", "2H" },
	{ "Off Hand", 22384, "Persuader", "Blacksmithing" },
	{ "Off Hand", 871, "Flurry Axe", "World drop / Auction House", "Alt" },
	{ "Ranged", 19107, "Bloodseeker", "Quest 'Hero of the Stormpike' - Alterac Valley" },
	{ "Ranged", 12651, "Blackcrow", "Shadow Hunter Vosh'gajin - Lower Blackrock Spire", "Alt" },
}
local WARRIOR_PROT = {
	{ "Head", 12640, "Lionheart Helm", "Blacksmithing - BoE, Auction House" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 226867, "Pauldrons of Heroism", "Tier 0.5 quest" },
	{ "Back", 272415, "Stalwart Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 12895, "Breastplate of the Chromatic Flight", "Quest 'Breastplate of the Chromatic Flight' - Upper Blackrock Spire" },
	{ "Wrist", 226865, "Wristguards of Heroism", "Tier 0.5 quest" },
	{ "Hands", 226870, "Handguards of Heroism", "Tier 0.5 quest" },
	{ "Waist", 272403, "Valiant's Waistguard", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Legs", 13498, "Handcrafted Mastersmith Leggings", "Goraluk Anvilcrack - Upper Blackrock Spire" },
	{ "Feet", 287033, "Furbolg Berserker's Boots", "Drop - Blackmaw Hold" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 272437, "Adaptive Combat Assistant", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Main Hand", 11684, "Ironfoe", "Emperor Dagran Thaurissan - Blackrock Depths" },
	{ "Off Hand", 19321, "The Immovable Object", "Alterac Valley - Exalted", nil, "Shield" },
	{ "Ranged", 18323, "Satyr's Bow", "Zevrim Thornhoof - Dire Maul East" },
}
local TANK_CAPS = { "Defense 440: bosses can no longer crit you", "Melee hit cap: 8%", "Expertise: 6.5% stops dodges, 14% stops parries" }

---------------------------------------------------------------------------
-- Hybrid builds
---------------------------------------------------------------------------
local PAL_SHOCK = {
	{ "Head", 250599, "Stalwart Helm", "Blacksmithing" },
	{ "Neck", 15411, "Mark of Fordring", "Quest 'In Dreams' - Western Plaguelands" },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme", "Alt" },
	{ "Shoulders", 272745, "Premier Chevalier Shoulders", "PvP vendor", "BiS", nil, "A" },
	{ "Shoulders", 226969, "Soulforge Spaulders", "Quest 'Anthion's Parting Words'" .. T05, "BiS", nil, "H" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 252484, "Timbermaw Tunic", "Leatherworking" },
	{ "Chest", 226973, "Soulforge Breastplate", "Quest 'Saving the Best for Last'" .. T05, "Alt" },
	{ "Wrist", 19595, "Dryad's Wrist Bindings", "Warsong Gulch - Exalted" },
	{ "Wrist", 226970, "Soulforge Bracers", "Quest 'An Earnest Proposition'" .. T05, "Alt" },
	{ "Hands", 271940, "Theramore Gauntlets", "Theramore Expeditionary Force - Exalted", "BiS", nil, "A" },
	{ "Hands", 226975, "Soulforge Gauntlets", "Quest 'Just Compensation'" .. T05, "BiS", nil, "H" },
	{ "Waist", 272404, "Vindicator's Belt", PIX .. " - 100 Tarnished Undermine Real" },
	{ "Waist", 226971, "Soulforge Belt", "Quest 'Just Compensation'" .. T05, "Alt" },
	{ "Legs", 22753, "Sentinel's Lamellar Legguards", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 252606, "Pristine Scorpid Leggings", "Leatherworking", "BiS", nil, "H" },
	{ "Feet", 272718, "Premier Chevalier Sabatons", "PvP vendor", "BiS", nil, "A" },
	{ "Feet", 226974, "Soulforge Warboots", "Quest 'Anthion's Parting Words'" .. T05, "BiS", nil, "H" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Rings", 275981, "Warden's Signet of Ferocity", "The Watchers - Exalted" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real", "Alt" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 280065, "Behemoth Bones", "Blackmaw Behemoth - Blackmaw Hold" },
	{ "Trinkets", 22321, "Heart of Wyrmthalak", "Overlord Wyrmthalak - Lower Blackrock Spire", "Alt" },
	{ "Trinkets", 13965, "Blackhand's Breadth", "Quest 'General Drakkisath's Demise' / 'For The Horde!'", "Alt" },
	{ "Main Hand", 19323, "The Unstoppable Force", "Alterac Valley - Exalted", nil, "2H" },
	{ "Ranged", 272435, "Libram of Law", PIX .. " - 50 Tarnished Undermine Real" },
	{ "Ranged", 23203, "Libram of Fervor", "World drop / Auction House", "Alt" },
}
local PAL_HOLYPROT = {
	{ "Head", 272783, "Premier Field Marshal's Chevalier Faceguard", "PvP vendor", "BiS", nil, "A" },
	{ "Head", 250599, "Stalwart Helm", "Blacksmithing", "BiS", nil, "H" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 20057, "Highlander's Plate Spaulders", "League of Arathor - Exalted", "BiS", nil, "A" },
	{ "Shoulders", 20212, "Defiler's Plate Spaulders", "Defilers - Exalted", "BiS", nil, "H" },
	{ "Back", 13397, "Stoneskin Gargoyle Cape", "Stonespine - Stratholme" },
	{ "Chest", 12895, "Breastplate of the Chromatic Flight", "Quest 'Breastplate of the Chromatic Flight' - Upper Blackrock Spire" },
	{ "Wrist", 19578, "Berserker Bracers", "Warsong Gulch vendor" },
	{ "Hands", 271940, "Theramore Gauntlets", "Theramore Expeditionary Force - Exalted", "BiS", nil, "A" },
	{ "Hands", 226990, "Soulforge Handguards", "Tier 0.5 quest", "BiS", nil, "H" },
	{ "Waist", 272779, "Premier Knight-Captain's Chevalier Belt", "PvP vendor", "BiS", nil, "A" },
	{ "Waist", 250573, "Warder's Waistguard", "Blacksmithing", "BiS", nil, "H" },
	{ "Legs", 237825, "Sentinel's Plate Legguards", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 237826, "Outrider's Plate Legguards", "Warsong Outriders - Exalted", "BiS", nil, "H" },
	{ "Feet", 272781, "Premier Knight-Champion's Chevalier Boots", "PvP vendor", "BiS", nil, "A" },
	{ "Feet", 226974, "Soulforge Warboots", "Quest 'Anthion's Parting Words'" .. T05, "BiS", nil, "H" },
	{ "Rings", 2246, "Myrmidon's Signet", "World drop / Auction House" },
	{ "Rings", 275984, "Warden's Signet of Vigilance", "The Watchers - Exalted" },
	{ "Trinkets", 272440, "Defender's Grip Stabilizer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 20071, "Talisman of Arathor", "League of Arathor - Friendly", "BiS", nil, "A" },
	{ "Trinkets", 14557, "The Lion Horn of Stormwind", "World drop / Auction House", "BiS", nil, "H" },
	{ "Main Hand", 1728, "Teebu's Blazing Longsword", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Off Hand", 19321, "The Immovable Object", "Alterac Valley - Exalted", nil, "Shield" },
	{ "Ranged", 272435, "Libram of Law", PIX .. " - 50 Tarnished Undermine Real" },
}
local PAL_RETPROT = {
	{ "Head", 272783, "Premier Field Marshal's Chevalier Faceguard", "PvP vendor", "BiS", nil, "A" },
	{ "Head", 250599, "Stalwart Helm", "Blacksmithing", "BiS", nil, "H" },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 20057, "Highlander's Plate Spaulders", "League of Arathor - Exalted", "BiS", nil, "A" },
	{ "Shoulders", 20212, "Defiler's Plate Spaulders", "Defilers - Exalted", "BiS", nil, "H" },
	{ "Back", 13397, "Stoneskin Gargoyle Cape", "Stonespine - Stratholme" },
	{ "Chest", 12895, "Breastplate of the Chromatic Flight", "Quest 'Breastplate of the Chromatic Flight' - Upper Blackrock Spire" },
	{ "Wrist", 19578, "Berserker Bracers", "Warsong Gulch vendor" },
	{ "Hands", 271940, "Theramore Gauntlets", "Theramore Expeditionary Force - Exalted", "BiS", nil, "A" },
	{ "Hands", 226990, "Soulforge Handguards", "Tier 0.5 quest", "BiS", nil, "H" },
	{ "Waist", 272779, "Premier Knight-Captain's Chevalier Belt", "PvP vendor", "BiS", nil, "A" },
	{ "Waist", 250573, "Warder's Waistguard", "Blacksmithing", "BiS", nil, "H" },
	{ "Legs", 237825, "Sentinel's Plate Legguards", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 237826, "Outrider's Plate Legguards", "Warsong Outriders - Exalted", "BiS", nil, "H" },
	{ "Feet", 272781, "Premier Knight-Champion's Chevalier Boots", "PvP vendor", "BiS", nil, "A" },
	{ "Feet", 226974, "Soulforge Warboots", "Quest 'Anthion's Parting Words'" .. T05, "BiS", nil, "H" },
	{ "Rings", 2246, "Myrmidon's Signet", "World drop / Auction House" },
	{ "Rings", 275984, "Warden's Signet of Vigilance", "The Watchers - Exalted" },
	{ "Trinkets", 272440, "Defender's Grip Stabilizer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 20071, "Talisman of Arathor", "League of Arathor - Friendly", "BiS", nil, "A" },
	{ "Trinkets", 14557, "The Lion Horn of Stormwind", "World drop / Auction House", "BiS", nil, "H" },
	{ "Main Hand", 1728, "Teebu's Blazing Longsword", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Off Hand", 19321, "The Immovable Object", "Alterac Valley - Exalted", nil, "Shield" },
	{ "Ranged", 272434, "Sentinel's Libram", PIX .. " - 50 Tarnished Undermine Real" },
}
local WARRIOR_FURYPROT = {
	{ "Head", 226869, "Faceguard of Heroism", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Neck", 19491, "Amulet of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 20212, "Defiler's Plate Spaulders", "Defilers - Exalted", "BiS", nil, "H" },
	{ "Shoulders", 20057, "Highlander's Plate Spaulders", "League of Arathor - Exalted", "BiS", nil, "A" },
	{ "Back", 13397, "Stoneskin Gargoyle Cape", "Stonespine - Stratholme" },
	{ "Chest", 12895, "Breastplate of the Chromatic Flight", "Quest 'Breastplate of the Chromatic Flight' - Upper Blackrock Spire" },
	{ "Wrist", 19578, "Berserker Bracers", "Warsong Gulch vendor" },
	{ "Hands", 272513, "Premier Champion's Mortarplate Gauntlets", "PvP vendor", "BiS", nil, "H" },
	{ "Hands", 226870, "Handguards of Heroism", "Quest 'Just Compensation'" .. T05, "BiS", nil, "A" },
	{ "Waist", 272512, "Premier Legionnaire's Mortarplate Girdle", "PvP vendor", "BiS", nil, "H" },
	{ "Waist", 272403, "Valiant's Waistguard", PIX .. " - 100 Tarnished Undermine Real", "BiS", nil, "A" },
	{ "Legs", 272508, "Premier General's Mortarplate Leggings", "PvP vendor", "BiS", nil, "H" },
	{ "Legs", 237825, "Sentinel's Plate Legguards", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Feet", 272510, "Premier Centurion's Mortarplate Boots", "PvP vendor", "BiS", nil, "H" },
	{ "Feet", 287033, "Furbolg Berserker's Boots", "Drop - Blackmaw Hold", "BiS", nil, "A" },
	{ "Rings", 2246, "Myrmidon's Signet", "World drop / Auction House" },
	{ "Rings", 275984, "Warden's Signet of Vigilance", "The Watchers - Exalted" },
	{ "Trinkets", 272440, "Defender's Grip Stabilizer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 18466, "Royal Seal of Eldre'Thalas", "Quest 'Codex of Defense' - Dire Maul" },
	{ "Main Hand", 1728, "Teebu's Blazing Longsword", "Warchief Rend Blackhand - Upper Blackrock Spire" },
	{ "Off Hand", 19321, "The Immovable Object", "Alterac Valley - Exalted", nil, "Shield" },
	{ "Ranged", 13023, "Eaglehorn Long Bow", "World drop / Auction House" },
}
local PRIEST_SMITE = {
	{ "Head", 226957, "Virtuous Cowl", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Neck", 19426, "Orb of the Darkmoon", "Darkmoon Faire - 1200 Prize Tickets" },
	{ "Shoulders", 19050, "Mantle of the Timbermaw", "Tailoring 290" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 226960, "Virtuous Gown", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Wrist", 19595, "Dryad's Wrist Bindings", "Warsong Gulch - Exalted" },
	{ "Hands", 14146, "Gloves of Spell Mastery", "Tailoring 295 - BoE, Auction House" },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 237815, "Sentinel's Silk Leggings", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 237820, "Outrider's Silk Leggings", "Warsong Outriders - Exalted", "BiS", nil, "H" },
	{ "Feet", 226959, "Virtuous Slippers", "Quest 'Anthion's Parting Words'" .. T05 },
	{ "Rings", 275982, "Warden's Signet of Brilliance", "The Watchers - Exalted" },
	{ "Rings", 22433, "Don Mauricio's Band of Domination", "Darkmaster Gandling - Scholomance" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 12930, "Briarwood Reed", "Jed Runewatcher - Upper Blackrock Spire" },
	{ "Main Hand", 20070, "Sageclaw", "League of Arathor - Exalted", "BiS", nil, "A" },
	{ "Main Hand", 20214, "Mindfang", "Defilers - Exalted", "BiS", nil, "H" },
	{ "Off Hand", 19315, "Therazane's Touch", "Alterac Valley - Exalted" },
	{ "Ranged", 13938, "Bonecreeper Stylus", "Darkmaster Gandling - Scholomance" },
}
local SHAMAN_ELEHANCE = {
	{ "Head", 227021, "Face of The Five Thunders", "Quest 'Saving the Best for Last'" .. T05 },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 227003, "Pauldrons of The Five Thunders", "Tier 0.5 quest" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 227024, "Chain of The Five Thunders", "Tier 0.5 quest" },
	{ "Wrist", 227017, "Bands of The Five Thunders", "Tier 0.5 quest" },
	{ "Hands", 227006, "Gauntlets of The Five Thunders", "Tier 0.5 quest" },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 237815, "Sentinel's Silk Leggings", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 237820, "Outrider's Silk Leggings", "Warsong Outriders - Exalted", "BiS", nil, "H" },
	{ "Feet", 227007, "Slippers of The Five Thunders", "Tier 0.5 quest" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Trinkets", 12930, "Briarwood Reed", "Jed Runewatcher - Upper Blackrock Spire" },
	{ "Main Hand", 20069, "Ironbark Staff", "League of Arathor - Exalted", "BiS", "2H", "A" },
	{ "Main Hand", 12592, "Blackblade of Shahram", "General Drakkisath - Upper Blackrock Spire", "BiS", "2H", "H" },
	{ "Ranged", 23199, "Totem of the Storm", "World drop / Auction House" },
}
local MAGE_FROSTFIRE = {
	{ "Head", 22267, "Spellweaver's Turban", "General Drakkisath - Upper Blackrock Spire" },
	{ "Neck", 22403, "Nacreous Shell Necklace", "Cannon Master Willey - Stratholme" },
	{ "Shoulders", 19050, "Mantle of the Timbermaw", "Tailoring 290" },
	{ "Back", 272411, "Arcanoweave Cloak", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Chest", 14152, "Robe of the Archmage", "Tailoring" },
	{ "Wrist", 19595, "Dryad's Wrist Bindings", "Warsong Gulch - Exalted" },
	{ "Hands", 14146, "Gloves of Spell Mastery", "Tailoring 295 - BoE, Auction House" },
	{ "Waist", 18405, "Belt of the Archmage", "Tailoring 295 - BoE, Auction House" },
	{ "Legs", 237815, "Sentinel's Silk Leggings", "Silverwing Sentinels - Exalted", "BiS", nil, "A" },
	{ "Legs", 237820, "Outrider's Silk Leggings", "Warsong Outriders - Exalted", "BiS", nil, "H" },
	{ "Feet", 22231, "Kayser's Boots of Precision", "War Master Voone - Lower Blackrock Spire" },
	{ "Rings", 272406, "Channeler's Ring", PIX .. " - 75 Tarnished Undermine Real" },
	{ "Rings", 19325, "Don Julio's Band", "Alterac Valley - Exalted" },
	{ "Trinkets", 13213, "Smolderweb's Eye", "Mother Smolderweb - Lower Blackrock Spire" },
	{ "Trinkets", 272438, "Weakness Analyzer", PIX .. " - 125 Tarnished Undermine Real" },
	{ "Main Hand", 944, "Elemental Mage Staff", "World drop / Auction House", nil, "2H" },
	{ "Ranged", 19108, "Wand of Biting Cold", "Quest 'Hero of the Stormpike' / 'Hero of the Frostwolf' - Alterac Valley" },
}
local KL_NOTE = "Hybrid build. Gear, enchants and talents from Kami Labs."
local KL_NO_STATS = "Kami Labs has not published a stat priority for this build."
local ARCANUM_RAPIDITY = I(18329, "Arcanum of Rapidity")
local CLOAK_MINOR_AGI  = S(13419, "Enchant Cloak - Minor Agility")
local GLOVE_HEAL       = S(25079, "Enchant Gloves - Healing Power")
local BOOT_GREATER_AGI = S(20023, "Enchant Boots - Greater Agility")
local HYBRID_TANK_ENCH = En({
	{ "Neck", S(1249060, "Enchant Necklace - Deflection") }, { "Back", S(20015, "Enchant Cloak - Superior Defense") },
	{ "Chest", CHEST_STATS }, { "Wrist", WRIST_AGI }, { "Hands", S(25080, "Enchant Gloves - Superior Agility") },
	{ "Feet", BOOT_GREATER_AGI }, { "One-hand weapon", S(23800, "Enchant Weapon - Agility") },
	{ "Off Hand", S(20017, "Enchant Shield - Greater Stamina") },
})
local PAL_SHOCK_ENCH = En({
	{ "Head", ARCANUM_RAPIDITY }, { "Neck", NECK_SP }, { "Back", CLOAK_MINOR_AGI }, { "Chest", CHEST_STATS },
	{ "Wrist", S(20010, "Enchant Bracer - Superior Strength"), WRIST_SP },
	{ "Hands", S(1248640, "Enchant Gloves - Superior Strength") }, { "Legs", ARCANUM_RAPIDITY },
	{ "Feet", BOOT_GREATER_AGI, KIT }, { "Two-hand weapon", TWOH_MSP, WEP_CRUSADER },
})
local PRIEST_SMITE_ENCH = En({
	{ "Neck", NECK_SP }, { "Chest", CHEST_MINT }, { "Wrist", WRIST_HEAL }, { "Hands", GLOVE_HEAL },
	{ "Feet", S(20024, "Enchant Boots - Spirit") }, { "One-hand weapon", S(22749, "Enchant Weapon - Spell Power") },
})
local SHAMAN_ELEHANCE_ENCH = En({
	{ "Neck", NECK_SP }, { "Back", CLOAK_MINOR_AGI }, { "Chest", CHEST_MINT }, { "Wrist", WRIST_HEAL },
	{ "Hands", GLOVE_HEAL }, { "Feet", BOOT_GREATER_AGI }, { "Two-hand weapon", TWOH_MSP },
})
local MAGE_FROSTFIRE_ENCH = En({
	{ "Neck", NECK_SP }, { "Chest", CHEST_MINT }, { "Wrist", WRIST_HEAL },
	{ "Hands", S(25074, "Enchant Gloves - Frost Power") }, { "Two-hand weapon", TWOH_MSP },
})

---------------------------------------------------------------------------
-- Registry
---------------------------------------------------------------------------
local function Spec(key, name, icon, role, gear, stats, enchants, raid, note)
	D.spec[key] = {
		gear = Gear(gear), stats = stats, enchants = enchants or {}, consumables = C[role] or {},
		consumableNote = CONS_NOTE, raid = raid, note = note, role = role,
	}
	return { key = key, name = name, icon = icon, role = role }
end
local function Stats(priority, lines) return { priority = priority or {}, lines = lines or {} } end
local NOT_PUBLISHED = "Wowhead has not published an enchant list for this spec yet."

D.spec = D.spec or {}

D.classes = {
	{ token = "DRUID", name = "Druid", specs = {
		Spec("DRUID_BAL", "Balance", "Interface\\Icons\\Spell_Nature_StarFall", "caster", DRUID_BAL,
			Stats({ "Spell Power", "Hit", "Critical Strike" }, { "Wowhead has not published a full priority yet." }), BAL_ENCH,
			Raid("GROVE_BAL")),
		Spec("DRUID_FERAL", "Feral (Cat)", "Interface\\Icons\\Ability_Druid_CatForm", "physical", DRUID_FERAL,
			Stats({ "Strength and Agility" }, { "Strength and Agility are the core stats for Feral DPS." }), FERAL_ENCH,
			Raid("GROVE_FERAL")),
		Spec("DRUID_TANK", "Feral (Bear)", "Interface\\Icons\\Ability_Racial_BearForm", "tank", DRUID_TANK,
			Stats({ "Stamina", "Armor", "Hit (rings and neck)" }, { "Stamina matters most for tanking; bonus armor adds a lot of defense." }), FERAL_ENCH,
			Raid("GROVE_TANK"), "Enchants shown are the Feral (Cat) list."),
		Spec("DRUID_RESTO", "Restoration", "Interface\\Icons\\Spell_Nature_HealingTouch", "healer", DRUID_RESTO,
			Stats({ "Healing Power", "Mana stats (Spirit, Intellect, mp5)" }, { "Mana stats count a bit more than usual because Reflection was buffed." }), DRESTO_ENCH,
			Raid("GROVE_RESTO")),
	} },
	{ token = "HUNTER", name = "Hunter", specs = {
		Spec("HUNTER_BM", "Beast Mastery", "Interface\\Icons\\Ability_Hunter_BeastTaming", "hunter", HUNTER_BM, HUNTER_STATS, PHYS_ENCH, Raid("WILDSTALKER"), NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("HUNTER_MM", "Marksmanship", "Interface\\Icons\\Ability_Marksmanship", "hunter", HUNTER_MM, HUNTER_STATS, PHYS_ENCH, Raid("WILDSTALKER"), NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("HUNTER_SV", "Survival", "Interface\\Icons\\Ability_Hunter_SwiftStrike", "hunter", HUNTER_SV, HUNTER_STATS, PHYS_ENCH, Raid("WILDSTALKER"), NOT_PUBLISHED .. " Showing the general physical list."),
	} },
	{ token = "MAGE", name = "Mage", specs = {
		Spec("MAGE_ARCANE", "Arcane", "Interface\\Icons\\Spell_Holy_MagicalSentry", "caster", MAGE_BASE, MAGE_STATS, MAGE_ENCH, MAGE_RAID),
		Spec("MAGE_FIRE", "Fire", "Interface\\Icons\\Spell_Fire_FireBolt02", "caster", MAGE_FIRE, MAGE_STATS, MAGE_ENCH, MAGE_RAID),
		Spec("MAGE_FROST", "Frost", "Interface\\Icons\\Spell_Frost_FrostBolt02", "caster", MAGE_FROST, MAGE_STATS, MAGE_ENCH, MAGE_RAID),
		Spec("MAGE_FROSTFIRE", "Frostfire", "Interface\\Icons\\Spell_Fire_Fireball02", "caster", MAGE_FROSTFIRE,
			Stats(nil, { "Spell hit cap: 17%", KL_NO_STATS }), MAGE_FROSTFIRE_ENCH, MAGE_RAID, KL_NOTE),
	} },
	{ token = "PALADIN", name = "Paladin", specs = {
		Spec("PALADIN_HOLY", "Holy", "Interface\\Icons\\Spell_Holy_HolyBolt", "healer", PAL_HOLY,
			Stats({ "Healing Power", "Intellect", "Spirit / mp5" }, { "Wowhead has not published a full priority yet." }), PAL_HOLY_ENCH, Raid("JUSTICE_HOLY")),
		Spec("PALADIN_PROT", "Protection", "Interface\\Icons\\Spell_Holy_DevotionAura", "tank", PAL_PROT,
			Stats(TANK_CAPS, { "Spell hit cap: 17%" }), PAL_PROT_ENCH, Raid("JUSTICE_PROT")),
		Spec("PALADIN_RET", "Retribution", "Interface\\Icons\\Spell_Holy_AuraOfLight", "physical", PAL_RET,
			Stats(PAL_CAPS, { "Wowhead lists caps, not a ranked priority." }), PHYS_ENCH, Raid("JUSTICE_RET"), NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("PALADIN_SHOCK", "Shockadin", "Interface\\Icons\\Spell_Holy_SearingLight", "caster", PAL_SHOCK,
			Stats(PAL_CAPS, { KL_NO_STATS }), PAL_SHOCK_ENCH, Raid("JUSTICE_HOLY"), KL_NOTE),
		Spec("PALADIN_HOLYPROT", "Holy-Prot", "Interface\\Icons\\Spell_Holy_SealOfProtection", "tank", PAL_HOLYPROT,
			Stats(TANK_CAPS, { KL_NO_STATS }), HYBRID_TANK_ENCH, Raid("JUSTICE_PROT"), KL_NOTE),
		Spec("PALADIN_RETPROT", "Ret-Prot", "Interface\\Icons\\Spell_Holy_SealOfFury", "tank", PAL_RETPROT,
			Stats(TANK_CAPS, { KL_NO_STATS }), HYBRID_TANK_ENCH, Raid("JUSTICE_PROT"), KL_NOTE),
	} },
	{ token = "PRIEST", name = "Priest", specs = {
		Spec("PRIEST_DISC", "Discipline", "Interface\\Icons\\Spell_Holy_WordFortitude", "healer", PRIEST_DISC,
			Stats({ "Set bonuses", "Healing Power", "Intellect and Spirit", "Critical Strike", "Stamina" }, { "Hit gives little benefit." }), HEAL_ENCH, PRIEST_RAID,
			"Enchants shown are the Holy Priest list."),
		Spec("PRIEST_HOLY", "Holy", "Interface\\Icons\\Spell_Holy_GuardianSpirit", "healer", PRIEST_HOLY,
			Stats({ "Healing Power", "Intellect", "Spirit", "mp5", "Critical Strike" }), HEAL_ENCH, PRIEST_RAID),
		Spec("PRIEST_SHADOW", "Shadow", "Interface\\Icons\\Spell_Shadow_ShadowWordPain", "caster", PRIEST_SHADOW,
			Stats({ "Spell Power / Shadow Damage", "Hit and Critical Strike", "Intellect", "Spirit / mp5" }, { "17% hit is a long-term goal." }), SHADOW_ENCH, PRIEST_DPS_RAID),
		Spec("PRIEST_SMITE", "Smite", "Interface\\Icons\\Spell_Holy_HolySmite", "caster", PRIEST_SMITE,
			Stats(nil, { "Spell hit cap: 17%", KL_NO_STATS }), PRIEST_SMITE_ENCH, PRIEST_DPS_RAID, KL_NOTE),
	} },
	{ token = "ROGUE", name = "Rogue", specs = {
		Spec("ROGUE_ASSA", "Assassination", "Interface\\Icons\\Ability_Rogue_Eviscerate", "physical", ROGUE_COMBAT,
			Stats(nil, { "Hit matters on cloaks and belts (Assassin's Waistguard gives 2%)." }), PHYS_ENCH, ROGUE_RAID,
			"Wowhead has no Assassination list yet. Showing the Combat list."),
		Spec("ROGUE_COMBAT", "Combat", "Interface\\Icons\\Ability_BackStab", "physical", ROGUE_COMBAT,
			Stats(nil, { "Hit matters on cloaks and belts (Assassin's Waistguard gives 2%)." }), PHYS_ENCH, ROGUE_RAID),
		Spec("ROGUE_SUB", "Subtlety", "Interface\\Icons\\Ability_Stealth", "physical", ROGUE_SUB,
			Stats(nil, { "A slow main hand is preferred, except Felstriker because of its proc." }), PHYS_ENCH, ROGUE_RAID),
	} },
	{ token = "SHAMAN", name = "Shaman", specs = {
		Spec("SHAMAN_ELE", "Elemental", "Interface\\Icons\\Spell_Nature_Lightning", "caster", SHAMAN_ELE,
			Stats({ "Hit (to 17%)", "Spell Power" }), MAGE_ENCH, Raid("SPIRIT_ELE"),
			NOT_PUBLISHED .. " Showing the general caster list."),
		Spec("SHAMAN_ENH", "Enhancement", "Interface\\Icons\\Spell_Nature_LightningShield", "physical", SHAMAN_ENH,
			Stats({ "Hit (to 8%)" }, { "Keep hit at 8%." }), PHYS_ENCH, Raid("SPIRIT_ENH"), NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("SHAMAN_RESTO", "Restoration", "Interface\\Icons\\Spell_Nature_MagicImmunity", "healer", SHAMAN_RESTO,
			Stats({ "Healing Power", "Critical Strike", "Haste", "Spirit", "mp5" }, { "Rough estimate that may change." }), HEAL_ENCH,
			Raid("SPIRIT_RESTO"), NOT_PUBLISHED .. " Showing the general healer list."),
		Spec("SHAMAN_ELEHANCE", "Elehance", "Interface\\Icons\\Spell_Nature_ChainLightning", "caster", SHAMAN_ELEHANCE,
			Stats(nil, { "Spell hit cap: 17%", KL_NO_STATS }), SHAMAN_ELEHANCE_ENCH, Raid("SPIRIT_ELE"), KL_NOTE),
	} },
	{ token = "WARLOCK", name = "Warlock", specs = {} },
	{ token = "WARRIOR", name = "Warrior", specs = {
		Spec("WARRIOR_ARMS", "Arms", "Interface\\Icons\\Ability_Warrior_SavageBlow", "physical", WARRIOR_ARMS,
			Stats({ "Hit (to 8%)", "Expertise" }), PHYS_ENCH, Raid("GLORY_DPS"), NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("WARRIOR_FURY", "Fury", "Interface\\Icons\\Ability_Warrior_InnerRage", "physical", WARRIOR_FURY,
			Stats({ "Hit (to 8%)", "Expertise" }, { "Hit on wrists and feet loses value above the cap." }), PHYS_ENCH, Raid("GLORY_DPS"),
			NOT_PUBLISHED .. " Showing the general physical list."),
		Spec("WARRIOR_PROT", "Protection", "Interface\\Icons\\Ability_Warrior_DefensiveStance", "tank", WARRIOR_PROT,
			Stats(TANK_CAPS, { "A balanced set maximizes Hit and Expertise; trade Defense against threat." }), PAL_PROT_ENCH, Raid("GLORY_TANK"),
			NOT_PUBLISHED .. " Showing the Protection Paladin list."),
		Spec("WARRIOR_FURYPROT", "Fury-Prot", "Interface\\Icons\\INV_Shield_05", "tank", WARRIOR_FURYPROT,
			Stats(TANK_CAPS, { KL_NO_STATS }), HYBRID_TANK_ENCH, Raid("GLORY_TANK"), KL_NOTE),
	} },
}

-- Warlock specs come from Data.lua (the most detailed lists)
local WL = { { "WARLOCK_AFF", "AFF" }, { "WARLOCK_DEMO_S", "DEMO_S" }, { "WARLOCK_DEMO_F", "DEMO_F" }, { "WARLOCK_DESTRO", "DESTRO" } }
for _, c in ipairs(D.classes) do
	if c.token == "WARLOCK" then
		for _, pair in ipairs(WL) do
			local full, short = pair[1], pair[2]
			local s
			for _, x in ipairs(D.specs) do if x.key == short then s = x end end
			D.spec[full] = {
				gear = D.preraid[short], stats = D.stats[short], enchants = D.enchants[short],
				consumables = D.consumables[short], consumableNote = D.consumableNote, raid = D.raid,
				role = "caster", enchantNote = D.enchantNote,
			}
			c.specs[#c.specs + 1] = { key = full, name = s.name, icon = s.icon, role = "caster" }
		end
	end
end

-- Lookups
D.classByToken = {}
D.specInfo = {}
for _, c in ipairs(D.classes) do
	D.classByToken[c.token] = c
	for _, s in ipairs(c.specs) do
		s.class = c.token
		D.specInfo[s.key] = s
	end
end

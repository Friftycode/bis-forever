local _, ns = ...
local L = ns.L

local C = {}
ns.C = C

C.TEX = {
	WHITE = "Interface\\Buttons\\WHITE8X8",
	BAR = "Interface\\TargetingFrame\\UI-StatusBar",
	STAR = "Interface\\COMMON\\FavoritesIcon",
	QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark",
	CLASSES = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes",
	ICON_BORDER = "Interface\\Common\\WhiteIconFrame",
	CHECK = "Interface\\RaidFrame\\ReadyCheck-Ready",
	MINIMAP_ICON = "Interface\\Icons\\INV_Misc_Book_09",
	MAP_PIN = "Interface\\Minimap\\Tracking\\None",
	LINK = "Interface\\Icons\\INV_Misc_Note_01",
}

C.COLOR = {
	bg = { 0.08, 0.07, 0.11 },
	panel = { 0.11, 0.09, 0.16 },
	row = { 0.10, 0.09, 0.14 },
	rowAlt = { 0.13, 0.11, 0.18 },
	head = { 0.13, 0.11, 0.18 },
	well = { 0.06, 0.05, 0.09 },
	pill = { 0.16, 0.13, 0.22 },
	border = { 0.29, 0.24, 0.39 },
	line = { 0.17, 0.15, 0.22 },
	gold = { 0.95, 0.76, 0.31 },
	text = { 0.91, 0.90, 0.94 },
	muted = { 0.66, 0.64, 0.72 },
	faint = { 0.46, 0.44, 0.53 },
	bis = { 1, 0.60, 0.24 },
	real = { 0.29, 0.88, 0.29 },
	alt = { 0.72, 0.70, 0.78 },
	bad = { 1, 0.42, 0.42 },
	info = { 0.62, 0.83, 1 },
	accent = { 0.58, 0.51, 0.79 },
	epic = { 0.78, 0.49, 1 },
	rare = { 0.30, 0.64, 1 },
	danger = { 0.45, 0.12, 0.12 },
}

local COLOR = C.COLOR
C.TAGS = {
	BiS = { COLOR.bis, L.TAG_BIS },
	Realistic = { COLOR.real, L.TAG_REALISTIC },
	Alt = { COLOR.alt, L.TAG_OPTION },
	Tier = { COLOR.epic, L.TAG_TIER },
	Crafted = { COLOR.rare, L.TAG_CRAFTED },
	Onyxia = { COLOR.epic, L.TAG_ONYXIA },
	Best = { COLOR.bis, L.TAG_BEST },
	Second = { COLOR.alt, L.TAG_SECOND },
}

-- How good the worn item is: green is on the list, yellow is a stopgap, red needs an upgrade.
C.WORN = {
	BiS = { 0.20, 0.90, 0.30 },
	Realistic = { 0.20, 0.90, 0.30 },
	Alt = { 0.95, 0.80, 0.20 },
	upgrade = { 0.90, 0.18, 0.18 },
	empty = { 0.90, 0.18, 0.18 },
	skip = COLOR.line,
}

C.OWN = {
	equipped = { L.EQUIPPED, COLOR.real, L.OWN_EQUIPPED },
	bags = { L.IN_BAGS, COLOR.gold, L.OWN_BAGS },
	bank = { L.IN_BANK, COLOR.info, L.OWN_BANK },
	missing = { L.NOT_YET, COLOR.faint, L.OWN_MISSING },
}

C.SOURCE_ICONS = {
	craft = "Interface\\Icons\\Trade_Tailoring",
	smith = "Interface\\Icons\\Trade_BlackSmithing",
	quest = "Interface\\GossipFrame\\AvailableQuestIcon",
	vendor = "Interface\\Icons\\INV_Misc_Coin_02",
	rep = "Interface\\Icons\\INV_Misc_Token_ArgentDawn",
	world = "Interface\\Icons\\INV_Misc_Coin_01",
	pvp = "Interface\\Icons\\INV_BannerPVP_02",
	drop = "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01",
}

-- Items bought with something other than gold
C.CURRENCIES = {
	{ pattern = "(%d+) Tarnished Undermine Real", short = "%d Undermine Reals", how = "CURRENCY_REALS" },
	{ pattern = "(%d+) Prize Tickets", short = "%d Prize Tickets", how = "CURRENCY_TICKETS" },
}

C.SOURCE_PATTERNS = {
	{ "smith", { "Blacksmithing" } },
	{ "craft", { "Tailoring", "Leatherworking", "Enchanting" } },
	{ "quest", { "[Qq]uest" } },
	{ "pvp", { "Alterac Valley", "Warsong", "Silverwing", "PvP" } },
	{ "rep", { "Exalted", "Revered", "Honored", "Friendly" } },
	{ "vendor", { "Pix Xizzix", "[Vv]endor", "Tickets" } },
	{ "world", { "World drop", "Auction" } },
}

C.CLASS_COORDS = CLASS_ICON_TCOORDS or {
	WARRIOR = { 0, 0.25, 0, 0.25 },
	MAGE = { 0.25, 0.49609375, 0, 0.25 },
	ROGUE = { 0.49609375, 0.7421875, 0, 0.25 },
	DRUID = { 0.7421875, 0.98828125, 0, 0.25 },
	HUNTER = { 0, 0.25, 0.25, 0.5 },
	SHAMAN = { 0.25, 0.49609375, 0.25, 0.5 },
	PRIEST = { 0.49609375, 0.7421875, 0.25, 0.5 },
	WARLOCK = { 0.7421875, 0.98828125, 0.25, 0.5 },
	PALADIN = { 0, 0.25, 0.5, 0.75 },
}

C.CLASS_COLORS = {
	DRUID = { 1, 0.49, 0.04 },
	HUNTER = { 0.67, 0.83, 0.45 },
	MAGE = { 0.25, 0.78, 0.92 },
	PALADIN = { 0.96, 0.55, 0.73 },
	PRIEST = { 1, 1, 1 },
	ROGUE = { 1, 0.96, 0.41 },
	SHAMAN = { 0, 0.44, 0.87 },
	WARLOCK = { 0.53, 0.53, 0.93 },
	WARRIOR = { 0.78, 0.61, 0.43 },
}

C.ROLE_NAMES = {
	caster = L.ROLE_CASTER,
	healer = L.ROLE_HEALER,
	physical = L.ROLE_PHYSICAL,
	hunter = L.ROLE_HUNTER,
	tank = L.ROLE_TANK,
}

C.DOLL = {
	{ 1, "HeadSlot" }, { 7, "LegsSlot" },
	{ 2, "NeckSlot" }, { 8, "FeetSlot" },
	{ 3, "ShoulderSlot" }, { 11, "Finger0Slot" },
	{ 15, "BackSlot" }, { 12, "Finger1Slot" },
	{ 5, "ChestSlot" }, { 13, "Trinket0Slot" },
	{ 9, "WristSlot" }, { 14, "Trinket1Slot" },
	{ 10, "HandsSlot" }, { 16, "MainHandSlot" },
	{ 6, "WaistSlot" }, { 17, "SecondaryHandSlot" },
	{ 18, "RangedSlot" },
}

C.SLOT_ORDER = {
	"Head", "Neck", "Shoulders", "Back", "Chest", "Wrist", "Hands", "Waist", "Legs", "Feet",
	"Rings", "Trinkets", "Main Hand", "Off Hand", "Ranged", "Wand", "Raid", "Other",
}

C.ENCHANT_SLOTS = {
	Head = 1, Neck = 2, Shoulders = 3, Back = 15, Chest = 5, Wrist = 9, Hands = 10, Legs = 7, Feet = 8,
	["One-hand weapon"] = 16, ["Two-hand weapon"] = 16, ["Off Hand"] = 17,
}

C.SPELL_SCHOOL = {
	WARLOCK_DEMO_F = 3, WARLOCK_DESTRO = 3, MAGE_FIRE = 3, MAGE_FROST = 5, MAGE_ARCANE = 7, DRUID_BAL = 4, SHAMAN_ELE = 4,
	MAGE_FROSTFIRE = 3, SHAMAN_ELEHANCE = 4, PRIEST_SMITE = 2, PALADIN_SHOCK = 2,
}
C.DEFAULT_SCHOOL = 6
C.SCHOOL_NAMES = {
	[2] = L.SCHOOL_HOLY, [3] = L.SCHOOL_FIRE, [4] = L.SCHOOL_NATURE,
	[5] = L.SCHOOL_FROST, [6] = L.SCHOOL_SHADOW, [7] = L.SCHOOL_ARCANE,
}

C.SPELL_HIT_CAP = 17
C.MELEE_HIT_CAP = 8
C.UNDO_SECONDS = 8
C.REFRESH_DELAY = 0.25
C.FIRST_TALENT_LEVEL = 10
C.TALENT_POINTS = 51

C.TALENT_KINDS = {
	{ key = "lev", label = L.KIND_LEV },
	{ key = "dun", label = L.KIND_DUN },
	{ key = "raid", label = L.KIND_RAID },
	{ key = "pvp", label = L.KIND_PVP },
}

C.WINDOW = { width = 880, height = 724, listTop = 162, listBottom = 46, dollWidth = 124, barHeight = 40 }
C.CHAT_PREFIX = "|cff9482c9BiS Forever|r: "

C.LINKS = {
	curseforge = "https://www.curseforge.com/wow/addons/bis-forever-gear-guide",
	github = "https://github.com/Friftycode/bis-forever",
	issues = "https://github.com/Friftycode/bis-forever/issues",
}

local _, ns = ...

local DB = {}
ns.DB = DB

local ACCOUNT_DEFAULTS = {
	scale = 1,
	minimap = {},
}

local CHARACTER_DEFAULTS = {
	tab = "gear",
	phase = "pre",
	showAlt = false,
	hideOwned = false,
	wishlist = {},
	bank = {},
	talentKind = {},
	talentVariant = {},
}

local function ApplyDefaults(target, defaults)
	for key, value in pairs(defaults) do
		if target[key] == nil then
			target[key] = type(value) == "table" and {} or value
		end
		if type(value) == "table" and type(target[key]) == "table" then
			ApplyDefaults(target[key], value)
		end
	end
	return target
end

function DB.Init()
	ForeverBiSDB = ApplyDefaults(ForeverBiSDB or {}, ACCOUNT_DEFAULTS)
	ForeverBiSCharDB = ApplyDefaults(ForeverBiSCharDB or {}, CHARACTER_DEFAULTS)
	ns.account = ForeverBiSDB
	ns.char = ForeverBiSCharDB
	ns.char.search = ""
	if ns.char.tab == "raid" then
		ns.char.tab = "gear"
		ns.char.phase = "t1"
	end
end

function DB.EnsureSpec()
	local char = ns.char
	local data = ns.Data
	if data.specInfo[char.spec or ""] then return end
	local class = data.classByToken[ns.U.PlayerClass()] or data.classes[1]
	char.spec = class.specs[1].key
end

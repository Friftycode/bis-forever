local _, ns = ...
local C = ns.C

local U = {}
ns.U = U

local format = string.format
local pcall, type, tostring = pcall, type, tostring

local C_Item = C_Item
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetItemIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local RequestItem = (C_Item and C_Item.RequestLoadItemDataByID) or function() end
local GetSpellIcon = (C_Spell and C_Spell.GetSpellTexture) or GetSpellTexture

U.GetItemInfo = GetItemInfo
U.RequestItem = RequestItem

function U.Hex(c)
	return format("%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255)
end

function U.Color(c, text)
	return "|cff" .. U.Hex(c) .. tostring(text) .. "|r"
end

function U.Icon(path, size)
	size = size or 14
	return "|T" .. tostring(path) .. ":" .. size .. ":" .. size .. "|t"
end

function U.ClassIcon(token, size)
	local c = C.CLASS_COORDS[token]
	if not c then return "" end
	size = size or 16
	return format("|T%s:%d:%d:0:0:256:256:%d:%d:%d:%d|t", C.TEX.CLASSES, size, size, c[1] * 256, c[2] * 256, c[3] * 256, c[4] * 256)
end

function U.ClassColor(token)
	local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
	if c then return { c.r, c.g, c.b } end
	return C.CLASS_COLORS[token] or C.COLOR.gold
end

function U.Print(text)
	print(C.CHAT_PREFIX .. text)
end

function U.Sound(kit)
	if PlaySound and SOUNDKIT and SOUNDKIT[kit] then pcall(PlaySound, SOUNDKIT[kit]) end
end

function U.SafeNumber(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, value = pcall(fn, ...)
	if ok and type(value) == "number" then return value end
end

function U.PlayerClass()
	return select(2, UnitClass("player"))
end

function U.PlayerFaction()
	return UnitFactionGroup("player") == "Horde" and "H" or "A"
end

function U.FactionOK(entry)
	return not entry.faction or entry.faction == U.PlayerFaction()
end

function U.SourceType(src)
	src = src or ""
	for _, rule in ipairs(C.SOURCE_PATTERNS) do
		for _, pattern in ipairs(rule[2]) do
			if src:find(pattern) then return rule[1] end
		end
	end
	return "drop"
end

function U.Currency(src)
	if not src then return nil end
	for _, currency in ipairs(C.CURRENCIES) do
		local amount = src:match(currency.pattern)
		if amount then return currency.short:format(tonumber(amount)), currency end
	end
end

function U.SourceIcon(src, size)
	return U.Icon(C.SOURCE_ICONS[U.SourceType(src)], size)
end

function U.ItemName(id, fallback)
	local ok, name = pcall(GetItemInfo, id)
	return (ok and name) or fallback or ("item " .. tostring(id))
end

function U.ItemLink(id)
	local ok, _, link = pcall(GetItemInfo, id)
	return ok and link or nil
end

function U.ItemIcon(id)
	return id and GetItemIcon(id) or nil
end

function U.SpellIcon(id)
	local ok, tex = pcall(GetSpellIcon, id)
	return ok and tex or nil
end

function U.ItemCount(id)
	return U.SafeNumber(GetItemCount, id) or 0
end

function U.QualityRGB(id)
	local ok, _, _, quality = pcall(GetItemInfo, id)
	if not (ok and quality) then return 1, 1, 1 end
	if C_Item and C_Item.GetItemQualityColor then
		local okColor, r, g, b = pcall(C_Item.GetItemQualityColor, quality)
		if okColor and r then return r, g, b end
	end
	local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
	if c then return c.r, c.g, c.b end
	return 1, 1, 1
end

function U.BankCount(id)
	return math.max(0, (U.SafeNumber(GetItemCount, id, true) or 0) - U.ItemCount(id))
end

function U.Equipped(slot)
	return GetInventoryItemID("player", slot)
end

function U.EquippedSet()
	local set = {}
	for slot = 1, 19 do
		local id = U.Equipped(slot)
		if id then set[id] = true end
	end
	return set
end

function U.IsTwoHander()
	local id = U.Equipped(16)
	if not (id and GetItemInfoInstant) then return false end
	local ok, _, _, _, equipLoc = pcall(GetItemInfoInstant, id)
	return ok and equipLoc == "INVTYPE_2HWEAPON"
end

function U.Count(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

function U.Clamp(value, low, high)
	return math.max(low, math.min(high, value))
end

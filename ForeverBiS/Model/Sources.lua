local _, ns = ...

local Sources = {}
ns.Sources = Sources

local cache = {}
local NONE = {}
local NOT_AN_NPC = { "^Quest", "^Several", "[Cc]hest", "Zone drop", "^Drop", "Secret Safe", "^Tier" }

local function Trim(text)
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function StripParens(text)
	return Trim(text:gsub("%s*%b()", ""))
end

local function IsNpc(label)
	for _, pattern in ipairs(NOT_AN_NPC) do
		if label:find(pattern) then return false end
	end
	return true
end

local function SplitNames(label)
	local names = {}
	if not IsNpc(label) then return names end
	for name in label:gmatch("[^/]+") do
		name = Trim(name)
		if name ~= "" then names[#names + 1] = name end
	end
	return names
end

-- Accepts "Boss - Dungeon" and "Vendor, Zone - price"
local function Parse(src)
	local npcPart, placePart = src:match("^(.-) %- (.+)$")
	if not npcPart then return nil end
	local npc, zone = npcPart:match("^(.-), (.+)$")
	if npc then npcPart, placePart = npc, zone end
	placePart = StripParens(placePart)
	local data = ns.Data
	local key = data.placeAlias[placePart] or placePart
	local place = data.places[key]
	if not place then return nil end
	local label = StripParens(npcPart)
	return {
		names = SplitNames(label),
		label = label,
		place = place,
		placeName = key,
		wing = placePart ~= key and placePart or nil,
	}
end

function Sources.Resolve(src)
	if type(src) ~= "string" then return nil end
	local result = cache[src]
	if result == nil then
		result = Parse(src) or NONE
		cache[src] = result
	end
	if result ~= NONE then return result end
end

function Sources.NpcId(name)
	local db = _G.NpcDB
	if not (db and db.IdsByName) then return nil end
	local ok, ids = pcall(db.IdsByName, name)
	if ok and type(ids) == "table" then return ids[1] end
end

function Sources.HasNpcData()
	return _G.NpcDB ~= nil
end

function Sources.WorldSpawn(id)
	local db = _G.NpcDB
	if not (id and db and db.spawns) then return nil end
	local ok, spawns = pcall(db.spawns, id)
	if not ok or type(spawns) ~= "table" then return nil end
	for area, list in pairs(spawns) do
		local map = ns.Data.areaToMap[area]
		local first = type(list) == "table" and list[1]
		if map and first and first[1] then return map, first[1], first[2] end
	end
end

function Sources.Points(info, npcId)
	local points = {}
	for _, point in ipairs(info.place.pts) do points[#points + 1] = point end
	if info.place.inside or not npcId then return points end
	local map, x, y = Sources.WorldSpawn(npcId)
	if not map then return points end
	return { { map = map, zone = points[1] and points[1].zone or "", x = x, y = y, label = info.names[1] } }
end

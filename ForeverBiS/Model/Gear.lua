local _, ns = ...
local C, U = ns.C, ns.U

local Gear = {}
ns.Gear = Gear

local RANKED = { BiS = true, Realistic = true, Alt = true }

function Gear.Spec()
	return ns.Data.spec[ns.char.spec]
end

function Gear.Info()
	return ns.Data.specInfo[ns.char.spec]
end

function Gear.GroupForInv(spec, inv)
	for _, group in ipairs(spec.gear) do
		for _, slot in ipairs(group.inv) do
			if slot == inv then return group end
		end
	end
end

function Gear.SlotStatus(spec, inv)
	if inv == 17 and U.IsTwoHander() then return "skip" end
	local group = Gear.GroupForInv(spec, inv)
	if not group then return "skip" end
	local id = U.Equipped(inv)
	if not id then return "empty" end
	for _, entry in ipairs(group.items) do
		if entry.id == id then return entry.tag end
	end
	return "upgrade"
end

function Gear.Progress(spec)
	local counts = { BiS = 0, Realistic = 0, Alt = 0, upgrade = 0, total = 0 }
	for _, slot in ipairs(C.DOLL) do
		local status = Gear.SlotStatus(spec, slot[1])
		if status ~= "skip" then
			counts.total = counts.total + 1
			if RANKED[status] then
				counts[status] = counts[status] + 1
			else
				counts.upgrade = counts.upgrade + 1
			end
		end
	end
	counts.good = counts.BiS + counts.Realistic
	return counts
end

function Gear.Matches(entry, query)
	if not query or query == "" then return true end
	query = query:lower()
	local isItem = (entry.kind == nil or entry.kind == "item") and entry.id
	local name = (isItem and U.ItemName(entry.id, entry.name) or entry.name or ""):lower()
	return name:find(query, 1, true) ~= nil or (entry.src or ""):lower():find(query, 1, true) ~= nil
end

function Gear.SpecsWithItem(token, id)
	local class = ns.Data.classByToken[token]
	local result = {}
	if not class then return result end
	for _, info in ipairs(class.specs) do
		for _, group in ipairs(ns.Data.spec[info.key].gear) do
			for _, entry in ipairs(group.items) do
				if entry.id == id and (entry.tag == "BiS" or entry.tag == "Realistic") and U.FactionOK(entry) then
					result[#result + 1] = { spec = info, tag = entry.tag }
					break
				end
			end
		end
	end
	return result
end

local SOURCE_LABELS = {
	craft = "SOURCE_CRAFTED",
	smith = "SOURCE_CRAFTED",
	quest = "SOURCE_QUEST",
	vendor = "SOURCE_VENDOR",
	rep = "SOURCE_REPUTATION",
	pvp = "SOURCE_PVP",
	world = "SOURCE_WORLD",
	drop = "SOURCE_DROP",
}

local function PlaceOf(src)
	local place = src:match(".* %- (.+)$")
	if not place then return nil end
	place = place:gsub("%s*%b()", ""):gsub(",.*$", "")
	place = place:gsub("^%s+", ""):gsub("%s+$", "")
	return place ~= "" and place or nil
end

function Gear.SourceGroup(entry)
	local src = entry.src or ""
	local kind = U.SourceType(src)
	if kind == "drop" then
		local place = PlaceOf(src)
		if place then return "place:" .. place, place end
	end
	if kind == "smith" then kind = "craft" end
	return kind, ns.L[SOURCE_LABELS[kind]]
end

function Gear.SourceGroups(entries)
	local groups, order = {}, {}
	for _, entry in ipairs(entries) do
		local key, label = Gear.SourceGroup(entry)
		if not groups[key] then
			groups[key] = { key = key, label = label, count = 0, place = key:find("^place:") ~= nil }
			order[#order + 1] = groups[key]
		end
		groups[key].count = groups[key].count + 1
	end
	table.sort(order, function(a, b)
		if a.place ~= b.place then return a.place end
		return a.label < b.label
	end)
	return order, groups
end

function Gear.SourceMatches(entry, filter)
	return not filter or Gear.SourceGroup(entry) == filter
end

local _, ns = ...
local C, U = ns.C, ns.U

local Gear = {}
ns.Gear = Gear

local RANKED = { BiS = true, Realistic = true, Alt = true }
local RANK = { BiS = 1, Realistic = 2, Alt = 3, Best = 1, Second = 3, Tier = 1, Crafted = 2, Onyxia = 1 }
-- Budget and raid tags shown with the same marks as the pre-raid list
local STATUS_OF = { Best = "BiS", Second = "Alt", Tier = "BiS", Crafted = "Realistic", Onyxia = "BiS" }
local views = setmetatable({}, { __mode = "k" })
local itemIds
local bankOpen = false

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
		if entry.id == id then return STATUS_OF[entry.tag] or entry.tag end
	end
	if spec.better and spec.better[id] then return "BiS" end
	return "upgrade"
end

local function RaidGroups(spec)
	local tier = spec.raid or ns.Data.raid
	local bySlot = {}
	for _, section in ipairs(tier and tier.sections or {}) do
		for _, entry in ipairs(section.items) do
			if entry.slot then
				bySlot[entry.slot] = bySlot[entry.slot] or {}
				table.insert(bySlot[entry.slot], entry)
			end
		end
	end
	local groups = {}
	for _, group in ipairs(spec.gear) do
		local items = {}
		local raidBest = 0
		for _, entry in ipairs(bySlot[group.slot] or {}) do
			items[#items + 1] = entry
			if entry.tag == "BiS" or entry.tag == "Tier" then raidBest = raidBest + 1 end
		end
		-- Once raid loot fills every BiS place of the slot, the pre-raid picks are shown as options
		local demote = raidBest >= #group.inv
		for _, entry in ipairs(group.items) do
			if demote and (entry.tag == "BiS" or entry.tag == "Realistic") then
				entry = setmetatable({ tag = "Alt" }, { __index = entry })
			end
			items[#items + 1] = entry
		end
		groups[#groups + 1] = { slot = group.slot, inv = group.inv, hint = group.hint, items = items }
	end
	return groups
end

local function AddIds(set, groups)
	for _, group in ipairs(groups or {}) do
		for _, entry in ipairs(group.items) do set[entry.id] = true end
	end
end

-- The spec as one gear phase sees it: that phase's slot lists, and items known to be better.
function Gear.View(spec, phase)
	if not phase or not phase.field and phase.source == "gear" then return spec end
	views[spec] = views[spec] or {}
	local view = views[spec][phase.key]
	if view then return view end
	local better
	local groups
	if phase.budget then
		groups = spec[phase.field] or {}
		better = {}
		AddIds(better, spec.gear)
		for level = phase.budget + 1, 3 do AddIds(better, spec["budget" .. level]) end
	else
		groups = RaidGroups(spec)
	end
	view = setmetatable({ gear = groups, better = better }, { __index = spec })
	views[spec][phase.key] = view
	return view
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

function Gear.Owned(id, equipped)
	if not id then return nil end
	if equipped and equipped[id] then return "equipped" end
	if U.ItemCount(id) > 0 then return "bags" end
	if U.BankCount(id) > 0 or (ns.char and ns.char.bank and ns.char.bank[id]) then return "bank" end
end

local function CollectIds(node, ids, seen)
	if type(node) ~= "table" or seen[node] then return end
	seen[node] = true
	if type(node.id) == "number" and (node.kind == nil or node.kind == "item") and (node.tag or node.src) then
		ids[node.id] = true
	end
	for _, child in pairs(node) do CollectIds(child, ids, seen) end
end

function Gear.ItemIds()
	if not itemIds then
		itemIds = {}
		CollectIds(ns.Data, itemIds, {})
	end
	return itemIds
end

-- The bank can only be read while it is open, so remember what was there.
function Gear.ScanBank()
	if not (bankOpen and ns.char) then return end
	local bank = {}
	for id in pairs(Gear.ItemIds()) do
		if U.BankCount(id) > 0 then bank[id] = true end
	end
	for id in pairs(ns.char.wishlist or {}) do
		if U.BankCount(id) > 0 then bank[id] = true end
	end
	ns.char.bank = bank
end

local function OwnedCandidates(group, equipped)
	local list = {}
	for _, entry in ipairs(group.items) do
		local rank = RANK[entry.tag]
		if rank and U.FactionOK(entry) and not equipped[entry.id] then
			local where = Gear.Owned(entry.id, equipped)
			if where then list[#list + 1] = { entry = entry, rank = rank, where = where } end
		end
	end
	table.sort(list, function(a, b) return a.rank < b.rank end)
	return list
end

-- Rings and trinkets share one list, so each owned item is offered to one slot only, worst slot first.
function Gear.BetterOwned(spec, inv, equipped)
	local group = Gear.GroupForInv(spec, inv)
	if not group then return nil end
	local slots = {}
	for _, slot in ipairs(group.inv) do
		local status = Gear.SlotStatus(spec, slot)
		if status ~= "skip" then slots[#slots + 1] = { inv = slot, rank = RANK[status] or 9 } end
	end
	table.sort(slots, function(a, b)
		if a.rank ~= b.rank then return a.rank > b.rank end
		return a.inv < b.inv
	end)
	local candidates = OwnedCandidates(group, equipped)
	for i, slot in ipairs(slots) do
		if slot.inv == inv then
			local pick = candidates[i]
			if pick and pick.rank < slot.rank then return pick.entry, pick.where end
			return nil
		end
	end
end

-- The item a slot is meant to have in this view: the best ranked one on its list. Rings and trinkets
-- share one list, so the second slot gets the second best.
function Gear.Target(spec, inv)
	local group = Gear.GroupForInv(spec, inv)
	if not group then return nil end
	local picks, seen = {}, {}
	for i, entry in ipairs(group.items) do
		if RANK[entry.tag] and U.FactionOK(entry) and not seen[entry.id] then
			seen[entry.id] = true
			picks[#picks + 1] = { entry = entry, rank = RANK[entry.tag], at = i }
		end
	end
	table.sort(picks, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		return a.at < b.at
	end)
	for i, slot in ipairs(group.inv) do
		if slot == inv then
			local pick = picks[i] or picks[1]
			return pick and pick.entry
		end
	end
end

ns.Events.On("BANKFRAME_OPENED", function() bankOpen = true; Gear.ScanBank() end)
ns.Events.On("BANKFRAME_CLOSED", function() Gear.ScanBank(); bankOpen = false end)
ns.Events.On("PLAYERBANKSLOTS_CHANGED", Gear.ScanBank)
ns.Events.On("BAG_UPDATE_DELAYED", Gear.ScanBank)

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

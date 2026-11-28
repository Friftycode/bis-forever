local _, ns = ...
local C, U, Events = ns.C, ns.U, ns.Events

local Wishlist = {}
ns.Wishlist = Wishlist

local index
local lastRemoved

local function AddToIndex(entries, slot, spec)
	for _, entry in ipairs(entries) do
		if entry.id and not index[entry.id] then
			index[entry.id] = { entry = entry, slot = slot, spec = spec }
		end
	end
end

local function BuildIndex()
	index = {}
	local data = ns.Data
	local current = data.spec[ns.char.spec]
	if current then
		for _, group in ipairs(current.gear) do AddToIndex(group.items, group.slot, ns.char.spec) end
	end
	for key, spec in pairs(data.spec) do
		for _, group in ipairs(spec.gear) do AddToIndex(group.items, group.slot, key) end
	end
	for _, section in ipairs(data.raid.sections) do AddToIndex(section.items, "Raid", "raid") end
end

function Wishlist.Lookup(id)
	if not index then BuildIndex() end
	return index[id]
end

function Wishlist.ResetIndex()
	index = nil
end

function Wishlist.Has(id)
	return id ~= nil and ns.char ~= nil and ns.char.wishlist[id] ~= nil
end

function Wishlist.Count()
	return U.Count(ns.char.wishlist)
end

function Wishlist.Toggle(id)
	if not id then return end
	local list = ns.char.wishlist
	if list[id] then
		lastRemoved = { id = id, data = list[id], at = GetTime() }
		list[id] = nil
		U.Sound("IG_MAINMENU_OPTION_CHECKBOX_OFF")
	else
		list[id] = { spec = ns.char.spec, added = time() }
		lastRemoved = nil
		U.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON")
	end
	Events.Fire("WISHLIST_CHANGED", id)
end

function Wishlist.LastRemoved()
	if lastRemoved and GetTime() - lastRemoved.at < C.UNDO_SECONDS then return lastRemoved end
end

function Wishlist.Undo()
	if not lastRemoved then return end
	ns.char.wishlist[lastRemoved.id] = lastRemoved.data
	lastRemoved = nil
	Events.Fire("WISHLIST_CHANGED")
end

function Wishlist.State(id, equipped)
	if equipped[id] then return "equipped" end
	if U.ItemCount(id) > 0 then return "bags" end
	return "missing"
end

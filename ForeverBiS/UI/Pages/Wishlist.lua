local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U
local List, Gear, Wishlist = ns.List, ns.Gear, ns.Wishlist
local COLOR = C.COLOR

local STATES = {
	equipped = { L.EQUIPPED, COLOR.real },
	bags = { L.IN_BAGS, COLOR.info },
	missing = { L.NOT_YET, COLOR.bis },
}

local SLOT_RANK = {}
for i, slot in ipairs(C.SLOT_ORDER) do SLOT_RANK[slot] = i end

local function Group(ctx)
	local groups, order = {}, {}
	local total, have = 0, 0
	for id in pairs(ctx.char.wishlist) do
		local info = Wishlist.Lookup(id)
		local entry = info and info.entry or { id = id, name = U.ItemName(id) }
		local slot = info and info.slot or L.OTHER
		total = total + 1
		if Wishlist.State(id, ctx.equipped) ~= "missing" then have = have + 1 end
		if Gear.Matches(entry, ctx.query) then
			if not groups[slot] then
				groups[slot] = {}
				order[#order + 1] = slot
			end
			table.insert(groups[slot], entry)
		end
	end
	table.sort(order, function(a, b) return (SLOT_RANK[a] or 99) < (SLOT_RANK[b] or 99) end)
	return groups, order, total, have
end

local function Render(ctx)
	local groups, order, total, have = Group(ctx)
	if total == 0 then return 0, true end
	List.Header(L.WISH_COLLECTED:format(have, total), U.Color(COLOR.muted, L.WISH_SAVED))
	List.Bar(L.WISH_PROGRESS, have / total, L.WISH_LEFT:format(total - have), COLOR.real)
	List.Gap(6)
	local shown = 0
	for _, slot in ipairs(order) do
		List.Header(slot)
		for _, entry in ipairs(groups[slot]) do
			List.Entry(entry, "item", { state = STATES[Wishlist.State(entry.id, ctx.equipped)] })
			shown = shown + 1
		end
		List.Gap(4)
	end
	return shown
end

local function Badge()
	local count = Wishlist.Count()
	return count > 0 and (" (" .. count .. ")") or ""
end

ns.Pages.Register({ key = "wish", label = L.TAB_WISHLIST, order = 2, Render = Render, Badge = Badge })

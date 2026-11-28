local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U
local List, Gear = ns.List, ns.Gear
local COLOR = C.COLOR

local function CountLine(consumable)
	if consumable.kind ~= "item" or not consumable.id then return consumable.value end
	local count = U.ItemCount(consumable.id)
	local have = count > 0 and U.Color(COLOR.real, L.IN_BAGS_COUNT:format(count)) or U.Color(COLOR.bad, L.NONE_IN_BAGS)
	return have .. U.Color(COLOR.muted, "  -  ") .. (consumable.value or "")
end

local function Render(ctx)
	List.Header(L.CONSUMABLES_TITLE, U.Color(COLOR.muted, L.CONSUMABLES_COUNT))
	local shown = 0
	for _, consumable in ipairs(ctx.spec.consumables or {}) do
		if Gear.Matches(consumable, ctx.query) then
			List.Entry(consumable, consumable.kind, { sub = CountLine(consumable), noStar = true })
			shown = shown + 1
		end
	end
	List.Text(ctx.spec.consumableNote or "", COLOR.muted)
	return shown
end

ns.Pages.Register({ key = "cons", label = L.TAB_CONSUMABLES, order = 7, Render = Render })

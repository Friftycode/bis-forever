local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U
local List, Gear = ns.List, ns.Gear
local COLOR = C.COLOR

local function WrongWeapon(slotName)
	local twoHand = U.IsTwoHander()
	return (slotName == "One-hand weapon" and twoHand)
		or (slotName == "Two-hand weapon" and not twoHand)
		or (slotName == "Off Hand" and twoHand)
end

local function State(slotName)
	local inv = C.ENCHANT_SLOTS[slotName]
	if not inv then return nil end
	if WrongWeapon(slotName) then return "wrong" end
	local link = GetInventoryItemLink("player", inv)
	if not link then return "none" end
	local enchant = tonumber(link:match("item:%d+:(%d*)") or "")
	return (enchant and enchant > 0) and "done" or "missing"
end

local STATE_TEXT = {
	wrong = U.Color(COLOR.muted, L.WRONG_WEAPON),
	none = U.Color(COLOR.muted, L.NOTHING_EQUIPPED),
	done = U.Color(COLOR.real, L.ENCHANTED),
	missing = U.Color(COLOR.bad, L.NOT_ENCHANTED),
}

local function Render(ctx)
	local spec = ctx.spec
	if spec.note then List.Text(spec.note, COLOR.muted) end
	if not spec.enchants or #spec.enchants == 0 then
		List.Text(L.NO_ENCHANTS, COLOR.muted)
		return 1
	end
	for _, enchant in ipairs(spec.enchants) do
		if Gear.Matches(enchant.best, ctx.query) or (enchant.alt and Gear.Matches(enchant.alt, ctx.query)) then
			List.Header(enchant.slot, STATE_TEXT[State(enchant.slot)] or "")
			List.Entry(enchant.best, enchant.best.kind, { tag = "Best" })
			if enchant.alt then List.Entry(enchant.alt, enchant.alt.kind, { tag = "Second" }) end
			List.Gap(4)
		end
	end
	if spec.enchantNote then List.Text(spec.enchantNote, COLOR.muted) end
	return 1
end

local function Badge(ctx)
	local missing = 0
	for _, enchant in ipairs(ctx.spec.enchants or {}) do
		if State(enchant.slot) == "missing" then missing = missing + 1 end
	end
	return missing > 0 and (" " .. U.Color(COLOR.bad, "(" .. missing .. ")")) or ""
end

ns.Pages.Register({ key = "ench", label = L.TAB_ENCHANTS, order = 6, Render = Render, Badge = Badge })

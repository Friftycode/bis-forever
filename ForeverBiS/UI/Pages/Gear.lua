local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local List, Gear = ns.List, ns.Gear
local COLOR = C.COLOR

local STATUS = {
	BiS = U.Color(C.WORN.BiS, L.TAG_BIS),
	Realistic = U.Color(C.WORN.Realistic, L.TAG_REALISTIC),
	Alt = U.Color(C.WORN.Alt, L.TAG_OPTION),
	upgrade = U.Color(C.WORN.upgrade, L.STATUS_UPGRADE),
	empty = U.Color(C.WORN.empty, L.STATUS_EMPTY),
	skip = U.Color(COLOR.muted, L.STATUS_SKIP),
}
ns.GearStatusText = STATUS

local function CurrentPhase(ctx)
	return ns.Data.phaseByKey[ctx.char.phase or ""] or ns.Data.phases[1]
end

local function DaysUntil(phase)
	if not phase.opens then return nil end
	local ok, opens = pcall(time, phase.opens)
	if not (ok and opens) then return nil end
	return math.ceil((opens - time()) / 86400)
end

local function OpenStatus(phase, short)
	local days = DaysUntil(phase)
	if not days then return "" end
	if days <= 0 then return short and "" or L.RAID_OPEN end
	if short then return L.DAYS_SHORT:format(days) end
	return L.RAID_OPENS:format(days, days == 1 and L.DAY or L.DAYS)
end

local function SelectPhase(key)
	ns.char.phase = key
	ns.Main.Refresh()
end

local function PhaseEntries(ctx, phase)
	local entries = {}
	for _, group in ipairs(Gear.View(ctx.spec, phase).gear) do
		for _, entry in ipairs(group.items) do
			if U.FactionOK(entry) then entries[#entries + 1] = entry end
		end
	end
	return entries
end

local function SetSource(key)
	ns.char.sourceFilter = key
	ns.Main.Refresh()
end

local function SourceLabel(bar)
	local group = bar.groups and bar.groups[ns.char.sourceFilter or ""]
	return U.Color(COLOR.muted, L.SOURCE .. ":  ") .. (group and group.label or L.SOURCE_ALL)
end

local function SourceMenu(bar)
	return function(_, root)
		root:CreateRadio(L.SOURCE_ALL, function() return ns.char.sourceFilter == nil end, function() SetSource(nil) end)
		local wasPlace = false
		for _, group in ipairs(bar.order or {}) do
			if wasPlace and not group.place then root:CreateDivider() end
			wasPlace = group.place
			root:CreateRadio(group.label .. U.Color(COLOR.faint, "  " .. group.count),
				function() return ns.char.sourceFilter == group.key end,
				function() SetSource(group.key) end)
		end
	end
end

local function CycleSource(bar)
	return function()
		local order = bar.order or {}
		local current = ns.char.sourceFilter
		local index = 0
		for i, group in ipairs(order) do
			if group.key == current then index = i end
		end
		local nextGroup = order[index + 1]
		SetSource(nextGroup and nextGroup.key or nil)
	end
end

-- Phases with the same `tab` share one button (Pre-raid budget); the last level picked is kept
local function TabPhases(tab)
	local list = {}
	for _, phase in ipairs(ns.Data.phases) do
		if phase.tab == tab then list[#list + 1] = phase end
	end
	return list
end

local function BudgetMenu(_, root)
	for _, phase in ipairs(TabPhases("budget")) do
		root:CreateRadio(phase.label, function() return ns.char.phase == phase.key end, function() SelectPhase(phase.key) end)
	end
end

local function CycleBudget()
	local list = TabPhases("budget")
	for i, phase in ipairs(list) do
		if phase.key == ns.char.phase then return SelectPhase((list[i + 1] or list[1]).key) end
	end
	SelectPhase(list[1].key)
end

local function BuildBar(bar)
	bar.buttons = {}
	local previous
	local seen = {}
	for _, phase in ipairs(ns.Data.phases) do
		if not (phase.tab and seen[phase.tab]) then
			local button = W.Button(bar, 96, 30, phase.tabLabel or phase.label)
			if previous then button:SetPoint("LEFT", previous, "RIGHT", 6, 0) else button:SetPoint("LEFT", 0, 0) end
			button.phase = phase
			button.tab = phase.tab
			if phase.tab then
				seen[phase.tab] = true
				button:SetScript("OnClick", function()
					local last = ns.Data.phaseByKey[ns.char.budgetPhase or ""]
					SelectPhase((last and last.tab == phase.tab and last or phase).key)
				end)
			else
				button:SetScript("OnClick", function() SelectPhase(phase.key) end)
			end
			bar.buttons[#bar.buttons + 1] = button
			previous = button
		end
	end
	bar.source = W.Dropdown(bar, 240, SourceMenu(bar), CycleSource(bar))
	bar.source:SetPoint("RIGHT", 0, 0)
	bar.budget = W.Dropdown(bar, 120, BudgetMenu, CycleBudget)
	bar.budget:SetPoint("RIGHT", bar.source, "LEFT", -8, 0)
end

local function UpdateBar(bar, ctx)
	local current = CurrentPhase(ctx)
	if current.tab == "budget" then ctx.char.budgetPhase = current.key end
	for _, button in ipairs(bar.buttons) do
		local phase = button.phase
		W.SetSelected(button, phase == current or (button.tab ~= nil and button.tab == current.tab))
		local status = OpenStatus(phase, true)
		button.text:SetText((phase.tabLabel or phase.label) .. (status ~= "" and U.Color(COLOR.faint, "  " .. status) or ""))
		button:SetWidth(math.max(96, (button.text:GetStringWidth() or 70) + 28))
	end
	bar.budget:SetShown(current.tab == "budget")
	bar.budget:Update(current.label)
	bar.order, bar.groups = Gear.SourceGroups(PhaseEntries(ctx, current))
	if ctx.char.sourceFilter and not bar.groups[ctx.char.sourceFilter] then ctx.char.sourceFilter = nil end
	bar.source:Update(SourceLabel(bar))
end

local function WornText(inv)
	local parts = {}
	for _, slot in ipairs(inv) do
		local id = U.Equipped(slot)
		if id then parts[#parts + 1] = U.Color({ U.QualityRGB(id) }, U.ItemName(id)) end
	end
	if #parts == 0 then return U.Color(COLOR.muted, L.NOTHING_EQUIPPED) end
	return table.concat(parts, ", ")
end

local function VisibleItems(group, ctx)
	local items = {}
	for _, entry in ipairs(group.items) do
		local keep = U.FactionOK(entry) and Gear.Matches(entry, ctx.query) and Gear.SourceMatches(entry, ctx.char.sourceFilter)
		if keep and (entry.tag == "Alt" or entry.tag == "Second") and not ctx.char.showAlt then keep = false end
		if keep and ctx.char.hideOwned and ctx.equipped[entry.id] then keep = false end
		if keep then items[#items + 1] = entry end
	end
	return items
end

-- One short line above the list (Arthur 30.11.2026: less text). Set bonuses and raid notes
-- stay in the data, but are not printed here.
local function PhaseIntro(ctx, phase)
	if phase.budget then
		List.Text(L["BUDGET_" .. phase.budget], COLOR.muted)
	elseif phase.source ~= "gear" then
		local status = OpenStatus(phase)
		List.Text((phase.raids or phase.label) .. (status ~= "" and U.Color(COLOR.faint, "   " .. status) or ""), COLOR.muted)
	end
	List.Gap(4)
end

local function Render(ctx)
	local phase = CurrentPhase(ctx)
	local view = Gear.View(ctx.spec, phase)
	local shown = 0
	PhaseIntro(ctx, phase)
	for _, group in ipairs(view.gear) do
		local items = VisibleItems(group, ctx)
		if #items > 0 then
			List.Anchor(group.slot)
			local status = Gear.SlotStatus(view, group.inv[1])
			List.Header(group.slot, L.YOU_WEAR:format(WornText(group.inv)) .. "   " .. (STATUS[status] or ""))
			if group.hint then List.Text(group.hint, COLOR.muted) end
			for _, entry in ipairs(items) do
				List.Entry(entry, "item", { own = Gear.Owned(entry.id, ctx.equipped) or "missing" })
				shown = shown + 1
			end
			List.Gap(4)
		end
	end
	return shown
end

ns.Pages.Register({
	key = "gear",
	label = L.TAB_GEAR,
	order = 1,
	showDoll = true,
	filterHint = true,
	Render = Render,
	Bar = { Build = BuildBar, Update = UpdateBar },
})

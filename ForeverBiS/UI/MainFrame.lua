local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local List, Gear, Pages, Events = ns.List, ns.Gear, ns.Pages, ns.Events
local COLOR, WINDOW = C.COLOR, C.WINDOW
local DOLL_SLOT = { size = 38, gap = 3, columnGap = 10, top = 26 }

local Main = {}
ns.Main = Main

local frame, scroll, child, doll, emptyState
local dollButtons, tabButtons, pageBars = {}, {}, {}
Main.dollButtons = dollButtons
local refreshQueued = false

local function SpecLabel(info, withRole)
	local label = U.Icon(info.icon, 16) .. " " .. info.name
	if withRole then label = label .. U.Color(COLOR.muted, "  " .. (C.ROLE_NAMES[info.role] or "")) end
	return label
end

local function ClassLabel(class)
	local mine = U.PlayerClass() == class.token
	return U.ClassIcon(class.token) .. " " .. U.Color(U.ClassColor(class.token), class.name) .. (mine and U.Color(COLOR.muted, "  " .. L.YOU) or "")
end

function Main.SelectTab(key)
	ns.char.tab = key
	scroll:SetVerticalScroll(0)
	Main.Refresh()
end

function Main.SelectSpec(key)
	ns.char.spec = key
	if ns.Data.specInfo[key] and ns.Data.specInfo[key].class == U.PlayerClass() then ns.char.mySpec = key end
	ns.Wishlist.ResetIndex()
	scroll:SetVerticalScroll(0)
	Main.Refresh()
end

function Main.SelectClass(token)
	local class = ns.Data.classByToken[token]
	if not (class and class.specs[1]) then return end
	if Gear.Info().class == token then return end
	Main.SelectSpec(class.specs[1].key)
end

local function SelectOwnCharacter()
	local mine = ns.char.mySpec
	if mine and ns.Data.specInfo[mine] then
		Main.SelectSpec(mine)
	else
		Main.SelectClass(U.PlayerClass())
	end
end

local function CycleClass()
	local current = Gear.Info().class
	for i, class in ipairs(ns.Data.classes) do
		if class.token == current then
			Main.SelectClass(ns.Data.classes[i % #ns.Data.classes + 1].token)
			return
		end
	end
end

local function CycleSpec()
	local class = ns.Data.classByToken[Gear.Info().class]
	for i, info in ipairs(class.specs) do
		if info.key == ns.char.spec then
			Main.SelectSpec(class.specs[i % #class.specs + 1].key)
			return
		end
	end
end

local function BuildHeader()
	local head = W.Panel(frame, COLOR.head, COLOR.head)
	head:SetPoint("TOPLEFT", 2, -2)
	head:SetPoint("TOPRIGHT", -2, -2)
	head:SetHeight(58)
	W.Line(head, "BOTTOM")

	frame.portraitRing = CreateFrame("Frame", nil, head, "BackdropTemplate")
	frame.portraitRing:SetSize(42, 42)
	frame.portraitRing:SetPoint("LEFT", 12, 0)
	frame.portrait = frame.portraitRing:CreateTexture(nil, "ARTWORK")
	frame.portrait:SetPoint("TOPLEFT", 3, -3)
	frame.portrait:SetPoint("BOTTOMRIGHT", -3, 3)
	frame.portrait:SetTexture(C.TEX.CLASSES)

	local title = head:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", frame.portraitRing, "TOPRIGHT", 12, -2)
	title:SetText(L.ADDON_TITLE)
	title:SetTextColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	frame.subtitle = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.subtitle:SetPoint("BOTTOMLEFT", frame.portraitRing, "BOTTOMRIGHT", 12, 3)
	W.Selectable(frame.subtitle)

	frame.closeButton = W.CloseButton(head, frame, 30)
	frame.closeButton:SetPoint("TOPRIGHT", head, "TOPRIGHT", -12, -14)
end

local function ClassMenu(_, root)
	root:CreateTitle(L.CLASS)
	for _, class in ipairs(ns.Data.classes) do
		root:CreateRadio(ClassLabel(class),
			function() return Gear.Info().class == class.token end,
			function() Main.SelectClass(class.token) end)
	end
end

local function SpecMenu(_, root)
	local class = ns.Data.classByToken[Gear.Info().class]
	root:CreateTitle(class.name)
	for _, info in ipairs(class.specs) do
		root:CreateRadio(SpecLabel(info, true),
			function() return ns.char.spec == info.key end,
			function() Main.SelectSpec(info.key) end)
	end
end

local function BuildSelectorBar()
	local bar = W.Panel(frame, COLOR.panel, COLOR.line)
	bar:SetPoint("TOPLEFT", 14, -66)
	bar:SetPoint("TOPRIGHT", -14, -66)
	bar:SetHeight(52)

	local classLabel = W.FieldLabel(bar, L.CLASS)
	classLabel:SetPoint("TOPLEFT", 12, -6)
	frame.classDropdown = W.Dropdown(bar, 200, ClassMenu, CycleClass)
	frame.classDropdown:SetPoint("TOPLEFT", classLabel, "BOTTOMLEFT", -2, -4)

	local specLabel = W.FieldLabel(bar, L.SPEC)
	specLabel:SetPoint("TOPLEFT", 232, -6)
	frame.specDropdown = W.Dropdown(bar, 250, SpecMenu, CycleSpec)
	frame.specDropdown:SetPoint("TOPLEFT", specLabel, "BOTTOMLEFT", -2, -4)

	frame.rolePill = W.Pill(bar, 22)
	frame.rolePill:SetPoint("LEFT", frame.specDropdown, "RIGHT", 14, 0)

	frame.mineButton = W.Button(bar, 120, 26, L.MY_CHARACTER)
	frame.mineButton.text:SetFontObject("GameFontHighlightSmall")
	frame.mineButton:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -10, 7)
	frame.mineButton:SetScript("OnClick", SelectOwnCharacter)
	W.SetTooltip(frame.mineButton, "ANCHOR_BOTTOM", L.MY_CHARACTER_TIP)
end

local function BuildToolbar()
	local ok, search = pcall(CreateFrame, "EditBox", "ForeverBiSSearch", frame, "SearchBoxTemplate")
	if not ok then search = CreateFrame("EditBox", "ForeverBiSSearch", frame, "InputBoxTemplate") end
	search:SetSize(240, 22)
	search:SetPoint("TOPLEFT", 22, -130)
	search:SetAutoFocus(false)
	if search.Instructions then search.Instructions:SetText(L.SEARCH_HINT) end
	search:HookScript("OnTextChanged", function(self)
		ns.char.search = self:GetText()
		if frame:IsShown() then
			scroll:SetVerticalScroll(0)
			Main.Refresh()
		end
	end)
	search:SetScript("OnEscapePressed", search.ClearFocus)

	frame.showAlt = W.Check(frame, L.SHOW_OPTIONS, L.SHOW_OPTIONS_TIP, function(on) ns.char.showAlt = on; Main.Refresh() end)
	frame.showAlt:SetPoint("LEFT", search, "RIGHT", 16, 0)
	frame.hideOwned = W.Check(frame, L.HIDE_EQUIPPED, L.HIDE_EQUIPPED_TIP, function(on) ns.char.hideOwned = on; Main.Refresh() end)
	frame.hideOwned:SetPoint("LEFT", frame.showAlt.label, "RIGHT", 14, 0)

	frame.progress = CreateFrame("StatusBar", nil, frame)
	frame.progress:SetSize(230, 8)
	frame.progress:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -146)
	frame.progress:SetStatusBarTexture(C.TEX.WHITE)
	local track = frame.progress:CreateTexture(nil, "BACKGROUND")
	track:SetAllPoints()
	track:SetColorTexture(COLOR.rowAlt[1], COLOR.rowAlt[2], COLOR.rowAlt[3], 1)
	frame.progressText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.progressText:SetPoint("BOTTOMLEFT", frame.progress, "TOPLEFT", 0, 4)
end

-- The column shows what each slot is meant to have: green when it is worn, red when not yet.
local function DollTooltip(button)
	GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
	if button.target then
		GameTooltip:SetItemByID(button.target.id)
	elseif U.Equipped(button.inv) then
		GameTooltip:SetInventoryItem("player", button.inv)
	else
		GameTooltip:SetText(L.EMPTY_SLOT, 1, 1, 1)
	end
	if button.target then
		GameTooltip:AddLine(" ")
		local own = C.OWN[button.where or "missing"]
		GameTooltip:AddLine(own[3], own[2][1], own[2][2], own[2][3])
		local worn = U.Equipped(button.inv)
		if button.where ~= "equipped" then
			GameTooltip:AddLine(L.WEARING:format(worn and U.ItemName(worn) or L.STATUS_EMPTY:lower()), 0.7, 0.7, 0.7, true)
		end
	end
	GameTooltip:AddLine(L.JUMP_TO_SLOT, 0.5, 0.5, 0.5)
	GameTooltip:Show()
end

local function JumpToSlot(button)
	local group = Gear.GroupForInv(Gear.View(Gear.Spec(), ns.Data.phaseByKey[ns.char.phase or ""]), button.inv)
	local offset = group and List.AnchorOffset(group.slot)
	if not offset then return end
	local range = scroll.GetVerticalScrollRange and scroll:GetVerticalScrollRange() or offset
	scroll:SetVerticalScroll(math.min(offset, range or offset))
end

local function BuildDoll()
	doll = W.Panel(frame, COLOR.well, COLOR.line)
	doll:SetWidth(WINDOW.dollWidth)
	local title = doll:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	title:SetPoint("TOP", 0, -8)
	title:SetText(L.EQUIPPED_COLUMN)
	local size, step = DOLL_SLOT.size, DOLL_SLOT.size + DOLL_SLOT.gap
	local left = (WINDOW.dollWidth - 2 * size - DOLL_SLOT.columnGap) / 2
	for i, slot in ipairs(C.DOLL) do
		local button = CreateFrame("Button", nil, doll, "BackdropTemplate")
		button:SetSize(size, size)
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		if i == #C.DOLL then
			button:SetPoint("TOP", doll, "TOP", 0, -DOLL_SLOT.top - row * step)
		else
			button:SetPoint("TOPLEFT", doll, "TOPLEFT", left + col * (size + DOLL_SLOT.columnGap), -DOLL_SLOT.top - row * step)
		end
		button.inv = slot[1]
		local ok, _, emptyTexture = pcall(GetInventorySlotInfo, slot[2])
		button.emptyTexture = ok and emptyTexture or C.TEX.QUESTION
		button.icon = button:CreateTexture(nil, "ARTWORK")
		button.icon:SetPoint("TOPLEFT", 2, -2)
		button.icon:SetPoint("BOTTOMRIGHT", -2, 2)
		button.mark = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		button.mark:SetPoint("BOTTOMRIGHT", -3, 3)
		button.check = button:CreateTexture(nil, "OVERLAY", nil, 2)
		button.check:SetSize(18, 18)
		button.check:SetPoint("TOPLEFT", -5, 5)
		button.check:SetTexture(C.TEX.CHECK)
		button.check:Hide()
		button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
		button:SetScript("OnEnter", DollTooltip)
		button:SetScript("OnLeave", GameTooltip_Hide)
		button:SetScript("OnClick", JumpToSlot)
		dollButtons[i] = button
	end
	local legend = doll:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	legend:SetPoint("BOTTOMLEFT", 10, 8)
	legend:SetJustifyH("LEFT")
	legend:SetSpacing(2)
	legend:SetText(L.LEGEND:format(U.Color(C.WORN.BiS, L.GREEN), U.Color(C.WORN.upgrade, L.RED), U.Icon(C.TEX.CHECK, 11)))
end

local function BuildEmptyState()
	emptyState = CreateFrame("Frame", nil, frame)
	emptyState:SetPoint("TOPLEFT", scroll, "TOPLEFT")
	emptyState:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT")
	local star = emptyState:CreateTexture(nil, "ARTWORK")
	star:SetSize(56, 56)
	star:SetPoint("CENTER", 0, 70)
	W.SetStar(star, true)
	local title = emptyState:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
	title:SetPoint("TOP", star, "BOTTOM", 0, -12)
	title:SetText(L.WISH_EMPTY_TITLE)
	title:SetTextColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	local body = emptyState:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	body:SetPoint("TOP", title, "BOTTOM", 0, -10)
	body:SetWidth(420)
	body:SetText(L.WISH_EMPTY_TEXT)
	local browse = W.Button(emptyState, 140, 34, L.BROWSE_GEAR, true)
	browse:SetPoint("TOP", body, "BOTTOM", 0, -16)
	browse:SetScript("OnClick", function() Main.SelectTab("gear") end)
	emptyState:Hide()
end

local function BuildList()
	scroll = CreateFrame("ScrollFrame", "ForeverBiSScroll", frame, "UIPanelScrollFrameTemplate")
	child = CreateFrame("Frame", nil, scroll)
	child:SetSize(600, 10)
	scroll:SetScrollChild(child)
	List.Attach(child)
	frame.noResults = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
	frame.noResults:SetPoint("CENTER", scroll, "CENTER", 0, 40)
	frame.noResults:SetJustifyH("CENTER")
	frame.noResults:Hide()
end

local function BuildBottomBar()
	local bottom = W.Panel(frame, COLOR.well, COLOR.well)
	bottom:SetPoint("BOTTOMLEFT", 2, 2)
	bottom:SetPoint("BOTTOMRIGHT", -2, 2)
	bottom:SetHeight(40)
	local previous
	for i, page in ipairs(Pages.ordered) do
		local button = W.Button(bottom, 80, 30, page.label)
		button.page = page
		if previous then button:SetPoint("BOTTOMLEFT", previous, "BOTTOMRIGHT", 4, 0) else button:SetPoint("BOTTOMLEFT", 12, 0) end
		button:SetScript("OnClick", function() Main.SelectTab(page.key) end)
		tabButtons[i] = button
		previous = button
	end
	frame.footText = bottom:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	frame.footText:SetPoint("RIGHT", bottom, "RIGHT", -14, 0)
	frame.undo = W.Button(bottom, 60, 24, L.UNDO)
	frame.undo:SetPoint("RIGHT", frame.footText, "LEFT", -8, 0)
	frame.undo:SetScript("OnClick", ns.Wishlist.Undo)
	frame.undo:Hide()
end

local function Context()
	return {
		spec = Gear.Spec(),
		info = Gear.Info(),
		char = ns.char,
		query = ns.char.search,
		equipped = U.EquippedSet(),
	}
end

local function PageBar(page)
	if not page.Bar then return nil end
	local bar = pageBars[page.key]
	if not bar then
		bar = CreateFrame("Frame", nil, frame)
		bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -WINDOW.listTop)
		bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -WINDOW.listTop)
		bar:SetHeight(WINDOW.barHeight)
		page.Bar.Build(bar)
		pageBars[page.key] = bar
	end
	return bar
end

local function UpdatePageBar(page, ctx)
	for key, bar in pairs(pageBars) do bar:SetShown(key == page.key) end
	local bar = PageBar(page)
	if bar then
		bar:Show()
		page.Bar.Update(bar, ctx)
	end
	return bar ~= nil
end

local function LayoutList(page, ctx, hasBar)
	local showDoll = page.showDoll
	if type(showDoll) == "function" then showDoll = showDoll(ctx) end
	local top = WINDOW.listTop + (hasBar and (WINDOW.barHeight + 4) or 0)
	local left = showDoll and (14 + WINDOW.dollWidth + 8) or 14
	scroll:ClearAllPoints()
	scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
	scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -34, WINDOW.listBottom)
	doll:ClearAllPoints()
	doll:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -top)
	doll:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, WINDOW.listBottom)
	doll:SetShown(showDoll and true or false)
	local width = WINDOW.width - left - 40
	child:SetWidth(width)
	return width
end

local function UpdateHeader(ctx)
	local token = ctx.info.class
	local classColor = U.ClassColor(token)
	local coords = C.CLASS_COORDS[token]
	if coords then frame.portrait:SetTexCoord(coords[1], coords[2], coords[3], coords[4]) end
	W.Flat(frame.portraitRing, { 0, 0, 0, 0 }, classColor, 2)
	local class = ns.Data.classByToken[token]
	W.SetText(frame.subtitle, class.name .. " - " .. ctx.info.name .. U.Color(COLOR.muted, "  -  " .. (UnitName("player") or "")))

	frame.classDropdown:Update(ClassLabel(class))
	frame.specDropdown:Update(SpecLabel(ctx.info))
	local roleColor = (ctx.info.role == "healer" and COLOR.real) or (ctx.info.role == "tank" and COLOR.info) or COLOR.bis
	frame.rolePill:SetLabel(C.ROLE_NAMES[ctx.info.role], roleColor)
	frame.mineButton:SetShown(token ~= U.PlayerClass())

	local progress = Gear.Progress(ctx.spec)
	frame.progress:SetMinMaxValues(0, math.max(1, progress.total))
	frame.progress:SetValue(progress.good)
	frame.progress:SetStatusBarColor(classColor[1], classColor[2], classColor[3])
	frame.progressText:SetText(U.Color(COLOR.text, L.BIS_PROGRESS) .. "   " .. U.Color(COLOR.muted, L.SLOTS:format(progress.good, progress.total)))
end

local function UpdateDoll(spec, equipped)
	for _, button in ipairs(dollButtons) do
		button.status = Gear.SlotStatus(spec, button.inv)
		local target = button.status ~= "skip" and Gear.Target(spec, button.inv) or nil
		button.target = target
		if target then
			local worn = U.Equipped(button.inv) == target.id
			button.where = worn and "equipped" or Gear.Owned(target.id, equipped)
			if button.where == "equipped" and not worn then button.where = "bags" end
			button.icon:SetTexture(U.ItemIcon(target.id) or C.TEX.QUESTION)
			button.icon:SetDesaturated(false)
			W.Flat(button, { 0, 0, 0, 0 }, worn and C.WORN.BiS or C.WORN.upgrade, 2)
			button.check:SetShown(not worn and button.where ~= nil)
		else
			local id = U.Equipped(button.inv)
			button.where = nil
			button.icon:SetTexture(id and U.ItemIcon(id) or button.emptyTexture)
			button.icon:SetDesaturated(true)
			W.Flat(button, { 0, 0, 0, 0 }, C.WORN.skip, 2)
			button.check:Hide()
		end
		button.mark:SetText("")
	end
end

local function UpdateTabs(ctx)
	for _, button in ipairs(tabButtons) do
		local page = button.page
		W.SetSelected(button, page.key == ctx.char.tab)
		button.text:SetText(page.label .. (page.Badge and page.Badge(ctx) or ""))
		button:SetWidth((button.text:GetStringWidth() or 60) + 26)
	end
end

local function UpdateFooter()
	local removed = ns.Wishlist.LastRemoved()
	if removed then
		local info = ns.Wishlist.Lookup(removed.id)
		frame.footText:SetText(L.REMOVED:format(U.ItemName(removed.id, info and info.entry.name)))
		frame.undo:Show()
	else
		frame.footText:SetText("")
		frame.undo:Hide()
	end
end

local function ShowEmptyResult(page, shown, isEmpty, ctx)
	emptyState:SetShown(isEmpty and true or false)
	frame.noResults:Hide()
	if isEmpty or shown > 0 then return end
	local hint = L.CLEAR_SEARCH
	if page.key == "gear" and ctx.char.sourceFilter then
		hint = L.CLEAR_FILTER
	elseif page.filterHint and not ctx.char.showAlt then
		hint = L.TURN_ON_OPTIONS:format(U.Color(COLOR.gold, L.SHOW_OPTIONS))
	end
	local what = (ctx.query and ctx.query ~= "") and ("\"" .. ctx.query .. "\"") or L.SOURCE
	frame.noResults:SetText(L.NOTHING_MATCHES:format(U.Color(COLOR.gold, what)) .. "\n" .. hint)
	frame.noResults:Show()
end

function Main.Refresh()
	if not (frame and frame:IsShown()) then return end
	local ctx = Context()
	local page = Pages.Get(ctx.char.tab)
	ctx.char.tab = page.key
	local hasBar = UpdatePageBar(page, ctx)
	List.Begin(LayoutList(page, ctx, hasBar))
	local shown, isEmpty = page.Render(ctx)
	child:SetHeight(List.Finish())
	ShowEmptyResult(page, shown or 0, isEmpty, ctx)
	UpdateHeader(ctx)
	local phase = ns.Data.phaseByKey[ctx.char.phase or ""]
	UpdateDoll(page.key == "gear" and Gear.View(ctx.spec, phase) or ctx.spec, ctx.equipped)
	UpdateTabs(ctx)
	UpdateFooter()
end

function Main.QueueRefresh()
	if refreshQueued then return end
	refreshQueued = true
	C_Timer.After(C.REFRESH_DELAY, function()
		refreshQueued = false
		Main.Refresh()
	end)
end

local function SavePosition(self)
	local point, _, relativePoint, x, y = self:GetPoint()
	ns.account.pos = { point, relativePoint, x, y }
end

local function RestorePosition()
	frame:ClearAllPoints()
	local pos = ns.account.pos
	if pos then frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else frame:SetPoint("CENTER") end
	frame:SetScale(ns.account.scale or 1)
end

local function OnHide()
	W.ClearSelection()
	ns.SourceView.Hide()
	ns.ItemMenu.Hide()
	U.Sound("IG_CHARACTER_INFO_CLOSE")
end

local function Build()
	frame = W.Window("ForeverBiSFrame", WINDOW.width, WINDOW.height, "HIGH")
	Main.frame = frame
	W.MakeMovable(frame, SavePosition)
	RestorePosition()
	frame:Hide()

	BuildHeader()
	BuildSelectorBar()
	BuildToolbar()
	BuildList()
	BuildDoll()
	BuildEmptyState()
	BuildBottomBar()
	frame.showAlt:SetChecked(ns.char.showAlt)
	frame.hideOwned:SetChecked(ns.char.hideOwned)

	frame:SetScript("OnShow", function()
		Main.Refresh()
		U.Sound("IG_CHARACTER_INFO_OPEN")
	end)
	frame:SetScript("OnHide", OnHide)
	Events.On("GET_ITEM_INFO_RECEIVED", Main.QueueRefresh)
	Events.On("PLAYER_EQUIPMENT_CHANGED", Main.QueueRefresh)
	Events.On("BAG_UPDATE_DELAYED", Main.QueueRefresh)
	Events.On("PLAYERBANKSLOTS_CHANGED", Main.QueueRefresh)
	Events.On("BANKFRAME_CLOSED", Main.QueueRefresh)
	Events.On("CHARACTER_POINTS_CHANGED", Main.QueueRefresh)
	Events.On("PLAYER_TALENT_UPDATE", Main.QueueRefresh)
	Events.On("TRAIT_CONFIG_UPDATED", Main.QueueRefresh)
	Events.Listen("WISHLIST_CHANGED", Main.Refresh)
	C_Timer.NewTicker(2, function()
		if frame:IsShown() then UpdateFooter() end
	end)
end

function Main.Toggle(tab)
	if not frame then Build() end
	if tab then
		ns.char.tab = tab
		if frame:IsShown() then Main.Refresh() else frame:Show() end
		return
	end
	frame:SetShown(not frame:IsShown())
end

function Main.ResetPosition()
	ns.account.pos, ns.account.scale = nil, 1
	if frame then RestorePosition() end
end

function Main.SetScale(scale)
	ns.account.scale = scale
	if frame then frame:SetScale(scale) end
end

local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local COLOR = C.COLOR

local List = {}
ns.List = List

local child
local width = 600
local y = 0
local pools = { item = {}, header = {}, text = {}, bar = {} }
local used = { item = 0, header = 0, text = 0, bar = 0 }
local blocks = {}
local BADGE_WIDTH = 96
local TEXT_LEFT = 10
local anchors = {}

local function RowTooltip(row)
	local entry = row.entry
	if not entry then return end
	GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
	if row.kind == "item" and entry.id then
		GameTooltip:SetItemByID(entry.id)
	elseif row.kind == "spell" and entry.id then
		pcall(GameTooltip.SetSpellByID, GameTooltip, entry.id)
	end
	if GameTooltip:NumLines() == 0 then GameTooltip:SetText(entry.name or "?", 1, 1, 1) end
	GameTooltip:AddLine(" ")
	if entry.src then
		GameTooltip:AddLine(U.SourceIcon(entry.src) .. " " .. entry.src, COLOR.gold[1], COLOR.gold[2], COLOR.gold[3], true)
	end
	local cost, currency = U.Currency(entry.src)
	if cost then
		GameTooltip:AddLine(L.COSTS:format(cost), COLOR.bis[1], COLOR.bis[2], COLOR.bis[3], true)
		GameTooltip:AddLine(L[currency.how], COLOR.muted[1], COLOR.muted[2], COLOR.muted[3], true)
	end
	if entry.value then
		GameTooltip:AddLine(entry.value, COLOR.info[1], COLOR.info[2], COLOR.info[3], true)
	end
	local own = C.OWN[row.own or ""]
	if own then GameTooltip:AddLine(U.Icon(C.TEX.CHECK, 12) .. " " .. own[3], own[2][1], own[2][2], own[2][3]) end
	if row.kind == "item" then
		local hint = (ns.SourceView.CanOpen(entry.src) and L.ROW_HINT_DROP or "") .. L.ROW_HINT
		GameTooltip:AddLine(hint, 0.5, 0.5, 0.5, true)
	end
	GameTooltip:Show()
end

local function RowClick(row, button)
	if row.onClick then
		row.onClick(row)
		return
	end
	if button == "RightButton" then
		ns.ItemMenu.Open(row)
		return
	end
	if row.kind ~= "item" or not (row.entry and row.entry.id) then return end
	if IsModifiedClick and (IsModifiedClick("CHATLINK") or IsModifiedClick("DRESSUP")) then
		local link = U.ItemLink(row.entry.id)
		if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
		return
	end
	ns.SourceView.Open(row.viewEntry, ns.Main.frame)
end

local function CreateStar(row)
	local star = CreateFrame("Button", nil, row)
	star:SetSize(26, 26)
	star:SetPoint("LEFT", 6, 0)
	star.tex = star:CreateTexture(nil, "ARTWORK")
	star.tex:SetAllPoints()
	star:SetScript("OnClick", function() ns.Wishlist.Toggle(row.entry and row.entry.id) end)
	star:SetScript("OnEnter", function(self)
		local wished = ns.Wishlist.Has(row.entry and row.entry.id)
		W.Tooltip(self, "ANCHOR_LEFT", wished and L.REMOVE_WISHLIST or L.ADD_WISHLIST)
	end)
	star:SetScript("OnLeave", GameTooltip_Hide)
	return star
end

local function CreateMapButton(row)
	local map = W.Button(row, 54, 26, U.Icon(C.TEX.MAP_PIN, 12) .. " " .. L.MAP)
	map.text:SetFontObject("GameFontHighlightSmall")
	map:SetPoint("RIGHT", -8, 0)
	map:SetScript("OnClick", function() ns.SourceView.Open(row.viewEntry, ns.Main.frame) end)
	W.SetTooltip(map, "ANCHOR_LEFT", L.SHOW_DROP, L.SHOW_DROP_TIP)
	return map
end

local function NewItemRow()
	local row = CreateFrame("Button", nil, child, "BackdropTemplate")
	row:SetHeight(46)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	W.Flat(row, COLOR.row, COLOR.row)
	local highlight = row:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.14)

	row.star = CreateStar(row)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(34, 34)
	row.icon:SetPoint("LEFT", row.star, "RIGHT", 6, 0)
	row.border = row:CreateTexture(nil, "OVERLAY")
	row.border:SetTexture(C.TEX.ICON_BORDER)
	row.border:SetAllPoints(row.icon)
	row.check = row:CreateTexture(nil, "OVERLAY", nil, 2)
	row.check:SetSize(18, 18)
	row.check:SetPoint("BOTTOMRIGHT", row.icon, "BOTTOMRIGHT", 6, -6)
	row.check:SetTexture(C.TEX.CHECK)
	row.map = CreateMapButton(row)
	row.badge = W.Pill(row, 22, BADGE_WIDTH)

	row.note = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	row.note:SetJustifyH("RIGHT")
	row.note:SetTextColor(COLOR.info[1], COLOR.info[2], COLOR.info[3])

	row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)

	row.copy = W.CopyButton(row)
	row.copy:SetPoint("LEFT", row.name, "RIGHT", 6, 0)
	row.copy:SetScript("OnClick", function() W.SelectText(row.name) end)

	row.srcIcon = row:CreateTexture(nil, "ARTWORK")
	row.srcIcon:SetSize(13, 13)
	row.srcIcon:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 10, 3)

	row.src = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	row.src:SetJustifyH("LEFT")
	row.src:SetWordWrap(false)
	row.src:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])

	W.Selectable(row.name, row)
	W.Selectable(row.src, row)
	W.Selectable(row.note, row)

	row:SetScript("OnEnter", RowTooltip)
	row:SetScript("OnLeave", GameTooltip_Hide)
	row:SetScript("OnClick", RowClick)
	return row
end

local function NewHeader()
	local header = CreateFrame("Frame", nil, child, "BackdropTemplate")
	header:SetHeight(28)
	W.Flat(header, COLOR.head, COLOR.head)
	W.Line(header, "BOTTOM")
	header.text = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	header.text:SetPoint("LEFT", TEXT_LEFT, 0)
	header.text:SetTextColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	header.right = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	header.right:SetPoint("RIGHT", -TEXT_LEFT, 0)
	header.right:SetJustifyH("RIGHT")
	W.Selectable(header.text, header)
	W.Selectable(header.right, header)
	return header
end

local function NewText()
	local text = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	text:SetJustifyH("LEFT")
	text:SetJustifyV("TOP")
	text:SetWordWrap(true)
	W.Selectable(text, nil, true)
	return text
end

local function NewBar()
	local frame = CreateFrame("Frame", nil, child)
	frame:SetHeight(22)
	frame.label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	frame.label:SetPoint("LEFT", TEXT_LEFT, 0)
	frame.label:SetWidth(220)
	frame.label:SetJustifyH("LEFT")
	frame.bar = CreateFrame("StatusBar", nil, frame)
	frame.bar:SetPoint("LEFT", 240, 0)
	frame.bar:SetSize(230, 10)
	frame.bar:SetStatusBarTexture(C.TEX.BAR)
	frame.bar:SetMinMaxValues(0, 1)
	local bg = frame.bar:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(1, 1, 1, 0.08)
	frame.value = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	frame.value:SetPoint("LEFT", frame.bar, "RIGHT", 10, 0)
	W.Selectable(frame.label, frame)
	W.Selectable(frame.value, frame)
	return frame
end

local MAKERS = { item = NewItemRow, header = NewHeader, text = NewText, bar = NewBar }

local function SetVisibleText(fontString, visible)
	fontString:SetShown(visible)
	if fontString.selectable then fontString.selectable:SetShown(visible) end
end

local function SetVisible(object, visible)
	object:SetShown(visible)
	if object.selectable then object.selectable:SetShown(visible) end
end

local function Acquire(kind)
	used[kind] = used[kind] + 1
	local object = pools[kind][used[kind]]
	if not object then
		object = MAKERS[kind]()
		pools[kind][used[kind]] = object
	end
	SetVisible(object, true)
	return object
end

local function Place(object, height, indent)
	indent = indent or 0
	object:ClearAllPoints()
	object:SetPoint("TOPLEFT", child, "TOPLEFT", indent, -y)
	object:SetWidth(width - indent)
	y = y + height
end

function List.Attach(scrollChild)
	child = scrollChild
end

function List.Begin(listWidth)
	width = listWidth
	y = 4
	wipe(anchors)
	for kind, pool in pairs(pools) do
		for i = 1, #pool do SetVisible(pool[i], false) end
		used[kind] = 0
	end
	for _, block in pairs(blocks) do block:Hide() end
end

function List.Finish()
	return y + 12
end

function List.Width()
	return width
end

function List.TextLeft()
	return TEXT_LEFT
end

function List.Gap(px)
	y = y + (px or 6)
end

function List.Anchor(name)
	anchors[name] = y
end

function List.AnchorOffset(name)
	return anchors[name]
end

function List.Header(text, right)
	local header = Acquire("header")
	Place(header, 32)
	W.SetText(header.text, text)
	W.SetText(header.right, right or "")
	return header
end

function List.Text(text, color, indent)
	local line = Acquire("text")
	indent = indent or TEXT_LEFT
	line:ClearAllPoints()
	line:SetPoint("TOPLEFT", child, "TOPLEFT", indent, -y)
	line:SetWidth(width - indent - 10)
	W.SetText(line, text)
	color = color or COLOR.text
	line:SetTextColor(color[1], color[2], color[3])
	local height = math.max(14, line:GetStringHeight() or 14)
	line:SetHeight(height)
	y = y + height + 6
end

function List.Bar(label, fraction, valueText, color)
	local frame = Acquire("bar")
	Place(frame, 24)
	W.SetText(frame.label, label)
	frame.bar:SetValue(U.Clamp(fraction or 0, 0, 1))
	color = color or COLOR.accent
	frame.bar:SetStatusBarColor(color[1], color[2], color[3])
	W.SetText(frame.value, valueText or "")
end

function List.Block(key, height, build)
	local block = blocks[key]
	if not block then
		block = CreateFrame("Frame", nil, child)
		build(block)
		blocks[key] = block
	end
	block:Show()
	Place(block, height)
	block:SetHeight(height)
	return block
end

local function BadgeFor(entry, opts)
	if opts.state then return opts.state[1], opts.state[2] end
	local own = C.OWN[opts.own or ""]
	if own and opts.own ~= "missing" then return own[1], own[2] end
	local tag = C.TAGS[opts.tag or entry.tag or ""]
	if tag then return tag[2], tag[1] end
end

local NAME_LEFT = 82
local MAP_SPACE = 62
local BADGE_SPACE = BADGE_WIDTH + 8
local COPY_SPACE = 22

local BADGE_RIGHT = 8 + MAP_SPACE
local NOTE_RIGHT = BADGE_RIGHT + BADGE_SPACE + 4

local function RightReserve(row)
	local reserve = NOTE_RIGHT
	local note = row.note:GetStringWidth() or 0
	if note > 0 then reserve = reserve + note + 10 end
	return reserve + 8
end

local function LayoutText(row, hasSub, hasSourceIcon, reserve, showCopy)
	local available = width - NAME_LEFT - reserve
	row.name:ClearAllPoints()
	if hasSub then
		row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 10, -2)
	else
		row.name:SetPoint("LEFT", row.icon, "RIGHT", 10, 0)
	end
	local nameRoom = available - (showCopy and COPY_SPACE or 0)
	row.name:SetWidth(math.max(40, math.min((row.name:GetStringWidth() or 0) + 2, nameRoom)))
	row.copy:SetShown(showCopy)

	row.srcIcon:SetShown(hasSub and hasSourceIcon)
	row.src:ClearAllPoints()
	if hasSourceIcon then
		row.src:SetPoint("LEFT", row.srcIcon, "RIGHT", 4, 0)
		row.src:SetWidth(math.max(40, available - 17))
	else
		row.src:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 10, 2)
		row.src:SetWidth(math.max(40, available))
	end
	SetVisibleText(row.src, hasSub)
end

local function SetIcon(row, entry, kind)
	local texture
	if kind == "item" and entry.id then
		U.RequestItem(entry.id)
		texture = U.ItemIcon(entry.id)
	elseif kind == "spell" and entry.id then
		texture = U.SpellIcon(entry.id)
	elseif kind == "link" then
		texture = C.TEX.LINK
	end
	row.icon:SetTexture(texture or C.TEX.QUESTION)
end

local function SetName(row, entry, kind)
	local r, g, b = 1, 0.82, 0
	if kind == "item" and entry.id then
		r, g, b = U.QualityRGB(entry.id)
		W.SetText(row.name, U.ItemName(entry.id, entry.name))
		row.border:SetVertexColor(r, g, b)
		row.border:Show()
	else
		if kind == "spell" then r, g, b = COLOR.info[1], COLOR.info[2], COLOR.info[3] end
		W.SetText(row.name, entry.name or "?")
		row.border:Hide()
	end
	row.name:SetTextColor(r, g, b)
	return r, g, b
end

-- Owned items keep a full colour icon with a check, missing ones are greyed out.
local function SetOwned(row, own)
	row.check:SetShown(C.OWN[own or ""] ~= nil and own ~= "missing")
	local missing = own == "missing"
	row.icon:SetDesaturated(missing)
	row.icon:SetAlpha(missing and 0.55 or 1)
	row.border:SetAlpha(missing and 0.45 or 1)
end

function List.Entry(entry, kind, opts)
	opts = opts or {}
	local row = Acquire("item")
	Place(row, 48)
	row.entry, row.kind, row.onClick = entry, kind, opts.onClick
	SetIcon(row, entry, kind)
	local r, g, b = SetName(row, entry, kind)
	row.own = kind == "item" and opts.own or nil
	SetOwned(row, row.own)
	row.viewEntry = { id = entry.id, name = entry.name, displayName = row.name:GetText(), src = entry.src, r = r, g = g, b = b }

	local hasStar = kind == "item" and entry.id and not opts.noStar
	row.star:SetShown(hasStar and true or false)
	if hasStar then W.SetStar(row.star.tex, ns.Wishlist.Has(entry.id)) end

	local sub = opts.sub or entry.src or entry.value or ""
	local hasSourceIcon = entry.src ~= nil and not opts.sub
	if hasSourceIcon then row.srcIcon:SetTexture(C.SOURCE_ICONS[U.SourceType(entry.src)]) end
	W.SetText(row.src, sub)

	local canMap = kind == "item" and ns.SourceView.CanOpen(entry.src)
	row.map:SetShown(canMap and true or false)

	local label, color = BadgeFor(entry, opts)
	row.badge:ClearAllPoints()
	row.badge:SetPoint("RIGHT", row, "RIGHT", -BADGE_RIGHT, 0)
	row.badge:SetLabel(label, color)

	row.note:ClearAllPoints()
	row.note:SetPoint("RIGHT", row, "RIGHT", -NOTE_RIGHT, 0)
	local cost = kind == "item" and U.Currency(entry.src)
	local note = entry.note or ""
	if cost then note = U.Color(COLOR.bis, cost) .. (note ~= "" and ("   " .. note) or "") end
	W.SetText(row.note, note)

	local name = row.name:GetText()
	local showCopy = kind ~= "link" and name ~= nil and name ~= ""
	LayoutText(row, sub ~= "", hasSourceIcon, RightReserve(row), showCopy)
	return row
end

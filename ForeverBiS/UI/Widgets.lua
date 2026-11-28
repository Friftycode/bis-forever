local _, ns = ...
local C, L = ns.C, ns.L
local COLOR, TEX = C.COLOR, C.TEX

local W = {}
ns.Widgets = W

function W.Flat(frame, bg, border, edge)
	if not frame.SetBackdrop then return end
	frame:SetBackdrop({ bgFile = TEX.WHITE, edgeFile = TEX.WHITE, edgeSize = edge or 1 })
	frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
	frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

function W.Panel(parent, bg, border)
	local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	W.Flat(panel, bg or COLOR.panel, border or COLOR.line)
	return panel
end

function W.Line(parent, anchor)
	local line = parent:CreateTexture(nil, "ARTWORK")
	line:SetPoint(anchor .. "LEFT")
	line:SetPoint(anchor .. "RIGHT")
	line:SetHeight(1)
	line:SetColorTexture(COLOR.border[1], COLOR.border[2], COLOR.border[3], 1)
	return line
end

function W.Tooltip(owner, anchor, title, ...)
	GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
	GameTooltip:SetText(title, 1, 1, 1)
	for i = 1, select("#", ...) do
		GameTooltip:AddLine((select(i, ...)), nil, nil, nil, true)
	end
	GameTooltip:Show()
end

function W.SetTooltip(frame, anchor, title, ...)
	local lines = { ... }
	frame:SetScript("OnEnter", function(self) W.Tooltip(self, anchor, title, unpack(lines)) end)
	frame:SetScript("OnLeave", GameTooltip_Hide)
end

local function StyleButton(button, primary)
	if primary then
		W.Flat(button, COLOR.gold, COLOR.gold)
		button.text:SetTextColor(0.1, 0.08, 0.03)
	else
		W.Flat(button, COLOR.row, COLOR.line)
		button.text:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3])
	end
end

function W.Button(parent, width, height, text, primary)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(width, height)
	button.text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	button.text:SetPoint("CENTER")
	button.text:SetText(text or "")
	StyleButton(button, primary)
	local highlight = button:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 1, 1, 0.07)
	return button
end

function W.SetEnabled(button, enabled)
	button:SetEnabled(enabled)
	button:SetAlpha(enabled and 1 or 0.45)
end

function W.SetSelected(button, selected)
	if selected then
		W.Flat(button, COLOR.panel, COLOR.gold)
		button.text:SetTextColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	else
		W.Flat(button, COLOR.row, COLOR.line)
		button.text:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	end
end

function W.CloseButton(parent, target, size)
	local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
	button:SetSize(size or 30, size or 30)
	button.x = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	button.x:SetPoint("CENTER", 0, 1)
	button.x:SetText("X")
	local function Idle(self)
		W.Flat(self, COLOR.row, COLOR.border)
		self.x:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	end
	Idle(button)
	button:SetScript("OnEnter", function(self)
		W.Flat(self, COLOR.danger, COLOR.bad)
		self.x:SetTextColor(1, 1, 1)
		W.Tooltip(self, "ANCHOR_LEFT", L.CLOSE, L.CLOSE_TIP)
	end)
	button:SetScript("OnLeave", function(self)
		Idle(self)
		GameTooltip_Hide()
	end)
	button:SetScript("OnClick", function()
		GameTooltip_Hide()
		target:Hide()
	end)
	return button
end

function W.Pill(parent, height, fixedWidth)
	local pill = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	pill:SetHeight(height or 20)
	pill.fixedWidth = fixedWidth
	pill.text = pill:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	pill.text:SetPoint("CENTER")
	function pill:SetLabel(label, color)
		if not label then self:Hide() return end
		W.Flat(self, COLOR.pill, color)
		self.text:SetText(label)
		self.text:SetTextColor(color[1], color[2], color[3])
		self:SetWidth(self.fixedWidth or math.max(56, (self.text:GetStringWidth() or 40) + 18))
		self:Show()
	end
	return pill
end

function W.Dropdown(parent, width, generator, cycle)
	local ok, dropdown = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
	if ok and dropdown and dropdown.SetupMenu then
		dropdown:SetWidth(width)
		dropdown:SetupMenu(generator)
		function dropdown:Update() pcall(self.GenerateMenu, self) end
		return dropdown
	end
	dropdown = W.Button(parent, width, 26, "")
	dropdown.text:ClearAllPoints()
	dropdown.text:SetPoint("LEFT", 10, 0)
	dropdown.text:SetPoint("RIGHT", -24, 0)
	dropdown.text:SetJustifyH("LEFT")
	local arrow = dropdown:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	arrow:SetPoint("RIGHT", -10, 0)
	arrow:SetText("v")
	dropdown:SetScript("OnClick", cycle)
	dropdown.fallback = true
	function dropdown:Update(label) self.text:SetText(label or "") end
	return dropdown
end

function W.Check(parent, label, tooltip, onClick)
	local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	check:SetSize(24, 24)
	check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	check.label:SetPoint("LEFT", check, "RIGHT", 2, 0)
	check.label:SetText(label)
	check:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
	W.SetTooltip(check, "ANCHOR_BOTTOM", label, tooltip)
	return check
end

function W.FieldLabel(parent, text)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	label:SetText(text:upper())
	label:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	return label
end

function W.SetStar(texture, on)
	texture:SetTexture(TEX.STAR)
	texture:SetDesaturated(not on)
	texture:SetAlpha(on and 1 or 0.4)
end

function W.MakeMovable(frame, onStop)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		if onStop then onStop(self) end
	end)
end

function W.Window(name, width, height, strata)
	local window = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
	window:SetSize(width, height)
	window:SetFrameStrata(strata or "HIGH")
	window:SetToplevel(true)
	W.Flat(window, { COLOR.bg[1], COLOR.bg[2], COLOR.bg[3], 0.98 }, COLOR.border, 2)
	tinsert(UISpecialFrames, name)
	return window
end

local selectables = {}

local function PlainText(text)
	text = tostring(text or "")
	text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	text = text:gsub("|T.-|t", ""):gsub("|H.-|h(.-)|h", "%1")
	return (text:gsub("||", "|"))
end
W.PlainText = PlainText

local function Forward(owner, script, ...)
	local handler = owner and owner:GetScript(script)
	if handler then handler(owner, ...) end
end

function W.Selectable(fontString, owner, multiLine)
	local box = CreateFrame("EditBox", nil, fontString:GetParent())
	box:SetAllPoints(fontString)
	box:SetAutoFocus(false)
	box:SetMultiLine(multiLine and true or false)
	box:EnableMouse(true)
	local fontObject = fontString:GetFontObject()
	if fontObject then
		box:SetFontObject(fontObject)
	else
		local font, size, flags = fontString:GetFont()
		if font then box:SetFont(font, size, flags) end
	end
	box:SetJustifyH(fontString:GetJustifyH() or "LEFT")
	box:SetTextColor(1, 1, 1, 0)
	box:SetHighlightColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.45)
	box:SetFrameLevel(fontString:GetParent():GetFrameLevel() + 2)
	box:SetScript("OnTextChanged", function(self, userInput)
		if userInput then self:SetText(self.plain or "") end
	end)
	box:SetScript("OnEscapePressed", box.ClearFocus)
	box:SetScript("OnEnterPressed", box.ClearFocus)
	box:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
	box:SetScript("OnKeyDown", function(self, key)
		if key == "C" and IsControlKeyDown() then C_Timer.After(0, function() self:ClearFocus() end) end
	end)
	box:SetScript("OnEnter", function() Forward(owner, "OnEnter") end)
	box:SetScript("OnLeave", function() Forward(owner, "OnLeave") end)
	box:SetScript("OnMouseUp", function(_, button)
		if button == "RightButton" then Forward(owner, "OnClick", "RightButton") end
	end)
	fontString.selectable = box
	selectables[box] = true
	return box
end

function W.SetText(fontString, text)
	fontString:SetText(text)
	local box = fontString.selectable
	if box then
		box.plain = PlainText(text)
		box:SetText(box.plain)
		box:SetCursorPosition(0)
	end
end

function W.SelectText(fontString)
	local box = fontString.selectable
	if not box then return end
	box:SetFocus()
	box:HighlightText()
end

function W.ClearSelection()
	for box in pairs(selectables) do
		if box:HasFocus() then box:ClearFocus() end
	end
end

local function CopyGlyphColor(button, color)
	for _, square in ipairs(button.squares) do W.Flat(square, { 0, 0, 0, 0 }, color) end
end

function W.CopyButton(parent)
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(16, 16)
	button.squares = {}
	for i, offset in ipairs({ { 1, -1 }, { 5, -5 } }) do
		local square = CreateFrame("Frame", nil, button, "BackdropTemplate")
		square:SetSize(9, 9)
		square:SetPoint("TOPLEFT", offset[1], offset[2])
		if i == 2 then
			local fill = square:CreateTexture(nil, "BACKGROUND")
			fill:SetAllPoints()
			fill:SetColorTexture(COLOR.row[1], COLOR.row[2], COLOR.row[3], 1)
		end
		button.squares[i] = square
	end
	CopyGlyphColor(button, COLOR.muted)
	button:SetScript("OnEnter", function(self)
		CopyGlyphColor(self, COLOR.gold)
		W.Tooltip(self, "ANCHOR_TOP", L.COPY_NAME)
	end)
	button:SetScript("OnLeave", function(self)
		CopyGlyphColor(self, COLOR.muted)
		GameTooltip_Hide()
	end)
	return button
end

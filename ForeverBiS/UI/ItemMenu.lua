local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets

local Menu = {}
ns.ItemMenu = Menu

local WOWHEAD = "https://www.wowhead.com/forever/%s=%d"
local copyBox

local function BuildCopyBox()
	copyBox = W.Panel(UIParent, { C.COLOR.bg[1], C.COLOR.bg[2], C.COLOR.bg[3], 0.98 }, C.COLOR.border)
	copyBox:SetSize(440, 80)
	copyBox:SetPoint("CENTER", 0, 140)
	copyBox:SetFrameStrata("FULLSCREEN_DIALOG")
	copyBox.title = copyBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	copyBox.title:SetPoint("TOPLEFT", 12, -12)
	copyBox.edit = CreateFrame("EditBox", nil, copyBox, "InputBoxTemplate")
	copyBox.edit:SetSize(408, 20)
	copyBox.edit:SetPoint("BOTTOM", 2, 14)
	copyBox.edit:SetAutoFocus(true)
	copyBox.edit:SetScript("OnEscapePressed", function() copyBox:Hide() end)
	copyBox.edit:SetScript("OnEnterPressed", function() copyBox:Hide() end)
	copyBox.edit:SetScript("OnTextChanged", function(self, userInput)
		if userInput then self:SetText(copyBox.value or "") end
	end)
	copyBox.edit:SetScript("OnKeyDown", function(_, key)
		if key == "C" and IsControlKeyDown() then C_Timer.After(0.05, function() copyBox:Hide() end) end
	end)
	W.CloseButton(copyBox, copyBox, 24):SetPoint("TOPRIGHT", -6, -6)
end

function Menu.Copy(title, text)
	if not copyBox then BuildCopyBox() end
	copyBox.value = text
	copyBox.title:SetText(title)
	copyBox.edit:SetText(text)
	copyBox:Show()
	copyBox.edit:SetFocus()
	copyBox.edit:HighlightText()
end

function Menu.Hide()
	if copyBox then copyBox:Hide() end
end

local function WowheadUrl(kind, id)
	if not id then return nil end
	if kind == "item" then return WOWHEAD:format("item", id) end
	if kind == "spell" then return WOWHEAD:format("spell", id) end
end

local function AddItemButtons(root, row)
	local entry = row.entry
	local wished = ns.Wishlist.Has(entry.id)
	root:CreateButton(wished and L.REMOVE_WISHLIST or L.ADD_WISHLIST, function() ns.Wishlist.Toggle(entry.id) end)
	if ns.SourceView.CanOpen(entry.src) then
		root:CreateButton(L.SHOW_DROP, function() ns.SourceView.Open(row.viewEntry, ns.Main.frame) end)
	end
	root:CreateButton(L.LINK_CHAT, function()
		local link = U.ItemLink(entry.id)
		if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
	end)
	root:CreateButton(L.PREVIEW, function()
		local link = U.ItemLink(entry.id)
		if link and DressUpItemLink then DressUpItemLink(link) end
	end)
end

function Menu.Open(row)
	local entry = row.entry
	if not entry then return end
	local url = WowheadUrl(row.kind, entry.id)
	local ok = MenuUtil and pcall(MenuUtil.CreateContextMenu, row, function(_, root)
		root:CreateTitle(entry.name or "?")
		if row.kind == "item" and entry.id then AddItemButtons(root, row) end
		if url then root:CreateButton(L.COPY_LINK, function() Menu.Copy(entry.name or "", url) end) end
	end)
	if not ok and url then Menu.Copy(entry.name or "", url) end
end

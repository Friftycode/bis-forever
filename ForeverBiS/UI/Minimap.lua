local _, ns = ...
local C, L = ns.C, ns.L

local MinimapButton = {}
ns.MinimapButton = MinimapButton

local NAME = "ForeverBiS"
local libIcon, fallback

local function FillTooltip(tooltip)
	local info = ns.Gear.Info()
	local progress = ns.Gear.Progress(ns.Gear.Spec())
	local count = ns.Wishlist.Count()
	tooltip:AddLine(L.ADDON_TITLE)
	tooltip:AddLine(L.MINIMAP_SPEC:format(ns.Data.classByToken[info.class].name, info.name), C.COLOR.accent[1], C.COLOR.accent[2], C.COLOR.accent[3])
	tooltip:AddLine(L.MINIMAP_PROGRESS:format(progress.good, progress.total), 1, 1, 1)
	if count > 0 then
		tooltip:AddLine(L.MINIMAP_WISHLIST:format(count, count == 1 and "" or "s"), C.COLOR.gold[1], C.COLOR.gold[2], C.COLOR.gold[3])
	end
	tooltip:AddLine(" ")
	tooltip:AddLine(L.MINIMAP_LEFT, 0.6, 0.6, 0.6)
	tooltip:AddLine(L.MINIMAP_RIGHT, 0.6, 0.6, 0.6)
end

local function OnClick(_, button)
	ns.Main.Toggle(button == "RightButton" and "wish" or nil)
end

local function PlaceFallback()
	local angle = math.rad(ns.account.minimap.minimapPos or 220)
	local radius = Minimap:GetWidth() / 2 + 5
	fallback:ClearAllPoints()
	fallback:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function OnDragUpdate()
	local mx, my = Minimap:GetCenter()
	local px, py = GetCursorPosition()
	local scale = Minimap:GetEffectiveScale()
	ns.account.minimap.minimapPos = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
	PlaceFallback()
end

local function CreateFallback()
	local button = CreateFrame("Button", "ForeverBiSMinimapButton", Minimap)
	button:SetSize(31, 31)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel(8)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")
	button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	local border = button:CreateTexture(nil, "OVERLAY")
	border:SetSize(50, 50)
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	border:SetPoint("TOPLEFT")
	local background = button:CreateTexture(nil, "BACKGROUND")
	background:SetSize(24, 24)
	background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	background:SetPoint("CENTER")
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetTexture(C.TEX.MINIMAP_ICON)
	icon:SetPoint("CENTER")
	button:SetScript("OnClick", OnClick)
	button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", OnDragUpdate) end)
	button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		FillTooltip(GameTooltip)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", GameTooltip_Hide)
	fallback = button
	PlaceFallback()
	button:SetShown(not ns.account.minimap.hide)
end

function MinimapButton.Create()
	local broker = LibStub and LibStub("LibDataBroker-1.1", true)
	libIcon = LibStub and LibStub("LibDBIcon-1.0", true)
	if broker and libIcon then
		local launcher = broker:NewDataObject(NAME, {
			type = "launcher",
			text = L.ADDON_TITLE,
			icon = C.TEX.MINIMAP_ICON,
			OnClick = OnClick,
			OnTooltipShow = FillTooltip,
		})
		if launcher and pcall(libIcon.Register, libIcon, NAME, launcher, ns.account.minimap) then return end
	end
	libIcon = nil
	CreateFallback()
end

function MinimapButton.Toggle()
	local show = ns.account.minimap.hide and true or false
	ns.account.minimap.hide = not show
	if libIcon then
		if show then libIcon:Show(NAME) else libIcon:Hide(NAME) end
	elseif fallback then
		fallback:SetShown(show)
	end
end


local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local Sources = ns.Sources
local COLOR = C.COLOR

local SourceView = {}
ns.SourceView = SourceView

local MAP_WIDTH, MAP_HEIGHT = 380, 196
local MODEL_RETRY = { 0.5, 1.5, 3 }
local MAX_POINTS = 2
local frame

local function DrawMap(uiMapID)
	for _, tile in ipairs(frame.tiles) do tile:Hide() end
	frame.mapMissing:Hide()
	if not (C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then
		frame.mapMissing:Show()
		return
	end
	local okLayers, layers = pcall(C_Map.GetMapArtLayers, uiMapID)
	local okTextures, textures = pcall(C_Map.GetMapArtLayerTextures, uiMapID, 1)
	local layer = okLayers and type(layers) == "table" and layers[1]
	if not (layer and okTextures and type(textures) == "table" and #textures > 0 and (layer.layerWidth or 0) > 0) then
		frame.mapMissing:Show()
		return
	end
	local scale = MAP_WIDTH / layer.layerWidth
	local columns = math.ceil(layer.layerWidth / layer.tileWidth)
	frame.mapBox:SetHeight(layer.layerHeight * scale)
	for i, fileID in ipairs(textures) do
		local tile = frame.tiles[i]
		if not tile then
			tile = frame.canvas:CreateTexture(nil, "ARTWORK")
			frame.tiles[i] = tile
		end
		local col, row = (i - 1) % columns, math.floor((i - 1) / columns)
		tile:SetSize(layer.tileWidth * scale, layer.tileHeight * scale)
		tile:ClearAllPoints()
		tile:SetPoint("TOPLEFT", frame.canvas, "TOPLEFT", col * layer.tileWidth * scale, -row * layer.tileHeight * scale)
		tile:SetTexture(fileID)
		tile:Show()
	end
end

local function ShowPoint(index)
	local point = frame.points[index]
	if not point then return end
	frame.current = point
	for i, button in ipairs(frame.pointButtons) do W.SetSelected(button, i == index) end
	DrawMap(point.map)
	frame.pin:ClearAllPoints()
	frame.pin:SetPoint("CENTER", frame.mapBox, "TOPLEFT", point.x / 100 * MAP_WIDTH, -point.y / 100 * frame.mapBox:GetHeight())
	frame.pin:Show()
	frame.pinLabel:SetText(point.label or "")
	frame.zoneLabel:SetText(string.format("%s  %.1f, %.1f", point.zone or "", point.x, point.y))
end

local function SetWaypoint()
	local point = frame.current
	if not point then return end
	local done = false
	if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
		done = pcall(function()
			C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(point.map, point.x / 100, point.y / 100))
			if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
		end)
	end
	local tomtom = _G.TomTom
	if tomtom and tomtom.AddWaypoint then
		pcall(tomtom.AddWaypoint, tomtom, point.map, point.x / 100, point.y / 100, { title = frame.title:GetText(), persistent = false })
		done = true
	end
	U.Print(string.format("%s %s, %.1f %.1f", done and L.WAYPOINT_SET or L.GO_TO, point.zone or "", point.x, point.y))
end

local function OpenWorldMap()
	local point = frame.current
	if not point then return end
	if _G.OpenWorldMap and pcall(_G.OpenWorldMap, point.map) then return end
	if WorldMapFrame then
		pcall(ShowUIPanel, WorldMapFrame)
		if WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, point.map) end
	end
end

local function RetryModel(model, id)
	for _, delay in ipairs(MODEL_RETRY) do
		C_Timer.After(delay, function()
			if not (frame:IsShown() and model:IsShown() and model.npcId == id) then return end
			local ok, fileID = pcall(model.GetModelFileID, model)
			if not (ok and fileID) then pcall(model.SetCreature, model, id) end
		end)
	end
end

local function LoadModel(name)
	local model = frame.model
	model:Hide()
	frame.modelText:Show()
	W.SetText(frame.npcName, name or frame.sourceLabel or "")
	if not name then
		frame.modelText:SetText(L.NO_SINGLE_NPC)
		return nil
	end
	local id = Sources.NpcId(name)
	if not id then
		frame.modelText:SetText(Sources.HasNpcData() and L.NO_MODEL or L.NEED_QUESTIE)
		return nil
	end
	frame.modelText:SetText("")
	model:Show()
	model.facing = 0
	model.npcId = id
	pcall(model.ClearModel, model)
	pcall(model.SetCreature, model, id)
	pcall(model.SetCamDistanceScale, model, model.zoom or 1.1)
	RetryModel(model, id)
	return id
end

local function BuildHeader()
	local head = W.Panel(frame, COLOR.panel)
	head:SetPoint("TOPLEFT", 2, -2)
	head:SetPoint("TOPRIGHT", -2, -2)
	head:SetHeight(54)
	frame.icon = head:CreateTexture(nil, "ARTWORK")
	frame.icon:SetSize(32, 32)
	frame.icon:SetPoint("LEFT", 12, 0)
	frame.title = head:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	frame.title:SetPoint("TOPLEFT", frame.icon, "TOPRIGHT", 10, -1)
	frame.title:SetPoint("RIGHT", -90, 0)
	frame.title:SetJustifyH("LEFT")
	frame.sub = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.sub:SetPoint("BOTTOMLEFT", frame.icon, "BOTTOMRIGHT", 10, 1)
	frame.sub:SetPoint("RIGHT", -90, 0)
	frame.sub:SetJustifyH("LEFT")
	frame.sub:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	W.Selectable(frame.title)
	W.Selectable(frame.sub)

	frame.closeButton = W.CloseButton(head, frame, 28)
	frame.closeButton:SetPoint("RIGHT", -10, 0)

	frame.star = CreateFrame("Button", nil, head)
	frame.star:SetSize(28, 28)
	frame.star:SetPoint("RIGHT", frame.closeButton, "LEFT", -6, 0)
	frame.star.tex = frame.star:CreateTexture(nil, "ARTWORK")
	frame.star.tex:SetAllPoints()
	frame.star:SetScript("OnClick", function() ns.Wishlist.Toggle(frame.itemId) end)
	frame.star:SetScript("OnEnter", function(self)
		W.Tooltip(self, "ANCHOR_BOTTOM", ns.Wishlist.Has(frame.itemId) and L.REMOVE_WISHLIST or L.ADD_WISHLIST)
	end)
	frame.star:SetScript("OnLeave", GameTooltip_Hide)
end

local function OnModelUpdate(model, elapsed)
	if model.dragX then
		local x = GetCursorPosition()
		model.facing = (model.facing or 0) + (x - model.dragX) * 0.02
		model.dragX = x
	else
		model.facing = (model.facing or 0) + elapsed * 0.6
	end
	pcall(model.SetFacing, model, model.facing)
end

local function BuildModel()
	local box = W.Panel(frame, COLOR.well)
	box:SetPoint("TOPLEFT", 14, -68)
	box:SetSize(210, 236)
	local model = CreateFrame("PlayerModel", nil, box)
	model:SetPoint("TOPLEFT", 2, -2)
	model:SetPoint("BOTTOMRIGHT", -2, 2)
	model:EnableMouse(true)
	model:EnableMouseWheel(true)
	model:SetScript("OnMouseDown", function(self) self.dragX = GetCursorPosition() end)
	model:SetScript("OnMouseUp", function(self) self.dragX = nil end)
	model:SetScript("OnMouseWheel", function(self, delta)
		self.zoom = U.Clamp((self.zoom or 1.1) - delta * 0.15, 0.5, 2.5)
		pcall(self.SetCamDistanceScale, self, self.zoom)
	end)
	model:SetScript("OnUpdate", OnModelUpdate)
	frame.model = model

	frame.modelText = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.modelText:SetPoint("CENTER")
	frame.modelText:SetWidth(180)
	frame.modelText:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	frame.npcName = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	frame.npcName:SetPoint("TOP", box, "BOTTOM", 0, -8)
	frame.npcName:SetWidth(210)
	W.Selectable(frame.npcName)
	local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	hint:SetPoint("TOP", frame.npcName, "BOTTOM", 0, -4)
	hint:SetText(L.ROTATE_HINT)
	frame.nextNpc = W.Button(frame, 90, 22, L.NEXT_NPC)
	frame.nextNpc:SetPoint("TOP", hint, "BOTTOM", 0, -4)
	frame.nextNpc:SetScript("OnClick", function()
		if not frame.names or #frame.names < 2 then return end
		frame.npcIndex = frame.npcIndex % #frame.names + 1
		LoadModel(frame.names[frame.npcIndex])
	end)
	return box
end

local function BuildPin()
	local pin = CreateFrame("Frame", nil, frame.mapBox)
	pin:SetSize(26, 26)
	pin:SetFrameLevel(frame.canvas:GetFrameLevel() + 5)
	local glow = pin:CreateTexture(nil, "BACKGROUND")
	glow:SetSize(44, 44)
	glow:SetPoint("CENTER")
	glow:SetTexture("Interface\\Cooldown\\star4")
	glow:SetBlendMode("ADD")
	glow:SetVertexColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	local pulse = glow:CreateAnimationGroup()
	pulse:SetLooping("BOUNCE")
	local grow = pulse:CreateAnimation("Scale")
	grow:SetScale(1.5, 1.5)
	grow:SetDuration(0.8)
	pulse:Play()
	local skull = pin:CreateTexture(nil, "ARTWORK")
	skull:SetSize(20, 20)
	skull:SetPoint("CENTER")
	skull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
	frame.pinLabel = pin:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	frame.pinLabel:SetPoint("LEFT", pin, "RIGHT", 2, 0)
	frame.pin = pin
end

local function BuildMap(modelBox)
	frame.mapBox = W.Panel(frame, { 0.2, 0.27, 0.18 })
	frame.mapBox:SetPoint("TOPLEFT", modelBox, "TOPRIGHT", 14, 0)
	frame.mapBox:SetSize(MAP_WIDTH, MAP_HEIGHT)
	frame.mapBox:SetClipsChildren(true)
	frame.canvas = CreateFrame("Frame", nil, frame.mapBox)
	frame.canvas:SetPoint("TOPLEFT")
	frame.canvas:SetSize(MAP_WIDTH, MAP_WIDTH)
	frame.tiles = {}
	frame.mapMissing = frame.mapBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.mapMissing:SetPoint("CENTER")
	frame.mapMissing:SetText(L.NO_MAP_ART)
	BuildPin()
	frame.zoneLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.zoneLabel:SetPoint("TOPLEFT", frame.mapBox, "BOTTOMLEFT", 0, -6)

	frame.pointButtons = {}
	for i = 1, MAX_POINTS do
		local button = W.Button(frame, 186, 24, "")
		button:SetPoint("TOPLEFT", frame.mapBox, "BOTTOMLEFT", (i - 1) * 194, -24)
		button:SetScript("OnClick", function() ShowPoint(i) end)
		frame.pointButtons[i] = button
	end
	frame.inside = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame.inside:SetPoint("TOPLEFT", frame.mapBox, "BOTTOMLEFT", 0, -54)
	frame.inside:SetWidth(MAP_WIDTH)
	frame.inside:SetJustifyH("LEFT")
	frame.inside:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])

	local waypoint = W.Button(frame, 186, 32, L.SET_WAYPOINT, true)
	waypoint:SetPoint("BOTTOMLEFT", frame.mapBox, "BOTTOMLEFT", 0, -150)
	waypoint:SetScript("OnClick", SetWaypoint)
	local worldMap = W.Button(frame, 186, 32, L.OPEN_WORLD_MAP)
	worldMap:SetPoint("LEFT", waypoint, "RIGHT", 8, 0)
	worldMap:SetScript("OnClick", OpenWorldMap)
end

local function Build()
	frame = W.Window("ForeverBiSSourceFrame", 640, 380, "DIALOG")
	W.MakeMovable(frame)
	BuildHeader()
	BuildMap(BuildModel())
	frame:Hide()
	frame:SetScript("OnHide", W.ClearSelection)
	ns.Events.Listen("WISHLIST_CHANGED", SourceView.UpdateStar)
end

function SourceView.UpdateStar()
	if frame then W.SetStar(frame.star.tex, ns.Wishlist.Has(frame.itemId)) end
end

local function FillPoints(points)
	frame.points = points
	for i, button in ipairs(frame.pointButtons) do
		local point = points[i]
		button:SetShown(point ~= nil and #points > 1)
		if point then button.text:SetText(string.format("%s %.1f, %.1f", point.label or "", point.x, point.y)) end
	end
end

function SourceView.Open(entry, anchor)
	local info = Sources.Resolve(entry and entry.src)
	if not info then return false end
	if not frame then Build() end
	frame.itemId = entry.id
	frame.icon:SetTexture(U.ItemIcon(entry.id) or C.TEX.QUESTION)
	W.SetText(frame.title, entry.displayName or entry.name or "")
	frame.title:SetTextColor(entry.r or 1, entry.g or 0.82, entry.b or 0)
	local where = info.wing or info.placeName
	local who = #info.names > 0 and table.concat(info.names, " / ") or info.label
	W.SetText(frame.sub, L.FROM:format(who, where))
	frame.sourceLabel = info.label
	frame.names = info.names
	frame.npcIndex = 1
	local npcId = LoadModel(info.names[1])
	frame.nextNpc:SetShown(#info.names > 1)
	FillPoints(Sources.Points(info, npcId))
	frame.inside:SetText(info.place.inside and L.INSIDE:format(where) or "")
	SourceView.UpdateStar()

	frame:ClearAllPoints()
	if anchor and anchor:IsShown() then
		frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 6, 0)
	else
		frame:SetPoint("CENTER")
	end
	frame:Show()
	ShowPoint(1)
	U.Sound("IG_MAINMENU_OPEN")
	return true
end

function SourceView.Hide()
	if frame then frame:Hide() end
end

function SourceView.CanOpen(src)
	return Sources.Resolve(src) ~= nil
end

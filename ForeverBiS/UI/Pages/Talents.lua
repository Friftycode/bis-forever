local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local List, Model, TalentTree = ns.List, ns.TalentModel, ns.TalentTree
local COLOR = C.COLOR

local ORDER_COLUMNS, ORDER_LINE = 3, 18
local ORDER_ROWS = math.ceil(C.TALENT_POINTS / ORDER_COLUMNS)

local function SelectedKind(ctx)
	local saved = ctx.char.talentKind[ctx.char.spec]
	if saved then return saved end
	local own = ctx.info.class == U.PlayerClass()
	return (own and (UnitLevel("player") or 0) < 60) and "lev" or "raid"
end

local function SelectedVariant(ctx, kind, count)
	local index = ctx.char.talentVariant[ctx.char.spec .. ":" .. kind] or 1
	return math.min(index, count)
end

local function Refresh()
	ns.Main.Refresh()
end

local function BuildBar(block)
	block.kinds = {}
	local previous
	for i, kind in ipairs(C.TALENT_KINDS) do
		local button = W.Button(block, 130, 30, kind.label)
		if previous then button:SetPoint("LEFT", previous, "RIGHT", 6, 0) else button:SetPoint("LEFT", 0, 0) end
		button.label = kind.label
		button:SetScript("OnClick", function()
			ns.char.talentKind[ns.char.spec] = kind.key
			Refresh()
		end)
		button.key = kind.key
		block.kinds[i] = button
		previous = button
	end
	block.variant = W.Dropdown(block, 230, function(_, root)
		local set = block.set
		if not set then return end
		for i, build in ipairs(set) do
			root:CreateRadio(L.BUILD_OF:format(i, #set) .. "  " .. (build.title ~= "" and build.title or table.concat(build.sites, ", ")),
				function() return block.variantIndex == i end,
				function()
					ns.char.talentVariant[ns.char.spec .. ":" .. block.kind] = i
					Refresh()
				end)
		end
	end, function()
		local set = block.set
		if not set then return end
		ns.char.talentVariant[ns.char.spec .. ":" .. block.kind] = block.variantIndex % #set + 1
		Refresh()
	end)
	block.variant:SetPoint("RIGHT", 0, 0)
end

local function UpdateBar(block, ctx)
	local kind = SelectedKind(ctx)
	local set = Model.Builds(ctx.char.spec, kind)
	local variantIndex = set and SelectedVariant(ctx, kind, #set) or 1
	block.kind, block.set, block.variantIndex = kind, set, variantIndex
	for _, button in ipairs(block.kinds) do
		W.SetSelected(button, button.key == kind)
		local count = Model.SiteCount(ctx.char.spec, button.key)
		button.text:SetText(button.label .. (count > 0 and U.Color(COLOR.faint, "  " .. count) or ""))
	end
	block.variant:SetShown(set ~= nil and #set > 1)
	block.variant:Update(set and L.BUILD_OF:format(variantIndex, #set) or "")
end

local function SplitText(token, build)
	local names = ns.Talents.trees[token]
	local parts = {}
	for i = 1, 3 do parts[i] = names[i] .. " " .. U.Color(COLOR.gold, build.pts[i]) end
	return table.concat(parts, U.Color(COLOR.muted, "   /   "))
end

local function SummaryLines(ctx, set, build, note, player, nextStep)
	local title = build.title ~= "" and build.title or ctx.info.name
	List.Header(title, SplitText(ctx.info.class, build))
	List.Text(L.AGREE:format(#build.sites, #set.sites) .. U.Color(COLOR.muted, "   " .. L.FROM_GUIDES:format(table.concat(build.sites, ", "))), COLOR.text)
	if note then List.Text(note, COLOR.info) end
	if not player then
		List.Text(L.NOT_YOUR_CLASS, COLOR.muted)
		return
	end
	local matched = Model.Compare(build, player)
	local status = L.YOUR_MATCH:format(matched, C.TALENT_POINTS)
	if player.unspent > 0 then status = status .. "   " .. U.Color(COLOR.bis, L.UNSPENT:format(player.unspent)) end
	List.Text(status, COLOR.text)
	if not nextStep then List.Text(L.ALL_DONE, COLOR.real) end
end

local function OnLearn(button)
	local ok, message = Model.Learn(button.player, button.node)
	if ok then
		U.Print(L.LEARNED:format(button.node.name, button.rank, button.node.max))
	else
		U.Print(message)
	end
	C_Timer.After(0.3, ns.Main.Refresh)
end

local function BuildLearn(block)
	block.button = W.Button(block, 300, 30, "", true)
	block.button:SetPoint("LEFT", List.TextLeft(), 0)
	block.button:SetScript("OnClick", OnLearn)
	W.SetTooltip(block.button, "ANCHOR_TOP", L.LEARN_TIP)
	block.status = block:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	block.status:SetPoint("LEFT", block.button, "RIGHT", 12, 0)
	block.status:SetTextColor(COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
end

local function LearnButton(player, step, id, rank)
	local node = Model.Node(id)
	local block = List.Block("talentLearn", 40, BuildLearn)
	local button = block.button
	button.player, button.node, button.rank = player, node, rank
	button.text:SetText(U.Icon(node.icon, 16) .. " " .. L.LEARN:format(node.name, rank, node.max))
	button:SetWidth(math.max(220, (button.text:GetStringWidth() or 200) + 30))
	local level = Model.LevelOfStep(step)
	local canLearn = Model.CanLearn(player, step)
	W.SetEnabled(button, canLearn)
	if player.unspent == 0 then
		block.status:SetText(L.LEARN_NO_POINTS)
	elseif level > player.level then
		block.status:SetText(L.LEARN_LOCKED:format(level))
	else
		block.status:SetText(L.LEVEL_SHORT:format(level))
	end
end

local function BuildOrder(block)
	block.lines = {}
	for i = 1, C.TALENT_POINTS do
		local line = block:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		line:SetJustifyH("LEFT")
		block.lines[i] = line
	end
	function block:Layout(width)
		local columnWidth = width / ORDER_COLUMNS
		for i, line in ipairs(self.lines) do
			local col = math.floor((i - 1) / ORDER_ROWS)
			local row = (i - 1) % ORDER_ROWS
			line:ClearAllPoints()
			line:SetPoint("TOPLEFT", self, "TOPLEFT", List.TextLeft() + col * columnWidth, -row * ORDER_LINE)
			line:SetWidth(columnWidth - 16)
		end
	end
end

local function UpdateOrder(block, build, player)
	local nextStep = player and Model.NextStep(build, player)
	local seen = {}
	for step, id in ipairs(build.order) do
		local node = Model.Node(id)
		seen[id] = (seen[id] or 0) + 1
		local level = U.Color(COLOR.muted, string.format("%2d", Model.LevelOfStep(step)))
		local color = (step == nextStep and COLOR.bis) or (player and nextStep and step < nextStep and COLOR.real) or COLOR.text
		block.lines[step]:SetText(level .. "  " .. U.Icon(node.icon, 14) .. " " .. U.Color(color, node.name .. " " .. seen[id] .. "/" .. node.max))
	end
	-- a build cut short by a talent rank change must not keep the previous build's last lines
	for step = #build.order + 1, #block.lines do block.lines[step]:SetText("") end
end

local function SelectUrl(row)
	W.SelectText(row.src)
end

local function Sources(build)
	List.Gap(6)
	List.Header(L.SOURCES)
	for _, url in ipairs(build.urls) do
		local host = url:match("^https?://([^/]+)")
		List.Entry({ name = host or url, url = url }, "link", { sub = url, noStar = true, onClick = SelectUrl })
	end
end

local function Render(ctx)
	local kind = SelectedKind(ctx)
	local set, note = Model.Builds(ctx.char.spec, kind)
	if not set then return 0 end
	local build = set[SelectedVariant(ctx, kind, #set)]

	local own = ctx.info.class == U.PlayerClass()
	local player = own and Model.Player() or nil
	local step, nextId, nextRank
	if player then step, nextId, nextRank = Model.NextStep(build, player) end
	SummaryLines(ctx, set, build, note, player, step)
	if step then LearnButton(player, step, nextId, nextRank) end
	List.Gap(4)

	local tree = List.Block("talentTree", TalentTree.HEIGHT, function(block)
		block.view = TalentTree.Create(block)
		block.view:SetAllPoints()
	end)
	tree.view:Layout(List.Width())
	TalentTree.Show(tree.view, ctx.info.class, build, set.take, #set.sites, player)

	List.Header(L.ORDER_TITLE, U.Color(COLOR.muted, build.orderFrom == "guide" and L.ORDER_GUIDE or L.ORDER_SUGGESTED))
	local order = List.Block("talentOrder", ORDER_ROWS * ORDER_LINE + 8, BuildOrder)
	order:Layout(List.Width())
	UpdateOrder(order, build, player)
	Sources(build)
	return 1
end

ns.Pages.Register({
	key = "talents",
	label = L.TAB_TALENTS,
	order = 3,
	Render = Render,
	Bar = { Build = BuildBar, Update = UpdateBar },
})

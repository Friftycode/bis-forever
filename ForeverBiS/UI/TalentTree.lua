local _, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local Model = ns.TalentModel
local COLOR = C.COLOR

local TalentTree = {}
ns.TalentTree = TalentTree

local CELL, GAP, ROWS, COLS, TREES = 36, 8, 7, 4, 3
local HEADER = 26
local TREE_WIDTH = COLS * CELL + (COLS - 1) * GAP
TalentTree.HEIGHT = HEADER + ROWS * CELL + (ROWS - 1) * GAP + 10

local function CellOffset(row, col)
	return (col - 1) * (CELL + GAP), -(HEADER + (row - 1) * (CELL + GAP))
end

local function CellTooltip(cell)
	local view = cell.view
	local node = cell.node
	GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
	GameTooltip:SetText(node.name, 1, 1, 1)
	local rank = view.build and view.build.ranks[node.id] or 0
	GameTooltip:AddLine(L.RANK:format(rank, node.max), COLOR.gold[1], COLOR.gold[2], COLOR.gold[3])
	if node.text ~= "" then GameTooltip:AddLine(node.text, 1, 0.82, 0, true) end
	if view.take and view.take[node.id] then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.IN_GUIDES:format(view.take[node.id], view.siteCount), COLOR.muted[1], COLOR.muted[2], COLOR.muted[3])
	end
	if view.player then
		GameTooltip:AddLine(L.YOUR_RANK:format(Model.PlayerRank(view.player, node), node.max), COLOR.info[1], COLOR.info[2], COLOR.info[3])
	end
	GameTooltip:Show()
end

local function NewCell(parent)
	local cell = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	cell:SetSize(CELL, CELL)
	cell:EnableMouse(true)
	cell.icon = cell:CreateTexture(nil, "ARTWORK")
	cell.icon:SetPoint("TOPLEFT", 2, -2)
	cell.icon:SetPoint("BOTTOMRIGHT", -2, 2)
	cell.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	cell.rank = cell:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
	cell.rank:SetPoint("BOTTOMRIGHT", 2, -2)
	cell:SetScript("OnEnter", CellTooltip)
	cell:SetScript("OnLeave", GameTooltip_Hide)
	return cell
end

local function NewLink(parent)
	local line = parent:CreateTexture(nil, "BORDER")
	line:SetColorTexture(COLOR.line[1], COLOR.line[2], COLOR.line[3], 1)
	return line
end

local function Segment(tree, point, x, y, width, height)
	local line = tree:Link()
	line:ClearAllPoints()
	line:SetPoint(point, tree, "TOPLEFT", x, y)
	line:SetSize(math.max(2, width), math.max(2, height))
	line:Show()
end

local function DrawLink(tree, from, to)
	local fx, fy = CellOffset(from.row, from.col)
	local tx, ty = CellOffset(to.row, to.col)
	local half = CELL / 2
	if from.col == to.col then
		Segment(tree, "TOP", tx + half, fy - CELL, 2, (fy - CELL) - ty)
	elseif from.row == to.row then
		local left = math.min(fx, tx) + CELL
		Segment(tree, "LEFT", left, fy - half, math.abs(tx - fx) - CELL, 2)
	else
		local startX = to.col > from.col and (fx + CELL) or (tx + half)
		local endX = to.col > from.col and (tx + half) or fx
		Segment(tree, "LEFT", startX, fy - half, endX - startX, 2)
		Segment(tree, "TOP", tx + half, fy - half, 2, (fy - half) - ty)
	end
end

local function NewTree(parent, index)
	local tree = CreateFrame("Frame", nil, parent)
	tree:SetSize(TREE_WIDTH, TalentTree.HEIGHT)
	tree.title = tree:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	tree.title:SetPoint("TOPLEFT", 0, -2)
	tree.points = tree:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	tree.points:SetPoint("TOPRIGHT", 0, -4)
	tree.cells, tree.links, tree.usedLinks = {}, {}, 0
	tree.index = index
	function tree:Link()
		self.usedLinks = self.usedLinks + 1
		local link = self.links[self.usedLinks]
		if not link then
			link = NewLink(self)
			self.links[self.usedLinks] = link
		end
		return link
	end
	return tree
end

function TalentTree.Create(parent)
	local view = CreateFrame("Frame", nil, parent)
	view.trees = {}
	for i = 1, TREES do view.trees[i] = NewTree(view, i) end
	function view:Layout(width)
		local spacing = math.max(GAP, (width - TREES * TREE_WIDTH) / (TREES + 1))
		for i, tree in ipairs(self.trees) do
			tree:ClearAllPoints()
			tree:SetPoint("TOPLEFT", self, "TOPLEFT", spacing + (i - 1) * (TREE_WIDTH + spacing), -4)
		end
	end
	return view
end

local function CellColors(view, node, rank)
	if not view.player then
		if rank > 0 then return COLOR.gold, 1, false end
		return COLOR.line, 0.35, true
	end
	local have = Model.PlayerRank(view.player, node)
	if rank > 0 and have >= rank then return COLOR.real, 1, false end
	if rank > 0 and have > 0 then return COLOR.bis, 1, false end
	if rank > 0 then return COLOR.gold, 0.9, false end
	if have > 0 then return COLOR.bad, 0.8, false end
	return COLOR.line, 0.35, true
end

local function FillCell(view, tree, index, node, rank)
	local cell = tree.cells[index]
	if not cell then
		cell = NewCell(tree)
		tree.cells[index] = cell
	end
	cell.view, cell.node = view, node
	local x, y = CellOffset(node.row, node.col)
	cell:ClearAllPoints()
	cell:SetPoint("TOPLEFT", tree, "TOPLEFT", x, y)
	cell.icon:SetTexture(node.icon ~= 0 and node.icon or C.TEX.QUESTION)
	local border, alpha, desaturate = CellColors(view, node, rank)
	W.Flat(cell, COLOR.well, border, rank > 0 and 2 or 1)
	cell.icon:SetDesaturated(desaturate)
	cell:SetAlpha(alpha)
	cell.rank:SetText(rank > 0 and (rank .. "/" .. node.max) or "")
	cell.rank:SetTextColor(border[1], border[2], border[3])
	cell:Show()
end

function TalentTree.Show(view, token, build, take, siteCount, player)
	view.build, view.take, view.siteCount, view.player = build, take, siteCount, player
	local data = ns.Talents
	local names = data.trees[token]
	local nodesByTree = { {}, {}, {} }
	for _, id in ipairs(data.classNodes[token]) do
		local node = Model.Node(id)
		table.insert(nodesByTree[node.tree], node)
	end
	for t, tree in ipairs(view.trees) do
		for _, cell in ipairs(tree.cells) do cell:Hide() end
		for _, link in ipairs(tree.links) do link:Hide() end
		tree.usedLinks = 0
		tree.title:SetText(names[t])
		tree.points:SetText(U.Color(COLOR.gold, L.POINTS:format(build.pts[t])))
		local byId = {}
		for i, node in ipairs(nodesByTree[t]) do
			byId[node.id] = node
			FillCell(view, tree, i, node, build.ranks[node.id] or 0)
		end
		for _, node in ipairs(nodesByTree[t]) do
			local pre = node.pre ~= 0 and byId[node.pre]
			if pre then DrawLink(tree, pre, node) end
		end
	end
end

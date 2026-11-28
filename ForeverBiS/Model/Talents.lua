local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U

local Talents = {}
ns.TalentModel = Talents

local KIND_LABEL = {}
for _, kind in ipairs(C.TALENT_KINDS) do KIND_LABEL[kind.key] = kind.label end

local function Data()
	return ns.Talents
end

function Talents.Node(id)
	local n = Data().nodes[id]
	if not n then return nil end
	return { id = id, name = n[1], tree = n[2], row = n[3], col = n[4], max = n[5], icon = n[6], pre = n[7], text = n[8] }
end

function Talents.PositionKey(tree, row, col)
	return tree * 100 + row * 10 + col
end

local function BorrowFromClass(specKey, kind)
	local class = ns.Data.classByToken[ns.Data.specInfo[specKey].class]
	local best, bestInfo
	for _, info in ipairs(class.specs) do
		local set = Data().specs[info.key] and Data().specs[info.key][kind]
		if set and info.key ~= specKey and (not best or #set.sites > #best.sites) then
			best, bestInfo = set, info
		end
	end
	return best, bestInfo
end

function Talents.Builds(specKey, kind)
	local specs = Data().specs[specKey]
	local set = specs and specs[kind]
	if set then return set end
	if kind == "dun" and specs and specs.raid then
		return specs.raid, L.NO_DUNGEON
	end
	local borrowed, info = BorrowFromClass(specKey, kind)
	if borrowed then
		return borrowed, L.BORROWED:format(KIND_LABEL[kind]:lower(), info.name)
	end
end

function Talents.SiteCount(specKey, kind)
	local specs = Data().specs[specKey]
	local set = specs and specs[kind]
	return set and #set.sites or 0
end

local function ReadLegacy()
	if type(GetNumTalentTabs) ~= "function" or type(GetTalentInfo) ~= "function" or type(GetNumTalents) ~= "function" then
		return nil
	end
	local okTabs, tabs = pcall(GetNumTalentTabs)
	if not okTabs or type(tabs) ~= "number" or tabs < 1 then return nil end
	local ranks, handles, spent = {}, {}, 0
	for tab = 1, tabs do
		local okCount, count = pcall(GetNumTalents, tab)
		if not okCount or type(count) ~= "number" then return nil end
		for i = 1, count do
			local ok, _, _, tier, column, rank = pcall(GetTalentInfo, tab, i)
			if ok and type(tier) == "number" and type(column) == "number" then
				local key = Talents.PositionKey(tab, tier, column)
				handles[key] = { tab = tab, index = i }
				if type(rank) == "number" and rank > 0 then
					ranks[key] = rank
					spent = spent + rank
				end
			end
		end
	end
	return ranks, spent, handles, "legacy"
end

local function SortedIndex(values)
	local list, seen = {}, {}
	for _, v in ipairs(values) do
		if not seen[v] then seen[v] = true; list[#list + 1] = v end
	end
	table.sort(list)
	local index = {}
	for i, v in ipairs(list) do index[v] = i end
	return index
end

local function ReadTraits()
	local T = C_Traits
	if type(T) ~= "table" or not (T.GetTreeNodes and T.GetNodeInfo and T.GetConfigInfo and T.GetGroupDisplayInfoByTreeID) then
		return nil
	end
	local configID = C_ClassTalents and C_ClassTalents.GetActiveConfigID and U.SafeNumber(C_ClassTalents.GetActiveConfigID)
	if not configID then return nil end
	local okConfig, config = pcall(T.GetConfigInfo, configID)
	local treeID = okConfig and type(config) == "table" and config.treeIDs and config.treeIDs[1]
	if not treeID then return nil end
	local okGroups, displays = pcall(T.GetGroupDisplayInfoByTreeID, treeID)
	local okNodes, nodeIDs = pcall(T.GetTreeNodes, treeID)
	if not (okGroups and okNodes and type(displays) == "table" and type(nodeIDs) == "table") then return nil end

	table.sort(displays, function(a, b) return (a.orderIndex or 0) < (b.orderIndex or 0) end)
	local treeOf = {}
	for i, display in ipairs(displays) do treeOf[display.groupID] = i end

	local byTree = {}
	for _, nodeID in ipairs(nodeIDs) do
		local ok, info = pcall(T.GetNodeInfo, configID, nodeID)
		if ok and type(info) == "table" and info.isVisible ~= false and info.posX and info.posY then
			for _, groupID in ipairs(info.groupIDs or {}) do
				local tree = treeOf[groupID]
				if tree then
					byTree[tree] = byTree[tree] or {}
					table.insert(byTree[tree], info)
					break
				end
			end
		end
	end

	local ranks, handles, spent = {}, {}, 0
	for tree, nodes in pairs(byTree) do
		local xs, ys = {}, {}
		for _, info in ipairs(nodes) do xs[#xs + 1] = info.posX; ys[#ys + 1] = info.posY end
		local colOf, rowOf = SortedIndex(xs), SortedIndex(ys)
		for _, info in ipairs(nodes) do
			local key = Talents.PositionKey(tree, rowOf[info.posY], colOf[info.posX])
			handles[key] = { configID = configID, nodeID = info.ID }
			local rank = info.currentRank or info.activeRank or 0
			if rank > 0 then
				ranks[key] = rank
				spent = spent + rank
			end
		end
	end
	return ranks, spent, handles, "traits"
end

function Talents.Player()
	local ranks, spent, handles, source = ReadLegacy()
	if not ranks or spent == 0 then
		local traitRanks, traitSpent, traitHandles, traitSource = ReadTraits()
		if traitRanks then ranks, spent, handles, source = traitRanks, traitSpent, traitHandles, traitSource end
	end
	if not ranks then return nil end
	local level = UnitLevel("player") or 0
	local earned = math.max(0, level - C.FIRST_TALENT_LEVEL + 1)
	local unspent = U.SafeNumber(UnitCharacterPoints, "player") or U.SafeNumber(GetUnspentTalentPoints)
	return {
		ranks = ranks,
		spent = spent,
		handles = handles,
		source = source,
		level = level,
		unspent = unspent or math.max(0, earned - spent),
	}
end

function Talents.PlayerRank(player, node)
	if not player then return 0 end
	return player.ranks[Talents.PositionKey(node.tree, node.row, node.col)] or 0
end

function Talents.Compare(build, player)
	local matched, offBuild = 0, {}
	for key, rank in pairs(player.ranks) do
		offBuild[key] = rank
	end
	for id, rank in pairs(build.ranks) do
		local node = Talents.Node(id)
		local key = Talents.PositionKey(node.tree, node.row, node.col)
		local have = player.ranks[key] or 0
		matched = matched + math.min(have, rank)
		offBuild[key] = have > rank and (have - rank) or nil
	end
	return matched, offBuild
end

function Talents.NextStep(build, player)
	local seen = {}
	for step, id in ipairs(build.order) do
		seen[id] = (seen[id] or 0) + 1
		if Talents.PlayerRank(player, Talents.Node(id)) < seen[id] then
			return step, id, seen[id]
		end
	end
end

function Talents.LevelOfStep(step)
	return C.FIRST_TALENT_LEVEL + step - 1
end

local function LearnTraits(handle)
	local ok, bought = pcall(C_Traits.PurchaseRank, handle.configID, handle.nodeID)
	if not (ok and bought ~= false) then return false end
	local committed, result = pcall(C_Traits.CommitConfig, handle.configID)
	return committed and result ~= false
end

function Talents.CanLearn(player, step)
	if not (player and step and player.unspent > 0) then return false end
	return Talents.LevelOfStep(step) <= player.level
end

function Talents.Learn(player, node)
	if InCombatLockdown and InCombatLockdown() then return false, L.LEARN_COMBAT end
	local handle = player.handles[Talents.PositionKey(node.tree, node.row, node.col)]
	if not handle then return false, L.LEARN_FAILED end
	local ok
	if player.source == "legacy" and type(LearnTalent) == "function" then
		ok = pcall(LearnTalent, handle.tab, handle.index)
	elseif player.source == "traits" and C_Traits and C_Traits.PurchaseRank then
		ok = LearnTraits(handle)
	end
	if not ok then return false, L.LEARN_FAILED end
	return true
end

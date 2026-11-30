local _, ns = ...
local D = ns.Data

-- source: the spec field that holds the gear for the phase
D.phases = {
	-- tab: phases that share one tab button; a dropdown in the bar picks the level
	{ key = "b1", label = "Budget 1", listTitle = "Budget 1 list", source = "gear", field = "budget1", budget = 1, tab = "budget", tabLabel = "Pre-raid budget" },
	{ key = "b2", label = "Budget 2", listTitle = "Budget 2 list", source = "gear", field = "budget2", budget = 2, tab = "budget", tabLabel = "Pre-raid budget" },
	{ key = "b3", label = "Budget 3", listTitle = "Budget 3 list", source = "gear", field = "budget3", budget = 3, tab = "budget", tabLabel = "Pre-raid budget" },
	{ key = "pre", label = "Pre-raid", listTitle = "Pre-raid BiS list", source = "gear" },
	{
		key = "t1",
		label = "Tier 1",
		listTitle = "Tier 1 list",
		source = "raid",
		raids = "Barrow Deeps, Hyjal Summit, Onyxia's Lair",
		opens = { year = 2026, month = 12, day = 9, hour = 18 },
	},
}

D.phaseByKey = {}
for _, phase in ipairs(D.phases) do D.phaseByKey[phase.key] = phase end

local _, ns = ...
local D = ns.Data

-- source: the spec field that holds the gear for the phase
D.phases = {
	{ key = "pre", label = "Pre-raid", source = "gear" },
	{
		key = "t1",
		label = "Tier 1",
		source = "raid",
		raids = "Barrow Deeps, Hyjal Summit, Onyxia's Lair",
		opens = { year = 2026, month = 12, day = 9, hour = 18 },
	},
}

D.phaseByKey = {}
for _, phase in ipairs(D.phases) do D.phaseByKey[phase.key] = phase end

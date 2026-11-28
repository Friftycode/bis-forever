local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U
local List = ns.List
local COLOR = C.COLOR

local function HitBar(label, hit, cap)
	local capped = hit >= cap
	local suffix = capped and U.Color(COLOR.real, L.CAPPED) or U.Color(COLOR.bad, L.NEED:format(cap - hit))
	List.Bar(label, hit / cap, string.format("%.1f%%", hit) .. suffix, capped and COLOR.real or COLOR.bis)
end

local function CasterStats(specKey)
	local school = C.SPELL_SCHOOL[specKey] or C.DEFAULT_SCHOOL
	local power = U.SafeNumber(GetSpellBonusDamage, school)
	local hit = U.SafeNumber(GetSpellHitModifier)
	local crit = U.SafeNumber(GetSpellCritChance, school)
	if power then List.Bar(L.SPELL_POWER:format(C.SCHOOL_NAMES[school]), power / 600, tostring(power)) end
	if hit then HitBar(L.SPELL_HIT, hit, C.SPELL_HIT_CAP) end
	if crit then List.Bar(L.SPELL_CRIT, crit / 30, string.format("%.1f%%", crit), COLOR.gold) end
	return power or hit or crit
end

local function HealerStats()
	local healing = U.SafeNumber(GetSpellBonusHealing)
	local crit = U.SafeNumber(GetSpellCritChance, 2)
	if healing then List.Bar(L.HEALING_POWER, healing / 900, tostring(healing), COLOR.real) end
	if crit then List.Bar(L.SPELL_CRIT, crit / 30, string.format("%.1f%%", crit), COLOR.gold) end
	return healing or crit
end

local function PhysicalStats()
	local ok, base, plus, minus = pcall(UnitAttackPower, "player")
	local hit = U.SafeNumber(GetHitModifier)
	local crit = U.SafeNumber(GetCritChance)
	if ok and base then
		local power = base + (plus or 0) + (minus or 0)
		List.Bar(L.ATTACK_POWER, power / 2000, tostring(power))
	end
	if hit then HitBar(L.HIT, hit, C.MELEE_HIT_CAP) end
	if crit then List.Bar(L.CRIT, crit / 40, string.format("%.1f%%", crit), COLOR.gold) end
	return (ok and base) or hit or crit
end

local function LiveStats(ctx)
	List.Header(L.YOUR_CHARACTER, U.Color(COLOR.muted, L.LIVE_VALUES))
	local role = ctx.info.role
	local any
	if role == "caster" then
		any = CasterStats(ctx.char.spec)
	elseif role == "healer" then
		any = HealerStats()
	else
		any = PhysicalStats()
	end
	local haste = U.SafeNumber(GetHaste)
	if haste then
		any = true
		List.Bar(L.HASTE, haste / 20, string.format("%.1f%%", haste), COLOR.info)
	end
	if not any then List.Text(L.NO_LIVE_STATS, COLOR.muted) end
end

local function Weights(weights)
	List.Gap(6)
	List.Header(L.STAT_WORTH, L.IN_SPELL_POWER)
	local max = 0
	for _, w in ipairs(weights) do max = math.max(max, tonumber(w[2]) or 0) end
	for _, w in ipairs(weights) do
		local label = w[1]:find("1%%") and ("1% " .. w[1]:gsub(" %(per 1%%%)", "")) or ("1 " .. w[1])
		List.Bar(label, (tonumber(w[2]) or 0) / max, L.EQUALS_SP:format(w[2]))
	end
end

local function Render(ctx)
	local stats = ctx.spec.stats or {}
	LiveStats(ctx)
	if stats.priority and #stats.priority > 0 then
		List.Gap(6)
		List.Header(L.STAT_PRIORITY, ctx.info.name)
		for i, line in ipairs(stats.priority) do List.Text(U.Color(COLOR.gold, i .. ".") .. "  " .. line, COLOR.text) end
	end
	if stats.weights then Weights(stats.weights) end
	if stats.lines and #stats.lines > 0 then
		List.Gap(6)
		List.Header(L.GOOD_TO_KNOW)
		for _, line in ipairs(stats.lines) do List.Text(U.Color(COLOR.gold, "-") .. " " .. line, { 0.9, 0.9, 0.9 }) end
	end
	return 1
end

ns.Pages.Register({ key = "stats", label = L.TAB_STATS, order = 5, Render = Render })

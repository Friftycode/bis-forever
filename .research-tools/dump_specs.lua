-- lua dump_specs.lua <repo root>  -> prints JSON of every spec's pre-raid gear
local root = arg[1]
local ns = { Data = nil }
local function load(path)
	local f = assert(loadfile(root .. "/ForeverBiS/" .. path))
	f("ForeverBiS", ns)
end
load("Data/Items.lua")
load("Data/Classes.lua")
local function q(s) return '"' .. tostring(s):gsub('\\', '\\\\'):gsub('"', '\\"') .. '"' end
local out = {}
for _, c in ipairs(ns.Data.classes) do
	for _, s in ipairs(c.specs) do
		local spec = ns.Data.spec[s.key]
		local groups = {}
		for _, g in ipairs(spec.gear) do
			local items = {}
			for _, e in ipairs(g.items) do
				items[#items + 1] = "{" .. table.concat({ '"id":' .. e.id, '"tag":' .. q(e.tag), '"name":' .. q(e.name), '"faction":' .. q(e.faction or "") }, ",") .. "}"
			end
			groups[#groups + 1] = '{"slot":' .. q(g.slot) .. ',"items":[' .. table.concat(items, ",") .. ']}'
		end
		out[#out + 1] = '{"key":' .. q(s.key) .. ',"class":' .. q(c.token) .. ',"name":' .. q(s.name) .. ',"role":' .. q(s.role) .. ',"gear":[' .. table.concat(groups, ",") .. ']}'
	end
end
print("[" .. table.concat(out, ",\n") .. "]")

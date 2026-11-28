local ROOT = arg[0]:match("^(.*)test/[^/]+$") or "./"
local lua = arg[-1] or "lua"

local runs = {
	{ "ui_spec.lua", "modern" },
	{ "ui_spec.lua", "fallback" },
	{ "ui_spec.lua", "questie" },
	{ "ui_spec.lua", "libs" },
	{ "select_spec.lua" },
	{ "filter_spec.lua" },
}

local failed = 0
for _, run in ipairs(runs) do
	local command = string.format('%s "%stest/%s" %s', lua, ROOT, run[1], run[2] or "")
	local ok = os.execute(command)
	if ok ~= 0 and ok ~= true then
		failed = failed + 1
		print("FAILED: " .. run[1] .. " " .. (run[2] or ""))
	end
end
if failed > 0 then os.exit(1) end
print("all specs passed")

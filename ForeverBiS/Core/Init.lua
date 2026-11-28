local addonName, ns = ...
local L, U, Events = ns.L, ns.U, ns.Events

local SLASH = {}

function SLASH.minimap()
	ns.MinimapButton.Toggle()
end

function SLASH.wish()
	ns.Main.Toggle("wish")
end
SLASH.wishlist = SLASH.wish

function SLASH.talents()
	ns.Main.Toggle("talents")
end

function SLASH.reset()
	ns.Main.ResetPosition()
end

function SLASH.scale(value)
	local scale = tonumber(value)
	if scale and scale >= 0.6 and scale <= 1.5 then
		ns.Main.SetScale(scale)
	else
		U.Print(L.SCALE_USAGE)
	end
end

local function HandleSlash(message)
	local command, rest = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
	local handler = SLASH[command]
	if handler then handler(rest) else ns.Main.Toggle() end
end

local function RegisterSlash()
	SLASH_FOREVERBIS1 = "/bis"
	SLASH_FOREVERBIS2 = "/wbis"
	SLASH_FOREVERBIS3 = "/foreverbis"
	SlashCmdList.FOREVERBIS = HandleSlash
end

Events.On("ADDON_LOADED", function(_, name)
	if name ~= addonName then return end
	ns.DB.Init()
	RegisterSlash()
	Events.Off("ADDON_LOADED")
end)

Events.On("PLAYER_LOGIN", function()
	ns.DB.EnsureSpec()
	ns.MinimapButton.Create()
	ns.Tooltip.Hook()
end)

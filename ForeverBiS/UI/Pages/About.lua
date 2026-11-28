local addonName, ns = ...
local C, L, U, W = ns.C, ns.L, ns.U, ns.Widgets
local List = ns.List
local COLOR = C.COLOR

local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

local function Version()
	local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
	if type(get) ~= "function" then return nil end
	local ok, version = pcall(get, addonName, "Version")
	if ok and type(version) == "string" and version ~= "" then return version end
end

-- Releases are stamped with their date ("2026.11.29"), so the version is also the date
local function VersionDate(version)
	local year, month, day = tostring(version or ""):match("^(%d%d%d%d)%.(%d%d?)%.(%d%d?)")
	month, day = tonumber(month), tonumber(day)
	if not (year and month and day) or month < 1 or month > 12 then return nil end
	return string.format("%d %s %s", day, MONTHS[month], year)
end

local function SelectUrl(row)
	W.SelectText(row.src)
end

local function Link(name, url)
	List.Entry({ name = name, url = url }, "link", { sub = url, noStar = true, onClick = SelectUrl })
end

local function Render()
	local version = Version()
	local updated = VersionDate(version)
	List.Header(L.ADDON_TITLE)
	List.Text(L.ABOUT_BLURB, COLOR.text)
	List.Text(U.Color(COLOR.muted, L.VERSION .. "   ") .. (version or L.UNKNOWN), COLOR.text)
	if updated then List.Text(U.Color(COLOR.muted, L.UPDATED .. "   ") .. updated, COLOR.text) end
	List.Gap(6)
	List.Header(L.LINKS)
	Link("CurseForge", C.LINKS.curseforge)
	Link("GitHub", C.LINKS.github)
	Link(L.REPORT_ISSUE, C.LINKS.issues)
	List.Gap(6)
	List.Header(L.CREDITS)
	List.Text(L.CREDITS_GEAR, COLOR.muted)
	List.Text(L.CREDITS_TALENTS, COLOR.muted)
	List.Text(L.CREDITS_MAPS, COLOR.muted)
	return 1
end

ns.Pages.Register({ key = "about", label = L.TAB_ABOUT, order = 99, Render = Render })

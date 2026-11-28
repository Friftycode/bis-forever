local _, ns = ...
local C, L, U = ns.C, ns.L, ns.U

local Tooltip = {}
ns.Tooltip = Tooltip

local function SpecNames(matches)
	local names = {}
	for _, match in ipairs(matches) do
		names[#names + 1] = match.spec.name .. (match.tag == "Realistic" and L.REALISTIC_SUFFIX or "")
	end
	return table.concat(names, ", ")
end

local function AddLines(tooltip, id)
	if not (id and ns.char) then return end
	local matches = ns.Gear.SpecsWithItem(U.PlayerClass(), id)
	local wished = ns.Wishlist.Has(id)
	if #matches == 0 and not wished then return end
	tooltip:AddLine(" ")
	if wished then
		tooltip:AddLine(U.Icon(C.TEX.STAR, 14) .. " " .. L.ON_WISHLIST, C.COLOR.gold[1], C.COLOR.gold[2], C.COLOR.gold[3])
	end
	if #matches > 0 then
		tooltip:AddLine(L.TOOLTIP_BIS:format(SpecNames(matches)), C.COLOR.accent[1], C.COLOR.accent[2], C.COLOR.accent[3], true)
	end
	tooltip:Show()
end

local function ItemIdFromTooltip(tooltip)
	local _, link = tooltip:GetItem()
	return link and tonumber(link:match("item:(%d+)"))
end

function Tooltip.Hook()
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
			if tooltip == GameTooltip or tooltip == ItemRefTooltip then pcall(AddLines, tooltip, data and data.id) end
		end)
	elseif GameTooltip.HookScript then
		GameTooltip:HookScript("OnTooltipSetItem", function(tooltip)
			pcall(AddLines, tooltip, ItemIdFromTooltip(tooltip))
		end)
	end
end

local _, ns = ...

local Pages = { ordered = {}, byKey = {} }
ns.Pages = Pages

function Pages.Register(page)
	Pages.byKey[page.key] = page
	table.insert(Pages.ordered, page)
	table.sort(Pages.ordered, function(a, b) return a.order < b.order end)
end

function Pages.Get(key)
	return Pages.byKey[key] or Pages.ordered[1]
end

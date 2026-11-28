local ROOT = (arg[0]:match("^(.*)test/[^/]+$") or "./")
dofile(ROOT .. "test/mockwow.lua")
local ns={}
local files={}
for l in io.lines(ROOT .. "ForeverBiS/ForeverBiS.toc") do if l:match("%.lua$") then files[#files+1]=l:gsub("\\","/") end end
local ev
for _,f in ipairs(files) do local b=#FRAMES; assert(loadfile(ROOT .. "ForeverBiS/" .. f))("ForeverBiS",ns); if f=="Core/Events.lua" then ev=FRAMES[b+1] end end
local fire=rawget(ev,"_scripts").OnEvent
fire(ev,"ADDON_LOADED","ForeverBiS"); fire(ev,"PLAYER_LOGIN")
SlashCmdList.FOREVERBIS("")
local function rows() local n=0 for _,f in ipairs(FRAMES) do if rawget(f,"_shown") and rawget(f,"entry") and rawget(f,"kind")=="item" then n=n+1 end end return n end
ForeverBiSCharDB.tab="gear"; ForeverBiSCharDB.phase="pre"; ForeverBiSCharDB.showAlt=true
ForeverBiSCharDB.sourceFilter=nil; ns.Main.Refresh(); local all=rows()
ForeverBiSCharDB.sourceFilter="place:Scholomance"; ns.Main.Refresh(); local scholo=rows()
for _,f in ipairs(FRAMES) do if rawget(f,"_shown") and rawget(f,"entry") and rawget(f,"kind")=="item" then assert(ns.Gear.SourceGroup(rawget(f,"entry"))=="place:Scholomance") end end
ForeverBiSCharDB.sourceFilter="place:Nowhere"; ns.Main.Refresh(); assert(ForeverBiSCharDB.sourceFilter==nil,"bad filter not reset")
local order=ns.Gear.SourceGroups((function() local t={} for _,g in ipairs(ns.Data.spec.WARLOCK_DEMO_S.gear) do for _,e in ipairs(g.items) do t[#t+1]=e end end return t end)())
local names={} for _,g in ipairs(order) do names[#names+1]=g.label.."("..g.count..")" end
assert(scholo > 0 and scholo < all, "source filter did not narrow the list")
assert(#order > 3, "too few source groups")
print("filter spec passed", all, scholo)

local mode=arg[1] or "modern"
local ROOT = (arg[0]:match("^(.*)test/[^/]+$") or "./")
dofile(ROOT .. "test/mockwow.lua")
LibStub=nil
if mode=="fallback" then FAIL_TEMPLATES=true; MenuUtil=nil; C_Item.GetItemQualityColor=nil; TooltipDataProcessor=nil; C_Map=nil end
if mode=="questie" then
  NpcDB={IdsByName=function() return {1234} end, spawns=function() return {[33]={{28.4,75.8}}} end}
  GetSpellBonusDamage=function() return 334 end; GetSpellCritChance=function() return 6.2 end
  GetSpellHitModifier=function() return 4 end; GetHaste=function() return 2 end
end
if mode=="libs" then
  local libs={}
  LibStub=setmetatable({},{__call=function(_,n) return libs[n] end})
  libs["LibDataBroker-1.1"]={NewDataObject=function(_,n,o) return o end}
  libs["LibDBIcon-1.0"]={Register=function() end, Show=function() end, Hide=function() end}
end
UnitLevel=function() return 44 end
-- fake legacy talent API from a real build, with a few points missing
local ns={}
local files={}
for l in io.lines(ROOT .. "ForeverBiS/ForeverBiS.toc") do if l:match("%.lua$") then files[#files+1]=l:gsub("\\","/") end end
local eventsFrame
for _,f in ipairs(files) do
  local before=#FRAMES
  assert(loadfile(ROOT .. "ForeverBiS/" .. f))("ForeverBiS",ns)
  if f=="Core/Events.lua" then eventsFrame=FRAMES[before+1] end
end
local fire=rawget(eventsFrame,"_scripts").OnEvent
-- player talent tree: Demonology build with first 30 order points
do
  local T=ns.Talents; local build=T.specs.WARLOCK_DEMO_S.raid[1]
  local have={}
  for i=1,30 do local id=build.order[i]; have[id]=(have[id] or 0)+1 end
  local tabs={{},{},{}}
  for _,id in ipairs(T.classNodes.WARLOCK) do local n=T.nodes[id]; table.insert(tabs[n[2]],{n[3],n[4],have[id] or 0, n[5]}) end
  if mode~="fallback" then
    GetNumTalentTabs=function() return 3 end
    GetNumTalents=function(t) return #tabs[t] end
    GetTalentInfo=function(t,i) local x=tabs[t][i]; return "n","i",x[1],x[2],x[3],x[4] end
    UnitCharacterPoints=function() return 5 end
    LEARNED_CALLS={}
    LearnTalent=function(t,i) table.insert(LEARNED_CALLS,{t,i}); local x=tabs[t][i]; x[3]=x[3]+1 end
    TABS=tabs
  end
end
ForeverBiSCharDB={tab="raid"}
fire(eventsFrame,"ADDON_LOADED","ForeverBiS"); fire(eventsFrame,"PLAYER_LOGIN")
assert(ForeverBiSCharDB.tab=="gear" and ForeverBiSCharDB.phase=="t1","old raid tab not moved to gear/t1")
assert(ForeverBiSCharDB.spec=="WARLOCK_AFF", "default spec "..tostring(ForeverBiSCharDB.spec))
SlashCmdList.FOREVERBIS("")
local main=ns.Main.frame; assert(main and rawget(main,"_shown"),"main not shown")
ns.Wishlist.Toggle(22267); ns.Wishlist.Toggle(18407); ns.Wishlist.Toggle(999999); ns.Wishlist.Toggle(18407)
local renders, talentViews = 0, 0
for key in pairs(ns.Data.spec) do
  for _,page in ipairs(ns.Pages.ordered) do
    for _,q in ipairs({"","dire maul","zzz"}) do
      ForeverBiSCharDB.spec=key; ForeverBiSCharDB.tab=page.key; ForeverBiSCharDB.search=q
      ForeverBiSCharDB.showAlt=(renders%2==0); ForeverBiSCharDB.hideOwned=(renders%3==0)
      if page.key=="gear" then
        for _,ph in ipairs(ns.Data.phases) do
          ForeverBiSCharDB.phase=ph.key; ForeverBiSCharDB.sourceFilter=nil; ns.Main.Refresh()
          for _,f in ipairs({"place:Scholomance","craft","quest","place:Nowhere"}) do ForeverBiSCharDB.sourceFilter=f; ns.Main.Refresh() end
        end
      elseif page.key=="talents" then
        for _,k in ipairs({"lev","dun","raid","pvp"}) do
          ForeverBiSCharDB.talentKind[key]=k
          for v=1,4 do ForeverBiSCharDB.talentVariant[key..":"..k]=v; ns.Main.Refresh(); talentViews=talentViews+1 end
        end
      else ns.Main.Refresh() end
      renders=renders+1
    end
  end
end
-- every spec has three budget lists with sources
for key, s in pairs(ns.Data.spec) do
  for level=1,3 do
    local groups=s["budget"..level]
    assert(groups and #groups>0, key.." has no budget "..level)
    for _,g in ipairs(groups) do for _,e in ipairs(g.items) do assert(e.id and e.src and e.src~="", key.." budget entry without source") end end
  end
  assert(#s.budget3>=10, key.." budget 3 is short: "..#s.budget3)
end
-- every spec has a talent build for raid and leveling (direct or borrowed)
local missing={}
for key in pairs(ns.Data.spec) do for _,k in ipairs({"lev","raid","dun"}) do if not ns.TalentModel.Builds(key,k) then missing[#missing+1]=key..":"..k end end end
assert(#missing==0, "missing builds: "..table.concat(missing,", "))
-- own class comparison
ForeverBiSCharDB.spec="WARLOCK_DEMO_S"; ForeverBiSCharDB.talentKind.WARLOCK_DEMO_S="raid"; ForeverBiSCharDB.talentVariant["WARLOCK_DEMO_S:raid"]=1
local p=ns.TalentModel.Player()
if mode~="fallback" then
  assert(p and p.spent==30, "player spent "..tostring(p and p.spent))
  local b=ns.Talents.specs.WARLOCK_DEMO_S.raid[1]
  local matched=ns.TalentModel.Compare(b,p); assert(matched==30,"matched "..matched)
  local step=ns.TalentModel.NextStep(b,p); assert(step==31,"next step "..tostring(step))
end
ForeverBiSCharDB.wishlist={}; ForeverBiSCharDB.tab="wish"; ForeverBiSCharDB.search=""; ns.Main.Refresh()
local opened=0
for _,s in pairs(ns.Data.spec) do for _,g in ipairs(s.gear) do for _,e in ipairs(g.items) do
  if ns.SourceView.CanOpen(e.src) then assert(ns.SourceView.Open(e, main)); opened=opened+1 end end end end
local calls=0
for _,f in ipairs(FRAMES) do
  local t=rawget(f,"_scripts")
  if t then for k,fn in pairs(t) do
    if k=="OnEnter" or k=="OnLeave" or k=="OnMouseDown" or k=="OnMouseUp" then fn(f); calls=calls+1
    elseif k=="OnMouseWheel" then fn(f,1); calls=calls+1
    elseif k=="OnUpdate" then fn(f,0.1); calls=calls+1
    elseif k=="OnClick" then fn(f,"LeftButton"); fn(f,"RightButton"); calls=calls+1
    elseif k=="OnTextChanged" then fn(f); calls=calls+1
    elseif k=="OnDragStart" or k=="OnDragStop" then fn(f); calls=calls+1 end
  end end
  local g=rawget(f,"_gen"); if g then g(f,FAKEROOT()); calls=calls+1 end
end
-- close button closes the whole window and the viewer
SlashCmdList.FOREVERBIS(""); if not rawget(main,"_shown") then SlashCmdList.FOREVERBIS("") end
local e; for _,g in ipairs(ns.Data.spec.WARLOCK_DEMO_S.gear) do for _,it in ipairs(g.items) do if ns.SourceView.CanOpen(it.src) then e=it break end end if e then break end end
ns.SourceView.Open(e, main); local sv=_G.ForeverBiSSourceFrame; assert(rawget(sv,"_shown"))
local cb=rawget(main,"closeButton"); rawget(cb,"_scripts").OnClick(cb,"LeftButton")
assert(not rawget(main,"_shown"),"X did not close main"); assert(not rawget(sv,"_shown"),"viewer stayed open")
for _,c in ipairs({"minimap","minimap","wish","talents","scale 1.1","scale 9","reset",""}) do SlashCmdList.FOREVERBIS(c) end
if mode~="fallback" then
  ForeverBiSCharDB.spec="WARLOCK_DEMO_S"; ForeverBiSCharDB.tab="talents"; ForeverBiSCharDB.talentKind.WARLOCK_DEMO_S="raid"; ForeverBiSCharDB.talentVariant["WARLOCK_DEMO_S:raid"]=1
  SlashCmdList.FOREVERBIS("talents")
  local b=ns.Talents.specs.WARLOCK_DEMO_S.raid[1]
  local learn
  for _,f in ipairs(FRAMES) do if rawget(f,"node") and rawget(f,"player") then learn=f end end
  assert(learn,"no learn button")
  local p1=ns.TalentModel.Player(); local s1,id1=ns.TalentModel.NextStep(b,p1)
  local want=ns.TalentModel.Node(id1)
  LEARNED_CALLS={}
  assert(rawget(learn,"node").id==want.id,"learn button points at wrong talent")
  rawget(learn,"_scripts").OnClick(learn,"LeftButton")
  local c=LEARNED_CALLS[1]; assert(c,"LearnTalent not called")
  local x=TABS[c[1]][c[2]]; assert(c[1]==want.tree and x[1]==want.row and x[2]==want.col,"learned wrong position")
  local p2=ns.TalentModel.Player(); assert(p2.spent==p1.spent+1,"after learn spent "..p2.spent)
  assert(ns.TalentModel.NextStep(b,p2)==s1+1,"next step after learn")
  InCombatLockdown=function() return true end
  local ok,msg=ns.TalentModel.Learn(p2, ns.TalentModel.Node(b.order[32])); assert(not ok and msg==ns.L.LEARN_COMBAT,"combat guard")
  InCombatLockdown=nil
  print("learn test passed:", want.name)
end
-- the left column shows what each slot is meant to have: green when worn, red when not
do
  ForeverBiSCharDB.spec="WARLOCK_DEMO_S"; ForeverBiSCharDB.tab="gear"; ForeverBiSCharDB.phase="pre"; ForeverBiSCharDB.search=""
  local spec=ns.Gear.View(ns.Data.spec.WARLOCK_DEMO_S, ns.Data.phaseByKey.pre)
  local hands, neck = ns.Gear.Target(spec,10), ns.Gear.Target(spec,2)
  assert(hands and neck, "targets")
  local r1, r2 = ns.Gear.Target(spec,11), ns.Gear.Target(spec,12)
  assert(r1 and r2 and r1.id~=r2.id, "two rings, two different targets")
  local old=GetInventoryItemID
  GetInventoryItemID=function(_,s) if s==10 then return hands.id end if s==2 then return 999999 end return old(nil,s) end
  local seen={}
  for _,b in ipairs(ns.Main.dollButtons) do
    local o=b.SetBackdropBorderColor
    b.SetBackdropBorderColor=function(self,r,g,bl,a) seen[self.inv]={r,g,bl}; if o then return o(self,r,g,bl,a) end end
  end
  if not rawget(ns.Main.frame,"_shown") then ns.Main.frame:Show() end
  ns.Main.Refresh()
  local green, red = ns.C.WORN.BiS, ns.C.WORN.upgrade
  -- without the backdrop template (fallback) there is no frame colour to read
  if mode~="fallback" then
    assert(seen[10] and seen[10][1]==green[1] and seen[10][2]==green[2], "worn target is green")
    assert(seen[2] and seen[2][1]==red[1] and seen[2][2]==red[2], "missing target is red")
  end
  for _,b in ipairs(ns.Main.dollButtons) do
    if b.inv==10 then assert(b.target.id==hands.id and b.where=="equipped","hands target worn") end
    if b.inv==2 then assert(b.target.id==neck.id and b.where~="equipped","neck target not worn "..tostring(b.where).." "..tostring(rawget(ns.Main.frame,"_shown"))) end
  end
  GetInventoryItemID=old
  print("doll target test passed", hands.id, neck.id)
end
print(mode,"renders",renders,"talent views",talentViews,"viewer opens",opened,"handlers",calls)

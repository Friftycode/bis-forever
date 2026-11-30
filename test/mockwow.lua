local function noop() end
FRAMES={}
local Obj = {}
local special = {
  GetStringHeight=function() return 14 end, NumLines=function() return 0 end,
  IsShown=function(s) return rawget(s,"_shown") end,
  Show=function(s) rawset(s,"_shown",true); local t=rawget(s,"_scripts"); if t and t.OnShow then t.OnShow(s) end end,
  Hide=function(s) rawset(s,"_shown",false); local t=rawget(s,"_scripts"); if t and t.OnHide then t.OnHide(s) end end,
  SetScript=function(s,n,f) local t=rawget(s,"_scripts") or {}; rawset(s,"_scripts",t); t[n]=f end,
  HookScript=function(s,n,f) local t=rawget(s,"_scripts") or {}; rawset(s,"_scripts",t); t[n]=f end,
  GetScript=function(s,n) local t=rawget(s,"_scripts"); return t and t[n] end,
  GetPoint=function() return "CENTER",nil,"CENTER",0,0 end,
  GetCenter=function() return 100,100 end, GetEffectiveScale=function() return 1 end,
  GetWidth=function() return 140 end, GetHeight=function() return 196 end, GetFrameLevel=function() return 1 end, GetStringWidth=function() return 50 end, GetText=function(s) return rawget(s,"_text") or "" end,
  SetText=function(s,t) rawset(s,"_text",t) end, GetChecked=function() return true end,
  SetupMenu=function(s,gen) rawset(s,"_gen",gen) end, GetParent=function(s) return rawget(s,"_parent") end,
}
special.SetShown=function(s,v) if v then special.Show(s) else special.Hide(s) end end
local FIELDS={Inset=1,CloseButton=1,TitleText=1,TitleContainer=1,PortraitContainer=1,Instructions=1,portrait=1,fallback=1,specButton=1}
Obj.__index=function(t,k)
  if FIELDS[k] then return nil end
  if type(k)=="string" and k:match("^%l") then return nil end
  if special[k] then return special[k] end
  if type(k)=="string" and k:match("^Create") then return function(self) local o=setmetatable({},Obj); rawset(o,"_parent",self); return o end end
  return noop
end
function CreateFrame(ftype,name,parent,template)
  local _p=parent
  local MOD={ButtonFrameTemplate=1,PortraitFrameTemplate=1,WowStyle1DropdownTemplate=1,SearchBoxTemplate=1,PanelTabButtonTemplate=1}
  if FAIL_TEMPLATES and MOD[template or ""] then error("no template "..template) end
  local f=setmetatable({},Obj); rawset(f,"_parent",_p); FRAMES[#FRAMES+1]=f; if name then _G[name]=f end; return f
end
UIParent=CreateFrame(); Minimap=CreateFrame(); GameTooltip=CreateFrame()
UISpecialFrames={}; SlashCmdList={}; tinsert=table.insert; wipe=function(t) for k in pairs(t) do t[k]=nil end return t end
GameTooltip_Hide=noop; HandleModifiedItemClick=noop; ChatEdit_InsertLink=noop; DressUpItemLink=noop
GetInventoryItemID=function(_,s) local m={[10]=18407,[7]=20538,[16]=11922,[5]=10215} return m[s] end
GetInventoryItemLink=function(_,s) local id=GetInventoryItemID(nil,s); if id then return "|cff|Hitem:"..id..":"..(s==16 and "36" or "")..":::|h[x]|h|r" end end
GetInventorySlotInfo=function() return 1,"Interface\\x" end
C_Item={GetItemInfo=function(id) if id==18407 then return "Felcloth Gloves","link",3 end end,
  GetItemInfoInstant=function(id) return id,"Weapon","Sword", id==11922 and "INVTYPE_WEAPON" or "INVTYPE_CLOTH" end,
  GetItemIconByID=function() return 134400 end, RequestLoadItemDataByID=noop, GetItemCount=function() return 2 end,
  GetItemQualityColor=function(q) return 0,0.44,0.87,"ff0070dd" end}
C_Spell={GetSpellTexture=function() return 1 end}
C_Timer={After=function(_,f) f() end}
GetCursorPosition=function() return 0,0 end
time=os.time
PanelTemplates_SetNumTabs=noop; PanelTemplates_SetTab=noop; PanelTemplates_TabResize=noop
local function fakeRoot()
  local r={}
  function r:CreateTitle() end
  function r:CreateDivider() end
  function r:CreateButton(t,cb) cb() end
  function r:CreateRadio(t,isSel,setSel) isSel(); setSel() end
  return r
end
MenuUtil={CreateContextMenu=function(owner,gen) gen(owner,fakeRoot()) end}
FAKEROOT=fakeRoot
print=print
UnitClass=function() return "Warlock","WARLOCK" end
UnitName=function() return "Tester" end
UnitFactionGroup=function() return "Alliance" end
GetTime=function() return os.time() end
C_Timer.NewTicker=function(_,f) return {} end
IsModifiedClick=function() return false end
UnitAttackPower=function() return 1000,100,0 end
Enum={TooltipDataType={Item=0}}
local postcalls={}
TooltipDataProcessor={AddTooltipPostCall=function(_,f) postcalls[#postcalls+1]=f end}
POSTCALLS=postcalls
ItemRefTooltip=CreateFrame()
C_Map={GetMapArtLayers=function() return {{layerWidth=1002,layerHeight=668,tileWidth=256,tileHeight=256}} end,
  GetMapArtLayerTextures=function() local t={} for i=1,12 do t[i]=1000+i end return t end,
  SetUserWaypoint=function() end}
UiMapPoint={CreateFromCoordinates=function() return {} end}
C_SuperTrack={SetSuperTrackedUserWaypoint=function() end}
OpenWorldMap=function() end

local ROOT = (arg[0]:match("^(.*)test/[^/]+$") or "./")
dofile(ROOT .. "test/mockwow.lua")
local ns={}
for l in io.lines(ROOT .. "ForeverBiS/ForeverBiS.toc") do if l:match("%.lua$") then assert(loadfile(ROOT .. "ForeverBiS/" .. l:gsub("\\","/")))("ForeverBiS",ns) end end
-- EditBox behaviour for the test
local Obj=getmetatable(CreateFrame())
local focused
local base=Obj.__index
Obj.__index=function(t,k)
  if k=="SetFocus" then return function(s) focused=s end end
  if k=="ClearFocus" then return function(s) if focused==s then focused=nil end end end
  if k=="HasFocus" then return function(s) return focused==s end end
  if k=="HighlightText" then return function(s,a,b) rawset(s,"_hl",a==nil and "all" or (a==0 and b==0 and "none" or "part")) end end
  return base(t,k)
end
local W=ns.Widgets
local parent=CreateFrame("Frame"); local fs=parent:CreateFontString()
local box=W.Selectable(fs, parent)
W.SetText(fs, "|cffff0000Felcloth|r |TInterface\\x:14|t Gloves |Hitem:1|h[Link]|h")
assert(rawget(box,"plain")=="Felcloth  Gloves [Link]", "plain: "..tostring(rawget(box,"plain")))
-- user typing is reverted
rawget(box,"_text")
box:SetText("hacked"); rawget(box,"_scripts").OnTextChanged(box,true)
assert(box:GetText()=="Felcloth  Gloves [Link]","read-only failed")
-- copy icon flow: select text, ctrl+c releases focus
W.SelectText(fs); assert(focused==box and rawget(box,"_hl")=="all","select failed")
IsControlKeyDown=function() return true end
rawget(box,"_scripts").OnKeyDown(box,"C"); assert(focused==nil,"focus not released after copy")
W.SelectText(fs); W.ClearSelection(); assert(focused==nil,"ClearSelection failed")
print("selectable text tests passed")

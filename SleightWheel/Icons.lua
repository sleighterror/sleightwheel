local _, SW = ...
local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
f:SetSize(400,390); f:SetPoint("CENTER"); f:SetFrameStrata("TOOLTIP"); f:EnableMouse(true)
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16}); f:SetBackdropColor(.04,.04,.06,1); f:Hide()
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal"); title:SetPoint("TOP",0,-15); title:SetText("Choose an icon")
local icons, page, callback={},1,nil
local cells={}; local info=f:CreateFontString(nil,"OVERLAY","GameFontHighlight"); info:SetPoint("BOTTOM",0,18)
local function refresh()
 for i,b in ipairs(cells) do local v=icons[(page-1)*64+i]; b.value=v; if v then b.texture:SetTexture(SW.IconTexture(v)); b:Show() else b:Hide() end end
 info:SetText(page.." / "..math.max(1,math.ceil(#icons/64)))
end
for i=1,64 do
 local b=CreateFrame("Button",nil,f); b:SetSize(36,36); b:SetPoint("TOPLEFT",25+((i-1)%8)*44,-40-math.floor((i-1)/8)*39)
 b.texture=b:CreateTexture(nil,"ARTWORK"); b.texture:SetAllPoints(); b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
 b:SetScript("OnClick",function(self) if callback and self.value then callback(self.value); f:Hide() end end); cells[i]=b
end
for _,d in ipairs({-1,1}) do local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(80,24); b:SetPoint("BOTTOM",d*125,12); b:SetText(d==-1 and "Previous" or "Next"); b:SetScript("OnClick",function() page=math.max(1,math.min(math.ceil(#icons/64),page+d)); refresh() end) end
function SW.OpenIcons(parent,fn)
 icons={}; local seen={}
 for _,getter in ipairs({GetMacroIcons or false,GetMacroItemIcons or false}) do
  if getter then local t={}; local ok,result=pcall(getter,t); if ok then for _,v in ipairs(type(result)=="table" and result or t) do if (type(v)=="number" or type(v)=="string") and not seen[v] then seen[v]=true; icons[#icons+1]=v end end end end
 end
 if #icons==0 then for _,item in ipairs(SW.catalog) do icons[#icons+1]=item[3] end end
 callback=fn; page=1; refresh(); f:Show()
end
local e=CreateFrame("Frame"); e:RegisterEvent("PLAYER_REGEN_DISABLED"); e:SetScript("OnEvent",function() f:Hide() end)

function SW.CloseIcons() f:Hide(); callback=nil end

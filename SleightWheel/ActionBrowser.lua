local _,SW=...
local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
f:SetSize(440,440); f:SetPoint("CENTER"); f:SetFrameStrata("TOOLTIP"); f:EnableMouse(true); f:Hide()
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16}); f:SetBackdropColor(.04,.04,.06,1)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
local title=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOP",0,-15); title:SetText("Choose an action")
local search=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); search:SetSize(380,25); search:SetPoint("TOP",0,-45); search:SetAutoFocus(false)
search:SetScript("OnEscapePressed",function() f:Hide() end)
local category,page,callback="All",1,nil
local rows,filters={},{}
local info=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); info:SetPoint("BOTTOM",0,18)
local function kind(item) return item[4]=="wheel" and "Wheels" or item[4]=="macro" and "Macros" or item[4]=="emote" and "Emotes" or "Built-in" end
local function refresh()
 local matches={}; local q=search:GetText():lower()
 for _,item in ipairs(SW.catalog) do
  if (category=="All" or kind(item)==category) and (item[1]:lower():find(q,1,true) or tostring(item[2]):lower():find(q,1,true)) then matches[#matches+1]=item end
 end
 local pages=math.max(1,math.ceil(#matches/9)); page=math.max(1,math.min(page,pages))
 for i,b in ipairs(rows) do
  local item=matches[(page-1)*9+i]; b.item=item
  if item then b.icon:SetTexture(SW.IconTexture(SW.ItemIcon(item))); b.name:SetText(item[1]); b.kind:SetText(kind(item)); b:Show() else b:Hide() end
 end
 for k,b in pairs(filters) do b:SetEnabled(k~=category) end
 info:SetText(#matches.." actions | "..page.." / "..pages)
end
for i,k in ipairs({"All","Built-in","Emotes","Macros","Wheels"}) do
 local key=k; local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(76,24); b:SetPoint("TOPLEFT",20+(i-1)*80,-78); b:SetText(k); filters[k]=b
 b:SetScript("OnClick",function() category=key; page=1; refresh() end)
end
for i=1,9 do
 local b=CreateFrame("Button",nil,f); b:SetSize(400,31); b:SetPoint("TOPLEFT",20,-108-(i-1)*32); b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
 b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(27,27); b.icon:SetPoint("LEFT",2,0)
 b.name=b:CreateFontString(nil,"OVERLAY","GameFontNormal"); b.name:SetPoint("LEFT",b.icon,"RIGHT",8,0); b.name:SetWidth(265); b.name:SetJustifyH("LEFT")
 b.kind=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); b.kind:SetPoint("RIGHT",-5,0)
 b:SetScript("OnClick",function(self) if callback and self.item and not InCombatLockdown() then local fn=callback; local item=self.item; f:Hide(); fn(item) end end); rows[i]=b
end
for i,d in ipairs({-1,1}) do local delta=d; local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(85,24); b:SetPoint("BOTTOM",d*150,12); b:SetText(d==-1 and "Previous" or "Next"); b:SetScript("OnClick",function() page=page+delta; refresh() end) end
search:SetScript("OnTextChanged",function() page=1; refresh() end)
f:SetScript("OnHide",function() search:ClearFocus(); callback=nil end)
function SW.OpenActions(parent,fn) if InCombatLockdown() then return end; callback=fn; category="All"; page=1; search:SetText(""); refresh(); f:Show(); search:SetFocus() end
function SW.CloseActions() f:Hide() end
local e=CreateFrame("Frame"); e:RegisterEvent("PLAYER_REGEN_DISABLED"); e:SetScript("OnEvent",function() f:Hide() end)

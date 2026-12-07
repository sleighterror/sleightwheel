local _,SW=...
local root=CreateFrame("Frame","SleightWheelManagement",UIParent,"BackdropTemplate")
SW.management=root
root:SetSize(660,640); root:SetPoint("CENTER"); root:SetFrameStrata("FULLSCREEN_DIALOG"); root:SetClampedToScreen(true)
root:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16}); root:SetBackdropColor(.035,.035,.05,1)
root:EnableMouse(true); root:SetMovable(true); root:Hide()
local function button(parent,text,w,x,y,fn)
 local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate"); b:SetSize(w,25); b:SetPoint("TOPLEFT",x,y); b:SetText(text); b:SetScript("OnClick",fn); return b
end
local title=root:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",20,-18); title:SetText("SleightWheel | "..SW.version)
local drag=CreateFrame("Frame",nil,root); drag:SetPoint("TOPLEFT",10,-5); drag:SetSize(590,38); drag:EnableMouse(true); drag:RegisterForDrag("LeftButton"); drag:SetScript("OnDragStart",function() root:StartMoving() end); drag:SetScript("OnDragStop",function() root:StopMovingOrSizing() end)
local close=CreateFrame("Button",nil,root,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
local info=CreateFrame("Frame",nil,root); info:SetSize(620,540)
local pages={SW.configPanel,SW.editor,SW.appearance,info}
for i,p in ipairs(pages) do
 p:SetParent(root); p:ClearAllPoints(); p:SetPoint("TOP",root,"TOP",0,-80); p:SetFrameStrata("FULLSCREEN_DIALOG"); p:SetFrameLevel(root:GetFrameLevel()+2); p:Hide()
 if i==1 then p:SetSize(440,540) end
 if i==2 then p:SetMovable(false); p:SetScript("OnDragStart",nil); p:SetScript("OnDragStop",nil); p:SetBackdropColor(0,0,0,0) end
 if i==3 then p:SetSize(460,540); p:SetBackdropColor(0,0,0,0) end
end
local tabs={}; local current=1
local preview=false
local function stopPreview() preview=false; if SW.previewFrame then SW.previewFrame:Hide() end end
local function selectTab(i)
 stopPreview(); for _,p in ipairs(pages) do p:Hide() end
 current=i; for n,b in ipairs(tabs) do b:SetEnabled(n~=i) end
 if i==2 then SW.OpenEditor() elseif i==3 then SW.OpenAppearance() else pages[i]:Show() end
end
for i,name in ipairs({"Config","Wheels","Appearance","Info"}) do local n=i; tabs[i]=button(root,name,150,20+(i-1)*155,-45,function() selectTab(n) end) end
function SW.OpenManagement(tab)
 if InCombatLockdown() then return end
 SW.Close(); SW.ResetActivation(); root:Show(); selectTab(tab or current)
end
function SW.CloseManagement() root:Hide() end
root:SetScript("OnHide",function() stopPreview(); for _,p in ipairs(pages) do p:Hide() end; SW.CloseIcons(); SW.CloseActions(); SW.ResetActivation() end)
local check=CreateFrame("CheckButton",nil,SW.configPanel,"UICheckButtonTemplate"); check:SetPoint("TOPLEFT",16,-430); check:SetSize(26,26)
local checkLabel=SW.configPanel:CreateFontString(nil,"OVERLAY","GameFontNormal"); checkLabel:SetPoint("LEFT",check,"RIGHT",4,0); checkLabel:SetText("Show minimap launcher")
check:SetScript("OnClick",function(self) SW.config.showMinimap=not not self:GetChecked(); SW.RefreshMinimap() end)
SW.configPanel:HookScript("OnShow",function() check:SetChecked(SW.config.showMinimap) end)
local function text(parent,value,y,font)
 local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight"); t:SetPoint("TOP",0,y); t:SetWidth(570); t:SetText(value); return t
end
text(info,"SleightWheel",-35,"GameFontNormalLarge"); text(info,"Developed by SleightError",-70); text(info,"Your game. Your controls. Your wheel.",-105)
text(info,"Free and open source. MIT licensed.",-150); text(info,"Activate with your configured modifier or /swheel.\nScroll to change wheels; select with directional keys.",-185)
local url=CreateFrame("EditBox",nil,info,"InputBoxTemplate"); url:SetSize(420,28); url:SetPoint("TOP",0,-290); url:SetAutoFocus(false); url:Hide(); url:SetScript("OnEscapePressed",function(self) self:ClearFocus(); self:Hide() end)
button(info,"Visit SleightError.com",220,200,-245,function() url:SetText("https://sleighterror.com"); url:Show(); url:SetFocus(); url:HighlightText() end)
text(info,"Copy the link to open it in your browser.",-330,"GameFontHighlightSmall")
local ap=SW.appearance
for i,p in ipairs({{"Center",0,0},{"Left",-1,0},{"Right",1,0},{"Above",0,1},{"Below",0,-1}}) do
 button(ap,p[1],80,22+(i-1)*84,-350,function() local d=math.min(260,math.max(180,SW.config.wheelRadius+70)); SW.config.wheelX=p[2]*d; SW.config.wheelY=p[3]*d; SW.RefreshAppearanceControls() end)
end
-- Independent visual-only preview, never enables secure or keyboard input.
local pv=CreateFrame("Frame",nil,UIParent); SW.previewFrame=pv; pv:SetSize(380,380); pv:SetFrameStrata("TOOLTIP"); pv:EnableMouse(false); pv:Hide()
local bg=pv:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.025,.025,.035,1)
local pt=pv:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); pt:SetPoint("CENTER"); local cells={}
for i=1,8 do local cell=CreateFrame("Frame",nil,pv); cell:EnableMouse(false); cell.icon=cell:CreateTexture(nil,"ARTWORK"); cell.icon:SetAllPoints(); cell.label=cell:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); cell.label:SetPoint("TOP",cell,"BOTTOM",0,-4); cell.dir=cell:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); cell.dir:SetPoint("BOTTOM",cell,"TOP",0,3); cell.dir:SetText(({"N","NE","E","SE","S","SW","W","NW"})[i]); cells[i]=cell end
pv:SetScript("OnUpdate",function()
 local c=SW.config; pv:SetScale(c.wheelScale); pv:SetAlpha(c.wheelOpacity); pv:ClearAllPoints(); pv:SetPoint("CENTER",UIParent,"CENTER",c.wheelX,c.wheelY); bg:SetAlpha(c.backgroundOpacity); pt:SetText(SW.menus[SW.page].name); pt:SetTextColor(c.labelR,c.labelG,c.labelB)
 for i,cell in ipairs(cells) do local a=math.rad(90-(i-1)*45); local item=SW.menus[SW.page].items[i]; cell:ClearAllPoints(); cell:SetPoint("CENTER",pv,"CENTER",math.cos(a)*c.wheelRadius,math.sin(a)*c.wheelRadius); cell:SetSize(c.iconSize,c.iconSize); cell.icon:SetTexture(SW.IconTexture(SW.ItemIcon(item))); cell.label:SetText(item[1]); cell.label:SetTextColor(c.labelR,c.labelG,c.labelB); cell.label:SetShown(c.showLabels); cell.dir:SetShown(c.showDirections) end
end)
button(ap,"Toggle visual preview",195,22,-390,function() preview=not preview; pv:SetShown(preview) end)
-- Standalone minimap launcher; no external libraries required.
local mini=CreateFrame("Button","SleightWheelMinimapButton",Minimap); mini:SetSize(32,32); mini:SetFrameStrata("MEDIUM"); mini:RegisterForClicks("LeftButtonUp","RightButtonUp"); mini:RegisterForDrag("LeftButton"); mini:Hide()
local icon=mini:CreateTexture(nil,"ARTWORK"); icon:SetSize(20,20); icon:SetPoint("CENTER"); icon:SetTexture(SW.brandIcon)
local border=mini:CreateTexture(nil,"OVERLAY"); border:SetSize(52,52); border:SetPoint("TOPLEFT"); border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
function SW.RefreshMinimap()
 local a=math.rad(SW.config.minimapAngle); mini:ClearAllPoints(); mini:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*(Minimap:GetWidth()/2+5),math.sin(a)*(Minimap:GetHeight()/2+5)); mini:SetShown(SW.config.showMinimap); check:SetChecked(SW.config.showMinimap)
end
mini:SetScript("OnClick",function(_,key) if key=="RightButton" then SleightWheel_Toggle() else if root:IsShown() then root:Hide() else SW.OpenManagement() end end end)
mini:SetScript("OnDragStart",function(self) self:SetScript("OnUpdate",function() local x,y=GetCursorPosition(); local scale=Minimap:GetEffectiveScale(); local mx,my=Minimap:GetCenter(); SW.config.minimapAngle=math.deg(math.atan2(y/scale-my,x/scale-mx)); SW.RefreshMinimap() end) end)
mini:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
mini:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetText("SleightWheel"); GameTooltip:AddLine("Left-click: Settings",1,1,1); GameTooltip:AddLine("Right-click: Open wheel",1,1,1); GameTooltip:AddLine("Left-drag: Move icon",.7,.7,.7); GameTooltip:Show() end); mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
function SW.RegisterSettings()
 if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
  local p=CreateFrame("Frame",nil,UIParent); p.name="SleightWheel"; button(p,"Open SleightWheel",220,20,-30,function() SW.OpenManagement() end)
  local category=Settings.RegisterCanvasLayoutCategory(p,"SleightWheel"); Settings.RegisterAddOnCategory(category)
 end
end
-- Transfer dialog: explicit preview and confirmation, no code execution.
local transfer=CreateFrame('Frame',nil,root,'BackdropTemplate'); transfer:SetSize(610,470); transfer:SetPoint('CENTER'); transfer:SetFrameStrata('TOOLTIP'); transfer:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=16}); transfer:SetBackdropColor(.035,.035,.05,1); transfer:EnableMouse(true); transfer:Hide()
local heading=text(transfer,'Import / Export',-16,'GameFontNormalLarge')
local status=text(transfer,'Copy an export or paste a code to import.',-350,'GameFontHighlightSmall')
local scroll=CreateFrame('ScrollFrame',nil,transfer,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',20,-85); scroll:SetSize(550,250)
local edit=CreateFrame('EditBox',nil,scroll); edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetFontObject(ChatFontNormal); edit:SetWidth(545); edit:SetMaxLetters(250000); scroll:SetScrollChild(edit); edit:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
local selected,staged,stagedText
local apply=button(transfer,'Confirm import',170,220,-410,function()
 if not staged or stagedText~=edit:GetText() then return end
 local ok,err=pcall(SW.ApplyTransfer,staged); if not ok then status:SetText(tostring(err)); return end
 transfer:Hide(); SW.OpenManagement(2); print('SleightWheel: Import complete.')
end); apply:Disable()
local function invalidate() staged=nil; stagedText=nil; apply:Disable() end
edit:SetScript('OnTextChanged',invalidate)
local function export(index) local ok,code=pcall(SW.ExportData,index); if not ok then status:SetText(tostring(code)); return end; edit:SetText(code); edit:SetFocus(); edit:HighlightText(); status:SetText('Ctrl+C to copy. Linked wheels are included.') end
button(transfer,'Export selected wheel',180,20,-45,function() export(selected) end)
button(transfer,'Export all settings',180,210,-45,function() export(nil) end)
button(transfer,'Validate import',170,20,-410,function()
 invalidate(); local code=edit:GetText(); local ok,data=pcall(SW.ParseTransfer,code); if not ok then status:SetText('Invalid import: '..tostring(data)); return end
 staged,stagedText=data,code; status:SetText((data.mode=='all' and 'REPLACE all wheels and settings' or 'APPEND imported wheels')..' | '..#data.list..' wheel(s) | '..data.missing..' missing macro reference(s).'); apply:Enable()
end)
button(transfer,'Close',170,410,-410,function() transfer:Hide() end)
transfer:SetScript('OnHide',function() edit:ClearFocus(); invalidate() end)
root:HookScript('OnHide',function() transfer:Hide() end)
function SW.OpenTransfer(index) if InCombatLockdown() then return end; selected=index; edit:SetText(''); status:SetText('Copy an export or paste a code to import.'); transfer:Show(); edit:SetFocus() end

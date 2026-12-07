local _, SW = ...
local f=CreateFrame("Frame","SleightWheelEditor",UIParent,"BackdropTemplate")
SW.editor=f
f:SetSize(620,540); f:SetPoint("CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG")
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16}); f:SetBackdropColor(.04,.04,.06,.98)
f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing); f:Hide()
local wheel,slot=1,1
local refresh
local function label(t,x,y)
 local a=f:CreateFontString(nil,"OVERLAY","GameFontNormal"); a:SetPoint("TOPLEFT",x,y); a:SetText(t); return a
end
local function button(t,x,y,w,fn)
 local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(w,25); b:SetPoint("TOPLEFT",x,y); b:SetText(t); b:SetScript("OnClick",fn); return b
end
local function edit(x,y,w)
 local e=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); e:SetSize(w,25); e:SetPoint("TOPLEFT",x,y); e:SetAutoFocus(false); e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end); return e
end
local function current() return SW.menus[wheel].items[slot] end
local function change(fn) return function() if InCombatLockdown() then return end; SW.Close(); fn(); refresh() end end
label("SleightWheel | Wheel Editor",20,-18)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT"); close:Hide()
local counter=label("",110,-57)
button("Previous",20,-48,85,change(function() wheel=(wheel-2)%#SW.menus+1 end))
button("Next",230,-48,85,change(function() wheel=wheel%#SW.menus+1 end))
button("New wheel",330,-48,120,change(function() local m={name="New wheel",id=SW.NewWheelID(),items={}}; for i=1,8 do m.items[i]=SW.Copy(SW.catalog[1]) end; table.insert(SW.menus,m); wheel=#SW.menus end))
-- Blizzard StaticPopup frames normally sit below our FULLSCREEN_DIALOG manager.
-- Raise only this confirmation, then restore the shared popup frame on hide.
local function showConfirmation(which, data)
    local popup=StaticPopup_Show(which,nil,nil,data)
    if not popup then return end
    if not popup.SleightWheelRestoreLayer then
        popup.SleightWheelRestoreLayer=true
        popup:HookScript("OnHide",function(self)
            if self.SleightWheelOriginalLayer then
                self:SetFrameStrata(self.SleightWheelOriginalLayer)
                self.SleightWheelOriginalLayer=nil
            end
        end)
    end
    if not popup.SleightWheelOriginalLayer then popup.SleightWheelOriginalLayer=popup:GetFrameStrata() end
    popup:SetFrameStrata("TOOLTIP")
end
StaticPopupDialogs.SLEIGHTWHEEL_DELETE={text="Delete this wheel?",button1="Delete",button2="Cancel",timeout=0,whileDead=true,hideOnEscape=true,OnAccept=function(_,data) if not InCombatLockdown() and #SW.menus>1 then table.remove(SW.menus,data); wheel=math.min(wheel,#SW.menus); SW.page=1; refresh() end end}
button("Delete",460,-48,135,function() if #SW.menus>1 then showConfirmation("SLEIGHTWHEEL_DELETE",wheel) else print("SleightWheel: Keep at least one wheel.") end end)
label("Wheel name",20,-90); local name=edit(110,-84,260)
button("Rename",380,-84,100,change(function() local t=name:GetText():match("^%s*(.-)%s*$"); if t~="" then SW.menus[wheel].name=t end end))
button("Move earlier",20,-120,140,change(function() if wheel>1 then SW.menus[wheel],SW.menus[wheel-1]=SW.menus[wheel-1],SW.menus[wheel]; wheel=wheel-1 end end))
button("Move later",170,-120,140,change(function() if wheel<#SW.menus then SW.menus[wheel],SW.menus[wheel+1]=SW.menus[wheel+1],SW.menus[wheel]; wheel=wheel+1 end end))
local dirs={"N","NE","E","SE","S","SW","W","NW"}; local slots={}
for i=1,8 do
 local n=i; local angle=math.rad(90-(i-1)*45)
 local b=CreateFrame("Button",nil,f); b:SetSize(44,44); b:SetPoint("CENTER",f,"TOPLEFT",155+105*math.cos(angle),-295+105*math.sin(angle)); b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
 b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetAllPoints(); b.caption=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); b.caption:SetPoint("TOP",b,"BOTTOM",0,-3); b.caption:SetWidth(95)
 b:SetScript("OnClick",change(function() slot=n end)); slots[i]=b
end
local selected=label("",330,-165)
label("Assign action",330,-190)
local catalogIndex=1
local function rebuildCatalog()
 for i=#SW.catalog,1,-1 do if SW.catalog[i][4]=="macro" then table.remove(SW.catalog,i) end end
 local a,b=GetNumMacros()
 local function add(i) local n,icon=GetMacroInfo(i); if n then table.insert(SW.catalog,{n,n,icon or "INV_Misc_QuestionMark","macro"}) end end
 for i=1,a do add(i) end
 for i=1,b do add((MAX_ACCOUNT_MACROS or 120)+i) end
 catalogIndex=1
end
local catalogText=label("",330,-220)
button("Browse actions",330,-245,255,function()
 SW.RebuildWheelCatalog(SW.menus[wheel].id)
 SW.OpenActions(f,function(item)
  if not InCombatLockdown() then SW.menus[wheel].items[slot]=SW.Copy(item); refresh() end
 end)
end)
label("Custom label",330,-285); local custom=edit(335,-305,250)
label("Icon name, path or file ID",330,-340); local icon=edit(335,-360,250)
local inherit=button("Use macro icon",20,-450,220,change(function() if current()[4]=="macro" then current().iconOverride=nil end end))
button("Apply label / icon",330,-395,255,change(function() local t=custom:GetText(); local v=icon:GetText(); if t~="" and t~=SW.ItemLabel(current()) then current()[1]=t; current().labelOverride=true end; if v~="" and v~=tostring(SW.ItemIcon(current())) then current()[3]=tonumber(v) or v; current().iconOverride=true end end))
button("Clear segment",330,-430,255,change(function() SW.menus[wheel].items[slot]=SW.Copy(SW.catalog[1]) end))
StaticPopupDialogs.SLEIGHTWHEEL_RESET={text="Replace all custom wheels with defaults?",button1="Reset",button2="Cancel",timeout=0,whileDead=true,hideOnEscape=true,OnAccept=function() if not InCombatLockdown() then SW.ResetMenus(); wheel=1; slot=1; refresh() end end}
button("Restore default wheels",20,-485,220,function() showConfirmation("SLEIGHTWHEEL_RESET") end)
button("Done",470,-485,115,function() SW.CloseManagement() end)
label("Changes save automatically.",20,-518)
refresh=function()
 wheel=math.max(1,math.min(wheel,#SW.menus)); SW.page=math.min(SW.page,#SW.menus)
 counter:SetText(wheel.." / "..#SW.menus); name:SetText(SW.menus[wheel].name)
 for i,b in ipairs(slots) do local item=SW.menus[wheel].items[i]; b.icon:SetTexture(SW.IconTexture(SW.ItemIcon(item))); b.caption:SetText(dirs[i]..": "..SW.ItemLabel(item)); if i==slot then b:LockHighlight() else b:UnlockHighlight() end end
 selected:SetText("Selected: "..dirs[slot]); catalogText:SetText(current()[4]=="wheel" and "Linked wheel" or current()[4]=="macro" and "Player macro" or current()[4]=="emote" and "Emote" or "Interface / gameplay"); custom:SetText(SW.ItemLabel(current())); icon:SetText(tostring(SW.ItemIcon(current()))); inherit:SetEnabled(current()[4]=="macro")
end
function SW.OpenEditor() if InCombatLockdown() then return end; SW.Close(); SW.ResetActivation(); rebuildCatalog(); refresh(); f:Show() end
f:SetScript("OnHide",function() name:ClearFocus(); custom:ClearFocus(); icon:ClearFocus(); SW.ResetActivation(); if SW.CloseActions then SW.CloseActions() end; if SW.CloseIcons then SW.CloseIcons() end end)
local events=CreateFrame("Frame"); events:RegisterEvent("PLAYER_REGEN_DISABLED"); events:SetScript("OnEvent",function() f:Hide() end)


button("Browse icons",330,-460,255,function() SW.OpenIcons(f,function(v) if not InCombatLockdown() then current()[3]=v; current().iconOverride=true; refresh() end end) end)
button("Import / Export",330,-518,255,function() SW.OpenTransfer(wheel) end)

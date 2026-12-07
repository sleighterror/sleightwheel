local _, SW = ...
local panel = CreateFrame("Frame", "SleightWheelSettingsPanel", UIParent)
SW.configPanel=panel
panel.name = "SleightWheel"
panel:Hide()
local title = panel:CreateFontString(nil,"ARTWORK","GameFontNormalLarge")
title:SetPoint("TOPLEFT",16,-16)
title:SetText("SleightWheel | v" .. SW.version)
local controls = {}
local function label(text,x,y)
    local f=panel:CreateFontString(nil,"ARTWORK","GameFontNormal")
    f:SetPoint("TOPLEFT",x,y); f:SetText(text)
end
local function changed()
    SW.Close(); SW.ResetActivation()
end
local function cycle(key, caption, values, names, x,y)
    label(caption,x,y)
    local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    b:SetSize(175,24); b:SetPoint("TOPLEFT",x,y-19)
    local function refresh()
        local v=SW.config[key]
        for i,k in ipairs(values) do if k==v then b:SetText(names[i]); return end end
        b:SetText(tostring(v))
    end
    b:SetScript("OnClick",function()
        local index=0
        for i,v in ipairs(values) do if v==SW.config[key] then index=i end end
        SW.config[key]=values[index % #values+1]; changed(); refresh()
    end)
    controls[#controls+1]=refresh
end
cycle("activationKey","Activation modifier",{"LALT","RALT","LCTRL","RCTRL","LSHIFT","RSHIFT","NONE"},{"Left Alt","Right Alt","Left Ctrl","Right Ctrl","Left Shift","Right Shift","Disabled"},16,-54)
cycle("activationMode","Activation mode",{"double","single","hold"},{"Double tap","Single tap","Hold"},210,-54)
local message=panel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
message:SetPoint("TOPLEFT",16,-105); message:SetWidth(390); message:SetJustifyH("LEFT")
message:SetText("Click to cycle options. Hold mode: keep modifier held until direction release. Normal WoW toggle binding remains available.")
local capture
local function keyButton(key,caption,x,y)
    label(caption,x,y)
    local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    b:SetSize(175,24); b:SetPoint("TOPLEFT",x,y-19)
    local function refresh() b:SetText(SW.config[key]) end
    b:SetScript("OnClick",function()
        if capture then capture:EnableKeyboard(false); capture.refresh() end
        capture=b; b:SetText("Press a key (Esc cancels)"); b:EnableKeyboard(true)
    end)
    b.refresh=refresh
    b:SetScript("OnKeyDown",function(self,k)
        self:EnableKeyboard(false); capture=nil
        if k~="ESCAPE" then
            local valid = k:match("^[A-Z0-9]$") or k:match("^NUMPAD%d$") or k=="UP" or k=="DOWN" or k=="LEFT" or k=="RIGHT" or k=="SPACE" or k=="TAB" or k=="HOME" or k=="END" or k=="PAGEUP" or k=="PAGEDOWN" or k=="INSERT" or k=="DELETE" or (k:match("^F%d+$") and k~="F12")
            if valid then
                for _,other in ipairs({"upKey","downKey","leftKey","rightKey"}) do
                    if other~=key and SW.config[other]==k then print("SleightWheel: Direction key already assigned."); refresh(); return end
                end
                SW.config[key]=k; changed()
            else print("SleightWheel: Unsupported direction key.") end
        end
        refresh()
    end)
    controls[#controls+1]=refresh
end
keyButton("upKey","North",16,-150); keyButton("downKey","South",210,-150)
keyButton("leftKey","West",16,-205); keyButton("rightKey","East",210,-205)
local function timing(key,caption,min,max,step,y)
    label(caption,16,y)
    local value=panel:CreateFontString(nil,"ARTWORK","GameFontHighlight")
    value:SetPoint("TOPLEFT",260,y)
    local function refresh() value:SetText(string.format("%.0f ms",SW.config[key]*1000)) end
    for i,delta in ipairs({-step,step}) do
        local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
        b:SetSize(30,22); b:SetPoint("TOPLEFT",320+(i-1)*34,y+5); b:SetText(i==1 and "-" or "+")
        b:SetScript("OnClick",function() SW.config[key]=math.max(min,math.min(max,SW.config[key]+delta)); changed(); refresh() end)
    end
    controls[#controls+1]=refresh
end
timing("doubleTapWindow","Double-tap window",.10,.80,.025,-275)
timing("maxTapDuration","Maximum tap duration",.05,.60,.025,-310)
timing("diagonalGrace","Diagonal grace",0,.25,.01,-345)
local reset=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
reset:SetSize(175,26); reset:SetPoint("TOPLEFT",16,-390); reset:SetText("Restore defaults")
reset:SetScript("OnClick",function() for _,k in ipairs({"activationKey","activationMode","doubleTapWindow","maxTapDuration","diagonalGrace","upKey","downKey","leftKey","rightKey","showMinimap","minimapAngle"}) do SW.config[k]=SW.defaults[k] end; if SW.RefreshMinimap then SW.RefreshMinimap() end; changed(); for _,f in ipairs(controls) do f() end end)
local edit=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
edit:SetSize(175,26); edit:SetPoint("TOPLEFT",210,-390); edit:SetText("Edit wheels")
edit:Hide()
local appearance=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
appearance:SetSize(175,26); appearance:SetPoint("TOPLEFT",16,-425); appearance:SetText("Appearance")
appearance:Hide()
panel:SetScript("OnShow",function() SW.Close(); SW.ResetActivation(); for _,f in ipairs(controls) do f() end end)
panel:SetScript("OnHide",function() if capture then capture:EnableKeyboard(false); capture.refresh(); capture=nil end end)

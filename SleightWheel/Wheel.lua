local _, SW = ...
local directions = {"N","NE","E","SE","S","SW","W","NW"}
-- Full-screen input layer captures the wheel regardless of cursor position.
local frame = CreateFrame("Frame", "SleightWheelFrame", UIParent)
frame:SetAllPoints(UIParent)
frame:SetFrameStrata("DIALOG")
frame:EnableMouse(true)
frame:EnableMouseWheel(true)
frame:Hide()
local panel = CreateFrame("Frame", nil, frame)
panel:SetSize(380, 380)
panel:SetPoint("CENTER")
local bg = panel:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetTexture("Interface\\Buttons\\WHITE8X8")
bg:SetVertexColor(0.025, 0.025, 0.035, 0.94)
local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("CENTER", 0, 20)
local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
hint:SetPoint("TOP", title, "BOTTOM", 0, -8)
local status = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
status:SetPoint("TOP", hint, "BOTTOM", 0, -8)
local buttons = {}
function SW.Highlight(index)
    -- LockHighlight/UnlockHighlight on secure action buttons from an insecure
    -- attribute callback can taint combat action dispatch. Update only text
    -- while locked down; preserve native highlight outside combat.
    if not InCombatLockdown() then
        for i, b in ipairs(buttons) do
            if i == index then b:LockHighlight() else b:UnlockHighlight() end
        end
    end
    status:SetText(index and SW.ItemLabel(SW.menus[SW.page].items[index]) or "Choose a direction")
end

SW.frame = frame
SW.page = 1
for i = 1, 8 do
    local index = i
    local angle = math.rad(90 - (i-1)*45)
    -- Secure button keeps Blizzard macro execution on the hardware mouse click.
    local b = CreateFrame("Button", nil, panel, "SecureActionButtonTemplate")
    b:RegisterForClicks("LeftButtonUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetSize(48,48)
    b:SetPoint("CENTER", panel, "CENTER", math.cos(angle)*132, math.sin(angle)*132)
    b.icon = b:CreateTexture(nil,"ARTWORK")
    b.icon:SetAllPoints()
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b.label = b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    b.label:SetPoint("TOP",b,"BOTTOM",0,-4)
    b.dir = b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.dir:SetPoint("BOTTOM",b,"TOP",0,3)
    b.dir:SetText(directions[i])
    -- HookScript runs after the template handles the secure macro click.
    -- SetScript would replace the template handler and break protected execution.
    b:HookScript("OnClick",function(self,mouseButton)
        if mouseButton ~= "LeftButton" or not frame:IsShown() then return end
        -- The experimental live wheel is controlled by a secure handler in combat.
        -- Its normal insecure click callbacks must not attempt to close or navigate it.
        if InCombatLockdown() then return end
        local item = SW.menus[SW.page].items[index]
        if item and item[4] == "macro" then
            if self:GetAttribute("type") ~= "macro" then
                print("SleightWheel: Macro not found: " .. tostring(item[2]))
            end
            SW.Close()
        else
            SW.Select(index)
        end
    end)
    b:SetAttribute("combatSlot", index)
    buttons[i] = b
end
-- Secure combat controller will attach its mouse hooks after this file loads.
SW.combatVisualButtons = buttons
function SW.ApplyAppearance()
    local c=SW.config
    panel:SetScale(c.wheelScale)
    panel:SetAlpha(c.wheelOpacity)
    panel:ClearAllPoints(); panel:SetPoint("CENTER",frame,"CENTER",c.wheelX,c.wheelY)
    bg:SetAlpha(c.backgroundOpacity)
    title:SetTextColor(c.labelR,c.labelG,c.labelB)
    for i,b in ipairs(buttons) do
        local angle=math.rad(90-(i-1)*45)
        b:ClearAllPoints(); b:SetPoint("CENTER",panel,"CENTER",math.cos(angle)*c.wheelRadius,math.sin(angle)*c.wheelRadius)
        b:SetSize(c.iconSize,c.iconSize)
        b.label:SetShown(c.showLabels); b.dir:SetShown(c.showDirections)
        b.label:SetTextColor(c.labelR,c.labelG,c.labelB)
        b:GetHighlightTexture():SetVertexColor(c.highlightR,c.highlightG,c.highlightB)
    end
end
function SW.Refresh()
    SW.ApplyAppearance()
    title:SetText(SW.menus[SW.page].name)
    hint:SetText(SW.page .. "/" .. #SW.menus .. "  |  Scroll to switch")
    for i,b in ipairs(buttons) do
        local item = SW.menus[SW.page].items[i]
        if not InCombatLockdown() then
            local macro = item[4] == "macro" and item[2]
            local exists = macro and (tonumber(GetMacroIndexByName(macro)) or 0) > 0
            b:SetAttribute("type", exists and "macro" or nil)
            b:SetAttribute("macro", exists and macro or nil)
        end
        b.icon:SetTexture(SW.IconTexture(SW.ItemIcon(item)))
        b.label:SetText(SW.ItemLabel(item)..(item[4]=="wheel" and " >" or ""))
    end
    SW.ResetInput()
    if SW.CombatLiveSync then SW.CombatLiveSync() end
end


local _, SW = ...
-- Phase B experimental secure activation. Does NOT operate the production wheel.
-- Only a static visual test panel is toggled; no macros, pages or actions yet.
local panel = CreateFrame("Frame", "SleightWheelCombatTestPanel", UIParent, "SecureHandlerBaseTemplate")
panel:SetSize(250, 115)
panel:SetPoint("CENTER", UIParent, "CENTER", 0, 145)
panel:SetFrameStrata("DIALOG")
local background = panel:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetTexture("Interface\\Buttons\\WHITE8X8")
background:SetVertexColor(.035, .045, .09, .95)
local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -20)
title:SetText("SleightWheel COMBAT TEST")
local info = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
info:SetPoint("TOP", title, "BOTTOM", 0, -10)
info:SetText("Secure toggle: Ctrl+F10\nNo gameplay actions enabled")
panel:Hide()

local toggle = CreateFrame("Button", "SleightWheelCombatToggleButton", UIParent, "SecureHandlerClickTemplate")
-- A bound click target must remain shown, even while the test panel is hidden.
toggle:SetSize(1, 1)
toggle:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 1, -1)
toggle:RegisterForClicks("LeftButtonUp")
toggle:SetAttribute("_onclick", [[
    if button ~= "LeftButton" then return end
    local p = self:GetFrameRef("panel")
    if p:IsShown() then p:Hide() else p:Show() end
]])
toggle:SetFrameRef("panel", panel)
local bound = false

SLASH_SLEIGHTWHEELACTIVATE1 = "/swactivate"
SlashCmdList.SLEIGHTWHEELACTIVATE = function(message)
    local cmd = (message or ""):match("^%s*(.-)%s*$"):lower()
    if cmd == "status" then
        print("SleightWheel activation prototype:", bound and "Ctrl+F10 bound" or "unbound", panel:IsShown() and "panel open" or "panel closed")
        return
    end
    if cmd ~= "bind" and cmd ~= "unbind" then
        print("SleightWheel activation prototype: /swactivate bind | unbind | status")
        return
    end
    if InCombatLockdown() then
        print("SleightWheel activation prototype: bind/unbind only OUT of combat.")
        return
    end
    if cmd == "bind" then
        -- Only this test binding is installed; no permanent user keybind writes.
        SetOverrideBindingClick(toggle, false, "CTRL-F10", "SleightWheelCombatToggleButton", "LeftButton")
        bound = true
        print("SleightWheel activation prototype: Ctrl+F10 toggles the test panel, including in combat.")
    else
        ClearOverrideBindings(toggle)
        bound = false
        panel:Hide()
        print("SleightWheel activation prototype: binding cleared, panel hidden.")
    end
end

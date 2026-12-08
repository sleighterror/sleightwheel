local _, SW = ...
-- EXPERIMENTAL / opt-in: a single preconfigured secure macro button.
-- This file does not change the public wheel or allow its controls in combat.
local button = CreateFrame("Button", "SleightWheelCombatTestButton", UIParent, "SecureActionButtonTemplate")
button:SetSize(70, 70)
button:SetPoint("CENTER", UIParent, "CENTER", 250, -50)
button:SetFrameStrata("DIALOG")
button:RegisterForClicks("LeftButtonUp")
button:SetAttribute("useOnKeyDown", false)
button:Hide()

local backdrop = button:CreateTexture(nil, "BACKGROUND")
backdrop:SetAllPoints()
backdrop:SetTexture("Interface\\Buttons\\WHITE8X8")
backdrop:SetVertexColor(.09, .09, .16, .95)
local icon = button:CreateTexture(nil, "ARTWORK")
icon:SetPoint("CENTER", 0, 8)
icon:SetSize(34, 34)
icon:SetTexture(SW.brandIcon)
local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("BOTTOM", 0, 5)
label:SetText("TEST")
button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

local name
local function info()
    print("SleightWheel combat prototype: /swcombat arm MACRO_NAME (out of combat), /swcombat hide, /swcombat status")
end
SLASH_SLEIGHTWHEELCOMBAT1 = "/swcombat"
SlashCmdList.SLEIGHTWHEELCOMBAT = function(message)
    local cmd, argument = (message or ""):match("^%s*(%S+)%s*(.-)%s*$")
    cmd = cmd and cmd:lower() or ""
    if cmd == "status" then
        print("SleightWheel combat prototype:", button:IsShown() and "visible" or "hidden", name or "(unassigned)")
        return
    end
    if cmd ~= "arm" and cmd ~= "hide" then info(); return end
    if InCombatLockdown() then
        print("SleightWheel combat prototype: configure or hide it AFTER combat.")
        return
    end
    if cmd == "hide" then
        button:Hide()
        button:SetAttribute("type", nil)
        button:SetAttribute("macro", nil)
        name = nil
        print("SleightWheel combat prototype: hidden and disarmed.")
        return
    end
    if not argument or argument == "" then info(); return end
    if (tonumber(GetMacroIndexByName(argument)) or 0) <= 0 then
        print("SleightWheel combat prototype: no player macro named '" .. argument .. "'.")
        return
    end
    -- The secure attributes and visible state are assigned only before combat.
    button:SetAttribute("type", "macro")
    button:SetAttribute("macro", argument)
    name = argument
    button:Show()
    print("SleightWheel combat prototype: armed '" .. argument .. "'. Left-click TEST during combat.")
end

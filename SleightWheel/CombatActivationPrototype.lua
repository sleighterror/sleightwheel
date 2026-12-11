local _, SW = ...
-- EXPERIMENTAL Phase D: preconfigured macro selection in combat; production wheel unchanged.
-- All handlers, bindings and visible frames are prepared outside combat.
-- Existing macro-only saved wheel slots can be snapshotted outside combat.
-- Experimental live mode reuses the existing SW.frame rendering.

local panel = CreateFrame("Frame", "SleightWheelCombatTestPanel", UIParent, "SecureHandlerBaseTemplate")
panel:SetSize(345, 345)
panel:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
panel:SetFrameStrata("DIALOG")
local background = panel:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetTexture("Interface\\Buttons\\WHITE8X8")
background:SetVertexColor(.035, .045, .09, .95)
local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("CENTER", 0, 40)
title:SetText("COMBAT WHEEL TEST")
local info = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
info:SetPoint("TOP", title, "BOTTOM", 0, -8)
info:SetText("Ctrl+F10: toggle | Arrows: release to select")
local result = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
result:SetPoint("CENTER", 0, -14)
result:SetText("No selection yet")
local labels = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
local live = false
local segments = {}
for i = 1, 8 do
    local a = math.rad(90 - (i-1)*45)
    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    text:SetPoint("CENTER", panel, "CENTER", math.cos(a)*130, math.sin(a)*130)
    text:SetText(labels[i])
    segments[i] = text
end
local function highlight(index)
    for i, segment in ipairs(segments) do
        if index == i then segment:SetTextColor(1, .82, .18)
        else segment:SetTextColor(.6, .65, .75) end
    end
end
highlight(nil)
panel:Hide()

local control = CreateFrame("Frame", "SleightWheelCombatDirectionControl", UIParent, "SecureHandlerStateTemplate")
control:SetFrameRef("panel", panel)
-- EXPERIMENT: secure combat-only modifier hold visibility. This runs in a
-- restricted handler, unlike the normal double-tap Lua listener.
-- Only the already-prepared macro snapshot is executed; no Lua state changes
-- or binding registration happens while in combat.
control:SetAttribute("_onstate-holdwheel", [[
    local p = self:GetFrameRef("panel")
    if newstate == "on" then
        if not self:GetAttribute("live") or not self:GetAttribute("enabled") then return end
        self:SetAttribute("holdOpen", true)
        for d=1,4 do self:SetAttribute("held"..d, false) end
        self:SetAttribute("selected", nil)
        self:SetAttribute("armed", true)
        for d=1,4 do
            local key = self:GetAttribute("key"..d)
            self:SetBindingClick(true, key,
                "SleightWheelCombatDirectionTest"..d, "LeftButton")
            -- Modifier-held hardware input is often ALT-UP, not UP.
            local prefix = self:GetAttribute("modPrefix")
            if prefix then
                self:SetBindingClick(true, prefix..key,
                    "SleightWheelCombatDirectionTest"..d, "LeftButton")
            end
        end
        p:Show()
        self:SetAttribute("holdOpenCount", (self:GetAttribute("holdOpenCount") or 0)+1)
    elseif self:GetAttribute("holdOpen") then
        self:SetAttribute("holdOpen", false)
        self:SetAttribute("armed", false)
        self:SetAttribute("highlight", 0)
        self:ClearBindings()
        p:Hide()
    end
]])
local toggle = CreateFrame("Button", "SleightWheelCombatToggleButton", UIParent, "SecureHandlerClickTemplate")
toggle:SetSize(1, 1)
toggle:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 1, -1)
toggle:RegisterForClicks("LeftButtonUp")
toggle:SetFrameRef("panel", panel)
toggle:SetFrameRef("control", control)
toggle:SetAttribute("_onclick", [[
    if button ~= "LeftButton" then return end
    local p = self:GetFrameRef("panel")
    local c = self:GetFrameRef("control")
    c:SetAttribute("activationCount", (c:GetAttribute("activationCount") or 0) + 1)
    if p:IsShown() then
        p:Hide()
        c:SetAttribute("armed", false)
        c:SetAttribute("highlight", 0)
        c:SetAttribute("holdOpen", false)
        c:ClearBindings()
    else
        for d=1,4 do c:SetAttribute("held"..d, false) end
        c:SetAttribute("selected", nil)
        c:SetAttribute("armed", true)
        for d=1,4 do
            c:SetBindingClick(true, c:GetAttribute("key"..d),
                "SleightWheelCombatDirectionTest"..d, "LeftButton")
        end
        p:Show()
    end
]])

-- Four cardinal hardware bindings; simultaneous presses map to diagonals.
-- This intentionally mirrors the selection logic in the existing Secure.lua.
local pre = [[
    self:SetAttribute("type", nil)
    self:SetAttribute("macro", nil)
    if not control:GetAttribute("armed") then return end
    local d = self:GetAttribute("direction")
    if down then
        if control:GetAttribute("held"..d) then return end
        control:SetAttribute("held"..d, true)
    else
        if not control:GetAttribute("held"..d) then return end
        control:SetAttribute("held"..d, false)
    end
    local u = control:GetAttribute("held1") and 1 or 0
    local r = control:GetAttribute("held2") and 1 or 0
    local b = control:GetAttribute("held3") and 1 or 0
    local l = control:GetAttribute("held4") and 1 or 0
    local x, y = r-l, u-b
    local index
    if y==1 then index=x==1 and 2 or x==-1 and 8 or 1
    elseif y==-1 then index=x==1 and 4 or x==-1 and 6 or 5
    elseif x==1 then index=3 elseif x==-1 then index=7 end
    if down then
        control:SetAttribute("selected", index)
        control:SetAttribute("highlight", index or 0)
    elseif u+r+b+l==0 then
        index=control:GetAttribute("selected")
        control:SetAttribute("highlight", 0)
        control:SetAttribute("picked", index or 0)
        control:SetAttribute("selected", nil)
        local macro = index and control:GetAttribute("macro"..index)
        if macro then
            self:SetAttribute("type", "macro")
            self:SetAttribute("macro", macro)
        end
        control:SetAttribute("armed", false)
        control:SetAttribute("holdOpen", false)
        control:ClearBindings()
        control:GetFrameRef("panel"):Hide()
    end
]]
for i = 1, 4 do
    local b = CreateFrame("Button", "SleightWheelCombatDirectionTest"..i, UIParent, "SecureActionButtonTemplate")
    b:SetSize(1, 1)
    b:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 1+i, -1)
    b:RegisterForClicks("AnyDown", "AnyUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetAttribute("direction", i)
    SecureHandlerWrapScript(b, "OnClick", control, pre)
end
control:SetScript("OnAttributeChanged", function(_, key, value)
    if key == "highlight" then
        if live then SW.Highlight(value ~= 0 and value or nil) else highlight(value ~= 0 and value or nil) end
    elseif key == "picked" then
        if value ~= 0 and labels[value] then
            result:SetText("Selected: " .. labels[value])
            print("SleightWheel combat input test: " .. labels[value])
        else
            result:SetText("No direction selected")
        end
    end
end)

control:SetFrameRef("panel", panel)
-- Mouse clicks on the real wheel should dismiss it just like directional release.
-- A secure wrapper, rather than an ordinary HookScript, owns combat-time Hide.
-- Do not alter the button's existing secure macro attributes.
for _, button in ipairs(SW.combatVisualButtons or {}) do
    -- Post-click only: never hide the parent before the secure macro fires.
    SecureHandlerWrapScript(button, "OnClick", control, "", [[
        if button == "LeftButton" and control:GetAttribute("live")
            and control:GetFrameRef("panel"):IsShown()
            and self:GetAttribute("type") == "macro" then
            control:SetAttribute("mouseCloseCount", (control:GetAttribute("mouseCloseCount") or 0) + 1)
            control:SetAttribute("armed", false)
            control:SetAttribute("holdOpen", false)
            control:SetAttribute("highlight", 0)
            control:ClearBindings()
            control:GetFrameRef("panel"):Hide()
        end
    ]])
end
local macroNames = {}
local wheelID = nil
local wheelName = nil
local bound = false
local updateSnapshot
function SW.CombatLiveActive() return live and bound end
-- SetBindingClick and ClearBindings are secure-handler methods. They are
-- available in restricted snippets, NOT as ordinary Lua frame methods.
-- These helpers run only outside combat; in-combat handlers use secure snippets.
local function clearDirectionBindings()
    control:Execute([[ self:ClearBindings() ]])
end
local function bindDirectionKeys()
    for i,key in ipairs({"upKey","rightKey","downKey","leftKey"}) do
        control:SetAttribute("key"..i, SW.config[key])
    end
    control:Execute([[
        for i=1,4 do
            self:SetBindingClick(true, self:GetAttribute("key"..i),
                "SleightWheelCombatDirectionTest"..i, "LeftButton")
        end
    ]])
end
function SW.CombatLiveStop()
    if not (live and bound) or InCombatLockdown() then return end
    control:SetAttribute("armed", false)
    clearDirectionBindings()
end
function SW.CombatLiveSync()
    if not (live and bound) or InCombatLockdown() then return end
    -- The currently visible wheel is the combat wheel, not a separately
    -- selected page. Refresh the snapshot whenever normal navigation changes.
    local selected = SW.menus and SW.menus[SW.page]
    if selected then
        wheelID = selected.id
        updateSnapshot()
    end
end
-- Combat activation is now owned by the restricted modifier-state
-- handler. Normal double-tap activation remains outside combat only.
function SW.CombatLiveToggle()
    if not (live and bound) then return false end
    if InCombatLockdown() then return true end
    if SW.frame:IsShown() then
        control:SetAttribute("armed", false)
        control:SetAttribute("highlight", 0)
        clearDirectionBindings()
        SW.frame:Hide()
    else
        for i=1,4 do control:SetAttribute("held"..i, false) end
        control:SetAttribute("selected", nil)
        control:SetAttribute("armed", true)
        -- Refresh has been performed by startup and by normal wheel navigation.
        bindDirectionKeys()
        SW.frame:Show()
    end
    return true
end

local function findSelectedWheel()
    if not wheelID then return end
    for _, wheel in ipairs(SW.menus or {}) do
        if wheel.id == wheelID then return wheel end
    end
end

updateSnapshot = function()
    if InCombatLockdown() then return false end
    local wheel = findSelectedWheel()
    if not wheel then
        if wheelID then
            print("SleightWheel: selected combat wheel is missing; disarm and select another.")
        end
        return false
    end
    wheelName = wheel.name
    for i=1,8 do
        local item = wheel.items and wheel.items[i]
        local name = item and item[4] == "macro" and item[2]
        if name and (tonumber(GetMacroIndexByName(name)) or 0) <= 0 then
            print("SleightWheel: missing macro in "..labels[i]..": "..name)
            name = nil
        end
        macroNames[i] = name or nil
        control:SetAttribute("macro"..i, macroNames[i])
    end
    print("SleightWheel: combat snapshot prepared for '"..wheelName.."'. Only macro slots execute.")
    return true
end

local function selectWheel(inputName)
    if InCombatLockdown() then
        print("SleightWheel: choose combat wheel after combat.")
        return
    end
    local needle = (inputName or ""):match("^%s*(.-)%s*$"):lower()
    if needle == "" then
        print("SleightWheel: /swactivate wheel WHEEL_NAME ; available wheels:")
        for i,w in ipairs(SW.menus or {}) do print("  "..i..". "..w.name) end
        return
    end
    local found
    for i,w in ipairs(SW.menus or {}) do
        if w.name:lower() == needle or tostring(i) == needle then
            found=w
            break
        end
    end
    if not found then
        print("SleightWheel: wheel not found: "..inputName)
        return
    end
    wheelID=found.id
    updateSnapshot()
end

local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("UPDATE_MACROS")
events:SetScript("OnEvent", function()
    if wheelID and not InCombatLockdown() then updateSnapshot() end
end)
local function autoEnable()
    if InCombatLockdown() or live or bound then return end
    if not SW.menus or not SW.menus[SW.page] then return end
    -- The normal wheel starts hidden without a refreshed visual snapshot.
    -- Avoid showing the standalone prototype at all in unified mode.
    panel:Hide()
    SW.Refresh()
    wheelID = SW.menus[SW.page].id
    control:SetFrameRef("panel", SW.frame)
    toggle:SetFrameRef("panel", SW.frame)
    live = true
    control:SetAttribute("live", true)
    for i,key in ipairs({"upKey","rightKey","downKey","leftKey"}) do
        control:SetAttribute("key"..i, SW.config[key])
    end
    if not updateSnapshot() then live=false; control:SetAttribute("live", false); return end
    -- Enabled automatically after load, no additional combat launcher binding.
    -- Secure mod state can only distinguish the modifier family, not left/right.
    local modifier = ({LALT="alt",RALT="alt",LCTRL="ctrl",RCTRL="ctrl",
                       LSHIFT="shift",RSHIFT="shift"})[SW.config.activationKey]
    control:SetAttribute("enabled", modifier ~= nil)
    control:SetAttribute("modPrefix", modifier and modifier:upper().."-" or nil)
    if modifier then
        RegisterStateDriver(control, "holdwheel",
            "[combat,mod:"..modifier.."] on; off")
    end
    bound = true
    print("SleightWheel combat experiment: normal wheel prepared. Double-tap outside combat; HOLD "..
        (modifier or "(none)").." during combat.")
end
local init = CreateFrame("Frame")
init:RegisterEvent("PLAYER_LOGIN")
init:SetScript("OnEvent", function()
    autoEnable()
end)
local directionKeys = {"UP", "RIGHT", "DOWN", "LEFT"}
SLASH_SLEIGHTWHEELACTIVATE1 = "/swactivate"
SlashCmdList.SLEIGHTWHEELACTIVATE = function(message)
    local input = (message or ""):match("^%s*(.-)%s*$")
    local verb, rest = input:match("^(%S+)%s*(.-)$")
    local cmd = (verb or ""):lower()
    if cmd == "status" then
        print("SleightWheel input prototype:", bound and "Ctrl+F10 + arrows bound" or "unbound",
            (live and SW.frame:IsShown() or panel:IsShown()) and "wheel open" or "wheel closed")
        print("Combat wheel: "..(wheelName or "(none selected)")..(live and " [existing visual]" or " [test visual]"))
        print("Secure hold opens:", control:GetAttribute("holdOpenCount") or 0,
            "Secure mouse closes:", control:GetAttribute("mouseCloseCount") or 0,
            "Armed:", tostring(control:GetAttribute("armed")))
        for i=1,8 do if macroNames[i] then print(labels[i]..": "..macroNames[i]) end end
        return
    end
    if cmd == "wheel" then
        if live then print("SleightWheel: exit live mode to select another wheel."); return end
        selectWheel(rest); return
    end
    if cmd == "live" or cmd == "test" then
        if InCombatLockdown() or bound then
            print("SleightWheel: unbind and leave combat before switching visuals.")
            return
        end
        if cmd == "live" then
            SW.Close()
            if not SW.menus or not SW.menus[SW.page] then return end
            wheelID = SW.menus[SW.page].id
            if not updateSnapshot() then return end
            SW.Refresh()
            control:SetFrameRef("panel", SW.frame)
            toggle:SetFrameRef("panel", SW.frame)
            live = true
            control:SetAttribute("live", true)
            print("SleightWheel: existing wheel visuals armed for '"..wheelName.."'.")
        else
            control:SetFrameRef("panel", panel)
            toggle:SetFrameRef("panel", panel)
            live = false
            control:SetAttribute("live", false)
            print("SleightWheel: isolated prototype visuals restored.")
        end
        return
    end
    if cmd ~= "bind" and cmd ~= "unbind" and cmd ~= "macro" and cmd ~= "clear" and cmd ~= "refresh" then
        print("SleightWheel: /swactivate live | test | wheel NAME | refresh | bind | unbind | status")
        print("Experimental manual slots: /swactivate macro N MACRO_NAME | clear N")
        return
    end
    if InCombatLockdown() then
        print("SleightWheel input prototype: bind/unbind only OUT of combat.")
        return
    end
    if cmd == "refresh" then
        if not wheelID then print("SleightWheel: select a wheel first with /swactivate wheel NAME.")
        else updateSnapshot() end
        return
    end
    if cmd == "macro" or cmd == "clear" then
        if live then print("SleightWheel: manual slots disabled in live mode."); return end
        -- Manual testing overrides are independent of a selected saved wheel.
        wheelID, wheelName = nil, nil
        local number, name = rest:match("^(%d+)%s*(.-)%s*$")
        local index = tonumber(number)
        if not index or index < 1 or index > 8 then
            print("SleightWheel: specify slot 1-8 (N, NE, E, SE, S, SW, W, NW).")
            return
        end
        if cmd == "macro" and (name == "" or (tonumber(GetMacroIndexByName(name)) or 0) <= 0) then
            print("SleightWheel: existing player macro not found: "..tostring(name))
            return
        end
        macroNames[index] = cmd == "macro" and name or nil
        control:SetAttribute("macro"..index, macroNames[index])
        print("SleightWheel: "..labels[index].." = "..(macroNames[index] or "(empty)"))
        return
    end
    if cmd == "bind" then
        if live then SW.Close(); SW.Refresh() end
        if wheelID and not updateSnapshot() then
            print("SleightWheel: could not arm the selected wheel.")
            return
        end
        -- Capture direction keys only while the wheel is open.
        for i,key in ipairs({"upKey","rightKey","downKey","leftKey"}) do
            control:SetAttribute("key"..i, SW.config[key])
        end
        SetOverrideBindingClick(control, false, "CTRL-F10",
            "SleightWheelCombatToggleButton", "LeftButton")
        bound = true
        print("SleightWheel armed. Ctrl+F10 toggles "..(live and "the normal wheel visuals." or "the test panel."))
    else
        clearDirectionBindings()
        ClearOverrideBindings(control)
        bound = false
        control:SetAttribute("armed", false)
        if live then SW.frame:Hide() else panel:Hide() end
        highlight(nil)
        print("SleightWheel input prototype disarmed.")
    end
end

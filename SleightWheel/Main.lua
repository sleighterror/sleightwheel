local _, SW = ...
function SW.Close()
    if SW.CombatLiveStop then SW.CombatLiveStop() end
    SW.StopSecure(); SW.frame:Hide()
    if SW.rootPage then SW.page=SW.rootPage; SW.rootPage=nil end
end
function SW.OpenLinkedWheel(id)
    if InCombatLockdown() then SW.Close(); return end
    local target=SW.FindWheel(id)
    if not target then print("SleightWheel: Linked wheel no longer exists."); SW.Close(); return end
    SW.rootPage=SW.rootPage or SW.page
    SW.StopSecure(); SW.page=target; SW.Refresh()
    if not (SW.CombatLiveActive and SW.CombatLiveActive()) then
        SW.frame:EnableKeyboard(not SW.StartSecure())
    end
end
function SW.Select(index)
    if not SW.frame:IsShown() then return end
    local item = SW.menus[SW.page].items[index]
    if item and item[4]=="wheel" then SW.OpenLinkedWheel(item[2]); return end
    SW.Close()
    SW.Execute(item)
end
function SleightWheel_Toggle()
    -- Slash commands, minimap and modifier events are insecure in combat.
    -- Only the protected hardware binding may show/hide the combat wheel.
    if InCombatLockdown() then
        print("SleightWheel: Use the combat-safe wheel binding while fighting.")
        return
    end
    if SW.CombatLiveActive and SW.CombatLiveActive() then
        if SW.CombatLiveToggle and SW.CombatLiveToggle() then return end
    end
    if SW.frame:IsShown() then SW.Close() return end
    if SW.management and SW.management:IsShown() then return end
    if SW.editor and SW.editor:IsShown() then return end
    if SW.appearance and SW.appearance:IsShown() then return end
    if InCombatLockdown() then print("SleightWheel: Unavailable in combat.") return end
    SW.Refresh()
    SW.frame:Show()
    SW.frame:EnableKeyboard(not SW.StartSecure())
end
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self,event,name)
    if event == "PLAYER_REGEN_DISABLED" then
        if not (SW.CombatLiveActive and SW.CombatLiveActive()) then SW.Close() end
        SW.ResetActivation(); SW.CloseManagement()
    elseif name == "SleightWheel" then
        SleightWheelDB = SleightWheelDB or {}
        for k,v in pairs(SW.defaults) do if SleightWheelDB[k] == nil then SleightWheelDB[k] = v end end
        SW.config = SleightWheelDB
        SW.SanitizeConfig(SW.config)
        SW.LoadMenus()
        SW.RegisterSettings(); SW.RefreshMinimap()
    end
end)
SLASH_SLEIGHTWHEEL1 = "/swheel"
SlashCmdList.SLEIGHTWHEEL = function(msg) if (msg or ""):match("^%s*(.-)%s*$"):lower()=="settings" then SW.OpenManagement() else SleightWheel_Toggle() end end
print("SleightWheel v" .. SW.version .. " loaded. /swheel")

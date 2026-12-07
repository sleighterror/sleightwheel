local _, SW = ...
local uiActions = {
    TOGGLESHEATH = function() ToggleSheath() end,
    TOGGLELFGPARENT = function()
        if LFGParentFrame then ToggleFrame(LFGParentFrame)
        else print("SleightWheel: Group Finder frame not loaded.") end
    end,
    TOGGLEGAMEMENU = function()
        if GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame)
        else ShowUIPanel(GameMenuFrame) end
    end,
    TOGGLEWORLDMAP = function()
        if ToggleWorldMap then ToggleWorldMap()
        elseif WorldMapFrame and ToggleFrame then ToggleFrame(WorldMapFrame)
        else error("World map API unavailable") end
    end,
    TOGGLECHARACTER0 = function() ToggleFrame(CharacterFrame) end,
    PROFESSIONS = function() ToggleProfessionsBook() end,
    GUILD = function() ToggleGuildFrame() end,
    LEGACY = function() ToggleLegacySystemUI() end,
    COLLECTIONS = function() ToggleCollectionsJournal() end,
    TOGGLESPELLBOOK = function()
        if PlayerSpellsUtil and PlayerSpellsUtil.TogglePlayerSpellsFrame then
            PlayerSpellsUtil.TogglePlayerSpellsFrame(3)
        else error("Modern spellbook API unavailable") end
    end,
    TOGGLETALENTS = function()
        if PlayerSpellsUtil and PlayerSpellsUtil.TogglePlayerSpellsFrame then
            PlayerSpellsUtil.TogglePlayerSpellsFrame(2)
        else error("Modern talents API unavailable") end
    end,
    TOGGLEQUESTLOG = function() ToggleQuestLog() end,
    TOGGLESOCIAL = function() ToggleFriendsFrame() end,
    OPENALLBAGS = function() ToggleAllBags() end,
}
function SW.Execute(item)
    if not item or not item[2] or InCombatLockdown() then return end
    local kind = item[4] or "binding"
    local ok, err = pcall(function()
        if kind == "addon" and item[2]=="SW_SETTINGS" then
            SW.OpenManagement()
        elseif kind == "macro" then
            print("SleightWheel: Select macros using directional keys.")
        elseif kind == "emote" then
            DoEmote(item[2])
        elseif kind == "binding" then
            local action = uiActions[item[2]]
            if action then action()
            else print("SleightWheel: " .. item[1] .. " is unavailable.") end
        end
    end)
    if not ok then print("SleightWheel: " .. tostring(err)) end
end


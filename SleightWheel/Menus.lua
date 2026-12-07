local _, SW = ...
SW.defaultMenus = {
    { name = "Interface", items = {
        {"Character", "TOGGLECHARACTER0", "INV_Chest_Plate01"},
        {"Spellbook", "TOGGLESPELLBOOK", "INV_Misc_Book_09"},
        {"Talents", "TOGGLETALENTS", "Ability_Marksmanship"},
        {"Quest Log", "TOGGLEQUESTLOG", "INV_Misc_Note_01"},
        {"World Map", "TOGGLEWORLDMAP", "INV_Misc_Map_01"},
        {"Social", "TOGGLESOCIAL", "INV_Misc_GroupNeedMore"},
        {"Bags", "OPENALLBAGS", "INV_Misc_Bag_08"},
        {"Professions", "PROFESSIONS", "Trade_BlackSmithing"},
    }},
    { name = "Utilities", items = {
        {"Guild", "GUILD", "INV_Misc_TabardPVP_01"},
        {"Account Collections", "COLLECTIONS", "Ability_Mount_RidingHorse"},
        {"Legacy", "LEGACY", "INV_Misc_Book_11"},
        {"Group Finder", "TOGGLELFGPARENT", "INV_Misc_GroupLooking"},
        {"Sheathe", "TOGGLESHEATH", "INV_Sword_04"},
        {"Game Menu", "TOGGLEGAMEMENU", "INV_Misc_Gear_01"},
        {"SleightWheel Settings", "SW_SETTINGS", SW.brandIcon, "addon"},
        {"Empty", false, "INV_Misc_QuestionMark"},
    }},
    { name = "Emotes", items = {
        {"Sigh", "SIGH", 237552, "emote"},
        {"Laugh", "LAUGH", "INV_Misc_Book_09", "emote"},
        {"Cheer", "CHEER", "Ability_Warrior_BattleShout", "emote"},
        {"Wave", "WAVE", "INV_Gauntlets_05", "emote"},
        {"Bow", "BOW", "INV_Misc_Cape_11", "emote"},
        {"Cry", "CRY", 1022945, "emote"},
        {"Dance", "DANCE", "Ability_Rogue_Sprint", "emote"},
        {"Shrug", "SHRUG", "INV_Misc_QuestionMark", "emote"},
    }},

}



local function copy(value)
    if type(value) ~= "table" then return value end
    local out = {}; for k,v in pairs(value) do out[k] = copy(v) end; return out
end
SW.Copy = copy
local retired={NAMEPLATES=true,FRIENDNAMEPLATES=true,ALLNAMEPLATES=true,TOGGLEAUTORUN=true}
function SW.IsRetiredAction(kind,action) return (kind==nil or kind=="binding") and retired[action] end
SW.catalog = {{"Empty", false, "INV_Misc_QuestionMark"}}
for _,menu in ipairs(SW.defaultMenus) do
    for _,item in ipairs(menu.items) do
        if item[2] then SW.catalog[#SW.catalog+1] = copy(item) end
    end
end
SW.menus = copy(SW.defaultMenus)
function SW.NewWheelID()
    SW.config.nextWheelID = (tonumber(SW.config.nextWheelID) or 0) + 1
    return "wheel-" .. SW.config.nextWheelID
end
function SW.EnsureWheelIDs()
    local seen = {}
    for _,m in ipairs(SW.menus) do
        local n = type(m.id)=="string" and tonumber(m.id:match("^wheel%-(%d+)$"))
        if n then SW.config.nextWheelID=math.max(tonumber(SW.config.nextWheelID) or 0,n) end
    end
    for _,m in ipairs(SW.menus) do
        if type(m.id)~="string" or seen[m.id] then m.id=SW.NewWheelID() end
        seen[m.id]=true
    end
end
function SW.FindWheel(id)
    for i,m in ipairs(SW.menus) do if m.id==id then return i end end
end
function SW.ItemLabel(item)
    if item[4]=="wheel" and not item.labelOverride then
        local i=SW.FindWheel(item[2]); return i and SW.menus[i].name or "Missing wheel"
    end
    return item[1]
end
function SW.RebuildWheelCatalog(exclude)
    for i=#SW.catalog,1,-1 do if SW.catalog[i][4]=="wheel" then table.remove(SW.catalog,i) end end
    for _,m in ipairs(SW.menus) do
        if m.id~=exclude then SW.catalog[#SW.catalog+1]={m.name,m.id,SW.brandIcon,"wheel"} end
    end
end
function SW.ResetMenus()
    SW.Close(); SW.menus = copy(SW.defaultMenus)
    SW.config.wheels = SW.menus; SW.EnsureWheelIDs(); SW.page = 1
end
function SW.LoadMenus()
    local saved = SW.config.wheels
    if type(saved) ~= "table" or #saved == 0 then SW.ResetMenus(); return end
    for _,m in ipairs(saved) do
        if type(m) ~= "table" or type(m.name) ~= "string" or type(m.items) ~= "table" then SW.ResetMenus(); return end
        for i=1,8 do
            local item=m.items[i]
            if type(item) ~= "table" or SW.IsRetiredAction(item[4],item[2]) or type(item[1]) ~= "string" or (type(item[3]) ~= "string" and type(item[3]) ~= "number") or (item[4] and item[4] ~= "binding" and item[4] ~= "emote" and item[4] ~= "macro" and item[4] ~= "addon" and item[4] ~= "wheel") then
                m.items[i]=copy(SW.catalog[1])
            end
        end
    end
    -- Update only obsolete stock icons; retain users' custom icon choices.
    for _,m in ipairs(saved) do
        for _,item in ipairs(m.items) do
            if item[2]=="PROFESSIONS" and item[3]=="INV_Misc_Hammer_01" and not item.iconOverride then
                item[3]="Trade_BlackSmithing"
            elseif item[2]=="SIGH" and not item.iconOverride
                and (item[3]=="Spell_Shadow_Sleep" or item[3]=="INV_Misc_Note_01") then
                item[3]=237552
            elseif item[2]=="CRY" and item[3]=="INV_Misc_Note_01" and not item.iconOverride then
                item[3]=1022945
            elseif item[2]=="SW_SETTINGS" and item[3]=="INV_Misc_Gear_01" and not item.iconOverride then
                item[3]=SW.brandIcon
            end
        end
    end
    SW.menus=saved; SW.EnsureWheelIDs(); SW.page=1
    -- One-time migration: add settings only to an unused default collection slot.
    if not SW.config.settingsSlotMigrated then
        local exists=false
        for _,m in ipairs(saved) do for _,item in ipairs(m.items) do if item[2]=="SW_SETTINGS" then exists=true end end end
        if not exists then
            for _,m in ipairs(saved) do
                if m.name=="Collections & Guild" and not m.items[4][2] then m.items[4]=copy(SW.defaultMenus[2].items[7]); break end
            end
        end
        SW.config.settingsSlotMigrated=true
    end
end

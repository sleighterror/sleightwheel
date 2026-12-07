local _, SW = ...
SW.version = "0.9.14"
SW.brandIcon = "Interface\\AddOns\\SleightWheel\\Media\\SleightWheelIcon"
BINDING_HEADER_SLEIGHTWHEEL = "SleightWheel"
BINDING_NAME_SLEIGHTWHEEL_TOGGLE = "Toggle Radial Menu"

function SW.IconTexture(icon)
    if type(icon)=="number" then return icon end
    if icon:find("\\",1,true) or icon:find("/",1,true) then return icon end
    return "Interface\\Icons\\" .. icon
end

-- Resolve inherited macro icons whenever the wheel or editor is refreshed.
function SW.ItemIcon(item)
    if item[4] == "macro" and not item.iconOverride then
        local _, icon = GetMacroInfo(item[2])
        if icon then return icon end
    end
    return item[3] or "INV_Misc_QuestionMark"
end

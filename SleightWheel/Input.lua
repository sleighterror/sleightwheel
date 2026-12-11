local _, SW = ...
local frame = SW.frame
local held, selected, pending = {}, nil, nil
local function directionKey(key)
    for _, pair in ipairs({{"upKey","UP"},{"downKey","DOWN"},{"leftKey","LEFT"},{"rightKey","RIGHT"}}) do
        if SW.config[pair[1]] == key then return pair[2] end
    end
end
local directionMap = {["0,1"]=1,["1,1"]=2,["1,0"]=3,["1,-1"]=4,["0,-1"]=5,["-1,-1"]=6,["-1,0"]=7,["-1,1"]=8}
local function getDirection()
    local x = (held.RIGHT and 1 or 0) - (held.LEFT and 1 or 0)
    local y = (held.UP and 1 or 0) - (held.DOWN and 1 or 0)
    return directionMap[x .. "," .. y]
end
function SW.ResetInput()
    held, selected, pending = {}, nil, nil
    SW.Highlight(nil)
end
frame:SetScript("OnHide", function(self)
    if not InCombatLockdown() then self:EnableKeyboard(false) end
    SW.ResetInput()
end)
frame:SetScript("OnKeyDown", function(self,key)
    if SW.debugInput then print("DOWN:",key) end
    if key == "ESCAPE" or key == "F12" then SW.Close() return end
    key = directionKey(key)
    if not key or held[key] then return end
    pending = nil
    held[key] = true
    selected = getDirection()
    SW.Highlight(selected)
end)
frame:SetScript("OnKeyUp", function(self,key)
    if SW.debugInput then print("UP:",key) end
    key = directionKey(key)
    if not key or not held[key] then return end
    held[key] = nil
    if not next(held) then
        pending = nil
        if selected then SW.Select(selected) end
    else
        pending = GetTime() + SW.config.diagonalGrace
    end
end)
frame:SetScript("OnUpdate", function()
    if pending and GetTime() >= pending then
        pending = nil
        selected = getDirection()
        SW.Highlight(selected)
    end
end)
frame:SetScript("OnMouseWheel", function(self,delta)
    if InCombatLockdown() then return end
    if SW.SecureHeld() or next(held) then return end
    SW.rootPage=nil
    SW.page = ((SW.page-1 + (delta > 0 and -1 or 1)) % #SW.menus)+1
    SW.Refresh()
    if not (SW.CombatLiveActive and SW.CombatLiveActive()) then
        SW.frame:EnableKeyboard(not SW.StartSecure())
    end
end)
frame:SetScript("OnMouseDown", function(self,button)
    if button == "RightButton" and not InCombatLockdown() then SW.Close() end
end)
local lastTap, pressedAt, holdOpened, observedKey, observedDown
function SW.ResetActivation()
    lastTap, pressedAt, holdOpened = nil, nil, nil
end
local listener = CreateFrame("Frame")
listener:RegisterEvent("MODIFIER_STATE_CHANGED")
local function toggleCurrent()
    if SW.CombatLiveToggle and SW.CombatLiveToggle() then return end
    SleightWheel_Toggle()
end
local function modifierChanged(key,state)
    -- During combat the modifier state is handled by a restricted state driver.
    -- Do not attempt an insecure protected Show/Hide from this callback.
    if InCombatLockdown() then SW.ResetActivation(); return end
    if key ~= SW.config.activationKey then return end
    if observedKey == key and observedDown == state then return end
    observedKey, observedDown = key, state
    local now = GetTime()
    if state == 1 then
        if (SW.management and SW.management:IsShown()) or GetCurrentKeyBoardFocus() then SW.ResetActivation() return end
        pressedAt = now
        if SW.config.activationMode == "hold" then
            if not SW.frame:IsShown() then toggleCurrent() end
            holdOpened = SW.frame:IsShown()
        end
    elseif state == 0 then
        if SW.config.activationMode == "hold" then
            if holdOpened then
                if not (SW.CombatLiveToggle and SW.CombatLiveToggle()) then SW.Close() end
            end
            SW.ResetActivation()
            return
        end
        if not pressedAt then return end
        local duration = now - pressedAt
        pressedAt = nil
        if duration > SW.config.maxTapDuration or GetCurrentKeyBoardFocus() then lastTap = nil return end
        if SW.config.activationMode == "single" then
            lastTap = nil
            toggleCurrent()
        elseif lastTap and now-lastTap <= SW.config.doubleTapWindow then
            lastTap = nil
            toggleCurrent()
        else lastTap = now end
    end
end
listener:SetScript("OnEvent", function(_,_,key,state) modifierChanged(key,state) end)
-- Poll as a fallback when the keyboard-capturing overlay suppresses modifier events.
local probes = {LALT=IsLeftAltKeyDown,RALT=IsRightAltKeyDown,LCTRL=IsLeftControlKeyDown,RCTRL=IsRightControlKeyDown,LSHIFT=IsLeftShiftKeyDown,RSHIFT=IsRightShiftKeyDown}
listener:SetScript("OnUpdate",function()
    local key=SW.config.activationKey
    local probe=probes[key]
    if not probe then observedKey,observedDown=nil,nil; return end
    local state=probe() and 1 or 0
    if observedKey~=key then observedKey,observedDown=key,state; SW.ResetActivation(); return end
    if observedDown~=state then modifierChanged(key,state) end
end)

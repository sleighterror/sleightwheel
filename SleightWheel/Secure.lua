local _, SW = ...
-- Only pages containing existing player macros use secure directional bindings.
local header = CreateFrame("Frame", "SleightWheelSecure", UIParent, "SecureHandlerStateTemplate")
local buttons = {}
local keys = {"upKey", "rightKey", "downKey", "leftKey"}
local active, pending, finished = false, nil, nil
local function hasMacro()
    for _,item in ipairs(SW.menus[SW.page].items) do if item[4]=="macro" then return true end end
end
function header:Preview(index, remaining)
    if not active then return end
    SW.Highlight(index)
    pending = remaining and GetTime()+SW.config.diagonalGrace or nil
end
function header:Finished(index, macro)
    if not active then return end
    finished = {index=index, macro=macro}
    pending = nil
end
header:SetAttribute("_onstate-combat", [[ if newstate == "combat" then self:ClearBindings(); self:SetAttribute("armed",false) end ]])
RegisterStateDriver(header,"combat","[combat] combat; nocombat")
local pre = [[
    self:SetAttribute("type",nil)
    self:SetAttribute("macro",nil)
    self:SetAttribute("finish",nil)
    if not control:GetAttribute("armed") then return end
    local d=self:GetAttribute("direction")
    if down then
        if control:GetAttribute("held"..d) then return end
        control:SetAttribute("held"..d,true)
    else
        if not control:GetAttribute("held"..d) then return end
        control:SetAttribute("held"..d,false)
    end
    local u=control:GetAttribute("held1") and 1 or 0
    local r=control:GetAttribute("held2") and 1 or 0
    local b=control:GetAttribute("held3") and 1 or 0
    local l=control:GetAttribute("held4") and 1 or 0
    local x,y=r-l,u-b
    local i
    if y==1 then i=x==1 and 2 or x==-1 and 8 or 1
    elseif y==-1 then i=x==1 and 4 or x==-1 and 6 or 5
    elseif x==1 then i=3 elseif x==-1 then i=7 end
    control:SetAttribute("current",i)
    if down then
        control:SetAttribute("selected",i)
        control:CallMethod("Preview",i,false)
    elseif u+r+b+l>0 then
        control:CallMethod("Preview",control:GetAttribute("selected"),true)
    else
        i=control:GetAttribute("selected")
        local macro=i and control:GetAttribute("macro"..i)
        if macro then self:SetAttribute("type","macro"); self:SetAttribute("macro",macro) end
        self:SetAttribute("finish",i or 0)
        self:SetAttribute("wasmacro",macro and true or false)
        return true, "finish"
    end
]]
local post = [[
    local i=self:GetAttribute("finish")
    if i then
        control:SetAttribute("armed",false)
        control:ClearBindings()
        control:CallMethod("Finished",i~=0 and i or nil,self:GetAttribute("wasmacro"))
    end
]]
for i=1,4 do
    local b=CreateFrame("Button","SleightWheelSecureDirection"..i,UIParent,"SecureActionButtonTemplate")
    b:RegisterForClicks("AnyDown","AnyUp")
    b:SetAttribute("useOnKeyDown",false)
    b:SetAttribute("direction",i)
    SecureHandlerWrapScript(b,"OnClick",header,pre,post)
    buttons[i]=b
end
function SW.StopSecure()
    active,pending,finished=false,nil,nil
    if not InCombatLockdown() then header:Execute([[ self:ClearBindings(); self:SetAttribute("armed",false) ]]) end
end
function SW.StartSecure()
    SW.StopSecure()
    if not hasMacro() then return false end
    for i,item in ipairs(SW.menus[SW.page].items) do
        local name=item[4]=="macro" and item[2]
        header:SetAttribute("macro"..i,name and (tonumber(GetMacroIndexByName(name)) or 0)>0 and name or nil)
    end
    for i=1,4 do header:SetAttribute("held"..i,false); header:SetAttribute("key"..i,SW.config[keys[i]]) end
    header:SetAttribute("selected",nil); header:SetAttribute("current",nil)
    header:Execute([[ for i=1,4 do self:SetBindingClick(true,self:GetAttribute("key"..i),"SleightWheelSecureDirection"..i,"LeftButton") end; self:SetAttribute("armed",true) ]])
    active=true
    return true
end
function SW.SecureActive() return active end
function SW.SecureHeld() if not active then return false end; for i=1,4 do if header:GetAttribute("held"..i) then return true end end return false end
header:SetScript("OnUpdate",function()
    if active and finished then
        local result=finished
        finished=nil
        if result.macro or not result.index then SW.Close() else SW.Select(result.index) end
        return
    end
    if active and pending and GetTime()>=pending and not InCombatLockdown() then
        pending=nil
        local i=header:GetAttribute("current")
        header:SetAttribute("selected",i); SW.Highlight(i)
    end
end)

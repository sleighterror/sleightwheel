local _, SW = ...
SW.defaults = { minimapAngle=225, showMinimap=true, activationKey = "LALT", activationMode = "double", doubleTapWindow = 0.30, maxTapDuration = 0.20, diagonalGrace = 0.05, chatCooldown = 2, upKey="UP", downKey="DOWN", leftKey="LEFT", rightKey="RIGHT", wheelScale=1, wheelOpacity=1, backgroundOpacity=0, wheelRadius=132, iconSize=48, wheelX=0, wheelY=0, showLabels=true, showDirections=true, labelR=1, labelG=.82, labelB=0, highlightR=1, highlightG=1, highlightB=1 }
SW.config = SW.defaults
-- Shared key validation for settings, imports, and persisted configuration.
function SW.ValidDirectionKey(key)
    if type(key) ~= "string" then return false end
    return key:match("^[A-Z0-9]$") ~= nil
        or key:match("^NUMPAD%d$") ~= nil
        or ({UP=true,DOWN=true,LEFT=true,RIGHT=true,SPACE=true,TAB=true,
            HOME=true,END=true,PAGEUP=true,PAGEDOWN=true,INSERT=true,DELETE=true})[key] == true
        or (key:match("^F%d+$") ~= nil and key ~= "F12")
end

function SW.ValidDirectionSettings(config)
    local used = {}
    for _,key in ipairs({"upKey","downKey","leftKey","rightKey"}) do
        local value = config[key]
        if not SW.ValidDirectionKey(value) or used[value] or value==config.activationKey then return false end
        used[value] = true
    end
    return true
end

function SW.SanitizeConfig(config)
    local ranges={wheelScale={.5,1.8},wheelOpacity={.2,1},backgroundOpacity={0,1},
        wheelRadius={85,220},iconSize={24,80},wheelX={-500,500},wheelY={-300,300},
        doubleTapWindow={.1,.8},maxTapDuration={.05,.6},diagonalGrace={0,.25},
        minimapAngle={-360,360},chatCooldown={0,60}}
    for key,default in pairs(SW.defaults) do
        local value=config[key]
        if type(value)~=type(default) then config[key]=default
        elseif type(default)=="number" then
            local range=ranges[key] or {0,1}
            if value~=value or value<range[1] or value>range[2] then config[key]=default end
        end
    end
    if not ({LALT=true,RALT=true,LCTRL=true,RCTRL=true,LSHIFT=true,RSHIFT=true,NONE=true})[config.activationKey] then
        config.activationKey=SW.defaults.activationKey
    end
    if not ({single=true,double=true,hold=true})[config.activationMode] then
        config.activationMode=SW.defaults.activationMode
    end
    if not SW.ValidDirectionSettings(config) then
        for _,key in ipairs({"upKey","downKey","leftKey","rightKey"}) do config[key]=SW.defaults[key] end
        if not SW.ValidDirectionSettings(config) then config.activationKey=SW.defaults.activationKey end
    end
end

function SW.ApplyDefaults()
    for k,v in pairs(SW.defaults) do SW.config[k]=v end
end

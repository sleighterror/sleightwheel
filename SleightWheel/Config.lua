local _, SW = ...
SW.defaults = { minimapAngle=225, showMinimap=true, activationKey = "LALT", activationMode = "double", doubleTapWindow = 0.30, maxTapDuration = 0.20, diagonalGrace = 0.05, chatCooldown = 2, upKey="UP", downKey="DOWN", leftKey="LEFT", rightKey="RIGHT", wheelScale=1, wheelOpacity=1, backgroundOpacity=0, wheelRadius=132, iconSize=48, wheelX=0, wheelY=0, showLabels=true, showDirections=true, labelR=1, labelG=.82, labelB=0, highlightR=1, highlightG=1, highlightB=1 }
SW.config = SW.defaults
function SW.ApplyDefaults()
    for k,v in pairs(SW.defaults) do SW.config[k]=v end
end

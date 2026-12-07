local _,SW=...
local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
SW.appearance=f
f:SetSize(460,440); f:SetPoint("CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:EnableMouse(true); f:Hide()
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16}); f:SetBackdropColor(.04,.04,.06,.98)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT"); close:Hide()
local title=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOP",0,-18); title:SetText("SleightWheel appearance")
local refreshers={}; local keys={}; local refreshing=false
local function slider(key,label,min,max,step,y,format)
 keys[#keys+1]=key
 local t=f:CreateFontString(nil,"OVERLAY","GameFontNormal"); t:SetPoint("TOPLEFT",22,y); t:SetText(label)
 local v=f:CreateFontString(nil,"OVERLAY","GameFontHighlight"); v:SetPoint("TOPRIGHT",-22,y)
 local s=CreateFrame("Slider",nil,f,"BackdropTemplate"); s:SetSize(205,16); s:SetPoint("TOPLEFT",190,y+2); s:SetOrientation("HORIZONTAL"); s:SetMinMaxValues(min,max); s:SetValueStep(step); s:SetObeyStepOnDrag(true)
 s:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); s:SetBackdropColor(.2,.2,.2,1); s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
 s:SetScript("OnValueChanged",function(_,n) v:SetText(string.format(format,n)); if not refreshing then SW.config[key]=n end end)
 refreshers[#refreshers+1]=function() s:SetValue(SW.config[key]); v:SetText(string.format(format,SW.config[key])) end
end
slider("wheelScale","Overall scale",.5,1.8,.05,-52,"%.2f")
slider("wheelOpacity","Overall opacity",.2,1,.05,-83,"%.2f")
slider("backgroundOpacity","Square background",0,1,.05,-114,"%.2f")
slider("wheelRadius","Wheel radius",85,220,5,-145,"%.0f")
slider("iconSize","Icon size",24,80,2,-176,"%.0f")
slider("wheelX","Horizontal offset",-500,500,10,-207,"%.0f")
slider("wheelY","Vertical offset",-300,300,10,-238,"%.0f")
local function toggle(key,label,x)
 keys[#keys+1]=key
 local b=CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate"); b:SetPoint("TOPLEFT",x,-270); b:SetSize(26,26)
 local t=f:CreateFontString(nil,"OVERLAY","GameFontNormal"); t:SetPoint("LEFT",b,"RIGHT",2,0); t:SetText(label)
 b:SetScript("OnClick",function(self) SW.config[key]=self:GetChecked() and true or false end)
 refreshers[#refreshers+1]=function() b:SetChecked(SW.config[key]) end
end
toggle("showLabels","Action labels",22); toggle("showDirections","Direction labels",230)
local function color(prefix,label,x)
 for _,k in ipairs({"R","G","B"}) do keys[#keys+1]=prefix..k end
 local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(195,28); b:SetPoint("TOPLEFT",x,-310); b:SetText(label)
 local function update() b:GetFontString():SetTextColor(SW.config[prefix.."R"],SW.config[prefix.."G"],SW.config[prefix.."B"]) end
 refreshers[#refreshers+1]=update
 b:SetScript("OnClick",function()
  if not ColorPickerFrame or not ColorPickerFrame.SetupColorPickerAndShow then print("SleightWheel: Color picker unavailable."); return end
  local r,g,blue=SW.config[prefix.."R"],SW.config[prefix.."G"],SW.config[prefix.."B"]
  local function apply(a,c,d) SW.config[prefix.."R"]=a; SW.config[prefix.."G"]=c; SW.config[prefix.."B"]=d; update() end
  if SW.previewFrame then SW.previewFrame:Hide() end
  local picker=ColorPickerFrame
  local oldStrata,oldLevel=picker:GetFrameStrata(),picker:GetFrameLevel()
  if not picker.SWHooked then picker.SWHooked=true; picker:HookScript("OnHide",function(self) if self.SWLayer then self:SetFrameStrata(self.SWLayer[1]); self:SetFrameLevel(self.SWLayer[2]); self.SWLayer=nil end end) end
  ColorPickerFrame:SetupColorPickerAndShow({r=r,g=g,b=blue,hasOpacity=false,swatchFunc=function() apply(ColorPickerFrame:GetColorRGB()) end,cancelFunc=function() apply(r,g,blue) end})
  picker.SWLayer={oldStrata,oldLevel}; picker:SetFrameStrata("TOOLTIP"); picker:SetFrameLevel(100)
 end)
end
color("label","Label color",22); color("highlight","Highlight color",240)
local function refresh() refreshing=true; for _,fn in ipairs(refreshers) do fn() end; refreshing=false end
SW.RefreshAppearanceControls=refresh
local reset=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); reset:SetSize(195,28); reset:SetPoint("BOTTOMLEFT",22,48); reset:SetText("Reset appearance"); reset:SetScript("OnClick",function() for _,k in ipairs(keys) do SW.config[k]=SW.defaults[k] end; refresh() end)
local done=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); done:SetSize(195,28); done:SetPoint("BOTTOMRIGHT",-22,48); done:SetText("Done"); done:SetScript("OnClick",function() SW.CloseManagement() end)
local hint=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); hint:SetPoint("BOTTOM",0,20); hint:SetText("Saved automatically. Preview is visual only.")
function SW.OpenAppearance() if InCombatLockdown() then return end; SW.Close(); SW.ResetActivation(); refresh(); f:Show() end

local e=CreateFrame("Frame"); e:RegisterEvent("PLAYER_REGEN_DISABLED"); e:SetScript("OnEvent",function() f:Hide() end)

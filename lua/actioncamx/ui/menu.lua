local ui, S = ActionCamX.UI, ActionCamX.Settings
local colors = ui.colors
local menu, refreshMenu, currentTab = nil, nil, "camera"
local pages = {
 camera={{"bool","enabled"},{"slider","fov"},{"attachment"},{"slider","znear"},{"bool","smoothing"},{"slider","smooth_amount"},{"bool","draw_body"}},
 position={{"slider","pos_x"},{"slider","pos_y"},{"slider","pos_z"},{"slider","ang_p"},{"slider","ang_y"},{"slider","ang_r"}},
 interface={{"interface_type"},{"bool","hud"},{"bool","overlay"},{"bool","ratio"},--[[ {"bool","monolithic"}, ]] {"bool","low_quality"},{"slider","quality_scale"},{"bool","fisheye"},{"slider","fisheye_amount"},{"bool","sharpness"},{"slider","sharpen_strength"},{"slider","sharpen_distance"},{"bool","death_noise"},{"bool","eye_blur"},{"slider","eye_blur_strength"},{"slider","eye_clear_area"},{"slider","vignette"},{"slider","brightness"},{"slider","contrast"},{"slider","saturation"}},
 advanced={{"bool","pause_tools"},{"bool","recoil"},{"bool","run_bob"},{"bool","breathing"},{"bool","damage_kick"},{"bool","wall_smooth"}},
 aimtab={{"bool","aim"},{"bool","aim_2d"},{"slider","aim_scale"},{"slider","aim_style"},{"slider","aim_alpha"},{"slider","aim_r"},{"slider","aim_g"},{"slider","aim_b"}}
}
local function addButton(panel, label, fn)
 local b=ui.Button(panel,ActionCamX.T(label)) b:Dock(TOP) b:DockMargin(0,0,0,6) b.DoClick=fn return b
end
local function build(panel, tab, refresh)
 panel:Clear()
 local title=ui.Label(panel,ActionCamX.T(tab),"ACX.Title") title:Dock(TOP) title:DockMargin(0,0,0,12)
 for _, item in ipairs(pages[tab] or {}) do
  local kind,key=item[1],item[2]
  if kind == "interface_type" then
   local label=ui.Label(panel,ActionCamX.T("interface_type"),"ACX.Body") label:Dock(TOP)
   local combo=ui.ComboBox(panel) combo:Dock(TOP) combo:SetTall(28) combo:DockMargin(0,4,0,8)
   local selected=ActionCamX.GetInterface() combo:SetValue(ActionCamX.T(selected.label))
   for _,interface in ipairs(ActionCamX.Interfaces) do combo:AddChoice(ActionCamX.T(interface.label),interface.id) end
   combo.OnSelect=function(_,_,_,id) if id ~= S.interface_type:GetString() then ActionCamX.SelectInterface(id) end end
   for _,field in ipairs(selected.textFields or {}) do
    local fieldLabel=ui.Label(panel,ActionCamX.T(field.label),"ACX.Body") fieldLabel:Dock(TOP)
    local entry=vgui.Create("DTextEntry",panel) entry:Dock(TOP) entry:SetTall(28) entry:DockMargin(0,4,0,8) entry:SetValue(S[field.key]:GetString()) entry:SetFont("ACX.Body") entry:SetTextColor(colors.text) entry:SetCursorColor(colors.accent) entry:SetHighlightColor(colors.accent) entry.Paint=function(self,w,h) surface.SetDrawColor(colors.panel) surface.DrawRect(0,0,w,h) surface.SetDrawColor(colors.line) surface.DrawOutlinedRect(0,0,w,h) self:DrawTextEntryText(colors.text,colors.accent,colors.text) end
    local function saveText(self) if self:GetValue() ~= S[field.key]:GetString() then RunConsoleCommand(S[field.key]:GetName(),self:GetValue()) end end
    entry.OnEnter=saveText entry.OnLoseFocus=saveText
   end
   if selected.textFields and #selected.textFields > 0 then local help=ui.Label(panel,ActionCamX.T("text_help"),"ACX.Small",colors.muted) help:SetWrap(true) help:SetTall(38) help:Dock(TOP) help:DockMargin(0,0,0,8) end
  elseif kind == "bool" then
   local cv=S[key] local b=ui.Toggle(panel,ActionCamX.T(key),cv:GetBool()) b:Dock(TOP)
   b.DoClick=function() RunConsoleCommand(cv:GetName(),cv:GetBool() and "0" or "1") end
   b.Paint=function(_,w,h) draw.SimpleText(ActionCamX.T(key),"ACX.Body",0,h/2,colors.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER) surface.SetDrawColor(cv:GetBool() and colors.accent or colors.line) surface.DrawRect(w-38,h/2-9,38,18) surface.SetDrawColor(cv:GetBool() and colors.text or colors.muted) surface.DrawRect(w-(cv:GetBool() and 17 or 35),h/2-6,12,12) end
  elseif kind == "slider" then
   local def=ActionCamX.Definitions[key] local slider=ui.Slider(panel,ActionCamX.T(key),S[key]:GetFloat()) slider:SetMinMax(def[2],def[3]) slider:SetDecimals(((key == "smooth_amount" or key == "fisheye_amount") and 3) or ((key == "quality_scale" or key == "eye_blur_strength" or key == "eye_clear_area" or key == "vignette" or key == "brightness" or key == "contrast" or key == "saturation" or key == "sharpen_strength" or key == "sharpen_distance" or key == "znear" or key == "aim_scale" or key:sub(1,4)=="pos_" or key:sub(1,4)=="ang_") and 2 or 0)) slider:SetConVar(S[key]:GetName()) slider:Dock(TOP) slider:DockMargin(0,0,0,6)
  elseif kind == "attachment" then
   local label=ui.Label(panel,ActionCamX.T("attachment"),"ACX.Body") label:Dock(TOP)
   local combo=ui.ComboBox(panel) combo:Dock(TOP) combo:SetTall(28) combo:DockMargin(0,4,0,8) combo:SetValue(S.attachment:GetString())
   local ply=LocalPlayer() if IsValid(ply) then for _,att in ipairs(ply:GetAttachments() or {}) do combo:AddChoice(att.name) end end
   combo.OnSelect=function(_,_,value) RunConsoleCommand(S.attachment:GetName(),value) end
   addButton(panel,"refresh",refresh)
  end
 end
 if tab == "presets" then
  local selected
  local combo=ui.ComboBox(panel) combo:Dock(TOP) combo:SetTall(30) combo:DockMargin(0,0,0,8) combo:SetValue(ActionCamX.T("choose"))
  for name in SortedPairs(ActionCamX.Presets.presets) do combo:AddChoice(name) end
  combo.OnSelect=function(_,_,value) selected=value end
  addButton(panel,"restore_defaults",function() ActionCamX.RestoreDefaultPresets() refresh() end)
  addButton(panel,"save",function() Derma_StringRequest("Action Cam X",ActionCamX.T("preset_name"),"",function(name) ActionCamX.SavePreset(name) refresh() end) end)
  addButton(panel,"load",function() if selected then ActionCamX.LoadPreset(selected) end end)
  addButton(panel,"delete",function() if selected then Derma_Query(selected.."?","Action Cam X",ActionCamX.T("yes"),function() ActionCamX.DeletePreset(selected) refresh() end,ActionCamX.T("cancel")) end end)
  addButton(panel,"auto",function() if selected then Derma_StringRequest("Action Cam X",ActionCamX.T("auto_key"),"",function(key) ActionCamX.SetAuto(key,selected) refresh() end) end end)
  local label=ui.Label(panel,ActionCamX.T("auto_list"),"ACX.Heading") label:Dock(TOP) label:DockMargin(0,12,0,8)
  for key,name in SortedPairs(ActionCamX.Presets.auto) do local b=ui.Button(panel,key.." → "..name.."  ×") b:Dock(TOP) b:DockMargin(0,0,0,4) b.DoClick=function() ActionCamX.SetAuto(key,nil) refresh() end end
 elseif tab == "record" then
  local info=ui.Label(panel,ActionCamX.T("record_help"),"ACX.Small",colors.muted) info:SetWrap(true) info:SetTall(42) info:Dock(TOP)
  addButton(panel,"start",function() ActionCamX.StartRecording() end)
  addButton(panel,"start_death",function() ActionCamX.StartRecording("death") end)
  addButton(panel,"stop",ActionCamX.StopRecording)
 elseif tab == "other" then
  for _,lang in ipairs({{"English","en"},{"Русский","ru"}}) do local b=ui.Button(panel,lang[1],S.language:GetString()==lang[2]) b:Dock(TOP) b:DockMargin(0,0,0,6) b.DoClick=function() RunConsoleCommand(S.language:GetName(),lang[2]) end end
  addButton(panel,"reset",function() Derma_Query(ActionCamX.T("confirm_reset"),"Action Cam X",ActionCamX.T("yes"),function() RunConsoleCommand("actioncamx_reset") refresh() end,ActionCamX.T("cancel")) end)
 end
end
function ActionCamX.OpenMenu()
 if IsValid(menu) then menu:MakePopup() return end
 local width,height=math.min(700,ScrW()-40),math.min(510,ScrH()-40)
 menu=vgui.Create("DFrame") menu:SetSize(width,height) menu:Center() menu:SetTitle("") menu:ShowCloseButton(false) menu:SetDraggable(true) menu:MakePopup()
 menu.Paint=function(_,w,h) surface.SetDrawColor(colors.background) surface.DrawRect(0,0,w,h) surface.SetDrawColor(colors.sidebar) surface.DrawRect(0,0,155,h) surface.SetDrawColor(colors.line) surface.DrawOutlinedRect(0,0,w,h) surface.DrawRect(155,0,1,h) draw.SimpleText("ACTION CAM", "ACX.Heading", 12, 17, colors.text) surface.SetFont("ACX.Heading") local titleWidth = surface.GetTextSize("ACTION CAM ") draw.SimpleText("X", "ACX.Heading", 12 + titleWidth, 17, colors.accent) end
 local close=ui.Button(menu,"×") close:SetSize(32,32) close:SetPos(width-42,8) close.DoClick=function() menu:Close() end
 local content=ui.ScrollPanel(menu) content:SetPos(172,48) content:SetSize(width-190,height-62)
 local refresh refresh=function() build(content,currentTab,refresh) end
 refreshMenu=refresh
 local tabs=ui.ScrollPanel(menu) tabs:SetPos(8,55) tabs:SetSize(139,height-63)
 for _,tab in ipairs({"camera","position","interface","aimtab","advanced","presets","record","other"}) do
  local b=vgui.Create("DButton",tabs) b:SetText("") b:Dock(TOP) b:SetTall(37) b:DockMargin(0,0,0,6) b:SetCursor("hand")
  b.Paint=function(self,w,h) if currentTab==tab or self:IsHovered() then surface.SetDrawColor(colors.panel) surface.DrawRect(0,0,w,h) end draw.SimpleText(ActionCamX.T(tab),"ACX.Body",10,h/2,currentTab==tab and colors.accent or colors.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER) end
  b.DoClick=function() currentTab=tab refresh() end
 end
 refresh()
end
cvars.AddChangeCallback(S.language:GetName(),function()
 timer.Simple(0,function() if IsValid(menu) and refreshMenu then refreshMenu() end end)
end,"ActionCamX.MenuLanguage")

cvars.AddChangeCallback(S.interface_type:GetName(),function()
 timer.Simple(0,function() if IsValid(menu) and refreshMenu and currentTab == "interface" then refreshMenu() end end)
end,"ActionCamX.MenuInterfaceType")

cvars.AddChangeCallback(S.enabled:GetName(),function(_,oldValue,newValue)
 if tonumber(oldValue) == 0 and tonumber(newValue) ~= 0 then
  timer.Simple(0,function() if S.enabled:GetBool() then ActionCamX.OpenMenu() end end)
 end
end,"ActionCamX.MenuOnEnable")

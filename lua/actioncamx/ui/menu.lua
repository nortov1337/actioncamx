local ui, S = ActionCamX.UI, ActionCamX.Settings
local colors = ui.colors
local menu, refreshMenu, currentTab = nil, nil, "camera"
local showStandardBranchRecordingWarning = true
local sliderDecimals = {
    smooth_amount=3, eye_blur_strength=2,
    eye_clear_area=2, vignette=2, brightness=2, contrast=2, saturation=2,
    sharpen_strength=2, sharpen_distance=2, znear=2, aim_scale=2,
    lens_zoom=2, gopro_zoom=2, gopro_chroma=2, gopro_grain=2, gopro_jello=2
}
local pages = {
    camera={{"bool","enabled"},{"bool","detached_camera"},{"slider","fov"},{"attachment"},{"slider","znear"},{"bool","smoothing"},{"slider","smooth_amount"},{"bool","draw_body"}},
    position={{"slider","pos_x"},{"slider","pos_y"},{"slider","pos_z"},{"slider","ang_p"},{"slider","ang_y"},{"slider","ang_r"}},
    interface={{"interface_type"},{"bool","pause_tools"},{"hud_mode"},{"bool","hide_camera_model"},{"bool","overlay"},{"bool","ratio"},--[[ {"bool","monolithic"}, ]] {"lens"},{"bool","sharpness"},{"slider","sharpen_strength"},{"slider","sharpen_distance"},{"bool","death_noise"},{"eye_effects"},{"gopro_effects"},{"slider","brightness"},{"slider","contrast"},{"slider","saturation"}},
    aimtab={{"bool","aim"},{"bool","aim_2d"},{"standard_crosshair"},{"slider","aim_scale"},{"slider","aim_style"},{"slider","aim_alpha"},{"slider","aim_r"},{"slider","aim_g"},{"slider","aim_b"}}
}
local function addButton(panel, label, fn)
    local b=ui.Button(panel,ActionCamX.T(label)) b:Dock(TOP) b:DockMargin(0,0,0,6) b.DoClick=fn return b
end
local function addToggle(panel, key)
    local cv = S[key]
    local button = ui.Toggle(panel, ActionCamX.T(key), cv:GetBool(), function() return cv:GetBool() end)
    button:Dock(TOP)
    button.DoClick = function() RunConsoleCommand(cv:GetName(), cv:GetBool() and "0" or "1") end
end
local function dockSlider(slider)
    slider:Dock(TOP)
    slider:DockMargin(0, 0, 0, 6)
end
local function addSlider(panel, key, label)
    local def = ActionCamX.Definitions[key]
    local cv = S[key]
    local prefix = key:sub(1, 4)
    local decimals = sliderDecimals[key] or ((prefix == "pos_" or prefix == "ang_") and 2 or 0)
    dockSlider(ui.Slider(panel, ActionCamX.T(label or key), def[2], def[3], decimals,
        function() return cv:GetFloat() end, function(value) cv:SetFloat(value) end))
end
local function build(panel, tab, refresh)
    panel:Clear()
    local selected = ActionCamX.GetInterface()
    local title=ui.Label(panel,ActionCamX.T(tab),"ACX.Title") title:Dock(TOP) title:DockMargin(0,0,0,12)
    for _, item in ipairs(pages[tab] or {}) do
        local kind,key=item[1],item[2]
        if kind == "interface_type" then
            local label=ui.Label(panel,ActionCamX.T("interface_type"),"ACX.Body") label:Dock(TOP)
            local combo=ui.ComboBox(panel) combo:Dock(TOP) combo:SetTall(28) combo:DockMargin(0,4,0,8)
            combo:SetValue(ActionCamX.T(selected.label))
            for _,interface in ipairs(ActionCamX.Interfaces) do combo:AddChoice(ActionCamX.T(interface.label),interface.id) end
            combo.OnSelect=function(_,_,_,id) ActionCamX.SelectInterface(id) end
            for _,field in ipairs(selected.textFields or {}) do
                local fieldLabel=ui.Label(panel,ActionCamX.T(field.label),"ACX.Body") fieldLabel:Dock(TOP)
                local entry=vgui.Create("DTextEntry",panel) entry:Dock(TOP) entry:SetTall(28) entry:DockMargin(0,4,0,8) entry:SetValue(S[field.key]:GetString()) entry:SetFont("ACX.Body") entry:SetTextColor(colors.text) entry:SetCursorColor(colors.accent) entry:SetHighlightColor(colors.accent) entry.Paint=function(self,w,h) draw.RoundedBox(6,0,0,w,h,colors.line) draw.RoundedBox(5,1,1,w-2,h-2,colors.panel) self:DrawTextEntryText(colors.text,colors.accent,colors.text) end
                local function saveText(self)
                    if ActionCamX.GetInterface().id ~= selected.id then return end

                    local cv = S[field.key]
                    local value = self:GetValue()
                    if value ~= cv:GetString() then cv:SetString(value) end
                end
                entry.OnEnter=saveText entry.OnLoseFocus=saveText
            end
            if selected.textFields and #selected.textFields > 0 then local help=ui.Label(panel,ActionCamX.T("text_help"),"ACX.Small",colors.muted) help:SetWrap(true) help:SetTall(38) help:Dock(TOP) help:DockMargin(0,0,0,8) end
        elseif kind == "bool" then
            addToggle(panel, key)
        elseif kind == "standard_crosshair" then
            if S.aim_2d:GetBool() then addToggle(panel, "standard_crosshair") end
        elseif kind == "hud_mode" then
            local cv=S.hud
            local choices={{1,"hud_on"},{0,"hud_off"},{2,"hud_off_full"}}
            local label=ui.Label(panel,ActionCamX.T("hud_game"),"ACX.Body") label:Dock(TOP)
            local combo=ui.ComboBox(panel) combo:Dock(TOP) combo:SetTall(28) combo:DockMargin(0,4,0,8)
            for _,choice in ipairs(choices) do combo:AddChoice(ActionCamX.T(choice[2]),choice[1]) end
            combo.OnSelect=function(_,_,_,value) RunConsoleCommand(cv:GetName(),tostring(value)) end
            local function update(self)
                local value=cv:GetInt()
                if self.hudMode==value then return end
                self.hudMode=value
                for _,choice in ipairs(choices) do
                    if choice[1]==value then self:SetValue(ActionCamX.T(choice[2])) break end
                end
            end
            combo.Think=update update(combo)
        elseif kind == "slider" then
            addSlider(panel, key)
        elseif kind == "lens" then
            local lens = ActionCamX.Lens
            dockSlider(ui.Slider(panel, ActionCamX.T("lens_distortion"), 0, 1, 2,
                function() return lens.GetDistortion(selected.id) end,
                function(value) lens.SetDistortion(selected.id, value) end))
            addSlider(panel, lens.ZoomKey(selected.id), "lens_zoom")
        elseif kind == "eye_effects" and selected.id ~= "gopro" then
            addToggle(panel, "eye_blur")
            addSlider(panel, "eye_blur_strength")
            addSlider(panel, "eye_clear_area")
            addSlider(panel, "vignette")
        elseif kind == "gopro_effects" and selected.id == "gopro" then
            addSlider(panel, "gopro_jello")
            addSlider(panel, "gopro_chroma")
            addSlider(panel, "gopro_grain")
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
        addButton(panel,"save",function() Derma_StringRequest("Action Cam X",ActionCamX.T("preset_name"),"",function(name) ActionCamX.SavePreset(name) refresh() end) end)
        addButton(panel,"load",function() if selected then ActionCamX.LoadPreset(selected) end end)
        addButton(panel,"delete",function() if selected then Derma_Query(selected.."?","Action Cam X",ActionCamX.T("yes"),function() ActionCamX.DeletePreset(selected) refresh() end,ActionCamX.T("cancel")) end end)
        --[[ Automatic weapon bindings are disabled for now.
        addButton(panel,"auto",function() if selected then Derma_StringRequest("Action Cam X",ActionCamX.T("auto_key"),"",function(key) ActionCamX.SetAuto(key,selected) refresh() end) end end)
        local label=ui.Label(panel,ActionCamX.T("auto_list"),"ACX.Heading") label:Dock(TOP) label:DockMargin(0,12,0,8)
        for key,name in SortedPairs(ActionCamX.Presets.auto) do local b=ui.Button(panel,key.." → "..name.."  ×") b:Dock(TOP) b:DockMargin(0,0,0,4) b.DoClick=function() ActionCamX.SetAuto(key,nil) refresh() end end
        ]]
    elseif tab == "record" then
        if showStandardBranchRecordingWarning and (BRANCH == "unknown" or BRANCH == "public") then
            local warning = ui.Label(panel, ActionCamX.T("record_standard_branch"), "ACX.Body")
            warning:SetWrap(true)
            warning:SetAutoStretchVertical(true)
            warning:Dock(TOP)
            return
        end

        local info=ui.Label(panel,ActionCamX.T("record_help"),"ACX.Small",colors.muted) info:SetWrap(true) info:SetTall(42) info:Dock(TOP)
        addButton(panel,"start",function() ActionCamX.StartRecording() end)
        addButton(panel,"start_death",function() ActionCamX.StartRecording("death") end)
        addButton(panel,"stop",ActionCamX.StopRecording)

        local status=vgui.Create("DPanel",panel)
        status:Dock(TOP)
        status:SetTall(28)
        status:SetMouseInputEnabled(false)
        status.Paint=function(_,_,h)
            if not ActionCamX.Recording then return end
            draw.RoundedBox(6, 0, h / 2 - 6, 12, 12, colors.accent)
            draw.SimpleText(ActionCamX.T("record_active"), "ACX.Body", 20, h / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    elseif tab == "other" then
        for _,lang in ipairs({{"English","en"},{"Русский","ru"}}) do local b=ui.Button(panel,lang[1],S.language:GetString()==lang[2]) b:Dock(TOP) b:DockMargin(0,0,0,6) b.DoClick=function() RunConsoleCommand(S.language:GetName(),lang[2]) end end
        addButton(panel,"reset",function() Derma_Query(ActionCamX.T("confirm_reset"),"Action Cam X",ActionCamX.T("yes"),function() RunConsoleCommand("actioncamx_reset") refresh() end,ActionCamX.T("cancel")) end)
    end
end
function ActionCamX.OpenMenu()
    if IsValid(menu) then menu:MakePopup() return end
    local width,height=math.min(700,ScrW()-40),math.min(510,ScrH()-40)
    menu=vgui.Create("DFrame") menu:SetSize(width,height) menu:Center() menu:SetTitle("") menu:ShowCloseButton(false) menu:SetDraggable(true) menu:MakePopup() menu:SetAlpha(0) menu:AlphaTo(255,0.2,0)
    menu.Paint=function(_,w,h) draw.RoundedBox(10,0,0,w,h,colors.line) draw.RoundedBox(9,1,1,w-2,h-2,colors.background) draw.RoundedBoxEx(9,1,1,154,h-2,colors.sidebar,true,false,true,false) surface.SetDrawColor(colors.line) surface.DrawRect(155,1,1,h-2) draw.SimpleText("ACTION CAM", "ACX.Heading", 12, 17, colors.text) surface.SetFont("ACX.Heading") local titleWidth = surface.GetTextSize("ACTION CAM ") draw.SimpleText("X", "ACX.LogoX", 12 + titleWidth, 15, colors.accent) end
    local close=ui.Button(menu,"×") close:SetSize(32,32) close:SetPos(width-42,8) close.DoClick=function() menu:Close() end
    local content=ui.ScrollPanel(menu) content:SetPos(172,48) content:SetSize(width-190,height-62)
    local refresh refresh=function() build(content,currentTab,refresh) end
    refreshMenu=refresh
    local tabs=ui.ScrollPanel(menu) tabs:SetPos(8,55) tabs:SetSize(139,height-63)
    for _,tab in ipairs({"camera","position","interface","aimtab","presets","record","other"}) do
        local b=vgui.Create("DButton",tabs) b:SetText("") b:Dock(TOP) b:SetTall(37) b:DockMargin(0,0,0,6) b:SetCursor("hand")
        b.Paint=function(self,w,h) self.fade=Lerp(math.min(FrameTime()*10,1),self.fade or 0,(currentTab==tab or self:IsHovered()) and 1 or 0) draw.RoundedBox(6,0,0,w,h,Color(colors.panel.r,colors.panel.g,colors.panel.b,255*self.fade)) if currentTab==tab then draw.RoundedBox(2,0,8,3,h-16,colors.accent) end draw.SimpleText(ActionCamX.T(tab),"ACX.Body",10,h/2,currentTab==tab and colors.accent or colors.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER) end
        b.DoClick=function() currentTab=tab refresh() end
    end
    refresh()
end

local function openStartupMenu()
    if S.enabled:GetBool() then ActionCamX.OpenMenu() end
end

hook.Add("InitPostEntity", "ActionCamX.MenuOnMapLoad", function()
    if not ActionCamX.ShowCompatibilityWarning(openStartupMenu) then openStartupMenu() end
end)

cvars.AddChangeCallback(S.language:GetName(),function()
    timer.Simple(0,function() if IsValid(menu) and refreshMenu then refreshMenu() end end)
end,"ActionCamX.MenuLanguage")

cvars.AddChangeCallback(S.interface_type:GetName(),function()
    timer.Simple(0,function() if IsValid(menu) and refreshMenu and currentTab == "interface" then refreshMenu() end end)
end,"ActionCamX.MenuInterfaceType")

cvars.AddChangeCallback(S.aim_2d:GetName(),function()
    timer.Simple(0,function() if IsValid(menu) and refreshMenu and currentTab == "aimtab" then refreshMenu() end end)
end,"ActionCamX.MenuAim2D")

cvars.AddChangeCallback(S.enabled:GetName(),function(_,oldValue,newValue)
    if tonumber(oldValue) == 0 and tonumber(newValue) ~= 0 then
        timer.Simple(0,function() if S.enabled:GetBool() then ActionCamX.OpenMenu() end end)
    end
end,"ActionCamX.MenuOnEnable")

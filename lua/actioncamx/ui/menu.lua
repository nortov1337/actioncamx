local ui = ActionCamX.UI
local colors = ui.colors
local menu
local currentTab = "camera"

local function addTitle(panel, title, description)
    local label = ui.Label(panel, ActionCamX.T(title), "ACX.Title")
    label:Dock(TOP)
    label:DockMargin(0, 0, 0, 8)
    if description then
        local sub = ui.Label(panel, ActionCamX.T(description), "ACX.Small", colors.muted)
        sub:Dock(TOP)
        sub:DockMargin(0, 0, 0, 24)
    end
end

local function addToggle(panel, key, setting)
    local cvar = ActionCamX.Settings[setting]
    local button = ui.Toggle(panel, ActionCamX.T(key), cvar:GetBool())
    button:Dock(TOP)
    button.DoClick = function() RunConsoleCommand(cvar:GetName(), cvar:GetBool() and "0" or "1") end
    button.Paint = function(_, w, h)
        local active = cvar:GetBool()
        draw.SimpleText(ActionCamX.T(key), "ACX.Body", 0, h / 2, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(active and colors.accent or colors.line)
        surface.DrawRect(w - 38, h / 2 - 9, 38, 18)
        surface.SetDrawColor(active and colors.background or colors.muted)
        surface.DrawRect(w - (active and 17 or 35), h / 2 - 6, 12, 12)
    end
end

local function addSlider(panel, key, setting, min, max, decimals)
    local slider = ui.Slider(panel, ActionCamX.T(key), ActionCamX.Settings[setting]:GetFloat())
    slider:SetMinMax(min, max)
    slider:SetDecimals(decimals)
    slider:SetConVar(ActionCamX.Settings[setting]:GetName())
    slider:Dock(TOP)
    slider:DockMargin(0, 0, 0, 8)
end

local function buildPage(panel, tab, refresh)
    panel:Clear()
    if tab == "camera" then
        addTitle(panel, "camera", "camera_desc")
        addToggle(panel, "enabled", "enabled")
        addToggle(panel, "pause", "tool_pause")
        addSlider(panel, "fov", "fov", 60, 130, 0)
    elseif tab == "movement" then
        addTitle(panel, "movement", "movement_desc")
        addSlider(panel, "motion", "motion", 0, 2, 2)
        addSlider(panel, "roll", "roll", 0, 3, 2)
        addSlider(panel, "smooth", "smooth", 1, 20, 0)
    else
        addTitle(panel, "other")
        local label = ui.Label(panel, ActionCamX.T("language"), "ACX.Body")
        label:Dock(TOP)
        label:DockMargin(0, 18, 0, 10)
        for _, item in ipairs({ { "English", "en" }, { "Русский", "ru" } }) do
            local button = ui.Button(panel, item[1], ActionCamX.Settings.language:GetString() == item[2])
            button:Dock(TOP)
            button:DockMargin(0, 0, 0, 8)
            button.DoClick = function()
                RunConsoleCommand("actioncamx_language", item[2])
                refresh()
            end
        end
    end
end

function ActionCamX.OpenMenu()
    if IsValid(menu) then menu:MakePopup() return end
    local width = math.min(940, ScrW() - 40)
    local height = math.min(650, ScrH() - 40)
    menu = vgui.Create("DFrame")
    menu:SetSize(width, height)
    menu:Center()
    menu:SetTitle("")
    menu:ShowCloseButton(false)
    menu:SetDraggable(false)
    menu:MakePopup()
    menu.Paint = function(_, w, h)
        surface.SetDrawColor(colors.background) surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(colors.sidebar) surface.DrawRect(0, 0, 220, h)
        surface.SetDrawColor(colors.line) surface.DrawOutlinedRect(0, 0, w, h) surface.DrawRect(220, 0, 1, h)
        draw.SimpleText("ACTION CAM", "ACX.Heading", 24, 30, colors.text)
        draw.SimpleText("X", "ACX.Heading", 138, 30, colors.accent)
    end
    local close = ui.Button(menu, "×")
    close:SetSize(38, 38) close:SetPos(width - 56, 18)
    close.DoClick = function() menu:Close() end
    local content = vgui.Create("DScrollPanel", menu)
    content:SetPos(253, 70) content:SetSize(width - 286, height - 94)
    local refresh
    refresh = function() buildPage(content, currentTab, refresh) end
    for index, tab in ipairs({ "camera", "movement", "other" }) do
        local button = vgui.Create("DButton", menu)
        button:SetText("") button:SetPos(12, 95 + (index - 1) * 44) button:SetSize(196, 38)
        button:SetCursor("hand")
        button.Paint = function(self, w, h)
            if currentTab == tab or self:IsHovered() then
                surface.SetDrawColor(colors.panel) surface.DrawRect(0, 0, w, h)
            end
            draw.SimpleText(ActionCamX.T(tab), "ACX.Body", 12, h / 2, currentTab == tab and colors.accent or colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        button.DoClick = function() currentTab = tab refresh() end
    end
    refresh()
end

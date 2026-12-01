local ui = ActionCamX.UI
local colors = ui.colors
local menu
local currentTab = "overview"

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

local function buildPage(panel, tab, refresh)
    panel:Clear()
    if tab == "overview" then
        addTitle(panel, "overview", "demo_desc")
        for _, item in ipairs({ { "demo_toggle", true }, { "demo_option", false } }) do
            local toggle = ui.Toggle(panel, ActionCamX.T(item[1]), item[2])
            toggle:Dock(TOP)
        end
        for _, item in ipairs({ { "demo_intensity", 65 }, { "demo_smooth", 35 } }) do
            local slider = ui.Slider(panel, ActionCamX.T(item[1]), item[2])
            slider:Dock(TOP)
            slider:DockMargin(0, 0, 0, 8)
        end
        for index, key in ipairs({ "demo_primary", "demo_button" }) do
            local button = ui.Button(panel, ActionCamX.T(key), index == 1)
            button:Dock(TOP)
            button:DockMargin(0, 0, 0, 8)
        end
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
    for index, tab in ipairs({ "overview", "other" }) do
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

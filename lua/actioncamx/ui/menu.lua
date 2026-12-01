local ui = ActionCamX.UI
local colors = ui.colors
local menu

function ActionCamX.OpenMenu()
    if IsValid(menu) then
        menu:MakePopup()
        return
    end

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
        surface.SetDrawColor(colors.background)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(colors.sidebar)
        surface.DrawRect(0, 0, 220, h)
        surface.SetDrawColor(colors.line)
        surface.DrawOutlinedRect(0, 0, w, h)
        surface.DrawRect(220, 0, 1, h)
        draw.SimpleText("ACTION CAM", "ACX.Heading", 24, 30, colors.text)
        draw.SimpleText("X", "ACX.Heading", 138, 30, colors.accent)
        draw.SimpleText("ПОСТОБРАБОТКА", "ACX.Small", 24, 58, colors.muted)
        draw.SimpleText("01  /  ОБЗОР", "ACX.Small", 24, 114, colors.accent)
        draw.SimpleText("РАННЯЯ ВЕРСИЯ", "ACX.Small", 24, h - 35, colors.muted)
    end

    local close = ui.Button(menu, "×")
    close:SetSize(38, 38)
    close:SetPos(width - 56, 18)
    close.DoClick = function() menu:Close() end

    local scroll = vgui.Create("DScrollPanel", menu)
    scroll:SetPos(253, 70)
    scroll:SetSize(width - 286, height - 94)

    local title = ui.Label(scroll, "Панель управления", "ACX.Title")
    title:Dock(TOP)
    title:DockMargin(0, 0, 0, 8)

    local subtitle = ui.Label(scroll, "Компоненты интерфейса · настройки пока не влияют на камеру", "ACX.Small", colors.muted)
    subtitle:Dock(TOP)
    subtitle:DockMargin(0, 0, 0, 26)

    local heading = ui.Label(scroll, "ОСНОВНЫЕ ЭЛЕМЕНТЫ", "ACX.Small", colors.accent)
    heading:Dock(TOP)
    heading:DockMargin(0, 0, 0, 12)

    local toggle = ui.Toggle(scroll, "Пример переключателя", true)
    toggle:Dock(TOP)
    local secondToggle = ui.Toggle(scroll, "Дополнительная опция", false)
    secondToggle:Dock(TOP)
    secondToggle:DockMargin(0, 0, 0, 16)

    local slider = ui.Slider(scroll, "Интенсивность", 65)
    slider:Dock(TOP)
    local secondSlider = ui.Slider(scroll, "Плавность", 35)
    secondSlider:Dock(TOP)
    secondSlider:DockMargin(0, 0, 0, 22)

    local buttonsHeading = ui.Label(scroll, "КНОПКИ", "ACX.Small", colors.accent)
    buttonsHeading:Dock(TOP)
    buttonsHeading:DockMargin(0, 0, 0, 12)

    local primary = ui.Button(scroll, "Основная кнопка", true)
    primary:Dock(TOP)
    primary:DockMargin(0, 0, 0, 8)
    local secondary = ui.Button(scroll, "Обычная кнопка")
    secondary:Dock(TOP)
    secondary:DockMargin(0, 0, 0, 24)

    local note = ui.Label(scroll, "Это демонстрационная страница. Настройки появятся позже.", "ACX.Small", colors.muted)
    note:Dock(TOP)
end

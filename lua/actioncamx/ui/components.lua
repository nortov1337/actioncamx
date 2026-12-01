local ui = {}
ActionCamX.UI = ui

ui.colors = {
    background = Color(17, 20, 22),
    sidebar = Color(22, 26, 28),
    panel = Color(29, 34, 35),
    line = Color(53, 62, 59),
    text = Color(238, 243, 239),
    muted = Color(143, 158, 150),
    accent = Color(151, 235, 163)
}

surface.CreateFont("ACX.Title", { font = "Roboto", size = 26, weight = 800, extended = true })
surface.CreateFont("ACX.Heading", { font = "Roboto", size = 18, weight = 700, extended = true })
surface.CreateFont("ACX.Body", { font = "Roboto", size = 16, weight = 500, extended = true })
surface.CreateFont("ACX.Small", { font = "Roboto", size = 14, weight = 500, extended = true })

function ui.Label(parent, text, font, color)
    local label = vgui.Create("DLabel", parent)
    label:SetFont(font or "ACX.Body")
    label:SetTextColor(color or ui.colors.text)
    label:SetText(text)
    label:SizeToContents()
    return label
end

function ui.Button(parent, text, accent)
    local button = vgui.Create("DButton", parent)
    button:SetText("")
    button:SetTall(38)
    button:SetCursor("hand")
    button.Paint = function(self, w, h)
        local color = accent and ui.colors.accent or (self:IsHovered() and ui.colors.line or ui.colors.panel)
        surface.SetDrawColor(color)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText(text, "ACX.Body", w / 2, h / 2, accent and ui.colors.background or ui.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return button
end

function ui.Toggle(parent, text, initial)
    local button = vgui.Create("DButton", parent)
    local active = initial or false
    button:SetText("")
    button:SetTall(40)
    button:SetCursor("hand")
    button.DoClick = function() active = not active end
    button.Paint = function(_, w, h)
        draw.SimpleText(text, "ACX.Body", 0, h / 2, ui.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(active and ui.colors.accent or ui.colors.line)
        surface.DrawRect(w - 38, h / 2 - 9, 38, 18)
        surface.SetDrawColor(active and ui.colors.background or ui.colors.muted)
        surface.DrawRect(w - (active and 17 or 35), h / 2 - 6, 12, 12)
    end
    return button
end

function ui.Slider(parent, text, initial)
    local slider = vgui.Create("DNumSlider", parent)
    slider:SetText(text)
    slider:SetMinMax(0, 100)
    slider:SetDecimals(0)
    slider:SetValue(initial or 50)
    slider:SetTall(42)
    slider.Label:SetFont("ACX.Body")
    slider.Label:SetTextColor(ui.colors.text)
    slider.TextArea:SetFont("ACX.Small")
    slider.TextArea:SetTextColor(ui.colors.muted)
    slider.Slider.Knob.Paint = function(_, w, h)
        surface.SetDrawColor(ui.colors.accent)
        surface.DrawRect(0, h / 2 - 6, w, 12)
    end
    return slider
end

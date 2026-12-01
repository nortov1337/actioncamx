local ui = {}
ActionCamX.UI = ui

ui.colors = {
    background = Color(12, 12, 14),
    sidebar = Color(18, 18, 20),
    panel = Color(28, 28, 31),
    line = Color(61, 40, 43),
    text = Color(245, 245, 245),
    muted = Color(158, 151, 153),
    accent = Color(220, 42, 54)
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
        draw.SimpleText(text, "ACX.Body", w / 2, h / 2, ui.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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
        surface.SetDrawColor(active and ui.colors.text or ui.colors.muted)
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
    slider.Slider.Paint = function(_, w, h)
        surface.SetDrawColor(ui.colors.line)
        surface.DrawRect(0, h / 2 - 2, w, 4)
    end
    slider.Slider.Knob.Paint = function(_, w, h)
        surface.SetDrawColor(ui.colors.accent)
        surface.DrawRect(0, h / 2 - 6, w, 12)
    end
    return slider
end

-- Keep scroll controls consistent in both the navigation and settings panels.
function ui.ScrollPanel(parent)
    local panel = vgui.Create("DScrollPanel", parent)
    ui.StyleScrollBar(panel:GetVBar())
    return panel
end

function ui.StyleScrollBar(bar)
    bar:SetWide(8)
    bar.Paint = function(_, w, h)
        surface.SetDrawColor(ui.colors.sidebar)
        surface.DrawRect(0, 0, w, h)
    end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnUp:SetTall(0)
    bar.btnDown:SetTall(0)
    bar.btnGrip.Paint = function(self, w, h)
        surface.SetDrawColor(self:IsHovered() and ui.colors.accent or ui.colors.line)
        surface.DrawRect(1, 0, w - 2, h)
    end
end

function ui.ComboBox(parent)
    local combo = vgui.Create("DComboBox", parent)
    combo:SetFont("ACX.Body")
    combo:SetTextColor(ui.colors.text)
    combo:SetCursor("hand")
    combo:SetContentAlignment(4)
    combo:SetTextInset(10, 0)
    combo.Paint = function(self, w, h)
        surface.SetDrawColor(self:IsHovered() and ui.colors.line or ui.colors.panel)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(ui.colors.accent)
        surface.DrawOutlinedRect(0, 0, w, h)
        draw.SimpleText("▾", "ACX.Body", w - 14, h / 2, ui.colors.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    combo.DropButton.Paint = function() end
    -- DComboBox creates its menu on demand, so style its options after opening.
    local openMenu = combo.OpenMenu
    combo.OpenMenu = function(self, ...)
        openMenu(self, ...)
        if not IsValid(self.Menu) then return end
        ui.StyleScrollBar(self.Menu:GetVBar())
        self.Menu.Paint = function(_, w, h)
            surface.SetDrawColor(ui.colors.background)
            surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(ui.colors.accent)
            surface.DrawOutlinedRect(0, 0, w, h)
        end
        for _, option in ipairs(self.Menu:GetCanvas():GetChildren()) do
            if option.SetFont then option:SetFont("ACX.Body") end
            if option.SetTextColor then option:SetTextColor(ui.colors.text) end
            option.Paint = function(item, w, h)
                if item:IsHovered() then
                    surface.SetDrawColor(ui.colors.line)
                    surface.DrawRect(0, 0, w, h)
                end
            end
        end
    end
    return combo
end

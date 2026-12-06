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
surface.CreateFont("ACX.LogoX", { font = "Roboto", size = 22, weight = 800, extended = true })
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
    function button:SetCaption(caption)
        text = caption
    end
    button.Paint = function(self, w, h)
        if not self:IsEnabled() then
            draw.RoundedBox(6, 0, 0, w, h, ui.colors.panel)
            draw.SimpleText(text, "ACX.Body", w / 2, h / 2, ui.colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        self.hover = Lerp(math.min(FrameTime() * 10, 1), self.hover or 0, self:IsHovered() and 1 or 0)
        local base = accent and ui.colors.accent or ui.colors.panel
        local target = accent and ui.colors.text or ui.colors.line
        local amount = self.hover * (accent and 0.12 or 1)
        local color = Color(Lerp(amount, base.r, target.r), Lerp(amount, base.g, target.g), Lerp(amount, base.b, target.b))
        draw.RoundedBox(6, 0, 0, w, h, color)
        draw.SimpleText(text, "ACX.Body", w / 2, h / 2, ui.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return button
end

function ui.Toggle(parent, text, initial, getActive)
    local button = vgui.Create("DButton", parent)
    local active = initial or false
    button:SetText("")
    button:SetTall(40)
    button:SetCursor("hand")
    button.DoClick = function() active = not active end
    button.Paint = function(self, w, h)
        local enabled = getActive and getActive() or (not getActive and active)
        self.progress = Lerp(math.min(FrameTime() * 12, 1), self.progress or (enabled and 1 or 0), enabled and 1 or 0)
        local t = self.progress
        local color = Color(Lerp(t, ui.colors.line.r, ui.colors.accent.r), Lerp(t, ui.colors.line.g, ui.colors.accent.g), Lerp(t, ui.colors.line.b, ui.colors.accent.b))
        draw.SimpleText(text, "ACX.Body", 0, h / 2, ui.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(9, w - 38, h / 2 - 9, 38, 18, color)
        draw.RoundedBox(6, w - 35 + 18 * t, h / 2 - 6, 12, 12, ui.colors.text)
    end
    return button
end

function ui.Slider(parent, text, minimum, maximum, decimals, getValue, setValue)
    local slider = vgui.Create("DNumSlider", parent)
    slider:SetText(text)
    slider:SetMinMax(minimum, maximum)
    slider:SetDecimals(decimals)
    slider:SetValue(getValue())

    local syncing = false
    slider.OnValueChanged = function(_, value)
        if syncing then return end

        value = math.Round(value, decimals)
        if value ~= math.Round(getValue(), decimals) then setValue(value) end
    end

    slider.Think = function(self)
        if self:IsEditing() then return end

        local value = getValue()
        if value == self:GetValue() then return end
        syncing = true
        self:SetValue(value)
        syncing = false
    end
    slider:SetTall(42)
    slider.Label:SetFont("ACX.Body")
    slider.Label:SetTextColor(ui.colors.text)
    slider.TextArea:SetFont("ACX.Small")
    slider.TextArea:SetTextColor(ui.colors.muted)
    slider.Slider.Paint = function(_, w, h)
        draw.RoundedBox(2, 0, h / 2 - 2, w, 4, ui.colors.line)
    end
    slider.Slider.Knob.Paint = function(_, w, h)
        draw.RoundedBox(6, 0, h / 2 - 6, w, 12, ui.colors.accent)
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
        draw.RoundedBox(4, 0, 0, w, h, ui.colors.sidebar)
    end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnUp:SetTall(0)
    bar.btnDown:SetTall(0)
    bar.btnGrip.Paint = function(self, w, h)
        draw.RoundedBox(3, 1, 0, w - 2, h, self:IsHovered() and ui.colors.accent or ui.colors.line)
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
        draw.RoundedBox(6, 0, 0, w, h, ui.colors.accent)
        draw.RoundedBox(5, 1, 1, w - 2, h - 2, self:IsHovered() and ui.colors.line or ui.colors.panel)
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
            draw.RoundedBox(6, 0, 0, w, h, ui.colors.accent)
            draw.RoundedBox(5, 1, 1, w - 2, h - 2, ui.colors.background)
        end
        for _, option in ipairs(self.Menu:GetCanvas():GetChildren()) do
            if option.GetText then
                local selected = option:GetText() == self:GetText()
                local color = selected and ui.colors.accent or ui.colors.text
                option:SetFont("ACX.Body")
                option:SetTextColor(color)
                option.UpdateColours = function(item) item:SetTextColor(color) end
                option.Paint = function(item, w, h)
                    if selected or item:IsHovered() then
                        draw.RoundedBox(5, 1, 1, w - 2, h - 2, ui.colors.line)
                    end
                end
            end
        end
    end
    return combo
end

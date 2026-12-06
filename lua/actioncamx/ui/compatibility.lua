local incompatibleAddons = {
    { id = "3229829562", name = "Homicbox Half-Life 2 Weapon Pack" }
}

function ActionCamX.ShowCompatibilityWarning(onClose)
    local installed = {}
    for _, addon in pairs(engine.GetAddons()) do
        if addon.downloaded and addon.mounted then
            installed[tostring(addon.wsid)] = true
        end
    end

    local conflicts = {}
    for _, addon in ipairs(incompatibleAddons) do
        if installed[addon.id] then
            conflicts[#conflicts + 1] = addon.name
        end
    end
    if #conflicts == 0 then return false end

    local ui = ActionCamX.UI
    local frame = vgui.Create("DFrame")
    frame:SetTitle("")
    frame:SetSize(math.min(480, ScrW() - 40), math.min(240, ScrH() - 40))
    frame:Center()
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame:DockPadding(16, 12, 16, 16)
    frame.Paint = function(_, width, height)
        draw.RoundedBox(10, 0, 0, width, height, ui.colors.line)
        draw.RoundedBox(9, 1, 1, width - 2, height - 2, ui.colors.background)
    end

    local title = ui.Label(frame, ActionCamX.T("compatibility_title"), "ACX.Heading")
    title:Dock(TOP)
    title:DockMargin(0, 0, 0, 10)
    title:SetWrap(true)
    title:SetAutoStretchVertical(true)

    local close = ui.Button(frame, string.format(ActionCamX.T("compatibility_countdown"), 5), true)
    close:Dock(BOTTOM)
    close:DockMargin(0, 12, 0, 0)
    close:SetEnabled(false)

    local content = ui.ScrollPanel(frame)
    content:Dock(FILL)
    local message = ui.Label(content, ActionCamX.T("compatibility_message") .. "\n\n" .. table.concat(conflicts, "\n"))
    message:Dock(TOP)
    message:SetWrap(true)
    message:SetAutoStretchVertical(true)

    frame:MakePopup()
    frame:DoModal()

    local canCloseAt = SysTime() + 5
    local lastSeconds = 5
    close.Think = function(self)
        local seconds = math.max(0, math.ceil(canCloseAt - SysTime()))
        if seconds == lastSeconds then return end
        lastSeconds = seconds

        if seconds == 0 then
            self:SetCaption(ActionCamX.T("compatibility_close"))
            self:SetEnabled(true)
        else
            self:SetCaption(string.format(ActionCamX.T("compatibility_countdown"), seconds))
        end
    end

    close.DoClick = function()
        if SysTime() >= canCloseAt then frame:Close() end
    end
    frame.OnClose = onClose
    return true
end

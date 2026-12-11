list.Set("DesktopWindows", "ActionCamX", {
    title = "Action Cam X",
    icon = "actioncamx/context_menu.png",
    width = 0,
    height = 0,
    init = function(_, window)
        window:Remove()
        ActionCamX.OpenMenu()
    end
})

hook.Add("ContextMenuOpened", "ActionCamX.OrderContextShortcut", function()
    local widgets = IsValid(g_ContextMenu) and g_ContextMenu.DesktopWidgets
    if not IsValid(widgets) then return end

    local shortcut, playerModel, previous
    local children = widgets:GetChildren()
    for index, button in ipairs(children) do
        if button.WidgetClass == "ActionCamX" then
            shortcut, previous = button, children[index - 1]
        elseif button.WidgetClass == "PlayerEditor" then
            playerModel = button
        end
    end
    if IsValid(shortcut) and IsValid(playerModel) and previous ~= playerModel then
        shortcut:MoveToAfter(playerModel)
        widgets:Layout()
    end
end)

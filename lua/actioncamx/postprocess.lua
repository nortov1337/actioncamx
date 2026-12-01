local enabled = CreateClientConVar("actioncamx", "0", true, false, "Enable Action Cam X", 0, 1)

concommand.Add("actioncamx_toggle", function()
    RunConsoleCommand("actioncamx", enabled:GetBool() and "0" or "1")
end)

concommand.Add("actioncamx_menu", function()
    ActionCamX.OpenMenu()
end)

hook.Add("RenderScreenspaceEffects", "ActionCamX.Indicator", function()
    if not enabled:GetBool() then return end

    surface.SetDrawColor(92, 255, 123, 255)
    surface.DrawRect(24, 24, 32, 18)
end)

list.Set("PostProcess", "Action Cam X", {
    icon = "gui/postprocess/colour.png",
    convar = "actioncamx",
    category = "#shaders_pp",
    cpanel = function(panel)
        panel:Button("Открыть меню Action Cam X", "actioncamx_menu")
    end
})

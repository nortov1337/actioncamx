hook.Add("RenderScreenspaceEffects", "ActionCamX.Indicator", function()
    if not ActionCamX.Settings.enabled:GetBool() then return end
    surface.SetDrawColor(92, 255, 123, 255)
    surface.DrawRect(24, 24, 32, 18)
end)

list.Set("PostProcess", "Action Cam X", {
    icon = "gui/postprocess/colour.png",
    convar = "actioncamx",
    category = "#shaders_pp",
    cpanel = function(panel)
        panel:Button(ActionCamX.T("open"), "actioncamx_menu")
    end
})

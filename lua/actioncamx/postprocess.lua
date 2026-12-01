list.Set("PostProcess", "Action Cam X", {
    icon = "gui/postprocess/colour.png",
    convar = "actioncamx",
    category = "#shaders_pp",
    cpanel = function(panel)
        panel:Button(ActionCamX.T("open"), "actioncamx_menu")
    end
})

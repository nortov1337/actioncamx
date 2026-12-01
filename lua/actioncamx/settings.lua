local definitions = {
    enabled = { "actioncamx", "0", 0, 1, "Enable Action Cam X" },
    fov = { "actioncamx_fov", "100", 60, 130, "Camera field of view" },
    motion = { "actioncamx_motion", "0.7", 0, 2, "Camera movement strength" },
    roll = { "actioncamx_roll", "0.8", 0, 3, "Camera roll strength" },
    smooth = { "actioncamx_smooth", "8", 1, 20, "Camera smoothing speed" },
    tool_pause = { "actioncamx_tool_pause", "1", 0, 1, "Suspend camera for physgun and toolgun" },
    language = { "actioncamx_language", "en", nil, nil, "Interface language: en or ru" }
}

ActionCamX.Settings = {}
for key, def in pairs(definitions) do
    ActionCamX.Settings[key] = CreateClientConVar(def[1], def[2], true, false, def[5], def[3], def[4])
end

concommand.Add("actioncamx_toggle", function()
    RunConsoleCommand("actioncamx", ActionCamX.Settings.enabled:GetBool() and "0" or "1")
end)

concommand.Add("actioncamx_menu", function()
    ActionCamX.OpenMenu()
end)

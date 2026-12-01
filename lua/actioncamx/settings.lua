local definitions = {
    enabled = { "actioncamx", "0", 0, 1, "Enable Action Cam X" },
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

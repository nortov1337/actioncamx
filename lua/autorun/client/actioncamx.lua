ActionCamX = ActionCamX or {}

function ActionCamX.Log(message)
    print("[ACX] " .. tostring(message))
end

include("actioncamx/settings.lua")
include("actioncamx/localization.lua")
include("actioncamx/ui/components.lua")
include("actioncamx/ui/menu.lua")
hook.Remove("CalcView", "ActionCamX.Camera")
include("actioncamx/postprocess.lua")

ActionCamX.Log("Addon initialized")

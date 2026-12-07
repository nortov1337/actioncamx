ActionCamX = ActionCamX or {}
function ActionCamX.Log(message) print("[ACX] " .. tostring(message)) end
include("actioncamx/settings.lua")
include("actioncamx/localization.lua")
include("actioncamx/interfaces.lua")
include("actioncamx/lens.lua")
include("actioncamx/presets.lua")
include("actioncamx/record.lua")
include("actioncamx/ui/components.lua")
include("actioncamx/ui/compatibility.lua")
include("actioncamx/ui/menu.lua")
include("actioncamx/camera.lua")
include("actioncamx/postprocess.lua")
ActionCamX.Log("Addon initialized")

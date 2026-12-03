-- Salatis Base redraws the scene from its own camera for most weapons.
local function wrapSalatisCamera(event, id)
 local callbacks = hook.GetTable()[event]
 local original = callbacks and callbacks[id]
 if not original or original == ActionCamX.SalatisCameraHooks[id] then return end

 local function callback(...)
  if ActionCamX.Active and ActionCamX.Active() then
   local ply = LocalPlayer()
   local viewEntity = GetViewEntity()
   local rag = ply:GetRagdollEntity()
   if viewEntity == ply or (IsValid(rag) and viewEntity == rag) then
    local entity = IsValid(rag) and rag or ply
    local attachment = entity:LookupAttachment(ActionCamX.Settings.attachment:GetString())
    if attachment and attachment > 0 and entity:GetAttachment(attachment) then return end
   end
  end
  return original(...)
 end

 ActionCamX.SalatisCameraHooks[id] = callback
 hook.Add(event, id, callback)
end

ActionCamX = ActionCamX or {}
ActionCamX.SalatisCameraHooks = ActionCamX.SalatisCameraHooks or {}
local function installSalatisCompatibility()
 wrapSalatisCamera("CalcView", "fwep-camera")
 wrapSalatisCamera("RenderScene", "fwep-viewbobfix")
end
hook.Add("InitPostEntity", "ActionCamX.SalatisCompatibility", installSalatisCompatibility)
hook.Add("OnReloaded", "ActionCamX.SalatisCompatibility", installSalatisCompatibility)
timer.Simple(0, installSalatisCompatibility)

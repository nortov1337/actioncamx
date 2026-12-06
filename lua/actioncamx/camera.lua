local S = ActionCamX.Settings
local smoothed

local function getAttachment(entity, name)
 local id = entity:LookupAttachment(name)
 if id and id > 0 then return entity:GetAttachment(id) end
end

function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil return false end
 local weapon = ply:GetActiveWeapon()
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil return false end
 return true
end

local function getHiddenCameraWeapon()
 if not S.hide_camera_model:GetBool() or not ActionCamX.Active() then return end
 local ply = LocalPlayer()
 if not ply:Alive() or GetViewEntity() ~= ply then return end
 local weapon = ply:GetActiveWeapon()
 if IsValid(weapon) and weapon:GetClass() == "gmod_camera" then return weapon end
end

hook.Add("CalcView", "ActionCamX.Camera", function(ply, origin, angles)
 if not ActionCamX.Active() then return end
 local rag = ply:GetRagdollEntity()
 if GetViewEntity() ~= ply and GetViewEntity() ~= rag then return end
 local entity = IsValid(rag) and rag or ply
 local name = S.attachment:GetString()
 local att = getAttachment(entity, name)
 local eyes
 if S.detached_camera:GetBool() and entity == ply and ply:Alive() and name == "forward" then
  eyes = getAttachment(entity, "eyes")
  att = att or eyes
 end
 if not att then smoothed = nil return end
 local offset = Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat())
 local rotation = Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), 0)
 local pos, ang = LocalToWorld(offset, rotation, att.Pos, att.Ang)
 if eyes then
  -- Start at the model's eyes and keep the forward offset clear of the face on steep pitches.
  pos = LocalToWorld(offset, Angle(), eyes.Pos, Angle(0, att.Ang.y, 0))
 end
 if entity == ply and getHiddenCameraWeapon() then
  ang = select(2, LocalToWorld(Vector(), rotation, pos, angles))
 end
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 if tr.Hit then pos = tr.HitPos end
 ang = Angle(ang.p, ang.y, 0)
 if S.smoothing:GetBool() then
  smoothed = smoothed or ang
  smoothed = LerpAngle(math.Clamp((1 - S.smooth_amount:GetFloat()) * 100 * FrameTime(), 0, 1), smoothed, ang)
  ang = smoothed
 else smoothed = nil end
 ang = Angle(ang.p, ang.y, S.ang_r:GetFloat())
 return {origin=pos, angles=ang, fov=S.fov:GetFloat(), drawviewer=S.draw_body:GetBool() and not tr.Hit, znear=S.znear:GetFloat()}
end)

hook.Add("PreRender", "ActionCamX.HideCameraWorldModel", function()
 local weapon = getHiddenCameraWeapon()
 local hidden = ActionCamX.HiddenCameraWeapon
 if hidden ~= weapon then
  if IsValid(hidden) then hidden:SetNoDraw(false) end
  ActionCamX.HiddenCameraWeapon = nil
 end
 if IsValid(weapon) and not weapon:GetNoDraw() then
  weapon:SetNoDraw(true)
  ActionCamX.HiddenCameraWeapon = weapon
 end
end)

hook.Add("PreDrawViewModel", "ActionCamX.HideCameraViewModel", function(_, ply, weapon)
 if ply == LocalPlayer() and IsValid(weapon) and weapon == getHiddenCameraWeapon() then return true end
end)

hook.Add("CreateMove", "ActionCamX.CameraToolInput", function(cmd)
 -- Camera uses secondary attack for zoom and roll instead of mouse look.
 if cmd:KeyDown(IN_ATTACK2) and getHiddenCameraWeapon() then cmd:RemoveKey(IN_ATTACK2) end
end)

hook.Add("AdjustMouseSensitivity", "ActionCamX.CameraToolSensitivity", function()
 if getHiddenCameraWeapon() then return -1 end
end)

hook.Add("PreRender", "ActionCamX.CameraToolFreeze", function()
 local weapon = getHiddenCameraWeapon()
 local override = ActionCamX.CameraToolFreezeOverride
 if override and override.weapon == weapon then return end
 if override and IsValid(override.weapon) and override.weapon.FreezeMovement == override.callback then
  override.weapon.FreezeMovement = override.previous
 end
 ActionCamX.CameraToolFreezeOverride = nil
 if not weapon then return end

 local original = weapon.FreezeMovement
 local function callback(self, ...)
  if self == getHiddenCameraWeapon() then return false end
  if original then return original(self, ...) end
 end
 ActionCamX.CameraToolFreezeOverride = {
  weapon=weapon, callback=callback, previous=rawget(weapon:GetTable(), "FreezeMovement")
 }
 weapon.FreezeMovement = callback
end)

hook.Add("PreRender", "ActionCamX.CameraZoomCompatibility", function()
 local views = hook.GetTable().CalcView
 local dolly = views and views.CameraZoom_Dolly
 if not dolly or dolly == ActionCamX.CameraZoomDolly then return end
 local function wrapped(...)
  if not getHiddenCameraWeapon() then return dolly(...) end
 end
 ActionCamX.CameraZoomDolly = wrapped
 hook.Add("CalcView", "CameraZoom_Dolly", wrapped)
end)

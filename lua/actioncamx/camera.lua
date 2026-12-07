local S = ActionCamX.Settings
local drawHUD = GetConVar("cl_drawhud")
local smoothed, smoothedPos
local previousEntity, previousAttachment, previousDetached
local weaponHudReady

local function resetSmoothing()
 smoothed, smoothedPos = nil, nil
end

local function getAttachment(entity, name)
 local id = entity:LookupAttachment(name)
 if id and id > 0 then return entity:GetAttachment(id) end
end

local function addBoxCorners(points, mins, maxs, origin, matrix)
 local forward, left, up
 if matrix then
  forward, left, up = matrix:GetForward(), -matrix:GetRight(), matrix:GetUp()
 end
 for _, x in ipairs({mins.x, maxs.x}) do
  for _, y in ipairs({mins.y, maxs.y}) do
   for _, z in ipairs({mins.z, maxs.z}) do
    local offset = matrix and (forward * x + left * y + up * z) or Vector(x, y, z)
    points[#points + 1] = origin + offset
   end
  end
 end
end

local function clearHeadFromView(ply, eyes, pos, ang, fov, znear, direction)
 local points = {}
 local scale = ply:GetModelScale()
 -- Cover the neck below the eyes and pad hitboxes for geometry outside them.
 addBoxCorners(points, Vector(-5, -5, -9) * scale, Vector(5, 5, 3) * scale, eyes)
 local set = ply:GetHitboxSet() or 0
 for hitbox = 0, (ply:GetHitBoxCount(set) or 0) - 1 do
  if ply:GetHitBoxHitGroup(hitbox, set) == HITGROUP_HEAD then
   local bone = ply:GetHitBoxBone(hitbox, set)
   local matrix = bone and bone >= 0 and ply:GetBoneMatrix(bone)
   local mins, maxs = ply:GetHitBoxBounds(hitbox, set)
   if matrix and mins and maxs then
    addBoxCorners(points, mins, maxs, matrix:GetTranslation(), matrix)
   end
  end
 end

 local forward, up, right = ang:Forward(), ang:Up(), ang:Right()
 if forward:Dot(direction) < 0 then direction = -direction end
 -- Source expresses the configured horizontal FOV at a 4:3 aspect ratio.
 local vertical = math.tan(math.rad(fov * 0.5)) * 0.75
 local horizontal = vertical * ScrW() / math.max(ScrH(), 1)
 local planes = {forward, forward * vertical + up, forward * vertical - up,
  forward * horizontal + right, forward * horizontal - right}
 local distance = math.huge
 for i, plane in ipairs(planes) do
  plane:Normalize()
  local depth = pos:Dot(plane) + (i == 1 and znear or 0)
  local furthest = -math.huge
  for _, point in ipairs(points) do
   furthest = math.max(furthest, point:Dot(plane))
  end
  local overlap = furthest - depth + scale
  if overlap <= 0 then return pos end
  local advance = direction:Dot(plane)
  if advance > 0.0001 then distance = math.min(distance, overlap / advance) end
 end
 -- Moving past just one frustum plane keeps the head out of the image.
 return pos + direction * distance
end

function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then resetSmoothing() return false end
 local weapon = ply:GetActiveWeapon()
 -- Let the engine initialize the weapon's HUD and crosshair in a normal frame.
 if not weaponHudReady and IsValid(weapon) and ply:Alive() and GetViewEntity() == ply and drawHUD:GetBool() then
  return false
 end
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then resetSmoothing() return false end
 return true
end

hook.Add("PostRender", "ActionCamX.InitializeWeaponHUD", function()
 if not drawHUD:GetBool() or render.GetRenderTarget() then return end
 local ply = LocalPlayer()
 if not IsValid(ply) or not ply:Alive() or GetViewEntity() ~= ply or not IsValid(ply:GetActiveWeapon()) then return end
 weaponHudReady = true
 hook.Remove("PostRender", "ActionCamX.InitializeWeaponHUD")
end)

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
 if GetViewEntity() ~= ply and GetViewEntity() ~= rag then resetSmoothing() return end
 local entity = IsValid(rag) and rag or ply
 local name = S.attachment:GetString()
 local detached = S.detached_camera:GetBool() and entity == ply and ply:Alive() and name == "forward"
 local att = not detached and getAttachment(entity, name)
 if not detached and not att then resetSmoothing() return end
 if entity ~= previousEntity or name ~= previousAttachment or detached ~= previousDetached then resetSmoothing() end
 previousEntity, previousAttachment, previousDetached = entity, name, detached

 local offset = Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat())
 local rotation = Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), 0)
 local pos, ang
 if detached then
  ang = select(2, LocalToWorld(Vector(), rotation, origin, angles))
 else
  pos, ang = LocalToWorld(offset, rotation, att.Pos, att.Ang)
  if entity == ply and getHiddenCameraWeapon() then
   ang = select(2, LocalToWorld(Vector(), rotation, pos, angles))
  end
 end
 ang = Angle(ang.p, ang.y, 0)
 if S.smoothing:GetBool() then
  smoothed = smoothed or ang
  smoothed = LerpAngle(math.Clamp((1 - S.smooth_amount:GetFloat()) * 100 * FrameTime(), 0, 1), smoothed, ang)
  ang = smoothed
 else smoothed = nil end
 ang = Angle(ang.p, ang.y, S.ang_r:GetFloat())
 local fov, znear = S.fov:GetFloat(), S.znear:GetFloat()
 local drawBody = S.draw_body:GetBool()
 local anchor, yaw
 if detached then
  local eyes = getAttachment(ply, "eyes")
  anchor = eyes and eyes.Pos or origin
  -- The offset and view use the same yaw after smoothing.
  yaw = Angle(0, ang.y, 0)
  pos = LocalToWorld(offset, Angle(), anchor, yaw)
 end
 -- Damp animation and attachment jitter; snap after large jumps such as teleports.
 if S.camera_smoothing:GetBool() then
  if smoothedPos and smoothedPos:DistToSqr(pos) < 262144 then
   smoothedPos = LerpVector(1 - math.exp(-FrameTime() * 20), smoothedPos, pos)
  else smoothedPos = pos end
  pos = smoothedPos
 else smoothedPos = nil end
 if detached and drawBody then pos = clearHeadFromView(ply, anchor, pos, ang, fov, znear, yaw:Forward()) end
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 if tr.Hit then pos = tr.HitPos end
 return {origin=pos, angles=ang, fov=fov, drawviewer=drawBody and not tr.Hit, znear=znear}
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

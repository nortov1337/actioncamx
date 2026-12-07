local S = ActionCamX.Settings
local drawHUD = GetConVar("cl_drawhud")
local smoothed
local deathAngles
local previousEntity, previousAttachment, previousDetached
local lastCameraTime, lastCameraYaw
local weaponHudReady
local hiddenViewModel
local headHidden, headBones
local armHidden, armBones
local hiddenHeadScale, visibleHeadScale = Vector(0.001, 0.001, 0.001), Vector(1, 1, 1)
-- NaN scale removes the vertices assigned to the bone instead of pinching
-- them into stretched triangles.
local hiddenArmScale = Vector(0/0, 0/0, 0/0)

local function restoreHead()
 if not headHidden then return end
 if IsValid(headHidden) then
  for _, bone in ipairs(headBones) do
   headHidden:ManipulateBoneScale(bone, visibleHeadScale)
  end
  headHidden:InvalidateBoneCache()
 end
 headHidden, headBones = nil, nil
end

local function hideHead(ply)
 if headHidden == ply then return end
 restoreHead()
 local bones, seen = {}, {}
 local set = ply:GetHitboxSet() or 0
 for hitbox = 0, (ply:GetHitBoxCount(set) or 0) - 1 do
  if ply:GetHitBoxHitGroup(hitbox, set) == HITGROUP_HEAD then
   local bone = ply:GetHitBoxBone(hitbox, set)
   if bone and bone >= 0 and not seen[bone] then
    seen[bone] = true
    bones[#bones + 1] = bone
   end
  end
 end
 local head = ply:LookupBone("ValveBiped.Bip01_Head1")
 if head and head >= 0 and not seen[head] then bones[#bones + 1] = head end
 if #bones == 0 then return end
 for _, bone in ipairs(bones) do ply:ManipulateBoneScale(bone, hiddenHeadScale) end
 ply:InvalidateBoneCache()
 headHidden, headBones = ply, bones
end

local function restoreArms()
 if not armHidden then return end
 if IsValid(armHidden) then
  for _, bone in ipairs(armBones) do
   armHidden:ManipulateBoneScale(bone, visibleHeadScale)
  end
  armHidden:InvalidateBoneCache()
 end
 armHidden, armBones = nil, nil
end

local function hideArms(ply)
 if armHidden == ply then return end
 restoreArms()
 local bones = {}
 for bone = 0, ply:GetBoneCount() - 1 do
  local name = ply:GetBoneName(bone):lower()
  if name:find("^valvebiped%.bip01_[lr]_upperarm$") or
     name:find("^valvebiped%.bip01_[lr]_forearm$") or
     name:find("^valvebiped%.bip01_[lr]_hand$") or
     name:find("^valvebiped%.bip01_[lr]_finger") then
   bones[#bones + 1] = bone
  end
 end
 if #bones == 0 then return end
 for _, bone in ipairs(bones) do ply:ManipulateBoneScale(bone, hiddenArmScale) end
 ply:InvalidateBoneCache()
 armHidden, armBones = ply, bones
end

local function resetCameraMotion()
 lastCameraTime, lastCameraYaw = nil, nil
 ActionCamX.CameraYawRate = 0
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

local function getDepthRange(entity, pos, forward)
 if not IsValid(entity) then return end
 local mins, maxs = entity:GetRenderBounds()
 if not mins or not maxs then return end
 local origin, angles = entity:GetPos(), entity:GetAngles()
 local scale = entity:GetModelScale()
 scale = scale > 0 and scale or 1
 local near, far = math.huge, -math.huge
 for _, x in ipairs({mins.x, maxs.x}) do
  for _, y in ipairs({mins.y, maxs.y}) do
   for _, z in ipairs({mins.z, maxs.z}) do
    local corner = LocalToWorld(Vector(x, y, z) * scale, Angle(), origin, angles)
    local depth = (corner - pos):Dot(forward)
    near = math.min(near, depth)
    far = math.max(far, depth)
   end
  end
 end
 return near, far
end

local function getWeaponDepthRange(ply, pos, forward, worldModel)
 local near, far
 local function add(entity)
  local entityNear, entityFar = getDepthRange(entity, pos, forward)
  if not entityNear then return end
  near = near and math.min(near, entityNear) or entityNear
  far = far and math.max(far, entityFar) or entityFar
 end
 add(ply:GetViewModel())
 if worldModel then add(ply:GetActiveWeapon()) end
 return near, far
end

local function headInView(ply, eyes, pos, ang, fov, znear)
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
 -- Source expresses the configured horizontal FOV at a 4:3 aspect ratio.
 local vertical = math.tan(math.rad(fov * 0.5)) * 0.75
 local horizontal = vertical * ScrW() / math.max(ScrH(), 1)
 local planes = {forward, forward * vertical + up, forward * vertical - up,
  forward * horizontal + right, forward * horizontal - right}
 for i, plane in ipairs(planes) do
  plane:Normalize()
  local depth = pos:Dot(plane) + (i == 1 and znear or 0)
  local furthest = -math.huge
  for _, point in ipairs(points) do
   furthest = math.max(furthest, point:Dot(plane))
  end
  -- A box behind any frustum plane cannot reach the image.
  if furthest - depth + scale <= 0 then return false end
 end
 return true
end

function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil return false end
 local weapon = ply:GetActiveWeapon()
 -- Let the engine initialize the weapon's HUD and crosshair in a normal frame.
 if not weaponHudReady and IsValid(weapon) and ply:Alive() and GetViewEntity() == ply and drawHUD:GetBool() then
  return false
 end
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil return false end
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
 restoreHead()
 if not ActionCamX.Active() then resetCameraMotion() return end
 local rag = ply:GetRagdollEntity()
 if ply:Alive() then
  local viewEntity = GetViewEntity()
  if viewEntity ~= ply and viewEntity ~= rag then smoothed = nil resetCameraMotion() return end
 else
  local observer = ply:GetObserverTarget()
  if IsValid(observer) and observer ~= ply and observer ~= rag then
   -- Spectating another entity: leave its camera alone.
   smoothed = nil resetCameraMotion() return
  end
 end
 local entity = IsValid(rag) and rag or ply
 local name = S.attachment:GetString()
 local detached = S.detached_camera:GetBool() and entity == ply and ply:Alive() and name == "forward"
 local att = not detached and getAttachment(entity, name)
 if not detached and not att then smoothed = nil resetCameraMotion() return end
 if entity ~= previousEntity or name ~= previousAttachment or detached ~= previousDetached then smoothed = nil end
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
 local lensScale = ActionCamX.Lens.GetFovScale(ActionCamX.GetInterface().id)
 if lensScale > 1 then fov = ActionCamX.Lens.WidenFov(fov, lensScale) end
 -- Yaw speed drives the GoPro rolling-shutter skew in postprocess.lua.
 local now = RealTime()
 if lastCameraTime then
  local dt = math.Clamp(now - lastCameraTime, 0.001, 0.1)
  local rate = math.Clamp(math.AngleDifference(ang.y, lastCameraYaw) / dt, -720, 720)
  ActionCamX.CameraYawRate = Lerp(math.Clamp(dt * 15, 0, 1), ActionCamX.CameraYawRate or 0, rate)
 end
 lastCameraTime, lastCameraYaw = now, ang.y
 ActionCamX.CameraFov = fov
 local drawBody = S.draw_body:GetBool()
 if detached then
  local eyes = getAttachment(ply, "eyes")
  local anchor = eyes and eyes.Pos or origin
  -- The offset and view use the same yaw after smoothing.
  local yaw = Angle(0, ang.y, 0)
  pos = LocalToWorld(offset, Angle(), anchor, yaw)
  if drawBody and headInView(ply, anchor, pos, ang, fov, znear) then hideHead(ply) end
 end
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 if tr.Hit then pos = tr.HitPos end
 -- The camera can move into the weapon. Pull the near plane in front of the
 -- nearest weapon geometry so the viewmodel and held world model are not cut.
 if entity == ply and S.show_weapons:GetBool() then
  local weaponNear, weaponFar = getWeaponDepthRange(ply, pos, ang:Forward(), drawBody and not tr.Hit)
  if weaponNear and weaponFar > 0 and weaponNear < znear then
   znear = math.min(znear, math.max(0.1, weaponNear - 0.1))
  end
 end
 return {origin=pos, angles=ang, fov=fov, drawviewer=drawBody and not tr.Hit, znear=znear}
end)

-- CalcView restores the head at the start of every frame, so this only guards
-- against another hook returning a view before the camera hook runs.
hook.Add("Think", "ActionCamX.RestoreHead", function()
 if not ActionCamX.Active() then
  if headHidden then restoreHead() end
  if armHidden then restoreArms() end
 end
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

hook.Add("PreRender", "ActionCamX.HideCameraHands", function()
 local ply = LocalPlayer()
 if not IsValid(ply) then return end
 if getHiddenCameraWeapon() then
  if S.draw_body:GetBool() then hideArms(ply) else restoreArms() end
  ply:DrawViewModel(false)
  hiddenViewModel = ply
 else
  restoreArms()
  if IsValid(hiddenViewModel) then
   hiddenViewModel:DrawViewModel(true)
   hiddenViewModel = nil
  end
 end
end)

hook.Add("PreDrawViewModel", "ActionCamX.HideCameraViewModel", function(_, ply, weapon)
 if ply == LocalPlayer() and IsValid(weapon) and weapon == getHiddenCameraWeapon() then return true end
end)

hook.Add("PreDrawPlayerHands", "ActionCamX.HideCameraHands", function()
 if getHiddenCameraWeapon() then return true end
end)

hook.Add("CreateMove", "ActionCamX.CameraToolInput", function(cmd)
 -- Camera uses secondary attack for zoom and roll instead of mouse look.
 if cmd:KeyDown(IN_ATTACK2) and getHiddenCameraWeapon() then cmd:RemoveKey(IN_ATTACK2) end
end)

hook.Add("CreateMove", "ActionCamX.DeathViewLock", function(cmd)
 local ply = LocalPlayer()
 if not IsValid(ply) then deathAngles = nil return end
 local rag = ply:GetRagdollEntity()
 local observer = ply:GetObserverTarget()
 if ply:Alive() or not ActionCamX.Active() or
    (IsValid(observer) and observer ~= ply and observer ~= rag) then
  deathAngles = nil
  return
 end
 -- The head follows the ragdoll's physics, but the player cannot turn the view.
 deathAngles = deathAngles or cmd:GetViewAngles()
 cmd:SetViewAngles(deathAngles)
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

local S = ActionCamX.Settings
local smoothed, previousView
local collisionFraction, damage = nil, 0
local lastHealth
local bodyView
-- Remove the old recoil hook when this file is hot-reloaded.
hook.Remove("EntityFireBullets", "ActionCamX.Recoil")
hook.Add("Think", "ActionCamX.CameraEvents", function()
 local ply = LocalPlayer()
 if not IsValid(ply) then lastHealth = nil return end
 local health = ply:Health()
 if lastHealth and health < lastHealth and health > 0 and S.damage_kick:GetBool() and ActionCamX.Active() then
  damage = math.min(damage + math.max((lastHealth - health) * 0.1, 0.8), 5)
 end
 lastHealth = health
end)
-- Remove the previous hook when this file is hot-reloaded.
hook.Remove("Think", "ActionCamX.Damage")
function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil previousView = nil collisionFraction = nil damage = 0 return false end
 local weapon = ply:GetActiveWeapon()
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil previousView = nil collisionFraction = nil damage = 0 return false end
 return true
end
hook.Add("CalcView", "ActionCamX.Camera", function(ply, origin, angles, fov)
 bodyView = nil
 if not ActionCamX.Active() then return end
 local rag = ply:GetRagdollEntity()
 if GetViewEntity() ~= ply and GetViewEntity() ~= rag then return end
 local entity = IsValid(rag) and rag or ply
 local id = entity:LookupAttachment(S.attachment:GetString())
 local att = id and id > 0 and entity:GetAttachment(id)
 if not att then smoothed = nil previousView = nil collisionFraction = nil return end
 local pos, ang = LocalToWorld(Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat()), Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), S.ang_r:GetFloat()), att.Pos, att.Ang)
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 -- Keep the smoothed collision distance relative to the current view origin.
 -- A world-space position lags behind the player during movement and turns.
 if S.wall_smooth:GetBool() then
  local targetFraction = tr.Hit and tr.Fraction or 1
  if not collisionFraction or targetFraction < collisionFraction then
   collisionFraction = targetFraction
  else
   collisionFraction = Lerp(math.Clamp(FrameTime() * 10, 0, 1), collisionFraction, targetFraction)
  end
  pos = LerpVector(collisionFraction, origin, pos)
 else
  collisionFraction = nil
  if tr.Hit then pos = tr.HitPos end
 end
 if S.smoothing:GetBool() then
  if smoothed and previousView then
   smoothed = Angle(smoothed.p + math.AngleDifference(angles.p, previousView.p),
    smoothed.y + math.AngleDifference(angles.y, previousView.y), smoothed.r)
  else
   smoothed = ang
  end
  smoothed = LerpAngle(math.Clamp((1 - S.smooth_amount:GetFloat()) * 100 * FrameTime(), 0, 1), smoothed, ang)
  ang = smoothed
  previousView = Angle(angles.p, angles.y, angles.r)
 else smoothed = nil previousView = nil end
 local dt = math.min(FrameTime(), 0.1)
 damage = Lerp(math.Clamp(dt * 5, 0, 1), damage, 0)
 local pitch, roll = 0, 0
 if S.damage_kick:GetBool() then pitch = pitch + damage roll = roll + damage * 0.4 else damage = 0 end
 if ply:Alive() and not IsValid(rag) then
  local speed = ply:GetVelocity():Length2D()
  if S.run_bob:GetBool() and ply:OnGround() and speed > 100 then
   local intensity = math.Clamp(speed / 300, 0, 1)
   pitch = pitch + math.sin(CurTime() * 12) * 1.0 * intensity
   roll = roll + math.cos(CurTime() * 6) * 1.3 * intensity
  elseif S.breathing:GetBool() and speed < 20 then
   pitch = pitch + math.sin(CurTime() * 1.4) * 0.45
   roll = roll + math.cos(CurTime() * 0.7) * 0.35
  end
 end
 ang = Angle(ang.p + pitch, ang.y, ang.r + roll)
 local drawBody = S.draw_body:GetBool() and not tr.Hit
 if drawBody and ply:Alive() and not IsValid(rag) and pos:DistToSqr(att.Pos) < 24 ^ 2
  and (not collisionFraction or collisionFraction >= 0.999) then
  bodyView = {frame = FrameNumber(), pos = pos, ang = ang}
 end
 return {origin=pos, angles=ang, fov=S.fov:GetFloat(), drawviewer=drawBody, znear=S.znear:GetFloat()}
end)

-- The weapon world model is bone-merged to the hands. Stabilize their
-- rendered pose in camera space while the corresponding motion effect is off.
local armWeights = {}
for _, side in ipairs({"L", "R"}) do
 armWeights["ValveBiped.Bip01_" .. side .. "_UpperArm"] = 0.2
 armWeights["ValveBiped.Bip01_" .. side .. "_Forearm"] = 0.6
 armWeights["ValveBiped.Bip01_" .. side .. "_Hand"] = 1
end

local pose, model, armBones, handBone
local adjustedPlayer, adjustedFrame
local function getArmBones(ply)
 local bones = {}
 for bone = 0, ply:GetBoneCount() - 1 do
  local parent = bone
  while parent >= 0 do
   local weight = armWeights[ply:GetBoneName(parent)]
   if weight then
    if ply:GetBoneName(bone) ~= "__INVALIDBONE__" then bones[bone] = weight end
    break
   end
   parent = ply:GetBoneParent(parent)
  end
 end
 return bones
end

hook.Add("PrePlayerDraw", "ActionCamX.StabilizeArms", function(ply)
 if ply ~= LocalPlayer() then return end
 local frame = FrameNumber()
 if adjustedFrame == frame then return end
 if not bodyView or bodyView.frame ~= frame or not ActionCamX.Active()
  or EyePos():DistToSqr(bodyView.pos) > 0.01 then return end

 local speed = ply:GetVelocity():Length2D()
 local idle = speed < 20 and not S.breathing:GetBool()
 local moving = speed > 100 and not S.run_bob:GetBool()
 local weapon = ply:GetActiveWeapon()
 if not ply:OnGround() or not (idle or moving) or not IsValid(weapon)
  or not weapon:IsEffectActive(EF_BONEMERGE) then
  pose = nil
  return
 end

 ply:SetupBones()
 if model ~= ply:GetModel() then
  model, pose = ply:GetModel(), nil
  armBones, handBone = getArmBones(ply), ply:LookupBone("ValveBiped.Bip01_R_Hand")
 end
 local hand = handBone and ply:GetBoneMatrix(handBone)
 if not hand then return end
 local pos, ang = WorldToLocal(hand:GetTranslation(), hand:GetAngles(), bodyView.pos, bodyView.ang)
 local aim = ply:EyeAngles()
 local sequence = ply:GetSequence()
 if not pose or frame - pose.frame > 1 or pose.weapon ~= weapon or pose.sequence ~= sequence
  or math.abs(math.AngleDifference(aim.p, pose.aim.p)) > 4
  or math.abs(math.AngleDifference(aim.y, pose.aim.y)) > 4
  or pos:DistToSqr(pose.pos) > 36 then
  pose = {pos = pos, ang = ang, aim = aim, weapon = weapon, sequence = sequence, frame = frame}
  return
 end
 pose.frame = frame

 local targetPos, targetAng = LocalToWorld(pose.pos, pose.ang, bodyView.pos, bodyView.ang)
 local target = Matrix()
 target:SetTranslation(targetPos)
 target:SetAngles(targetAng)
 local inverse = hand:GetInverse()
 if not inverse then return end
 local correction = target * inverse
 for bone, weight in pairs(armBones) do
  local original = ply:GetBoneMatrix(bone)
  if original then
   local stable = correction * original
   if weight < 1 then
    stable:SetTranslation(LerpVector(weight, original:GetTranslation(), stable:GetTranslation()))
    stable:SetAngles(LerpAngle(weight, original:GetAngles(), stable:GetAngles()))
   end
   ply:SetBoneMatrix(bone, stable)
  end
 end
 adjustedPlayer, adjustedFrame = ply, frame
end)

hook.Add("PostRender", "ActionCamX.StabilizeArms", function()
 if IsValid(adjustedPlayer) then adjustedPlayer:InvalidateBoneCache() end
 adjustedPlayer = nil
end)

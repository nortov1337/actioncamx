local S = ActionCamX.Settings
local smoothed, previousView
local collisionFraction, damage = nil, 0
local anchor, anchorEntity, anchorName
local lastHealth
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
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil previousView = nil collisionFraction = nil anchor = nil damage = 0 return false end
 local weapon = ply:GetActiveWeapon()
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil previousView = nil collisionFraction = nil anchor = nil damage = 0 return false end
 return true
end
hook.Add("CalcView", "ActionCamX.Camera", function(ply, origin, angles, fov)
 if not ActionCamX.Active() then return end
 local rag = ply:GetRagdollEntity()
 if GetViewEntity() ~= ply and GetViewEntity() ~= rag then return end
 local entity = IsValid(rag) and rag or ply
 local id = entity:LookupAttachment(S.attachment:GetString())
 local att = id and id > 0 and entity:GetAttachment(id)
 if not att then smoothed = nil previousView = nil collisionFraction = nil return end
 local basePos, baseAng = att.Pos, att.Ang
 if entity == ply and ply:Alive() then
  -- Capture the attachment's offset once in view space: model idle/run
  -- animations must not add motion behind the effect switches.
  local eye = ply:EyeAngles()
  local viewAng = Angle(eye.p, eye.y, 0)
  local name = S.attachment:GetString()
  if not anchor or anchorEntity ~= entity or anchorName ~= name then
   anchor = WorldToLocal(att.Pos, angle_zero, origin, viewAng)
   anchorEntity, anchorName = entity, name
  end
  basePos = LocalToWorld(anchor, angle_zero, origin, viewAng)
  baseAng = viewAng
 else
  anchor, anchorEntity, anchorName = nil, nil, nil
 end
 local pos, ang = LocalToWorld(Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat()), Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), S.ang_r:GetFloat()), basePos, baseAng)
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
 return {origin=pos, angles=ang, fov=S.fov:GetFloat(), drawviewer=S.draw_body:GetBool() and not tr.Hit, znear=S.znear:GetFloat()}
end)

local S = ActionCamX.Settings
local smoothed
local collisionPos, recoil, damage = nil, 0, 0
local lastHealth
hook.Add("EntityFireBullets", "ActionCamX.Recoil", function(entity)
 if entity == LocalPlayer() and ActionCamX.Active() and S.recoil:GetBool() then
  recoil = math.min(recoil + 1.2, 5)
 end
end)
hook.Add("Think", "ActionCamX.Damage", function()
 local ply = LocalPlayer()
 if not IsValid(ply) then lastHealth = nil return end
 local health = ply:Health()
 if lastHealth and health < lastHealth and health > 0 and ActionCamX.Active() and S.damage_kick:GetBool() then
  damage = math.min(damage + (lastHealth - health) * 0.06, 4)
 end
 lastHealth = health
end)
function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil collisionPos = nil recoil = 0 damage = 0 return false end
 local weapon = ply:GetActiveWeapon()
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil collisionPos = nil recoil = 0 damage = 0 return false end
 return true
end
hook.Add("CalcView", "ActionCamX.Camera", function(ply, origin, angles, fov)
 if not ActionCamX.Active() then return end
 local rag = ply:GetRagdollEntity()
 if GetViewEntity() ~= ply and GetViewEntity() ~= rag then return end
 local entity = IsValid(rag) and rag or ply
 local id = entity:LookupAttachment(S.attachment:GetString())
 local att = id and id > 0 and entity:GetAttachment(id)
 if not att then smoothed = nil return end
 local pos, ang = LocalToWorld(Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat()), Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), S.ang_r:GetFloat()), att.Pos, att.Ang)
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 if tr.Hit then pos = tr.HitPos end
 if S.wall_smooth:GetBool() then
  -- Never interpolate through a wall: smooth only the return to the desired position.
  if tr.Hit or not collisionPos then collisionPos = pos
  else collisionPos = LerpVector(math.Clamp(FrameTime() * 10, 0, 1), collisionPos, pos) end
  local safe = util.TraceHull({start=origin, endpos=collisionPos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
  pos = safe.Hit and safe.HitPos or collisionPos
 else collisionPos = nil end
 if S.smoothing:GetBool() then
  smoothed = smoothed or ang
  smoothed = LerpAngle(math.Clamp((1 - S.smooth_amount:GetFloat()) * 100 * FrameTime(), 0, 1), smoothed, ang)
  ang = smoothed
 else smoothed = nil end
 local dt = math.min(FrameTime(), 0.1)
 recoil = Lerp(math.Clamp(dt * 9, 0, 1), recoil, 0)
 damage = Lerp(math.Clamp(dt * 5, 0, 1), damage, 0)
 local pitch, roll = 0, 0
 if S.recoil:GetBool() then pitch = pitch - recoil end
 if S.damage_kick:GetBool() then pitch = pitch + damage roll = roll + damage * 0.4 end
 if ply:Alive() and not IsValid(rag) then
  local speed = ply:GetVelocity():Length2D()
  if S.run_bob:GetBool() and ply:OnGround() and speed > 100 then
   local intensity = math.Clamp(speed / 300, 0, 1)
   pitch = pitch + math.sin(CurTime() * 12) * 0.35 * intensity
   roll = roll + math.cos(CurTime() * 6) * 0.5 * intensity
  elseif S.breathing:GetBool() and speed < 20 then
   pitch = pitch + math.sin(CurTime() * 1.4) * 0.18
   roll = roll + math.cos(CurTime() * 0.7) * 0.12
  end
 end
 ang = Angle(ang.p + pitch, ang.y, ang.r + roll)
 return {origin=pos, angles=ang, fov=S.fov:GetFloat(), drawviewer=S.draw_body:GetBool() and not tr.Hit, znear=S.znear:GetFloat()}
end)

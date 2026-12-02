local S = ActionCamX.Settings
local smoothed
function ActionCamX.Active()
 local ply = LocalPlayer()
 if not S.enabled:GetBool() or not IsValid(ply) then smoothed = nil return false end
 local weapon = ply:GetActiveWeapon()
 if S.pause_tools:GetBool() and IsValid(weapon) and (weapon:GetClass() == "weapon_physgun" or weapon:GetClass() == "gmod_tool") then smoothed = nil return false end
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
 local pos, ang = LocalToWorld(Vector(S.pos_x:GetFloat(), S.pos_y:GetFloat(), S.pos_z:GetFloat()), Angle(S.ang_p:GetFloat(), S.ang_y:GetFloat(), S.ang_r:GetFloat() - 20), att.Pos, att.Ang)
 local tr = util.TraceHull({start=origin, endpos=pos, filter={ply, rag}, mins=Vector(-10,-10,-10), maxs=Vector(10,10,10)})
 if tr.Hit then pos = tr.HitPos end
 if S.smoothing:GetBool() then
  smoothed = smoothed or ang
  smoothed = LerpAngle(math.Clamp((1 - S.smooth_amount:GetFloat()) * 100 * FrameTime(), 0, 1), smoothed, ang)
  ang = smoothed
 else smoothed = nil end
 if S.fixed_roll:GetBool() then ang = Angle(ang.p, ang.y, S.ang_r:GetFloat()) end
 return {origin=pos, angles=ang, fov=S.fov:GetFloat(), drawviewer=S.draw_body:GetBool() and not tr.Hit, znear=S.znear:GetFloat()}
end)

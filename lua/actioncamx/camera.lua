hook.Remove("RenderScreenspaceEffects", "ActionCamX.Indicator")

local settings = ActionCamX.Settings
local phase = 0
local sway = 0
local bob = 0
local wasActive = false

local function canUseCamera(ply)
    if not settings.enabled:GetBool() or not IsValid(ply) or not ply:Alive() then return false end
    if ply:InVehicle() or ply:GetViewEntity() ~= ply then return false end
    if settings.tool_pause:GetBool() then
        local weapon = ply:GetActiveWeapon()
        if IsValid(weapon) then
            local class = weapon:GetClass()
            if class == "weapon_physgun" or class == "gmod_tool" then return false end
        end
    end
    return true
end

hook.Add("CalcView", "ActionCamX.Camera", function(ply, origin, angles, fov)
    if not canUseCamera(ply) then
        wasActive = false
        sway, bob = 0, 0
        return
    end

    local dt = math.min(FrameTime(), 0.05)
    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local moving = ply:OnGround() and math.Clamp(speed / 220, 0, 1) or 0
    if not wasActive then phase = 0 end
    wasActive = true
    phase = phase + dt * (5 + math.min(speed, 300) / 45)
    local blend = 1 - math.exp(-settings.smooth:GetFloat() * dt)
    bob = Lerp(blend, bob, moving)
    local lateral = math.Clamp(velocity:Dot(angles:Right()) / 250, -1, 1)
    sway = Lerp(blend, sway, lateral)

    local strength = settings.motion:GetFloat()
    local viewAngles = Angle(angles.p, angles.y, angles.r)
    viewAngles.r = viewAngles.r - sway * settings.roll:GetFloat() + math.sin(phase) * bob * settings.roll:GetFloat() * 0.35
    viewAngles.p = viewAngles.p + math.sin(phase * 2) * bob * strength * 0.3
    local viewOrigin = origin + angles:Right() * (math.sin(phase) * bob * strength * 0.35)
        + Vector(0, 0, math.sin(phase * 2) * bob * strength * 0.45)

    return { origin = viewOrigin, angles = viewAngles, fov = settings.fov:GetFloat(), drawviewer = false }
end)


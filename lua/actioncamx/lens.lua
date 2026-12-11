local S = ActionCamX.Settings
local lens = {}
ActionCamX.Lens = lens
local legacyMaximum = ActionCamX.Definitions.fisheye_amount[3]
local maximumDistortion = 1.5
local distortionKeys = {axon_body="axon_distortion", gopro="gopro_distortion"}

local frameMaterial = CreateMaterial("actioncamx_lens_frame", "UnlitGeneric", {
    ["$basetexture"] = render.GetScreenEffectTexture():GetName(),
    ["$ignorez"] = 1,
    ["$nocull"] = 1
})
local frameMesh, previous, boundTexture

function lens.GetDistortion(interfaceId)
    local key = distortionKeys[interfaceId]
    if key then return S[key]:GetFloat() end
    return S.fisheye:GetBool() and S.fisheye_amount:GetFloat() / legacyMaximum or 0
end

function lens.SetDistortion(interfaceId, value)
    local key = distortionKeys[interfaceId]
    if key then
        S[key]:SetFloat(value)
        return
    end

    -- Keep the original settings usable by console commands and saved presets.
    if value > 0 then S.fisheye_amount:SetFloat(value * legacyMaximum) end
    S.fisheye:SetFloat(value > 0 and 1 or 0)
end

function lens.ZoomKey(interfaceId)
    return interfaceId == "gopro" and "gopro_zoom" or "lens_zoom"
end

local function lensSettings(interfaceId)
    return lens.GetDistortion(interfaceId) * maximumDistortion, S[lens.ZoomKey(interfaceId)]:GetFloat()
end

-- The warp samples the middle of the frame closer to its centre, which silently
-- magnifies that area and costs sharpness. Widening the rendered view by the same
-- factor in tangent space keeps the centre at the camera's native pixel density,
-- so the lens bends and widens the edges without resampling the middle.
function lens.GetFovScale(interfaceId)
    return math.sqrt(1 + lens.GetDistortion(interfaceId) * maximumDistortion)
end

function lens.WidenFov(fov, scale)
    if scale <= 1 then return fov end
    local half = math.atan(math.tan(math.rad(fov) * 0.5) * scale)
    -- Source caps the field of view just below a full 180 degrees.
    return math.min(math.deg(half) * 2, 179)
end

local function buildMesh(x, w, h, uScale, vScale, distortion, zoom)
    -- Keep the grid density tied to the frame so strong bends still curve smooth.
    local cols = math.Clamp(math.ceil(w / 32), 32, 160)
    local rows = math.Clamp(math.ceil(h / 32), 24, 120)
    local halfW, halfH = w / 2, h / 2
    local centerX, centerY = x + halfW, halfH
    local cornerDistanceSquared = halfW * halfW + halfH * halfH
    local grid, triangles = {}, {}

    for row = 0, rows do
        for col = 0, cols do
            local dx = w * col / cols - halfW
            local dy = h * row / rows - halfH
            local radiusSquared = (dx * dx + dy * dy) / cornerDistanceSquared
            -- Inverse barrel projection. Normalizing to the corner keeps samples inside the image.
            local scale = 1 / (zoom * math.sqrt(1 + distortion * (1 - radiusSquared)))
            grid[#grid + 1] = {
                pos = Vector(centerX + dx, centerY + dy, 0),
                u = (centerX + dx * scale) * uScale,
                v = (centerY + dy * scale) * vScale
            }
        end
    end

    for row = 0, rows - 1 do
        for col = 1, cols do
            local top = row * (cols + 1) + col
            local bottom = top + cols + 1
            triangles[#triangles + 1] = grid[top]
            triangles[#triangles + 1] = grid[top + 1]
            triangles[#triangles + 1] = grid[bottom + 1]
            triangles[#triangles + 1] = grid[top]
            triangles[#triangles + 1] = grid[bottom + 1]
            triangles[#triangles + 1] = grid[bottom]
        end
    end

    if frameMesh then frameMesh:Destroy() end
    frameMesh = Mesh(frameMaterial)
    frameMesh:BuildFromTriangles(triangles)
end

function lens.Draw(interfaceId, x, w, h)
    local distortion, zoom = lensSettings(interfaceId)
    if distortion == 0 and zoom == 1 then return end

    render.UpdateScreenEffectTexture()
    local texture = render.GetScreenEffectTexture()
    local uScale, vScale = 1 / texture:Width(), 1 / texture:Height()
    if boundTexture ~= texture then
        frameMaterial:SetTexture("$basetexture", texture)
        boundTexture = texture
    end
    if not previous or previous.x ~= x or previous.w ~= w or previous.h ~= h
        or previous.uScale ~= uScale or previous.vScale ~= vScale
        or previous.distortion ~= distortion or previous.zoom ~= zoom then
        buildMesh(x, w, h, uScale, vScale, distortion, zoom)
        previous = {x=x, w=w, h=h, uScale=uScale, vScale=vScale, distortion=distortion, zoom=zoom}
    end

    render.SetMaterial(frameMaterial)
    frameMesh:Draw()
end

function lens.ProjectPoint(interfaceId, px, py, x, w, h)
    local distortion, zoom = lensSettings(interfaceId)
    if distortion == 0 and zoom == 1 then return px, py end
    local halfW, halfH = w / 2, h / 2
    local centerX, centerY = x + halfW, halfH
    local dx, dy = (px - centerX) * zoom, (py - centerY) * zoom
    local radiusSquared = (dx * dx + dy * dy) / (halfW * halfW + halfH * halfH)
    -- Undo the sampling transform to place the HUD aim point over the warped scene.
    local scale = math.sqrt((1 + distortion) / (1 + distortion * radiusSquared))
    local targetX, targetY = dx * scale, dy * scale
    if math.abs(targetX) > halfW or math.abs(targetY) > halfH then return end
    return centerX + targetX, centerY + targetY
end

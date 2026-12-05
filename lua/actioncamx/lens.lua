local S = ActionCamX.Settings
local lens = {}
ActionCamX.Lens = lens
local legacyMaximum = ActionCamX.Definitions.fisheye_amount[3]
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
 return lens.GetDistortion(interfaceId) * 1.5, S[lens.ZoomKey(interfaceId)]:GetFloat()
end

local function buildMesh(x, w, h, uScale, vScale, distortion, zoom)
 local cols, rows = 48, 32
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

function lens.Draw(interfaceId, x, w, h, captured)
 local distortion, zoom = lensSettings(interfaceId)
 if distortion == 0 and zoom == 1 then return end

 local texture, sourceScaleX, sourceScaleY
 if captured then
  texture = captured.texture
  sourceScaleX, sourceScaleY = captured.width / captured.screenW, captured.height / captured.screenH
 else
  render.UpdateScreenEffectTexture()
  texture = render.GetScreenEffectTexture()
  sourceScaleX, sourceScaleY = 1, 1
 end
 local uScale, vScale = sourceScaleX / texture:Width(), sourceScaleY / texture:Height()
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

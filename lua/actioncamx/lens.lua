local S = ActionCamX.Settings
local lens = {}
ActionCamX.Lens = lens

local frameMaterial = CreateMaterial("actioncamx_lens_frame", "UnlitGeneric", {
 ["$basetexture"] = render.GetScreenEffectTexture():GetName(),
 ["$ignorez"] = 1,
 ["$nocull"] = 1
})
local frameMesh, previous

local function lensSettings(interfaceId)
 if interfaceId == "gopro" then
  return S.gopro_distortion:GetFloat() * 1.5, S.gopro_zoom:GetFloat()
 end
 if S.fisheye:GetBool() then return S.fisheye_amount:GetFloat() * 7.5, 1 end
 return 0, 1
end

local function buildMesh(x, w, h, textureW, textureH, distortion, zoom)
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
    u = (centerX + dx * scale) / textureW,
    v = (centerY + dy * scale) / textureH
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
 local textureW, textureH = texture:Width(), texture:Height()
 if not previous or previous.x ~= x or previous.w ~= w or previous.h ~= h
    or previous.textureW ~= textureW or previous.textureH ~= textureH
    or previous.distortion ~= distortion or previous.zoom ~= zoom then
  buildMesh(x, w, h, textureW, textureH, distortion, zoom)
  previous = {x=x, w=w, h=h, textureW=textureW, textureH=textureH, distortion=distortion, zoom=zoom}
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

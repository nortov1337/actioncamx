local S = ActionCamX.Settings
local capture = {}
ActionCamX.LensCapture = capture

local targets = {}
local rendering, frame, attemptedFrame

local function powerOfTwo(size)
 local result = 1
 while result < size do result = result * 2 end
 return result
end

local function getTarget(width, height)
 local textureW, textureH = powerOfTwo(width), powerOfTwo(height)
 if textureW > render.MaxTextureWidth() or textureH > render.MaxTextureHeight() then return end
 local name = "actioncamx_lens_" .. textureW .. "x" .. textureH
 if not targets[name] then
  -- Clamp both texture axes and keep only the largest mip level.
  local texture = GetRenderTargetEx(name, textureW, textureH, RT_SIZE_LITERAL,
   MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_BGRA8888)
  if texture:IsError() or texture:Width() < width or texture:Height() < height then return end
  targets[name] = {texture=texture}
 end
 return targets[name]
end

function capture.IsRendering()
 return rendering
end

function capture.GetFrame(width, height)
 if frame and frame.number == FrameNumber() and frame.screenW == width and frame.screenH == height then
  return frame
 end
end

hook.Add("RenderScene", "ActionCamX.LensCapture", function(origin, angles, fov)
 if rendering or render.GetRenderTarget() or not ActionCamX.Active() then return end
 if not S.lens_enhance:GetBool() or ActionCamX.Lens.GetDistortion(ActionCamX.GetInterface().id) <= 0 then return end
 local number = FrameNumber()
 if attemptedFrame == number then return end
 attemptedFrame = number

 local screenW, screenH = ScrW(), ScrH()
 if screenW < 1 or screenH < 1 then return end
 -- Limit render-target memory and preserve the aspect ratio when capping the scale.
 local scale = math.min(S.lens_render_scale:GetFloat(), 4096 / screenW, 4096 / screenH)
 if scale <= 1 then return end
 local width, height = math.floor(screenW * scale), math.floor(screenH * scale)
 if width <= screenW or height <= screenH then return end
 local target = getTarget(width, height)
 if not target or target.failed then return end

 local setup = render.GetViewSetup()
 local drawViewer = LocalPlayer():ShouldDrawLocalPlayer()
 local view = {
  origin=origin, angles=angles, fov=setup.fov or fov,
  znear=setup.znear, zfar=setup.zfar, aspect=setup.aspect or screenW / screenH,
  x=0, y=0, w=width, h=height, drawviewer=drawViewer,
  drawviewmodel=not drawViewer and not IsValid(ActionCamX.HiddenCameraWeapon),
  drawhud=false, dopostprocess=false
 }

 rendering = true
 render.PushRenderTarget(target.texture, 0, 0, width, height)
 render.Clear(0, 0, 0, 255, true, true)
 local ok, err = pcall(render.RenderView, view)
 render.PopRenderTarget()
 rendering = false
 if not ok then
  target.failed = true
  ErrorNoHalt("[ACX] Lens capture failed: " .. tostring(err) .. "\n")
  return
 end
 frame = {texture=target.texture, width=width, height=height, screenW=screenW, screenH=screenH, number=number}
end)

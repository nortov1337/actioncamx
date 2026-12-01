local S = ActionCamX.Settings
local lens = Material("overlay/barrellens")
local sights = {Material("action_cam_crosshairs/crosshair1.png"), Material("action_cam_crosshairs/crosshair2.png")}
local targets = {}
local blur = Material("pp/blurscreen")
local gradientLeft = Material("gui/gradient")
local screenTexture = CreateMaterial("actioncamx_frame_copy", "UnlitGeneric", {["$basetexture"]="_rt_FullFrameFB",["$vertexcolor"]=1,["$vertexalpha"]=1,["$ignorez"]=1})
local function qualityTarget(w,h,kind)
 local scale=math.Clamp(math.floor(S.quality_scale:GetFloat()*10+0.5)/10,0.2,1)
 w,h=math.max(1,math.floor(w*scale)),math.max(1,math.floor(h*scale))
 local key=kind.."_"..w.."x"..h
 if not targets[key] then
  local rt=GetRenderTarget("actioncamx_"..key,w,h)
  targets[key]={rt=rt,mat=CreateMaterial("actioncamx_mat_"..key,"UnlitGeneric",{["$basetexture"]=rt:GetName(),["$vertexcolor"]=1,["$vertexalpha"]=1,["$ignorez"]=1}),w=w,h=h}
 end
 return targets[key]
end
local function bounds()
 local w = S.ratio:GetBool() and ScrW() or math.min(ScrW(), ScrH() * 4 / 3)
 return (ScrW()-w)/2, w
end
local function aim(x,y,scale)
 local size = 40 * scale
 surface.SetDrawColor(S.aim_r:GetInt(), S.aim_g:GetInt(), S.aim_b:GetInt(), S.aim_alpha:GetInt())
 local style = S.aim_style:GetInt()
 if style == 1 then draw.NoTexture() local poly = {} for i=0,32 do local a=math.pi*2*i/32 poly[#poly+1]={x=x+math.cos(a)*size/2,y=y+math.sin(a)*size/2} end surface.DrawPoly(poly)
 else surface.SetMaterial(sights[math.Clamp(style-1,1,2)]) surface.DrawTexturedRect(x-size/2,y-size/2,size,size) end
end
local function traceAim()
 local ply = LocalPlayer() local start = ply:GetShootPos()
 return util.TraceLine({start=start,endpos=start+ply:GetAimVector()*1000,filter=ply})
end
hook.Add("PostDrawTranslucentRenderables", "ActionCamX.Aim", function(depth, sky)
 if depth or sky or not ActionCamX.Active() or not S.aim:GetBool() or S.aim_2d:GetBool() then return end
 local tr=traceAim() if not tr.Hit then return end
 cam.Start3D2D(tr.HitPos+tr.HitNormal*0.1, tr.HitNormal:Angle()+Angle(90,0,0), 0.1) aim(0,0,1) cam.End3D2D()
end)
local function eyeEffects(x,w,h)
 if ActionCamX.GetInterface().id ~= "eyes" then return end
 if S.eye_blur:GetBool() and S.eye_blur_strength:GetFloat()>0 then
  -- Blur only outside an elliptical central field; the centre stays sharp.
  render.ClearStencil() render.SetStencilEnable(true)
  render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
  render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
  render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
  local poly={} local radius=S.eye_clear_area:GetFloat()
  for i=0,64 do local a=math.pi*2*i/64 poly[#poly+1]={x=x+w/2+math.cos(a)*w*radius/2,y=h/2+math.sin(a)*h*radius/2} end
  render.OverrideColorWriteEnable(true,false)
  draw.NoTexture() surface.SetDrawColor(255,255,255,255) surface.DrawPoly(poly)
  render.OverrideColorWriteEnable(false)
  render.SetStencilCompareFunction(STENCIL_NOTEQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
  surface.SetMaterial(blur) surface.SetDrawColor(255,255,255,255)
  blur:SetFloat("$blur",S.eye_blur_strength:GetFloat()) blur:Recompute() render.UpdateScreenEffectTexture()
  surface.DrawTexturedRect(0,0,ScrW(),ScrH())
  render.SetStencilEnable(false)
 end
 local opacity=math.floor(S.vignette:GetFloat()*255)
 if opacity>0 then
  surface.SetDrawColor(0,0,0,opacity)
  surface.SetMaterial(gradientLeft) surface.DrawTexturedRect(x,0,w*0.25,h)
  surface.DrawTexturedRectRotated(x+w-w*0.125,h/2,w*0.25,h,180)
 end
end
local function effects(x,w)
 if S.fisheye:GetBool() then render.UpdateScreenEffectTexture() lens:SetFloat("$refractamount",-S.fisheye_amount:GetFloat()) lens:SetInt("$ignorez",1) render.SetMaterial(lens) render.DrawScreenQuadEx(x,0,w,ScrH()) end
 if S.sharpness:GetBool() then DrawSharpen(S.sharpen_strength:GetFloat(),S.sharpen_distance:GetFloat()) end
 if S.death_noise:GetBool() and not LocalPlayer():Alive() then DrawMaterialOverlay("effects/tvscreen_noise002a",0) end
 if S.brightness:GetFloat() ~= 0 or S.contrast:GetFloat() ~= 1 or S.saturation:GetFloat() ~= 1 then
  DrawColorModify({["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,["$pp_colour_brightness"]=S.brightness:GetFloat(),["$pp_colour_contrast"]=S.contrast:GetFloat(),["$pp_colour_colour"]=S.saturation:GetFloat(),["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
 end
 eyeEffects(x,w,ScrH())
end
hook.Add("RenderScene", "ActionCamX.LowQuality", function(origin, angles, fov)
 if not ActionCamX.Active() or not S.low_quality:GetBool() or S.monolithic:GetBool() then return end
 local view = hook.Run("CalcView", LocalPlayer(), origin, angles, fov)
 if not view then return end
 local _,w=bounds() local target=qualityTarget(w,ScrH(),"scene")
 render.PushRenderTarget(target.rt) render.RenderView({origin=view.origin,angles=view.angles,fov=view.fov,znear=view.znear,drawviewer=view.drawviewer,x=0,y=0,w=target.w,h=target.h,drawmonitors=true}) render.PopRenderTarget()
end)
hook.Add("RenderScreenspaceEffects", "ActionCamX.Effects", function()
 if not ActionCamX.Active() or S.monolithic:GetBool() then return end
 local x,w = bounds()
 if S.low_quality:GetBool() then local target=qualityTarget(w,ScrH(),"scene") render.SetMaterial(target.mat) render.DrawScreenQuadEx(x,0,w,ScrH()) end
 cam.Start2D() effects(x,w) cam.End2D()
end)
-- PostRender follows HUDPaint: the captured framebuffer includes the game HUD and overlay.
hook.Add("PostRender", "ActionCamX.Monolithic", function()
 if not ActionCamX.Active() or not S.monolithic:GetBool() then return end
 local x,w=bounds()
 if S.low_quality:GetBool() then
  local target=qualityTarget(ScrW(),ScrH(),"frame")
  render.UpdateScreenEffectTexture()
  render.PushRenderTarget(target.rt) cam.Start2D()
  surface.SetDrawColor(255,255,255,255) surface.SetMaterial(screenTexture) surface.DrawTexturedRect(0,0,target.w,target.h)
  cam.End2D() render.PopRenderTarget()
  render.SetMaterial(target.mat) render.DrawScreenQuad()
 end
 cam.Start2D() effects(x,w) cam.End2D()
end)
hook.Add("HUDPaint", "ActionCamX.Display", function()
 if not ActionCamX.Active() then return end
 local x,w=bounds()
 if x > 0 then surface.SetDrawColor(0,0,0,255) surface.DrawRect(0,0,x,ScrH()) surface.DrawRect(x+w,0,x,ScrH()) end
 if S.overlay:GetBool() then
  ActionCamX.GetInterface().draw(x,w,ScrH())
 end
 if S.aim:GetBool() and S.aim_2d:GetBool() then local pos=traceAim().HitPos:ToScreen() if pos.visible then aim(pos.x,pos.y,S.aim_scale:GetFloat()) end end
end)
hook.Add("HUDShouldDraw", "ActionCamX.HUD", function(name)
 if not ActionCamX.Active() or S.hud:GetBool() then return end
 if name ~= "CHudGMod" and name ~= "CHudWeaponSelection" and name ~= "CHudChat" then return false end
end)
list.Set("PostProcess", "Action Cam X", {icon="gui/postprocess/colour.png",convar="actioncamx",category="#shaders_pp",cpanel=function(panel) panel:Button(ActionCamX.T("open"),"actioncamx_menu") end})

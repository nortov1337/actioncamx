local S = ActionCamX.Settings
local lens = Material("overlay/barrellens")
local sights = {Material("action_cam_crosshairs/crosshair1.png"), Material("action_cam_crosshairs/crosshair2.png")}
local rt = GetRenderTarget("actioncamx_lowquality", 1280, 1024)
local rtmat = CreateMaterial("actioncamx_lowquality_mat", "UnlitGeneric", { ["$basetexture"] = rt:GetName() })
surface.CreateFont("ACX.Overlay", {font="Arial", size=32, weight=800, extended=true})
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
hook.Add("RenderScene", "ActionCamX.LowQuality", function(origin, angles, fov)
 if not ActionCamX.Active() or not S.low_quality:GetBool() then return end
 local view = hook.Run("CalcView", LocalPlayer(), origin, angles, fov)
 if not view then return end
 render.PushRenderTarget(rt) render.RenderView({origin=view.origin,angles=view.angles,fov=view.fov,znear=view.znear,drawviewer=view.drawviewer,x=0,y=0,w=1280,h=1024,drawmonitors=true}) render.PopRenderTarget()
end)
hook.Add("RenderScreenspaceEffects", "ActionCamX.Effects", function()
 if not ActionCamX.Active() then return end
 local x,w = bounds()
 if S.low_quality:GetBool() then render.SetMaterial(rtmat) render.DrawScreenQuadEx(x,0,w,ScrH()) end
 if S.aim:GetBool() and S.aim_2d:GetBool() then local pos=traceAim().HitPos:ToScreen() if pos.visible then aim(pos.x,pos.y,S.aim_scale:GetFloat()) end end
 if S.fisheye:GetBool() then render.UpdateScreenEffectTexture() lens:SetFloat("$refractamount",-0.065) lens:SetInt("$ignorez",1) render.SetMaterial(lens) render.DrawScreenQuadEx(x,0,w,ScrH()) end
 if S.sharpness:GetBool() then DrawSharpen(0.5,3) if not LocalPlayer():Alive() then DrawMaterialOverlay("effects/tvscreen_noise002a",0) end end
end)
hook.Add("HUDPaint", "ActionCamX.Display", function()
 if not ActionCamX.Active() then return end
 local x,w=bounds()
 if x > 0 then surface.SetDrawColor(0,0,0,255) surface.DrawRect(0,0,x,ScrH()) surface.DrawRect(x+w,0,x,ScrH()) end
 if S.overlay:GetBool() then
  local ply=LocalPlayer() local hp=math.Clamp(ply:Health()/math.max(ply:GetMaxHealth(),1),0,1)
  draw.SimpleText(os.date("%x %X"),"ACX.Overlay",x+15,15,color_white)
  draw.SimpleText("▰ "..math.floor(hp*100).."%", "ACX.Overlay",x+w-15,15,hp <= 0.25 and Color(255,35,35) or color_white,TEXT_ALIGN_RIGHT)
  if ActionCamX.Recording then draw.SimpleText("● REC", "ACX.Overlay",x+w-15,52,Color(255,35,35),TEXT_ALIGN_RIGHT) end
 end
 surface.SetDrawColor(92,255,123,255) surface.DrawRect(24,24,32,18)
end)
hook.Add("HUDShouldDraw", "ActionCamX.HUD", function(name)
 if not ActionCamX.Active() or S.hud:GetBool() then return end
 if name ~= "CHudGMod" and name ~= "CHudWeaponSelection" and name ~= "CHudChat" then return false end
end)
list.Set("PostProcess", "Action Cam X", {icon="gui/postprocess/colour.png",convar="actioncamx",category="#shaders_pp",cpanel=function(panel) panel:Button(ActionCamX.T("open"),"actioncamx_menu") end})

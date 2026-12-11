local S = ActionCamX.Settings
local sights = {Material("action_cam_crosshairs/crosshair1.png"), Material("action_cam_crosshairs/crosshair2.png")}
local blur = Material("pp/blurscreen")
local gradientLeft = Material("gui/gradient")
local grainSource = Material("effects/filmscan256", "smooth")
local grain = CreateMaterial("actioncamx_grain", "UnlitGeneric", {
    ["$basetexture"] = "effects/filmscan256", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
    ["$additive"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1
})
local grainTexture = grainSource and grainSource:GetTexture("$basetexture")
if grainTexture then grain:SetTexture("$basetexture", grainTexture) end
-- Never paint the purple-and-black error texture if the shader failed to load.
local grainError = grain:IsError() or not grainTexture or grainTexture:IsErrorTexture()
local screenTexture = render.GetScreenEffectTexture()
local chromaMaterial = CreateMaterial("actioncamx_chroma", "UnlitGeneric", {
    ["$basetexture"] = screenTexture:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
    ["$additive"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1
})
local shearMaterial = CreateMaterial("actioncamx_shear", "UnlitGeneric", {
    ["$basetexture"] = screenTexture:GetName(), ["$ignorez"] = 1, ["$nocull"] = 1
})
-- The framebuffer keeps a zero alpha over the viewmodel, and Source's additive
-- blend multiplies by the source alpha. Adding black at full alpha rewrites the
-- alpha channel without touching the colours, so the additive channel passes
-- keep the weapon instead of painting it black.
local alphaFill = CreateMaterial("actioncamx_alpha", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
    ["$additive"] = 1, ["$ignorez"] = 1, ["$nocull"] = 1
})
local boundTextures = {}
local function bindScreen(material, key)
    local texture = render.GetScreenEffectTexture()
    if boundTextures[key] ~= texture then
        material:SetTexture("$basetexture", texture)
        boundTextures[key] = texture
    end
    return texture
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
-- Mirrors the game's crosshair preview so the replacement matches the player's settings.
local crosshairDot = Material("gui/crosshair.png")
local crosshairAdditive = Material("vgui/white_additive")
local function crosshairColor()
    return Color(GetConVarNumber("cl_crosshaircolor_r"),GetConVarNumber("cl_crosshaircolor_g"),GetConVarNumber("cl_crosshaircolor_b"),GetConVarNumber("cl_crosshairalpha"))
end
local function crosshairRect(color,x0,y0,x1,y1,additive)
    if GetConVarNumber("cl_crosshair_drawoutline") ~= 0 then
        local thickness=GetConVarNumber("cl_crosshair_outlinethickness")
        surface.SetDrawColor(0,0,0,color.a)
        surface.DrawRect(x0-thickness,y0-thickness,(x1+thickness)-x0+thickness,(y1+thickness)-y0+thickness)
    end
    surface.SetDrawColor(color.r,color.g,color.b,color.a)
    if additive then surface.DrawTexturedRect(x0,y0,x1-x0,y1-y0) else surface.DrawRect(x0,y0,x1-x0,y1-y0) end
end
local function standardCrosshair(x,y)
    local style=GetConVarNumber("cl_crosshairstyle")
    if style == 1 then
        local color=crosshairColor()
        surface.SetDrawColor(color.r,color.g,color.b,color.a)
        surface.SetMaterial(crosshairDot)
        surface.DrawTexturedRect(x-32,y-32,64,64)
    elseif style == 0 then
        surface.SetFont("Crosshairs")
        surface.SetTextColor(255,208,64,255)
        local width,height=surface.GetTextSize("Q")
        surface.SetTextPos(x-width/2,y-height/2)
        surface.DrawText("Q")
    else
        local color=crosshairColor()
        local additive=GetConVarNumber("cl_crosshairusealpha") == 0
        if additive then surface.SetMaterial(crosshairAdditive) color.a=200 end
        local barSize=math.Round(ScreenScaleH(GetConVarNumber("cl_crosshairsize")))
        local barThickness=math.max(1,math.Round(ScreenScaleH(GetConVarNumber("cl_crosshairthickness"))))
        local innerDistance=GetConVarNumber("cl_crosshairgap")
        local innerLeft=x-innerDistance-barThickness/2
        local innerRight=innerLeft+2*innerDistance+barThickness
        local y0=y-barThickness/2
        local y1=y0+barThickness
        crosshairRect(color,innerLeft-barSize,y0,innerLeft,y1,additive)
        crosshairRect(color,innerRight,y0,innerRight+barSize,y1,additive)
        local innerTop=y-innerDistance-barThickness/2
        local innerBottom=innerTop+2*innerDistance+barThickness
        local x0=x-barThickness/2
        local x1=x0+barThickness
        if GetConVarNumber("cl_crosshair_t") == 0 then crosshairRect(color,x0,innerTop-barSize,x1,innerTop,additive) end
        crosshairRect(color,x0,innerBottom,x1,innerBottom+barSize,additive)
        if GetConVarNumber("cl_crosshairdot") ~= 0 then
            x0=x-barThickness/2
            x1=x0+barThickness
            y0=y-barThickness/2
            y1=y0+barThickness
            crosshairRect(color,x0,y0,x1,y1,additive)
        end
    end
end
hook.Add("PostDrawTranslucentRenderables", "ActionCamX.Aim", function(depth, sky)
    if depth or sky or not ActionCamX.Active() or not S.aim:GetBool() or S.aim_2d:GetBool() then return end
    local tr=traceAim() if not tr.Hit then return end
    cam.Start3D2D(tr.HitPos+tr.HitNormal*0.1, tr.HitNormal:Angle()+Angle(90,0,0), 0.1) aim(0,0,1) cam.End3D2D()
end)
-- GoPro lenses fringe hardest at the corners. The frame is rebuilt from three
-- colour channels sampled at slightly different magnifications, then the lens
-- mesh warps the result so the fringes follow the barrel bend.
local function chromaticAberration(x,w,h,strength)
    -- The additive passes below read the frame's alpha; see alphaFill.
    surface.SetMaterial(alphaFill)
    surface.SetDrawColor(0,0,0,255)
    surface.DrawTexturedRect(x,0,w,h)
    render.UpdateScreenEffectTexture()
    local texture = bindScreen(chromaMaterial,"chroma")
    local texW, texH = texture:Width(), texture:Height()
    local centerX, centerY = x+w/2, h/2
    local centerU, centerV = centerX/texW, centerY/texH
    local halfW, halfH = w/2, h/2
    local amount = 0.003*strength
    draw.NoTexture() surface.SetDrawColor(0,0,0,255) surface.DrawRect(x,0,w,h)
    surface.SetMaterial(chromaMaterial)
    local function channel(r,g,b,scale)
        local width, height = w*scale, h*scale
        local u, v = halfW/scale/texW, halfH/scale/texH
        surface.SetDrawColor(r,g,b,255)
        surface.DrawTexturedRectUV(centerX-width/2,centerY-height/2,width,height,
            centerU-u,centerV-v,centerU+u,centerV+v)
    end
    channel(255,0,0,1+amount)
    channel(0,255,0,1)
    channel(0,0,255,1-amount)
end
-- A rolling shutter exposes the frame row by row, so turning the camera leans
-- vertical lines. Drawing the frame in thin strips reproduces that skew.
local function rollingShutter(x,w,h,strength)
    local rate = ActionCamX.CameraYawRate or 0
    if strength <= 0 or math.abs(rate) < 1 then return end
    local fov = math.max(ActionCamX.CameraFov or S.fov:GetFloat(), 1)
    local shear = math.Clamp(-rate/60/fov*w*strength, -w*0.05, w*0.05)
    if math.abs(shear) < 0.5 then return end
    render.UpdateScreenEffectTexture()
    local texture = bindScreen(shearMaterial,"shear")
    local texW, texH = texture:Width(), texture:Height()
    local baseU = x/texW
    surface.SetMaterial(shearMaterial)
    surface.SetDrawColor(255,255,255,255)
    local strips = math.Clamp(math.ceil(h/32),12,48)
    for i=0,strips-1 do
        local v0, v1 = i/strips, (i+1)/strips
        local offset = ((v0+v1)*0.5-0.5)*shear
        local u = baseU-offset/texW
        surface.DrawTexturedRectUV(x,v0*h,w,(v1-v0)*h,u,v0*h/texH,u+w/texW,v1*h/texH)
    end
end
local function hash(seed)
    return (math.sin(seed*12.9898)*43758.5453) % 1
end
-- Sensor grain is tiled from a small noise texture with a fresh random window
-- for every cell, so it flickers without a full-screen noise texture.
local function sensorGrain(x,w,h,strength)
    local brightness = math.floor(60*strength)
    if brightness <= 0 or grainError then return end
    local frame = math.floor(RealTime()*24)
    local size = math.Clamp(w/6,192,320)
    local columns = math.max(1,math.ceil(w/size))
    local rows = math.max(1,math.ceil(h/size))
    local window = 0.75
    surface.SetMaterial(grain)
    surface.SetDrawColor(brightness,brightness,brightness,255)
    for row=0,rows-1 do
        local y0 = math.floor(row*h/rows)
        local y1 = math.floor((row+1)*h/rows)
        for column=0,columns-1 do
            local x0 = x+math.floor(column*w/columns)
            local x1 = x+math.floor((column+1)*w/columns)
            local seed = frame*131+(row*columns+column)*7
            local u = hash(seed)*(1-window)
            local v = hash(seed+1)*(1-window)
            surface.DrawTexturedRectUV(x0,y0,x1-x0,y1-y0,u,v,u+window,v+window)
        end
    end
end
local function eyeEffects(x,w,h)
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
    local interface = ActionCamX.GetInterface()
    local interfaceId = interface.id
    local goPro = interfaceId == "gopro"
    if goPro then
        local strength = S.gopro_chroma:GetFloat()
        if strength > 0 then chromaticAberration(x,w,ScrH(),strength) end
    end
    ActionCamX.Lens.Draw(interfaceId, x, w, ScrH())
    -- The camera interface is drawn after the lens so the text stays upright.
    -- It still runs inside the camera pass, so sharpening, colour grading and
    -- death noise apply to it, and the game HUD setting cannot hide it.
    if S.overlay:GetBool() and interface.overlay then interface.draw(x,w,ScrH()) end
    if goPro then rollingShutter(x,w,ScrH(),S.gopro_jello:GetFloat()) end
    if S.sharpness:GetBool() then DrawSharpen(S.sharpen_strength:GetFloat(),S.sharpen_distance:GetFloat()) end
    if S.death_noise:GetBool() and not LocalPlayer():Alive() then DrawMaterialOverlay("effects/tvscreen_noise002a",0) end
    if S.brightness:GetFloat() ~= 0 or S.contrast:GetFloat() ~= 1 or S.saturation:GetFloat() ~= 1 then
        DrawColorModify({["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,["$pp_colour_brightness"]=S.brightness:GetFloat(),["$pp_colour_contrast"]=S.contrast:GetFloat(),["$pp_colour_colour"]=S.saturation:GetFloat(),["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
    end
    if interfaceId == "eyes" then eyeEffects(x,w,ScrH()) end
    if goPro then sensorGrain(x,w,ScrH(),S.gopro_grain:GetFloat()) end
end
hook.Remove("RenderScene", "ActionCamX.LowQuality")
hook.Remove("RenderScene", "ActionCamX.LensCapture")
hook.Add("RenderScreenspaceEffects", "ActionCamX.Effects", function()
    if not ActionCamX.Active() then return end
    local x,w = bounds()
    cam.Start2D() effects(x,w) cam.End2D()
end)
-- Remove hooks left by earlier versions during hot reload.
hook.Remove("PostRender", "ActionCamX.Monolithic")
hook.Remove("PostDrawHUD", "ActionCamX.Monolithic")
--[[ Monolithic camera is temporarily disabled.
PostDrawHUD runs after HUDPaint and before later overlays and menus.
hook.Add("PostDrawHUD", "ActionCamX.Monolithic", function()
    if not ActionCamX.Active() or not S.monolithic:GetBool() then return end
    local x,w=bounds()
    cam.Start2D() effects(x,w) cam.End2D()
end)
]]
hook.Add("HUDPaint", "ActionCamX.Display", function()
    if not ActionCamX.Active() then return end
    local x,w=bounds()
    local interface = ActionCamX.GetInterface()
    if x > 0 then surface.SetDrawColor(0,0,0,255) surface.DrawRect(0,0,x,ScrH()) surface.DrawRect(x+w,0,x,ScrH()) end
    if S.aim:GetBool() and S.aim_2d:GetBool() then
        local pos=traceAim().HitPos:ToScreen()
        local px, py
        if pos.visible then px, py = ActionCamX.Lens.ProjectPoint(interface.id, pos.x, pos.y, x, w, ScrH()) end
        if S.standard_crosshair:GetBool() then
            standardCrosshair(px or x+w/2, py or ScrH()/2)
        elseif px then aim(px, py, S.aim_scale:GetFloat()) end
    end
end)
-- Engine elements that only show gameplay information. CHudWeapon is absent on
-- purpose: that element dispatches WEAPON:DrawHUD, where weapon bases draw their
-- own HUD and create panels such as ARC9's customization menu. Blocking it
-- leaves those menus (and their state) half-initialized. CHudWeaponSelection is
-- absent for the same reason: it also processes slot key input.
local gameplayHud = {
    CHudHealth=true, CHudBattery=true, CHudAmmo=true, CHudSecondaryAmmo=true,
    CHudSuitPower=true, CHudDamageIndicator=true, CHudPoisonDamageIndicator=true,
    CHudHistoryResource=true, CHudVehicle=true, CHudZoom=true,
    CHudHintDisplay=true, CHudMessage=true, CHudGeiger=true,
    CHudSquadStatus=true, CHudTrain=true, CHUDQuickInfo=true
}
-- hud is 0 for the HUD without gameplay elements, 1 for the full HUD, and 2 for
-- a completely hidden HUD. The hook only touches the HUD while the camera is
-- active, so turning it off always restores the normal game HUD.
hook.Add("HUDShouldDraw", "ActionCamX.HUD", function(name)
    if not ActionCamX.Active() then return end
    -- CHudWeapon dispatches WEAPON:DrawHUD, where weapon bases build their HUD and
    -- menus. CHudWeaponSelection also handles the slot key input, so hiding it
    -- would leave the player unable to switch weapons.
    if name == "CHudWeapon" or name == "CHudWeaponSelection" then return end
    local mode = S.hud:GetInt()
    if mode == 2 then return false end
    if name == "CHudCrosshair" then
        if mode == 0 then return false end
        -- The game crosshair belongs to the HUD; the replacement follows the aim point.
        if S.aim:GetBool() and S.aim_2d:GetBool() and S.standard_crosshair:GetBool() then return false end
        return S.standard_crosshair:GetBool()
    end
    if mode == 0 and gameplayHud[name] then return false end
end)
local drawHUD = GetConVar("cl_drawhud")
local restoreDrawHUD
-- Mode 2 mimics cl_drawhud 0: the engine gate hides every element, including
-- CHudWeaponSelection, which HUDShouldDraw cannot hide without also disabling the
-- slot keys. The value is restored after the HUD pass and as soon as the camera
-- stops hiding the HUD, so the setting never outlives the camera.
hook.Add("Think", "ActionCamX.FullHUD", function()
    if S.hud:GetInt() == 2 and ActionCamX.Active() then
        if restoreDrawHUD == nil then restoreDrawHUD = drawHUD:GetBool() end
        if drawHUD:GetBool() then RunConsoleCommand("cl_drawhud", "0") end
    elseif restoreDrawHUD ~= nil then
        if restoreDrawHUD then RunConsoleCommand("cl_drawhud", "1") end
        restoreDrawHUD = nil
    end
end)
hook.Add("DrawOverlay", "ActionCamX.FullHUD", function()
    if restoreDrawHUD and not drawHUD:GetBool() then RunConsoleCommand("cl_drawhud", "1") end
end)
list.Set("PostProcess", "Action Cam X", {icon="actioncamx/postprocess.png",convar="actioncamx",category="#shaders_pp",cpanel=function(panel) panel:Button(ActionCamX.T("open"),"actioncamx_menu") end})

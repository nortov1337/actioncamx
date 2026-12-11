local defs = {
    enabled={"1",0,1}, language={"en"}, fov={"110",15,179}, attachment={"forward"}, detached_camera={"1",0,1},
    pos_x={"5",-50,50}, pos_y={"0",-50,50}, pos_z={"0",-50,50},
    ang_p={"0",-180,180}, ang_y={"0",-180,180}, ang_r={"0",-180,180}, znear={"2",0.01,25},
    smoothing={"1",0,1}, smooth_amount={"0.95",0,0.999}, draw_body={"1",0,1}, pause_tools={"0",0,1},
    interface_text_default_date={"{date} {time}"}, interface_text_default_health={"▰ {health}%"},
    interface_text_axon_date={"{date} {time} {timezone}"}, interface_text_axon_device={"AXON BODY 3  X00000000"},
    interface_type={"eyes"}, hud={"0",0,2}, standard_crosshair={"1",0,1}, hide_camera_model={"1",0,1},
    overlay={"1",0,1}, ratio={"1",0,1}, fisheye={"0",0,1}, sharpness={"0",0,1},
    death_noise={"0",0,1}, monolithic={"0",0,1},
    fisheye_amount={"0.065",0,0.2}, sharpen_strength={"0.5",0,2}, sharpen_distance={"3",0,10},
    lens_zoom={"1",1,1.5}, axon_distortion={"0.5",0,1}, gopro_distortion={"0.55",0,1}, gopro_zoom={"1",1,1.5},
    gopro_chroma={"0.7",0,1}, gopro_grain={"0.3",0,1}, gopro_jello={"0.5",0,1},
    eye_blur={"1",0,1}, eye_blur_strength={"2",0,8}, eye_clear_area={"0.7",0.4,0.95}, vignette={"0.15",0,1},
    brightness={"0",-0.5,0.5}, contrast={"1",0,2}, saturation={"1",0,2},
    aim={"1",0,1}, aim_2d={"1",0,1}, aim_scale={"0.2",0.05,2}, aim_style={"1",1,3}, aim_alpha={"255",0,255},
    aim_r={"255",0,255}, aim_g={"35",0,255}, aim_b={"35",0,255}
}
ActionCamX.Settings = ActionCamX.Settings or {}
ActionCamX.Settings.low_quality = nil
ActionCamX.Settings.quality_scale = nil
ActionCamX.Definitions = defs
for key, def in pairs(defs) do
    local name = key == "enabled" and "actioncamx" or "actioncamx_" .. key
    ActionCamX.Settings[key] = CreateClientConVar(name, def[1], true, false, "Action Cam X: " .. key, def[2], def[3])
end
concommand.Add("actioncamx_toggle", function() RunConsoleCommand("actioncamx", ActionCamX.Settings.enabled:GetBool() and "0" or "1") end)
concommand.Add("actioncamx_menu", function() ActionCamX.OpenMenu() end)
concommand.Add("actioncamx_reset", function()
    for key, def in pairs(defs) do
        if key ~= "language" and key ~= "enabled" then
            RunConsoleCommand(ActionCamX.Settings[key]:GetName(), def[1])
        end
    end
end)

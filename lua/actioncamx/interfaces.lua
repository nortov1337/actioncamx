local S = ActionCamX.Settings
local D = ActionCamX.Definitions

surface.CreateFont("ACX.Overlay", {font="Arial", size=32, weight=800, extended=true})
-- The real body camera burns a monospaced grotesque into the image; Roboto
-- Mono ships with the addon so every client gets the same letterforms.
surface.CreateFont("ACX.Axon", {font="Roboto Mono", size=23, weight=700, extended=true})
surface.CreateFont("ACX.AxonSmall", {font="Roboto Mono", size=17, weight=700, extended=true})

-- Text settings are registered with the other archived convars.
local function textField(key, label)
    return {key="interface_text_"..key,label=label}
end

local function formatText(field)
    local health=math.floor(math.Clamp(LocalPlayer():Health()/math.max(LocalPlayer():GetMaxHealth(),1),0,1)*100)
    local values={date=os.date("%Y-%m-%d"),time=os.date("%H:%M:%S"),timezone=os.date("%z"),health=tostring(health),recording=""}
    return (S[field.key]:GetString():gsub("{([%a_]+)}",function(key) return values[key] or "{"..key.."}" end))
end

-- Axon delta logo, reproduced from the Wikimedia Commons vector listed in README.
local axonLogo=Material("actioncamx/axon_logo.png", "smooth")
local function axonIcon(x,y)
    surface.SetDrawColor(255,255,255,255)
    surface.SetMaterial(axonLogo)
    surface.DrawTexturedRect(x,y,26,24)
end

local defaultText={
    textField("default_date","text_date"),
    textField("default_health","text_health")
}
local axonText={
    textField("axon_date","text_date"),
    textField("axon_device","text_device")
}
-- Each type declares its editable text fields and draws inside the image bounds.
ActionCamX.Interfaces = {
    {id="default", label="interface_default", defaultHeight=1, overlay=true, defaults={ratio="0",sharpness="1",death_noise="1"}, textFields=defaultText, draw=function(x,w,h)
        local ply=LocalPlayer() local hp=math.Clamp(ply:Health()/math.max(ply:GetMaxHealth(),1),0,1)
        draw.SimpleText(formatText(defaultText[1]),"ACX.Overlay",x+15,15,color_white)
        draw.SimpleText(formatText(defaultText[2]),"ACX.Overlay",x+w-15,15,hp <= 0.25 and Color(255,35,35) or color_white,TEXT_ALIGN_RIGHT)
    end},
    {id="axon_body", label="interface_axon", defaultHeight=-5, overlay=true, defaults={ratio="1",sharpness="1",death_noise="1",aim="0"}, textFields=axonText, draw=function(x,w,h)
        local right=x+w-18
        axonIcon(right-26,17)
        draw.SimpleTextOutlined(formatText(axonText[1]),"ACX.Axon",right-32,13,color_white,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP,1,color_black)
        draw.SimpleTextOutlined(formatText(axonText[2]),"ACX.AxonSmall",right-32,39,color_white,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP,1,color_black)
    end},
    {id="eyes", label="interface_eyes", defaultHeight=tonumber(D.pos_z[1]), defaults={
        ratio=D.ratio[1], sharpness=D.sharpness[1],
        death_noise=D.death_noise[1], eye_blur=D.eye_blur[1]
    }, draw=function() end},
    {id="gopro", label="interface_gopro", defaultHeight=1, defaults={
        ratio="1", sharpness=D.sharpness[1], death_noise=D.death_noise[1],
        aim="0", standard_crosshair="0"
    }, draw=function() end}
}

local interfaceResetKeys = {
    "pos_x", "pos_y", "pos_z", "ang_p", "ang_y", "ang_r",
    "pause_tools", "hud", "hide_camera_model", "overlay", "ratio", "monolithic",
    "fisheye", "fisheye_amount", "lens_zoom", "axon_distortion", "gopro_distortion", "gopro_zoom",
    "sharpness", "sharpen_strength", "sharpen_distance", "death_noise",
    "eye_blur", "eye_blur_strength", "eye_clear_area", "vignette",
    "gopro_jello", "gopro_chroma", "gopro_grain", "brightness", "contrast", "saturation"
}

function ActionCamX.SelectInterface(id)
    if S.interface_type:GetString() == id then return end

    for _,interface in ipairs(ActionCamX.Interfaces) do
        if interface.id == id then
            for _, key in ipairs(interfaceResetKeys) do
                S[key]:SetString(D[key][1])
            end
            for _, registeredInterface in ipairs(ActionCamX.Interfaces) do
                for _, field in ipairs(registeredInterface.textFields or {}) do
                    S[field.key]:SetString(D[field.key][1])
                end
            end
            for key, value in pairs(interface.defaults or {}) do
                if S[key] then S[key]:SetString(tostring(value)) end
            end
            if interface.defaultHeight then
                S.pos_z:SetFloat(interface.defaultHeight)
            end
            S.interface_type:SetString(id)
            return
        end
    end
end

function ActionCamX.GetInterface()
    local id=S.interface_type:GetString()
    for _,interface in ipairs(ActionCamX.Interfaces) do if interface.id == id then return interface end end
    return ActionCamX.Interfaces[1]
end

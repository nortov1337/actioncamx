local S = ActionCamX.Settings
local D = ActionCamX.Definitions

surface.CreateFont("ACX.Overlay", {font="Arial", size=32, weight=800, extended=true})
surface.CreateFont("ACX.Axon", {font="Arial", size=22, weight=700, extended=true})
surface.CreateFont("ACX.AxonSmall", {font="Arial", size=16, weight=700, extended=true})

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

local function drawGoPro(x, w, h)
 local inset = math.floor(h * 0.045)
 local length = math.floor(h * 0.035)
 local stroke = math.max(1, math.floor(h / 540))
 local left, right = x + inset, x + w - inset
 local top, bottom = inset, h - inset

 surface.SetDrawColor(255, 255, 255, 200)
 for _, y in ipairs({top, bottom - stroke}) do
  surface.DrawRect(left, y, length, stroke)
  surface.DrawRect(right - length, y, length, stroke)
 end
 for _, edge in ipairs({left, right - stroke}) do
  surface.DrawRect(edge, top, stroke, length)
  surface.DrawRect(edge, bottom - length, stroke, length)
 end

 if ActionCamX.Recording then
  local size = math.max(8, math.floor(h * 0.013))
  draw.RoundedBox(size, right - length - size - 8, top, size, size, Color(235, 52, 63))
 end
end

-- Each type declares its editable text fields and draws inside the image bounds.
ActionCamX.Interfaces = {
 {id="default", label="interface_default", defaults={ratio="0",fisheye="0",sharpness="1",low_quality="0",death_noise="1"}, textFields=defaultText, draw=function(x,w,h)
  local ply=LocalPlayer() local hp=math.Clamp(ply:Health()/math.max(ply:GetMaxHealth(),1),0,1)
  draw.SimpleText(formatText(defaultText[1]),"ACX.Overlay",x+15,15,color_white)
  draw.SimpleText(formatText(defaultText[2]),"ACX.Overlay",x+w-15,15,hp <= 0.25 and Color(255,35,35) or color_white,TEXT_ALIGN_RIGHT)
 end},
 {id="axon_body", label="interface_axon", defaultHeight=-5, defaults={ratio="1",fisheye="0",sharpness="1",low_quality="0",death_noise="1"}, textFields=axonText, draw=function(x,w,h)
  local right=x+w-18
  axonIcon(right-26,17)
  draw.SimpleText(formatText(axonText[1]),"ACX.Axon",right-32,14,color_white,TEXT_ALIGN_RIGHT)
  draw.SimpleText(formatText(axonText[2]),"ACX.AxonSmall",right-32,39,color_white,TEXT_ALIGN_RIGHT)
 end},
 {id="eyes", label="interface_eyes", defaultHeight=tonumber(D.pos_z[1]), defaults={
  ratio=D.ratio[1], fisheye=D.fisheye[1], sharpness=D.sharpness[1],
  low_quality=D.low_quality[1], death_noise=D.death_noise[1], eye_blur=D.eye_blur[1]
 }, draw=function() end},
 {id="gopro", label="interface_gopro", defaultHeight=tonumber(D.pos_z[1]), defaults={
  ratio="1", sharpness=D.sharpness[1], low_quality=D.low_quality[1], death_noise=D.death_noise[1]
 }, draw=drawGoPro}
}

function ActionCamX.SelectInterface(id)
 for _,interface in ipairs(ActionCamX.Interfaces) do
  if interface.id == id then
   for key,value in pairs(interface.defaults or {}) do if S[key] then RunConsoleCommand(S[key]:GetName(),tostring(value)) end end
   if interface.defaultHeight and S.interface_type:GetString() ~= id then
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

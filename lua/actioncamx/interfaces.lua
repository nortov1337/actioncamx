local S = ActionCamX.Settings

surface.CreateFont("ACX.Overlay", {font="Arial", size=32, weight=800, extended=true})
surface.CreateFont("ACX.Axon", {font="Arial", size=22, weight=700, extended=true})
surface.CreateFont("ACX.AxonSmall", {font="Arial", size=16, weight=700, extended=true})

-- Text fields are archived convars, so reset and presets work just like other settings.
local function textField(key, label, default)
 local setting="interface_text_"..key
 ActionCamX.Definitions[setting]={default}
 S[setting]=CreateClientConVar("actioncamx_"..setting,default,true,false,"Action Cam X: "..setting)
 return {key=setting,label=label}
end

local function formatText(field)
 local health=math.floor(math.Clamp(LocalPlayer():Health()/math.max(LocalPlayer():GetMaxHealth(),1),0,1)*100)
 local values={date=os.date("%Y-%m-%d"),time=os.date("%H:%M:%S"),timezone=os.date("%z"),health=tostring(health),recording=ActionCamX.Recording and "REC" or ""}
 return (S[field.key]:GetString():gsub("{([%a_]+)}",function(key) return values[key] or "{"..key.."}" end))
end

local function axonIcon(x,y)
 surface.SetDrawColor(255,213,0,255)
 draw.NoTexture()
 surface.DrawPoly({{x=x,y=y+13},{x=x+8,y=y},{x=x+13,y=y+8},{x=x+8,y=y+8},{x=x+5,y=y+13}})
 surface.DrawPoly({{x=x+11,y=y+11},{x=x+15,y=y+11},{x=x+23,y=y+24},{x=x+15,y=y+24},{x=x+12,y=y+19},{x=x+9,y=y+24},{x=x+2,y=y+24}})
end

local defaultText={
 textField("default_date","text_date","{date} {time}"),
 textField("default_health","text_health","▰ {health}%"),
 textField("default_recording","text_recording","● {recording}")
}
local axonText={
 textField("axon_date","text_date","{date} {time} {timezone}"),
 textField("axon_device","text_device","AXON BODY 3  X00000000"),
 textField("axon_recording","text_recording","● {recording}")
}

-- Each type declares its editable text fields and draws inside the image bounds.
ActionCamX.Interfaces = {
 {id="default", label="interface_default", textFields=defaultText, draw=function(x,w,h)
  local ply=LocalPlayer() local hp=math.Clamp(ply:Health()/math.max(ply:GetMaxHealth(),1),0,1)
  draw.SimpleText(formatText(defaultText[1]),"ACX.Overlay",x+15,15,color_white)
  draw.SimpleText(formatText(defaultText[2]),"ACX.Overlay",x+w-15,15,hp <= 0.25 and Color(255,35,35) or color_white,TEXT_ALIGN_RIGHT)
  if ActionCamX.Recording then draw.SimpleText(formatText(defaultText[3]),"ACX.Overlay",x+w-15,52,Color(255,35,35),TEXT_ALIGN_RIGHT) end
 end},
 {id="axon_body", label="interface_axon", textFields=axonText, draw=function(x,w,h)
  local right=x+w-18
  axonIcon(right-23,17)
  draw.SimpleText(formatText(axonText[1]),"ACX.Axon",right-32,14,color_white,TEXT_ALIGN_RIGHT)
  draw.SimpleText(formatText(axonText[2]),"ACX.AxonSmall",right-32,39,color_white,TEXT_ALIGN_RIGHT)
  if ActionCamX.Recording then draw.SimpleText(formatText(axonText[3]),"ACX.AxonSmall",right-32,59,Color(255,60,60),TEXT_ALIGN_RIGHT) end
 end}
}

function ActionCamX.GetInterface()
 local id=S.interface_type:GetString()
 for _,interface in ipairs(ActionCamX.Interfaces) do if interface.id == id then return interface end end
 return ActionCamX.Interfaces[1]
end

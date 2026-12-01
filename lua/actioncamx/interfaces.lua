local S = ActionCamX.Settings

surface.CreateFont("ACX.Overlay", {font="Arial", size=32, weight=800, extended=true})
surface.CreateFont("ACX.Axon", {font="Arial", size=22, weight=700, extended=true})
surface.CreateFont("ACX.AxonSmall", {font="Arial", size=16, weight=700, extended=true})

-- Each interface draws only its overlay inside the current image bounds.
ActionCamX.Interfaces = {
 {id="default", label="interface_default", draw=function(x,w,h)
  local ply=LocalPlayer() local hp=math.Clamp(ply:Health()/math.max(ply:GetMaxHealth(),1),0,1)
  draw.SimpleText(os.date("%x %X"),"ACX.Overlay",x+15,15,color_white)
  draw.SimpleText("▰ "..math.floor(hp*100).."%", "ACX.Overlay",x+w-15,15,hp <= 0.25 and Color(255,35,35) or color_white,TEXT_ALIGN_RIGHT)
  if ActionCamX.Recording then draw.SimpleText("● REC", "ACX.Overlay",x+w-15,52,Color(255,35,35),TEXT_ALIGN_RIGHT) end
 end},
 {id="axon_body", label="interface_axon", draw=function(x,w,h)
  local right=x+w-18
  draw.SimpleText(os.date("%Y-%m-%d %H:%M:%S %z"),"ACX.Axon",right,16,color_white,TEXT_ALIGN_RIGHT)
  draw.SimpleText("AXON BODY", "ACX.Axon",right,42,color_white,TEXT_ALIGN_RIGHT)
  if ActionCamX.Recording then
   draw.SimpleText("● REC", "ACX.AxonSmall",right,70,Color(255,60,60),TEXT_ALIGN_RIGHT)
  end
 end}
}

function ActionCamX.GetInterface()
 local id=S.interface_type:GetString()
 for _,interface in ipairs(ActionCamX.Interfaces) do if interface.id == id then return interface end end
 return ActionCamX.Interfaces[1]
end

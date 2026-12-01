local path = "actioncamx/presets.json"
local data = util.JSONToTable(file.Read(path, "DATA") or "") or {}
data.presets = data.presets or {} data.auto = data.auto or {}
ActionCamX.Presets = data
local function save() file.CreateDir("actioncamx") file.Write(path, util.TableToJSON(data, true)) end
local defaultPresets = {}
for _, view in ipairs({"First Person", "Third Person"}) do
 for _, side in ipairs({"Left", "Middle", "Right"}) do
  local first = view == "First Person"
  local offset = side == "Left" and -1 or (side == "Right" and 1 or 0)
  defaultPresets[view .. " " .. side] = {
   attachment = first and "eyes" or "forward", pos_x = first and "2" or "-15",
   pos_y = tostring(offset * (first and 4.25 or 15)), pos_z = first and "8" or "10",
   ang_p = first and "25" or "0", ang_y = "0", ang_r = "0", fov = "148",
   znear = "2", smoothing = "1", smooth_amount = "0.95", draw_body = "1",
   aim = "1", aim_2d = "1", aim_scale = "0.15", aim_style = "1",
   aim_r = "255", aim_g = "255", aim_b = "255", aim_alpha = "255",
   overlay = "0", fisheye = "0", sharpness = "0", hud = "0", ratio = "1"
  }
 end
end
function ActionCamX.RestoreDefaultPresets()
 for name, values in pairs(defaultPresets) do
  if not data.presets[name] then data.presets[name] = table.Copy(values) end
 end
 data.defaults_initialized = true
 save()
end
if not data.defaults_initialized then ActionCamX.RestoreDefaultPresets() end
function ActionCamX.SavePreset(name)
 if not name or string.Trim(name) == "" then return end
 local values = {} for key, cv in pairs(ActionCamX.Settings) do if key ~= "enabled" and key ~= "language" then values[key]=cv:GetString() end end
 data.presets[name]=values save()
end
function ActionCamX.LoadPreset(name)
 local values=data.presets[name] if not istable(values) then return end
 for key,value in pairs(values) do local cv=ActionCamX.Settings[key] if cv and key ~= "enabled" and key ~= "language" then RunConsoleCommand(cv:GetName(), tostring(value)) end end
end
function ActionCamX.DeletePreset(name) data.presets[name]=nil for k,v in pairs(data.auto) do if v == name then data.auto[k]=nil end end save() end
function ActionCamX.SetAuto(key,name) if not key or string.Trim(key)=="" then return end data.auto[string.lower(string.Trim(key))]=name save() end
hook.Add("PlayerSwitchWeapon", "ActionCamX.AutoPreset", function(ply, old, new)
 if ply ~= LocalPlayer() or not IsValid(new) then return end
 local name=data.auto[string.lower(new:GetClass())] or data.auto[string.lower(new:GetHoldType() or "")]
 if name then ActionCamX.LoadPreset(name) end
end)

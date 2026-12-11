local path = "actioncamx/presets.json"
local data = util.JSONToTable(file.Read(path, "DATA") or "") or {}
data.presets = data.presets or {} data.auto = data.auto or {}
ActionCamX.Presets = data
local function save() file.CreateDir("actioncamx") file.Write(path, util.TableToJSON(data, true)) end
function ActionCamX.SavePreset(name)
    if not name or string.Trim(name) == "" then return end
    local values = {} for key, cv in pairs(ActionCamX.Settings) do if key ~= "enabled" and key ~= "language" then values[key]=cv:GetString() end end
    data.presets[name]=values save()
end
function ActionCamX.LoadPreset(name)
    local values=data.presets[name] if not istable(values) then return end
    local S, D = ActionCamX.Settings, ActionCamX.Definitions
    if values.lens_zoom == nil then S.lens_zoom:SetFloat(tonumber(D.lens_zoom[1])) end
    for key,value in pairs(values) do local cv=S[key] if cv and key ~= "enabled" and key ~= "language" then RunConsoleCommand(cv:GetName(), tostring(value)) end end
    if values.axon_distortion == nil then
        local distortion = tonumber(D.axon_distortion[1])
        if values.interface_type == "axon_body" and values.fisheye ~= nil then
            local amount = tonumber(values.fisheye_amount) or tonumber(D.fisheye_amount[1])
            distortion = (tonumber(values.fisheye) or 0) ~= 0 and math.Clamp(amount / D.fisheye_amount[3], 0, 1) or 0
        end
        S.axon_distortion:SetFloat(distortion)
    end
end
function ActionCamX.DeletePreset(name) data.presets[name]=nil for k,v in pairs(data.auto) do if v == name then data.auto[k]=nil end end save() end
function ActionCamX.SetAuto(key,name) if not key or string.Trim(key)=="" then return end data.auto[string.lower(string.Trim(key))]=name save() end
hook.Remove("PlayerSwitchWeapon", "ActionCamX.AutoPreset")
--[[ Automatic weapon bindings are disabled for now.
hook.Add("PlayerSwitchWeapon", "ActionCamX.AutoPreset", function(ply, old, new)
    if ply ~= LocalPlayer() or not IsValid(new) then return end
    local name=data.auto[string.lower(new:GetClass())] or data.auto[string.lower(new:GetHoldType() or "")]
    if name then ActionCamX.LoadPreset(name) end
end)
]]

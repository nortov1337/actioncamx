local writer, path, untilDeath
function ActionCamX.StartRecording(mode)
    if writer then return end
    if not video or not video.Record then ActionCamX.Log("Video recording is unavailable") return end
    path="actioncamx_"..os.date("%Y-%m-%d_%H-%M-%S")
    local err
    -- The video encoder can corrupt rows when the output width is not 16-pixel aligned.
    local width=math.max(16,math.floor(ScrW()/2/16)*16)
    local height=math.max(2,math.floor((ScrH()*width/ScrW())/2+0.5)*2)
    writer,err=video.Record({container="webm",video="vp8",audio="vorbis",quality=50,bitrate=2000,fps=60,lockfps=true,name=path,width=width,height=height})
    if not writer then ActionCamX.Log("Recording failed: "..tostring(err)) return end
    writer:SetRecordSound(true) untilDeath=mode == "death" ActionCamX.Recording=true
end
function ActionCamX.StopRecording()
    if not writer then return end
    timer.Remove("ActionCamX.RecordDeath") writer:Finish() writer=nil untilDeath=false ActionCamX.Recording=false
    ActionCamX.Log("Recording saved: garrysmod/videos/"..path..".webm")
end
concommand.Add("actioncamx_record", function(_,_,args) ActionCamX.StartRecording(args[1]) end)
concommand.Add("actioncamx_stoprecord", function() ActionCamX.StopRecording() end)
hook.Remove("HUDPaint", "ActionCamX.Record")
hook.Add("DrawOverlay", "ActionCamX.Record", function() if writer then writer:AddFrame(FrameTime(),true) end end)
gameevent.Listen("entity_killed")
hook.Add("entity_killed", "ActionCamX.RecordDeath", function(data) if writer and untilDeath and Entity(data.entindex_killed)==LocalPlayer() then timer.Create("ActionCamX.RecordDeath",2,1,ActionCamX.StopRecording) end end)
hook.Add("ShutDown", "ActionCamX.Record", ActionCamX.StopRecording)

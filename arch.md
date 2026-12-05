# Architecture

Action Cam X is a client-side Garry’s Mod addon. The client autorun loads settings, localization, camera and post-processing, interface overlays, presets, recording, and the menu.

The menu is built in `lua/actioncamx/ui/menu.lua` from localized settings and ConVars. Shared controls and the black-and-red palette live in `lua/actioncamx/ui/components.lua`, including combo boxes and scroll panels. Interface overlays are registered in `lua/actioncamx/interfaces.lua`; their settings and editable text are shared with presets.

Numeric controls initialize from their client ConVars after setting the range and precision. User edits write to the ConVar immediately, and the control reflects external changes without writing them back. ConVar registration, reset, and the Eyes interface use the same defaults from `settings.lua`. When switching to a different interface, its optional `defaultHeight` initializes the vertical offset. The Position tab edits the same offset ConVar, and presets restore their saved camera settings directly.

The Post Process menu entry is registered in `lua/actioncamx/postprocess.lua` and uses `materials/actioncamx/postprocess.png` as its icon.

All interface types use `lua/actioncamx/lens.lua` during `RenderScreenspaceEffects`. The lens samples the source frame through a radial projection mesh. The mesh is rebuilt when frame dimensions, UV scaling, distortion, or zoom change. The inverse transform places the 2D aim point on the distorted image. `HUDPaint` adds the GoPro viewfinder and Axon Body timestamp after image effects. GoPro uses its own distortion and zoom ConVars. Default, Eyes, and Axon Body share a zoom ConVar. Default and Eyes map the existing `fisheye` and `fisheye_amount` ConVars to the distortion slider's 0–1 range. Axon Body uses its own distortion ConVar, initialized to 0.5. Older Axon Body presets use their saved fisheye values to restore distortion. Presets created before shared zoom was added restore it to 1.

With distortion enabled and frame enhancement on, `lua/actioncamx/lens_capture.lua` renders an extra, higher-resolution scene in `RenderScene`. It reuses render targets and passes the actual viewport size to the lens so it can sample just the rendered region. The normal scene and HUD still run through their usual hooks. Without a capture from the current frame, the lens reads the full-resolution screen texture. The old downsampling effect has been removed, and its preset keys are ignored.
The client ConVar `actioncamx` defaults to `1` and preserves the player's saved choice. The menu opens when `InitPostEntity` first runs and records that launch in `garrysmod/data/actioncamx/first_launch.txt`. It also opens on a transition from disabled to enabled. `actioncamx_hud` defaults to `1`, allowing the game to draw its normal HUD and crosshair.

Recording in `lua/actioncamx/record.lua` captures the final screen in `DrawOverlay`. Its output width is aligned down to a multiple of 16 to avoid corrupted video rows; height follows the screen aspect ratio and is even for the encoder. Recordings are finished manually, on shutdown, or two seconds after a death event in death mode.

The Recording tab reads `ActionCamX.Recording` when drawing its localized status and red dot. The GoPro viewfinder also reads that state to show a recording dot.

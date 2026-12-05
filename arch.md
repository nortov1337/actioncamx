# Architecture

Action Cam X is a client-side Garry’s Mod addon. The client autorun loads settings, localization, camera and post-processing, interface overlays, presets, recording, and the menu.

The menu is built in `lua/actioncamx/ui/menu.lua` from localized settings and ConVars. Shared controls and the black-and-red palette live in `lua/actioncamx/ui/components.lua`, including combo boxes and scroll panels. Interface overlays are registered in `lua/actioncamx/interfaces.lua`; their settings and editable text are shared with presets.

Numeric controls initialize from their client ConVars after setting the range and precision. User edits write to the ConVar immediately, and the control reflects external changes without writing them back. ConVar registration, reset, and the Eyes interface use the same defaults from `settings.lua`. When switching to a different interface, its optional `defaultHeight` initializes the vertical offset. The Position tab edits the same offset ConVar, and presets restore their saved camera settings directly.

The Post Process menu entry is registered in `lua/actioncamx/postprocess.lua` and uses `materials/actioncamx/postprocess.png` as its icon.

GoPro and the Fisheye toggle use `lua/actioncamx/lens.lua` during `RenderScreenspaceEffects`. The lens samples the full-resolution frame through a radial projection mesh. The mesh is reused until the frame dimensions, distortion, or zoom changes. The inverse transform places the 2D aim point on the distorted image. Any resolution reduction comes from the separate Low quality render option. `HUDPaint` adds the GoPro viewfinder after image effects, so the frame markers stay straight. Lens settings use the shared ConVars and are saved with presets.
The menu observes the enabled ConVar and opens on a transition from disabled to enabled.

Recording in `lua/actioncamx/record.lua` captures the final screen in `DrawOverlay`. Its output width is aligned down to a multiple of 16 to avoid corrupted video rows; height follows the screen aspect ratio and is even for the encoder. Recordings are finished manually, on shutdown, or two seconds after a death event in death mode.

The Recording tab reads `ActionCamX.Recording` when drawing its localized status and red dot. The GoPro viewfinder also reads that state to show a recording dot.

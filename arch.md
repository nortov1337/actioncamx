# Architecture

Action Cam X is a client-side Garry’s Mod addon. The client autorun loads settings, localization, camera and post-processing, interface overlays, presets, recording, and the menu.

The menu is built in `lua/actioncamx/ui/menu.lua` from localized settings and ConVars. Shared controls and the black-and-red palette live in `lua/actioncamx/ui/components.lua`, including combo boxes and scroll panels. Interface overlays are registered in `lua/actioncamx/interfaces.lua`; their settings and editable text are shared with presets.

The Post Process menu entry is registered in `lua/actioncamx/postprocess.lua` and uses `materials/actioncamx/postprocess.png` as its icon.
The menu observes the enabled ConVar and opens on a transition from disabled to enabled.

Recording in `lua/actioncamx/record.lua` captures the final screen in `DrawOverlay`. Its output width is aligned down to a multiple of 16 to avoid corrupted video rows; height follows the screen aspect ratio and is even for the encoder. Recordings are finished manually, on shutdown, or two seconds after a death event in death mode.

The Advanced tab exposes optional camera recoil, running motion, idle breathing, damage response, wall recovery, and tool-weapon pausing. Camera effects are client-side and disabled by default; wall traces keep the camera outside geometry. Recoil depends on client-visible bullet events, and damage response observes local health. Presets include six first- and third-person variants; restoring defaults adds missing variants without replacing saved presets.

# Architecture

Action Cam X is a client-side Garry’s Mod addon. The client autorun loads settings, localization, camera and post-processing, interface overlays, presets, recording, and the menu.

The menu is built in `lua/actioncamx/ui/menu.lua` from localized settings and ConVars. Shared controls and the black-and-red palette live in `lua/actioncamx/ui/components.lua`, including combo boxes and scroll panels. Interface overlays are registered in `lua/actioncamx/interfaces.lua`; their settings and editable text are shared with presets.

The Post Process menu entry is registered in `lua/actioncamx/postprocess.lua` and uses `materials/actioncamx/postprocess.png` as its icon.
The menu observes the enabled ConVar and opens on a transition from disabled to enabled.

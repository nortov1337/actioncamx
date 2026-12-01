# Architecture

Action Cam X is a client-only Garry’s Mod addon. `lua/autorun/client/actioncamx.lua` creates the namespace and loads modules in dependency order.

- `settings.lua` owns archived client convars, defaults, bounds and the toggle, menu and reset commands. The menu and console use the same values.
- `localization.lua` supplies English and Russian labels.
- `camera.lua` implements the attachment-based `CalcView`, positional and angular offsets, collision, smoothing, body visibility and the optional tool-weapon pause. Missing attachments leave the normal view intact.
- `postprocess.lua` implements aspect ratio, optional low-resolution rendering, fisheye and sharpening, HUD/overlay, 2D or world-space aim point, and the retained green test indicator. It registers the Q-menu post-process entry with one menu button.
- `presets.lua` stores settings and weapon class/hold-type bindings in the client DATA directory; weapon class takes precedence. Enable state and language are deliberately excluded from presets.
- `record.lua` wraps the engine video recorder, captures HUD frames and supports manual or death-triggered stopping.
- `ui/components.lua` contains shared UI controls; `ui/menu.lua` builds the draggable settings window with a scrollable tab list and content, preset management and recording controls.
- `materials/` contains the lens and crosshair assets from the previous addon.

The addon does not install server code. The selected camera attachment and video/game events depend on the player model and game environment.

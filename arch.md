# Architecture

Action Cam X is a client-only Garry's Mod addon. `lua/autorun/client/actioncamx.lua` creates the namespace, defines `ActionCamX.Log` with the `[ACX]` prefix, loads modules and logs initialization.

- `lua/actioncamx/settings.lua` defines archived client convars and console commands.
- `lua/actioncamx/localization.lua` provides English and Russian UI strings through `ActionCamX.T`, with English as the fallback.
- `lua/actioncamx/postprocess.lua` registers the Q-menu entry and draws a green test indicator when enabled.
- `lua/actioncamx/ui/components.lua` defines shared fonts, colours and controls.
- `lua/actioncamx/ui/menu.lua` builds the demonstration page and the language selector. Demo controls do not change the effect.
- `addon.json` describes the addon; `README.md` documents installation and commands.

There is currently no camera implementation.

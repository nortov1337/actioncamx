# Architecture

Action Cam X is a client-only Garry's Mod addon. The entry point is `lua/autorun/client/actioncamx.lua`; Garry's Mod loads it when the client starts. It creates the `ActionCamX` namespace, defines `ActionCamX.Log` (all addon messages use the `[ACX]` prefix), loads modules in dependency order, and logs initialization.

- `lua/actioncamx/settings.lua` defines archived client convars and the toggle/menu console commands. Convars are the shared source of truth for the camera, Q-menu and UI.
- `lua/actioncamx/localization.lua` provides English and Russian UI strings through `ActionCamX.T`; unknown languages fall back to English.
- `lua/actioncamx/camera.lua` owns the `CalcView` hook. It modifies the first-person view with adjustable FOV, speed-based walking bob and lateral roll. Motion is smoothed using frame-time-independent interpolation. It yields to normal view when disabled, dead, in a vehicle, viewing another entity, or holding a physgun/toolgun when that option is enabled. It does not alter the player model, viewmodel or server state.
- `lua/actioncamx/postprocess.lua` registers the Q-menu Post Process / Shaders entry. Its convar controls the same camera state and its panel opens the main menu.
- `lua/actioncamx/ui/components.lua` contains shared fonts, colours and basic controls.
- `lua/actioncamx/ui/menu.lua` builds the Camera, Movement and Other pages. Controls read and write the same convars used by the camera; the language buttons rebuild the page immediately.
- `addon.json` describes the addon for Garry's Mod; `README.md` documents installation and commands.

The camera is an independent approximation informed by the reference Workshop description, not a reproduction of verified internal algorithms. It does not implement recording or render a body. As with other `CalcView` addons, hook ordering may affect compatibility.

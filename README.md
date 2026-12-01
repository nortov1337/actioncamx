# Action Cam X

Client-side action camera for Garry's Mod, available in Q menu under Post Process → Shaders. Use the Q-menu button or `actioncamx_menu` to open its settings. The interface defaults to English; Russian is available under Other.

Install by copying this folder into `garrysmod/addons`. The camera pauses while using the physgun or toolgun by default, and in vehicles or other view entities. The implementation is an independent approximation of a head-mounted action camera; video recording is not included.

## Console variables and commands

- `actioncamx 0/1`, `actioncamx_toggle` — enable or toggle the camera.
- `actioncamx_menu` — open settings.
- `actioncamx_fov 60–130` — field of view.
- `actioncamx_motion 0–2`, `actioncamx_roll 0–3` — movement and roll strength.
- `actioncamx_smooth 1–20` — smoothing speed.
- `actioncamx_tool_pause 0/1` — pause with physgun or toolgun.
- `actioncamx_language en/ru` — interface language.

Settings are saved as client console variables. See [arch.md](arch.md) for the full project architecture.

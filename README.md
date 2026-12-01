# Action Cam X

A client-side Garry's Mod addon with a camera attached to your player model, action camera effects, an aim point, recording, and presets. Copy the folder to `garrysmod/addons`. In the Q menu, open Post Process → Shaders → Action Cam X and click the menu button. Drag the top of the window to move it.

Settings are organized into tabs for the camera and smoothing, position and angles, effects and HUD, aim point, presets, recording, and language. The tab list can be scrolled. Attachments depend on the player model; refresh the list after changing models. Pausing the camera while holding the physics gun or tool gun is disabled by default and can be enabled in settings. Previously saved values are preserved.

Presets are stored in `garrysmod/data/actioncamx/presets.json`. In the presets tab, you can save, load, or delete a preset and bind it to a weapon class or hold type. Weapon classes take priority. Bindings persist between sessions.

Recordings are saved as WebM files in `garrysmod/videos` and require the game's `video` module. The record-until-death mode stops recording two seconds after death. Game event availability may depend on the game mode.

Console commands:

- `actioncamx 0/1`, `actioncamx_toggle` — disable, enable, or toggle the camera.
- `actioncamx_menu` — open settings; `actioncamx_reset` — reset camera settings while preserving language and enabled state.
- `actioncamx_fov 110`, `actioncamx_smoothing 0/1`, `actioncamx_smooth_amount 0.95` — field of view and smoothing.
- `actioncamx_fisheye 0/1`, `actioncamx_sharpness 0/1`, `actioncamx_aim 0/1` — effects and aim point.
- `actioncamx_record` or `actioncamx_record death` — start recording manually or until death; `actioncamx_stoprecord` — stop recording.
- `actioncamx_language en/ru` — interface language.

Other settings are also available as `actioncamx_*` console variables and are linked to the menu controls.

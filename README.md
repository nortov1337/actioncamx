# Action Cam X

A client-side Garry's Mod addon with a camera attached to your player model, action camera effects, an aim point, recording, and presets. Copy the folder to `garrysmod/addons`. In the Q menu, open Post Process → Shaders → Action Cam X and enable it to open the settings menu. You can also use the menu button or ``actioncamx_menu`` to reopen it. Drag the top of the window to move it.

Settings are organized into tabs for the camera and smoothing, position and angles, interface and image effects, aim point, presets, recording, and language. The tab list can be scrolled. Attachments depend on the player model; refresh the list after changing models. Pausing the camera while holding the physics gun or tool gun is disabled by default and can be enabled in settings. Previously saved values are preserved.


The Axon delta logo in the Axon Body overlay is derived from [Axon Enterprise’s logo on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:AXON_Company_logo.svg); Axon is a trademark of Axon Enterprise, Inc.

The Interface tab also has a **Disable HUD completely** switch, which directly changes `cl_drawhud`. It stays in sync with that console variable and affects the game HUD independently of the camera.

## Interface types

The Interface tab also offers an optional pause while using the physics gun or tool gun; it is off by default. The Interface tab selects the camera overlay type: Default keeps the original display, Axon Body provides a police body-camera inspired timestamp and recording indicator, and Eyes draws no overlay text and adds adjustable peripheral blur and edge shading. This is an approximation, not a simulation of human vision. The existing Camera overlay, HUD, aspect ratio, low quality, fisheye, and sharpness options work with either type. The choice is saved in presets and can also be set with `actioncamx_interface_type default` or `actioncamx_interface_type axon_body`.

Selecting a different type in the menu applies its recommended settings once; you can change them afterwards. Axon Body and Eyes default to Original resolution (the full screen aspect ratio); when disabled, the image is framed at 4:3. This option controls framing, not the game display resolution. Loading a preset restores its own settings without reapplying type defaults.

Monolithic camera is temporarily disabled. Other image effects remain available and apply before HUDPaint, so they do not affect the camera overlay or game HUD.

Each type has editable text fields in the Interface tab. Changes apply when you press Enter or leave a field; each type keeps its own text. Use `{date}`, `{time}`, `{timezone}`, `{health}`, and `{recording}` for live values. Recording text is displayed only during recording. Text fields are included in presets and reset along with other settings.

To add an interface, register an entry in `lua/actioncamx/interfaces.lua` with a stable `id`, a localized `label` key, optional `defaults` mapping setting keys to values, and a `draw(x, w, h)` function. Defaults are applied only when selecting a different type in the menu, not while loading a preset or on every frame. Declare all displayed text as editable `textField` entries in its `textFields` list, and render them through `formatText`; do not hardcode visible text. Add the interface and field labels to both languages in `localization.lua`. Draw within the supplied image bounds and use the existing settings and recording state rather than hardcoding settings or changing them when switching types. The menu, preset persistence, and fallback to Default are shared; add new configurable settings to the common settings and menu when needed.

Presets are stored in `garrysmod/data/actioncamx/presets.json`. In the presets tab, you can save, load, or delete a preset and bind it to a weapon class or hold type. Weapon classes take priority. Bindings persist between sessions.

Recordings are saved as WebM files in `garrysmod/videos` and require the game's `video` module. The output is approximately half the screen resolution, with its width aligned to 16 pixels and its height adjusted to preserve the aspect ratio. The record-until-death mode stops recording two seconds after death. Game event availability may depend on the game mode.

Console commands:

- `actioncamx 0/1`, `actioncamx_toggle` — disable, enable, or toggle the camera.
- `actioncamx_menu` — open settings; `actioncamx_reset` — reset camera settings while preserving language and enabled state.
- `actioncamx_fov 110`, `actioncamx_smoothing 0/1`, `actioncamx_smooth_amount 0.95` — field of view and smoothing.
- `actioncamx_fisheye 0/1`, `actioncamx_sharpness 0/1`, `actioncamx_aim 0/1` — effects and aim point.
- `actioncamx_record` or `actioncamx_record death` — start recording manually or until death; `actioncamx_stoprecord` — stop recording.
- `actioncamx_language en/ru` — interface language.

Other settings are also available as `actioncamx_*` console variables and are linked to the menu controls.

The Position tab sets the camera roll in world space, independent of weapon animations. Its default is 0 degrees, keeping the camera level. Camera orientation is calculated in `lua/actioncamx/camera.lua`; settings and preset values are stored as client ConVars.

Interface text settings are registered with the other client settings before the overlays and menu are loaded. The shared settings table is retained when settings are reloaded so existing components keep access to the same ConVars.

Choosing an interface type reapplies its specified settings, even when it is already selected. These settings can include any camera option: Eyes sets the vertical offset to 3 and Axon Body sets it to -5; Default leaves it unchanged. Other options not specified by the selected type keep their current values. Loading a saved preset restores its saved settings.

# Action Cam X

A client-side Garry's Mod addon with a camera attached to your player model, action camera effects, an aim point, recording, and presets. Copy the folder to `garrysmod/addons`. In the Q menu, open Post Process → Shaders → Action Cam X and click the menu button. Drag the top of the window to move it.

Settings are organized into tabs for the camera and smoothing, position and angles, interface and image effects, aim point, presets, recording, and language. The tab list can be scrolled. Attachments depend on the player model; refresh the list after changing models. Pausing the camera while holding the physics gun or tool gun is disabled by default and can be enabled in settings. Previously saved values are preserved.


The Axon delta logo in the Axon Body overlay is derived from [Axon Enterprise’s logo on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:AXON_Company_logo.svg); Axon is a trademark of Axon Enterprise, Inc.

## Interface types

The Interface tab also offers an optional pause while using the physics gun or tool gun; it is off by default. The Interface tab selects the camera overlay type: Default keeps the original display, Axon Body provides a police body-camera inspired timestamp and recording indicator, and Eyes draws no overlay text and adds adjustable peripheral blur and edge shading. This is an approximation, not a simulation of human vision. The existing Camera overlay, HUD, aspect ratio, low quality, fisheye, and sharpness options work with either type. The choice is saved in presets and can also be set with `actioncamx_interface_type default` or `actioncamx_interface_type axon_body`.

Selecting a different type in the menu applies its recommended settings once; you can change them afterwards. Axon Body and Eyes default to Original resolution (the full screen aspect ratio); when disabled, the image is framed at 4:3. This option controls framing, not the game display resolution. Loading a preset restores its own settings without reapplying type defaults.

Monolithic camera applies low quality, fisheye, sharpening, death noise, color adjustment and eye effects after HUDPaint in PostDrawHUD, so the camera overlay and game HUD drawn there receive the same treatment. UI drawn later by the game or other addons is outside that framebuffer. Quality, lens distortion, sharpening, peripheral blur and its clear area, edge shading, brightness, contrast and saturation are adjustable independently. Death noise and sharpening have separate switches.

Each type has editable text fields in the Interface tab. Changes apply when you press Enter or leave a field; each type keeps its own text. Use `{date}`, `{time}`, `{timezone}`, `{health}`, and `{recording}` for live values. Recording text is displayed only during recording. Text fields are included in presets and reset along with other settings.

To add an interface, register an entry in `lua/actioncamx/interfaces.lua` with a stable `id`, a localized `label` key, optional `defaults` mapping setting keys to values, and a `draw(x, w, h)` function. Defaults are applied only when selecting a different type in the menu, not while loading a preset or on every frame. Declare all displayed text as editable `textField` entries in its `textFields` list, and render them through `formatText`; do not hardcode visible text. Add the interface and field labels to both languages in `localization.lua`. Draw within the supplied image bounds and use the existing settings and recording state rather than hardcoding settings or changing them when switching types. The menu, preset persistence, and fallback to Default are shared; add new configurable settings to the common settings and menu when needed.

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

# Action Cam X

A client-side Garry's Mod addon with a camera attached to your player model, action camera effects, an aim point, recording, and presets. Copy the folder to `garrysmod/addons`. The camera is enabled by default. When the camera is enabled, the settings menu opens automatically every time a map loads. To open the menu manually, go to Post Process → Shaders → Action Cam X in the Q menu and click **Open Action Cam X menu**, or run `actioncamx_menu`. Drag the top of the window to move it.

Settings are organized into tabs for the camera and smoothing, position and angles, interface and image effects, aim point, presets, recording, and language. The tab list can be scrolled. Attachments depend on the player model; refresh the list after changing models. Pausing the camera while holding the physics gun or tool gun is disabled by default and can be enabled in settings. Previously saved values are preserved. When the player dies, the camera keeps following the ragdoll's selected attachment, but the player cannot turn the view until the next spawn.

If [Homicbox Half-Life 2 Weapon Pack](https://steamcommunity.com/sharedfiles/filedetails/?id=3229829562) is installed and enabled, Action Cam X shows a compatibility warning when the map loads. The warning can be closed after five seconds. Disable the conflicting addon in the Garry's Mod Addons menu and reload the map for the camera to work correctly.


The Axon delta logo in the Axon Body overlay is derived from [Axon Enterprise’s logo on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:AXON_Company_logo.svg); Axon is a trademark of Axon Enterprise, Inc. The overlay text uses [Roboto Mono](https://github.com/googlefonts/RobotoMono), licensed under the SIL Open Font License.

The Interface tab controls the game HUD with a single **Game HUD** option: **On**, **Off**, and **Off completely**. **Off** starts selected and hides the engine's health, ammo, and related HUD elements while keeping the GMod HUD, weapon selection, and chat; scripted weapon HUDs keep running because they also create their own panels, such as ARC9's customization menu. **Off completely** hides every engine HUD element, including chat and the crosshair, but keeps the weapon HUD dispatcher and the weapon selection element running: the dispatcher draws scripted weapon HUDs, and the selection element processes slot key input, so blocking it would stop weapon switching. The HUD options only apply while the camera is active, so turning the camera off restores the normal HUD. The camera overlay is part of the camera image rather than the HUD, so it stays visible with either HUD option. The game's own crosshair is only drawn while the HUD is on. The aim point, **2D aim point**, and **Standard crosshair instead of 2D point** settings start enabled, so the standard crosshair is drawn at the projected aim point instead of the screen center. The **Standard crosshair instead of 2D point** toggle is in the Aim point tab and appears when **2D aim point** is enabled; with it on, the standard crosshair is drawn at the projected aim point in place of the 2D marker, and with it off, the 2D marker is drawn instead. **Hide camera model** starts enabled and hides the local player's held Camera tool while Action Cam X is active. The player's hands are hidden with it, so the raised arms do not cover the lens. In this mode, mouse look and the addon's field of view take precedence over the tool's secondary zoom and roll controls.

## Interface types

The Interface tab selects the camera style. Default keeps the original display, Axon Body provides a body-camera timestamp, Eyes adds adjustable peripheral blur and edge shading, and GoPro applies a wide-angle lens with action-camera image effects. Eyes is selected by default. Presets save the interface type and its settings. Selecting Axon Body also applies the `aim="0"` default, so the crosshair is turned off rather than merely hidden, and it can be enabled again in the Aim point tab.

Every interface, including Axon Body, has **Lens distortion** and **Lens zoom** in the Interface tab. Distortion bends and widens the edges, and zoom crops toward the center. Set distortion to 0 and zoom to 1 for a straight, uncropped image. Axon Body has its own distortion value, preset to 0.5. Default and Eyes share distortion with each other. GoPro keeps its own distortion and zoom. Use **Camera → Field of view** to adjust how much of the scene the camera sees. Distortion widens the rendered field of view by the same factor it bends the frame, so the center of the image keeps its native sharpness instead of being stretched; the camera's configured field of view still describes the center. **Lens zoom** remains a regular digital crop.

Choose **Interface → Interface type → GoPro** for an action-camera look. The frame stays clean: with no corner marks or other on-screen graphics, the image gets the lens distortion and zoom plus three GoPro-only effects. **Rolling shutter** leans vertical lines while the camera turns, **Edge chromatic aberration** splits colour fringes toward the corners, and **Sensor grain** adds flickering sensor noise. The three sliders are in the Interface tab and can be set to 0. Selecting GoPro turns off **Enable aim point** and the standard crosshair; both can be turned back on in the Aim point tab. The **Camera overlay** switch does not add anything to this interface.

Selecting an interface type in the menu applies its recommended display settings. Axon Body, Eyes, and GoPro default to Original resolution (the full screen aspect ratio). When disabled, the image is framed at 4:3. Loading a preset restores its own settings without reapplying type defaults.

Monolithic camera is temporarily disabled. Other image effects remain available and apply to the camera image itself, including the camera overlay. The overlay is drawn after the lens pass, so it stays upright while still receiving sharpening and colour grading, and it is unaffected by the game HUD setting.

Default and Axon Body have editable text fields in the Interface tab. Changes apply when you press Enter or leave a field. Use `{date}`, `{time}`, `{timezone}`, and `{health}` for live values. Text fields are included in presets and reset along with other settings.

To add an interface, register an entry in `lua/actioncamx/interfaces.lua` with a stable `id`, a localized `label` key, optional `defaults` mapping setting keys to values, and a `draw(x, w, h)` function. Set `overlay=true` when the type draws camera graphics in `draw`; they are drawn inside the camera pass after the lens. Display defaults are applied when selecting the type in the menu. An optional numeric `defaultHeight` sets the vertical offset when switching to that type. Declare all displayed text as editable `textField` entries in its `textFields` list, and render them through `formatText`; do not hardcode visible text. Add the interface and field labels to both languages in `localization.lua`. Draw within the supplied image bounds and use the existing settings. The menu, preset persistence, and fallback to Default are shared; add new configurable settings to the common settings and menu when needed.

Presets are stored in `garrysmod/data/actioncamx/presets.json`. In the presets tab, you can save, load, or delete a preset. Automatic weapon bindings are currently disabled; previously saved bindings remain in the data file.

Recordings are saved as WebM files in `garrysmod/videos` and require the game's `video` module. The output is approximately half the screen resolution, with its width aligned to 16 pixels and its height adjusted to preserve the aspect ratio. The record-until-death mode stops recording two seconds after death. Game event availability may depend on the game mode. While recording, the Recording tab shows a red dot and status below its buttons.

Console commands:

- `actioncamx 0/1`, `actioncamx_toggle` — disable, enable, or toggle the camera.
- `actioncamx_menu` opens settings. `actioncamx_reset` restores the Eyes interface and full-screen framing while preserving language and enabled state.
- `actioncamx_fov 110`, `actioncamx_smoothing 0/1`, `actioncamx_smooth_amount 0.95` — field of view and smoothing.
- `actioncamx_lens_zoom 1`, `actioncamx_sharpness 0/1`, `actioncamx_aim 0/1` — shared zoom, sharpness, and aim point.
- `actioncamx_axon_distortion 0.5` — Axon Body distortion.
- `actioncamx_interface_type gopro`, `actioncamx_gopro_distortion 0.55`, `actioncamx_gopro_zoom 1` — GoPro interface and lens settings.
- `actioncamx_gopro_jello 0.5`, `actioncamx_gopro_chroma 0.7`, `actioncamx_gopro_grain 0.3` — GoPro rolling shutter, chromatic aberration, and sensor grain.
- `actioncamx_fisheye 0/1` and `actioncamx_fisheye_amount 0.065` still control the shared distortion value for compatibility with existing configurations and presets.
- `actioncamx_record` or `actioncamx_record death` — start recording manually or until death; `actioncamx_stoprecord` — stop recording.
- `actioncamx_language en/ru` — interface language.

Other settings are also available as `actioncamx_*` console variables and are linked to the menu controls.

The Position tab sets the camera roll in world space, independent of weapon animations. Its default is 0 degrees, keeping the camera level. Camera orientation is calculated in `lua/actioncamx/camera.lua`; settings and preset values are stored as client ConVars.

**Detached camera** in the Camera tab is enabled by default. With the default `forward` attachment, the camera starts at the model's eyes and turns with the player's view. When the body is visible, the player's head is hidden while it would appear in the frame, so the forward offset moves the camera in both directions. Turn Detached camera off to apply the offsets directly to the selected attachment.

**Show all weapons** in the Camera tab is enabled by default. When the camera moves into a weapon, it pulls the near clipping plane in front of the weapon, so the viewmodel and the player's held world model stay visible instead of being cut open. Turn it off to always use the **Near clipping plane** value from the same tab.

Interface text settings are registered with the other client settings before the overlays and menu are loaded. The shared settings table is retained when settings are reloaded so existing components keep access to the same ConVars.

Switching to Axon Body sets the vertical offset to -5. Switching to Eyes or GoPro sets it to 3. Default keeps the current vertical offset. Adjust the height in the Position tab after switching. Selecting the current type again preserves the adjusted height. Loading a saved preset restores its saved settings.

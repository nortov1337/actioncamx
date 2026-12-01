# Architecture

Action Cam X is a client-side Garry’s Mod addon. The client autorun loads settings, localization, camera and post-processing, interface overlays, recording, and the menu.

The menu is built in `lua/actioncamx/ui/menu.lua` from localized settings and ConVars. Shared controls and the black-and-red palette live in `lua/actioncamx/ui/components.lua`, including combo boxes and scroll panels. Interface overlays are registered in `lua/actioncamx/interfaces.lua`; their settings and editable text use shared ConVars.

The Post Process menu entry is registered in `lua/actioncamx/postprocess.lua` and uses `materials/actioncamx/postprocess.png` as its icon.
The menu observes the enabled ConVar and opens on a transition from disabled to enabled.

Recording in `lua/actioncamx/record.lua` captures the final screen in `DrawOverlay`. Its output width is aligned down to a multiple of 16 to avoid corrupted video rows; height follows the screen aspect ratio and is even for the encoder. Recordings are finished manually, on shutdown, or two seconds after a death event in death mode.

The Advanced tab controls the optional tool-weapon pause and independently switchable running motion, idle breathing, damage response, and wall recovery. The effects are off by default. Damage response observes local health. Camera attachment animation remains visible even with all optional effects disabled. Wall recovery interpolates a distance fraction relative to the current view origin, so camera movement follows the player. Angular smoothing follows changes in view direction immediately while smoothing attachment motion.

When the local body is visible in a close attachment view, the camera module also stabilizes the rendered arm pose for bone-merged weapons during idle or running if the corresponding effect is off. It adjusts arm bones in camera space before the body is drawn and invalidates the temporary pose after rendering. The pose resets on large movement, aiming, weapon or animation changes, and the correction is skipped during wall clipping. The view position still comes from the selected attachment.

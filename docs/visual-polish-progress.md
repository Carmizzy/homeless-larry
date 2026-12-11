# Rustwater visual polish — 2026-11-11

Plan: docs/superpowers/plans/2026-11-11-rustwater-visual-polish.md

User requested richer 32-bit-era visuals while preserving the palette, a second polish coat afterward, and a final animation refinement. Existing ten-room, fixed-camera, environment-only scope remains unchanged.

Ruling: Interpret 32-bit as the visual era: denser, shaded 2D artwork and practical lighting. Keep the native PC technology and side-on world. Cost if wrong: a later style reference may call for another visual iteration; no gameplay or map work is discarded.

## Pass one — complete

Added fine facade materials, recessed glass and curtains, roof equipment, dimensional props, and shaded character artwork. Native viewport and fixed camera zoom changed together to preserve exactly 640×360 world-unit room framing. Static scenery now caches its drawing commands; only environmental motion redraws each frame.

Preserved original before captures. Inspected representative actual GPU captures, including Last Stop, Mercy Square, Coinwash Corner, and the terminal. Suite passed 222 checks, zero failures.

Tooling correction: engine compilation/runtime errors can coexist with passing GDScript assertions. Updated the test wrapper to fail on engine/script errors; watched it reject the new detail module's initial inference error, fixed that typed local, and verified clean output. Capture tooling also rejects real render errors while recognizing the already documented optional sandbox shader-cache warning.

## Pass two — complete

Replaced coarse sky banding with finer gradients, refined foliage silhouettes, added warm lamp halos and shafts, subtle wet reflections, asphalt cracks, enamel passage signs, soft world-only bloom/vignette/grain, and cleaner title/room/observation lettering. The finishing shader runs before UI. The muted palette and room collision/layout data are retained.

Inspected Mercy Square, Deadlight Arcade, and title-screen GPU captures after this pass. No text clipping or navigation occlusion observed. Suite remained green.

## Final animation pass — complete

Added a separate tested animation-pose model: speed-driven gait, walk/hurry distinction, idle feet anchored during breathing, blinks, ascent/descent poses, impact settling, and coat/pack secondary motion. Player physics, exploration speeds, and hitboxes are unchanged. Pigeons now stroll/peck/flutter, laundry hangs and sways from its rope, and steam fades smoothly at both ends of its loop.

Missing animation-controller check was observed failing before implementation; the completed state/pose checks and real-scene freeze check passed. Recorded 180 native-rendered frames covering idle, walk, hurry, jump, landing, and a change of direction. Inspected the six-frame pose sheet; saved a six-second GIF for user review.

Ruling: Ambient weather and practical-light animation intentionally continue behind menus; Larry's motion and animation freeze. These effects have no gameplay consequences in the environment preview. Cost if wrong: a future full-game pause policy may freeze these decorative clocks as well.

Physical controller hardware, subjective art approval, and audible mix approval remain for user review. No gameplay systems, dungeon interiors, or distribution changes were added.

## Final independent review and correction

Fresh reviewer `visual_polish_review` inspected source, the animation pose sheet, and reran the suite. Camera framing, fixed camera, paused character animation, rendering bounds, resources, and shader behavior had no additional actionable findings.

The reviewer identified moving stance-foot sliding. Added two regression assertions that measured a planted foot's displacement in world space at walking and hurrying speeds; both failed. Increased stride reach to suit the leg geometry and derived gait period from actual backward stance travel. Both assertions now pass, with 242 total checks and zero failures. Re-recorded the native 180-frame preview and regenerated the GIF and pose sheet after the correction.

All ten final room captures and the final contact sheet are saved. Native launcher smoke test exits successfully. The optional external shader-cache warning remains restricted to sandboxed GPU runs; no script or shader compilation errors are present in the final captures.

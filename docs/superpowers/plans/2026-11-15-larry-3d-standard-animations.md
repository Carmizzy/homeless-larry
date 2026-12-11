# Larry 3D Standard Animations Implementation Plan

**Goal:** Animate the approved pixelated 3D Scruffy Charm model with standard movement and connect it to live controls and an inspectable studio.

**Architecture:** Build a real Skeleton3D and skin the existing authored geometry, preserving the rest design. A deterministic sampler supplies 3D bone transforms for idle, drunken walk, run, jump ascent, fall, landing and crouch. A small live motion state follows actual velocity and ground contact, retaining phase through speed changes and freezing with game menus. The old 2D clips remain reference for character and timing.

**Tech Stack:** Existing Godot 4.7.2, GDScript, native 3D skinning, low-resolution viewport rendering and local Pillow review packaging.

## Tasks

- [x] Add focused failing checks for the new animation sampler, loop seams, foot support, joint lengths, state transitions and pause behavior.
- [x] Add the 3D skeleton, smooth limb weights and deterministic locomotion with independent head/backpack follow-through.
- [x] Connect the live player to the new motion controller and add animation selection/playback to the pixelated design studio.
- [x] Capture native animation loops and pose sheets, inspect/refine them, run the existing city suite, and export the rigged model and standard clips.
- [x] Update project documentation and provenance with the implemented scope and verification.

## Constraints and review focus

Keep the approved pixelated rendering, rounded shoulders, colors, outlines, pale skin, black hair/beard, bare feet and backpack. Feet should track the pavement during support; knees and elbows must bend smoothly without detaching clothes or outlines. Idle feet stay planted. Loop seams, stopping/starting, changing speed, jumping at walk/run speed, turning, map/pause and landings need verification. Existing action controllers and reference animations remain intact; combat/interaction-specific 3D animation is outside this standard-movement pass.

## Execution

The user has explicitly requested implementation after approving the model. Work in the current populated project, preserve all unrelated staged and unstaged work, and do not create commits over the existing index. Use the old movements as references rather than constrain the new model to its old rig. Execute the focused tests and native rendered review before reporting completion.

Completed: all seven motions are connected in-game and reviewable in both studios. Native loops, pose sheets, a live city GIF and rigged GLB are generated. Full suite: 23,197 checks, zero failures. Independent review findings were corrected and regression-tested; targeted re-review is clear. See `docs/3d-animation-progress.md` for scope and verification details.

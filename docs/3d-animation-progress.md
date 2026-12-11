# Larry — standard 3D animations

The approved pixelated Scruffy Charm design now moves on its own 19-bone Skeleton3D. The existing geometry, rounded shoulders, colors, bare feet, clothing tears, backpack and contour shells are skinned directly. This implements the user's request to begin standard animations after the design pass; the old motions supply timing and character reference.

Implemented: unsteady idle with blinks, drunken walk, drunken run, jump ascent, falling, landing compression and held crouch. The live controller blends speed, start/stop, airborne motion and crouch release. Fixed-length two-bone leg solving keeps supporting ankles on the pavement; stride travel cancels physical movement at full and partial input speeds. Head and backpack have delayed motion. Facing rotates the actual model. Menus freeze the animation clock along with player movement.

`characters/larry_skeleton.gd` builds rests, skin weights and reusable weighted meshes. `characters/larry_motion.gd` supplies deterministic bone poses and live state. `characters/larry_animation_library.gd` bakes that same sampler into seven portable clips at 30 fps. The GLB round-trip verifies the skeleton and each clip. It contains 166 skinned mesh parts, one 19-joint skin and seven animations at meter scale.

Both studios support the new model. Design Studio adds clip buttons, play/pause and frame stepping while retaining rotation and zoom. Animation Studio shows the seven standard 3D movements and preserves other actions as 2D references. The jump review combines anticipation, a translated flight arc and landing; the portable jump clip is ascent only because gameplay supplies physical root travel. The character viewport has extra transparent headroom (88×88 at one pixel per drawing unit), retaining the approved pixel density through the preview arc.

Combat, interactions, bicycle actions and stumble recoveries still use the earlier 2D reference library. Their existing gameplay/action timing remains; dedicated 3D versions belong to a later pass. Crouching changes the visual pose; the existing standing collision shape remains.

Verification: `tools/test.ps1` passed **23,197 checks with zero failures**. Checks cover finite transforms, normalized skin weights, fixed leg lengths, planted supports, loop seams, slow/full-speed world-space foot contact, takeoff/touchdown continuity, actual walk/run/jump/crouch input, map/pause freezing, crouch release and standard 3D selection in Animation Studio. Independent code review identified jump preview discontinuities, delayed crouch release and slow-speed foot sliding; each received a regression check and correction. Targeted re-review found no remaining issues in those fixes.

Native 30 fps review GIFs and six-pose sheets are in `artifacts/larry-3d-movement/index.html`. `tools/capture-larry-movement.ps1` captures the actual renderer; `tools/review_larry_movement.py` packages the untouched pixels using local Pillow. Walk, run, jump, crouch and mirrored native poses were visually inspected. Review framing was expanded to keep the entire jump silhouette visible. The gallery also includes a six-second live city demonstration, recorded with `tools/render_animation.gd` at 60 fps and packaged at 20 fps. The in-game jump and the updated Design Studio were visually inspected. GPU captures completed despite the existing external shader-cache permission warning; movie capture also reported low disk space but successfully produced all 360 frames. The exported GLB successfully reimports through Godot with all seven clips and the skeleton.

The preexisting staged and unstaged project work is preserved; no commits or index changes were made.

## Rework of all seven movements

The user clarified that the requested retry applies to all seven recently previewed movements. The sampler has been reauthored for each one, retaining the approved model and pixel density:

- Idle transfers weight farther between planted feet, with breathing, a delayed sleepy nod and a double blink.
- Walk has looser asymmetric foot lifts, a wider weight shift, shoulder twist and longer arm corrections.
- Run leans farther forward, drives bent arms more strongly and lifts the trailing heel higher, with a more active backpack.
- Jump uses an uneven knee tuck and different arm shapes, releasing into descent through the apex.
- Fall extends both legs on separate paths and changes the arms to brace for landing. Its review includes a downward root arc.
- Landing compresses quickly, rebounds gently and lets the head/backpack follow later. Stationary touchdown plants both feet immediately; moving touchdown compensates pelvis height so supporting feet remain reachable during the upper-body blend.
- Crouch sits lower and farther back, spreads the knees for balance and uses asymmetric arms. The review lowers, holds and stands; live input remains held until release.

`artifacts/larry-3d-movement/before-rework/` preserves the preceding sampler and seven GIFs. The updated gallery links each previous pass and includes `seven-reworked.gif`, a single labeled reel containing all seven new motions. Fixed arm lengths, more distinctive poses, complete crouch review, descent extension and early impact received regression checks. Independent review additionally caught and corrected stationary and moving touchdown support issues.

Final rework verification: **24,172 checks passed with zero failures** in `tools/test.ps1`. All seven native clips and mirrored poses were recaptured; the front crouch, side views, jump/fall/landing sequences, updated Design Studio and fresh 360-frame live city capture were inspected. The combined reel contains all seven clips across 18.63 seconds. Animation Studio's live hold/release crouch now uses the revised 3D motion, with regression coverage for visibility, the held low pose and prompt standing. Independent targeted re-review found no remaining issues. The refreshed GLB round-trip succeeds with 19 joints and exactly the seven expected animation names.

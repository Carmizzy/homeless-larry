# Scruffy Charm Larry — static 3D design

The user selected concept #4, confirmed an actual 3D character rendered side-on, and initially limited this pass to the design. This file records that design phase. The subsequent request to work on standard animations is implemented in [3d-animation-progress.md](3d-animation-progress.md); Larry now moves on his new 3D rig in the city and studios.

The subsequent retro arcade revision replaces flat-topped sleeves with continuous domed shoulders, slightly exaggerates palms and bare feet, strengthens denim blue against cream and olive, simplifies tiny details and uses matte toon shading. Selected main forms have inverted geometric contour shells; the dark outline also survives standard GLB export. The pre-arcade design is preserved in `artifacts/larry-scruffy-charm/before-arcade/`.

The requested pixel pass reduces the city's character viewport to 72×72, disables MSAA, and uses nearest-neighbor sampling for clean 2× pixels at the normal city camera scale. The design viewer puts its 3D stage in a separate 320×180 viewport, upscaled with nearest-neighbor sampling; labels remain at full resolution. Camera rotation and zoom continue to render the actual 3D geometry. The mesh/GLB is unchanged. The preceding smooth arcade presentation is preserved in `artifacts/larry-scruffy-charm/before-pixel/`.

Pixel-pass verification: all four native model captures and the city capture completed. `tools/test.ps1` was rerun after the renderer changes and passed all 2,401 checks with no failures.

The new character is volumetric geometry: a rounded adult face, heavy eyelids, large nose, swept shaggy black hair, bushy beard, loose ragged cream shirt, torn cuffed blue jeans, bare feet with modeled toes, and a rounded patched olive backpack. Clothing tears are openings in the mesh, with skin beneath them. The shirt includes subtle vertex-color wear. Matte materials and warm/cool lighting provide depth.

`characters/larry_scruffy_charm.gd` constructs the model with named body parts. `scenes/larry_scruffy_charm.tscn` is its native scene. `characters/larry_model_view.gd` renders it in an isolated transparent orthographic viewport and composites it into the existing city. Facing rotates the actual 3D model rather than mirroring a bitmap. The animation follow-up skins the same geometry and animates it in-game.

`Larry Design Studio.cmd` opens a dedicated 3D inspection scene with rotation, angle presets and zoom. `tools/capture-larry-design.ps1` saves four native angle views, and `tools/review_larry_design.py` assembles them without altering the rendered character. Review files live in `artifacts/larry-scruffy-charm/`.

`tools/export_larry_model.gd` exports the design to `assets/characters/larry/larry-scruffy-charm.glb`, scales drawing units to meters, and verifies the GLB by loading it back through Godot's glTF importer. The follow-up export now includes the new skeleton and seven standard movement clips.

The original staged and unstaged project work has been preserved. No commits were created over the existing staged changes.

Verification after the retro arcade revision: `tools/test.ps1` completed **2,401 checks with zero failures**, including finite geometry, above-pavement bounds, material surfaces, transparent world compositing and real geometry turning. The updated static model contains 166 mesh parts / 100,796 triangles, including portable geometric contours. Four native model views and a live city screenshot were captured successfully. The GLB round-trip importer returned success; no rigging or animation was added. Independent review of the original implementation caught viewport alpha blending and inherited opacity issues; both remain fixed. GPU captures produced only the pre-existing external shader-cache permission warning; the native renders completed.

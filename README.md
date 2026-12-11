# HomeLess Larry — Rustwater

An explorable, native PC environment preview. Ten connected, hand-authored street rooms form the city overworld. Each room has a fixed side-on camera, original layered 2D artwork, rain, damp pavement, environmental details to examine, and routes to neighboring streets.

The direction is a mixed 2D/3D style: Larry is now a real, lit 3D character rendered side-on over the existing layered 2D streets. The city retains its fine masonry and glass, recessed lit windows, warm practical lighting, soft reflections, and muted teal, brown, olive, amber, and purple palette.

## New Larry design

**Scruffy Charm** is the selected redesign: a rounded adult face, sleepy eyes, shaggy black hair, bushy beard, ripped cream T-shirt, torn cuffed blue jeans, bare feet and an olive backpack. His actual 3D model now has a new 19-bone skeleton and seven standard animations: unsteady idle, drunken walk, drunken run, jump ascent, falling, landing and crouch. These follow the live player controls and freeze with pause/map.

The retro arcade revision rounds his shoulder/sleeve caps, strengthens his blue denim and cream/olive palette, simplifies small surface details and adds matte toon lighting with a dark geometric contour. The contour is actual mesh geometry and also travels with the portable GLB.

Larry now uses crisp pixel rendering: his live city view renders at 88×88 with nearest-neighbor enlargement and no anti-aliasing. The extra transparent headroom keeps jump previews visible at the original one-pixel-per-world-unit density. Design Studio renders the actual 3D stage at 320×180 and enlarges it in sharp blocks while keeping the interface text clear. Rotation, zoom, lighting and mesh depth remain live 3D. Pixelation is a Godot presentation effect; the portable GLB retains the same underlying model.

Double-click **Larry Design Studio.cmd** to inspect the actual model. Select Rest design or a movement clip on the left. Drag or use left/right arrows to rotate, scroll to zoom, press **1 / 2 / 3 / 4** for front / three-quarter / side / back, **Space** to pause, **[ / ]** to step, **R** to replay/reset, and **Escape** to close.

- Native model scene: `scenes/larry_scruffy_charm.tscn`; editable procedural source: `characters/larry_scruffy_charm.gd`.
- Portable rigged model: `assets/characters/larry/larry-scruffy-charm.glb` (meter scale, approximately 1.8 m tall, 19 bones and seven baked skeletal clips).
- Native render review: `artifacts/larry-scruffy-charm/`, including four angles and the in-game screenshot.
- Standard 3D animation gallery: `artifacts/larry-3d-movement/index.html`, with native 30 fps GIFs and pose sheets. Regenerate with `tools/capture-larry-movement.ps1` and `tools/review_larry_movement.py`.
- All seven motions have been reworked with clearer weight shifts, asymmetric jump poses, extending descent, early landing impact and a full crouch/stand review cycle. `artifacts/larry-3d-movement/seven-reworked.gif` plays the complete set; the gallery links to the preceding pass for comparison.
- Regenerate angle captures with `tools/capture-larry-design.ps1`; regenerate the GLB with Godot's headless runner and `--script res://tools/export_larry_model.gd`.

**Animation Studio** displays the new 3D model for the seven standard movement selections. The remaining actions preserve the old 2D character as reference for later 3D animation work, including combat, interactions, bicycle actions and stumble recoveries.

This build contains the city environment and a character animation study. The sewer, parking lot, alleyway, park, and bus-station dungeon entrances are visible landmarks. Dungeon interiors, combat damage, alcohol, arrest consequences, inventory, bosses, and the second-city trip remain for the gameplay pass.

## Play

Double-click **Play Rustwater.cmd** in this folder. Press **Enter** on the title screen.

The local Godot 4.7.2 runner is already extracted under `.tools/godot/`. The launcher can also restore it from the existing Godot archive in the current Windows user's Downloads folder. This is a local preview launcher, not a standalone Steam release export.

If Windows asks how to open the `.cmd` file, run `tools/run.ps1` from PowerShell instead. The project can also be opened in Godot using `project.godot` or `tools/run.ps1 -Editor`.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Walk | A / D or left / right arrows | Left stick or D-pad |
| Jump | Space | A |
| Run | Hold Shift | Hold LB |
| Examine a detail / enter a marked passage | E, W, or up arrow | X |
| City map | Tab or M | Back / View |
| Pause / resume | Escape / Enter | Start / Menu |
| Toggle ambience | V | Keyboard V |
| Restart exploration | R while paused | Keyboard R |
| Quit | Q while paused, or close the window | Close the window |

Walk through the left/right edges of a room to reach its neighboring street. Marked **CUT THROUGH** passages connect the upper and lower rows of the street directory; stand nearby and press E / X. Open the map whenever you need your bearings. The map is a directory, not a teleport menu.

The camera never follows, rotates, zooms, or shakes. A short fade separates rooms. Small platforms and crates allow simple exploration jumps; most objects are decorative and intentionally do not block the sidewalk.

## Rustwater's streets

| North row | South row directly connected by passage |
| --- | --- |
| Last Stop — tired bus shelter and weekly rooms | Sump Street — old waterworks and sewer access |
| Tin Row — boarding houses and a closed pawnshop | Market Underpass — abandoned stalls beneath the road |
| Coinwash Corner — laundromat and late-night convenience store | Mercy Square — chained park gate and neglected civic frontage |
| The Cut — fire escapes and the alleyway entrance | Deadlight Arcade — shuttered amusements and a tattoo shop |
| Cinder Yard — auto yard and fenced parking lot | Rustwater Terminal — parked bus and closed departure hall |

Each row is connected east/west. All routes are reversible. There are two short environmental observations to discover in each room.

## Verification and tools

Run `tools/test.ps1` for the actual Godot headless tests. They validate the ten-room graph, all five landmarks, walking, jumping, real edge/passage transitions, fixed camera and world framing, pause/map behavior, destination handling, every exit's physical spawn clearance, out-of-bounds recovery, and animation state/pose transitions. The wrapper also rejects engine/script errors even if the assertion count itself is green.

The new 3D sampler solves fixed-length legs against planted feet, matches support travel to walk/run speed, blends start/stop and airborne motion, and adds delayed head/backpack sway and blinks. The old movements supply character and timing references. Decorative rain, steam, laundry, and light shimmer intentionally continue behind menus.

## Review Larry's animations

Double-click **Animation Studio.cmd**, or press **F2** in the city. Escape returns to the city, preserving the current room, position, facing, visited map, menu state, and mute setting. Opening the studio directly from its launcher returns to a fresh city.

The studio has twenty-seven selections: unsteady idle, drunken walk, drunken run, running stumble, back-and-forth stagger, drunken fall, two quick jabs, kick, dodge roll, crouch, jump, falling, landing, taking a hit, knockdown and recovery, trash rummage, green dumpster shop entry, manhole entry, arrest, hydrant checkpoint, cardboard box entry and cardboard box exit, bicycle riding, bicycle damage, bicycle wipeout, bicycle level win and the saved victory celebration. Standard movements display the animated 3D model; other entries retain the 2D reference and its synchronized props/contact anchors. Scroll the animation list with the mouse wheel; selecting with Up/Down also keeps the active row visible. The checkpoint action stays clothed and non-explicit. The cardboard shelter is Larry's intended starting and health-rest location in each city; health recovery and shelter spawning belong to the upcoming gameplay integration.

The following action notes describe the preserved 2D reference library. The taller character pass keeps Larry's approved head, pale skin, clothes and colors while extending his torso and legs. Arms and legs use fixed-length upper/lower segments in every action and locomotion pose. Each selection received two rendered refinement passes, including individual body hinges, planted feet, reachable grips, hand arcs and recoveries. The player's standing collision shape also fits the taller body.

The cardboard shelter adds a flap lift and crawl into bed. On exit, Larry stands too soon, stumbles forward, catches himself on one hand and staggers upright. The arrest's hands-up phase uses a wider shoulder arc with a delayed forearm lift; its approved handcuffing and escort remain unchanged.

The new walking and running cycles keep Larry visibly drunk: one leg lingers longer in support, his shoulders and head wobble over two strides, and his arms correct out of sync. Walking has double support and loose low arms; running pitches forward with bent arms and brief flight intervals. Planted feet track actual travel, and the same sampler drives the city and animation studio. Run-to-jump hand paths arc around the shoulders, with a smooth change at the jump apex. Every 25th grounded running footfall triggers a heavy forward near-fall, delayed arm catch, backward overcorrection and final wobble across 1.24 seconds. The count carries through stops, walking and jumps; map/pause freezes it. Select Running stumble in the studio for a short preview of that moment.

Every fifth stumble adds backward and forward corrective steps. Every 250th stumble makes Larry fall, pause on the pavement and stand back up; the fall takes priority over the fifth-stumble stagger. Those are stumble counts: the first stagger is at running step 125 and the first fall at step 6,250. The approved upper-body lurch leads into both special recoveries. Recovery travel moves the physical character through normal collisions, holds his original facing, and suspends ordinary input and footfall counting. Map/pause freezes it; forced hit, knockdown or arrest actions can interrupt it. The studio's Back-and-forth stagger and Drunken fall clips preview the milestones directly.

The bicycle set prepares Larry for a planned obstacle dungeon: a seamless drunken pedalling loop, a mounted damage flinch that returns to riding, and a wipeout that separates Larry from the bicycle and leaves both down. Wheel, crank, handlebar, pedal and saddle geometry share the rider's contact rig. The worn bicycle is original layered code art. The bicycle level win brakes to a stop, plants one bare foot, takes a low step down onto the near pavement and shuffles into a planted stance. Larry steadies his drunken wobble with his left hand on the saddle and celebrates with his right hand. The original fist-pump, hop and landing celebration is preserved separately as Victory celebration (saved) for a later level. These are animation assets; the bike dungeon, its damage thresholds and the level-win trigger will be connected when their gameplay is built.

| Studio control | Action |
| --- | --- |
| Up / Down or click a clip | Select an animation |
| Mouse wheel over animation list | Scroll the available clips |
| Space | Pause / play |
| Left / Right | Step backward / forward by 1/60 second |
| Click the progress bar | Scrub the selected clip |
| R | Replay |
| F | Flip Larry and the interaction props |
| T | Cycle normal, quarter and half speed |
| A | Autoplay the whole set |
| J, K, L | Try the real jab, kick and roll controller |
| Hold S | Hold crouch; releasing returns to standing |
| Escape | Return to the city |

In the city, **J** requests one jab; a second quick press buffers the second jab, and extra presses cannot add a third. **K** kicks, **L** rolls, and **S / Down** crouches. Controller mappings: Y punches, B kicks, RB rolls and D-pad Down crouches. The roll moves the real player along the pavement using collision checks. The in-city jump remains responsive, variable-height physics with the updated ascent, descent and landing artwork.

The action controller supports hit, knockdown, arrest, and interaction triggers through `Larry.play_action(name)` and reports `action_finished`. Damage detection, invulnerability, lower crouch collision shapes, inventory changes, actual shop/sewer transitions, arrest penalties and checkpoint saving are not connected in this animation pass.

Open `artifacts/larry-actions/index.html` for the individual looping GIFs, six-pose sheets, a complete animated reel and the overview sheet. These are captured from the native renderer at 24 frames per second, with walk, run and all three running-stumble variants at 48 to retain their short footwork and flight intervals. Use `tools/capture-actions.ps1` to regenerate them; it also checks entry, roll and knockdown captures for body parts below the street. Review packaging uses the existing bundled Python/Pillow runtime, or pass `-Python` with a compatible executable.

The taller revision is also preserved in `artifacts/larry-actions-taller/`. Its previous proportion pass is in `artifacts/larry-actions-tall-pass-1/`, and the original short character's gallery is in `artifacts/larry-actions-before-tall/`. `artifacts/larry-height-comparison.png` compares both native sprites at identical scale. `tools/audit_pose_rig.gd` densely measures bone lengths, hand/foot reach and joint continuity across every action and locomotion clip; the full suite includes regression checks for all action clips.

Run `tools/capture.ps1` for rendered screenshots of all rooms. It opens temporary hidden capture windows and exits each one automatically. `tools/capture.ps1 -Rooms last_stop -View map` captures the map; use `-View title` for the title screen. Generate the ten-room contact sheet with:

```powershell
& ./.tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --log-file "$((Get-Location).Path)/artifacts/contact.log" --script res://tools/contact_sheet.gd
```

Screenshots and logs are in `artifacts/`. Source files are under `city/`. Rendering uses Godot's Compatibility renderer at a native 1280×720 drawing surface; a fixed 2× camera frames the same 640×360 world-unit room. Finer half-unit artwork adds detail within that fixed room framing. The default window is 1280×720.

`artifacts/rustwater-animation.gif` is a six-second review loop recorded from the actual game renderer. `tools/render_animation.gd` scripts its walk/hurry/jump/turn demonstration; `tools/review_animation.py` derives the GIF and pose sheet from Godot's MJPEG AVI capture using Pillow. These are review tools, not game runtime dependencies.

Keyboard input and rendered views are tested. Controller actions are mapped but have not been tested with a physical controller. Generated rain ambience runs locally; listening and mix approval remain for the user's review. During sandboxed GPU captures, the engine may report that it cannot create its external shader cache; rendering still completes. Normal local play can create that cache using the user's ordinary application permissions.

No external asset services, accounts, engine installation, or Steam account changes are required. See `assets/PROVENANCE.md` for asset origins.

# Taller Larry refinement progress

Plan: docs/superpowers/plans/2026-11-12-taller-larry-refinement.md

Both refinement passes are complete. The original gallery is preserved at artifacts/larry-actions-before-tall, the first taller pass at artifacts/larry-actions-tall-pass-1, and the finished second pass at artifacts/larry-actions-taller. The default artifacts/larry-actions gallery also contains the finished revision.

| Clip | Pass 1: new proportions / bone constraints | Pass 2: individual motion refinement |
| --- | --- | --- |
| Idle | captured | Reduced sway, counter-moving pelvis, planted feet, common loop seam |
| Two jabs | captured | Shoulder drive, higher guard, torso twist on second jab, shared chain seam |
| Kick | captured | Hip drive, chamber and recoil, planted rear foot, fixed reach |
| Dodge roll | captured | Hinged tuck, smooth full revolution, rear ankle arcs around hip |
| Crouch | captured | Hips sit behind planted feet, torso hinge, knees stay above ground |
| Jump | captured | Compression, tucked ascent, continuous parabola, extension before contact |
| Landing | captured | Contact/compression/rebound, delayed pack settle, reachable hands |
| Hit | captured | Immediate head recoil, guarded torso flinch, uneven foot recovery |
| Knockdown | captured | Grounded prone hold, planted hand brace, earlier release to stand |
| Rummage | captured | Alternating approach steps, two plunges, rim brace, inspection hold |
| Dumpster entry | captured | Reachable lid grip, rim handoff arc, earlier climb, foreground mask |
| Manhole entry | captured | Waist hinge, cover grip, rim brace, alternating ladder feet |
| Arrest | captured | Hands raised/lowered around shoulders, cuff hold, planted escort shuffle |
| Hydrant | captured | Planted stance, waist-aligned stream, shake, alternating exit steps |

Every row above has been captured in both passes and visually inspected. Pass two has 813 native frames across fourteen selections, plus a left-facing still for every selection, individual GIFs, six-pose sheets, enlarged limb sheets, an overview and the complete reel. Native captures of the roll and hydrant were refreshed after the final contact fixes.

The dense rig audit samples 4,579 poses and measures 36,632 bone segments. All segment errors are below 0.000005 world units. Per-action regression checks verify hand and foot targets remain reachable and joints do not change bend solutions abruptly. Initial tests caught the old target/bone mismatch; subsequent checks caught and corrected shoulder crossings, a knee-axis singularity, and overextended foot plants. Pose authoring moves the body to reach contacts instead of letting the solver hide bad targets.

## Final review and evidence

- The mathematical solver independently passed 661 checks. The final integrated suite passes **1,435 checks, zero failures**; this includes physical city traversal, the action controller and studio, constant segment lengths, reachable targets, joint continuity and five world-space planted-foot regressions.
- Five native pixel checks pass: roll entry and recovery knee clearance, below the dumpster, the dumpster wheel gap and prone ground clearance. Each reports zero actor pixels in the forbidden street region. Roll checks first found 45 entry pixels and 22 recovery pixels; small authored lift arcs resolve both. A further scan of all 31 roll frames also reports zero actor pixels below the street margin.
- An independent reviewer checked the new source and the native arrest frame. Their two additional findings—sliding shop/sewer approach feet and the undersized, sliding officer—are fixed. Final complete pose sheets and mirrored contact captures were inspected by the implementer. No additional independent full-gallery review is claimed.
- Distance-based approach steps now hold the planted foot in world space. Dense independent audits cover 1,001 timeline samples per entry; grip and foot errors stay within floating-point precision. A new planted-foot regression caught a small hydrant handoff snap; it failed before the fix and passes after the stance was held through the step transition.
- Native review media preserves 24fps timing, including short jab contact frames and recovery holds. Both gallery copies have fourteen valid clips and 44 valid local links. All 813 native frame files and the mirrored stills were checked for file integrity. The close combat preview preserves full native attack cycles at normal speed.
- `artifacts/larry-height-comparison.png` aligns the old and taller native sprites at the same 6× scale. `artifacts/larry-combat-preview.gif` shows the retained jab/kick feel up close. The native studio remains available through Animation Studio.cmd or F2 in the city.

All changes remain local. This pass connects animation geometry and preview interactions; gameplay consequences, loot, jail penalties, shop inventory and checkpoint saving retain their previously deferred scope.

## Review adjustment: arrest facing and closer checkpoint

Larry now turns away from the approaching officer before the cuffs close, then shuffles left with the officer behind him. The character's body turn is separate from his root movement and the surrounding props. Character art, cuffs, officer grip and world-space foot checks use one shared transform; the cuff connector joins both transformed wrists. Both mirrored stage directions are checked.

For the checkpoint, Larry takes two short steps six world units closer to the hydrant and holds that position during the stream. The stream starts at his moved waist with the root offset applied once, and retains its fixed endpoint on the hydrant. His exit steps remain planted.

Verification: **1,479 checks pass**, including 44 focused staging assertions. All fourteen clips were recaptured after the shared renderer adjustment; 36 unrelated review PNGs remain byte-identical. All five native street-clearance checks pass. A fresh independent review found no important issue; its minor cuff-connector detail was corrected and the arrest recaptured. The mirrored arrest still now samples the cuffed escort rather than the earlier hands-up beat. Both gallery copies and the complete reel are refreshed.

November 13 follow-up: hands-up motion was refined again while preserving every approved cuff/escort frame. Cardboard shelter entry and a drunken stumbling exit expand the studio to sixteen clips. See `docs/shelter-animation-progress.md` for the latest 1,558-check verification and delivery record.

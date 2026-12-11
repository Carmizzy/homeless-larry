# Larry action animation progress

Plan: docs/superpowers/plans/2026-11-12-larry-action-animations.md

Authorization: user explicitly requested the complete set, then asked us to continue between clips while they sleep. No per-clip approval gate.

Status: complete and ready for the user's animation review.

Follow-up: the taller character revision is complete. See `docs/taller-animation-progress.md` for its two rendered refinement passes and current verification. Counts and review findings below describe the original animation implementation.

Pre-flight interfaces: action controller composes the existing locomotion dictionary; renderer accepts optional extra pose fields; both actual player and studio use those interfaces. Interaction previews do not mutate future game state.

Completion evidence and review findings will be recorded below as they are verified.

- Task 1: complete. Test-first resource requirement failed, then 636 checks passed. Controller enforces two jabs, bounded input, priority interrupts, deterministic completion, crouch holding and reset. Every clip sampled across 21 timeline points.
- Task 2: complete. Actual-player trigger test failed before integration; after integration 652 checks passed. Punch, kick, roll and crouch are callable; map freezes the active action; roll moves the collision body 80 world units; grounded attacks are rejected in midair.
- Added user requests during implementation: dodge roll, crouch, and a swaying drunk idle with planted feet. Native studio includes all three.
- Task 3: complete. Fourteen studio selections, quarter/half/normal speed, pause, 1/60-second frame stepping, replay, scrub, facing flip, autoplay, and live J/K/L/S controls. The independent gallery, per-clip GIFs, six-pose sheets, overview and full reel are in `artifacts/larry-actions/`.
- Task 4: complete. Final full native test suite: **712 checks, 0 failures**. End-to-end `tools/capture-actions.ps1` completed all fourteen native captures and packaged every review artifact. Three native pixel checks pass for the dumpster's floor/base mask and the prone ground contact. Native studio smoke launch succeeded. `git diff --check` found no whitespace errors.

## Fresh review and refinement

A fresh independent reviewer inspected the controller, integration, studio and actual rendered pose sheets. No critical failures were found. All five important findings were fixed:

1. Jab one returned to rest before jab two, snapping the hands. A queued first jab now retains the shared guard pose; both hands are continuous at the seam. Regression assertions failed before the fix and pass afterward.
2. Held crouch did not resume after another live action. The controller now reconciles the held state when actions complete, including rolling out of crouch. Both regressions observed RED then GREEN.
3. Descending feet escaped beneath the dumpster. The foreground now masks from the body base through the ground before drawing the wheels. Native checks caught both below-street and base-gap pixels before the fixes and report zero afterward. Prone height also accounts for Larry's backpack. Ground shadows are intentionally allowed by the pixel check; their RGB values were inspected separately.
4. Lifting hands lost contact with the lid/cover. Props and character now use shared geometry anchors, blend into the grip, release deliberately and brace on the rim. Tests verify the moving hand contact at three points in each entry.
5. F2 destroyed exploration progress on return. A transient in-memory scene context preserves room, position, facing, visited streets, menu state and mute preference, then consumes itself. No save system was added. Regression tests failed before the fix and pass afterward.

The review's optional rummage discontinuity was also smoothed as part of the requested animation refinement; its settling regression failed before the change and passes. The idle, breathing and head-sway curves now share a 5.6-second loop boundary, verified at the seam. The review overview preserves the entire stage so the jump apex and opened dumpster lid remain visible.

No important findings remain open. No additional review was dispatched after the fixes; regression tests, native captures and direct visual inspection verify the changes.

## Scope and delivery

The user authorized animation work; damage/loot, shop inventories, sewer transitions, jail penalties, invulnerability, smaller crouch collision shapes and checkpoint persistence remain the next gameplay phase. The native jump retains variable-height physics; the studio provides an authored timing study of the updated poses. The hydrant clip remains clothed and non-explicit. Controller mappings exist but still need physical hardware testing.

All changes are local. No release, Steam action, remote push or invented Git author identity was used. Review files are deliberately generated artifacts rather than runtime dependencies.

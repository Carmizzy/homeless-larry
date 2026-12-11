# Larry Seven-Motion Rework Plan

**Goal:** Rework all seven recently previewed animations on the approved pixelated 3D Larry: idle, walk, run, jump, fall, land and crouch.

**Architecture:** Keep the existing 19-bone rig, model and physics integration. Reauthor the movement sampler with distinct silhouettes, stronger weight transfer, asymmetric arms and legs, an extending descent, a fast landing impact with delayed head/backpack response, and a complete crouch review cycle. Preserve fixed limb lengths, planted supports, speed matching and menu freezing. Both studios and the GLB use the revised poses.

**Scope clarification:** The user explicitly clarified that “all” means these seven motions and requested all seven be reworked. The older action library is outside this revision.

## Tasks

- [x] Add failing checks for distinct ascent/descent, early landing compression, lower crouch and full crouch cycle, clearer idle weight shifts, and fixed arm lengths.
- [x] Reauthor all seven motions, maintaining contact, speed, loop and live-controller contracts.
- [x] Capture all seven from the actual renderer, inspect native sheets and mirrored silhouettes, refine and generate a complete seven-motion reel/gallery.
- [x] Verify the live game, both studios, full test suite and seven-clip GLB. Independently review and document the rework.

Prior source and seven GIFs are preserved in `artifacts/larry-3d-movement/before-rework/`. Preserve unrelated project changes and the existing Git index.

Completed: all seven motions reworked and rendered, with a complete reel and per-clip comparison links. Full suite: 24,172 checks, zero failures. GLB: 19-joint skin and seven expected clips, successful Godot reimport. Stationary/moving touchdown and studio live-crouch review findings were resolved with red/green regression tests; targeted independent re-review is clear.

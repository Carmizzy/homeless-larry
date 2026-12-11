# Environment progress — 2026-11-11

Plan: docs/superpowers/plans/2026-11-11-rustwater-environment.md

User authorized autonomous environment work, ten rooms, fixed camera; gameplay design approvals deferred.

Ruling: Work in the initial checkout on a feature branch; an isolated worktree needs an initial commit and author identity, neither exists. Preserve the staged design and do not invent a Git identity. Cost if wrong: branch isolation is weaker until the first commit.

Ruling: Ten rooms refer to the interconnected city overworld for this environment phase; five dungeon entrances are landmarks, with interiors reserved for later approval. This follows the latest environment-first scope and preserves the six-zone full-demo design.

Ruling: Fixed camera means a stationary side-on view per room with no tracking or rotation. Basic walk/jump controls are necessary to explore the environment.

Pre-flight: room data feeds renderer and navigation; all agree on 640×360 logical room bounds and destination exit spawn positions. Tests use these same public interfaces.

## Verified implementation

- Task 1 complete: Godot 4.7.2 extracted from the existing local archive; ten authored rooms, two-row looping street graph, five dungeon landmarks. Initial missing-catalog check failed as expected; graph implementation then passed 142 checks.
- Task 2 complete: original pixel lettering, building/prop art, ten authored compositions, character art, rain, steam, puddle activity, neon flicker, and locally synthesized ambience. All ten rooms rendered with the actual Compatibility renderer and inspected in a contact sheet.
- Task 3 complete: native movement/jumping, fixed camera, geometry, room fades, map, environmental observations, keyboard/controller bindings, and focus/pause handling. Initial missing-scene integration check failed; implemented scene passed. Physical spawn testing caught two Mercy Square entrance overlaps; relocated the crate and all 26 directional exit spawns passed.
- Task 4 complete: title/pause/map screens, local Windows launcher, controls/provenance notes, screenshots, and fresh independent review.

## Final review and fixes

Reviewer: environment_code_review, fresh context, read-only source review and independent rerun of the headless suite. No blocking reachability, camera, launcher, or scope issue was found.

Final: Ruling: Reviewer graded continued player movement behind pause/map as low priority. Treat it as an important functional defect because a pause should preserve location; fixed it before delivery. Cost if left unfixed: Larry could land or slide while the player was reading the map.

Final: fixed pause/map/focus-loss movement — three regression checks failed first, then player physics was suspended and buffered jumps cleared while movement is disabled. Vertical momentum is preserved for resume; the jump test allows the full jump to land rather than assuming early jump release during a paused frame. Final suite: 221 checks, zero failures.

Final: launcher now waits for its owned native game process and propagates its exit code. Verified through the actual `Play Rustwater.cmd -SmokeTest` path, with GPU initialization and successful exit. This also prevents the command harness from prematurely cleaning up a still-starting child process.

Final: Ruling: Review deferred physical controller behavior, audible mix quality, subjective visual approval, standalone export, and dungeon/gameplay systems. These remain for hardware/user review and later development; no claim of physical controller testing, audio listening, Steam export, or full-demo completion is made. The current deliverable is a local environment preview with an already available engine runner.

Final: minor (deferred): sandboxed GPU launches report inability to create the external user-data shader cache. Rendering and captures succeed. Do not broaden filesystem access merely to create an optional cache; ordinary user launches can use normal application permissions.

Git: work is saved locally on `codex/rustwater-environment`. A commit is pending because the repository has no author identity; no identity or global configuration was invented or changed. Preserve the earlier design document and all new source files.

## Verification commands

- `tools/test.ps1`: 221 checks, zero failures, clean headless output.
- `Play Rustwater.cmd -SmokeTest`: exit 0 after native GPU startup and 90 frames.
- `tools/capture.ps1`: one rendered PNG per city room; offscreen owned processes exit automatically.
- `Godot --headless --script res://tools/contact_sheet.gd`: ten-room contact sheet generated successfully.
- Title, map, and pause screenshots inspected separately for layout and legibility.

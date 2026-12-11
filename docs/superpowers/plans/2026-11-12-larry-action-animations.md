# Larry Action Animations Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task by task. User explicitly authorized continued work and deferred individual reviews until morning.

**Goal:** A polished, reviewable animation set using Larry's approved design.

**Architecture:** Preserve locomotion; add a bounded action controller and keyframed pose library, extend the procedural sprite rig, then add a native studio and capture tools. Pose composition shares one API between actual Larry and studio renders.

**Tech Stack:** Godot 4.7.2, GDScript, existing local Python/Pillow for review media.

**Spec:** docs/superpowers/specs/2026-11-12-larry-action-animations.md

## Global Constraints

- Preserve the approved pale character, clothing, backpack, and fixed camera.
- Base punch allows at most two quick jabs; each press requests one jab.
- Hydrant action stays clothed and non-explicit.
- Work is animation only; future gameplay systems remain deferred.
- Keep all ten city rooms and existing menu/focus freeze behavior.

## Review Focus

- Input spam must not grow an unlimited jab queue or bypass second-jab recovery.
- A hit, knockdown, or arrest interrupts an interaction cleanly; ordinary attacks do not.
- Every action and facing must return valid finite poses, including boundary times and large delta updates.
- Pausing/freezing must not consume an action or move its visual root.
- Props must conceal entry poses correctly without clipping hands or head during approach.

### Task 1: Action timing and poses

Files: city/action_animation.gd, city/action_poses.gd, tests/test_actions.gd, tests/test_city.gd.

Interface: request(name: String) -> bool; advance(delta: float); reset(); sample(base: Dictionary) -> Dictionary; action, elapsed, completed, is_busy(). Clip metadata in action_poses.gd: CLIPS, duration(name), pose(name, normalized_time).

- [x] Write failing behavioral tests for bounded jab buffering, interruption, completion, reset, all clip samples, and large delta behavior; observe RED.
- [x] Implement deterministic authored poses with anticipation/contact/recovery and controller; observe GREEN.

### Task 2: Articulated sprite and city controls

Files: city/larry_visual.gd, city/larry.gd, city/animation_pose.gd, city/main.gd, city/ui.gd.

Interface: existing Visual.draw gains an optional pose dictionary; Visual.draw_pose(c, facing, pose) renders the composed pose. Larry.play_action(name) exposes the callable animation trigger; J and K animate punch/kick in the city. F2 opens studio.

- [x] Test actual player actions, grounded gating, animation freeze, and recovery to locomotion; observe RED.
- [x] Extend knees/arms/root transforms, tune jump/land articulation, integrate animation triggers; observe GREEN.

### Task 3: Native animation studio and capture

Files: city/animation_studio.gd, city/action_props.gd, scenes/animation_studio.tscn, tools/run.ps1, Animation Studio.cmd, tools/capture_actions.gd, tools/review_actions.py.

- [x] Implement clip selection and controls using the same controller and sprite, with synchronized props and a live jab input mode.
- [x] Capture native frames and generate individual GIFs, combined reel, and pose sheet.
- [x] Inspect contacts, entry masks, landing, bare feet, and both facings; refine any observed problems.

### Task 4: Final verification and review

- [x] Run full suite and native capture/smoke checks; inspect logs and media.
- [x] Obtain a fresh code review under superpowers:requesting-code-review; fix important findings and verify.
- [x] Update README and animation progress with controls, artifacts, implementation scope, and review status. No push, release, or invented Git author identity.

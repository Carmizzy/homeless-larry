# Rustwater Visual Polish Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans. The user explicitly requested two successive polish passes; continue without additional approval gates within this visual scope.

**Goal:** Give the ten-room city a richer 32-bit-era 2D presentation while preserving its muted teal, brown, olive, amber, and purple palette.

**Architecture:** Preserve room geometry, movement, and fixed camera. Add a higher-detail art layer, refined character rendering, and screen-space atmospheric presentation. Visual work is verified through actual GPU captures; the existing behavioral suite guards exploration and framing.

**Tech stack:** Existing Godot 4.7.2 project, native GDScript artwork, Compatibility renderer. Interpret '32-bit' as the visual era, retaining side-on 2D exploration.

**Spec:** Latest user requests: 'Give it a bit more polish. I think my mind wants a 32-bit game. I like the colorscheme tho' and 'When you finish, give it another coat of polish.' Existing fixed-camera and environment-only scope remain binding.

## Constraints and review focus

- Retain ten rooms, topology, five dungeon entrance landmarks, physics, collisions, and fixed side-on framing.
- Retain the approved palette; enrich shading and material texture rather than replacing its hues.
- No combat, survival meters, inventory, dungeon interiors, or Steam publication.
- Preserve stable camera framing with a denser drawing surface. Do not make high-resolution art change the visible world bounds or hitboxes.
- Atmospheric effects must leave Larry, exit markers, and interactive signs legible.
- Every room receives the shared treatment; distinctive environmental set pieces must remain recognizable.

## Pass one: 32-bit-era art direction

- [x] Preserve a before image; add a real-scene framing assertion to the existing integration suite.
- [x] Add `city/detail_art.gd`: richer facade materials, recessed windows, roof hardware, beveled storefronts, dimensional street furniture, and dense authored material wear, using half-unit geometry for finer screen detail.
- [x] Refine Larry's original artwork and animation with shading, readable silhouette, articulated limbs, coat and backpack details; keep the exploration hitbox intact.
- [x] Adjust native drawing density and fixed camera zoom together so visible room bounds stay 640×360 world units.
- [x] Render representative rooms, inspect at native size, and run the full behavioral suite.

## Pass two: finishing treatment

- [x] Inspect pass-one captures and target the remaining weak spots.
- [x] Refine atmosphere, warm practical lights, damp reflections, steam, rain, room-specific foreground detail, and entrance readability. Keep UI unaffected by world lighting.
- [x] Refine title/map/inspection presentation and check text margins, visual weight, and signs across every room.
- [x] Capture all ten final rooms, regenerate the contact sheet, and inspect title/map/gameplay views.
- [x] Run all behavioral tests and native launcher smoke test. Fresh independent review checks scope, camera, assets, input, and runtime errors. Record remaining hardware-only checks honestly.

## Final animation pass — added at the user's request

- [x] Add a separate animation-pose controller with grounded walk/hurry cycles, stationary idle feet, breathing/blinks, ascent/descent poses, brief landing compression, and secondary coat/pack motion.
- [x] Drive gait timing from actual movement speed and preserve pause/focus-loss animation freezing. Do not change movement physics or collision dimensions.
- [x] Refine pigeons, hanging laundry, steam, and rain timing so the environment no longer advances in coarse integer-pixel steps.
- [x] Verify animation-state transitions and planted idle feet in tests, inspect a rendered animation sample, then rerun final room captures and the full suite.

## Verification commands

`tools/test.ps1`, `Play Rustwater.cmd -SmokeTest`, `tools/capture.ps1`, and the existing contact-sheet generator. Preserve all source locally on the existing feature branch; Git author configuration remains deferred.

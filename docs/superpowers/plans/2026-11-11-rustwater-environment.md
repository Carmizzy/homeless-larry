# Rustwater Environment Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking. User explicitly authorized autonomous environment construction now and deferred gameplay approvals until later; do not pause for plan approval.

**Goal:** Deliver an explorable, atmospheric ten-room Rustwater city environment with a fixed side-on camera per room.

**Architecture:** A native Godot scene draws original low-resolution pixel artwork, authored room layouts, and environmental animation. Separate room data, rendering, movement, and UI make future gameplay possible without implementing combat or survival now.

**Tech Stack:** Godot 4.7.2 (downloaded archive available locally; verify executable), GDScript, Compatibility renderer, 640×360 base viewport, Windows PC.

**Spec:** `docs/superpowers/specs/2026-11-11-homeless-larry-demo-design.md`, narrowed by the user's latest instructions: build ONLY the city environment first, ten explorable rooms, fixed camera; review other systems later.

## Global Constraints

- Ten playable city-overworld rooms; the five dungeon interiors remain outside this phase.
- Fixed side-on room camera: no following, rotation, zoom, or shake. Neighbor transitions snap under a short fade.
- Include landmarks for sewer, parking-lot, alleyway, park, and bus-station dungeon entrances.
- Original dirty, small-city pixel artwork; layered skyline, weather, signage, trash, interiors seen through windows, and ambient activity.
- Basic movement is an exploration aid, not the combat implementation. No alcohol, lives, arrests, currency, inventory, boss, or travel logic in this phase.
- User requested no further approval interruptions tonight. Execute in place on a feature branch; no initial Git commit exists and the Git author identity is unconfigured. Do not invent an identity or alter global configuration.

## Review Focus

- Every room must be reachable and its exits reversible; test graph connectivity and paired destinations.
- A transition must spawn Larry on supported ground inside the destination room, not embedded in scenery; test spawn support and boundaries.
- Camera must remain fixed while Larry moves; exercise with real Godot scene tests.
- Collision and decoration must stay separate so prominent scenery does not silently block a route; test traversal geometry and walkable ground.
- Pause/map controls must release correctly after focus loss and room changes; cover input and scene lifetime in the integration smoke test.

## Files and interfaces

- `project.godot`, `scenes/main.tscn`: native project and startup scene.
- `city/room_catalog.gd`: static `rooms() -> Array[Dictionary]` and `room(id: String) -> Dictionary`, 10 authored room descriptions with `id`, `name`, `subtitle`, `grid`, `palette`, `buildings`, `props`, `platforms`, `exits`, `landmark`, `inspect`.
- `city/city_renderer.gd`: `configure(room: Dictionary) -> void`; original deterministic pixel scenery, weather, layered rendering.
- `city/pixel_art.gd`: shared palette, prop and building rendering helpers. `city/larry.gd`: exploration movement and small original animated character.
- `city/main.gd`: room transitions, state, title/pause/map/inspection, keyboard/controller bindings, fixed camera.
- `city/ambience.gd`: optional locally synthesized rain and low atmospheric sounds, mute control.
- `tests/test_city.gd`: headless room-data and actual-scene integration tests.
- `tools/run.ps1`, `tools/test.ps1`, `Play Rustwater.cmd`: discover local engine and run without installation or PATH edits.
- `README.md`, `assets/PROVENANCE.md`, `docs/environment-progress.md`: controls, scope, art provenance, verified results.
- `.tools/`, `.godot/`, `builds/`, `artifacts/` ignored; tools extracted locally from the existing archive only.

### Task 1: Room graph and native startup

- [x] Write `tests/test_city.gd` with assertions for exactly 10 unique rooms, all reachable from `last_stop`, all destinations existing, reversible exits, five dungeon landmarks, in-bounds supported spawn positions. Run headlessly and observe missing-catalog failure.
- [x] Extract existing Godot archive under `.tools/godot`, verify version, create project configuration and `RoomCatalog.rooms()` / `room(id)`.
- [x] Author ten distinct connected rooms: Last Stop, Tin Row, Coinwash Corner, The Cut, Cinder Yard, Sump Street, Market Underpass, Mercy Square, Deadlight Arcade, Rustwater Terminal.
- [x] Run `tools/test.ps1`; expected graph checks pass. Record outcome in progress ledger.

### Task 2: Original environment art

- [x] Implement deterministic per-room scenery: varied building facades, layered skyline, worn pavement, puddles, poles, wires, pipes, fences, refuse, parked vehicles, shop windows, readable signage, distinct dungeon landmarks.
- [x] Make all ten rooms visually distinct using authored building/prop placement and palette accents, with shared Rustwater identity.
- [x] Add rain, steam, neon flicker, water reflections, and pigeons as environmental activity; create render captures for inspection. Art is verified visually rather than by tests that mirror drawing code.

### Task 3: Exploration and fixed-camera navigation

- [x] Extend scene tests to assert fixed camera position across player movement, reversible room change, in-bounds recovery, scene startup, and pause/map close behavior.
- [x] Implement `Larry` exploration physics, collision geometry, and stateful facing/idle/walk/jump animation. Bind keyboard and controller actions.
- [x] Implement doorway and street-edge transitions with supported spawn positions and a short fade; camera remains static in each room.
- [x] Add an exploration map showing ten rooms, current location, visited rooms, and landmark connections. Add brief inspectable environmental details.
- [x] Run the full headless suite and actual scene smoke test; expected zero script errors and zero failed checks.

### Task 4: Presentation and review delivery

- [x] Add a polished title, compact room-name overlay, controls/help, audio toggle, pause/restart/quit, and clear environment-preview designation.
- [x] Add portable launch scripts, source/asset provenance, and controls. A local engine launcher is sufficient if matching export templates are unavailable; report standalone-export status honestly.
- [x] Render and inspect all ten rooms; verify no clipped UI, obstructed exits, invisible actor, or inconsistent camera framing. Produce a contact sheet and an overview image for review.
- [x] Fresh reviewer checks source and tests for reachability, collisions, camera invariants, and scope. Fix substantive defects and rerun verification.
- [x] Record verified commands and deliver the local playable environment with screenshots. Defer gameplay implementation and creative approval to the user's return.

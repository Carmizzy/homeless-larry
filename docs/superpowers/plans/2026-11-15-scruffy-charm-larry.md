# Scruffy Charm Larry Implementation Plan

**Goal:** Replace the live Larry artwork with the user's selected #4 Scruffy Charm design.

**Architecture:** Build an actual static 3D character with sculpted procedural meshes, matte materials and studio lighting. Composite a transparent orthographic 3D viewport into the side-scrolling world. Provide a standalone 3D scene and an interactive design viewer. Latest user scope: focus only on design; animation and rigging are deferred. Leave the old animation studio as a movement reference.

**Tech Stack:** Existing Godot 4.7.2, GDScript, native renderer and local Pillow review packaging.

**Design:** The approved concept is `artifacts/larry-redesign-options/04-scruffy-charm.png`. Recognizable features: rounded adult face, heavy sleepy eyelids, large nose, shaggy black hair, rounded bushy beard, pale skin, ripped cream T-shirt, torn cuffed blue jeans, larger bare feet and rounded olive backpack. Use real mesh depth and lighting in a mixed 2D/3D presentation.

## Tasks

- [x] Build the standalone 3D character and transparent viewport bridge; connect the city to the new static design and add a design viewer.
- [x] Capture the native model from multiple angles and live city; inspect and refine the design as needed.
- [x] Run the existing Godot suite and validate real mesh geometry, material setup, transparent rendering and both facings.
- [x] Update provenance and documentation; save a preview alongside the model captures.

## Review focus

Sleepy eye remains legible at gameplay scale; bushy beard clears shoulder/neck naturally; hands and bare feet have deliberate static anatomy; transparent 3D compositing retains a clean silhouette; model reads from front, back and side. Animation, skinning and action matching are explicitly deferred.

## Execution decisions

User selected the concept and explicitly requested its in-game implementation. Proceed in the current populated project without another approval gate. Keep unrelated staged and unstaged work intact. This is a reversible artwork change; use native rendered evidence and the existing behavior tests rather than new tests that mirror drawing commands. Do not create commits over the user's existing staged work.

## Verified result

Final native suite after the requested retro arcade revision: **2,401 checks, 0 failures**. The static design contains 166 mesh parts and 100,796 triangles, including geometric ink contours. Native front, three-quarter, side, back and live-city captures completed. The GLB exports and reloads through Godot successfully. No skeleton or animation clips were added. The requested rounded shoulders use domed sleeve profiles rather than flat cylinder caps. Independent review of the original implementation identified two compositing/opacity issues; both were corrected before verification.

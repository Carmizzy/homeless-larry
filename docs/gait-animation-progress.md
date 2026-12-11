# Drunken gait rebuild — November 13, 2026

This replaces the first walking/running pass after the user rejected its janky motion. That version combined frantic cadence, overly wide steps, extreme knee folding and a reach correction that repeatedly dropped Larry into a squat. Fixed bone lengths alone did not establish visual quality.

The rebuilt walk uses a two-thirds-second full stride at 48 world units per second; the run uses a half-second stride at 96. The player, preview and gait controller share these speeds, so the slower cadence does not introduce foot sliding. Shift doubles walking speed. Jump physics and action timing are preserved.

Feet follow compact, bounded recovery arcs around their own hips. Authored pelvis height varies only 0.4 units walking and 0.8 running, with no reach-driven vertical correction. The rejected pass varied by 2.89 and 4.95 units respectively. Drunkenness remains in uneven support timing, gentle two-stride shoulder corrections, head lag and backpack follow-through.

Walking uses low relaxed arms and low foot clearance. Running gives the arm a controlled backswing past the hip and lifts the heel early while it is still behind Larry, reducing the previous stiff forearms and marching knee. Feet rotate modestly in recovery and return flat for support. Explicit support-phase metadata distinguishes actual plants from toes skimming close to the ground before touchdown.

Eight new visual-quality checks rejected the old version and pass on the rebuild: stable height, limited knee folding and smooth joint motion at the actual 60 Hz game rate. Existing checks cover fixed bone lengths, reach, world-space foot plants, seamless loops, support versus flight, walk/run/jump transitions and the native studio. City checks now also exercise both movement speeds and states.

Final verification: **1,604 checks, zero failures**; 5,061 audited poses and 40,488 bone measurements. The gallery contains eighteen clips and 1,323 native frames. All 336 new gait frames pass the street-clearance scan, both gallery copies have 56 valid local links, and native/full-stage/close-up GIF timing was verified. Independent review of the latest rendered cycles found the identified structural issues resolved.

The current galleries are `artifacts/larry-actions/` and `artifacts/larry-actions-taller/`. Close-up previews are `artifacts/larry-walk-reworked.gif` and `artifacts/larry-run-reworked.gif`; rejected source/media are retained in `artifacts/gaits-rejected-v1/`. Capture logs and the current dense audit use the `gait-rework-` prefix. Floating-point capture counts exclude duplicate loop-end frames.

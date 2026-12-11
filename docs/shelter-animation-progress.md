# Shelter and hands-up animation review — November 13, 2026

Complete: two new cardboard box clips, a drunken exit, and a more natural hands-up motion before arrest.

## Motion

- Arrest: the rear elbow opens outward before the forearm rises. Hands settle a little lower with a slight timing difference between arms. The later handcuffing and escort are preserved: all 49 native frames from the approved handoff onward match the prior version byte for byte.
- Box entry, 2.7 seconds: approach with planted steps, lift the shared flap, crouch and crawl inside, pull feet in, settle behind the near panel.
- Box exit, 3.6 seconds: crawl out head first, try to stand prematurely, lurch forward, catch weight with a planted palm at 2.52–2.63 seconds, then stagger upright with uneven arm and backpack settling. Both facings were inspected at the actual stumble.
- The shelter uses original worn cardboard, torn edges, packing tape, bedding and a hinged flap. Its opaque near side only masks the carton footprint.

## Verification

- **1,558 checks, zero failures**, including shelter endpoints, the moving flap grip, planted stumble support, fixed limb lengths, reachable targets and action-controller completion.
- Dense integrated audit: **5,061 poses and 40,488 bone measurements**. Segment errors remain below 0.000005 world units; hand and foot target errors remain within floating-point precision. The audit now rejects unreachable targets as well as stretched bones.
- Native studio and gallery expose sixteen clips. The selector's drawn and clickable rows share the same spacing and fit within the panel.
- All sixteen clips were captured with strict engine-error checking; the revised exit was recaptured at its new duration. A partial capture now updates manifest duration/frame metadata and normalizes counts to integers. Its native roundtrip was checked end to end.
- All 174 box-entry/exit frames were scanned below the street margin: zero actor pixels. The five existing native clearance checks also pass.
- Fresh independent review found no important visual issue. Integration checks caught and fixed an unguarded shelter override affecting other actions. Native rendering caught and fixed a flap quad degenerating as it passed edge-on. These findings were corrected before the final capture.

## Scope

The box is recorded in the game design as Larry's starting shelter in each city and a place to restore health. This pass implements the animations, props and review controls. Health values/recovery, city-start placement and persistent shelter state remain for gameplay integration.

The current galleries are `artifacts/larry-actions/` and `artifacts/larry-actions-taller/`. The native viewer is available through Animation Studio.cmd or F2 in the city.

## Box clearance follow-up

The carton is now 16% taller and 8% longer, anchored at the same entrance and street level. Its artwork and flap contact share one transform, with Larry gripping slightly closer to the hinge so the larger flap remains within reach. Entry timing and the drunken exit are preserved. Both shelter clips were captured again; all 1,558 checks and the dense rig audit pass.

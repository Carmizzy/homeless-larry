# Taller Larry animation refinement

User request: taller body, eliminate spaghetti limbs, retain the punch/kick feel, rework every animation at least twice and show the result. User has authorized execution directly.

## Approach

Use an exact two-bone skeleton: torso origin -35, hips -22, arms 9 + 8.5, legs 10 + 9.5 world units. Head size and approved palette/clothing stay consistent. Upper-body hinging is independent of the planted pelvis and feet. The renderer, poses, hand contacts and effects consume the same solved endpoints.

## Pass 1 — proportions and constraints

- [x] Preserve the previous gallery for comparison.
- [x] Introduce and test fixed-length geometry, including folded and mirrored limbs.
- [x] Rebuild the torso/shirt/backpack artwork around the taller skeleton.
- [x] Retarget every action and locomotion, then capture all fourteen selections.

## Pass 2 — motion and contacts

- [x] Review every clip, then refine it individually: anticipation, contact, follow-through, recovery and limb poles.
- [x] Move/hinge the body to maintain reachable dumpster/manhole/rummage contacts.
- [x] Keep rotation and jump trajectories continuous; retain readable landing, prone and cuff holds.
- [x] Check every action's bone lengths and reach/contact consistency densely across time.
- [x] Re-export all fourteen selections, capture the taller sprite, and inspect both facings.

## Finish

- [x] Full suite, native captures, media integrity and fresh independent review.
- [x] Deliver updated gallery/reel, stature comparison and in-game F2 viewer.

Progress and per-clip evidence: docs/taller-animation-progress.md.

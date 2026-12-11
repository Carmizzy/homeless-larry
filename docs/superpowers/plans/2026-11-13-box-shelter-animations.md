# Cardboard shelter animation pass

User request: add separate animations for Larry getting into and out of his cardboard box. The box is his starting shelter in each city and a place to restore health. On exit he should stumble because he is very drunk. Continue the hands-up refinement while preserving the approved handcuffing.

## Implementation

- [x] Refine the arrest's shoulder/forearm lift and compare the approved cuff/escort frames byte for byte.
- [x] Build original cardboard shelter artwork with a dark opening, bedding, tape, damaged edges and a movable flap.
- [x] Author and refine separate entry and exit clips with reachable hands/feet, crouching/crawling and a drunken stumble/recovery.
- [x] Integrate both clips into the real action controller and expand the studio to sixteen selectable clips.
- [x] Verify geometry, native occlusion, both facings, animation completion and review media.
- [x] Deliver new previews and update the gallery and design record.

The current implementation scope is animation and preview staging. Record the shelter's city-start/health-rest purpose in the game design. The existing future gameplay phase still owns health values, recovery rules, city spawning and persistent shelter state.

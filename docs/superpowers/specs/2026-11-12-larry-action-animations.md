# Larry action animation design

User direction: build and refine the complete requested set while the user sleeps; continue to the next clip without waiting for individual approvals. Keep every clip reviewable.

Preserve the approved character: pale skin, black beard and messy black hair, ripped white T-shirt, torn blue jeans, bare feet, and canvas backpack. Keep Rustwater's fixed side-on camera and existing palette.

Deliver a two-jab unupgraded punch chain, kick, jump, landing, hit reaction, knockdown with recovery, trash rummage, green dumpster shop entry, manhole sewer entry, arrest, and red hydrant checkpoint action. The hydrant action is a clothed, non-explicit comic silhouette with a small arcing stream. No anatomical detail.

Continue the existing procedural sprite rig rather than introducing unrelated bitmap artwork. Extend the pose with articulated shoulders, elbows, hands, knees, body rotation, and root motion. Use authored anticipation, fast contacts, readable holds, and slower recoveries. Props animate with the actor for interactions. Hand and foot anchors must remain stable during contact.

Provide a native animation studio with selectable clips, looping, pause, frame stepping, quarter/half/normal speed, facing flip, and a two-jab input exercise. Export individual animated previews and a combined review reel. Native gameplay gains punch/kick animation controls; interaction sequences remain previews with callable triggers for future systems. Existing city navigation, map/pause freeze, and real jump physics must remain intact. Do not implement damage, loot, shops, jail rules, or checkpoint saving in this animation pass.

Approach: use a small action timeline controller and a separate authored pose library on top of the existing locomotion model. A dedicated preview stage supplies props and presentation without adding unfinished game systems to the city.

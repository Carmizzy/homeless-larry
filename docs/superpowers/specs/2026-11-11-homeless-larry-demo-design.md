# HomeLess Larry — polished PC demo design

Date: 2026-11-11
Status: Full-demo design retained for later gameplay review. The user has authorized the environment phase described below; other systems are deferred.

## Current authorized phase — environment first

On 2026-11-11 the user instructed: build only Rustwater's city environment first, make it large with ten explorable rooms, use a fixed camera angle, and defer other approvals until their return. This narrows the immediate implementation to the interconnected city overworld. The five dungeon entrances are visible landmarks, with interiors and gameplay systems deferred. Basic walk/jump movement and a fixed side-on camera per room provide environment exploration. The ten overworld rooms do not replace the six-zone full-demo structure below.

## Intent and scope

Create a retro, side-scrolling Metroidvania called **HomeLess Larry** for PC, intended for eventual release on Steam. Larry explores a city, fights his hallucinations, scavenges US currency and alcohol, and saves enough money to take a bus to the next city. Spending money on supplies competes with saving for travel.

The selected first release is a polished one-city demo with a real travel transition. The second city contains only a bus station. Leaving that station displays exactly:

> Thank you for playing the demo!

A new city refills Larry's alcohol meter. The demo must demonstrate that refill, the loss of the old city's cart, and retention of the backpack's contents before its ending.

The first city has **six playable zones in total**: one interconnected city hub, plus five dungeons named **the sewer, the parking lot, the alleyway, the park, and the bus station**. The hub is separate from the five-dungeon count. The final dungeon contains the boss. Individual zones can contain multiple rooms. The second city's bus station is a separate destination and does not count toward the first city's six zones.

## Approaches considered

1. Two-city gameplay prototype: simpler presentation and two playable cities to test the travel economy. Recommended initially by the assistant; not selected by the user.
2. One-city polished demo: focus art, sound, combat, and exploration on one city. Selected by the user, with the addition of a second-city bus station to test travel.

The selected hybrid preserves a concentrated demo while exercising the mechanic that makes leaving a city meaningful.

## Confirmed gameplay rules

### Separate survival resources

- Health and alcohol are separate meters.
- Larry needs alcohol to continue fighting his hallucinations.
- At zero alcohol, the hallucinations stop, Larry checks himself into rehab, and the run ends.
- Entering a new city refills alcohol. It does not automatically refill lost lives.
- On relapse, Larry starts a new run from scratch. No acquired money, equipment, upgrades, bottles, or other run progress carries over.
- This is a fictional game system; no medical simulation is required.

### Money and bottles

- Collectible money is US currency, mostly coins, with occasional bills.
- Scavenged bottles may contain 5%–50%; shops sell full bottles for money.
- **Proposed interpretation:** 5%–50% describes remaining bottle contents, not alcohol strength. A full bottle adds 100 units to a 100-unit meter; smaller bottles add their remaining amount. Consumption cannot exceed the meter's maximum, so drinking early may waste contents.
- The bus requires sufficient money for its fare. Exact denominations, prices, drop rates, and fare are tuning decisions.

### Combat and equipment

- Unarmed Larry can punch and kick.
- An equipped weapon replaces his punch; kicking remains available.
- Picked-up weapons have durability. Better-quality weapons have higher durability.
- A broken weapon stops functioning and Larry returns to punching.
- Upgrades can be bought, found while exploring, or earned from bosses.
- The shopping cart can smash weak barriers as well as store items.

### Cart, backpack, and travel

- The cart holds more than the backpack and stores supplies found in the current city.
- Larry must obtain a new cart in each city; carts cannot go on the bus.
- The backpack and its contents travel with Larry.
- Cart contents stay safe when Larry is arrested.
- The player must be able to inspect and transfer items before departing. Departure clearly explains that the cart and its stored contents stay in the old city.
- **Proposed default:** acquired traversal abilities stay with Larry throughout the run, independent of backpack losses, to avoid making required routes inaccessible after arrest. Ordinary weapons and consumables are inventory items.

### Checkpoints and arrests

- Red fire hydrants are checkpoints, activated by Larry publicly urinating on them.
- Larry's cardboard box is his starting shelter in each city and a place to restore health. Getting into and out of the box use separate animations. This shelter role was specified on November 13, 2026; health recovery and shelter spawning are connected during the gameplay pass.
- Reaching zero health causes an arrest.
- Without a card, an arrest costs one life and randomly removes half the items in the backpack. Cart contents are unaffected.
- Larry starts with three lives. Losing all three ends the run with Larry staying in jail.
- One Get Out of Jail Free card can be found in each city per run.
- A card restores exactly one lost life, up to the maximum of three.
- At three lives, a card can be stored for later.
- If Larry is holding a card when arrested, it is automatically consumed. He returns to his last activated checkpoint with all his items and without losing a life.

**Proposed edge-case defaults:**

- Cards may be used manually to restore one missing life, or saved for automatic arrest protection. Manual use at three lives is disabled.
- Automatic protection requires a card carried in the backpack, not one stored remotely in a cart. The equipped inventory screen makes this distinction clear.
- Multiple cards may be carried if future cities supply them; only one is spent per rescue. A city's card never regenerates during that run.
- On an unprotected arrest with a remaining life, return to the last checkpoint with full health and unchanged alcohol. Arrest animations do not drain alcohol. A protected arrest also restores health.
- Half-item loss is calculated from occupied backpack slots, rounded up, sampled without replacement. An equipped weapon occupies a backpack slot and can be lost. Cart slots and permanent traversal abilities are excluded.
- Cash is a separate wallet and is not part of random backpack-item loss. All cash is cleared when the run ends.
- Arrest penalties occur before respawn. The third unprotected arrest ends the run immediately.
- If alcohol and health reach zero on the same simulation step, rehab ends the run; a card does not prevent rehab.

## Proposed demo experience

These are assistant-selected scope and presentation defaults for approval, not previous user requirements.

### Playable city

The six-zone structure, five dungeon names, and boss in the final dungeon are confirmed requirements. Using the user's listed order as the proposed dungeon progression puts the boss in the bus station. The exact gates, room layouts, and roles below are assistant-selected defaults for approval.

| Zone | Proposed gameplay role |
| --- | --- |
| The interconnected city hub | A distinct playable overworld connecting dungeon entrances, the shop, checkpoints, and shortcuts opened by upgrades. |
| Dungeon 1: the sewer | Underground exploration, a found traversal upgrade, and a hidden route to the city's single jail card. |
| Dungeon 2: the parking lot | Shopping cart storage challenges and barriers it can smash. |
| Dungeon 3: the alleyway | Dense scavenging routes and close-quarters fights. |
| Dungeon 4: the park | Open platforming spaces and routes leading toward the final dungeon. |
| Dungeon 5: the bus station | The final dungeon and boss, followed by fare payment, backpack/cart packing, and bus departure. |

- One fictional city, working name **Rustwater**, with an initial scope target of about 12–18 rooms distributed across the hub and five dungeons. Exact room counts per zone are left to the builder; prioritize making each dungeon distinct while keeping the demo compact.
- The hub connects the five dungeon entrances through looping routes, upgrade-gated shortcuts, and secrets. Dungeons contain their own exploration routes and return connections to the hub. The final bus-station dungeon contains the boss; the departure route requires the boss-earned ability. The player's starting area is in the separate city hub and must remain accessible without it.
- Target a 15–25 minute successful first playthrough, with shorter retries as players learn routes.
- One shop, one boss, one hidden jail card, and at least three hydrant checkpoints.
- An introductory area teaches punches, kicks, money, a partial bottle, and the first checkpoint. An initial cart and a small backpack are obtained early in every new run.
- A found traversal upgrade opens an upper route; a boss-earned traversal upgrade opens the final path toward the departure terminal. A shop offers an optional upgrade. Exact abilities and room geometry are left to the builder.
- Previously visited rooms contain visible unreachable pickups and shortcuts that become accessible with upgrades. The cart must open at least one breakable-barrier route.
- Fares and available money allow departure without exhaustive collection. A repeatable, clearly signposted source of money prevents spending from permanently making the fare unattainable. Its yield and alcohol cost require balancing.
- Boss clearance and its traversal reward are required to reach departure, alongside paying the fare.

### Travel and the ending

1. At the departure terminal, show the fare, wallet balance, backpack, and cart contents.
2. Allow packing changes, then explicitly confirm departure and the items being left behind.
3. Deduct the fare exactly once and show a short bus journey.
4. Spawn Larry inside the next city's bus station. Refill alcohol; retain current health, lives, wallet remainder, backpack items, and permanent run upgrades. The old cart is absent.
5. Keep this small station playable so the HUD and inventory show the result of travel. A nearby replacement cart demonstrates that a new city supplies a new cart; it starts empty.
6. Leaving the station triggers the exact demo-ending message. Offer return to title or start a fresh run.

### Presentation and feedback

- Richer 32-bit-era 2D artwork, refined shading and animation, layered city backgrounds, and a darkly comic, surreal urban atmosphere. Preserve Rustwater's muted teal, brown, olive, amber, and purple color scheme. This updates the earlier proposed 16-bit direction following the user's visual review.
- Larry, his animations, and city props remain legible against exaggerated hallucination enemies.
- An original small sprite set and coherent palette; no placeholder art in the finished demo's central gameplay.
- At least two ordinary enemy types with distinct readable attacks, plus one boss with clear tells.
- Responsive movement with jump buffering and a short forgiveness window at ledges; exact physics are tuning decisions.
- Hit reactions, brief invulnerability after damage, weapon-break feedback, pickup feedback, and distinct arrest/card/rehab sequences.
- A compact HUD shows health, alcohol, three life indicators, cash, equipped-weapon durability, and carried cards.
- Inventory shows backpack/cart capacities and supports deliberate transfers. Cart handling must let Larry park it to platform and return to it; remote cart summoning is outside scope.
- Keyboard and controller support, pause, adjustable audio, and a control-reference screen. Proposed initial build target: Windows PC.
- Checkpoint activation is a brief non-explicit animation with no exposed anatomy.

## Technical constraints and builder decisions

- The workspace initially contains only Git metadata; no existing engine, assets, or code dictate a stack.
- Choose a suitable maintained 2D engine after checking available tooling and export support. Record the engine choice and rationale in the implementation plan. Steam is the intended distribution platform; a Steam account, store submission, achievements, cloud saves, and Steamworks integration are not prerequisites to a local demo build.
- Keep economy, damage, durability, capacity, alcohol drain, and enemy tuning in data rather than scattering values across scripts.
- Use integer cents for money. Inventory transfers and purchases must preserve counts and cannot duplicate or silently delete items.
- Pause alcohol drain in menus, loading, cinematics, and endings. During active exploration and combat it drains over time; the rate is a tuning decision.
- Separate persistent application preferences from run state. Endings clear run progression before another run starts.
- Proposed default: no mid-run save/load in the first demo. Hydrants are respawn points within the active run. Quitting abandons the run with a clear confirmation. Reconsider disk saves after the play length is verified.
- The builder chooses exact controls, map geometry, abilities, enemy/boss designs, item names, balance values, sound tooling, and asset-production methods within this scope. Use original or appropriately licensed assets and record provenance.

## Goals and non-goals

Success means a coherent, polished, locally playable PC demo that proves exploration, resource pressure, combat, the cart/backpack distinction, forgiving card-assisted arrests, and travel.

Out of scope: a playable second city beyond the station, a full campaign, permanent progression across relapses, procedural maps, multiplayer, online services, Steam publication during development, and a large weapon catalogue.

Avoid: losing the cart stash on arrest, taking a loaded cart on the bus, cards granting more than three lives, checkpoint interactions resetting supplies or spawning duplicate cards, indefinite inventory/menu alcohol drain, and economic softlocks.

## Acceptance and validation

- Start a fresh run and verify starting health, alcohol, three lives, and cleared prior-run progress.
- Demonstrate a punch, kick, weapon replacement, repeated weapon hits, durability loss, breakage, and return to punching. Better-tier equipment survives more comparable uses.
- Collect real-denomination currency, find partial bottles, buy and consume a full bottle, and observe precise wallet/meter changes.
- Visit all six first-city zones: the separate interconnected city hub plus the sewer, parking lot, alleyway, park, and bus-station dungeons. Verify that the hub is playable and separately counted, each dungeon connects to it, and the boss is in the final dungeon before bus departure.
- Obtain each proposed source of upgrade and revisit an earlier room to access a new route.
- Store and retrieve supplies in both containers; smash a weak barrier with the cart.
- Activate a hydrant and show both protected and unprotected arrests. Verify exact life counts, backpack loss size, cart preservation, and correct respawn.
- Verify manual card restoration, inability to exceed three lives, automatic consumption, and no duplicate card from revisiting a city.
- Demonstrate the third unprotected arrest ending in jail, alcohol depletion ending in rehab, and complete reset after either ending.
- Test departure with insufficient fare, cancellation, packing changes, successful fare deduction, second-city refill, retained backpack, absent old cart, and empty replacement cart.
- Walk out of the second station and verify the exact ending text and ability to start fresh.
- Inspect the rendered game for coherent pixel scaling, readable HUD/inventory, finished central assets, and clear interactions. Play with keyboard and controller where hardware is available; report untested hardware explicitly.
- Produce a runnable local Windows build with controls and run instructions. A successful local build does not imply Steam submission or publication.

## Approval checkpoint

The user selected the demo approach and specified the second-station ending. The latest environment-only phase is explicitly authorized for construction without further interruption. Remaining gameplay defaults and the full demo require later review; do not block the authorized city environment on that future review.

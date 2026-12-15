# Foundry 7, "the Bell"

The first real map: Corvane Sigilworks' flagship sigil-chip plant, abandoned
after the star it burned got loose. It is built as a greybox in
[`src/maps/foundry_7/foundry_7.tscn`](../../../src/maps/foundry_7/foundry_7.tscn)
and is the map raids are played on. That scene is the map now: edit it in
the editor. The plans below are reference drawings of it.

- [Story](#story)
- [The ten rooms](#the-ten-rooms)
- [Metrics](#metrics)
- [Layout](#layout)
- [Routes](#routes)
- [Raid flow](#raid-flow)
- [In the scene](#in-the-scene)

## Story

**The world.** Phones carry spells. Every phone runs on a *sigil chip*: a
wafer of grown crystal etched with glyphs that sends voices through the void,
lights a room or holds a small ward. Whoever makes the chips runs the Reach.

**The building.** Corvane Sigilworks was the Reach's biggest chip maker, and
Foundry 7 was its flagship plant: an industrial block bolted onto an ice moon.
Workers called it *the Bell* because the whole structure hummed when the
furnace ran.

The furnace burned no fuel. It held the **Ninth Lantern**, a fragment of a
dying star that Corvane's founders bound under a 99-year pact. Its light grew
the crystals and powered the etching. Keeping it contained took the **Ward
Choir**, a crew of wardens who sang the binding liturgy around the clock.

**Why it was abandoned.** When money got tight, the board cut the Choir and
replaced the singers with *choir boxes*: racks of Corvane phones playing the
liturgy on loop. It worked for eleven months. Then a routine firmware update
went out to the choir boxes and to every chip on the line that night. The
Lantern had spent eleven months listening to the same recording, had learned
its gaps, and slipped out through the update.

The furnace didn't explode. It went quiet. The Lantern spread itself across
roughly forty thousand freshly made chips, and the building began to answer to
it. Doors locked, lifts stopped, and every phone in the plant started ringing
and never stopped. Staff called it **Blackout Night**. Most of the shift got
out through the freight docks; not all of them did.

Corvane was dissolved within the year. Its insurer filed the loss as an "act of
a bound entity" and refused to pay. The Reach Authority declared the site an
**Interdict**, closed to entry and salvage and due for demolition. The
demolition never came.

**Why raiders break in.**

- *Lantern-touched chips* are the strongest sigil chips ever made, and owning
  one is illegal. A pocketful sells for a fortune on the grey market.
- The plant still runs half-asleep: the lights flicker, conveyors creep and the
  phones ring.
- **The Toll.** Every so often the Lantern pulses and the building rings like a
  struck bell. Raiders know to be out before the big one. In game terms, the
  Toll is the raid timer.

**Future enemies** (not in scope yet):

- Security constructs still following Corvane protocol.
- Choir boxes that sing at intruders.
- *Echoes*: pieces of the Lantern wearing the shapes of the people who didn't
  get out.

## The ten rooms

Loot tiers: **low** at the edges, **mid** on the main lanes, **high** at the
centre and behind locks.

| # | Room | Level | Loot | Original purpose | Role in a raid | Mood |
|---|------|-------|------|------------------|----------------|------|
| 1 | Freight Receiving | ground | low | Seed crystal arrived by orbital freight and was lifted in. | Main way in and the reliable way out: the **E1** freight lift. | Cold floodlights, a half-unloaded freighter, dropped hard hats and phones. |
| 2 | Seedhouse | ground | low | Glass vats grew crystal in "singing brine". | Close-quarters vat maze, with a dosing walk over the middle worth fighting for. Route up to the breaker (ST1). | Teal vat glow, crystal that outgrew its vats and broke into the aisles. |
| 3 | Scriptorium Line | ground | mid | Stylus arms etched glyphs onto wafers on a 96 m conveyor. | The long sightline and main fight lane, with the gantry overhead. | Strip lights, arms frozen mid-stroke, some still twitching. |
| 4 | Choir Loft | upper | mid | The gallery where the Choir sang, later packed with choir boxes. | High ground ringing the furnace atrium, a 6 m drop. | Candle-gold, rows of phone racks, the singers' lockers. |
| 5 | Lantern Furnace | ground, open to roof | high | A spherical ward cage around the Lantern's cradle. | The centre: the best loot, the most exposure and the heart of the Toll. | The empty cradle hums and light bends around it. |
| 6 | Ringing Room | ground | mid | Every finished phone was test-called here. | Booths on a 2 m grid; the constant ringing hides footsteps. | Thousands of screens lighting up in waves. |
| 7 | Server Chapel | upper | mid | Firmware was written and pushed from here; Blackout Night started here. | Story terminals; the breaker here powers the escape pod. | Racks arranged as pews facing an uplink altar, blue LEDs. |
| 8 | Bond Vault | upper | high | Held the binding pact and Corvane's other contracts. | Side room with top-tier loot, worth the detour (keycard later). | Wax seals and ward-ink; the pact is torn from the inside. |
| 9 | Shift Quarters & Canteen | ground | low | Bunks, mess and lockers for on-site rotations. | Quiet flank between Gate Lobby and spawn C. | Warm, domestic, half-eaten meals and lit phones on bunks. |
| 10 | Executive Suite | upper | high | Glass boardroom over the furnace where the Choir was cut. | Dead end with valuable loot and the **E2** escape pod. | Plush, the board table still set, stars through the glass. |

### Freight Receiving, room by room

The first room most raids see. Everything in it follows the path seed crystal
took: off the freighter, through a dock door, onto the scale and through the
ward arch, into a staging lane, and up the grav-lift. That path runs east to
west, so the props that tell the story also break up the 44 m sightline from
the Gate Lobby door to the lift.

| Area | What it was for | What it is for in a fight |
|------|-----------------|---------------------------|
| Freighter, on the apron (x −32..−20, z 36..55) | The *CRV Tithe of Ice*, berthed stern-first at the west dock door, half unloaded. | A walk-through hold: enter by the side hatch, leave by the stern into the west dock door. Loads near the bow, the stern end mostly empty. Spawn A stands east of it. |
| Dock doors, levelers, bumpers, grav-sled | Where loads crossed into the building. | Two 8 m entries; a cask on a sled just outside the east door is cover for the push in. |
| Weigh & Ward (x −15..−9) | Every cask was weighed and passed under a ward arch before it went further. | The first cover inside the east dock door: the cask on the scale (1.1 m) and the arch pillars. The scale plate itself is flat floor. |
| Receiving Office (x −9..−4, z 20..25) | Clerks signed the manifests. | A small room with window bands at chest height, watching the Gate Lobby door and the weigh station. |
| Staging lanes | Casks waited in painted lanes for the lift. | Half cover (1.1 m pallets) in rows, and a 2.6 m cask stack that blocks the middle of the room. |
| Racking (north wall, x −27..−15) | Overflow storage. | Low bays and high casks along the wall; cover along the route from the Seedhouse door. |
| Overhead crane (rails at 10 m) | Moved casks from the docks to the stack. | Story only: a cask hanging over the stack, out of reach. |
| Grav-lift, E1 (x −46..−36) | Lifted the cargo into the plant. | A 30 s hold. Barriers on the north and south sides leave it open to the east; two waiting loads on the platform are the only cover on it. An alley runs behind the lift posts. |
| Hard hats and phones on the floor | Blackout Night: the shift dropped everything. | Mood only; players walk through them. |

Small props that players would snag on, and the floor markings, are
`GreyboxBlock`s with `solid` off.

### Seedhouse, room by room

Seed came in from Receiving through the south door, was set in cradles,
grew in vats of singing brine with the Choir piped in, and was drained, cut
and crated at the north end for the Scriptorium. So the room reads south to
north, seeding to harvest.

The vats sit on a 3 m grid (3 m vats, 3 m aisles), but five of the eighteen
are moved out of line and three crystal bursts fill aisle crossings, so no
aisle runs door to door. The longest clear line is about 15 m (it was 40 m),
and every pair of doors still has at least two separate routes. Full vats
are 4 m tall: with the deck underside at 5.7 m nobody can stand on one.

| Area | What it was for | What it is for in a fight |
|------|-----------------|---------------------------|
| Seeding floor (south door) | Seed set in cradles on the bench and racks. | Half cover at the bench; tall racks flank the dosing walk's ramp. |
| Vat maze | Eighteen vats; cantor horns on some heads sang to the brine. | Corners every 6–12 m. The north door, both east doors and the south door each look at a vat, a burst or a rack within about 15 m. |
| Crystal bursts (3) | Crystal outgrew its vat when the singing stopped and broke into the aisle. | Blocks that close aisle crossings: they are what keeps the east doors from seeing across the room. |
| Dosing walk (x −38.5..−35.5, z −10.5..10.5, 3.2 m up) | Seed and brine were dosed by hand from a walk across the lids of the middle column. | The only height in the room, reached only by its ramp from the seeding floor. You see over the vat heads, but not into the aisles. 1 m parapets the ceiling won't let you jump; leave by a gate (west at z −6, east at z 6), the ramp, or the open north end down the harvest crates. Three underpasses cross beneath it. |
| Harvest bay (north door) | Vats drained and the crystal cut and crated. | The open end of the room: a drained vat (1.1 m) and a cutting table for half cover; crates under the walk's north end are a way down, not up. |
| Brine plant | Tanks on the west wall, pumps in the north-east corner, a manifold by the south-east door, mains under the deck. | The tanks make nooks along the west wall; the pumps and manifold shape the east doors' entries. |

The Pipe Gallery's pipe run used to lie across the Seedhouse's north-east
door; it now stops either side of it.

## Metrics

Taken from the current player controller, so the map fits the game as it is.

| What | Value | What it means for the map |
|------|-------|---------------------------|
| Player capsule | 0.7 m wide, 1.8 m tall (1.1 m crouched) | Doors at least 3 m wide and 3 m tall; corridors at least 3 m. |
| Speed | walk 5, sprint 8, crouch 2.5 m/s | The 96 m Scriptorium is about 12 s at a sprint. The outer ground loop is about 30 s. |
| Jump | about 1.27 m apex | Half cover 1.0–1.1 m can be vaulted; full cover is 2.2 m or more. |
| Climbing | No step-up and no ladders | Every level change is a straight ramp of about 29° (6 m up over 11 m). Floors meet flush: even a 10 cm lip stops a player. |
| Weapon range | 250 m | No line in the building is long enough to matter; the gantry is the longest at 70 m. |
| Floor heights | ground 0, upper deck +6, roof +16 | The rooms under the deck have 6 m ceilings. The Scriptorium, Receiving and the furnace atrium are open to the roof. |

## Layout

Coordinates are in metres: x is east, z is south, and the origin is the centre
of the furnace. The footprint is 96 × 72 m (x −48..48, z −36..36). The plans
are drawn by [`floorplan.py`](floorplan.py); after changing the scene, update
it and run `python3 docs/maps/foundry-7/floorplan.py` to redraw them.

### Ground floor (y = 0)

![Ground floor](ground.svg)

| Room | x | z | Ceiling |
|------|---|---|---------|
| 3 Scriptorium Line | −48..48 | −36..−20 | roof (16) |
| 2 Seedhouse | −48..−22 | −20..20 | 6 |
| Pipe Gallery (corridor) | −22..−14 | −20..20 | 6 |
| 5 Lantern Furnace | −14..14 | −14..14 | roof (16) |
| Loading Spine (corridor) | 14..22 | −20..20 | 6 |
| 6 Ringing Room | 22..48 | −20..20 | 6 |
| 1 Freight Receiving | −48..−4 | 20..36 | roof (16) |
| Gate Lobby | −4..8 | 20..36 | 6 |
| 9 Quarters & Canteen | 8..48 | 20..36 | 6 |

- The furnace's ward cage is twelve pillars on a 5 m radius around the empty
  cradle.
- The conveyor runs the length of the Scriptorium along z −29..−27, giving
  waist-high cover, with crossings at x −20, 0 and 20.
- The Pipe Gallery, the Loading Spine and the strips north and south of the
  furnace form one ring corridor round it, under the Choir Loft.

### Upper deck (y = +6)

![Upper deck](upper.svg)

The whole deck at +6 is walkable, except where it is open: over the
Scriptorium, over Receiving, the furnace atrium and the stair wells. The upper
rooms are walled boxes on it.

| Room | x | z | Notes |
|------|---|---|-------|
| Gantry | −31..31 | −30..−27 | Catwalk over the conveyor, with landings at each end and a spur (x −2..2, z −27..−20) into the loft. |
| 4 Choir Loft | −20..20 | −20..20 | Walled to the roof; a 6 m ring round the −14..14 atrium, with a railing on the drop. |
| 7 Server Chapel | −44..−22 | −14..12 | Open to the roof. The breaker that powers the pod is on the west wall. |
| 8 Bond Vault | 22..34 | −18..−6 | Open for now (no keycard yet). |
| 10 Executive Suite | 22..44 | −4..16 | The pod console stands by the pod bay door. |
| E2 pod bay | 44..48 | 2..10 | Off the suite's east wall. |

### Stairs (ramps, ground to +6)

Each ramp is 11 m long and climbs toward the arrow on the plan.

| Stair | x | z | Links |
|-------|---|---|-------|
| ST1 | −26..−22 | 8..19 | Seedhouse up into the Server Chapel. |
| ST2 | −13..−9 | −14..−3 | Furnace floor to the loft (exposed). |
| ST3 | 9..13 | 3..14 | Furnace floor to the loft (exposed). |
| ST4 | 0..4 | 24..35 | Gate Lobby to the deck at the loft's south door. |
| ST5 | 40..44 | 21..32 | Quarters to the deck by the Executive Suite. |
| T-W | −46..−35 | −35.6..−32.4 | Along the Scriptorium's north wall to the gantry. |
| T-E | 35..46 | −35.6..−32.4 | Along the Scriptorium's north wall to the gantry. |

## Routes

- **Outer ground loop.** Receiving, Seedhouse, Scriptorium, Ringing Room,
  Quarters, Gate Lobby. Low risk, low loot, about 30 s at a sprint.
- **Into the furnace.** Four ways in: north from the Scriptorium, south from
  the Gate Lobby, and west and east from the ring corridor. Anyone inside is
  overlooked from the loft.
- **The loft ring.** Connects every upper room. It is the safest way across
  the middle, but its inner edge is open to the atrium.
- **The gantry.** The fastest way between the two ends of the Scriptorium and
  the loft. It is exposed from the whole Scriptorium floor below.

## Raid flow

A raid lasts 10 minutes.

### Spawns

The host picks one of three entries per raid, and the whole party enters there
(and respawns there after dying):

- **A** on the dock apron, south of Receiving, beside the berthed freighter.
- **B** outside the west door of the Scriptorium.
- **C** outside the east door of the Quarters.

### Extractions

- **E1, freight lift** (Receiving, x −46..−36, z 22..32). Always open. Stand
  on the lift for 30 s, which makes leaving a defend-the-point moment.
- **E2, escape pod** (pod bay, off the Executive Suite). Closed until both:
  - power is restored at the breaker in the Server Chapel, and
  - the pod key is put into the console by the bay door.

  Then anyone can leave through it (5 s), as many players as want to. Two lamps
  on the console show red or green for power and key.
- **E3, maintenance airlock** (east wall of the Scriptorium, x 44..48,
  z −28..−24). Opens at the first Toll (5 s to leave).

### The pod key

- At the start of each raid the host puts the key at one of three spots:
  the foreman's locker in the Quarters, the north-west corner of the Server
  Chapel, or the far corner of the Ringing Room.
- One player carries it. Whoever carries it drops it where they die, or where
  they leave the raid. If the carrier disconnects, it goes back to a random
  spot.
- Putting it into the pod's console uses it up for the raid.

### The Toll

Two beats on the raid timer. At each, every light in the foundry gutters out
and comes back while the furnace flares, and everyone is told:

- At 5:00 left: "The Bell tolls · the airlock is open · an ember wakes in
  the furnace cradle". E3 opens, and the cradle in the furnace's centre,
  cold until now, holds a Lantern ember for each player.
- At 1:00 left: "The Bell tolls again · one minute left".

### Using things

Players use things by looking at them within 2.5 m and pressing **E** (or
**USE** on touch screens). The prompt shows under the crosshair, and says what
is missing when something can't be used yet (for example "Needs the pod
key").

### Not built yet

- The Bond Vault keycard: the vault is open for now.
- Loot, enemies and sound: target dummies stand in for enemies.

## In the scene

`src/maps/foundry_7/foundry_7.tscn` is a `GameMap`:

| Node | What it is |
|------|------------|
| `Shell`, `GroundWalls`, `Deck`, rooms by name | `GreyboxBlock`s: the building and its props. |
| `DockApron/Freighter` | The freighter outside the dock doors. |
| `Lights` | Room lights; the Toll dims everything in here. |
| `Signs` | Room names (`Label3D`). |
| `Entries` | A `SpawnLayout`: one child per entry, four spawn points each. |
| `Raid/ExtractionZones` | E1 (`FreightLift`), E2 (`EscapePod`) and E3 (`Airlock`). |
| `Raid/Toll`, `AirlockGate`, `TollLights` | The Toll, what it opens and how it looks. |
| `Raid/PodKey`, `PodKeySpots` | The key and the places it can start at. |
| `Raid/EscapePod`, `Breaker`, `PodConsole` | The pod's conditions. |
| `Targets` | Target dummies, standing in for enemies. |
| `OverviewCamera` | What the lobby shows behind its panels. |

To try another map, or the old test range, pass `--map=ID` after `--` on the
command line (see `MapCatalog`).

# Foundry 7, "the Bell"

The first real map: Corvane Sigilworks' flagship sigil-chip plant, abandoned
after the star it burned got loose. This is a design draft. Nothing here is
built yet, and anything marked **Proposal** needs sign-off before it is.

- [Story](#story)
- [The ten rooms](#the-ten-rooms)
- [Metrics](#metrics)
- [Layout](#layout)
- [Routes](#routes)
- [Raid flow](#raid-flow)
- [Open questions](#open-questions)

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
| 2 | Seedhouse | ground | low | Glass vats grew crystal in "singing brine". | Humid close-quarters maze, 3 m vats on a 6 m grid. | Teal vat glow, mist, crystals grown into odd shapes. |
| 3 | Scriptorium Line | ground | mid | Stylus arms etched glyphs onto wafers on a 96 m conveyor. | The long sightline and main fight lane, with the gantry overhead. | Strip lights, arms frozen mid-stroke, some still twitching. |
| 4 | Choir Loft | upper | mid | The gallery where the Choir sang, later packed with choir boxes. | High ground ringing the furnace atrium, a 6 m drop. | Candle-gold, rows of phone racks, the singers' lockers. |
| 5 | Lantern Furnace | ground, open to roof | high | A spherical ward cage around the Lantern's cradle. | The centre: the best loot, the most exposure and the heart of the Toll. | The empty cradle hums and light bends around it. |
| 6 | Ringing Room | ground | mid | Every finished phone was test-called here. | Booths on a 2 m grid; the constant ringing hides footsteps. | Thousands of screens lighting up in waves. |
| 7 | Server Chapel | upper | mid | Firmware was written and pushed from here; Blackout Night started here. | Story terminals; restoring power here is a candidate pod condition. | Racks arranged as pews facing an uplink altar, blue LEDs. |
| 8 | Bond Vault | upper | high | Held the binding pact and Corvane's other contracts. | Locked side room with top-tier loot, worth the detour. | Wax seals and ward-ink; the pact is torn from the inside. |
| 9 | Shift Quarters & Canteen | ground | low | Bunks, mess and lockers for on-site rotations. | Quiet flank between Gate Lobby and spawn C. | Warm, domestic, half-eaten meals and lit phones on bunks. |
| 10 | Executive Suite | upper | high | Glass boardroom over the furnace where the Choir was cut. | Dead end with valuable loot and the **E2** escape pod. | Plush, the board table still set, stars through the glass. |

## Metrics

Taken from the current player controller, so the map fits the game as it is.

| What | Value | What it means for the map |
|------|-------|---------------------------|
| Player capsule | 0.7 m wide, 1.8 m tall (1.1 m crouched) | Doors at least 2 m wide and 3 m tall; corridors at least 3 m. |
| Speed | walk 5, sprint 8, crouch 2.5 m/s | The 96 m Scriptorium is about 12 s at a sprint. The outer ground loop is about 30 s. |
| Jump | about 1.27 m apex | Half cover 1.0–1.1 m can be vaulted; full cover is 2.2 m or more. |
| Climbing | No step-up and no ladders | All level changes are ramps of 30° or less; a 6 m rise needs about 10.4 m of run, so stairs switch back. |
| Weapon range | 250 m | No line in the building is long enough to matter; the gantry is the longest at 92 m. |
| Floor heights | ground 0, upper deck +6, roof +16 | Ceilings: Scriptorium 12, Receiving 10, Seedhouse 6, Ringing Room 5, Quarters 4, furnace atrium open to 16. |

## Layout

Coordinates are in metres: x is east, z is south, and the origin is the centre
of the furnace. The footprint is 96 × 72 m (x −48..48, z −36..36). The plans
are generated by [`floorplan.py`](floorplan.py); edit it and run
`python3 docs/maps/foundry-7/floorplan.py` to redraw them.

### Ground floor (y = 0)

![Ground floor](ground.svg)

| Room | x | z | Ceiling |
|------|---|---|---------|
| 3 Scriptorium Line | −48..48 | −36..−20 | 12 |
| 2 Seedhouse | −48..−22 | −20..20 | 6 |
| Pipe Gallery (corridor) | −22..−14 | −20..20 | 6 |
| 5 Lantern Furnace | −14..14 | −14..14 | open to 16 |
| Loading Spine (corridor) | 14..22 | −20..20 | 6 |
| 6 Ringing Room | 22..48 | −20..20 | 5 |
| 1 Freight Receiving | −48..−4 | 20..36 | 10 |
| Gate Lobby | −4..8 | 20..36 | 6 |
| 9 Quarters & Canteen | 8..48 | 20..36 | 4 |

- The furnace's ward cage has a 5 m radius around the origin.
- The conveyor runs the length of the Scriptorium along z −29..−27, giving
  waist-high cover.
- The ring of floor between the furnace and the corridors (z −20..−14 and
  14..20) is open service floor under the Choir Loft.

### Upper deck (y = +6)

![Upper deck](upper.svg)

| Room | x | z | Notes |
|------|---|---|-------|
| Gantry | −46..46 | −30..−27 | Catwalk over the conveyor, with a spur (x −2..2, z −27..−20) to the loft. |
| 4 Choir Loft | −20..20 | −20..20 | A 6 m ring around the −14..14 atrium void. |
| 7 Server Chapel | −44..−22 | −14..12 | Ceiling 10 m. |
| 8 Bond Vault | 22..34 | −18..−6 | Keycard door from the loft. |
| 10 Executive Suite | 22..44 | −4..16 | Glass wall onto the atrium. |
| E2 pod bay | 44..48 | 2..10 | Off the suite's east wall. |
| Service walkway | 8..48 | 20..36 | Roof of the Quarters, linking ST4, ST5 and the suite. |

### Stairs (ramps, ground to +6)

| Stair | x | z | Links |
|-------|---|---|-------|
| ST1 | −26..−22 | 8..19 | Seedhouse to Server Chapel. |
| ST2 | −13..−9 | −13..−3 | Furnace floor to loft (exposed). |
| ST3 | 9..13 | 3..13 | Furnace floor to loft (exposed). |
| ST4 | −2..6 | 25..34 | Gate Lobby to loft and walkway. |
| ST5 | 44..47.5 | 20.5..31 | Quarters to walkway and suite. |
| T-W | −47.5..−44 | −35.5..−31 | Scriptorium west tower to gantry. |
| T-E | 44..47.5 | −35.5..−31 | Scriptorium east tower to gantry. |

## Routes

- **Outer ground loop.** Receiving, Seedhouse, Scriptorium, Ringing Room,
  Quarters, Gate Lobby. Low risk, low loot, about 30 s at a sprint.
- **Into the furnace.** Four ways in: north from the Scriptorium, south from
  the Gate Lobby, and west and east through the Pipe Gallery and Loading Spine.
  Anyone inside is overlooked from the loft.
- **The loft ring.** Connects every upper room. It is the safest way across
  the middle, but its inner edge is open to the atrium.
- **The gantry.** The fastest way between the two Scriptorium towers and the
  loft. It is exposed from the whole Scriptorium floor below.

## Raid flow

The current raid lasts 10 minutes.

### Spawns

The party enters together at one of three points, chosen per raid:

- **A** on the dock apron, south of Receiving.
- **B** at the west door of the Scriptorium.
- **C** at the east door of the Quarters.

### Extractions

- **E1, freight lift** (Receiving, x −46..−36, z 22..32). Always open. Works
  like today's extraction zone (stand inside for the hold time).
  **Proposal:** call the lift first, wait about 30 s for it to come down, then
  stand in it, so leaving becomes a defend-the-point moment.
- **E2, escape pod** (Executive Suite). **Proposal:** it needs a condition,
  such as power restored at the Server Chapel and/or a key. It takes two
  players and works once per raid.
- **E3, maintenance airlock** (north-east corner of the Scriptorium).
  **Proposal:** it opens only after the first Toll.

### The Toll

**Proposal:** two beats on the existing timer:

- At 5:00 left, a pulse that is felt everywhere: lights dim, every phone rings
  at once and the furnace flares. It is a warning, and E3 opens.
- At 1:00 left, the big one. The building starts ringing continuously, so
  anyone still inside knows to run.

### Locks and keys

**Proposal:** the Bond Vault keycard spawns in either the Executive Suite or
the foreman's locker in the Quarters.

## Open questions

These change the code, not just the level, so they need a decision before the
greybox goes in:

1. Should the freight lift need calling down, or stay a plain hold-to-extract
   zone?
2. What should unlock the escape pod: power at the Server Chapel, a key, or
   both? Is a two-player limit wanted?
3. Should the third extraction (the airlock that opens after the first Toll)
   exist?
4. Keycards and locked doors: build them now, or leave the vault open for the
   greybox?
5. Is the 10-minute raid with Toll beats at 5:00 and 1:00 right for a map this
   size?

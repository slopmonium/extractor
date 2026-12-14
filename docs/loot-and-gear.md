# Loot and gear

A plan, built in stages: stage 1 (items, stash and loadout) is in the game.
It covers what players carry into a raid, what they find there, what they
keep, and how loot is spread through Foundry 7.

- [Decisions](#decisions)
- [The loop](#the-loop)
- [Gear and slots](#gear-and-slots)
- [Items](#items)
- [Containers](#containers)
- [Distribution in Foundry 7](#distribution-in-foundry-7)
- [Death and the end of a raid](#death-and-the-end-of-a-raid)
- [How it fits the code](#how-it-fits-the-code)
- [Stages](#stages)
- [Later ideas](#later-ideas)

## Decisions

| Question | Decision |
|----------|----------|
| Death | Final for the raid: no respawn. |
| Gear risk | Players bring gear from their stash and lose everything they carry if they die. |
| Loot in co-op | Per player: each player sees their own copy of every container, only they can see it, rolled at random for them each raid. Two players rarely find the same thing in one container. |
| Inventory | Fixed slots, no grid or weight. Works on touch screens. |
| Meta | A stash and a value score. Traders and crafting come later. |
| Starter weapon | A free Service carbine whenever a player has no weapon left. |
| Death drops | Nothing drops; a dead player's kit is gone (see [Later ideas](#later-ideas)). |

## The loop

1. **Lobby.** Each player picks gear from their stash into their slots
   (the **Loadout** button). Solo play stops in the lobby too, so the kit
   can be set before going in.
2. **Raid.** Search containers, take what fits.
3. **Extract.** Everything carried goes into the stash; worn gear stays
   worn for the next raid. The results show what came out and what it is
   worth.
4. **Die, or still be inside when the timer runs out.** Everything carried
   and worn is gone. Leaving the session or quitting the game mid-raid
   counts the same: the kit is marked at risk when the raid starts and
   cleared on the next launch if the raid never settled.

The stash is saved on each player's own machine, like the rest of the game's
per-player state: `user://stash.json`, or `user://stash-NAME.json` when the
game starts with `--profile=NAME` (handy for running several copies on one
machine).

**A new player** starts with the Service carbine worn and a Shift vest,
Satchel and three Bandage rolls in the stash.

**Never locked out.** When a player has no weapon anywhere (worn, carried
or in the stash), they get a free Service carbine, worn if the weapon slot
is empty. Going into a raid unarmed is allowed; the HUD says "No weapon".

## Gear and slots

| Slot | Holds | Notes |
|------|-------|-------|
| Weapon | One weapon | Sets the gun's damage, fire rate, magazine and reload. Ammo stays unlimited for now. |
| Armor | One armor | Takes a share of incoming damage until its durability runs out. |
| Pack | One backpack | Adds carry slots. |
| Carry | 4 slots, plus the pack's | Each slot holds one stack of one item. Found loot and meds go here. |

There are no headshots yet, so there is no helmet slot. One can be added
when hits know where they landed.

## Items

Items are data: one resource file each, holding a name, category, rarity,
value, stack size and the stats for its category. Adding an item means
adding a file.

Rarities, by colour: **common** (grey), **uncommon** (green), **rare**
(blue), **relic** (gold). Values are in *marks*.

The starting set (19 items):

| Item | Category | Rarity | Stats | Stack | Value |
|------|----------|--------|-------|-------|-------|
| Service carbine | weapon | common | 25 damage, 9/s, 30 rounds, 1.6 s reload (today's gun) | 1 | 200 |
| Rivet SMG | weapon | uncommon | 16 damage, 14/s, 40 rounds, 1.8 s reload | 1 | 450 |
| Foreman's rifle | weapon | rare | 45 damage, 3.5/s, 12 rounds, 2.0 s reload | 1 | 900 |
| Shift vest | armor | common | takes 20% of damage, 60 durability | 1 | 150 |
| Warden coat | armor | uncommon | takes 30%, 100 durability | 1 | 400 |
| Ward plate | armor | rare | takes 45%, 160 durability | 1 | 1000 |
| Satchel | pack | common | +4 carry slots | 1 | 100 |
| Hauler pack | pack | uncommon | +8 carry slots | 1 | 350 |
| Freight frame | pack | rare | +12 carry slots | 1 | 800 |
| Bandage roll | med | common | +25 health, 1.5 s to use | 3 | 40 |
| Ward salve | med | uncommon | +60 health, 3 s to use | 2 | 150 |
| Crystal shard | valuable | common | | 5 | 60 |
| Etched wafer | valuable | uncommon | | 3 | 180 |
| Choir phone | valuable | uncommon | | 2 | 220 |
| Firmware drive | valuable | rare | | 1 | 500 |
| Sealed contract | valuable | rare | | 1 | 700 |
| Corvane signet | valuable | rare | | 1 | 850 |
| Lantern fragment | valuable | relic | | 1 | 1500 |
| Lantern ember | valuable | relic | Toll only, see below | 1 | 4000 |

Armor wears down as it absorbs damage, and its durability is saved with it,
so armor is slowly used up over raids.

## Containers

A container is a thing in the map you search: look at it, hold **E** (or
**USE**), and a panel shows what is inside. Take items one at a time into
free carry slots.

- **Searching takes time:** 1.5 s for small containers, 3 s for large ones.
  Letting go stops the search.
- **Contents are rolled per player** when the raid starts. Each container
  has a loot table (weighted entries, how many items, a chance of being
  empty). Places are fixed; what is in them changes every raid.
- **What a teammate takes doesn't affect you:** your copy of the container
  is still full.

| Kind | Found in | Mostly holds |
|------|----------|--------------|
| Cask or crate | Receiving, Seedhouse | crystal shards, bandages, satchels |
| Locker | Quarters, Choir Loft | meds, armor, packs, small valuables |
| Desk | Receiving office, Executive Suite | wafers, phones, contracts, signets |
| Server rack | Server Chapel | firmware drives, wafers |
| Phone booth | Ringing Room | choir phones |
| Conveyor bin | Scriptorium | etched wafers, crystal |
| Weapon case | Gate Lobby security post, Bond Vault | weapons, armor |
| Fallen worker | corridors, anywhere | a little of everything common |
| Vault shelf | Bond Vault | contracts, signets, Lantern fragments |
| The cradle | Lantern Furnace | Lantern fragments; the ember at the Toll |

## Distribution in Foundry 7

Loot follows the map's tiers: low at the edges, mid on the main lanes,
high in the centre and behind locks. There are about 52 containers, so a
player who loots 10–15 in a raid has to choose. The pack, not the map,
limits how much comes out.

| Room | Tier | Containers |
|------|------|------------|
| Freight Receiving | low | 6: casks on the staging lanes and the lift, the office desk, the freighter's hold |
| Seedhouse | low | 6: harvest crates, the seed store, the cutting table, fallen workers in the maze |
| Shift Quarters & Canteen | low | 7: lockers, the foreman's locker (a pod key spot already), canteen |
| Gate Lobby | mid | 2: the security post's weapon case and desk |
| Pipe Gallery, Loading Spine | low | 2: fallen workers |
| Scriptorium Line | mid | 6: conveyor bins, along the gantry |
| Ringing Room | mid | 6: phone booths, deep in the rows |
| Choir Loft | mid | 5: singers' lockers |
| Server Chapel | mid | 4: racks by the altar (on the way to the breaker) |
| Bond Vault | high | 3: vault shelves, a weapon case |
| Executive Suite | high | 3: the board table, the chairman's desk (a dead end by the pod) |
| Lantern Furnace | high | 2 around the cradle, plus the ember |

Roughly, a low container is worth about 120 marks, a mid one 300 and a high
one 900. The safe outer loop pays the least per minute; the furnace and the
upper rooms pay the most.

**The Lantern ember.** At the first Toll, when the lights fail and the
airlock opens, an ember appears in the furnace cradle, worth more than
anything else in the raid. It pulls players into the most exposed room at
the most dangerous moment. Being per-player loot, every player can take
their own.

## Death and the end of a raid

- **A dead player stays dead** until the next raid. Everything they carried
  and wore is lost; nothing drops.
- **While dead**, the camera follows a living teammate (or the map's
  overview camera when nobody is left), with "Lost in the foundry" on
  screen.
- **The raid ends** when everyone has extracted or died, or when the timer
  runs out. Anyone still inside then is left behind and loses the same as
  a death.
- **Outcomes:** *extracted*, *killed*, *left behind*. The lobby shows each
  player's outcome and the value they brought out.
- **The test range keeps respawning** for testing: each map says whether
  its raids allow respawns.

Until there are enemies nothing in a raid hurts players (shots don't hit
teammates), so armor and meds can only be tested on purpose (see
[Stages](#stages)).

## How it fits the code

Each piece has one job; the arrows are the only links between them.

| Piece | Kind | Job |
|-------|------|-----|
| `ItemDefinition` and subclasses (`WeaponItem`, `ArmorItem`, `PackItem`, `MedItem`) | Resource | What an item is. Data only. |
| `ItemCatalog` | Resource | Finds a definition by id, for saving and loading. |
| `ItemStack` | RefCounted | One stack in a slot: definition, count, durability. |
| `Kit` | RefCounted | The slots and their rules: worn weapon, armor and pack; carry slots from the pack. Adds, removes, merges stacks; emits `changed`. Knows nothing about UI or saving. |
| `Stash` | RefCounted | The player's kept items, their kit, and whether the kit is at risk in a raid. |
| `StashStore` | RefCounted | Reads and writes a stash as JSON under `user://`, one file per profile. |
| `GearKeeper` | Node in main | Applies the stash rules: wear, carry, put back, stake a kit, keep it, forfeit it, the starter carbine. Saves after every change. |
| `RaidStakes` | Node in main | Watches the raid for this player: stakes the kit on entry, keeps it on extraction, forfeits it otherwise. |
| `Inventory` | Node on the player | Holds the kit on the owner's machine. |
| `Loadout` | Node on the player | Applies worn gear: weapon stats into `HitscanWeapon` (or an empty hand). Armor into `Health` comes in stage 4. |
| `LootTable` | Resource | Rolls a list of stacks from a random number generator. |
| `LootContainer` | Map node with an `Interactable` | Holds a table; rolls this player's contents at raid start; searched by holding E. |
| `RaidLoot` | Raid feature (`attach(raid, map)`) | At raid start, seeds every container on this machine; at the Toll, adds the ember. |
| `RaidOutcome` | Node | On extraction, moves the inventory into the stash; on death or left behind, clears it. |
| UI | Control scenes | Loadout screen from the lobby (`LoadoutScreen`, `ItemButton`), inventory and search panels in the raid, the value in the results. |

What changes in code that exists:

- `Health` gets a damage filter, so worn armor can take its share without
  `Health` knowing about armor.
- `Interactable` gets a hold time, so containers search while held.
- `RaidRoster` and `PlayerSpawner` stop respawning in raids on maps that
  don't allow it, and the raid gains the *killed* outcome.

**Networking stays small.** Loot is per player, so rolling, searching and
taking happen on each player's own machine and are never sent. Only what
other machines must see is shared: who died (already synced) and, later,
what gear a player is visibly wearing.

## Stages

Each stage is playable, tested with the scripted player like the maps, and
committed on its own.

1. **Items, stash and loadout** (done). Item resources and the starting
   set, the stash file, the loadout screen from the lobby, the starter
   carbine. Worn weapon and pack apply in the raid. Extracting keeps the
   kit; being left behind or leaving mid-raid loses it.
2. **Containers and looting.** Loot tables, hold-to-search, the search and
   inventory panels (keyboard and touch), the ~52 containers in Foundry 7,
   value in the results.
3. **Death is final.** No respawn in raids, losses on death and time-out,
   spectating, the *killed* outcome. The test range keeps respawning.
4. **Armor, meds and the ember.** Armor's damage share and durability,
   using meds (a key and a touch button), the Lantern ember at the Toll.
   Until enemies exist, the test range gets a turret dummy that shoots back,
   to test armor and meds.

## Later ideas

- **Partial rewards for a teammate's bag.** Nothing drops on death for now.
  Later, a teammate who extracts with a dead player's bag could earn that
  player part of its value.

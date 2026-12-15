# Loot and gear

A plan, built in stages: stages 1 (items, stash and loadout), 2
(containers and looting) and 3 (death is final) are in the game.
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
| Searching | Opening a container is instant; its items turn up one at a time while it stays open. |
| While looting | The player stands still (no moving or shooting) until the screen closes. |
| Item moves | Take from a container and put back into it; nothing is ever dropped on the floor. |
| Results | The lobby shows every raider's haul in marks, not just your own. |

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
| Armor | One armor | Takes its share of each hit out of its durability; the rest reaches health. Worn out, it stays on but stops nothing. Its value falls with the durability it has left, and the wear is kept in the stash. |
| Pack | One backpack | Adds carry slots. |
| Carry | 4 slots, plus the pack's | Each slot holds one stack of one item. Found loot and meds go here. |

**Using meds.** H (or MED on touch screens) starts the carried med that
heals least, so bandages go before salves; tapping a med in the bag uses
that one. A med takes its use time and heals only when done, never past
full health. Meanwhile the player walks at 40% speed; firing, sprinting or
pressing H again stops it and nothing is used up. At full health, or with
no meds, the HUD says so.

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

A container is a thing in the map you search: look at it and press **E**
(or **USE**). The loot screen opens with the container on the left and you
on the right (worn gear and bag), and the player stands still until it
closes (**E**, **Tab**, **Esc** or **Close**).

- **Items turn up one at a time** while it is open: 0.6 s each in small
  containers, 0.9 s in large ones, plus 0.3 s for uncommon, 0.7 s for rare
  and 1.2 s for relic items. A last sweep (60% of that) says nothing else
  is there. Closing pauses the search; reopening carries on. The prompt
  says **Search**, then **Open** once it is done, and *(empty)* when
  nothing is left.
- **Taking:** tap an item. Gear for an empty worn slot is put on; anything
  else goes into the bag, topping up stacks first. With no room, nothing
  moves and the screen says so.
- **Putting back:** tap one of your carried items, or worn gear, to put it
  in the container (once it has been searched, up to 8 stacks). A pack
  only comes off if what it carries still fits.
- **The bag alone** (**Tab** or **I**, **BAG** on touch screens): tap
  carried gear to wear it (swapping with what is worn) and worn gear to
  move it into the bag.
- **Contents are rolled per player** when the raid starts, on each
  player's own machine, and never sent. Each container has a loot table
  (weighted entries, how many finds, a chance of being empty). Places are
  fixed; what is in them changes every raid.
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
high in the centre and behind locks. There are 52 containers (under the
map's `Loot` node, one group per room), so a
player who loots 10–15 in a raid has to choose. The pack, not the map,
limits how much comes out.

| Room | Tier | Containers |
|------|------|------------|
| Room | Tier | Containers |
|------|------|------------|
| Freight Receiving | low | 6: four crates, the office desk, a crate in the freighter's hold |
| Seedhouse | low | 6: four crates, two fallen workers in the maze |
| Shift Quarters & Canteen | low | 7: five lockers, a canteen crate, a fallen worker |
| Gate Lobby | mid | 2: a weapon case and a desk |
| Pipe Gallery, Loading Spine | low | 2: a fallen worker in each |
| Scriptorium Line | mid | 6: conveyor bins |
| Ringing Room | mid | 6: phone booths against the booth rows |
| Choir Loft | mid | 5: singers' lockers |
| Server Chapel | mid | 4: server racks |
| Bond Vault | high | 3: two vault shelves, a weapon case |
| Executive Suite | high | 3: two desks, a vault shelf |
| Lantern Furnace | high | 2 cradles around the empty cradle, plus the ember (stage 4) |

Every container stands on flat floor with its back to a wall (the cradles
stand free), with room in front to stand, and the scripted player checks
that each one can be aimed at and searched from there.

Average value of one container, from its loot table (and how often it is
empty): crate 127 (20%), fallen worker 113 (30%), locker 264 (15%), phone
booth 303 (20%), server rack 363 (15%), conveyor bin 377 (15%), desk 451
(15%), weapon case 553 (10%), cradle 933 (20%), vault shelf 1127 (5%).
Roughly, a low container is worth about 120 marks, a mid one 300 and a high
one 900. The safe outer loop pays the least per minute; the furnace and the
upper rooms pay the most.

**The Lantern ember.** At the first Toll, when the lights fail and the
airlock opens, an ember appears in the furnace cradle, worth more than
anything else in the raid. It pulls players into the most exposed room at
the most dangerous moment. Being per-player loot, every player can take
their own. The cradle in the middle of the furnace is cold ("The cradle is
cold until the Bell tolls") until then; at the Toll every machine puts an
ember in its own player's copy, and the announcement says so.

## Death and the end of a raid

- **A dead player stays dead** until the next raid. Everything they carried
  and wore is lost; nothing drops (the pod key still falls where they
  died). Their view stays on their body for 2.5 s ("Dead" on the HUD),
  then they are out of the raid.
- **While dead**, the camera follows a living teammate from over their
  shoulder (or shows the map's overview when nobody is left), with "Lost
  in the foundry" and whom you are watching on screen. **Next raider**
  switches between teammates; **Back to lobby** stops watching (the lobby
  then says how long the raid has left). The view comes back to the lobby
  by itself when the raid ends.
- **The raid ends** when everyone has extracted or died, or when the timer
  runs out. Anyone still inside then is left behind and loses the same as
  a death.
- **Outcomes:** *extracted*, *killed*, *left behind*. The lobby shows each
  player's outcome and the value they brought out.
- **The test range keeps respawning** for testing: each map says whether
  its raids allow respawns (`respawns_in_raids` on the map's root; off on
  Foundry 7).

Until there are enemies nothing in a raid hurts players (shots don't hit
teammates). The test range has a damage pad (10 a second while standing
on it) to try armor and meds.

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
| `Loadout` | Node on the player | Applies worn gear: weapon stats into `HitscanWeapon` (or an empty hand). |
| `BodyArmor` | Node on the player | A damage filter on `Health`: the worn armor takes its share of each hit and wears down. `Health` only knows it has filters. |
| `MedUser` | Node on the player | Uses meds: the H key's press, the use time, the slow walk, cancelling, healing and using up one from the kit. |
| `TollOffering` | Foundry 7 node | At a beat of the Toll, stocks a container (sealed until then) for this machine's player: the ember in the furnace cradle. |
| `DamagePad` | Map node | Hurts the players standing on it, each on their own machine. On the test range. |
| `LootEntry`, `LootTable` | Resource | A weighted line of a table; a table rolls a list of stacks from a random number generator. One table per kind of container (`src/loot/tables/`). |
| `LootCache` | RefCounted | One player's copy of a container: what is still hidden, what was found, the search's progress, taking and putting back. |
| `LootContainer` | Map node, a raid feature | Builds its box and the `Interactable` players aim at; rolls this player's copy when a raid they are in starts and drops it when it ends; searches while open. One scene per kind (`src/loot/kinds/`). |
| `LootMoves` | Static rules | The moves between a kit and an open container (take, put back, take off, wear), so nothing is lost and nothing overflows. |
| `Raid` and `RaidRoster` | Nodes in main | The raid keeps who was killed (the *killed* outcome) alongside who extracted. On maps without respawns, the roster on the host marks a dying player killed and takes their body out after a moment; the raid ends once nobody is left inside. |
| `Spectator` | Camera in main | Follows a living raider over the shoulder for a player who is out, or shows the overview. `SpectateView` is the bar over it. |
| `RaidHauls` | Node in main | Each machine reports its own haul to the host on extraction; the host tells everyone. Cleared when a raid starts. |
| UI | Control scenes | Loadout screen from the lobby (`LoadoutScreen`, `ItemButton`), the loot screen in the raid (`LootScreen`), the haul in the lobby's rows. |

**Networking stays small.** Loot is per player, so rolling, searching and
taking happen on each player's own machine and are never sent. Only what
other machines must see is shared: each raider's haul (one number), who
died (already synced) and, later, what gear a player is visibly wearing.

## Stages

Each stage is playable, tested with the scripted player like the maps, and
committed on its own.

1. **Items, stash and loadout** (done). Item resources and the starting
   set, the stash file, the loadout screen from the lobby, the starter
   carbine. Worn weapon and pack apply in the raid. Extracting keeps the
   kit; being left behind or leaving mid-raid loses it.
2. **Containers and looting** (done). Loot tables, the loot screen with
   items turning up one at a time (keyboard and touch), the bag on Tab or
   BAG, the 52 containers in Foundry 7 and five on the test range, every
   raider's haul in the results.
3. **Death is final** (done). No respawn in raids, losses on death and
   time-out, spectating, the *killed* outcome. The test range keeps
   respawning.
4. **Armor, meds and the ember** (done). Armor's damage share and
   durability, using meds (H, MED or a tap in the bag), the Lantern ember
   in the furnace cradle at the first Toll. Until enemies exist, the test
   range has a damage pad to test armor and meds.

## Later ideas

- **Partial rewards for a teammate's bag.** Nothing drops on death for now.
  Later, a teammate who extracts with a dead player's bag could earn that
  player part of its value.

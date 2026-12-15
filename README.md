# Extractor

A stripped-down co-op PvE extraction FPS for friends, built with Godot 4.8 for
desktop (Linux, Windows) and the browser, including phones and tablets.

**Play in the browser:** https://slopmonium.github.io/extractor/ (deployed
from `main`). On a phone, add it to the home screen to play fullscreen; it is
an installable PWA, landscape only.

Desktop builds are attached to [releases](../../releases) (`v*` tags) and to
every workflow run as artifacts.

## Status

Co-op raids on Foundry 7 (a greybox for now), for parties of up to four:

1. **Main menu.** Host a co-op party, play solo, or connect directly by
   address.
2. **Lobby.** The party gathers between raids (solo play stops here too):
   everyone sets their kit under **Loadout**, readies up, and the host
   begins the raid. Friends who join while a raid is running wait here
   for the next one.
3. **Raid.** Ten minutes to get out through an extraction: the freight lift
   (hold it for 30 seconds), the escape pod (restore its power and bring it
   the pod key first) or the airlock (open once the Bell tolls at 5:00).
   Whoever is still inside when time runs out is left behind. Death is
   final: a dead raider watches their teammates until the raid ends (the
   test range still respawns). There are target dummies to shoot; enemies
   come next.
4. **Back to the lobby**, where each raider's outcome (extracted, with what
   they brought out, killed or left behind) is shown until the next raid.

On desktop, co-op goes through **Steam** (friends-only lobbies, invites from
the Steam overlay, "Join game" from the friends list) when Steam is running,
and **direct connect** by address otherwise. The browser version plays solo:
browsers have neither Steam nor the UDP connections direct connect needs.

## Controls

| | Keyboard and mouse | Touch |
| --- | --- | --- |
| Move | WASD | Left thumb (a stick appears where you touch) |
| Sprint | Shift | Push the stick all the way forward |
| Look | Mouse | Drag anywhere on the right |
| Fire | Left click | FIRE (drag on it to aim while firing) |
| Jump | Space | JUMP |
| Crouch | Ctrl or C (hold) | CROUCH (toggle) |
| Reload | R | RELOAD |
| Use, search | E | USE |
| Use a med | H | MED |
| Bag | Tab or I | BAG |
| Pause | Esc | II |
| Network info | F3 | |

The game switches between the two sets by itself, from whatever you touched
last. Look sensitivity is under Settings.

## Running it

Open the folder in Godot 4.8 and press Play. For Steam, first add the
[GodotSteam](https://codeberg.org/godotsteam/godotsteam) extension (pinned and
hash-checked; it isn't committed). Without it the game runs the same, minus
Steam:

```bash
bash build/get-godotsteam.sh    # into addons/godotsteam/
```

The first time Godot opens the project with the extension, it may crash as it
closes; open it again.

### Playing together

- **Steam.** With Steam running, **Host co-op** creates a friends-only lobby.
  Invite friends with **Invite friends** in the lobby (the Steam overlay,
  Shift+Tab), or they pick **Join game** on you in their friends list. No
  ports to open: traffic goes through Steam's relay network.
- **Direct connect.** One player clicks **Host** in the Direct connect card
  and the others enter the host's address and click **Join**. UDP port 24565
  must be reachable on the host (forwarded on the router, or over a VPN such
  as Tailscale). Without Steam, **Host co-op** does the same.

Command-line options (after `--`) skip the menu and go straight to a direct
connect lobby:

```bash
godot --path . -- --host            # host on the default port (24565)
godot --path . -- --host=7000       # host on another port
godot --path . -- --join=10.0.0.5   # join a host (add :port if needed)
```

To test locally, run several instances: one with `--host`, the others with
`--join=127.0.0.1`. If the connection fails or the host leaves, the game goes
back to the main menu and says why.

### Steam App ID

The game uses Valve's public test app, **480** ("Spacewar"), so Steam shows you
as playing Spacewar. That's fine for development: friends can invite and join
each other while running the game outside Steam. For a real release, register
the game on Steamworks and set its App ID in **Project Settings >
Extractor > Steam > App Id** (`extractor/steam/app_id` in `project.godot`).
Testing Steam needs two machines (or a machine and a VM) signed in to two
Steam accounts that are friends.

## Architecture

Small components, each doing one job, wired together by `src/app/main.gd`
(the composition root):

```
src/
  app/        main.gd (wiring, and menu > lobby > raid), player_controls.gd
              (keyboard/mouse vs touch, play/stop), mobile_rendering.gd
  session/    Session (interface), OfflineSession (solo), ENet session (direct
              connect), SteamSession (Steam lobbies), SessionFactory
  platform/   SteamPlatform (starts Steam, reports join requests)
  lobby/      Lobby (the party: names and ready flags, kept by the host)
  net/        PlayerStateSync + SnapshotBuffer (remote player movement),
              HealthSync, ShotRelay
  raid/       Raid (timer, participants and outcomes), RaidRoster (who is in
              the world), ExtractionZone, RaidStakes (kit at stake in a raid),
              RaidHauls (what each raider brought out), Spectator (the
              view of a raider who is out)
  items/      ItemDefinition and its kinds, ItemCatalog, ItemStack, Kit (the
              slots), Stash, StashStore (saving), GearKeeper (stash rules);
              data/ holds one .tres per item
  loot/       LootTable + LootEntry, LootCache (one player's copy of a
              container), LootContainer, LootMoves; tables/ and kinds/
              (one table and one scene per kind of container)
  player/     Player (CharacterBody3D) and its parts: PlayerMotor (movement),
              PlayerLook (simulated view), FirstPersonCamera (what you see),
              Interactor (what you can use), Inventory (the kit), Loadout
              (worn gear into the gun), BodyArmor (armor's share of each
              hit), MedUser (using meds), PlayerSpawner, input sources
  interaction/ Interactable (something a player uses with E / USE)
  maps/       GameMap (a map's root), MapCatalog (which map: --map=ID),
              SpawnLayout (entries the party spawns at), test_range/,
              foundry_7/ (the scene, plus Toll, TollGate, TollLights,
              PodKey and EscapePod)
  combat/     Health, HitscanWeapon, ViewModel, ImpactSpawner
  world/      GreyboxBlock (+ grid shader), TargetDummy, KillVolume
  ui/         screens/ (MainMenuScreen, LobbyScreen, LoadoutScreen,
              LootScreen, SpectateView, ItemButton, PauseMenu,
              SettingsDialog), ScreenRouter (which screen shows), Hud,
              RaidHud, Crosshair, NetDebugOverlay, TouchControls,
              MouseCapture, InputModeTracker, OrientationGuard
    theme/    ArcanePalette (design tokens) and arcane_theme.tres
    arcane/   Arcane components: Ornament, CornerFrame, StarfieldBackdrop,
              StatBar, Badge, Avatar
```

### Networking

It's co-op among friends, so the netcode trusts the clients, which keeps it
small:

- **Each player owns its player.** Your machine moves and shoots your player
  with no round trip. It publishes position, view and crouch height 30 times a
  second (a `MultiplayerSynchronizer`). Other machines show remote players
  100 ms in the past, interpolating between received states (`SnapshotBuffer`),
  so they move smoothly despite jitter. Physics interpolation smooths them
  further at any refresh rate.
- **The host owns the world.** It decides who has a player (`PlayerSpawner`, a
  `MultiplayerSpawner`, which also catches up late joiners), runs the raid,
  and owns the target dummies.
- **Damage goes to the owner.** Shots are traced on the shooter's machine.
  Damage to something another machine owns is sent there (`HealthSync`), and
  the owner tells everyone the new health. Shots pass through teammates (no
  friendly fire), and `ShotRelay` shows every shot's impact everywhere.

Other seams:

- **Input frames.** A player never reads devices. Each physics tick it takes
  one `PlayerInputFrame` (move, view angles, buttons) from its
  `PlayerInputSource` and hands it to the motor and the weapon, so keyboard
  and mouse, touch and scripted tests are interchangeable.
- **Sessions.** Gameplay asks the `Session` who is playing (`started`,
  `peer_joined`, `peer_left`) and never touches the transport, so solo, direct
  connect (ENet) and Steam (and any later transport, e.g. WebRTC for
  browsers) are interchangeable. Steam is only reached through
  `Engine.get_singleton`, so the code runs unchanged without the extension.
- **Lobby and raid.** The host keeps the party list (`Lobby`) and runs the raid
  (`Raid`), and sends both to everyone; the others ask the host for changes
  (ready up, extract). The screens only read them and report what was
  clicked.
- **Simulation vs presentation.** Movement and shooting run on physics ticks
  from input frames; the camera, view model, impacts and HUD only react.
  Physics interpolation smooths movement between ticks at any refresh rate;
  the camera follows the interpolated eye but takes the newest view angles
  directly, so looking around never lags the mouse.

## UI theme

The UI follows [Arcane UI](https://github.com/slopmonium/arcane-ui): Obsidian
surfaces, parchment text, a gilded accent for the one main action of each
screen, Cinzel for titles, Geist for text and Geist Mono for numbers.
`src/ui/theme/arcane_palette.gd` holds its tokens, and `build/build_theme.gd`
turns them into `src/ui/theme/arcane_theme.tres`, the project's theme, with
type variations named after Arcane's: `PrimaryButton`, `SecondaryButton`,
`GhostButton`, `DestructiveButton`, `FeaturedPanel`, `InsetPanel`,
`TitleLabel`, `EyebrowLabel`, `HealthBar` and so on (the full list is at the
top of the script). After changing either, regenerate it:

```bash
godot --headless --path . --script res://build/build_theme.gd
```

Fonts are under the SIL Open Font License and icons are from Lucide (ISC):
see `assets/fonts` and `assets/icons`.

## Maps

Raids are played on **Foundry 7**, Corvane's abandoned sigil foundry: see
[docs/maps/foundry-7](docs/maps/foundry-7/README.md) for its story, plans,
extractions (a 30 s freight lift, an escape pod that needs power and a carried
key, and an airlock that opens when the Bell tolls) and how the scene is laid
out. The old greybox test range is kept for automated tests: pass `--map=test_range`
after `--` to play it.

## Loot and gear

Each player has a stash, saved on their own machine. From the lobby,
**Loadout** opens the kit: a worn weapon, armor and pack, and carry slots
(four, plus the pack's). The worn weapon sets the gun in the raid.
Extracting moves carried items into the stash; dying (for good, on real
maps), being left behind or leaving mid-raid loses the whole kit. A player with no weapon left gets a
free Service carbine. `--profile=NAME` keeps a separate stash, for running
several copies on one machine.

In a raid, **E** on a crate, locker, desk or any of the 52 containers in
Foundry 7 opens it beside your bag: items turn up one at a time while it is
open, and you stand still until you close it. Tap an item to take it and
one of yours to put it back; **Tab** (or **BAG**) opens the bag on its own.
Every player gets their own copy of each container, rolled for them each
raid. The lobby shows what each raider brought out. Worn armor takes its
share of each hit and wears down; **H** (or **MED**, or a tap in the bag)
uses a med, walking slowly until it is done. At the first Toll, a Lantern
ember waits for each player in the furnace cradle. The test range's red
pad hurts, to try armor and meds. The full plan:
[docs/loot-and-gear.md](docs/loot-and-gear.md).

## Building and releasing

GitHub Actions builds everything: see [docs/building.md](docs/building.md).
In short, the engine's export templates are compiled from source with
everything the game doesn't use left out (and cached), the game is exported
and smoke-tested, the web version goes to GitHub Pages on every push to
`main`, and a `v*` tag publishes a release.

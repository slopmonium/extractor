# Extractor

A stripped-down co-op PvE extraction FPS for friends, built with Godot 4.8 for
desktop (Linux, Windows) and the browser, including phones and tablets.

**Play in the browser:** https://slopmonium.github.io/extractor/ (deployed
from `main`). On a phone, add it to the home screen to play fullscreen; it is
an installable PWA, landscape only.

Desktop builds are attached to [releases](../../releases) (`v*` tags) and to
every workflow run as artifacts.

## Status

Co-op raids on a greybox test map: each raid lasts 10 minutes, and you get out
by standing in a green extraction zone for 5 seconds. Whoever is still inside
when time runs out is left behind. A new raid starts 8 seconds after the last
one ends. There are target dummies to shoot; enemies come next.

Desktop players can host or join a session from the menu (Co-op). The browser
version plays alone: browsers can't open the UDP connections ENet needs.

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
| Menu | Esc or Tab | II |
| Network info | F3 | |

The game switches between the two sets by itself, from whatever you touched
last before pressing Play. Mouse sensitivity is in the menu.

## Running it

Open the folder in Godot 4.8 and press Play. To play together, one player
clicks **Host** in the menu and the others type the host's address and click
**Join** (UDP port 24565 must be reachable on the host, e.g. forwarded on the
router or over a VPN such as Tailscale). Command-line options (after `--`) do
the same:

```bash
godot --path . -- --host            # host on the default port (24565)
godot --path . -- --host=7000       # host on another port
godot --path . -- --join=10.0.0.5   # join a host (add :port if needed)
```

Without options, and always in the browser, it plays offline. If the
connection fails or the host leaves, the game falls back to offline.

To test locally, run several instances: one with `--host`, the others with
`--join=127.0.0.1`.

## Architecture

Small components, each doing one job, wired together by `src/app/main.gd`
(the composition root):

```
src/
  app/        main.gd (wiring), player_controls.gd (keyboard/mouse vs touch,
              play/stop), mobile_rendering.gd
  session/    Session (interface), OfflineSession, ENet session, SessionFactory
  net/        PlayerStateSync + SnapshotBuffer (remote player movement),
              HealthSync, ShotRelay
  raid/       Raid (timer and outcome), RaidRoster (who is in the world),
              ExtractionZone
  player/     Player (CharacterBody3D) and its parts: PlayerMotor (movement),
              PlayerLook (simulated view), FirstPersonCamera (what you see),
              PlayerSpawner, and the input sources
  combat/     Health, HitscanWeapon, ViewModel, ImpactSpawner
  world/      TestMap, GreyboxBlock (+ grid shader), TargetDummy, KillVolume
  ui/         Hud, RaidHud, Crosshair, GameMenu, NetworkPanel,
              NetDebugOverlay, TouchControls, MouseCapture, InputModeTracker,
              OrientationGuard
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
- **Sessions.** Gameplay asks the `Session` who is playing (`peer_joined`,
  `peer_left`) and never touches the transport, so offline and ENet (and any
  later transport, e.g. WebRTC for browsers) are interchangeable.
- **Simulation vs presentation.** Movement and shooting run on physics ticks
  from input frames; the camera, view model, impacts and HUD only react.
  Physics interpolation smooths movement between ticks at any refresh rate;
  the camera follows the interpolated eye but takes the newest view angles
  directly, so looking around never lags the mouse.

## Building and releasing

GitHub Actions builds everything: see [docs/building.md](docs/building.md).
In short, the engine's export templates are compiled from source with
everything the game doesn't use left out (and cached), the game is exported
and smoke-tested, the web version goes to GitHub Pages on every push to
`main`, and a `v*` tag publishes a release.

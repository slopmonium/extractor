# Extractor

A stripped-down multiplayer extraction FPS, built with Godot 4.8 for desktop
(Linux, Windows) and the browser, including phones and tablets.

**Play in the browser:** https://slopmonium.github.io/extractor/ (deployed
from `main`). On a phone, add it to the home screen to play fullscreen; it is
an installable PWA, landscape only.

Desktop builds are attached to [releases](../../releases) (`v*` tags) and to
every workflow run as artifacts.

## Status

A first-person template: movement, a hitscan weapon, a greybox test map with
target dummies, a HUD and a menu. Single-player for now, structured for
multiplayer (see [Architecture](#architecture)).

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

The game switches between the two sets by itself, from whatever you touched
last before pressing Play. Mouse sensitivity is in the menu.

## Running it

Open the folder in Godot 4.8 and press Play. Command-line options (after
`--`) choose how a desktop build plays:

```bash
godot --path . -- --host            # host on the default port (24565)
godot --path . -- --host=7000       # host on another port
godot --path . -- --join=10.0.0.5   # join a host (add :port if needed)
```

Without options, and always in the browser (no UDP there), it plays offline.
Joining connects over ENet and spawns every peer's player; replicating their
movement is the next step.

## Architecture

Small components, each doing one job, wired together by `src/app/main.gd`
(the composition root):

```
src/
  app/        main.gd (wiring), player_controls.gd (keyboard/mouse vs touch,
              play/stop), mobile_rendering.gd
  session/    Session (interface), OfflineSession, ENet session, SessionFactory
  player/     Player (CharacterBody3D) and its parts: PlayerMotor (movement),
              PlayerLook (simulated view), FirstPersonCamera (what you see),
              PlayerSpawner, and the input sources
  combat/     Health, HitscanWeapon, ViewModel, ImpactSpawner
  world/      TestMap, GreyboxBlock (+ grid shader), TargetDummy, KillVolume
  ui/         Hud, Crosshair, GameMenu, TouchControls, MouseCapture,
              InputModeTracker, OrientationGuard
```

The seams that make it ready for networking:

- **Input frames.** A player never reads devices. Each physics tick it takes
  one `PlayerInputFrame` (move, view angles, buttons) from its
  `PlayerInputSource` and hands it to the motor and the weapon. The keyboard
  and mouse, touch and (next) the network are just different sources.
- **Sessions.** Gameplay asks the `Session` who is playing (`peer_joined`,
  `peer_left`) and never touches the transport, so offline and ENet (and any
  later transport) are interchangeable.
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

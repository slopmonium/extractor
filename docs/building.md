# Building

`.github/workflows/build.yml` does all of this on GitHub Actions. This page
explains what it does and how to do it locally.

## What the workflow does

1. **Build profile check.** `build/extractor.gdbuild` lists the engine classes
   the game never uses, so the templates can leave them out. The job
   regenerates it and fails if the committed one is stale.
2. **Templates.** Godot's export templates for Linux, Windows and the web,
   compiled from source at the pinned commit with `build/custom.py` (only the
   engine features the game uses) and the build profile. They are cached under
   a hash of every input, so most runs only restore them.
3. **Export** with the official Godot editor, then smoke tests: the Linux
   build runs headless for 240 frames, the web build is opened in headless
   Chrome; both fail on any engine or script error, and the Linux one also if
   GodotSteam didn't load. The desktop packages hold the game with the
   GodotSteam and Steam API libraries next to it.
4. **Pages** (pushes to `main`): the web build, an installable PWA, goes to
   https://slopmonium.github.io/extractor/.
5. **Release** (`v*` tags): Linux, Windows and web packages with SHA-256 sums
   and build provenance attestations
   (`gh attestation verify <file> --repo slopmonium/extractor`).

Everything downloaded is pinned: Godot's source by commit and the editor,
GodotSteam, SCons and Emscripten by hash (`build/versions.env`,
`build/requirements.txt`); the actions by commit SHA (Dependabot updates them
weekly).

## GodotSteam

Steam comes from the [GodotSteam](https://codeberg.org/godotsteam/godotsteam)
GDExtension, which isn't committed: `build/get-godotsteam.sh` downloads the
version pinned in `build/versions.env`, checks its SHA-256 and puts the Linux
and Windows x86_64 libraries in `addons/godotsteam/` (gitignored). CI runs it
before importing the project; run it once locally too. Notes:

- The first import of the project with the extension can crash as the editor
  exits, after the import has finished; CI imports twice and requires only
  the second to succeed.
- The extension is built against Godot 4.4's interface and calls functions
  Godot keeps only as deprecated shims, so `build/custom.py` keeps
  `deprecated` on: without it, the custom templates can't load the extension.
- The web preset leaves `addons/godotsteam/` out (`exclude_filter`).
- To update it, change `GODOTSTEAM_VERSION` and `GODOTSTEAM_SHA256` (the
  SHA-256 of the release's `godotsteam-<version>-gdextension-plugin-4.4.zip`),
  run the script and test with Steam running.

## When you change the game

- **Using a new engine class** (a node or resource type the game didn't use
  before): regenerate the build profile and commit it, or CI fails at the
  first job. GodotSteam must be installed, as in CI:

  ```bash
  bash build/get-godotsteam.sh
  godot --headless --path . --import
  godot --headless --path . --script res://build/detect_classes.gd -- build/extractor.gdbuild
  ```

  Use the Godot version in `build/versions.env`.

- **Changing the UI theme's tokens or the theme builder:** regenerate
  `src/ui/theme/arcane_theme.tres` with
  `godot --headless --path . --script res://build/build_theme.gd`.

- **Using a new engine feature** switched off in `build/custom.py`: switch it
  back on there. Nothing detects this automatically, so test the exported
  game. Switched off today: **audio** (turn on `alsa` and `pulseaudio` with
  the first sound, and `module_ogg_enabled`/`module_vorbis_enabled` for
  `.ogg`), gamepads (`sdl`, `udev`), Wayland (the game runs through
  XWayland), 2D physics, navigation, XR, and all modules not listed.

The web template is built without threads (GitHub Pages can't send the
cross-origin isolation headers threads need) and without ENet (browsers have
no UDP); the web build always plays solo.

## Building templates locally (Linux)

Needs GCC, Python 3.14 (or 3.13 with `pip install zstandard`) and SCons:

```bash
pip install --require-hashes --only-binary :all: --no-deps -r build/requirements.txt
bash build/build-template.sh linuxbsd ../godot-build build/templates
# Web: also needs the pinned Emscripten.
source "$(bash build/get-emsdk.sh ../emsdk)"
bash build/build-template.sh web ../godot-build build/templates
```

Then export with the editor (`Project > Export`) or headless:

```bash
godot --headless --path . --export-release Linux dist/linux/extractor.x86_64
godot --headless --path . --export-release Web dist/web/index.html
```

To export with Godot's standard templates instead, clear **Custom Template >
Release** in the preset.

## Template cache

GitHub keeps a tag run's cache to that tag, so only runs on `main` save
templates and tag runs read `main`'s. Unused entries expire after 7 days; a
scheduled run on Mondays and Thursdays keeps them alive (GitHub stops
scheduled runs after 60 days without activity, and the next run then
rebuilds). To force a rebuild, delete the `template-*` entries under
**Actions > Caches**.

## Updating Godot

1. Update `GODOT_VERSION`, `GODOT_COMMIT` and `GODOT_EDITOR_SHA512` in
   `build/versions.env`, and SCons and Emscripten to what that release's own
   CI uses.
2. Check every `build/custom.py` option still exists (`scons --help` in the
   new source).
3. Regenerate the build profile with the new editor, rebuild and play-test.

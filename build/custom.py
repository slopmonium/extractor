# SCons profile for Extractor's export templates (Godot 4.8-stable).
# Drafted by audit_project.py from the project's contents. Every switched-off line says why;
# if the game starts using that feature, switch it back on and regenerate the build profile.
# Option names are checked against the pinned Godot source by check_options.py.

target = "template_release"
production = "yes"  # Static C++ runtime, no debug symbols.
optimize = "size_extra"  # -Os / /O1, no forced inlining. ("size" on versions without size_extra)
# lto=full, d3d12=no and metal=no are passed on the command line by build-template.sh: a profile
# file can't set them reliably (see the playbook's gotchas).
deprecated = "yes"  # GodotSteam (GDExtension, built with godot-cpp for 4.4) calls interface functions only kept as deprecated shims.

opengl3 = "yes"  # Compatibility renderer (OpenGL)
vulkan = "no"  # Compatibility renderer only
angle = "no"  # needs a prebuilt third-party SDK; native GL is used

disable_physics_2d = "yes"  # 2D physics not used (move_and_slide is CharacterBody3D's)
disable_navigation_2d = "yes"  # 2D navigation not used
disable_navigation_3d = "yes"  # 3D navigation not used
disable_xr = "yes"  # XR not used
minizip = "no"  # no run-time ZIP/PCK packs (data is embedded)
accesskit = "no"  # screen-reader bridge; needs a prebuilt SDK. Turn on (and pin the SDK) if accessibility matters
sdl = "no"  # no gamepad input

modules_enabled_by_default = "no"  # Start from nothing; add what the game needs.
module_enet_enabled = "yes"  # desktop sessions; build-template.sh turns it off for the web (no UDP in browsers). Uses ENet (src/session/enet_session.gd), ENetMultiplayerPeer (src/session/enet_session.gd)
module_freetype_enabled = "yes"  # font rasterising; any text needs it
module_gdscript_enabled = "yes"  # GDScript
module_jolt_physics_enabled = "yes"  # project selects Jolt; Godot Physics 3D is left out
module_multiplayer_enabled = "yes"  # SceneMultiplayer: without it ENet sessions do nothing, and replication needs it
module_svg_enabled = "yes"  # the default theme's icons are SVGs rendered at run time (~140 KB)
module_text_server_fb_enabled = "yes"  # simple text layout, no HarfBuzz/ICU

# Linux
x11 = "yes"
wayland = "no"  # needs wayland-scanner at build time; Wayland desktops run the game through XWayland
libdecor = "no"
dbus = "yes"  # dark-mode/portal/screensaver support through D-Bus (libdbus loads at run time; costs nothing to build)
speechd = "no"  # no TTS
fontconfig = "no"  # no system fonts
udev = "no"  # no gamepad hotplug needed
alsa = "no"  # no audio yet: the engine falls back to a dummy driver. Turn both on with the first sound
pulseaudio = "no"  # no audio yet

# Web
javascript_eval = "no"  # the game never calls JavaScriptBridge.eval()

#!/usr/bin/env bash
# Downloads the GodotSteam GDExtension pinned in versions.env, checks its
# SHA-256 and installs the Linux and Windows x86_64 libraries into
# addons/godotsteam/ (gitignored). Without it the game still runs, just
# without Steam: src/platform/steam_platform.gd only uses Steam when the
# extension is loaded.
#
#   build/get-godotsteam.sh [project dir]   (default: the repository root)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=versions.env
. "$here/versions.env"

project=${1:-$(dirname "$here")}
dest="$project/addons/godotsteam"
name="godotsteam-${GODOTSTEAM_VERSION}-gdextension-plugin-4.4.zip"
url="https://codeberg.org/godotsteam/godotsteam/releases/download/v${GODOTSTEAM_VERSION}-gde/${name}"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
	--retry 4 --output "$work/$name" "$url"
echo "${GODOTSTEAM_SHA256}  $work/$name" | sha256sum --check --strict >&2

unzip -q "$work/$name" -d "$work/x"
src="$work/x/addons/godotsteam"
rm -rf "$dest"
mkdir -p "$dest/linux64" "$dest/win64"
cp "$src"/linux64/libgodotsteam.linux.template_{debug,release}.x86_64.so "$src/linux64/libsteam_api.so" "$dest/linux64/"
cp "$src"/win64/libgodotsteam.windows.template_{debug,release}.x86_64.dll "$src/win64/steam_api64.dll" "$dest/win64/"
cp "$src/license.md" "$dest/"

# Only the platforms this game ships on. The web export leaves the folder out
# (see export_presets.cfg), so the browser never tries to load it.
cat > "$dest/godotsteam.gdextension" <<'GDEXT'
[configuration]
entry_symbol = "godotsteam_init"
compatibility_minimum = "4.4"

[libraries]
linux.debug.x86_64 = "res://addons/godotsteam/linux64/libgodotsteam.linux.template_debug.x86_64.so"
linux.release.x86_64 = "res://addons/godotsteam/linux64/libgodotsteam.linux.template_release.x86_64.so"
windows.debug.x86_64 = "res://addons/godotsteam/win64/libgodotsteam.windows.template_debug.x86_64.dll"
windows.release.x86_64 = "res://addons/godotsteam/win64/libgodotsteam.windows.template_release.x86_64.dll"

[dependencies]
linux.x86_64 = { "res://addons/godotsteam/linux64/libsteam_api.so": "" }
windows.x86_64 = { "res://addons/godotsteam/win64/steam_api64.dll": "" }
GDEXT
echo "GodotSteam ${GODOTSTEAM_VERSION} installed in $dest" >&2

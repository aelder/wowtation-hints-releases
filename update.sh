#!/usr/bin/env bash
# Installs or updates WoWtation Hints in the World of Warcraft Forever client
# running under Wine, Lutris, Bottles or Steam on Linux.
#   curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash
# With a folder the script cannot find:
#   curl -fsSL .../update.sh | bash -s -- "/path/to/World of Warcraft/_forever_/Interface/AddOns"
set -euo pipefail
URL=https://github.com/aelder/wowtation-hints-releases/releases/latest/download/WoWtationHints.zip
OURS='^WoWtation(Hints[A-Za-z]+|ControllerPreset)$'
SAVED="${XDG_CONFIG_HOME:-$HOME/.config}/wowtation-hints/addons-path"
addons="${1:-}"
zip="${WOWTATION_ZIP:-}"

find_forever() {
    local prefix wow
    for prefix in "$HOME"/Games/*/drive_c "$HOME"/.wine/drive_c "$HOME"/.local/share/wineprefixes/*/drive_c \
                  "$HOME"/.local/share/bottles/bottles/*/drive_c \
                  "$HOME"/.var/app/com.usebottles.bottles/data/bottles/bottles/*/drive_c \
                  "$HOME"/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c \
                  "$HOME"/.steam/steam/steamapps/compatdata/*/pfx/drive_c; do
        for wow in "$prefix/Program Files (x86)/World of Warcraft" "$prefix/Program Files/World of Warcraft"; do
            if [ -d "$wow/_forever_" ]; then printf '%s\n' "$wow/_forever_/Interface/AddOns"; return; fi
        done
    done
}

[ -z "$addons" ] && [ -f "$SAVED" ] && addons="$(cat "$SAVED")"
[ -z "$addons" ] && addons="$(find_forever)"
if [ -z "$addons" ]; then
    echo "Could not find the Forever client (a '_forever_' folder inside 'World of Warcraft')."
    echo "Run again with the folder: bash update.sh \"/path/to/World of Warcraft/_forever_/Interface/AddOns\""
    exit 1
fi
if [ "$(basename "$(dirname "$(dirname "$addons")")")" != "_forever_" ]; then
    echo "$addons is not the Forever client's Interface/AddOns folder."
    exit 1
fi
mkdir -p "$addons" "$(dirname "$SAVED")"
printf '%s\n' "$addons" > "$SAVED"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
if [ -z "$zip" ]; then
    echo "Downloading the latest build..."
    zip="$work/WoWtationHints.zip"
    curl -fsSL -o "$zip" "$URL"
fi
mkdir "$work/unpacked"
if command -v unzip >/dev/null; then unzip -q "$zip" -d "$work/unpacked"
else python3 -m zipfile -e "$zip" "$work/unpacked"; fi
shopt -s nullglob dotglob
folders=("$work"/unpacked/*)
[ ${#folders[@]} -gt 0 ] || { echo "The download is empty. Nothing was changed."; exit 1; }
for folder in "${folders[@]}"; do
    if [ ! -d "$folder" ] || ! [[ "$(basename "$folder")" =~ $OURS ]]; then
        echo "The download does not look like a WoWtation Hints build. Nothing was changed."; exit 1
    fi
done
# Replace every WoWtation Hints folder, including class packs a newer build dropped.
for old in "$addons"/*/; do
    old="${old%/}"
    [[ "$(basename "$old")" =~ $OURS ]] && rm -rf "$old"
done
for folder in "${folders[@]}"; do mv "$folder" "$addons/"; done
version="$(sed -n 's/^## Version: //p' "$addons/WoWtationHintsPanel/WoWtationHintsPanel.toc" | tr -d '\r')"
echo "Installed WoWtation Hints $version in $addons"
echo "If the game is running, type /reload (restart it after a first install)."

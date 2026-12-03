#!/usr/bin/env bash
# Installs or updates WoWtation Hints in the World of Warcraft Forever client
# on macOS, or under Wine, Lutris, Bottles or Steam on Linux. Runs in the
# bash 3.2 that macOS ships.
#   curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash
# Send your recorded fights (/wowhint record) to the developer:
#   curl -fsSL .../update.sh | bash -s -- send "what happened"
# With a folder the script cannot find:
#   curl -fsSL .../update.sh | bash -s -- "/path/to/World of Warcraft/_forever_/Interface/AddOns"
set -euo pipefail
URL=https://github.com/aelder/wowtation-hints-releases/releases/latest/download/WoWtationHints.zip
UPLOAD=https://wowtation-recordings.aelder.workers.dev
OURS='^WoWtation(Hints[A-Za-z]+|ControllerPreset)$'
SAVED="${XDG_CONFIG_HOME:-$HOME/.config}/wowtation-hints/addons-path"
SENT="${XDG_CONFIG_HOME:-$HOME/.config}/wowtation-hints/sent"
send=""
note=""
if [ "${1:-}" = "send" ]; then send=1; note="${2:-}"; addons="${WOWTATION_ADDONS:-}"; else addons="${1:-}"; fi
zip="${WOWTATION_ZIP:-}"

# macOS has shasum; Linux has sha256sum.
checksum() {
    if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1
    else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

find_forever() {
    local prefix wow
    for wow in "/Applications/World of Warcraft" "$HOME/Applications/World of Warcraft"; do
        if [ -d "$wow/_forever_" ]; then printf '%s\n' "$wow/_forever_/Interface/AddOns"; return; fi
    done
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

# Sends each character's recording file once. Only the file's contents go:
# never its folder path, which holds the account number and character name.
if [ -n "$send" ]; then
    forever="$(dirname "$(dirname "$addons")")"
    shopt -s nullglob
    files=()
    for f in "$forever"/WTF/Account/*/*/*/SavedVariables/WoWtationHintsPanel.lua; do
        grep -q '\["lines"\] = {' "$f" && files+=("$f")
    done
    if [ ${#files[@]} -eq 0 ]; then
        echo "No recordings found. In game, type /wowhint record, fight, then /reload or log out to save them."
        exit 0
    fi
    touch "$SENT"
    build="$(sed -n 's/^## Version: //p' "$addons/WoWtationHintsPanel/WoWtationHintsPanel.toc" 2>/dev/null | tr -d '\r')"
    note="$(printf '%s' "$note" | tr -cd "[:alnum:]_ .,:;!?'()+/#-" | cut -c1-300)"
    count=0
    for f in "${files[@]}"; do
        hash="$(checksum "$f")"
        grep -qx "$hash" "$SENT" && continue
        if ! gzip -c "$f" | curl -fsS -o /dev/null -X POST --data-binary @- -H "Content-Type: application/gzip" \
                -H "X-WoWtation-Build: $build" -H "X-WoWtation-Note: $note" "$UPLOAD/upload"; then
            echo "Sending failed."; exit 1
        fi
        echo "$hash" >> "$SENT"
        count=$((count + 1))
    done
    if [ $count -gt 0 ]; then echo "Sent $count recording file(s). Thank you!"
    else echo "Those recordings were already sent. Record new fights with /wowhint record."; fi
    echo "To free space for new recordings, type /wowhint record clear in game."
    exit 0
fi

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

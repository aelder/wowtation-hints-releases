# WoWtation Hints: tester builds

WoWtation Hints is an addon for the World of Warcraft **Forever** client. It shows the next ability to use, picked by a model for your class and talents.

This page is for testers. Each [release](https://github.com/aelder/wowtation-hints-releases/releases) has one file, `WoWtationHints.zip`. It contains the addon, a small pack for each of the nine classes, and optional gamepad layouts for Easy Controller.

## Install

You can install by hand or with an updater. The updater is easiest, because it also installs every later build.

### Updater (Windows)

1. Close the game, or plan to type `/reload` afterwards.
2. Open **PowerShell** (Start menu, type "PowerShell").
3. Paste this line and press Enter:

   ```powershell
   irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1 | iex
   ```

The updater finds the Forever client's `_forever_\Interface\AddOns` folder, downloads the latest build, replaces any older WoWtation Hints folders and leaves your other addons alone. It remembers the folder, so run the same line again for each update.

If it says it can't find the game, give it the folder:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1))) -AddOns 'D:\Games\World of Warcraft\_forever_\Interface\AddOns'
```

### Updater (Linux: Wine, Lutris, Bottles or Steam)

```sh
curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash
```

If it can't find the game, add the folder at the end:

```sh
curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash -s -- "/path/to/World of Warcraft/_forever_/Interface/AddOns"
```

### By hand

1. Download [WoWtationHints.zip](https://github.com/aelder/wowtation-hints-releases/releases/latest/download/WoWtationHints.zip). This link always serves the newest build.
2. Open your World of Warcraft folder, then `_forever_\Interface\AddOns`. Create `Interface` and `AddOns` if they don't exist.
3. Delete any old folders whose names start with `WoWtationHints` or `WoWtationController`.
4. Extract the zip there. You should see `WoWtationHintsPanel`, nine `WoWtationHints<Class>` folders and `WoWtationControllerPreset` directly inside `AddOns`, not inside another folder.

### Then, in game

1. At character select, open **AddOns** and make sure **WoWtation Hints** and its class packs are enabled.
2. Log in. Only your class's pack loads.
3. After an update while the game is running, type `/reload`. After a first install, restart the game.

## Gamepad layouts (optional)

`WoWtationControllerPreset` adds a gamepad layout for each WoWtation model to [Easy Controller](https://www.curseforge.com/wow/addons/easycontroller): the model's spells on the gamepad bars, most used first. It needs Easy Controller installed and does nothing without it.

- When you log in, the layout for your current mode is added to your Easy Controller profile as a set named `WH <mode>`.
- Switch to it with `/ec profile WH <mode>` out of combat.
- `/whpad` lists your class's layouts; `/whpad <mode>` adds one.

It never changes the set you're using. Leave it disabled if you don't use a gamepad.

## Reporting problems

Open an [issue](https://github.com/aelder/wowtation-hints-releases/issues) with your class, level, the build number (the version in the AddOns list) and what the hint did compared with what you expected.

If you're asked for a recording, it's saved in `WTF\Account\<account>\<server>\<character>\SavedVariables\WoWtationHintsPanel.lua`. It contains your character's name and game IDs, so send it privately rather than attaching it to a public issue.

## Uninstall

Delete the `WoWtationHints*` and `WoWtationControllerPreset` folders from `_forever_\Interface\AddOns`.

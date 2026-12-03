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

### Updater (macOS)

1. Close the game, or plan to type `/reload` afterwards.
2. Open **Terminal** (press Command-Space, type "Terminal", press Return).
3. Paste this line and press Return:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash
   ```

The updater looks for the game in `/Applications/World of Warcraft` and works the same way as on Windows: it remembers the folder, so run the same line again for each update. If it can't find the game, add the folder at the end:

```sh
curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash -s -- "/Applications/World of Warcraft/_forever_/Interface/AddOns"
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
2. Open your World of Warcraft folder, then `_forever_\Interface\AddOns`. Create `Interface` and `AddOns` if they don't exist. On a Mac the game is usually in **Applications**, so the folder is `/Applications/World of Warcraft/_forever_/Interface/AddOns`. In Finder, press Command-Shift-G and paste that path to go straight there.
3. Delete any old folders whose names start with `WoWtationHints` or `WoWtationController`.
4. Extract the zip there. You should see `WoWtationHintsPanel`, nine `WoWtationHints<Class>` folders and `WoWtationControllerPreset` directly inside `AddOns`, not inside another folder. Safari unzips downloads by itself into a `WoWtationHints` folder: move the folders inside it into `AddOns`, not the `WoWtationHints` folder itself.

### Then, in game

1. At character select, open **AddOns** and make sure **WoWtation Hints** and its class packs are enabled.
2. Log in. Only your class's pack loads.
3. After an update while the game is running, type `/reload`. After a first install, restart the game.

## Gamepad layouts (optional)

`WoWtationControllerPreset` adds a gamepad layout for each WoWtation model to Easy Controller: the model's spells on the gamepad bars, most used first. It needs Easy Controller installed and does nothing without it.

- When you log in, the layout for your current mode is added to your Easy Controller profile as a set named `WH <mode>`.
- Switch to it with `/ec profile WH <mode>` out of combat.
- `/whpad` lists your class's layouts; `/whpad <mode>` adds one.

It never changes the set you're using. Leave it disabled if you don't use a gamepad.


## Send recorded fights

Recordings help most. They show what the addon saw and suggested, moment by moment.

1. In game, type `/wowhint record` before a fight. It records your next three solo pulls; `/wowhint record 5` records five.
2. Fight, then `/reload` or log out so the game saves the recording.
3. Send it. Add a short note about what looked wrong.

   Windows (PowerShell):

   ```powershell
   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1))) -Send -Note 'Rogue 34: Shank shown while on cooldown'
   ```

   macOS (Terminal) or Linux:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.sh | bash -s -- send "Rogue 34: Shank shown while on cooldown"
   ```

   It finds the game folder the same way as the updater, or uses the one the updater remembered.

4. Type `/wowhint record clear` in game to make room for new recordings.

**What is sent:** only the contents of each character's `WoWtationHintsPanel.lua` recording file, plus the build number and your note. The file holds the addon's view of your solo fights: your class, level, abilities, cooldowns, the enemies you fought, and the hints shown. Recording only runs in solo pulls, so it contains no other players' names. Your account name, account number, realm and character name are in the file's folder path, which is never sent. Nothing is sent unless you run the command, and each recording is sent only once.

**Where it goes:** a private upload service that only the developer can read. Your IP address isn't stored. Recordings are deleted from the service once the developer downloads them.

## Reporting problems

Open an [issue](https://github.com/aelder/wowtation-hints-releases/issues) with your class, level, the build number (the version in the AddOns list) and what the hint did compared with what you expected.

Please don't attach recordings to issues, because issues are public. Use the send command above and mention it in the issue.

## Uninstall

Delete the `WoWtationHints*` and `WoWtationControllerPreset` folders from `_forever_\Interface\AddOns`.

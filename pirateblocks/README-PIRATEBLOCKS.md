# Pirate Blocks (v6)

A free, open-source voxel adventure game for Android and desktop: mine, craft,
sail, eat mysterious sea-fruits, become rubber, and fight through a 13-quest
pirate storyline to claim the First Crown.

## What's original
All content under `mods/pb_*` (sea-fruits, rubber powers, story, NPCs, cheat
menu, help), the menu art (`menu/icon.png`, `menu/header.png`), and the
"Pirate Blocks" name are original works by ClipForge, released under GPLv3.

## Credits and licenses
- Engine: Luanti 5.18.1 (LGPL-2.1+), https://github.com/luanti-org/luanti (tag 5.18.1), unmodified.
- Base game: Mineclonia (GPLv3 code; media CC BY-SA 4.0 / CC BY 4.0 / CC BY-SA 3.0),
  https://codeberg.org/mineclonia/mineclonia - see LICENSE.txt and LEGAL.md in this folder.
- Pirate Blocks additions: GPLv3, same license as the base game.

## Android build
Engine tag 5.18.1 with local build changes only (applicationId
`com.clipforge.pirateblocks`, label "Pirate Blocks", arm64-v8a-only ABI split,
compileSdk/targetSdk 34, gradle copy step bundling this game into APK assets
plus default minetest.conf with `default_game = pirateblocks`).
Build: JDK 17 + Android SDK/NDK 30.0.16248370, then
`cd android && ./gradlew app:assembleDebug`.

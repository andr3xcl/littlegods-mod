# Update 5.0.0 (7-Language System - Language Selector Menu - Universal Stats Tracker for mp_port & DLC5 - Config.gods Missions - Bots AI & Settings - Developer Overhaul - Extra Mods & Co-op)

### Description
Hello, new major update with a complete multi-language overhaul, universal stats support for custom/ported maps, new Developer & Bots tools, and important startup/profile fixes.  
This is `v5.0.0`.

---

## Fixes
- **Night Mode Startup**: Fixed an issue where saved Night Mode settings activated automatically upon spawning before loading your menu or profile. Night Mode now loads only when you explicitly load your profile or saved configuration.
- **Default Menu Position**: Fixed an issue where the default startup menu inherited the position or custom dimensions of a saved profile. Changing language now saves only the language preference without overwriting default layout/profile settings.
- **Stats on Ported & DLC5 Maps (`mp_port` / `dlc5`)**: Fixed an issue where local match stat files were created with `0` values on custom/ported maps.
- **Compiler & Linker Fixes**: Resolved script syntax and external reference issues across menu actions and stats tracking.

---

## Improvements

### Multi-Language System (`lang/`) — 7 Languages
- All menu texts, options, styles, shaders, sounds, colors, powerups, and notifications are now centralized in a modular `lang/` folder (`lang.gsc` + per-language dictionaries).
- Added full translations for **7 languages**:
  - **Español (`es`)**
  - **English (`en`)**
  - **Português (`pt`)**
  - **Français (`fr`)**
  - **Türkçe (`tr`)**
  - **Deutsch (`de`)**
  - **Italiano (`it`)**
- Easily expandable to support more languages in the future.

---

### Language Selection Menu (Account)
- Selecting Language from the **Account** menu now opens a full **Language Selection Menu** listing all available languages and highlighting the currently active one, instead of cycling with a switch.

---

### Universal Stats Tracker (`mp_port` & `dlc5`)
- Integrated `zm_stats_tracker` into local stats (`stats_local.gsc`) so all match statistics, kills, headshots, downs, revives, shots, hits, perks, round durations, and weapons track accurately across vanilla, DLC, `mp_port`, and `dlc5` maps.

---

### Config.gods Missions
- Create, edit, organize by group, and import missions directly from your **Stats** categories.
- Start or stop active missions in-game with HUD progress tracking and score rewards upon completion.
- Developer option to reset completed missions in the current match.

---

### Bots AI & Stats Settings
- Spawn, kick, teleport, revive, give points, or share your current weapon with bots.
- Configure Bot God Mode, Auto AI, max health, speed, reload mode (Normal / Infinite Stock / No Reload), aim mode (Headshot / Chest / Relaxed), and individual AI flags (Revive, Buy Perks, Pack-a-Punch, Box & Wallbuy, Open Doors, Repair Windows, Grenades, Power-Ups, Follow Player, Evade Danger).

---

### Developer Menu Overhaul, Co-op & Extra Mods
- **Player & Co-op**: Select a Co-op target (player or bot) to toggle God Mode, give all perks, repair shield, bring/go to target, and edit Score (`+1,000` to `1,000,000`).
- **Abilities & Camera**: Timescale presets, Free Camera, Third Person angle, FOV selector, Screen Coordinates, and Photo Mode.
- **Zombie & Challenges**: Wave settings (Zombie Speed, AI Limit, Spawn Delay), Target Tools (Mark Zombie, Extra Damage, Heal, Freeze/Thaw), and timed kill Challenges (Easy / Medium / Expert).
- **Map & World**: Mystery Box price & site control (Visit / Move), Power-Up Shower, Visionsets, Traps, and Skybase presets with Return to Ground.

---

## Important Notice
- Please avoid using `fast_restart` or `map_restart`.
- Always start maps from the **Main Menu** to ensure scripts load correctly.

---

## Beta / Pre-release
- Everything shown is under active development and may be kept, removed, or improved.

---

## Source Code
[![Download v5.0.0](https://img.shields.io/badge/Download-v5.0.0-black?style=for-the-badge&logo=github)](https://github.com/andr3xcl/littlegods-mod)
[![Download v5.0.0](https://img.shields.io/badge/Download-Release-black?style=for-the-badge&logo=github)](https://github.com/andr3xcl/littlegods-mod/releases)

---
### Install
```
new folder
AppData\Local\Plutonium\storage\t6\raw\scripts\zm\
old folder
AppData\Local\Plutonium\storage\t6\scripts\zm\
```
```
English
To open menu command -> .menu
To open the menu, you need to aim and knife at the same time.
To move up, press the numeric key 1, and to move down, press the numeric key 2.
To enter a menu, press F on your keyboard.

Spanish
Para abrir el menu comando -> .menu
Para abrir el menú, debes apuntar y apuñalar al mismo tiempo.
Para moverte hacia arriba, presiona la tecla numérica 1, y para moverte hacia abajo, presiona la tecla numérica 2.
Para entrar a un menú, presiona F en tu teclado.
```

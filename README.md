# BiS Forever

A World of Warcraft: Forever addon with best in slot gear and talent builds for every class and spec. Type `/bis`, pick your spec, and see what to get next, where it drops, and which talent to take at each level.

## Screenshots

![Gear](assets/screenshots/gear.png)
![Where it drops](assets/screenshots/where-it-drops.png)
![Talents](assets/screenshots/talents.png)
![Wishlist](assets/screenshots/wishlist.png)
![Source filter](assets/screenshots/source-filter.png)

## Features

**Gear**
- Budget 1-3 lists for every spec: quest rewards, then crafted and Auction House items up to 100 gold, then dungeon drops.
- Pre-raid and Tier 1 lists for all 9 classes and their specs, plus the hybrid builds Shockadin, Holy-Prot, Ret-Prot, Fury-Prot, Smite, Elehance and Frostfire. New raid tiers are one entry in `Data/Phases.lua`.
- Every slot shows the best item, a realistic pick and good alternatives, with faction-only items filtered out.
- Gear slots that mark each equipped item as BiS, realistic or upgrade.
- Where it drops: a 3D model of the NPC and a map with the location, plus a waypoint (Blizzard waypoint and TomTom).
- Filter by source (one dungeon, crafted, quest, vendor and more) and search by item or source.

**Talents**
- Leveling, dungeon, raid and PvP builds per spec from RankedBoost, Gamingcy, Kami Labs, Warcraft Tavern and Method, grouped so you see how many guides agree.
- Three trees and the point order from level 10 to 60.
- Compares the build with your talents (legacy talent API or C_Traits, matched by tree, row and column) and learns the next point.

**Wishlist**
- Star any item. Saved per character, sorted by slot, with equipped, in bags and missing states, and undo.
- Tooltip lines for wishlist items and items that are BiS for your class.

**Extras**
- Stat priority with live stats, enchants per slot with missing ones flagged, raid consumables with bag counts.
- All text can be selected and copied.
- Minimap button through LibDBIcon. Window position, size and choices are saved.

## Commands

| Command | What it does |
|---|---|
| `/bis` | Open or close the window |
| `/bis talents` | Open the Talents tab |
| `/bis wish` | Open your wishlist |
| `/bis minimap` | Show or hide the minimap button |
| `/bis scale 1.2` | Window size, from 0.6 to 1.5 |
| `/bis reset` | Move the window back to the middle |

## Install

Install from CurseForge, or copy the `ForeverBiS` folder into `World of Warcraft/_forever_/Interface/AddOns/`.

Questie is optional. With it, the 3D model and exact NPC positions are shown.

## Project layout

```
ForeverBiS/
  Core/      constants, helpers, events, saved variables, startup
  Data/      gear, classes, talent builds and raid phases
  Model/     gear status, wishlist, item sources and talents
  UI/        widgets, list, windows and one file per tab in UI/Pages
  Locales/   all text shown in game
test/        Lua 5.1 specs against a mock WoW client
```

## Tests

```
lua test/run.lua
```

The specs load every file in .toc order against a mock client and render every class, spec, tab, phase and filter.

## Release

A daily GitHub Action cuts a release when the repo has been idle for 5 days, and a manual run always releases. It stamps the version with the date, tags it and uploads to CurseForge with the BigWigs packager. It needs the repository secret `CF_API_KEY`.

## License

MIT. The libraries in `ForeverBiS/Libs` keep their own licenses.

![Cookie Clicker logo](/logo.png)

# 3DS Cookie Clicker

A Lua homebrew game for Nintendo 3DS. This fork builds on [Creckeryop’s original port](https://github.com/Creckeryop/3dsCookieClicker) and [brnomt’s v1.1 changes](https://github.com/Creckeryop/3dsCookieClicker/pull/7).

[![Latest release](https://img.shields.io/github/v/release/slopbrew/3dsCookieClicker?style=flat-square)](https://github.com/slopbrew/3dsCookieClicker/releases/latest)
![Downloads](https://img.shields.io/github/downloads/slopbrew/3dsCookieClicker/total?style=flat-square)

## Install v1.3.1

**Back up `/ccsave.sav` from the root of your SD card before installing.** This update replaces the installed game. It uses the same save format as v1.3. Saves from v1.0 through v1.2 convert on first play, and those older versions cannot read the converted file.

On a 3DS with custom firmware and an internet connection, open **FBI → Remote Install → Scan QR Code**. Scan the code below and confirm the installation.

[![Scan in FBI to install 3DS Cookie Clicker v1.3.1](docs/CookieClicker-1.3.1-FBI-GitHub.png)](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.3.1/CookieClicker-1.3.1.cia)

[Download the v1.3.1 CIA](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.3.1/CookieClicker-1.3.1.cia) · [Release notes and checksum](https://github.com/slopbrew/3dsCookieClicker/releases/tag/v1.3.1)

For manual installation, copy the CIA to your SD card, open **FBI → SD**, select the file and choose **Install CIA**. FBI displays package version `1.0.4`. The game menu displays `1.3.1`.

## What’s new in v1.3.1

The v1.2 blue shop and wooden frame are back. You can watch your facilities scroll on the left while you shop on the right. All 12 buildings added in v1.3 now have their own sprites and backgrounds.

- Move the **Circle Pad up or down** to scroll through facilities without changing the selected building.
- Move it **left or right** to jump five shop rows.
- Press **D-pad left or right** to preview a facility and its production. On the cursor row, these buttons browse cursor perks.

All 20 buildings, 100 shop upgrades, 24 achievements and milk bonuses carry over from v1.3. The original seven facilities retain their saved order. The newer facilities load after them in shop order.

![Desktop previews of the classic shop with early and late buildings](docs/Classic-1.3.1-preview.png)

[Preview all 12 new facility scenes](docs/Classic-1.3.1-facilities.png)

## Controls

| Control | Action |
| --- | --- |
| Touch the cookie, X, L or R | Bake cookies |
| D-pad up or down | Select a shop row |
| D-pad left or right | Toggle a facility preview or browse cursor perks |
| Circle Pad up or down | Scroll the facility view |
| Circle Pad left or right | Jump five shop rows |
| A | Buy or sell the selected item |
| SELECT | Switch between Buy and Sell |
| START | Cycle between batches of 1, 10 and 100 in Buy mode |
| Y | Upgrade the selected building in Buy mode |
| B | Open live stats or return to the shop. Use the D-pad to turn achievement pages. |

The displayed price covers the entire batch. Sales and upgrades are single transactions. Buy Thousand Fingers before the higher finger multipliers.

## Buildings and achievements

The shop has **20 buildings**. After the Wizard Tower, unlock Star Freighter, Alchemy Lab, Dusk Gate, Time Loom, Antimatter, Prism Mill, Lucky Wheel, Fractal Kiln, Byte Works, Pocket Cosmos, Dream Oven and Mirror Bakery.

Every building has **five upgrades**. Press **Y** in Buy mode when the price appears. Each purchase doubles that building’s base production up to 32×. Most tiers require 1, 5, 25, 50 and 100 owned. Cursors use 1, 1, 10, 20 and 40. The 15 cursor perks are separate.

Press **B** and use the **D-pad** to see progress toward **24 achievements**. Each one adds 2% of base production to your milk bonus, up to **48%**. Milk applies to passive and offline earnings. Tap strength stays the same. Selling buildings keeps earned achievements. Older saves get credit for milestones that can be verified from their saved stats.

## Golden cookies and saves

Tap a golden cookie within 14 seconds to triple production and multiply each tap by five for 30 seconds. The first appears after 35 to 55 seconds of gameplay. The next appears 90 to 180 seconds after collection or expiry. Bonuses end when you leave gameplay.

The game saves every 60 seconds during play and when you return to the game menu. It earns 25% of base production for up to eight hours between a timestamped save and the next load. The first import of a 1.0 or 1.1 save starts the clock. Tap counts, golden cookies, play time and offline statistics start with v1.2.

The previous valid save rotates to `/ccsave.bak`. If the main file is missing or damaged, the game checks the verified temporary file and then the backup. If no existing file can be read, saving is disabled to protect those files. Reset in Options clears all three slots.

## Sources and credits

* [ozh/cookieclicker](https://github.com/ozh/cookieclicker) mirrors [Orteil’s browser game](https://orteil.dashnet.org/cookieclicker/). We used the [browser game source](https://github.com/ozh/cookieclicker/blob/master/main.js) as a reference for golden cookies, bulk buying and offline production. The 3DS version runs these mechanics locally in Lua and uses its own timing and balance.
* [Rinnegatamante](https://github.com/Rinnegatamante/) - [lpp-3ds](https://github.com/Rinnegatamante/lpp-3ds)
* [Tobi-D7](https://github.com/Tobi-D7/) - Fixing the sleep bug [lpp-3ds-next](https://github.com/Tobi-D7/lpp-3ds-next)

## Desktop tests

With Python, Pillow and Lupa installed, run `python tests/test_game.py` from the repository root. Pass an extracted RomFS directory as the first argument to test a packaged build. The tests run the Lua game loop with simulated controls, timers and SD storage.

## Original 3DS gameplay

![Gameplay from the original 3DS port](/record.gif)

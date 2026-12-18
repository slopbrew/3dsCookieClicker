![Cookie Clicker logo](/logo.png)

# 3DS Cookie Clicker

A Lua homebrew game for Nintendo 3DS. This fork builds on [Creckeryop’s original port](https://github.com/Creckeryop/3dsCookieClicker) and [brnomt’s v1.1 changes](https://github.com/Creckeryop/3dsCookieClicker/pull/7).

[![Latest release](https://img.shields.io/github/v/release/slopbrew/3dsCookieClicker?style=flat-square)](https://github.com/slopbrew/3dsCookieClicker/releases/latest)
![Downloads](https://img.shields.io/github/downloads/slopbrew/3dsCookieClicker/total?style=flat-square)

## Install v1.5

**Back up `/ccsave.sav` from the root of your SD card before playing.** This update replaces the existing title. The first load converts your save to v1.5. Keep a separate copy because earlier versions cannot read the converted save.

On a 3DS with custom firmware and an internet connection, open **FBI → Remote Install → Scan QR Code**. Scan the code below and confirm the installation.

[![Scan in FBI to install 3DS Cookie Clicker v1.5](docs/CookieClicker-1.5-FBI-GitHub.png)](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.5/CookieClicker-1.5.cia)

[Download the v1.5 CIA](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.5/CookieClicker-1.5.cia) · [Open the QR code](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.5/CookieClicker-1.5-FBI-GitHub.png) · [Release notes and checksum](https://github.com/slopbrew/3dsCookieClicker/releases/tag/v1.5)

For manual installation, copy the CIA to your SD card, open **FBI → SD**, select the file and choose **Install CIA**. FBI displays package version `1.0.8`. The game menu displays `1.5`.

## What’s new in v1.5

Tap **Games** above the big cookie or press **B**, then **SELECT**. Highlight a building in the shop before opening Games to jump to its minigame. Tap a tab or press **L/R** to switch games and **B** to go back.

| Buy | Unlock | What you can do |
| --- | --- | --- |
| Farm | **Garden** | Plant three crops in nine plots. Mix neighboring crops for a bigger harvest. |
| Wizard Tower | **Grimoire** | Spend mana to bake cookies, grow plants, summon a golden cookie or advance sugar growth. |
| Temple | **Pantheon** | Assign five spirits across three slots to boost production, taps, crops, mana or offline earnings. |
| Bank | **Stock Market** | Trade Flour, Cocoa and Vanilla in lots of 1, 10 or 100 and track the last 12 prices. |

Selling the last building keeps its game unlocked for the rest of the run. Crops grow and mana recovers offline. **Ascension resets all four minigames**, so harvest ripe plants and sell your shares first.

The [minigames guide](docs/Minigames.md) lists the controls, crop payouts, spell costs, spirit bonuses and trading fees.

![Desktop previews of Garden, Grimoire, Pantheon and Stock Market](docs/CookieClicker-1.5-preview.png)

## Legacy and progression

Press **B**, then **START** to open **Legacy**. Use the D-pad to switch pages or select an item.

- **Ascension and prestige** unlock at 1 trillion lifetime cookies. Review what resets with **A**, then press **START** to confirm or **B** to cancel.
- **Six permanent upgrades** let you spend prestige chips on stronger taps, higher production, longer golden boosts and more.
- **Sugar lumps** unlock at 1 million lifetime cookies. Harvest them with **Y** and spend them to raise building levels that survive ascension.
- **Wrinklers** appear after 1 billion lifetime cookies. Tap them to collect more than they stored.
- **Four seasonal events** reward timed pickups. Complete each set for a permanent 5% production bonus.

The [Legacy guide](docs/Legacy.md) covers which upgrades carry over, chip costs, sugar growth, wrinkler payouts and the seasonal calendar.

![Desktop previews of Legacy, the shop and the lower screen](docs/CookieClicker-1.4-preview.png)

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
| B, then START | Open Legacy from Stats |
| Tap Games or press B, then SELECT | Open minigames |
| L or R in minigames | Change games. Press B to go back. |
| D-pad in Legacy | Left and right change pages. Up and down select an item. |
| A in Legacy | Review ascension, buy a permanent upgrade or level up a building |
| Y in Legacy | Harvest sugar on Sugar Lumps or pop all wrinklers on Ascension and Seasonal Events |
| B in Legacy | Cancel or go back one screen |

The displayed price covers the entire batch. Sales and upgrades are single transactions. Buy Thousand Fingers before the higher finger multipliers.

## Buildings and achievements

The shop has **20 buildings**. After the Wizard Tower, unlock Star Freighter, Alchemy Lab, Dusk Gate, Time Loom, Antimatter, Prism Mill, Lucky Wheel, Fractal Kiln, Byte Works, Pocket Cosmos, Dream Oven and Mirror Bakery.

Every building has **five upgrades**. Press **Y** in Buy mode when the price appears. Each purchase doubles that building’s base production up to 32×. Most tiers require 1, 5, 25, 50 and 100 owned. Cursors use 1, 1, 10, 20 and 40. The 15 cursor perks are separate.

Press **B** and use the **D-pad** to see progress toward **24 achievements**. Each one adds 2% of base production to your milk bonus, up to **48%**. Milk applies to passive and offline earnings. Tap strength stays the same. Selling buildings keeps earned achievements. Older saves get credit for milestones that can be verified from their saved stats.

## Golden cookies and saves

Tap a golden cookie within 14 seconds to triple production and multiply each tap by five for 30 seconds, or 45 seconds with Long Shine. The first appears after 35 to 55 seconds of gameplay. The next appears 90 to 180 seconds after collection or expiry. Golden cookie and seasonal pickup timers pause in minigames. Active boosts keep counting down. Bonuses end when you leave gameplay.

The game saves every 60 seconds during play and when you return to the game menu. It earns 25% of base production (50% with Night Shift) for up to eight hours between a timestamped save and the next load. Assign Luna in the Pantheon for up to 20 additional percentage points while away. The first import of a 1.0 or 1.1 save starts the clock. Tap counts, golden cookies, play time and offline statistics start with v1.2.

The previous valid save rotates to `/ccsave.bak`. If the main file is missing or damaged, the game checks the verified temporary file and then the backup. If no existing file can be read, saving is disabled to protect those files. Reset in Options clears all three slots.

## Sources and credits

* [ozh/cookieclicker](https://github.com/ozh/cookieclicker) mirrors [Orteil’s browser game](https://orteil.dashnet.org/cookieclicker/). We used the [browser game source](https://github.com/ozh/cookieclicker/blob/master/main.js) as a reference for golden cookies, bulk buying and offline production. The 3DS version runs these mechanics locally in Lua and uses its own timing and balance.
* [Rinnegatamante](https://github.com/Rinnegatamante/) - [lpp-3ds](https://github.com/Rinnegatamante/lpp-3ds)
* [Tobi-D7](https://github.com/Tobi-D7/) - Fixing the sleep bug [lpp-3ds-next](https://github.com/Tobi-D7/lpp-3ds-next)

## Desktop tests

With Python, Pillow and Lupa installed, run `python tests/test_game.py` from the repository root. Pass an extracted RomFS directory as the first argument to test a packaged build. The tests run the Lua game loop with simulated controls, timers and SD storage.

## Facility artwork

[Preview all 12 additional facility scenes](docs/Classic-1.3.1-facilities.png)

## Original 3DS gameplay

![Gameplay from the original 3DS port](/record.gif)

![Cookie Clicker logo](/logo.png)

# 3DS Cookie Clicker

A Lua homebrew game for Nintendo 3DS. This fork builds on [Creckeryop’s original port](https://github.com/Creckeryop/3dsCookieClicker) and [brnomt’s v1.1 changes](https://github.com/Creckeryop/3dsCookieClicker/pull/7).

[![Latest release](https://img.shields.io/github/v/release/slopbrew/3dsCookieClicker?style=flat-square)](https://github.com/slopbrew/3dsCookieClicker/releases/latest)
![Downloads](https://img.shields.io/github/downloads/slopbrew/3dsCookieClicker/total?style=flat-square)

## Install v1.2

**Upgrading from 1.0 or 1.1?** Copy `/ccsave.sav` from the root of your SD card to a safe place first. This update replaces the existing title and converts the save on first play. Earlier versions cannot read converted saves.

On a 3DS with custom firmware and an internet connection, open **FBI → Remote Install → Scan QR Code** and scan the image below. Confirm the installation when prompted.

[![Scan in FBI to install 3DS Cookie Clicker v1.2](docs/CookieClicker-1.2-FBI-GitHub.png)](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.2/CookieClicker-1.2.cia)

[Download the v1.2 CIA](https://github.com/slopbrew/3dsCookieClicker/releases/download/v1.2/CookieClicker-1.2.cia) · [Release notes and checksum](https://github.com/slopbrew/3dsCookieClicker/releases/tag/v1.2)

For manual installation, copy the CIA to the SD card, open **FBI → SD**, select the file and choose **Install CIA**. FBI displays package version `1.0.2`. The game menu displays `1.2`.

## Playing v1.2

Tap a golden cookie within 14 seconds to triple production and multiply each tap by five for 30 seconds. The first appears after 35 to 55 seconds of gameplay. The next appears 90 to 180 seconds after collection or expiry. Bonuses end when you leave gameplay.

The game saves every 60 seconds during play and when you return to the game menu. It earns 25% of base production for up to eight hours between a timestamped save and the next load. The first import of a 1.0 or 1.1 save starts the clock. Tap counts, golden cookies, play time and offline statistics start with v1.2.

The previous valid save rotates to `/ccsave.bak`. If the main file is missing or damaged, the game checks the verified temporary file and then the backup. If no existing file can be read, saving is disabled to protect those files. Reset in Options clears all three slots.

## Controls

* <kbd>B</kbd> - Toggle live stats. Cookie taps keep working while the shop is hidden.
* <kbd>START</kbd> - Cycle between 1, 10 and 100 buildings in Buy mode. The displayed price is for the entire batch. Selling and upgrades remain single transactions.
* <kbd>X, L, R or touch</kbd> - Click a cookie
* <kbd>A</kbd> - Select an option or buy the selected item
* <kbd>Y</kbd> - Upgrade
* <kbd>SELECT</kbd> - BUY/SELL menu swap
* <kbd>UP(Dpad), DOWN(Dpad)</kbd> - Scrolling buy menu
* <kbd>UP(Stick), DOWN(Stick)</kbd> - Scrolling facilities
* <kbd>Left/Right</kbd> - Browse cursor upgrades on the cursor row. Press A in Buy mode to purchase. Buy Thousand Fingers before higher finger multipliers.

## Sources and credits

* [ozh/cookieclicker](https://github.com/ozh/cookieclicker) mirrors [Orteil’s browser game](https://orteil.dashnet.org/cookieclicker/). We used the [browser game source](https://github.com/ozh/cookieclicker/blob/master/main.js) as a reference for golden cookies, bulk buying and offline production. The 3DS version runs these mechanics locally in Lua and uses its own timing and balance.
* [Rinnegatamante](https://github.com/Rinnegatamante/) - [lpp-3ds](https://github.com/Rinnegatamante/lpp-3ds)
* [Tobi-D7](https://github.com/Tobi-D7/) - Fixing the sleep bug [lpp-3ds-next](https://github.com/Tobi-D7/lpp-3ds-next)

## Original 3DS gameplay

![Gameplay from the original 3DS port](/record.gif)

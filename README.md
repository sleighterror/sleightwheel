# SleightWheel

**Your game. Your controls. Your wheel.**

Free, open-source directional radial menus for WoW Forever (interface 16001). Designed for gaming keypads and ordinary keyboards; no vendor software required.

## Installation
Extract the ZIP so `Interface/AddOns/SleightWheel/SleightWheel.toc` exists in your game client. Enable the addon and reload. Back up your SavedVariables before upgrading.

## Quick start
Double-tap Left Alt, press an arrow (overlap two for diagonals), then release all directional keys to select. Scroll to switch wheels. Repeat activation, right-click, Escape or F12 to cancel. `/swheel` toggles the wheel; `/swheel settings` opens management. Left-click the minimap icon for settings; right-click for the wheel.

Customize activation, direction keys, appearance, macros and nested wheels in management. Existing WoW macros are referenced by name, not copied. Macro actions support directional input and secure left mouse clicks. No global action-bar settings are changed.

## Artwork
Branding and screenshots are kept in `assets/`. The in-game icon is `SleightWheel/Media/SleightWheelIcon.tga`; include it in addon ZIPs.

## CurseForge packaging
The repo's `pkgmeta.yaml` configures CurseForge automatic packaging for tagged releases.
It excludes development-only assets, docs, scripts and CI files; the installable ZIP must
contain `SleightWheel/SleightWheel.toc` and `SleightWheel/Media/SleightWheelIcon.tga`.
Configure the CurseForge source with tagged-commit packaging and a GitHub webhook.
Do not publish tags before the relevant GitHub Actions checks and in-game tests pass.
The first automatic CurseForge archive must be checked for its root folder and game version.

## Compatibility and limitations
- Earlier builds tested on Windows and Bazzite; 1.0.0 is the first release candidate; earlier 0.9.14 functionality passed user in-game testing. Validate the packaged 1.0.0 build before public release.
- Combat use is intentionally disabled.
- Nameplate toggles and autorun are not supported.
- A reported group aura Lua error remains under investigation; attribution is unconfirmed.
- Fresh installs have Interface, Utilities and Emotes wheels. Existing layouts are preserved; retired actions become empty slots.
- Full configuration imports replace settings; export a backup first.
- Forever distribution policy review is pending. Not an official Blizzard or Forever product.

MIT licensed. Website: https://sleighterror.com

Optional support (outside the game): https://ko-fi.com/sleighterror

[User guide](docs/USER_GUIDE.md) · [Development guide](docs/DEVELOPMENT.md)

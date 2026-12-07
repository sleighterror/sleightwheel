# Changelog

## 1.0.0
- First public release candidate for WoW Forever.
- Eight-direction and nested radial wheels with configurable keyboard and mouse controls.
- Secure execution of existing macros outside combat, wheel editor, import/export, visual settings and custom artwork.
- Fix icon defaults, confirmation layering and editor layout.
- Combat activation remains disabled by design.

## 0.9.14
- Set Sigh icon to texture ID 237552 and Cry icon to texture ID 1022945.
- Migrate the old default emote icons while preserving user-selected overrides.
- Increase Settings window height and space out the editor footer and Import / Export button.
- Pending WoW Forever regression testing before release.

## 0.9.13
- Raise Delete Wheel and Restore Defaults confirmations above the management window; restore shared popup layering after dismissal.
- Replace missing Sigh emote icon and migrate the obsolete default without changing customized icons.
- Pending in-game verification before merge.

## 0.9.12
- Add custom addon/minimap/wheel-link and settings icons (asset file required).
- Replace missing stock Professions icon and migrate legacy default icons without overriding custom choices.
- Format minimap help with separate lines for left/right click and drag.
- Add release logo and screenshots under assets.
- Pending in-game verification and asset upload before merge.

## 0.9.11
- Enable direct left-click execution of existing player macros via secure wheel buttons (outside combat).
- Harden configuration loading, import directional keys, nested links, and missing-macro checks.
- Align in-game and import key validation; preserve the existing SW1 interchange format.
- Correct CI Lua syntax failure handling, version tag checks, and upgrade GitHub Actions.
- Pending: in-game regression testing before merge.

## 0.9.10
- Remove in-game donation link and solicitation.
- Adopt MIT license and expand documentation.
- No changes to action execution or combat restrictions.
- Outstanding: investigate reported group aura error.

## 0.9.9
- Combine default Gameplay and Collections & Guild into Utilities for fresh installs and default resets.
- Remove unsupported nameplate and autorun actions; migrate saved and imported retired actions to empty slots.
- Preserve existing wheel IDs, names, macros and links.

## 0.9.6
- Import/export and nested activation cancellation fix.

## 0.9.5
- Nested wheels, persistent IDs, settings subcommand and Ko-fi link.

## 0.9.1
- Unified management, minimap launcher and placement presets.

## 0.9.0
- Appearance settings and searchable action browser.

## 0.8.x
- Secure macro actions, independent release execution and inherited macro icons.

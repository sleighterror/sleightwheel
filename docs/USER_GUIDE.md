# User guide

## Controls
Default activation is double-tap Left Alt. Press one direction or overlap two adjacent directions for diagonals; release all direction keys to select. Scroll changes pages. Escape, F12, right-click or repeat activation cancels. In hold mode release the activation modifier to close. Configure activation and timing in Config.

## Wheels
Open `/swheel settings`, then Wheels. Select a wheel and segment, and use the action browser to assign built-in actions, emotes, existing macros or links to other wheels. Customize labels and icons; macro icons can inherit the original macro icon. Nested navigation returns to the root wheel when closed. Restore defaults replaces wheel layouts.

## Macros
Create a macro using WoW's `/macro` interface, then assign it in the action browser. Select with directional keys or left-click the macro segment. Both paths use Blizzard secure macro buttons. Macro names must exist on the receiving character/account. SleightWheel does not create or import macro bodies.

## Appearance
Use Appearance to adjust scale, opacity, radius, icons, colors, labels and placement. The preview does not execute actions.

## Sharing
Wheels > Import / Export: export a selected wheel (including linked wheels) or all settings. Copy the SW1 string. Paste a received string, validate it, review missing macro warnings, then confirm. Individual imports append wheels; full imports replace configuration. Export a backup first. Reload to verify persistence.

## Troubleshooting
Combat use is disabled. If a macro is missing, check its exact name. For Lua errors enable `/console scriptErrors 1`, reload, reproduce and record the full stack trace, client version and other enabled addons. Do not enable persistent taint logging by default on Forever. For isolation, compare with all addons disabled and then SleightWheel alone, reloading between tests.

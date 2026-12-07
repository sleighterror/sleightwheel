# Development and release guide

## Architecture
Core and Config establish the namespace and defaults. Menus owns wheel data and IDs; Actions dispatches built-ins. Wheel renders; Input handles normal directional input and modifier activation. Secure uses pre/post secure click wrappers for existing macros and temporary directional bindings. Main coordinates opening, closing and combat cleanup. Settings, Icons, ActionBrowser, Appearance, Editor and Management provide configuration. Transfer encodes length-prefixed fields as hex with SW1 prefix; it does not evaluate Lua.

Preserve the SW1 format and defaults key set for compatibility. Keep protected mutations outside combat. Do not change the global ActionButtonUseKeyDown setting. Combat support is a separate future experiment.

## Release process
Use main for tested code, short-lived feature/fix branches, and version tags. Update Core.lua and the TOC version together; update changelog. Run scripts/check.py and Lua syntax checks (Lua 5.1). Test in the actual Forever client. Tag vX.Y.Z only when ready. The workflow builds a ZIP and uploads a CI artifact; tagged builds create a draft GitHub release for manual approval. CurseForge publishing is intentionally manual until compatibility and policies are confirmed.

## Release gates
- Fresh install and upgrade on Windows and Bazzite.
- All supported built-ins, eight directions, macro release, nested cancellation and binding restoration.
- Individual/full import, missing macros, malformed input, old exports and reload persistence.
- Combat entry cleanup, ordinary keyboard and rapid input.
- Isolate reported group aura error with reloads and full stack trace.
- Review Forever distribution policy and complete security review before public release.

Syntax checks cannot establish secure execution correctness or absence of UI taint.

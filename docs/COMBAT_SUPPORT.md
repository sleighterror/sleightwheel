# SleightWheel combat support: experimental design

Status: research / design only. No gameplay behavior changed on this branch.
Base: released 1.0.0. Intended milestone: 1.1.x, after WoW Forever client tests.

## Goal
Keep the current 8-direction keyboard/Tartarus and mouse experience, including named player macros, without protected-action/taint failures during combat.

## Current constraints and blockers
- `Main.lua` deliberately closes the wheel on `PLAYER_REGEN_DISABLED` and refuses to open it during combat.
- `Wheel.lua` updates protected `SecureActionButtonTemplate` attributes during `SW.Refresh()`; these updates are currently skipped during combat.
- `Secure.lua` configures/clears directional bindings as the wheel opens and closes, using a `SecureHandlerStateTemplate` and `SecureHandlerWrapScript`.
- `Input.lua` drives modifier activation through ordinary Lua event callbacks and manages page switching; this must not initiate restricted changes in combat.
- `Actions.lua` intentionally refuses all ordinary UI actions in combat. Combat support should not imply those actions are allowed.

## Design requirements
1. No protected frame creation, attribute mutation, override binding changes, or show/hide from insecure code during combat.
2. Create and configure secure actions outside combat. Preserve real hardware-input requirements for macro execution.
3. Restrict combat pages/actions to an explicitly supported set (initially **existing named macros**); keep unsupported UI commands disabled in combat with clear visual indication.
4. Let secure snippets/state handlers choose among preconfigured actions and control any protected visibility, without invoking ordinary addon callbacks for protected operations.
5. Maintain the existing four cardinal input keys and eight-direction overlap UX. Evaluate whether the preconfigured secure handler can own input entirely; do not assume ordinary Lua key capture is sufficient.
6. Pre-register nested-wheel state, or intentionally disable nested combat navigation for the first prototype; never reconfigure a protected button from an insecure callback during combat.
7. Avoid changing action-bar CVars, globally altering keybinds, or clobbering other addons' bindings.
8. Keep import/export and wheel configuration locked out in combat.
9. Guard release behavior when combat begins with the wheel already open; verify closing, escape/cancel, entering/leaving combat, and /reload.
10. Preserve 1.0.0 behavior outside combat and existing SavedVariables.

## Prototype stages
- **A — secure smoke test:** a standalone preconfigured, user-clicked macro button works in and out of combat; no movement, visibility or settings changes at runtime.
- **B — secure activation:** opening/closing a prebuilt wheel via hardware input is possible in combat without insecure protected operations.
- **C — directional selection:** four keys select eight segments, activation occurs only on deliberate user release; verify diagonals and cancellation.
- **D — pages:** make a conservative decision for combat-safe nested wheels and page switching; fall back gracefully if unavailable.
- **E — regressions:** UI action restrictions, overrides, macro missing/renamed, other addon compatibility, mouse input, taint logs, Windows and Bazzite.

## Verification
Client-specific behavior matters. Test on the user's WoW Forever client (interface 16001); Retail/Classic examples are design references, not compatibility guarantees.

**Release gate:** experimental branch must never ship automatically. Merge only after explicit approval, real in-game combat tests, and successful CI.

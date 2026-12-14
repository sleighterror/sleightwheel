# SAFETY ALERT — Phase I Alt-hold state driver rolled back

On December 14, 2026, entering combat with Phase I installed caused the WoW Forever client to freeze, requiring the user to force-close the game. **Do not continue testing Phase I.** The experimental changes to `CombatActivationPrototype.lua` and `Input.lua` have been reverted to pre-Phase-I commit `bbdc9d205e61d146c632e642e59ca05f833beb23`. Rollback commits: `d298a591e7545d78c97d662bf9bbeb3ab1790bcb` and `f54f0312a8d60915c8df6c1f1d6d22719f05c88d`.

To recover: exit WoW; pull latest `feature/combat-support` and **replace the installed addon directory with the entire repository `SleightWheel` folder** (avoid stale files); restart client. Do not enter combat until the client loads normally. More conservative recovery is to temporarily install the known published `main`/1.0.0 addon, which does not contain the combat experiment.

Likely regression area: new `RegisterStateDriver(control, "holdwheel", "[combat,mod:alt] on; off")` and its `_onstate-holdwheel` restricted handler, which attempted protected panel Show/Hide plus dynamic secure key binding changes during combat state transitions. The precise hang mechanism has NOT been confirmed; do not reintroduce this implementation without an isolated, bounded test and client-log evidence. No claim that the automatic combat opening works.

---

# SleightWheel combat support: experimental design

Status: Phases A–E passed in-game (Dec 11, 2026). Phase I secure modifier-hold activation is implemented on the experimental branch and awaits in-game tests. Double-tap remains the out-of-combat gesture; hold configured modifier is the in-combat gesture. Phase D confirmed secure macro execution on directional release both inside and outside combat, automatic wheel closure, and no reported Lua/blocked-action errors. Normal SleightWheel wheel behavior is unchanged.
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

## Phase A hands-on test (experimental branch ONLY)
1. In the WoW Forever client, create a harmless player macro named `SWCombatTest` containing `/say SleightWheel combat test`.
2. Install the **entire addon folder built from `feature/combat-support`** in a separate test installation or back up the current version first. Do not publish this build on CurseForge.
3. While out of combat, type `/swcombat arm SWCombatTest`. A small TEST button appears to the right of center.
4. Left-click TEST outside combat and confirm the macro fires.
5. Enter combat with an ordinary enemy and **physically left-click** TEST. Observe whether the macro fires, any taint errors, and whether the rest of the interface remains responsive.
6. After combat, type `/swcombat hide`; ensure the button disappears. `/swcombat status` displays armed/visible state.
7. Repeat with an existing, legitimate combat macro only if the harmless smoke test works. Never assume casting works based solely on a `/say` test.

The prototype intentionally does not add keyboard activation, nested menus, or any combat setting to the existing wheel. It never writes secure macro attributes or changes visibility from its own code during combat. Existing public version stays 1.0.0; this experimental branch is not a release.

## Phase B secure key-toggle test
1. Install the latest `feature/combat-support` branch and `/reload`. The new test panel is initially hidden.
2. **Outside combat**, enter `/swactivate bind` (temporary `Ctrl+F10` override).
3. Press `Ctrl+F10` twice outside combat: the separate **SleightWheel COMBAT TEST** panel should open and close.
4. Enter combat while the binding is armed. Press `Ctrl+F10` to open and close the panel and check for blocked-action errors.
5. Check `/swactivate status`; once out of combat, use `/swactivate unbind`.
6. Confirm normal 1.0 radial menu still operates outside combat and cannot open during combat.

This is a **separate static panel**, not the actual wheel. It contains no interactive gameplay actions. The activation binding is not persisted or installed on normal 1.0 releases. The secure handler owns visibility changes; ordinary addon Lua does not show/hide the protected panel in combat. The binding is installed and removed only outside combat. If the key conflicts with a game binding, unbind after the test.

## Phase C directional input test
The separate static panel now shows eight directions and selected direction labels. No player macros are connected to the directional test yet.

1. Pull `feature/combat-support`, copy the addon folder and `/reload`.
2. **Outside combat**, enter `/swactivate bind`. This temporarily binds `Ctrl+F10` and the four arrow keys on a dedicated experimental controller.
3. Press `Ctrl+F10` to open the combat wheel test. Press/release **Up**, **Right**, **Down**, **Left** separately and observe highlighting and reported selections.
4. Test diagonal overlaps: hold **Up**, press **Right**, release both (NE); similarly test NW, SE and SW. Verify the selected result matches the diagonal on the last release.
5. Repeat while actively autoattacking a mob in combat. Check errors, stuck keys, or missed key-up events. Ctrl+F10 should still toggle the panel.
6. **After combat**, enter `/swactivate unbind` to restore arrow behavior; confirm normal SleightWheel still works outside combat.

This is an input experiment, not a playable combat wheel; it does not cast, open other UI or affect 1.0.0. If selection triggers only on key-down, or cardinal/diagonal results behave strangely, report the exact sequence. That would identify a WoW client key-up limitation before we wire protected combat actions.

## Phase D: secure directional macro dispatch (not released)
The Phase C test wheel can now be configured with existing, named player macros in its eight slots. All bindings and macro references are installed **outside combat**. Its selection logic writes secure action attributes in the protected hardware-click handler, then automatically closes the experimental wheel on the final key release. Ordinary wheel functionality remains unchanged.

1. Pull the experimental branch and install the test addon. Run `/reload`.
2. Create a harmless named player macro `SWCombatTest` with `/say SleightWheel D test`.
3. Out of combat, run `/swactivate macro 1 SWCombatTest`. Optional: assign a second macro with `/swactivate macro 2 OTHER_NAME`.
4. Run `/swactivate bind` and press **Ctrl+F10** to open the experimental wheel. Tap **Up** and release: the assigned macro should fire once, and the test panel should close.
5. Repeat during combat while autoattacking. Confirm the macro fires, no blocked-action errors occur, and the panel closes.
6. Test NE by overlapping Up then Right before releasing both; verify only the assigned NE macro fires. Empty slots should never execute an action.
7. After combat, `/swactivate clear 1` clears the slot and `/swactivate unbind` restores normal arrow behavior.

If secure macro dispatch does not execute on key release, **do not modify global action-button CVars**. Report whether the selection text appeared and whether any blocked-action message or Lua error occurred; we will adjust the secure click dispatch model. No configuration persists through `/reload` and no action is changed in the production wheel.

## Phase D results (reported by user, Dec 11, 2026)
- PASS — named test macro executes outside combat.
- PASS — experimental wheel closes after selection outside combat.
- PASS — named test macro executes during combat.
- PASS — experimental wheel closes after selection during combat.
- PASS — no Lua errors or blocked-action errors observed.

These results validate the core secure execution path on WoW Forever, not yet production-wheel integration. Additional regressions, diagonal macro dispatch, hold/double-tap activation, and actual gameplay spell macros remain to be tested.

## Next milestone: integrate real menus conservatively
- Build an **out-of-combat secure snapshot** of a chosen combat-capable wheel's eight existing named macro slots.
- Reuse the Phase D secure selector/dispatch engine while retaining the current default UI behavior outside combat.
- Define combat-safe activation that does not depend on insecure modifier event handlers.
- Keep wheel editing, binding changes, normal UI actions, and any unsupported nested-page navigation disabled during combat.
- Invalidate/rebuild snapshots only outside combat after edits, imports, macro changes, and reload.
- Verify cancellation and overlapping direction release, then real combat spells, cooldowns, targeting and other addons.

## Phase E experimental saved-wheel snapshot (Sinister Strike test)
The independent `Ctrl+F10` combat wheel can use the **existing named player macros** assigned to any one existing SleightWheel wheel, matched by its exact name or index. This does **not** replace the production radial interface or its original activation yet.

1. In WoW create a macro named `SWStrike` with `#showtooltip Sinister Strike` and `/cast Sinister Strike`.
2. Out of combat, use SleightWheel's ordinary Wheel Editor to place **SWStrike** as a named macro action on an existing wheel (for example the north slot of a new `Combat` wheel). This uses your normal SavedVariables wheel definitions.
3. Pull and install `feature/combat-support`, then `/reload`.
4. Enter `/swactivate wheel Combat` (or `/swactivate wheel` with no name to list the wheels). `/swactivate status` lists macro-equipped directions, and other actions remain empty.
5. Out of combat, run `/swactivate bind`. `Ctrl+F10` opens the experimental selector, and the configured direction should execute your assigned macro when released.
6. Find a hostile target in melee range with enough energy. While in combat, `Ctrl+F10`, press/release the configured direction, and confirm Sinister Strike actually deals damage. **Do not use a `/say` macro as proof of combat spell execution.**
7. Out of combat, edit your macro or wheel and run `/swactivate refresh` to rebuild. `UPDATE_MACROS` and leaving combat also trigger a best-effort snapshot refresh, but wheel-editor edits can require a manual `refresh`.
8. Out of combat, run `/swactivate unbind` to restore normal key behavior.

Known limits: snapshot updates are forbidden in combat; your latest out-of-combat snapshot persists through a fight. Existing nested wheels, non-macro entries, combat activation via double-tap Alt, configurable directional keys, and the production wheel UI are not yet integrated. Manual `/swactivate macro N NAME` test overrides clear the selected saved wheel; select it again with `/swactivate wheel NAME`.

**Do not publish:** this is a manually armed experiment, not a release candidate.

## Phase E results (user test, Dec 11, 2026)
- PASS — existing Combat wheel and SWStrike macro recognized.
- PASS — saved-wheel macro executes outside combat.
- PASS — Sinister Strike successfully deals damage during combat.
- PASS — experimental wheel closes after selection.
- PASS — no Lua or blocked-action errors observed.

This validates the **saved-wheel → secure snapshot → directional hardware input → combat spell execution** path on the WoW Forever client. It does not yet validate the normal SleightWheel radial UI, double-tap/hold activation, nested combat navigation, multi-action wheel behavior, other key configurations, or broad taint regressions.

## Next development milestone: unify the interface
- Reuse the current rendered wheel's appearance, iconography, highlights, names and labels, with a secure combat controller owning restricted visibility and action execution.
- Establish a predictable combat wheel selection rule (prefer explicit selected wheel, rather than unexpectedly converting an interface wheel).
- Keep combat snapshots constructed and refreshed out of combat only. Ensure editing, import and macro changes invalidate snapshots safely.
- Preserve normal noncombat use of UI actions and nested wheels, and prohibit protected changes from insecure callbacks in combat.
- Test activation key UX and cancellation independently before any release candidate.
- Do not publish or merge until regression tests pass.

## Phase F: experiment with existing wheel visuals (awaiting in-game test)
This replaces the *visible panel* of the Phase E secure controller with the actual `SleightWheelFrame`. It does **not** enable all Blizzard UI operations or nested pages in combat. Secure directional macro selection remains the only combat action.

1. Out of combat, select the desired wheel in normal SleightWheel (using scroll/normal navigation), then **close the normal wheel**. Use a wheel containing your existing `SWStrike` macro.
2. `/swactivate live` snapshots the currently selected wheel (by immutable wheel ID), refreshes its existing icon/label layout, and points the secure controller at that real visual frame.
3. `/swactivate status` confirms the snapshot and the `[existing visual]` mode.
4. `/swactivate bind` temporarily assigns Ctrl+F10 and arrow keys.
5. Out of combat, press Ctrl+F10, ensure the **real styled wheel** appears, then release the direction assigned to SWStrike. Confirm both spell execution and automatic closure.
6. Repeat during combat while autoattacking. Test Ctrl+F10 to cancel an open wheel; test repeated opening after each close. Check Lua/blocked-action errors.
7. After combat, `/swactivate unbind`, then `/swactivate test` to return to the separate prototype visuals. Normal modifier activation should continue working when the experimental live mode is disarmed.

**Limits:** This test deliberately retains Ctrl+F10 and arrow keys. Existing wheel rendering is reused but the original modifier/double tap event handler remains insecure and is bypassed. Wheel switching with scroll, right-click cancellation, UI commands and nested navigation are disabled while this secure live mode is armed; non-macro slots close without executing. This is NOT "all actions in combat"; Blizzard protected restrictions cannot be bypassed. Only enable experimental mode out of combat. If the secure toggle fails to show the normal wheel or errors, unbind out of combat and report exact errors.

## Phase F.1 corrective test (after Phase F regression)
Observed: existing wheel opened but macro execution was uncertain, and normal double-tap Alt was suppressed while the experimental controller was bound.

Code changes:
- Preserve normal modifier double-tap / single / hold activation **out of combat** in experimental live mode; it now toggles the same secure-armed visual frame instead of taking the old, incompatible input path.
- Avoid `LockHighlight` and `UnlockHighlight` on secure action buttons from insecure callbacks while in combat. That protected UI interaction was a possible cause of casting regression; not yet proven.
- Do not claim double-tap Alt works **during combat**. The client forbids opening protected UI via this insecure event path; `Ctrl+F10` remains the verified hardware-secure activation.

Retest: pull latest branch, install, `/reload`; out of combat, open normal wheel and select `Combat`, close it, `/swactivate live`, `/swactivate bind`. Verify both double-tap Alt **out of combat** and Ctrl+F10 (inside/outside combat) can open the wheel. Then try Sinister Strike with directional release during combat. Observe whether highlight and action occur. `/swactivate status` should still list `N: SWStrike`. After combat, `/swactivate unbind`, `/swactivate test`.

If casting still fails, compare with `/swactivate unbind` → `/swactivate test` → `/swactivate wheel Combat` → `/swactivate bind` to validate that the isolated Phase E macro path still succeeds. Capture any Lua error or blocked-action message. This A/B test determines whether the remaining issue is specifically attached to the existing visual frame.

## Phase G: one wheel, automatic experimental arming (awaiting in-game testing)
After addon load, experimental `feature/combat-support` now automatically binds a secure combat toggle to `Ctrl+F10`. It uses the same currently active SleightWheel UI and takes snapshots of the current wheel's macro slots. **No `/swactivate live` or `/swactivate bind` commands should be necessary** after `/reload`.

- Out of combat: normal double-tap Alt should open the regular wheel. Its current page can be changed by scrolling; this updates the preconfigured secure macro snapshot. All UI and emote actions remain ordinarily accessible outside combat. The selected current page, not a separate Combat wheel, determines the combat macro slots.
- In combat: `Ctrl+F10` should open exactly that wheel. The configured directional keys work through the secure handler; only named player macros can execute. Direction keys are captured while the wheel is **open**, not globally. A mouse click on a macro slot uses the button's existing secure action and a newly attached secure post-click close handler.
- Close/cancel: `Ctrl+F10` toggles the wheel securely, and successful macro selection by mouse or direction should close the wheel; right-click and UI navigation remain restricted during combat.
- Double-tap Alt **in combat** remains unsupported because the current event-driven activation cannot perform protected Show in combat. Future work requires a hardware-secure keybinding or alternate activation UX; an insecure modifier event must never trigger restricted actions.
- Existing wheel navigation to linked wheels during combat is **not enabled**; the selected wheel is frozen through the fight. Editing and importing remain forbidden during combat.
- Debug escape hatch: out of combat, `/swactivate unbind` disables the experimental secure controller; `/reload` reenables it for this branch.

**Test:** After pulling/reinstalling the branch, `/reload` then `/swactivate status`. It should report `[existing visual]`, bound, and macro slots from the currently selected wheel. Test double-tap Alt with no slash setup, scroll to Combat wheel, and verify the status snapshot follows the page. Outside combat and during combat try Ctrl+F10 and both directional/mouse Sinister Strike selection, noting whether the wheel closes and arrow controls work again afterward. Finally verify normal non-macro actions outside combat. Please report any blocked actions immediately.

**Not release-ready:** These auto-enable, arrow-capture, and secure mouse-close changes are unvalidated. They are confined to the combat branch. Do not upload them to CurseForge or merge to main.

## Prototype stages
- **A — secure smoke test:** a standalone preconfigured, user-clicked macro button works in and out of combat; no movement, visibility or settings changes at runtime.
- **B — secure activation:** opening/closing a prebuilt wheel via hardware input is possible in combat without insecure protected operations.
- **C — directional selection:** four keys select eight segments, activation occurs only on deliberate user release; verify diagonals and cancellation.
- **D — pages:** make a conservative decision for combat-safe nested wheels and page switching; fall back gracefully if unavailable.
- **E — regressions:** UI action restrictions, overrides, macro missing/renamed, other addon compatibility, mouse input, taint logs, Windows and Bazzite.

## Verification
Client-specific behavior matters. Test on the user's WoW Forever client (interface 16001); Retail/Classic examples are design references, not compatibility guarantees.

**Release gate:** experimental branch must never ship automatically. Merge only after explicit approval, real in-game combat tests, and successful CI.

## Unified-wheel crash fix — December 11, 2026
- Observed Lua error at `CombatActivationPrototype.lua:186`: attempt to call nil value from `control:SetBindingClick()` on normal Alt activation.
- Root cause: secure-handler `SetBindingClick` and `ClearBindings` are methods for the *restricted execution environment*, not callable directly as ordinary Lua methods on the frame.
- Fix: outside combat, use `control:Execute([[ self:SetBindingClick(...) ]])` and `control:Execute([[ self:ClearBindings() ]])`; preserve existing secure snippets for combat.
- Retest after pulling updated branch: install and `/reload` with no `/swactivate` commands. Check double-tap Alt outside combat, wheel close, arrow selection, Ctrl+F10 during combat and mouse click during combat, and any Lua errors.
- Do not claim the unified controller works until this regression test passes.

## Phase G regression retest: unified auto mode (Dec 11)
User results: double-tap Alt and directional selection work out of combat; Sinister Strike executes on mouse or directional input when the wheel was opened before entering combat. Neither Alt nor Ctrl+F10 could newly open the wheel during combat. First activation displayed outdated/prototype visuals until scrolling, and mouse-click macro selection did not close the wheel during combat.

Follow-up changes on experimental branch: startup now calls `SW.Refresh()` to render saved-wheel visuals and explicitly hides the standalone prototype. Secure mouse close checks the actual clicked button's macro attributes and visible panel, rather than depending on a potentially stale `armed` flag. For debugging, `/swactivate status` now prints `Secure activations` (incremented inside hardware-secure Ctrl+F10 handler), `Secure mouse closes`, and `Armed`.

Retest after copying latest commit and `/reload` (no special activation commands): double Alt outside combat should immediately show the real current wheel. Verify mouse-close after macro from a wheel already open at combat start. While fully in combat with wheel closed, try Ctrl+F10 once and then run `/swactivate status` to inspect counter change **after leaving combat**. If counter increments but wheel remains closed, secure visibility/ref/taint needs investigation; if unchanged, activation binding/button click delivery is the next issue. Double-tap Alt during combat is not yet supported. Do not merge/release this build.

## Phase H — direct Alt-in-combat experiment (Dec 11, 2026)
User explicitly requested removing the alternate activation experiment and checking whether their original double-tap Alt can open the existing wheel during combat. The existing modifier handler no longer rejects modifier state events in combat. CombatLiveToggle now attempts `SW.frame:Show()` via an error-capturing `pcall` during combat, without attempting insecure secure attribute/binding mutations. This test may be rejected by WoW's protected-frame restrictions and may produce a blocked-action notification despite `pcall`. It does **not** guarantee the controller is armed if Show succeeds. No protected combat restrictions are circumvented. Outside-combat activation and tested macro dispatch unchanged. Test only on the experimental branch, with /reload after deployment, and report whether Alt event is observed, UI appears, and any blocked actions/errors. Never merge solely on a successful insecure Show observation.

## Phase I: secure modifier-hold activation on the same wheel
- Installed a `SecureHandlerStateTemplate` modifier-state driver on the existing combat controller: `[combat,mod:alt] on; off` for left/right Alt (similarly ctrl/shift when configured). Unlike ordinary Lua modifier events, the restricted `_onstate-holdwheel` handler may show/hide the same pre-refreshed `SleightWheelFrame` and bind/unbind directional keys in combat.
- The experiment **does not attempt protected operations from ordinary Alt events during combat**. Double-tap remains out-of-combat only. **HOLD Alt** during combat, select a macro direction or click its icon **without releasing Alt**, and release Alt to cancel if no selection.
- The handler binds both the physical directional key (`UP`) and modifier-prefixed key (`ALT-UP`) while Alt is held, to account for modified key dispatch.
- The prior `Ctrl+F10` override is no longer registered automatically; no slash commands required for setup on this branch. `/swactivate status` remains debug-only and includes `Secure hold opens` count and `Secure mouse closes` count.
- **Test**: Pull branch and install then `/reload`. Outside combat verify double-tap Alt still opens and closes the same wheel and scroll/normal UI actions work. Enter combat with wheel closed. Press and HOLD Alt: expect real wheel (not prototype), then while still holding Alt press+release the direction with `SWStrike`; confirm actual Sinister Strike and wheel closure. Repeat using mouse click. Then hold/release Alt without selecting to confirm cancel. Check Lua and blocked-action errors. Check `/swactivate status` out of combat for secure hold-open counter.
- **Limits**: This is not double-tap Alt in combat; secure state drivers cannot recognize two taps or timing in the way our normal Lua listener does. The selected wheel is frozen while fighting, protected Blizzard UI operations are still unavailable, and client support on WoW Forever is unverified. Never merge or publish until these tests pass.

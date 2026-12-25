# Research: the pointer dot (2026-12-24)

Wish: a dot in the middle of the screen; what it is over takes the spell or the pet's attack, like a mouseover macro. A target picked with Tab comes first.

From Blizzard's source for Forever (`blizzard-ui-source-forever`), read, not yet seen in the game:
- **The game has a dot of its own**, `Blizzard_Gamepad/UI/Reticle/GamepadReticle.lua`: 4 pixels, at `GetCursorCenterPosition()`, only with the game's own gamepad interface
  (`InputUtil.IsGamepadUIEnabled`). It hides while `IsCursorVisible()`.
- **What lies under it is `mouseover`.** `Blizzard_GamepadActionBars/MainActionBarFrame.lua` line 293, "Attackable mouseover (reticle) enemy", asks `UnitExists("mouseover")`, and
  the next entry asks for `softenemy`. The hidden pointer reports units only while `C_GamePad.GetAllowHoverEventsWithFreeLook()` is true
  (`FrameControlsManager.lua` switches it off while a menu is in use).
- **Bar spells at the mouseover** are the game's own option "Mouseover Cast", CVar `enableMouseoverCast` with the modifier `MOUSEOVERCAST` = NONE:
  `SecureButton_GetModifiedUnit` (`SecureTemplates.lua` line 176) then gives `mouseover` for a harmful spell on an enemy and a helpful one on a friend. It comes before the
  target. So "Without a target" (`Aim.lua` `A.wantsCast`) switches the CVar off while you have a target and on when you have none. `isSecure` of `C_CVar.GetCVarInfo` says
  whether that is locked in a fight; then it is left as it is until the fight ends.
- **Soft targeting** (`SoftTargetEnemy`, on for gamepads) picks by the way you face, not by the dot. Without a mouseover and without a target a spell goes to `softenemy`; the dot is orange then.
- **`/petattack [@mouseover,harm,nodead][]`** works: `SlashCommands.lua` line 661 hands the unit of the condition to `PetAttack`.

The user confirmed in the game (2026-12-24, 1.4.10) that the dot takes what it lies on.

**Catching what is near (1.4.13).** Soft targeting cannot do it: `SoftTargetEnemyArc` only knows the way the character faces. A nameplate under the pointer is `mouseover` too, and its
area can be changed: `SetHitTestPoints` / `GetHitTestPoints` / `CanChangeHitTestPoints` on the nameplate (`FrameAPINamePlateDocumentation.lua`; "normally blocked for tainted code during
combat, except on the tick a unit is first assigned"), used by the game in `Blizzard_NamePlateUnitFrame.lua` `UpdateHitTestArea`. `C_NamePlateManager.SetNamePlateHitTestInsets` was not
used: it stays inside the nameplate ("clamped to the bounds").

Seen in the game (2026-12-24, 1.4.13): `GetHitTestPoints` is refused to addons ("Action[FrameMeasurement] failed because[Can't measure restricted regions]"), so it is not called since
1.4.17. The game sets its own area each time a nameplate gets its unit, before `NAME_PLATE_UNIT_ADDED` reaches us.

To see in the game: does the area reach outside the nameplate (the clamp is only documented for the insets), is Medium the right size, and does the casting CVar change in a fight.

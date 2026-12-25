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

To see in the game: does `mouseover` follow the hidden pointer with the classic interface and our layouts, and does the CVar change in a fight.

# Research: the gamepad layout (one bar for the controller), 1.3.73

The user's request (2026-11-17): a layout, called the gamepad layout, with ONE row of 12 buttons at the bottom. With no modifier it shows action bar 1, with the first modifier action bar 2, with the second action bar 3, with both
action bar 4 (whatever is usable right now). Everything else at the bottom goes: no glyphs (key labels), no fancy art or framing, no micro menu, no bags. Buttons with nothing on them are hidden and the rest move together, evenly,
with an adjustable distance. The user chose "empty buttons" as the meaning of "bars that are not occupied" (not whole empty bars). The idea is Ubermoc UI's action bars (`UbermocUI/ActionBars.lua`: `mode = "held"`, `hideEmpty`, `centerVisible`, `gap`, `hideGame`).

## Sources read
- `Blizzard_ActionBar/Shared/ActionBar.lua` `ActionBarMixin:ActionBar_OnLoad`: every button is created inside its own `ButtonContainer<i>` frame; the main bar's buttons are named `ActionButton<i>`, the others `<BarName>Button<i>`
  (`MultiBarBottomLeftButton1..12`, `MultiBarBottomRightButton1..12`, `MultiBarRightButton1..12`). The button is anchored `CENTER` of its container; the bar's layout (`UpdateGridLayout`) moves the containers.
- `Blizzard_ActionBar/Shared/MultiActionBars.lua` and `MultiActionBars.xml`: `MULTIACTIONBAR1BUTTON` = `MultiBarBottomLeft`, 2 = `MultiBarBottomRight`, 3 = `MultiBarRight`: the same bars `Binds.lua` fills for the four layers.
- `Blizzard_ActionBar/Shared/ActionButton.lua` (`GetActionButtonForID`, button mixin), `SecureTemplates.lua` (`CalculateAction`): a button's action number, asked with `HasAction`.
- `UbermocUI/ActionBars.lua` (read, not copied): re-anchors the game's own buttons to a frame of its own (`btn:SetPoint("BOTTOMLEFT", root, ...)` after `SetScale(root effective scale / parent effective scale)`), hooks `SetPoint` and
  `SetSize` to put a button back when the game moves it, keeps notes about buttons in its own weak tables (writing a field on a protected button taints it), `SetIgnoreParentAlpha(true)` on the buttons so the bar's alpha does not carry them,
  shows the held layer with alpha (the active row 1, the others 0), raises the held layer's frame level (only out of combat), moves empty buttons out of sight and out of the mouse's way, and asks the bar to lay itself out again only out of combat.
- `docs/LUA-WOW-GUIDE.md` section 3: protected frames are only moved out of combat; never write fields on Blizzard frames; secret values.
- `Fade.lua`: the game's bottom art are existing Fading elements (`mainbar`, `bar2`, `bar3`, `bar4`, `micro`, `bags`, `xpall`); `F.implicit` gives a value without an entry on the Fading page, an explicit setting there still wins.

## How it is built (GamepadBar.lua, BarsPage.lua)
- Out of combat: for each of the four layers the 12 buttons are split into shown and empty (`HasAction`); shown ones are centred in a row of total width `12*size + 11*gap`, evenly spaced; empty ones go to x = -5000 (out of sight and mouse).
  All four rows sit on the same spot. A layout asked for in combat waits for the end of the fight (`PLAYER_REGEN_ENABLED`).
- In combat only alpha changes: the held layer (`IsShiftKeyDown`, `IsControlKeyDown`, `IsAltKeyDown`: shift, ctrl, both) is 1, the others 0. Checked on `MODIFIER_STATE_CHANGED` and ten times a second.
- Art: `F.implicit` returns 0 for the art keys while the layout is on and Hide the game's art is on; the buttons' `HotKey` text is hidden. Nothing is drawn by us: no plates, no borders (Blizzard's own button art stays).
- Dragging something (a spell from the book): `GetCursorInfo()` non-nil keeps every slot, so there is a place to drop on.
- Turned off: every button gets back its saved points, scale and size, alpha 1 and follows its bar's opacity again.

## Not verified in the game
Everything (offline test only: layers, even centring, empty buttons, put back when off): that `IsShiftKeyDown` follows the controller's emulated modifiers (`GamePadEmulateShift/Ctrl`, `Binds.lua`) and `MODIFIER_STATE_CHANGED` fires for them; that `btn.action`
or `CalculateAction` gives the real slot for the main bar after a page change or a form; that the game does not move the buttons back (edit mode) faster than the hooks fix it; how it looks and sits with the user's edit mode layout;
that bars 2 to 4 are switched on in the game's action bar settings (a bar that is off is hidden by the game and so are its buttons); mouse clicks on stacked layers (only the held layer is raised). `/ubf bars` reports the settings and,
for each layer, how many buttons were found, how many the game shows and how many are empty.

## 1.3.74: what the user asked for next (2026-11-17)
- The gamepad bar needs its own fading; each button must show the controller button it is bound to; the game's art the layout hides must be hidden for good (no mouse-over brings it back) except the experience bar, micro menu and bags, which stay
  adjustable; everything the layout changes belongs in one place (the Bars page) including a button that opens the game's Edit Mode to move those parts.
- Bound button: `GetBindingKey("ACTIONBUTTON<n>")`, `"MULTIACTIONBAR1BUTTON<n>"`, `"MULTIACTIONBAR2BUTTON<n>"`, `"MULTIACTIONBAR3BUTTON<n>"` (Binds.lua `MAIN_BARS`) give the keys, such as `SHIFT-PAD3`; the base `PAD3` goes to `UF.glyph(pad)`
  (Layouts.lua, the game's own `KEY_PAD3_*` pictures). The pictures are font strings of a frame of ours (child of the root frame), never anything written on the game's buttons.
- Fading engine (`Fade.lua`): `F.forced[key]` (hidden for good, ignores the universal mouse-over opacity and the chat reveals), `F.target(key, active, isOver)` (the one place that decides an element's opacity), `F.editing()` (no fading while
  `EditModeManagerFrame` is shown, so a hidden part can be seen and moved), `F.GBAR` (element `gbar`, frame = our root frame `UbermocForeverGamepadBar`; the buttons ignore their parent's opacity, so `GamepadBar.refresh` multiplies the root's opacity in).
- Edit Mode: the game's `/editmode` does `if EditModeManagerFrame:CanEnterEditMode() then ShowUIPanel(EditModeManagerFrame)` (`Blizzard_ChatFrameBase/Mainline/SlashCommandsOverrides.lua`); the button does the same through `securecallfunction`.
  While it is open the layout gives the buttons back (`release`) and takes them again when it closes (polled ten times a second).
- Not touched: the stance, pet and possess bars and the extra action button (the user did not name them; they stay where the game puts them).
- Not verified in the game: all of it. Also open: whether the photo from the game (micro menu and bags still visible next to the layout row, no bound-button pictures yet) was the mouse-over opacity lifting them or an explicit Fading page setting that wins over the layout's default.

## 1.3.75: what the user asked for next (2026-11-17, after a photo of 1.3.74 in the game)
The photo showed the layout row working with the bound-button pictures (X, A, B, Y, d-pad, RT, LT) and the micro menu, bags and XP bar visible beside it. The user's wishes: by default the micro menu bottom right, the bags above it (separate, looking connected),
the XP bar flush with the top of the screen; the bound-button pictures in the middle of the top edge of each button, half hanging over; cooldowns with the game's countdown timer but no dark sweep (a highlighted line moving round, back at 12 o'clock when ready);
a slight red hue on the button picture of an ability that is out of range, normal in range.
- Cooldown: the game's button template makes the cooldown frame with `drawEdge="false"` and a dark `SwipeTexture` (`Blizzard_ActionBar/Mainline/ActionButtonTemplate.xml`, `parentKey="cooldown"`); `ActionButton_ApplyCooldown` only calls `SetCooldown` / `Clear`
  (`Shared/ActionButton.lua`), so `SetDrawSwipe(false)` and `SetDrawEdge(true)` on `btn.cooldown` stay. The countdown numbers are the game's own (`SetHideCountdownNumbers(false)`).
- Range: the game's buttons only tint the key text red (`ActionButton_UpdateRangeIndicator`, fed by the event `ACTION_RANGE_CHECK_UPDATE` with slot, in range, checks range); the key text is hidden here, so the layout listens to the same event and tints the bound-button picture red (1.3.78; before that a red overlay over the button)
  (a colour texture on our own frame, not written on the button) over the button of that slot (`B.setRange`).
- Places: the micro menu (`MicroMenuContainer`), bags (`BagsBar`) and experience bars (`StatusTrackingBarManager`) are Edit Mode systems. A system's `SetPoint` is `SetPointOverride`, which tells Edit Mode a position changed
  (`EditModeSystemTemplates.lua`), so `SetPointBase` and `ClearAllPointsBase` are used, only while `IsInDefaultPosition()` is true (a part moved in Edit Mode is left where Edit Mode put it), with a `SetPoint` hook that puts the place back when the game's layout moves it.
  When the layout is turned off, or Edit Mode opens, the saved points come back. The bags are anchored to the micro menu frame (`BOTTOMRIGHT` to `TOPRIGHT`, 2 up), so they follow it.
- Not verified in the game: all of it; also whether the game's managed frame containers move these parts again faster than the hook puts them back, and how the XP bar looks flush with the top of the screen.

## 1.3.76: face button colour and the end caps (user request, 2026-11-17; the game was down for maintenance, so nothing could be checked in it)
- The game draws A, B, X and Y in colour (`Gamepad_Ltr_A/B/X/Y_64` atlases, strings built by `SetGamepadBindingStrings` in `Blizzard_SharedXML/SharedConstants.lua`: `"|A:Gamepad_Ltr_X_64:24:24|a"`). Inline markup cannot be desaturated, so
  the layout takes the atlas name out of `UF.glyph(pad)` (Layouts.lua) and draws a texture (`SetAtlas`, `SetDesaturated`). Only `PAD1..PAD4` are desaturated (the triggers, bumpers and d-pad are already neutral); the option colours them back.
- The "dragons" are the main bar's end caps: `MainActionBar.EndCaps.LeftEndCap` / `RightEndCap`, frames 154 x 95 with the atlases `ui-hud-actionbar-gryphon-left/right` (`Blizzard_ActionBar/Camelot/MainMenuBarEndCaps.xml`), and Edit Mode systems
  (`EditModeMainActionBarEndCapLeft/RightSystemTemplate`), anchored to the ends of the game's main bar. Before 1.3.76 they were in the layout's forced-hidden list, no option. They stay anchored to the game's own main bar frame, which the layout does not move,
  so left alone they would not hug the row. The option moves them with `SetPointBase`/`ClearAllPointsBase` to the ends of the shown buttons of the held layer (`B.updateCaps`), makes them ignore the bar's alpha (it is 0) and sets their alpha to the bar's fading;
  only while `IsInDefaultPosition()`; released (saved points, alpha 1, no ignore) when the option or the layout is turned off or Edit Mode opens.
- Not verified in the game: all of it; also whether `MainMenuBarEndCapMixin:UpdateVisibility` (it hides a cap that does not fit on the screen, measured from its anchor) behaves with the cap anchored to our row, and whether moving a cap while in combat
  is allowed (it is not tried: placing waits for the fight to end).

## Buffs, debuffs and the unit frame settings (research, not built)
- Settings: `Enum.EditModeUnitFrameSetting.CastBarUnderneath = 1` (player frame) and `BuffsOnTop = 2` (target frame), `Blizzard_EditMode/Shared/EditModeSettingDisplayInfo.lua:203,217`; the game changes one through `EditModeManagerFrame:OnSystemSettingChange(systemFrame, setting, value)` (`EditModeManager.lua:400`) and saves with `EditModeManagerFrame:SaveLayouts()` (`:1655`). Both are the game's own Edit Mode code: calling them from our code runs them under our taint (the same class of problem as the marker menu, docs/LUA-WOW-GUIDE.md section 3). Unverified: whether it is refused or spreads taint into Edit Mode.
- Buffs and debuffs are two Edit Mode systems, `BuffFrame` and `DebuffFrame` (`Blizzard_BuffFrame/BuffFrame.xml:6,87`), aura containers that lay their icons out themselves (flow layout, `Blizzard_AuraContainerFlowLayout.lua`) from an anchor point; placing them like the stance bar (SetPointBase, only at the default position) is possible, but which side they grow to when centred needs the layout's anchor point, not yet read.
- Nothing from here is built; the user chose "try it as a button" and the taint question is open.

## 1.4.4: opening Edit Mode without taint (build 1.60.1.71619)
- `EnterEditMode` redraws the raid frames, and `CompactUnitFrame_UpdateHealthColor` compares the bar's color, which is secret (`CompactUnitFrame.lua`:697-698): an error when our code is in the call.
- `/editmode` is an ordinary slash command that calls `ShowUIPanel(EditModeManagerFrame)` (`Mainline/SlashCommandsOverrides.lua`:352-358). `ParseText` finds it through `ImportAllListsToHash`, which reads the
  lists with `secureexecuterange` (`ChatFrameUtil.lua`:809-834), so other addons' commands do not taint it. A secure button's `macrotext` reaches it.
- Closing: Esc runs `EditModeManagerFrame_EscapePressed` (`EditModeManager.lua`:12-21), which asks about unsaved changes or hides the window; the binding command is `TOGGLEGAMEMENU`.

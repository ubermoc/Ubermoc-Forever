# Research: moving around the game's interface with a controller

Written 2026-11-15. Nothing here is from memory: every claim names the file and line it came from, in the copy that
was read. **Read** means the code was opened and read. **Not tried** means it has not been run in the game.

Sources read (all cloned fresh today):

| Short name | Repo and commit | Licence |
| --- | --- | --- |
| **UbermocUI** | [ubermoc/Ubermoc-UI](https://github.com/ubermoc/Ubermoc-UI) `09d87d3` | All Rights Reserved, Marcos (same author as this repo) |
| **ConsolePort** | [seblindfors/ConsolePort](https://github.com/seblindfors/ConsolePort) `5d526b2` (2026-11-13) | Artistic License 2.0 |
| **ConsolePortNode** | [seblindfors/ConsolePortNode](https://github.com/seblindfors/ConsolePortNode) `b86ed65` | **GPL v2** (header of `ConsolePortNode.lua`) |
| **Blizzard Forever UI** | [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source) branch `forever`, `bebcb6b`, build 1.60.1.70938 (`version.txt`) | Blizzard's |

**Licence warning.** This repo is MIT. ConsolePortNode is GPL v2, so its code cannot be copied here. ConsolePort is
Artistic 2.0, which has conditions on copying. The approach in both can be learned from and written fresh; do not paste
their code. UbermocUI is Marcos's own: his decision whether to port code from it.

## 1. How UbermocUI does it (it uses the game's own cursor)

Everything below is in `UbermocUI/PadCursor.lua` unless another file is named.

**The idea.** While one of the game's windows is open, the addon turns on the game's real cursor
(`SetGamePadCursorControl(true)`, `update()` line ~635) and *moves that cursor* from button to button with the D-pad.
A and X then click for real (`SimulateMouseClick`, `click()` ~319). Header comment lines 5-10.

| Piece | Where | What it does |
| --- | --- | --- |
| Which windows count | `P.OpenWindows` L90-109 | Walks `UISpecialFrames`, `GetUIPanel(left/center/right/doublewide/fullscreen)`, the game menu, the bags. |
| Which windows it leaves alone | `OWN_WINDOWS` L54-62, `P.OwnOpen` L60-73 | Its own windows, the question popups (`StaticPopup1-4`), ready checks and similar keep a separate drawn pointer. |
| When it is active | `P.Wants` L116-121 | Not in combat, game cursor engine on, a window is open, none of the "own" windows is open. |
| Finding buttons | `P.Nodes` L225-233, `visit` L207-223 | Recursively visits children (depth 14, max 900), keeps `Button`/`CheckButton` that are mouse enabled and visible, stores centre and rectangle. |
| Choosing the next button | `P.Pick` L236-251 | Candidates must be at least 6 pixels along the direction. Score = distance along + 2 x distance across. Lowest wins: "straight ahead beats off to the side". |
| Moving the cursor | `P.MoveTo` L280-288, `checkLanding` L290-302 | Calls `SetCursorPosition`; the units are corrected by reading `GetCursorPosition` back on the next frame. |
| Where the cursor is | `P.Snap` L304-317 | On a button: pick the neighbour. Not on one yet: go to the nearest. |
| Bumpers | `onButton` L535-567, `Tabs.Target` L192-197, `tabsFromFrame` L143-168 | Look for `frame.tabs`/`selectedTabID` or `numTabs`/`selectedTab` up to depth 6, go to the next/previous tab, **wrapping round**. The tab is clicked on button *release* (`onButtonUp` L526-533). |
| Triggers | `onButton` | `SimulateMouseWheel` to scroll. |
| B | `P.Back` L342-362 | Closes the top thing in order: a question popup (`StaticPopup_EscapePressed`), the settings panel (`SettingsPanel.Close(true)`), then `CloseMenus` and `CloseAllWindows`. It deliberately avoids the game's full Escape action "because it also stops casting and clears the target and can use up the press". |
| Taking the buttons | `syncInput` L619-633 | `input:EnableGamePadButton(true)` with `OnGamePadButtonDown` / `Up` scripts; released when no window is open. |
| The game's own click buttons | `manageClicks` L573-596 | The game clicks with CVars `GamePadCursorLeftClick` (default R2) and `GamePadCursorRightClick` (default R1). It sets them to `NONE` while it has the buttons and puts them back after. |
| Combat | `onCombatStart` L655-670 | Releases the buttons and closes every window. |

### Accept and decline questions (`Extras.lua`)

- Lines 3732-3745: a popup is a confirmation when its `which` is `BIND_ENCHANT`, `REPLACE_ENCHANT` or
  `ACTION_WILL_BIND_ITEM`; "button 1 = accept, button 2 = decline" (the comment says so).
- `updateConfirm` L3767-3810: shows a small bar under the popup, a green A "Accept" and red B "Decline", and creates two
  `SecureActionButtonTemplate` buttons (`UbermocCursorAcceptBtn`, `UbermocCursorDeclineBtn`) whose `clickbutton`
  attribute is `popup:GetButton1()` / `GetButton2()`. A and B are bound to them with `SetOverrideBindingClick` for as
  long as the popup is up, then returned to normal.
- Deleting a good item asks you to type DELETE; `Extras.lua` L4549-4580 fills it in for you when a controller is used.

### The Y menu on a bag item or spell (`Extras.lua`)

- `openItemMenu` L3117. The menu is for **bag and bank items and spellbook spells only**; on anything else it says so.
- Entries (L3140-3200): **Use / equip** (or **Sell** when a vendor is open), **Equip in a bag slot** (for bags),
  **Pick up / move**, **Add to the utility ring** (usable items), **Delete** (asks "Really delete?" first),
  **Sort bags**, and profession actions **Disenchant / Prospect / Mill** when the spell is known.
- *Use* and *Sell* are secure buttons (`type=item` or a `/click <slot> RightButton` macro) because "the game only lets a
  real button press use an item" (comment, L3147).
- Y is handed over by `onButton` (PadCursor L560-565) to `API.cursorItemMenuFrom`.

### Held buttons while a window is open (`Extras.lua` `setPadBindings`, L3281-3330)

D-pad, bumpers, triggers and A/X/B/Y are taken with `SetOverrideBindingClick(owner, true, key, <button name>, "LeftButton")`
and given back on close. A modifier button (Shift/Ctrl/Alt emulation) is never taken (`isPadModifier` L3271).
Binding a key from the Key Bindings page onto the same job wins over the default face button.

## 2. How ConsolePort does it (it draws its own highlight and never moves the mouse)

- Header, `ConsolePort_Cursor/View/Cursor.lua` L1-6: "Creates a cursor used to manage the interface with D-pad.
  Operates recursively on frames and calculates ... node priority and position on screen."
- **Finding nodes:** the separate library ConsolePortNode. `IsRelevant` L248-257, `IsInteractive` L241-246,
  `IsDrawn` L263-274, recursive `Scan` L339-356, clipping check for scroll frames `CheckClipping` L319-337. Frames can
  carry attributes `nodeignore`, `nodepriority`, `nodesingleton`, `nodepass` (header L23-30).
- **Choosing the next node:** `NavigateToBestCandidateV3` L720-744 weighs each candidate by distance **and the angle off
  the direction pressed** (`weight = 1 + offset/DIVDEG`), with `NavigateToClosestCandidate` L746 as the fallback.
- **Clicking:** the cursor does *not* click by moving the mouse. For each node it focuses, it **re-binds A to a real
  click on that node**: `Cursor:SetClickButtonsForNode` L624-641. Clickable nodes get `Input:SetButton(button, self, node, true, "LeftButton")`
  (a secure click on the node); dropdowns get `GetMenuClick` L366-376 (`node:SetMenuOpen`); nodes with only mouse-down
  scripts get `GetEmuClick` L337-361 (runs their `OnMouseDown`/`OnMouseUp`).
- **B (cancel):** `SetCancelButtonForNode` L674-697 finds the node's close button (`node.CloseButton` or `<name>CloseButton`,
  searching parents, `GetCloseButton`/`FindCloseButton` L659-672) and binds B to click it. If the node has its own cancel
  handler (`Hooks:GetCancelClickHandler`, Hooks.lua L93) that is used instead.
- **Questions:** `Controller/Mods.lua` L8-48. When a `StaticPopup` is shown the cursor jumps to its first button
  (`GetButton1`) and remembers the node it left, returning to it when the last popup hides.
- **Y ("special") on a bag item or spell:** `Hooks.lua`. `OnTooltipSetItem` (L257, registered via
  `TooltipDataProcessor.AddTooltipPostCall` L359-364) works out which item the cursor is on and `SetPendingItemMenu`
  L153-160 adds a tooltip line **"Options" with the button's picture**. On the special button, `ProcessInterfaceCursorEvent`
  L19-60 opens `ItemMenu` / `SpellMenu`.
- **ConsolePort's item menu** (`ConsolePort_Menu/View/Popup/ItemMenu.lua`, `SetCommands` L72-130): Equip (with "Replace
  <current item>" per slot), Place on action bar, Add to ring, Sell, Trade, Split stack (n/m), Disenchant, Socket,
  Pick up, Inspect, Delete. A useful checklist next to UbermocUI's.
- **Combat:** `Cursor.lua` L28-38 hides the cursor and releases everything on `PLAYER_REGEN_DISABLED`, and waits a delay
  after combat before coming back (`UIleaveCombatDelay`, doubled when dead, L40-60).
- **Defaults:** `Database.lua` L90-105: left click = A (`PAD1`), right click = X (`PAD3`), special = Y (`PAD4`), cancel = B (`PAD2`).
- **Known safe-click detail:** `Scripts.lua` L1-9: replacing some Blizzard scripts because "original functions become
  taint-bearing when called insecurely".

## 3. What the game itself says (Blizzard Forever UI, build 1.60.1.70938)

All paths under `Interface/AddOns/`.

- **`SetCursorPosition`'s units are documented.** `Blizzard_APIDocumentationGenerated/InputDocumentation.lua` ~L268-284:
  arguments are `uiUnit`, and "Insecure code can only call this once in response to gamepad input hardware events"
  (`RequiresLimitedInput = true`). `GetCursorPosition` (L30-38) returns plain `number`. That mismatch is why UbermocUI
  calibrates. (An earlier note in this repo said the units were undocumented; they are named, only their scale
  relative to `GetCursorPosition` is not spelled out.)
- **`SimulateMouseClick`** (same file, L285-297): `RequiresLimitedInput`, "Effectively the same as SimulateMouseDown plus
  SimulateMouseUp and consumes limited input for both." So **one click per button event**, and both halves are used.
- **Blizzard's own question-window buttons in its gamepad mode** (`Blizzard_StaticPopup/StaticPopupGamepad.lua` L19-37,
  L274-295): bottom face button = button 1 (accept), right = button 2 (decline), left = button 3, top = button 4; a "hold"
  variant for dangerous ones (2 seconds). This is the game's own accept/decline convention, and matches what Ubermoc UI
  does with A/B. It only runs in the game's controller interface, which you play with **off**.
- **The game's own system for taking buttons** (`Blizzard_GamepadSharedUtility/InputBindingStack/InputFunctionBinding.lua` L49):
  `SetOverrideBindingClick(UIParent, true, key, buttonForKey.name, mouseButton)`. Same technique as UbermocUI and
  ConsolePort, in Blizzard's own code.
- **`StaticPopup_EscapePressed`** exists (`Blizzard_StaticPopup/StaticPopup.lua` L846) and is registered as the Dialog
  priority of the game menu's Escape handler (`Blizzard_StaticPopup_Game/GameDialog.lua` L3).

## 4. What is shared, so what we already know works

1. Taking the buttons only while our window is open, with `SetOverrideBindingClick`, released at combat start. **We do this
   already** (`Nav.lua`, proven in the game by your earlier photos for the D-pad highlight, A, B and the bumpers).
2. Clicks that touch protected things (using, selling, equipping) must come from a **secure button**. Both addons say it.
3. Questions: A = accept = button 1, B = decline = button 2 (UbermocUI and Blizzard agree).
4. Bumpers = tabs, wrapping round (UbermocUI `Tabs.Target`).
5. B closes the top layer using the closing steps only, not the full Escape (UbermocUI `P.Back`).
6. Y = a small menu on bag items and spells only. UbermocUI and ConsolePort both do this; ConsolePort tells you with an
   "Options" line on the tooltip.

## 5. Where they differ (the decision)

| | UbermocUI | ConsolePort |
| --- | --- | --- |
| Pointer | Moves the game's **real cursor** with `SetCursorPosition` | Draws **its own highlight**; the mouse stays put |
| Click | `SimulateMouseClick` on whatever is under the cursor | Re-binds A to a **secure click on the highlighted node** |
| Next node | Distance along + 2 x distance across | Distance weighted by **angle** (V3), plus scroll-aware clipping |
| Cost | Needs the unit calibration; one move and one click per event | Needs a full node scan and per-node binding changes |

This repo's own earlier attempt at moving the pointer misbehaved (HANDOFF section 4), and Nav.lua already uses the
highlight-and-`Click()` approach, so the ConsolePort style is the closer fit and the one that handles protected actions
cleanly. **Not decided yet; this is the first question below.**

## 6. What is NOT known yet (needs checking in the game, not assumed)

- Whether the frames the game uses for bags, character, spellbook and the map in **Forever** have the same shape as
  retail (tabs via `frame.tabs` / `numTabs`, `ContainerFrameCombinedBags`, `GetUIPanel`). The Blizzard source is read; the
  behaviour is **not tried**.
- Whether `SetOverrideBindingClick` onto a Blizzard button runs the click without tainting it on Forever. ConsolePort
  and UbermocUI both rely on it; **not tried here**.
- Whether `GamePadCursorLeftClick` / `RightClick` CVars exist in Forever (UbermocUI sets them; HANDOFF section 4 says they do).
- Which popups are "accept or decline" and which are "type something" (DELETE) in Forever's list of `StaticPopupDialogs`.

## 7. Added 2026-11-15: scrolling, tabs, select and close (second pass)

Same sources and commits as above. Read, not tried in the game.

### Scrolling

- **ConsolePort follows the highlight.** `Controller/Scroll.lua` `Scroll:To` L17-39: when the highlight moves to a node
  inside a scroll area, the area is scrolled so the node is centred. Two cases: a classic `ScrollFrame` (sets the
  vertical scroll with a short eased animation, `Interpolate` L83-95; hybrid scroll frames are skipped, L53-57) and the
  newer `ScrollBox` list (`ScrollToElementDataIndex(index)`, found by climbing from the node to the row that is a direct
  child of the box and calling its `GetElementDataIndex`, L63-79). Called from `Cursor:Select` (`View/Cursor.lua` L587).
- **ConsolePort also scrolls on a button.** `Cursor:SetScrollButtonsForNode` (`View/Cursor.lua` L601-620): when the
  highlight is inside something that scrolls, **modifier + D-pad up/down** is bound to two hidden proxy buttons
  (`Scroll.lua` L110-139) that call the area's own `OnMouseWheel` with a repeat while held. "A scroll controller" is any
  frame whose `OnMouseWheel` is the game's `ScrollControllerMixin.OnMouseWheel` (L158-160).
- **The game's own scroll call**: `ScrollControllerMixin:OnMouseWheel(value)`
  (`Blizzard_SharedXML/Shared/Scroll/ScrollController.lua` L93-100) scrolls one wheel step; `ScrollIncrease` / `ScrollDecrease`
  (L113-125) are the calls it makes. So a plain call to the area's `OnMouseWheel` is the supported way to scroll one step
  with no mouse.
- **UbermocUI** scrolls with the triggers using `SimulateMouseWheel` (`PadCursor.lua` L336), which needs the game's cursor
  over the list.

### Tabs

- **ConsolePort has no tab buttons.** A search of `ConsolePort_Cursor` finds no tab handling: tabs are just nodes the
  highlight lands on with the D-pad, and A clicks them.
- **UbermocUI uses the bumpers** (section 1): find the tab list on the open window, step with wrap, click on release.
- **What the game gives us to find tabs** (Blizzard Forever UI `bebcb6b`): the newer `TabSystemMixin`
  (`Blizzard_SharedXML/Shared/TabSystem/TabSystemTemplates.lua` L310 `SetTab(tabID, isUserAction)`, L350 `GetTabButton(tabID)`),
  and the older `PanelTemplates_SetTab(frame, id)` (`Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua` L441) with
  `PanelTemplates_GetSelectedTab` L446. Both kinds exist, so both have to be looked for.

### Select and close

- **Select**: ConsolePort re-binds A to a real secure click on the highlighted node (section 2). We already do the same
  kind of thing with `button:Click()` for our own window; for the game's protected buttons the click has to come from a
  secure button whose `clickbutton` attribute is set to the highlighted button (UbermocUI does exactly this for
  accept/decline, section 1), and that attribute cannot change in combat.
- **Close**: ConsolePort binds B to click the window's own close button (L674-697); UbermocUI `P.Back` calls the closing
  steps in order. The close button way is the more exact one, because it runs the window's own close code.

### What this adds up to (proposal, not built)

1. **Highlight**: our own drawn highlight, moved with the D-pad using the angle-weighted pick (written fresh).
2. **A**: secure click on the highlighted button; **B**: click the window's close button, else the closing steps.
3. **Scroll**: auto-scroll to keep the highlighted row in view (ScrollBox index, or ScrollFrame centring), plus triggers
   (or a held modifier plus D-pad) calling the area's `OnMouseWheel`.
4. **Tabs**: bumpers, found through `TabSystemMixin` first, then `PanelTemplates` (`numTabs` / `selectedTab`), with wrap.
5. **Combat**: everything off in combat, as now.

Still **not known** (needs the game): which of the two tab kinds each Forever window uses, and whether a secure click onto
a Blizzard button taints it.

## 8. Added 2026-11-15: using items on other items, profession actions, tooltips

Sources: the Blizzard Forever UI `bebcb6b` (paths under `Interface/AddOns/`), ConsolePort `5d526b2`, Ubermoc UI `09d87d3`, plus
the web. **Read** = opened and read; **not tried** = not run in the game.

- **How the game applies an item to another item.** Using such an item puts the game into item targeting
  (`SpellCanTargetItem()` / `SpellIsTargeting()`, used in `Blizzard_UIPanels_Game/Camelot/PaperDollFrame.lua` L1614 and L1861 and
  `Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua` L631, L1508, L1723); the next click on a worn item or bag item
  applies it. The same thing as a macro is two lines, "/use <item>" then "/use <inventory slot>", with slot 16 the main hand
  and 17 the off hand: confirmed by player macros in a [Blizzard forum thread](https://us.forums.blizzard.com/en/wow/t/sharpening-stone-macro/276382)
  and the [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Sharpening_Stone); not tried here. It runs from a secure macro button.
- **Which items are used on another item** is NOT given by any single game call that was found. The game has
  `Enum.ItemClass.ItemEnhancement` = 8 and, for consumables, `Itemenhancement` = 6 and `ItemenhancementTemporary` = 15
  (`Blizzard_APIDocumentationGenerated/ItemConstantsDocumentation.lua` L284, L313, L322). The rule used is: an item with a use
  spell that is of class 8, or a consumable that is not a potion, elixir, flask, scroll, food or bandage. How Forever
  classifies sharpening stones and poisons could **not** be confirmed (the one database page that might say, metaforge, refused
  the request), so `/ubf item` prints the class and subclass of the highlighted item to check it in the game.
- **Disenchant, Prospecting, Milling**: ConsolePort uses "/cast Disenchant" then "/use <bag> <slot>" (`ConsolePort_Menu/View/Popup/ItemMenu.lua`
  SetCommands) and only for green to epic weapons and armour (`Wrapper.lua` `CanPlayerDisenchantItem`). Ubermoc UI uses spell ids
  13262, 31252 and 51005 (`Extras.lua`). Prospecting needs five ore (trade goods subclass 7) and Milling five herbs (subclass 9):
  those two subclass numbers are from memory of the item data, not from the Forever files. Pick Lock was left out.
- **Tooltip beside the highlight**: the highlighted button's own `OnEnter` runs so each window shows its own tooltip, then
  `GameTooltip` is anchored to the right of the button, or the left when the right has no room (ConsolePort also draws its tooltip next to its
  node: `ConsolePort_Menu/View/Popup/ItemMenu.lua` SetTooltip uses `SetBagItem`). Not tried.

**Update, checked in the game:** `/ubf item` on Crippling Poison (3775) and Instant Poison (6947) printed class 0, subclass 8
("Other"), `INVTYPE_NON_EQUIP_IGNORE`, has a use: true. So poisons are not in the Item Enhancement groups here. The rule now
reads the item's tooltip (`C_TooltipInfo.GetItemByID`) and requires its "Use:" line to mention a weapon; sharpening stones and
oils are not yet checked in the game.

## Dialogue UI (Peterodox) on controllers, read 2026-11-16 (source: https://github.com/Peterodox/YUI-Dialogue, `Code/Dialogue/KeyboardControl.lua`, `UITemplates.lua`)
All Rights Reserved: ideas only, nothing copied. It is a retail/classic addon; Forever support is not confirmed.
- Confirm = PAD1, cancel = PAD2, alt = PAD4 (Switch layout swaps them). PAD2 is remapped to Escape, which clicks the exit/decline button.
- Quest accept is registered as the "Confirm" action and shown with a hotkey glyph; decline and exit gossip use the Escape hotkey. So with one
  quest, A accepts and B declines with no highlight to move.
- With several options the first A press focuses one (a setting, `GamePadClickFirstObject`, decides whether it also clicks). D-pad up/left =
  previous, down/right = next, held D-pad repeats every 0.125 s; at the ends it scrolls the text by 192.
- Glyphs are the addon's own PNGs (not Blizzard's); we keep using the game's own button strings.
Result in 1.3.35: a quest with one action has no highlight (`G.direct` in `GameNav.lua`); lists start on the first choice as before.

## Opening a single quest by itself (1.3.36), source: Blizzard_APIDocumentationGenerated/GossipInfoDocumentation.lua, Blizzard_UIPanels_Game/Shared/GossipFrameShared.lua
`C_GossipInfo.SelectAvailableQuest(questID)` and `SelectActiveQuest(questID)` take the quest ID (the argument is documented as `optionID`, the
game's own gossip buttons pass `self:GetID()` which is set to `questInfo.questID`). They are not marked restricted. The lists come from
`C_GossipInfo.GetAvailableQuests()`, `GetActiveQuests()` (fields `questID`, `title`, `isComplete`) and `GetOptions()`. Rule used: no options and
exactly one quest, available or an active complete one. Not yet tested in the game: whether calling it from `GOSSIP_SHOW` after 0.05 s works
without a user action, and whether declining returns to the list (guarded by a 60 s memory per NPC and quest).

## Dialogue UI, read from the installed copy (version 1.0.7 c, loads on camelot = Forever), 2026-11-16
Replaces the guesses from the GitHub pages above. Files: `Code/Dialogue/DialogueUI.lua`, `Code/Skimmer/Skimmer_Base.lua`, `Initialization.lua`.
- **Single quest opens by itself** (`HandleAutoSelect`, DialogueUI.lua ~1179): no options, no active quests and exactly one available quest ->
  `C_GossipInfo.SelectAvailableQuest(questID)`. This is the call ours uses (1.3.36); it works from addon code on `GOSSIP_SHOW`. It is a setting there
  (`AutoSelectGossip` / `AutoCompleteQuest`), and `QUEST_GREETING` (`HandleQuestGreeting`) calls `SelectActiveQuest(i)` for a quest ready to turn in.
- **No highlight at the start** (`FocusObjectByDelta`, `ClickFocusedObject`, ~3287-3365): on a fresh interaction nothing is focused. The first A
  press focuses an option without clicking it; the next one clicks. `GamePadClickFirstObject` (default false, `Initialization.lua` line 55) makes
  the first press click. So it does not pre-highlight the first choice; ours (highlight on the first choice of a list) is one press faster.
- D-pad up/down moves the focus by index and scrolls the text by three buttons when the focus nears an edge (`ScrollBy`).

## Equipment flyout from a gear slot (1.3.48), source: `Blizzard_FrameXML/EquipmentFlyout.lua`, `Camelot/EquipmentFlyout.lua`, `Blizzard_UIPanels_Game/Camelot/PaperDollFrame.lua`
- The flyout is `EquipmentFlyoutFrame`; `EquipmentFlyout_Show(slotButton)` fills it from `slotButton:GetParent().flyoutSettings.getItemsFunc(slotID, table)`.
  It stays open only while the slot's `popoutButton` is locked (`flyoutLocked`), otherwise `EquipmentFlyout_OnUpdate` hides it unless the SHOWITEMFLYOUT
  modifier is held.
- The game's own controller code (`PaperDollFrameMixin:OpenEquipmentFlyoutForFocusedButton`, ~line 1604) opens it by calling `slot.popoutButton:Click()`, only
  when `getItemsFunc` returns something and not in repair mode or while a spell targets an item. Ours does the same (`G.flyoutOpener`), by setting A's click
  target to the popout button.
- Flyout item buttons run `EquipmentFlyoutButton_OnClick` (their `onClickFunc` equips) and the flyout hides itself when locked. B closes it with
  `EquipmentFlyout_Hide()`; its `OnHide` unlocks the popout button. Not yet tested in the game: that our highlight scan finds the flyout's buttons and that
  A on one equips the item.

## Interact on a target you cannot interact with (1.3.58)
`INTERACTTARGET` runs `C_PlayerInteractionManager.InteractUnit("anyinteract")` (`Bindings_Camelot.xml`), which does nothing on an enemy. The game's own gamepad
action bar decides "can interact" with `UnitIsInteractable("target")` and "can loot" with `UnitHasLootInteraction("target")` (`Blizzard_GamepadActionBars/MainActionBarFrame.lua`).
A secure button with `type = "togglemenu"`, `unit = "target"` makes the game open the unit menu itself (`SECURE_ACTIONS.togglemenu`, `SecureTemplates.lua`), so entries like
Set Focus are not blocked; Ubermoc UI does this for players and enemies (`Extras.lua`, `buildTargetMenuKey`). Bindings cannot change in combat, so enemies use a
`SecureHandlerStateTemplate` driver `[@target,harm,nodead]` whose snippet calls `SetBindingClick` (`RestrictedFrames.lua`, `HANDLE:SetBindingClick`); other targets are switched from Lua out of combat.
The highlight on the top entry comes from GameNav treating a newly opened menu as a fresh window. Not yet tested in the game.

### 1.3.58 did not work, 1.3.59 (from the user's report and the game's saved files)
- The game's own order for the interact button (`Blizzard_GamepadActionBars/MainActionBarFrame.lua`, `interactActions`): soft interact target in range with loot, then soft interact
  target in range, then a lootable target, then an interactable target, then an attackable target (attack), then an unattackable target (error). So a corpse to skin next to you
  comes before the target. 1.3.58 took the key for any living enemy and broke that; the menu now takes the places of the last two.
- Both addons were found in the game's AddOns folder, which led to a wrong guess that they ran together. The user does not run both; nothing in this addon depends on Ubermoc UI. Why the menu
  did not open for an enemy in 1.3.58 is not known: `/ubf targetmenu` (clicks counted, menu open or not) is there to find out. Mechanics checked in the source: `togglemenu` ends in
  `UnitPopup_OpenMenu("TARGET", {ownerFrame = the button, unit = "target"})`; the TARGET menu starts with a gamepad-only 'Interact' entry that is disabled out of interact range.
- `UnitIsInInteractRange("softinteract")`, `UnitIsGameObject("softinteract")` are the game's own tests for the soft target (same file, `ResolveNonBindableInteract`).

### 1.3.61: the report from the game
`/ubf targetmenu` on an enemy: keys found, switched to the menu yes, soft interact no, interact key reached the hidden button 37 and 46 times, but no menu. So the key and the switch worked and the
secure `togglemenu` action did not give a visible menu. Likely reasons found in the source: the hidden button had no size or anchor, and `MenuManagerMixin:OpenMenuInternal` closes a menu whose owner
is not visible (`Menu.lua`, the `proxy` OnUpdate); the game's own target frame opens its menu with `TargetFrame_OpenMenu` and then anchors it `LEFT` of itself (`TargetFrame.lua`). 1.3.61 clicks the target frame itself
(`SetBindingClick(key, "TargetFrame", "RightButton")`). `GetBindingKey("INTERACTTARGET")` returns five keys (CTRL-F6, F6, SHIFT-F6, CTRL-SHIFT-F6, PADPADDLE2); 1.3.60 kept four.

### 1.3.62: submenus of the game's menus
Photo from the game: the target's menu opens next to the target frame, with "Target Marker Icon" (an arrow on it) highlighted, and A on it did nothing. Menu entries are buttons whose `OnClick` runs `description:Pick`
(`MenuTemplates.lua`), but a submenu opens in `CheckForSubmenu` from `OnMouseDown` (`Menu.lua`, `frame:SetScript("OnMouseDown", menu.onElementMouseDown)`) or after hovering, so a forwarded click never opens it
(GameNav also returned early for any button that has an `OnClick`). The menu manager proxy only exposes `GetOpenMenu` (the first menu) and `IsAnyMenuOpen`, so the submenu frame is found by being anchored to the
entry (`GenerateSubmenuInternal` anchors it `TOPLEFT` of the entry's `TOPRIGHT` or the mirrored corner). Choosing a marker runs `UnitPopupRaidTargetBaseMixin:OnClick` -> `SetRaidTargetIcon(unit, index)`;
`SetRaidTarget` is `HasRestrictions` in `RaidMarkersDocumentation.lua`, so if the marker is not set after the submenu works, that call is the next suspect.

### 1.3.63: the marker was refused (BugGrabber report)
`ADDON_ACTION_FORBIDDEN ... UbermocForever tried to call the protected function SetRaidTarget()`, called from `TargetFrame.lua SetRaidTargetIcon` <- `UnitPopupRaidTargetBaseMixin:OnClick` <- `Menu.lua Pick` <- a secure click. The click itself was
secure; the taint came from the submenu being built inside our PostClick hook (1.3.62 ran the entry's OnMouseDown directly). `securecallfunction(fn, ...)` runs the Blizzard function with its own (secure) taint instead of the caller's, as `Menu.lua` does everywhere.
The older drop-down path in the same hook (map filter) still calls the mouse scripts directly; it was confirmed working and is left alone.

### 1.3.64: the marker was still refused after 1.3.63
Same stack in the second report (`Pick` -> `securecallfunction` -> `UnitPopupRaidTargetBaseMixin:OnClick` -> `SetRaidTarget`), so the submenu opening was not the source. `GameNav.tooltipShow` runs the highlighted button's own `OnEnter`
(the same kind of step that already had to be skipped on the action bars, see the comment at `onActionBar`). A menu entry's `OnEnter` is `menu.onElementEnter` (`Menu.lua`, `frame:SetScript("OnEnter", menu.onElementEnter)`)
= `EnterFrame`, the menu's hover logic, which also opens submenus after a delay; run from our code it leaves that state tainted, and `securecallfunction` runs a tainted responder tainted. Menu entries are now skipped
(`f.GetElementDescription`). A moved highlight no longer "hovers" them, so a submenu only opens on A (1.3.62).

### 1.3.65: what the taint log said (`/console taintLog 2`, then log out; the file is `Logs/taint.log`)
The log named UbermocForever once, with no "while reading global" line: `SecureTemplates.lua:561 handler()` then `An action was blocked because of taint from UbermocForever - SetRaidTarget()`. Line 561 is
`SECURE_ACTIONS.click` evaluating `delegate` = the `clickbutton` attribute, a frame that our code stored with `SetAttribute`; reading it taints the thread, and `Button:Click()` -> `Pick` -> `SetRaidTarget` then runs tainted.
(The earlier guesses were wrong: the OnEnter tooltip step and opening the submenu through securecallfunction were harmless to this; 1.3.64 still stands because OnEnter on menu entries was a real risk.)
Clean way, from `Blizzard_RestrictedAddOnEnvironment`: `SecureHandlerSetFrameRef(button, "entry", frame)` (a protected button with `SecureHandlerBaseTemplate`, out of combat), and a wrapped OnClick pre-snippet
(`SecureHandlerWrapScript(button, "OnClick", button, snippet)`) doing `self:SetAttribute("clickbutton", self:GetFrameRef("entry"))`. Handles of unprotected frames are valid in the snippet out of combat
(`RestrictedFrames.lua`, `GetPossiblyForbiddenHandleFrame`), and `HANDLE:SetAttribute` accepts a frame handle. Used only for the game's menu entries; every other A press keeps the old attribute path.

### 1.3.66: the frame-reference hand-over of 1.3.65 failed
BugGrabber: `SecureTemplates.lua:561: attempt to call a nil value` on every A press on a menu entry (9 times). Line 561 calls `delegate:HasAccessConstraints()`; the restricted snippet had stored a frame HANDLE
(userdata from `GetFrameRef`) in `clickbutton`, and a handle has none of a frame's methods, so `SECURE_ACTIONS.click` cannot use it. A restricted snippet can therefore not hand a plain frame to the click handler.
1.3.66 goes back to a plain frame in `clickbutton` but writes it inside `securecallfunction(c.SetAttribute, c, "clickbutton", frame)`, on the idea that the stored value's taint is the writer's execution taint. This is a
hypothesis from the taint log, not yet confirmed: if the marker is still refused, read `Logs/taint.log` again (see LUA-WOW-GUIDE section 3). Other untried ideas: the game's own gamepad menu handling (`MenuProxyMixin:FocusGamepad`,
needs the game's gamepad UI setting, which the user does not have on: the TARGET menu's gamepad-only "Interact" entry was not shown), or a dedicated secure button per marker (`/tm n` macro) outside the menu.

### 1.3.67: the marker, third report with the same refusal
1.3.66 (attribute written inside `securecallfunction`) did not change it: same stack, `SetRaidTarget` blocked from `Pick`. Instead of passing the menu entry through our click, the game's own secure action is used:
`SECURE_ACTIONS.raidtarget` (`SecureTemplates.lua`): `type="raidtarget"`, `marker=n`, `action="set"|"clear"|"toggle"`, unit from the `unit` attribute. `GameNav.markerOf(f)` maps an entry of the submenu to a marker by its
text (`RAID_TARGET_1..8`, `RAID_TARGET_NONE`, the same strings `UnitPopupRaidTargetBaseMixin:GetText` uses), `setTargets` points A at `UbermocForeverMarkBtn`, and the clicker's PostClick closes the menus.
Still unexplained: why a frame handed to `SECURE_ACTIONS.click` taints (HasAccessConstraints on this client returns a secret for objects the addon has touched, `ObjectSecurity` aspect in the API docs, may be the reason).
Other menu entries that end in a protected call (Set Focus: `FocusUnit`) may be refused the same way; if one is reported, give it the same treatment with its own secure action.

### Known warning after 1.3.67 (not fixed): re-opening the marker submenu when the unit already has a marker
Two `LUA_WARNING`s (5x each), both from `GameNav.lua` PostClick -> `OnMouseDown` -> `CheckForSubmenu` -> `GenerateSubmenu`: `UnitPopupSharedButtonMixins.lua:2585 attempt to compare a secret number value (execution tainted by 'UbermocForever')`
(`IsChecked`: `GetRaidTargetIndex(unit)` is a secret number for tainted code, only when a marker exists) and `:27 attempt to index field 'fontString' (a nil value)` (an entry's initializer aborted after the first).
Cause: the submenu is built from our hook, so the build runs tainted; `securecallfunction` around `OnMouseDown` does not change that. Effect: marker entries may lack their check mark / part of their look; setting a marker still works (user-confirmed).
A real fix needs the submenu opened by a secure path (the game's own hover timer or a real mouse event), or our own context menu for the markers. Not done.


### The fontString warning is not about the marker (user report on 1.3.67)
The user gets `UnitPopupSharedButtonMixins.lua:27 attempt to index field 'fontString' (a nil value)` (stack: our PostClick, `GameNav.lua` `securecallfunction(down, ...)` -> `CheckForSubmenu` -> `GenerateSubmenu`) when the target is an
enemy PLAYER, with no marker involved. The game's own Forever menu for an enemy player (`Blizzard_UnitPopup/Camelot/UnitPopupMenus.lua`, `UnitPopupMenuEnemyPlayer:GetEntries`) is: Set Focus, Interact title, Duel, Other title, Edit Mode,
Report In World, Copy Character Name, with no Target Marker entry, so some entry there has child elements (`CanOpenSubmenu` = `HasElements` and not deactivated, `Menu.lua`) and our A opens its submenu from tainted code.
1.3.68 records which entry (`/ubf targetmenu`). Whether `ConfigureButton` fails because the build is tainted or because those entries have no `fontString` in a submenu is not known.

## The marker submenu built with the game's own menu code (1.3.71)

Source: Blizzard's Forever UI (`Gethe/wow-ui-source`, branch `forever`, `bebcb6b`, build 1.60.1.70938), paths under `Interface/AddOns/`, re-read 2026-11-18 (every line below verified in the copy on disk). This is the way to stop the warnings of 1.3.63-1.3.69: our own context menu, built with the game's menu code, so the game's marker submenu is never built from our hook.

- **Building a menu the way an addon is allowed to**: `MenuUtil.CreateContextMenu(ownerRegion, generator, ...)` (`Blizzard_Menu/MenuUtil.lua` L151-167) = `SecureGetMenuMixin` + `CreateRootMenuDescription` + `Menu.PopulateDescription` (`Menu.lua` L2762, which calls `securecallfunction(menuGenerator, ownerRegion, description, ...)`, so the generator gets `(owner, description)`) + `Menu.GetManager():OpenContextMenu`, and it **returns the menu proxy**.
- **The proxy is a menu frame**: `Menu.lua` L74-78 — "A menu object's proxy is a menu frame so that external code can continue to pass the frame to required APIs like SetPoint()". So we may `ClearAllPoints`/`SetPoint` on it, as the target frame itself does (`Blizzard_UnitFrame/Mainline/TargetFrame.lua` L675-676, `TargetFrame_OpenMenu`: `menu:ClearAllPoints(); menu:SetPoint("LEFT", self, "RIGHT")`).
- **Why the owner region cannot be the game's entry we were called from**: `MenuManagerMixin:OpenMenuInternal` closes every other menu first (`Menu.lua` L2596-2597), so our open hides the entry; and the proxy's OnUpdate (`Menu.lua` L2547-2553) closes a menu whose owner region is not visible. `params.ignoreOwner` exists inside the manager (L2547) but is not on the proxy API, so we cannot set it. The owner we use is `_G.TargetFrame` (the game's own anchor), and `open` returns false when it is hidden.
- `OpenContextMenu` anchors the menu at the cursor unless the gamepad UI is on (`Menu.lua` L2623-2645); we re-anchor it to the right of the target frame. With the gamepad UI on, a Blizzard menu opened from addon code taints the controller focus manager (`forever-api.md` L167, `Blizzard_GamepadSharedUtility/FrameControlsManager.lua` L248-264); the user plays with that setting off.
- **Elements**: `MenuTemplates.CreateButton(text, callback, data)` (`MenuTemplates.lua` L305-317, through `CreateButtonDescription` L199-204) makes a **Button** element, which GameNav's node scan accepts (`isButton`). `CreateTitle(text)` (L294-303) is a plain Frame element (`SmartNavigation_MarkFrameIgnored`), so the title is not a node and the highlight lands on the first button. A Button's initializer sets `frame.fontString` (L307); a nil callback is allowed (`SetResponder` just stores it, `Menu.lua` L858-863, and `Pick` only calls a responder when set — "If a responder callback is not set, then the menu will not change", L916), so a mouse click on one of our entries does nothing; the marker still goes through `UbermocForeverMarkBtn`. An initializer's returned `w, h` sets the element size (`Menu.lua` L1031-1037).
- **The game's marker entry** (`Blizzard_UnitPopupShared/UnitPopupSharedButtonMixins.lua`): `UnitPopupRaidTargetButtonMixin:GetText` = `RAID_TARGET_ICON` (L2562-2564), `GetEntries` order 8, 7, ... 1, None (L2568-2576). `UnitPopupRaidTargetBaseMixin` (L2582-2628): `IsChecked` compares `GetRaidTargetIndex` — that is the secret read that raised the warning (L2585), so we do not show a check mark; `OnClick` calls `SetRaidTargetIcon`. Its initializer uses `button:AttachTexture()` (`Compositor.lua` L384), `SetSize(16, 16)`, `SetPoint("RIGHT")`, `SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")` with `SetSpriteSheetCell(index, RAID_TARGET_TEXTURE_ROWS, RAID_TARGET_TEXTURE_COLUMNS)` (rows/columns set to 4 in `TargetFrame.lua` L691-692; `SetTexture("")` for None), `fontString:SetPoint("RIGHT", tex, "LEFT")`, and returns `width + 60, 20` for the right-justified icon.
- GameNav side: entries of our menu are recognised by `G.markerOf` (text through `UF.MarkerMenu.markerNumber`), A points at the existing secure `raidtarget` button, PostClick closes the menus, B closes through the manager proxy (`G.fallbackClose` → `closeMenus`); our menu counts as an open menu in `openMenus()`, so the highlight treats it like the old submenu. **Not tried in the game.**

## Name-only nameplates (1.3.117)

Source: Blizzard's Forever UI as copied on disk at `~/Downloads/WoW Forever Tools and Research/blizzard-ui-source-forever/Interface/AddOns`, plus the API documentation in the same folder. Re-read 2026-11-18 for this feature.

**Where the pieces are** (`Blizzard_NamePlates/Blizzard_NamePlates.xml`): the plate's unit frame is `BaseNamePlateUnitFrameTemplate` with `parentKey="UnitFrame"` (L93), so the pieces live on `plate.UnitFrame`, not on the plate. On it: `HealthBarsContainer` (L103), `CastBarsContainer` (L173), `WidgetContainer` (L180), `RaidTargetFrame` (L186), `ClassificationFrame` (L196), `AurasFrame` (L217), `PlayerLevelDiffFrame` (L259), `LevelFrame` (L273), `name` (L294), `selectionHighlight` (L299), `aggroHighlight` (L307).

- `selectionHighlight` has `alpha=".25"` and `ignoreParentAlpha="true"` (L299) — the only `ignoreParentAlpha` in the file. It cannot be reached through the parent's alpha, it needs its own call, and `.25` is what must be given back, not 1.
- `aggroHighlight` (L307) has no `drawLayer`, so the game does not draw it; the comment says nameplates "expect this texture to exist so CompactUnitFrame can drive the logic". Its three child textures (`aggroHighlightBase` L310, `Additive` L316, `Mask` L322, `parentArray="aggroHighlightTextures"`) are anchored to `HealthBarsContainer` and carry `AnimationGroup` `Alpha` tracks with `setToFinalAlpha="true"` (L344-358). Those are driven by `SetShown`, which we are not allowed to call, so an aggro flare can still appear on a plate whose bar is invisible. Not worked around.
- `HealthBarsContainer`'s children (`healthBar` L111, `targetHealthBar` L118, `absorbBar` L125, `healAbsorbedBar` L132, `previousTargetBar` L139, `valueText` L146, `castBar` L152) have no `ignoreParentAlpha`, so the container's alpha covers them.

**Nothing puts those alphas back.** `grep SetAlpha` over `Blizzard_NamePlates/` gives no hit. The only `SetAlpha` calls in `Blizzard_UnitFrame/Shared/CompactUnitFrame.lua` are L1518 (`CompactUnitFrame_UpdateCenterStatusIcon`), L1884 (`DefaultCompactUnitFrameSetup`) and L2001 (`DefaultCompactMiniFrameSetup`), all on `frame` itself — a nameplate's unit frame is never passed to those (nameplates do not call `DefaultCompactUnitFrameSetup`/`DefaultCompactMiniFrameSetup`: no hit in `Blizzard_NamePlates/`). `aggroHighlight` is driven only by `SetShown` (L922) and `SetVertexColor` (L926). So an alpha we set stays until we change it, and no hook or OnUpdate is needed.

**The game's own name-only mode exists for friendly players only**: `NamePlateUnitFrameMixin:UpdateShowOnlyName` (`Blizzard_NamePlates/Blizzard_NamePlateUnitFrame.lua` L565) returns `self:IsFriend() and self:IsPlayer() and CVarRepository:GetCVarValueBool(SHOW_ONLY_NAME_FOR_FRIENDLY_PLAYER_UNITS_CVAR)`, called from `OnUnitSet` (L161), `UpdateIsPlayer` (L273) and `UpdateIsFriend` (L311), with `CVarCallbackRegistry:RegisterCallback(..., self.UpdateShowOnlyName, self)` at L138. It is the game's own code doing the hiding (bar, cast bar, auras, classification, raid target, and it clears the click area), so for friendly players our part is only the CVar: `nameplateShowOnlyNameForFriendlyPlayerUnits` (`Blizzard_NamePlateConstants.lua` L20, same in `Camelot/Blizzard_NamePlateConstants.lua` L20), the checkbox in `Blizzard_SettingsDefinitions_Frame/Nameplates.lua` L498. There is no equivalent for enemies or friendly NPCs, so those are done with `SetAlpha`.

**What is allowed on a plate piece**: `SetAlpha` (`SimpleFrameAPIDocumentation.lua` L1134) is not restricted (`SecretArguments = "AllowedWhenTainted"`); `GetAlpha` (L276) can answer a secret value (`SecretReturnsForAspect = Alpha`), and a frame can be forbidden (`IsForbidden`, `FrameScriptDocumentation.lua` L242). The game functions we call are `C_NamePlate.GetNamePlates` (`NamePlateDocumentation.lua` L37), `C_NamePlate.GetNamePlateForUnit` (L11, `includeForbidden` defaults to false — a forbidden plate is not returned), `UnitCanAttack` (`UnitDocumentation.lua` L763, unrestricted), `issecretvalue` (`FrameScriptDocumentation.lua` L287), `GetCVar`/`SetCVar` (`CVarDocumentation.lua` L131, no restrictions). Unit data is not read: `UnitHealth` is always secret (L1526), `UnitName` (L2489) and `UnitClass` (L911) are secret when identity is restricted.

**Events**: `NAME_PLATE_UNIT_ADDED` hands a unit token (`NamePlateManagerDocumentation.lua` L120; the game's own driver registers `NAME_PLATE_UNIT_ADDED`, `NAME_PLATE_UNIT_REMOVED` and `UNIT_FACTION` — `Blizzard_NamePlates.lua` L14, L55-57, and the unit frame registers `UNIT_FACTION` for itself at `Blizzard_NamePlateUnitFrame.lua` L143). The plates are pooled frames reused between units, so a plate that is already on screen must be styled both ways when its unit changes.

Not known: whether an addon's `SetCVar` makes the game re-apply `UpdateShowOnlyName` to the friendly plates already on screen (the game applies it at `OnUnitSet` and on an isPlayer/isFriend change). Untested in the game.

## Name as the health bar (1.3.118)

Only our own objects: nothing is written on a game frame, and the game's name is never written to. Verified this
session, with the file:line I read:

- `CreateFrame("Frame"/"StatusBar", nil, uf)` and `frame:CreateFontString(nil, "OVERLAY")` —
  `SimpleFrameAPIDocumentation.lua` L78. Our four frames and three FontStrings are children of the plate's unit
  frame, so the plate's own fading and visibility carry over to them.
- `SetClipsChildren(true)` (`SimpleFrameAPIDocumentation.lua` L1218) — a frame may clip its children. Our clip
  frame is one level above the name (`SetFrameLevel` L1281, `GetFrameLevel` L421), so the white copy of the name
  draws over the coloured letters: the part standing for the health left keeps its colour, the part for the missing
  health is white.
- StatusBar (`SimpleStatusBarAPIDocumentation.lua`): `SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")` L318
  (Blizzard's own texture), `GetStatusBarTexture()` L136, `SetMinMaxValues(0, 100)` L229, `SetValue(v)` L355.
  `SetValue` accepts a secret value, so `UnitHealthPercent` reaches it unchanged. `SetVertexColor(1, 1, 1, 0)`
  (`SimpleRegionAPIDocumentation.lua` L191) keeps the fill invisible; only its right edge is used, and the bar is
  anchored onto the name so the edge falls where the missing part begins.
- FontStrings (`SimpleFontStringAPIDocumentation.lua`): `SetText` L664 and `SetFormattedText` L539 both accept a
  secret value. `SetTextColor` (`SimpleFontAPIDocumentation.lua` L298) takes plain numbers only, so the percent is
  never health-tinted. The font comes from the game's name through `GetFont` (`SimpleFontAPIDocumentation.lua` L33)
  and its side through `GetJustifyH` (L104), both plain answers; the game's own code can set the name's justify to
  CENTER (`Blizzard_NamePlates/Blizzard_NamePlateUnitFrame.lua` L742, inside `UpdateAnchors` L678-760), so it is read
  rather than assumed. The game's name is the FontString `parentKey="name"` in `Blizzard_NamePlates.xml` L294.
- Secrets: `issecretvalue` (`FrameScriptDocumentation.lua` L287); `UnitName` (`UnitDocumentation.lua` L2489) and
  `UnitHealthPercent` (L1506) return secret values. `type()` on a genuine secret is not `"string"` or `"number"`, so
  a `type` gate would clear every plate in a restricted instance: the pcall result is the only gate, and the value
  goes straight to a call that accepts it. Only the colour route needs plain numbers, and there `issecretvalue` and
  `type` are the two allowed questions.
- `UnitHealthPercent(unit, false, CurveConstants.ScaleTo100)` — that curve is linear 0 to 100
  (`Blizzard_SharedXMLBase/CurveConstants.lua` L9-12), so the bar value and `%.0f%%` show the percent as the game
  shows it. `UnitHealth` and `UnitHealthMax` are never called.
- Unit reads, all inside pcall: `UnitReaction` L2983, `UnitIsPlayer` L2271, `UnitIsTapDenied` L2365, `UnitClass`
  L911 (className, classFilename — the token can be secret, and `RAID_CLASS_COLORS` is only reached for a plain
  string token). A tap-denied unit is grey (`0.55, 0.55, 0.55`), a player with an unreadable class token gets the
  reaction colour, an unknown reaction is white.
- Events on OUR frame: `RegisterUnitEvent(ev, unit)` L1064, `UnregisterAllEvents` L1588 — this plate's unit only,
  and the old unit's events are dropped before the new ones are registered, because the game's plates are pooled
  frames reused between units (`NamePlateManagerDocumentation.lua` L120 hands the unit token).
- Show and Hide on our objects (L1539, L687); the game's name keeps its own alpha and is hidden last, through
  phase 1's `UF.Nameplates.hide` (`SetAlpha` L1134, `GetAlpha` L276), so if anything of ours fails the plate still
  shows the game's name. Our objects never take the mouse, and nothing is read back from them (`GetText`,
  `GetStringWidth`, `GetWidth`, `GetHeight`, the edges): the layout is done with points, not measurements.

Untested in the game: whether the white copy lands on the same letters as the coloured name (the font can be scaled
per nameplate), whether `SetClipsChildren` behaves as expected on a plate's child frame, and whether a restricted
instance lets the addon create frames on a plate at all.

## Nameplate distance (1.3.120)

Sourced this session (claims C1-C4 in the harness):

- `C_CVar.SetCVar` only works on a cvar that is valid, public, not read only and not secure, takes `name` and
  `value` as `cstring` and answers `bool` (`blizzard-ui-source-forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/CVarDocumentation.lua`:131-148).
  So the value is kept as a string: we write `tostring`.
- Forever's two distance cvars (Ketho dump, saved `.harness/sources/...a8fbe6c5.txt:1089-1102`):
  `nameplateMaxDistance` default `45.000000` (units) and `nameplatePlayerMaxDistance` default `40.000000`
  (players). Forever's settings window has no row for them, so a cvar write is the only way.
- `GetCVarInfo` flags `nameplateMaxDistance` as a character cvar and not secure (ForeverPlusPlus
  `docs/forever-api.md`:207), so our code may write it; both are per character, as the settings are.
- The current target's plate already shows beyond the distance: `nameplateCheckDistanceForTarget` default `0`
  shows the target plate even very far away (Atraeau console-commands list, line 806). The distance only
  decides the other plates.
- Plates do not pop in hard: alpha and scale ramp with distance — `nameplateMinAlpha` `0.600000` reached at
  `nameplateMinAlphaDistance` `10.000000` before the max distance, `nameplateMinScale` `0.800000` at
  `nameplateMinScaleDistance` `10.000000` (`a8fbe6c5.txt`:1092-1095). Raising the distance extends the ramp,
  so far plates stay small and thin until about 10 yards inside the limit.
- Result of the user's test in the game (1.3.123 and 1.3.124, 2026-11-18): 30 shortened the range, and above it only
  45 did anything; 60, 80 and 100 (and the steps of 5 between) gave no further reach. So the game, or the server, does
  not draw plates farther than the default 45. The distance steps were removed in 1.3.125: one button, On writes 45
  to both cvars (which only raises players from 40 to 45).

## The triggers, the player's own bind, and why a trigger key can go dead (2026-11-19, 1.3.139)

- A key the mod claims never reaches the player's action bar bind: the game binds a controller key with
  `SetOverrideBinding(UIParent, true, key, action)` and marks that action binding inactive as soon as another binding
  is bound over the same key (`OnOverbound` sets `isActive` false) —
  `blizzard-ui-source-forever/Interface/AddOns/Blizzard_GamepadSharedUtility/InputBindingStack/InputActionBinding.lua`:21-32
  (claim C1). So while our Nav stack holds `PADRTRIGGER`, the bind the player put on the right trigger cannot fire.
- The game treats the HUD (the player's own binds) as usable only when nothing else is on the binding stack, unless the
  set is `treatBindsAsCore` or the game was told `assumeCoreBindingsUsable` —
  `.../InputBindingStack/InputBindingManager.lua`:52-62 (claim C2). Our claim is exactly such a non-core set.
- The right trigger is also the game's cursor left click by default (`GamePadCursorLeftClick` = `PADRTRIGGER`), and that
  only applies while the game is controlling the mouse cursor —
  `Atraeau-WoW-Addons/docs/console-commands.md`:560 (claim C3). Escape is what returns controller input to world-style
  interaction: `TryHandleWorldEsc` calls `SetGamePadCursorControl(false)` when `CanAutoSetGamePadCursorControl(false)`
  allows it — `.../Blizzard_Game/Shared/Game.lua`:40-45 (claim C4). This is the second way the user's report can be
  explained with no panel open: the game is still in cursor mode, and the first Escape closes something (or answers the
  menu), the second puts the input back — so the trigger works only after two presses. Our `Nav.lua` `manageClicks`
  only sets the click cvars to `NONE` while one of our windows wants the buttons, so a window we see and the player
  does not can keep the cvar switched off.
- A scroll list in the game is a frame answering `IsObjectType("ScrollFrame")` with `GetVerticalScrollRange` —
  `.../Blizzard_GamepadSmartNavigation/SmartNavigation.lua`:1100-1102 (claim C5), the shape the new test stub stands for.
- What changed in 1.3.139 (`Ubermoc-Forever/GameNav.lua`): `triggersUsable()` is `pickGroup(true) ~= nil or scrollerOf(focus) ~= nil`,
  and `entryMaps()` adds `PADLTRIGGER`/`PADRTRIGGER` to the map only when it is true; `G.syncTriggers()` re-checks at
  the end of `setFocus` and in the two `startFocus` branches, rebuilding the entry's map only when the claim changes.
  The legend already showed `Prev page`/`Next page` or `Scroll up`/`Scroll down` only in those same cases, so the legend
  and the claim now agree: when the legend shows nothing for a trigger, the trigger is the player's own bind.
- Not checked here, and it decides which of the two mechanisms the user saw: (1) whether `/ubf tabs` at that moment
  reports a window (then our stack held the key), (2) what the legend showed for the right trigger, (3) whether the
  action bars were hidden (the game's gamepad UI, `MainActionBar.lua`:103 hides the end caps while
  `InputUtil.IsGamepadUIEnabled()` is true), and (4) whether the mod's options show the right trigger as the Ctrl
  modifier for his controller — on the standard (non-Steam) layout `Binds.lua:119` makes both triggers modifiers, which
  can carry no bind at all; on the Steam layout the right trigger is action button 10 (`STEAM_SLOTS` index 10).

## X (the mod's right click) on a bag item — 1.3.140, sources read 2026-11-19

- The secure `click` action only clicks a stored `clickbutton` when that frame has no access constraints and no
  forbidden scripted-input aspect; a frame our code put there is refused, so the game's own protected right click never
  runs through it — `Blizzard_FrameXML/SecureTemplates.lua`:557-564 (claim C6). This is why X did nothing on a bag slot.
- The secure `item` action reads the `item` attribute (a bag and slot, or a hyperlink), parses it with
  `SecureCmdItemParse`, and then uses or equips the item from inside the secure environment — string attributes, no
  access-constraint problem — `SecureTemplates.lua`:418-438 (claim C7). It is the pattern the Y menu's working
  "Use / equip" entry already uses.
- The game's right click on a bag button ends with `C_Container.UseContainerItem(self:GetBagID(), self:GetID(), nil,
  BankFrame:GetActiveBankType(), isReagentBankOpen);` — the item's own use: learn a recipe, use a hearthstone —
  `Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua`:1604-1612 (claim C8).
- At a vendor the same right click sells, and the buyback tab returns without selling (`MerchantFrame.selectedTab == 2`)
  — `ContainerFrame.lua`:1543-1549 (claim C9). `ContainerFrameItemButtonMixin:OnModifiedClick` (1781-1860) has no
  `AuctionHouseFrame` branch, so at the auction house X is just the item's use; posting an item there stays the Y menu's job.
- `C_Container.GetContainerItemInfo(containerIndex, slotIndex)` returns a `ContainerItemInfo` that may return nothing;
  the struct carries `itemID` — `Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua`:192-206 (claim C10) and
  :766-780 (claim C11).
- Classes: Consumable 0, Container 1, ItemEnhancement 8, Recipe 9 (`ItemClass`,
  `ItemConstantsDocumentation.lua`:276-291, claim C142); consumable subclass Potion is 1 and `Other` (which is what a
  poison reports) is 8 (`ItemConsumableSubclass`, :307-315, claim C143). A recipe (class 9) is used. The Y-menu types —
  poisons, oils, stones, kits, enchants (class 8, the `usedOnItems` list) — were left to the Y menu, as the user asked
  then; he changed that rule for 1.3.152 (below).
- What changed: `Ubermoc-Forever/ItemMenu.lua` `M.rightClickAction(btn)` answers what X should do on a bag slot
  (vendor: nothing on the buyback tab, a `/click <name> RightButton` macro when the slot has a global name, nothing for a
  gamepad slot which has none; otherwise the `item` action, and from 1.3.152 for every item in the slot), and
  `Ubermoc-Forever/GameNav.lua` `G.xAction(f)` + `G.xLabel(f)` put those attributes on the secure right-click button and
  show the same thing in the legend (`Use`, `Right-click`, `Train`, `Take all`, or nothing when X has no action).
- Untested in the game: X on a recipe, X on a hearthstone, X on an armor kit (must do nothing), the legend label, and a
  vendor sell on a named slot. Gamepad bag slots have no global name, so a vendor sell there is not possible from our
  code — state this, do not fake a fallback.
- **1.3.152, the user's rule for X:** X is a right click, and a right click in a bag slot is the item's own use, so nothing
  is left out any more — a poison, an armour kit, an oil, a stone, an enchant and a bag go through the secure `item`
  action like anything else. Sources: the game's right click on a bag button ends with
  `C_Container.UseContainerItem(self:GetBagID(), self:GetID(), nil, BankFrame:GetActiveBankType(), isReagentBankOpen);`
  (`Mainline/ContainerFrame.lua`:1604-1612, claim C138); the secure `item` action parses the string attribute and equips
  when `C_Item.IsEquippableItem` is true and `C_Item.IsEquippedItem` is false, else uses it (`SecureTemplates.lua`:418-440,
  claim C140); the secure `click` still refuses a delegate our code stored (`SecureTemplates.lua`:557-565, claim C141);
  the vendor path and the buyback tab are as before (`ContainerFrame.lua`:1543-1550, claim C145); the class numbers are
  claim C142 and the poison subclass is claim C143; `GetContainerItemInfo` and its `itemID` are claims C146 and C144.
  What the game does with an armour kit or a poison once it uses it cannot be checked offline — only the user in the game
  can say whether the item is used, applied or just fails with an error.
- **1.3.153, the use spell can answer nothing:** `C_Item.GetItemSpell` takes an `itemInfo` and is `MayReturnNothing`
  (`ItemDocumentation.lua`:970-985, claim C147), so `hasUse` cannot rely on it alone; the item's own tooltip `Use:` line,
  read through `GetItemByID` (`TooltipInfoDocumentation.lua`:438-452, claim C149), counts as well — for every item, not
  only the one the user reported. Blizzard's own code calls the lookup with an item ID number
  (`Camelot/PaperDollFrame.lua`:1815-1824, claim C148). For the reported item the game's generated weapon-buff data says
  Crippling Poison is item `3775` with spell `173555` (`ForeverPlusPlus/ForeverPlusPlus/Lib/Generated/WeaponBuffs.lua`:1-20,
  claim C150, generated from the client's `ItemEffect` tables for build 1.60.1.70959), so the spell exists: an answer of
  nothing is what left the item without entries. `/ubf item` now prints the spell id and what X resolves to on the slot, so
  the same facts can be read in the game; what X does on a live slot stays the user's to confirm.

- **1.3.154, X uses the macro route, the one confirmed working in the game:** `SECURE_ACTIONS.macro` reads `macrotext`
  and runs `C_Macro.RunMacroText(text, button)` (SecureTemplates.lua:450-463, claim C157). Blizzard's own macro runner
  reads `SecureCmdItemParse` as `name, bag, slot` and, when the name is not an equippable item, calls
  `SecureCmdUseItem(name, bag, slot, target)` (CastSequenceManager.lua:182-198, claim C158), which ends with
  `C_Container.UseContainerItem(bag, slot, target)` (ChatFrameUtil.lua:1228-1234, claim C153) - the same call the
  game's right click on a bag button ends with (claim C138). For a bag slot reference the macro name is nothing, so the
  use goes through that call. Both routes read their attributes through `SecureButton_GetModifiedAttribute`
  (SecureTemplates.lua:119-126, claim C151), which builds the name from `prefix`, `name` and `suffix`
  (`RightButton` = `2`, claim C152); the order inside the C-side `LOCAL_CHECK_Frame.GetAttribute` is not in the Lua
  source, so whether the plain name is reached for a right click stays open (assumption A1). The user's in-game report
  that the menu's macro entries work for every item type shows the plain name is reached for a left click.
- **1.3.155, so the code does not depend on that order:** `G.setAttrBoth` writes the plain name and the suffix-2 spelling of
  every attribute X's button uses, so a right click finds the action whichever way the game tries them, and assumption A1
  is no longer something the code rests on. `/ubf x` prints the state X is in and what it resolves to on the highlighted
  node - the same state the legend uses, so no X in the legend means the report says nothing.

- **1.4.3, the right clicks X did not follow** (build 1.60.1.71619): a gear slot's right click ends in `UseInventoryItem(self:GetID())`
  (`Camelot/PaperDollFrame.lua`, around 2107-2148); `/use <number>` reaches the same call, since `SecureCmdItemParse` reads a lone number as
  the gear slot and `SecureCmdUseItem` calls `UseInventoryItem(slot, target)` (`ChatFrameUtil.lua`:1212-1236). At a vendor the game's right click
  on a bag item asks first when the item can still be refunded (`ContainerFrame.lua`:1418-1433, `refundSeconds` with a money, item or currency
  price from `C_Container.GetContainerItemPurchaseInfo`), so the pick-up-and-hand-over route stops there. Drop-down buttons open on mouse
  down whatever the button (`Blizzard_Menu/DropdownButton.lua`:100-106), so X leaves them to A.

- **1.4.5, using an item while a vendor is open:** `C_Container.UseContainerItem` sells the item when the merchant window is open
  (https://warcraft.wiki.gg/wiki/API:UseContainerItem), and `/use <bag> <slot>` ends there. `/use item:<id>` has no slot, so `SecureCmdUseItem`
  calls `C_Item.UseItemByName` instead (`ChatFrameUtil.lua`:1212-1236, `SlashCommands.lua`:378-388). The wiki page of that call says only that
  it uses the item, nothing about vendors: to be confirmed in the game.

## The game's own legend for controllers (2026-12-24, branch `forever` of the UI source)
- `Blizzard_GamepadSharedUtility/PromptedBindings/PromptedBindingFooter.lua`: the footer hangs from its window, `TOPLEFT` to `BOTTOMLEFT` without a gap; it grows past the window unless told to wrap.
- `InputPrompts/InputLegendPromptGroup.lua`: atlases `gamepad-footer-slot-bg` (back) and `gamepad-footer-slot-frameneutral` (edge), both `SetAllPoints`; padding 10, pictures 24, 15 between prompts, 11 between rows.
- `InputPrompts/InputPrompts.xml`: labels in `GameFontNormal`, 4 right of the picture; pairs are joined by a slash. The screen legend (`Blizzard_Gamepad/UI/PersistentInputLegend`) uses `DialogBorderTemplate` and pictures of 18.
- Ours: the same art, font, padding and gap, pictures of 20 because our legends hold up to nine prompts. We draw it ourselves: the game's footer brings its own bindings with it.

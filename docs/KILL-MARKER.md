-- Task: kill marker on nameplates (built; step 1 and the full marker, branch `local-model/kill-marker`, not merged, pushed or released)

Branch `local-model/kill-marker`. Read `docs/LOCAL-MODEL-NOTES.md` and `AGENTS.md` first. Finish with `bash tools/finish.sh`. Do not merge, push or release.

**Done (1.4.6, on the branch):** the option and its class descriptions (step 1), the marker itself — the class's finisher, the DoTs still running on the target (tracked from the player's own casts, since auras are secret) and a spell counted from the moment its cast starts (UNIT_SPELLCAST_START, then SUCCEEDED or STOP/FAILED/INTERRUPTED). The damage number comes from `C_Spell.GetSpellDescription` when it can be read, else from the research tables' base numbers. Health is secret: never compared, only passed to `SetValue` on a hidden bar of ours (`SetMinMaxValues(damage, damage + 1)`), the way `NameHealth.lua` does it. DoTs are tracked on the current target only (NPC GUIDs are secret); which plate got a DoT cannot be told. The finisher number does not include armor or resistances, so on physical attacks the skull can come early. Errors after login (`CompactUnitFrame.lua:1205`, ~2500 times in General.log): our nameplate work now runs in one deferred pass instead of inside the game's own event dispatch — `Nameplates.lua` `N.later`, `PlateQuest.lua` `PQ.later`, `PlateKill.lua` `PK.later`, all through `C_Timer.After`. Not checked in the game yet.

## What the user wants (their words, by voice)
- "if I have dots, and if my dots are on the target on the nameplate, it's gonna have an indicator. It could be like a skull and crossbones ... already a Blizzard asset ... in the options, on or off."
- "It's to let me know that the dots that I currently have on that target, when it reaches a threshold, that it will die from those dots."
- Also mark it when the spell being cast will kill once it lands, counting the DoTs still running.
- Each class's finisher counts too. Rogue: Eviscerate only (Death Mark is dropped). Find the class's ability by itself.
- The option's description names that class's ability (for example "Execute"), according to the class that is logged in.
- All classes with DoTs must work.

## Build in this order (one step, test, commit)
1. Option on the Nameplates page (`Pages.lua`, `P.build.nameplates`) and a new file `PlateKill.lua`, modelled on `PlateQuest.lua`; add it to the `.toc` after `PlateRange`.
2. The marker, driven by the class's finisher (easiest damage number).
3. DoTs still to tick.
4. The spell being cast.

## The hard part: the game hides values
- Enemy health and max health are secret in combat: no arithmetic, no comparing, no `if`.
- Idea, NOT tried in the game: our own hidden StatusBar, `SetMinMaxValues(damage, damage + 1)`, `SetValue(UnitHealth(unit))`. The fill is empty when health <= damage and full above it. Anchor a clipping frame from the fill's right edge to the bar's right edge and put the skull inside: it shows only when the unit would die. `NameHealth.lua` already uses this clipping method (read it).
- `damage` must be a plain number of ours.
- DoTs on the target cannot be read reliably in combat (`forever-addon-kit/README.md`: secret auras are locked). Probably track them ourselves from the player's `UNIT_SPELLCAST_SUCCEEDED` plus duration and tick period. Check `issecretvalue` on everything.
- The combat log is restricted. `UNIT_COMBAT` amounts: the API docs say secret, the research notes say plain in open world, and it does not say who did the damage.
- Which plate got the DoT: GUIDs of NPCs are secret. `UnitIsUnit("target", plateUnit)` is restricted only on restricted maps (dungeons, raids). Open question.
- Damage numbers: `C_Spell.GetSpellDescription(spellID)` is the tooltip text, which already includes spell damage. Armor and resistance are not in it, so the marker can be early on physical attacks. Say so to the user.

## Finishers, from this game's spell list (spell IDs by rank)
| Class | Ability | IDs |
|---|---|---|
| Warrior | Execute (more damage per rage) | 5308 20658 20660 20661 20662 |
| Paladin | Hammer of Wrath | 24275 24274 24239 |
| Priest | Shadow Word: Death | 1309595 1309633 1309635 1309636 |
| Warlock | Shadowburn (talent) | 17877 18867 18868 18869 18870 18871 |
| Rogue | Eviscerate (per combo point, `GetComboPoints("player","target")`) | 2098 6760 6761 6762 8623 8624 11299 11300 31016 |
| Druid | Ferocious Bite (combo points and energy) | 1328618 22568 22827 22828 22829 31018 |
| Hunter, Mage, Shaman | none found: DoTs and casts only | |

Whether each needs low health in this version is not checked; read the tooltip in the game.

## Art
`Interface\TargetingFrame\UI-TargetingFrame-Skull`, or atlas `ui-hud-nameplates-levelindicator-skull` (both used by the game's nameplates).

## Research (in "Ubermoc-Forever - WoW Research and Tools")
- `blizzard-ui-source-forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/` : what is secret.
- `ForeverPlusPlus/ForeverPlusPlus/Lib/Generated/DamageEstimates.lua`, `ClassSpells.lua`, `ForeverPlusPlus/tools/datagen/damage-ticks.csv`, `ForeverPlusPlus/docs/damage-estimates.md` : damage formulas and tick periods (MIT licence: credit it in `THIRD-PARTY.md` if you copy anything).

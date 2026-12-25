# The leveling guide: where it comes from (2026-12-24)

Asked for: a leveling guide in the addon. Most are text files, and the question was whether one of them could be used.

**No ready guide can be shipped here** (this addon is GPL-3):
- Azeroth Pilot Reloaded: "All Rights Reserved" (its `APR.toc`, `X-License`).
- OpenXP, the free guides for Forever on CurseForge (project 1792509): derived from RestedXP's, CC BY-NC-SA 4.0 according to a web search (the page itself was not opened). Non-commercial does not go with the GPL.
- Guide modules for Guidelime: each has its own author and terms; no GPL or MIT guide for 1 to 60 was found. One search, not a full survey.

**So it is worked out from the quest data the addon has** (`Ubermoc-Forever-QuestData`, QuestieDB's Forever data, GPL-3): 6087 quests with level, required level, race, class, what must be done before, who gives it, where it is done and handed in. Forever's own zones are in it: Zephras Isle (1 to 13), Riverglades (36 to 47), Shen'dralas (38 to 45), Mount Hyjal (56 to 60).
A written route is wrong as soon as you skip something; this one looks at what you have done.

What several web guides agree on, used only to judge the result: start zone to about 10, Skyborne on Zephras Isle to 12 or 13, the Barrens 10 to 25 for the Horde, Riverglades around 35 to 45. Some of them say their part after level 30 is not play-tested.

**Checked** with `tools/test_leveling.py`: eight made-up characters (all start zones but the gnome's and the troll's, which are the dwarf's and the orc's) do what the guide says from level 1 to 60 on the real data: about 610 quests each, no level without a quest, no quest that is too hard, never a full log.
Faked there: a visit finishes a quest, the walk is a straight line, and a level takes `V.need` quests (a guess: 2.5 + a quarter of the level), so the levels at which it changes zones are estimates.

**Not known:** which quests are elite (the data does not say; the game says how many players a quest suggests only once it is in the log, and quests for more than one are then left alone), how much experience a quest gives, and whether every quest in the data is really in the game.

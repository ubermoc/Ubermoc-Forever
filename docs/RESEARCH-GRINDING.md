# Grinding spots: where the list comes from (2026-12-24)

**Players' pages, read on 2026-12-24** (facts only: which places, which mobs, what was measured):
- https://grindclassic.com/wow-forever/grinding/ : one player's own sessions in Forever, logged kill by kill, levels 1 to 30, latest 24 December 2026. The spots we also have are marked `tried`.
- https://timesaver.gg/blog/wow-forever-hyperspawn-grind-spots : camps that respawn fast by the beta notes and by players' reports (Reddit, Blizzard's forum), updated 16 November 2026. Marked `fast`. Blizzard slowed some Dustwallow murlocs (5 November) and Gol'Bolar Quarry (6 November), so those are not marked.
- https://nohitjerome.com/wow-forever/grind/ : the best zone and mob per level, from the Classic 1.12 creature database, so not Forever's own.
- https://www.warcrafttavern.com/guides/wow-classic-1-60-grinding-guide/ : spots for Classic, not Forever.

Reddit itself was not opened: its reports are second-hand, through the second page.

**Every spot is checked against data**: QuestieDB's Forever creatures (GPL-3.0). `tools/build_grindspots.py` reads `tools/grindspots.txt`, looks for the named mobs round the given place, and takes from the data the middle, the levels and which side can fight there. It writes nothing when a spot has fewer than 12 ordinary mobs within 90 yards, or when a place's name is not one of that zone's. Most spots come from this data: the densest camps found in it. In Riverglades, Shen'dralas, Mount Hyjal and Zephras Isle it is the only source, and above level 30 no spot has been measured by a player in Forever; there the pages above only name some of the same places.
Left out: elites, towns, and the crowds of level 50 and 51 demons and beasts in Duskwood, Ashenvale, the Hinterlands and Feralas, which look like an event.

**Not known:** how fast most camps respawn, how crowded they are, which mobs of Forever's new zones are elite (the data does not always say), and experience per hour. Where the data came from several players' logs, it can hold more mobs than stand there at once.

The order in the game (`Grind.lua`): mobs of your level or one below, then the marked ones, then the near ones.

# Grinding spots: where the list comes from (2026-12-24)

223 spots. `tools/grindspots.txt` is the list we keep by hand, `tools/build_grindspots.py` makes `Ubermoc-Forever/GrindSpots.lua` from it.

## Players' pages, read on 2026-12-24 (facts only: places, mobs, what was measured)
- https://grindclassic.com/wow-forever/grinding/ : one player's own sessions in Forever, logged kill by kill, levels 1 to 30, latest 24 December 2026. Experience an hour (`xp:`) for Kolkar Crag, Skull Rock, Garren's Haunt, Hillsbrad Fields, Splithoof Crag, Darkcloud Pinnacle, Camp E'thok and Roguefeather Den.
- https://foreverstacks.com/farm-spots/ : 114 gold and experience spots in Forever, with mobs, levels, coordinates and players' timed tests; undated. From it: about 50 spots (beasts, elementals, camps), `xp:` for the southern Barrens (16,000 to 19,000), Nethander Stead (15,000 to 19,000), Dunemaul Compound and Lost Rigger Cove (the lower number is used), and several `fast` and `busy`.
- https://timesaver.gg/blog/wow-forever-hyperspawn-grind-spots : camps that respawn fast by the beta notes and by players' reports (Reddit, Blizzard's forum), 16 November 2026 (`fast`). Blizzard slowed some Dustwallow murlocs (5 November) and Gol'Bolar Quarry (6 November), so those are not marked.
- https://games.gg/world-of-warcraft/guides/where-to-farm-wool-silk-and-leather-in-wow-forever-level-by-level/ : cloth and leather camps in Forever, 12 December 2026; it names many of the same camps.
- https://wowforeverinfo.com/guides/riverglades-35-45/ : which mobs stand in which area of Riverglades, with coordinates.
- https://nohitjerome.com/wow-forever/grind/ : the best mob per level, worked out from the Classic 1.12 creature database, not measured.
- https://www.warcrafttavern.com/guides/wow-classic-1-60-grinding-guide/ : spots for Classic, not Forever.
- Blizzard's forum, December 2026: players find 45 to 60 crowded (https://us.forums.blizzard.com/en/wow/t/45-60-is-absolutely-miserible-at-the-moment/2456321); one names the naga on Azshara's coast as dense (https://us.forums.blizzard.com/en/wow/t/the-state-of-leveling-from-50%E2%80%9360/2458137).

Reddit could not be opened (it refuses automated reading); its reports are second-hand, through the pages above.

## Checked against data
QuestieDB's Forever creatures (GPL-3.0). The tool looks for the named mobs round the given place and takes from the data the middle, every mob's level, how many there are, and which side can fight there. It writes nothing when a spot has fewer than 10 ordinary mobs within 90 yards (260 yards for mobs that roam, `wide`). Up to two other kinds of about the same level that stand there in numbers are added by themselves. Twelve spots of the pages failed this and were left out, among them the Jaguero Isle naga, the Vile Reef basilisks, the Black Ravagers of Duskwood and the warlocks of Deadwind Pass.
The levels are the data's, which differ from the pages by a level here and there.
Left out: elites, towns, named creatures, and the crowds of one-level creatures in Duskwood, Ashenvale, the Hinterlands and Feralas, which look like an event.

## Area names
A name without `~` is an area QuestieDB knows in that zone. That it lies exactly there is from the pages (Riverglades, Arathi's circles, Nethander Stead and others) or from what is known of Classic; the data has no borders of areas. With `~` the place is described in our own words, by the nearest known area or by the side of the zone.

## Not known
How fast most camps respawn, how crowded they are, and the experience an hour except where `xp:` says so (above level 30 the pages read give a player's number only for the two Tanaris camps, for tigers south of Grom'gol, about 21,000, and for a Paladin pulling crowds in Western Plaguelands; the last two are not in the list as `xp:`, because our spot there holds other mobs or suits one class). Which mobs of the new zones are elite: the data does not always say. Where the data came from several players' logs, it can hold more mobs than stand there at once.

The order in the game (`Grind.lua`): mobs of your level or one below, then the fast and the timed ones, then the near ones; crowded ones a little later.

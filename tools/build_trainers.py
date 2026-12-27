#!/usr/bin/env python3
"""Adds the class trainers (D.T: class id -> { name, zone, x, y, side, starter }) and the innkeepers (D.H: { name, zone, x, y, side })
and the profession trainers (D.P: skill line -> { name, zone, x, y, side, the skill up to which they teach }) to
Ubermoc-Forever-QuestData/QuestData.lua.

usage: python3 -I tools/build_trainers.py <creatures.pkl>     (run it after tools/build_questdata.sh, which leaves them out)
The creatures are QuestieDB's Forever ones (GPL-3.0) as a pickled { id: { field: value } }, the fields numbered as in its src/meta/npcMeta.lua:
1 name, 7 spawns by zone, 13 friendly to, 14 the title under the name, 15 what it does for you (16: trains, 128: innkeeper). tools/build_grindspots.py shows how
to read them out of an installed QuestieDB. The titles are what tells a class trainer apart (as in ForeverPlusPlus, Data/Townsfolk.lua, MIT);
the trainers of pets and demons and of portals do not teach the class's own spells and are left out.
"""
import os, pickle, re, sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Ubermoc-Forever-QuestData", "QuestData.lua")
TITLES = {1: ["Warrior Trainer"], 2: ["Paladin Trainer"], 3: ["Hunter Trainer"], 4: ["Rogue Trainer", "Grand Master Rogue"], 5: ["Priest Trainer", "High Priest"],
          7: ["Shaman Trainer"], 8: ["Mage Trainer", "Master Mage"], 9: ["Warlock Trainer"], 11: ["Druid Trainer"]}
# where new characters start (zone: x from, to, y from, to): the trainers there teach the first levels only
START = {12: (47, 53, 38, 44), 1: (27, 31, 65, 69), 85: (30, 34, 64, 68), 14: (40, 44, 67, 71), 215: (43, 46, 75, 79), 141: (57, 61, 38, 42), 16593: (41, 45, 22, 26)}

SIDE = {257595: "A"}       # Barracks Master Harlan has no side in the data; everyone round him in Farholde Keep is the Alliance's

# profession trainers by words in their title (as in ForeverPlusPlus, Data/Townsfolk.lua, MIT; Medic: the Skyborne isle's)
PROF = {171: ["Alchem"], 164: ["Blacksmith"], 333: ["Enchant"], 202: ["Engineer"], 165: ["Leather"], 197: ["Tailor"], 185: ["Cook", "Butcher"],
        129: ["First Aid", "Physician", "Surgeon", "Medic"], 356: ["Fish"], 182: ["Herbalis"], 186: ["Miner", "Mining"], 393: ["Skinn"]}
ONLY = ["Shadoweave", "Dragonscale", "Elemental", "Tribal", "Gnome", "Goblin"]       # these teach a specialisation, not the profession
UPTO = {"Junior": 75, "Journeyman": 150, "Expert": 225}


# more people for the buttons of the world map, by the bit of what they do (npcFlags): D.F flight masters, D.A auctioneers, D.R those who repair
SERVICES = (("F", 8, "flight masters"), ("A", 4096, "auctioneers"), ("R", 16384, "those who repair"))


def main(path):
    with open(path, "rb") as f:
        creatures = pickle.load(f)
    rows, inns, profs = {c: [] for c in TITLES}, [], {p: [] for p in PROF}
    for i, n in sorted(creatures.items()):
        spawns = n.get(7)
        if isinstance(spawns, list):                       # zones 1, 2, 3...
            spawns = dict(enumerate(spawns, 1))
        side = n.get(13) or SIDE.get(i)
        if spawns and (n.get(15) or 0) & 128 and side and n.get(14) == "Innkeeper":
            inns += ['{"%s",%d,%g,%g,"%s"}' % (n[1], zone, x, y, side) for zone, places in spawns.items() for x, y in places or []]
        if not (spawns and (n.get(15) or 0) & 16 and n.get(13)):
            continue
        title = n.get(14) or ""
        for p, words in PROF.items():
            if any(w in title for w in words) and not any(w in title for w in ONLY):
                upto = next((",%d" % v for w, v in UPTO.items() if title.startswith(w)), "")
                profs[p] += ['{"%s",%d,%g,%g,"%s"%s}' % (n[1].replace('"', '\\"'), zone, x, y, n[13], upto) for zone, places in spawns.items() for x, y in places or []]
        for c, titles in TITLES.items():
            if n.get(14) in titles:
                for zone, places in spawns.items():
                    for x, y in places or []:
                        s = START.get(zone)
                        starter = bool(s and s[0] <= x <= s[1] and s[2] <= y <= s[3])
                        rows[c].append('{"%s",%d,%g,%g,"%s"%s}' % (n[1].replace('"', '\\"'), zone, x, y, n[13], ",true" if starter else ""))
    src = open(OUT, encoding="utf-8").read()
    src = re.sub(r"-- D\.[THPFAR] .*?\n\}\n", "", src, flags=re.S)
    lines = ["[%d]={%s}," % (c, ",".join(r)) for c, r in sorted(rows.items())]
    src = src.rstrip("\n") + "\n-- D.T (tools/build_trainers.py): the class trainers by class id: name, zone, x, y, side, and true where they teach only the first levels\nD.T = {\n%s\n}\n" % "\n".join(lines)
    src += "-- D.H (tools/build_trainers.py): the innkeepers: name, zone, x, y, side\nD.H = {\n%s\n}\n" % "\n".join(x + "," for x in inns)
    src += "-- D.P (tools/build_trainers.py): the profession trainers by skill line: name, zone, x, y, side, and the skill up to which they teach (none: all)\nD.P = {\n%s\n}\n" % "\n".join("[%d]={%s}," % (p, ",".join(r)) for p, r in sorted(profs.items()))
    for key, bit, what in SERVICES:
        found = []
        for i, n in sorted(creatures.items()):
            spawns = n.get(7)
            if isinstance(spawns, list):
                spawns = dict(enumerate(spawns, 1))
            if spawns and (n.get(15) or 0) & bit and n.get(13):
                found += ['{"%s",%d,%g,%g,"%s"}' % (n[1].replace('"', '\\"'), zone, x, y, n[13]) for zone, places in spawns.items() for x, y in places or []]
        src += "-- D.%s (tools/build_trainers.py): the %s: name, zone, x, y, side\nD.%s = {\n%s\n}\n" % (key, what, key, "\n".join(x + "," for x in found))
    open(OUT, "w", encoding="utf-8").write(src)
    print({c: (len(r), sum("true}" in x for x in r)) for c, r in rows.items()}, len(inns), "innkeepers", {p: len(r) for p, r in profs.items()})


if __name__ == "__main__":
    main(sys.argv[1])

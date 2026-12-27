#!/usr/bin/env python3
"""Writes Ubermoc-Forever/Disenchant.lua: what gear disenchants into, for the profession guide (Crafting.lua).

usage: python3 -I tools/build_disenchant.py <Data/Disenchant.lua of Profit>
From Profit (github.com/ExcEssIv3/profit, MIT): the groups and the items in them come from the game's own tables, what each group gives from the Classic
disenchanting tables of warcraft.wiki.gg, corrected with what players of Forever recorded.

FOREVER below replaces what a group gives where Forever was recorded to differ (1.4.128). Every other row was compared too and fits. Counted on 2026-12-27:
- Wowhead's Forever pages of the 24 materials ("disenchanted from", about 450,000 disenchants of 4,800 items). Its counts mix two versions of an item, so
  the chance of a group is the middle one of its items. Weapons of level 26-30: Greater Magic Essence 76% (39 items), no Greater Astral at all.
- DustFlip (github.com/koenma-studio/DustFlip, MIT), the log of about 4,000 disenchants its author made in Forever: 26-30 weapons 130 times, 104 Greater
  Magic Essence, 21 Soul Dust, 5 Large Glimmering Shards; from level 56 on a shard in 2.5%; the third essence or dust comes from the Arcane Salvager.
- ClassicWoWCommunity/forever-bugs issue 351: 26-30 weapons, 9 of 9 essences were Greater Magic.
"""
import os, re, sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Ubermoc-Forever", "Disenchant.lua")
src = open(sys.argv[1], encoding="utf-8").read()
rows = []
for c, q, lo, hi, s, r, i in re.findall(r"\{c=(\d+),q=(\d+),lo=(\d+),hi=(\d+),(?:s=(\d+),)?r=\{([\d.,]*)\},i=\{([\d,]*)\}\}", src):
    rows.append("|".join((c, q, lo, hi, s, r, i)))
assert len(rows) == len(re.findall(r"\{c=", src)), (len(rows), len(re.findall(r"\{c=", src)))
LOW_ARMOR, LOW_WEAPON = "10940,80,1,2,10938,20,1,2", "10940,20,1,2,10938,80,1,2"
ARMOR_16, WEAPON_16 = "10940,75,2,3,10939,20,1,2,10978,5,1,1", "10940,20,2,3,10939,75,1,2,10978,5,1,1"
FOREVER = {     # (item class, quality, lowest item level): what it gives
    ("2", "2", "26"): "11083,20,1,2,10939,75,1,2,11084,5,1,1",      # was Greater Astral Essence, which only armor gives
    ("4", "3", "5"): LOW_ARMOR, ("2", "3", "5"): LOW_WEAPON,        # blue gear up to level 20 gives what green gear does, no certain shard
    ("4", "3", "16"): ARMOR_16, ("2", "3", "16"): WEAPON_16,
    ("4", "2", "46"): "11176,75,1,2,11175,20,1,2,11178,5,1,1", ("2", "2", "46"): "11176,20,1,2,11175,75,1,2,11178,5,1,1",      # 3 only with an Arcane Salvager
    ("4", "2", "51"): "11176,77,2,5,16202,20,1,2,14343,3,1,1",      # the shard: 3.3% of 45,134 (it was 5)
    ("4", "2", "56"): "16204,77,1,2,16203,20,1,2,14344,3,1,1",      # 3.2% of 30,166
    ("4", "2", "61"): "16204,77,2,5,16203,20,2,3,14344,3,1,1",      # 3.3% of 11,828
    ("4", "4", "56"): "20725,80,1,1,14344,20,2,4", ("2", "4", "56"): "20725,80,1,1,14344,20,2,4",      # not always a crystal
    ("4", "4", "61"): "20725,75,1,2,14344,25,2,4", ("2", "4", "61"): "20725,75,1,2,14344,25,2,4",
}
left = set(FOREVER)
for n, row in enumerate(rows):
    c, q, lo, hi, s, r, i = row.split("|")
    if (c, q, lo) in FOREVER:
        rows[n] = "|".join((c, q, lo, hi, s, FOREVER[c, q, lo], i))
        left.discard((c, q, lo))
assert not left, left
for row in rows:        # one of them always comes
    gives = row.split("|")[5].split(",")
    assert abs(sum(float(x) for x in gives[1::4]) - 100) < 0.01, row[:60]
never = re.search(r"ns\.NoDisenchant = \{([\d,\s]*)\}", src)[1].replace("\n", "").replace(" ", "").strip(",")
with open(OUT, "w", encoding="utf-8") as f:
    f.write("-- Made by tools/build_disenchant.py from Profit (MIT, Copyright (c) 2026 seth), corrected with what was recorded in Forever. Do not edit; see THIRD-PARTY.md. Text until it is asked for (Crafting.lua).\n")
    f.write("-- item class|quality|item level from|to|Enchanting skill|what it gives: item, chance in 100, from, to, ...|the items\n")
    f.write("local _, UF = ...\nUF.DISENCHANT = [==[\n%s\n]==]\nUF.DISENCHANT_NEVER = [==[,%s,]==]\n" % ("\n".join(rows), never))
print(len(rows), "groups", sum(r.count(",") for r in rows), os.path.getsize(OUT) // 1024, "KB")

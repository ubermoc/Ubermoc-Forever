#!/usr/bin/env python3
"""Writes Ubermoc-Forever/Disenchant.lua: what gear disenchants into, for the profession guide (Crafting.lua).

usage: python3 -I tools/build_disenchant.py <Data/Disenchant.lua of Profit>
From Profit (github.com/ExcEssIv3/profit, MIT): the groups and the items in them come from the game's own tables, what each group gives from the Classic
disenchanting tables of warcraft.wiki.gg, corrected with what players of Forever recorded.
"""
import os, re, sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Ubermoc-Forever", "Disenchant.lua")
src = open(sys.argv[1], encoding="utf-8").read()
rows = []
for c, q, lo, hi, s, r, i in re.findall(r"\{c=(\d+),q=(\d+),lo=(\d+),hi=(\d+),(?:s=(\d+),)?r=\{([\d.,]*)\},i=\{([\d,]*)\}\}", src):
    rows.append("|".join((c, q, lo, hi, s, r, i)))
assert len(rows) == len(re.findall(r"\{c=", src)), (len(rows), len(re.findall(r"\{c=", src)))
never = re.search(r"ns\.NoDisenchant = \{([\d,\s]*)\}", src)[1].replace("\n", "").replace(" ", "").strip(",")
with open(OUT, "w", encoding="utf-8") as f:
    f.write("-- Made by tools/build_disenchant.py from Profit (MIT, Copyright (c) 2026 seth). Do not edit; see THIRD-PARTY.md. Text until it is asked for (Crafting.lua).\n")
    f.write("-- item class|quality|item level from|to|Enchanting skill|what it gives: item, chance in 100, from, to, ...|the items\n")
    f.write("local _, UF = ...\nUF.DISENCHANT = [==[\n%s\n]==]\nUF.DISENCHANT_NEVER = [==[,%s,]==]\n" % ("\n".join(rows), never))
print(len(rows), "groups", sum(r.count(",") for r in rows), os.path.getsize(OUT) // 1024, "KB")

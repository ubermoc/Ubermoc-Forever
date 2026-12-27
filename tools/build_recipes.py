#!/usr/bin/env python3
"""Writes Ubermoc-Forever/Recipes.lua: the recipes of the crafting professions and the items they use, for Crafting.lua.

usage: python3 -I tools/build_recipes.py <profit/recipes.json> <folder with ForeverProfessional's Data/Recipes/*.lua and Data/NPCs.lua>
Recipes, materials, skill levels, vendor prices: export/recipes.json of Profit (github.com/ExcEssIv3/profit, MIT), made from the game's own tables. Its "zockify"
fields come from a website and are left out. The skill a recipe is learned at, the trainer's fee and who sells the recipe: ForeverProfessional
(github.com/Drusill/forever-professional, GPL-3.0). Recipes with materials the game does not know, or that nobody knows how to learn, are kept out of plans by
Crafting.lua unless you know them.
"""
import json, os, re, sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Ubermoc-Forever", "Recipes.lua")
LINES = {"Alchemy": 171, "Blacksmithing": 164, "Cooking": 185, "Enchanting": 333, "Engineering": 202, "First Aid": 129, "Leatherworking": 165, "Mining": 186, "Tailoring": 197}


def number(body, key):
    m = re.search(r"\b%s = (\d+)" % key, body)
    return int(m[1]) if m else None


def group(body, key):
    m = re.search(r"\b%s = \{([^{}]*)\}" % key, body)
    return m[1] if m else ""


def main(profit, folder):
    data = json.load(open(profit, encoding="utf-8"))
    npcs = {}
    for l in open(os.path.join(folder, "NPCs.lua"), encoding="utf-8"):
        m = re.match(r'\s*\[(\d+)\] = \{ name = "([^"]+)"(.*)', l)
        if m:
            side = re.search(r'faction = "(\w+)"', m[3])
            x, y = (re.search(r"\b%s = ([\d.]+)" % k, m[3]) for k in "xy")
            npcs[int(m[1])] = (m[2], side[1] if side else "", number(m[3], "map"), x and x[1], y and y[1])
    more = {}
    for name in LINES:
        for l in open(os.path.join(folder, name.replace(" ", "") + ".lua"), encoding="utf-8"):
            m = re.match(r"\s*\[(\d+)\] = \{(.*)\},?\s*$", l)
            if m:
                more[int(m[1])] = m[2]
    items, used, out, shops = data["items"], set(), {}, {}
    for r in data["recipes"]:
        if r["issues"] or not r["reagents"] or r["skill"]["grey"] is None:
            continue
        b, skill, makes = more.get(r["spell"], ""), r["skill"], r["makes"] or {"item": 0, "count": 1}
        src = set(re.findall(r'"(\w+)"', group(b, "src")))
        teach = (r["recipe_items"] or [{"item": number(b, "teach") or 0}])[0]["item"]
        learn, fee, kind, where = number(b, "learn"), 0, "o", ""
        if skill["learn"] is not None and not learn:
            learn = skill["learn"]
        if ("trainer" in r["sources"] or src & {"trainer", "auto"}) and learn is not None:
            learn = skill["trainer"] if skill["trainer"] is not None else learn
            kind, fee = "a" if "auto" in src else "t", number(b, "trainer") or 0
        elif "vendor" in src and teach and items.get(str(teach), {}).get("buy_price"):
            kind, fee = "v", items[str(teach)]["buy_price"]
            sellers = [int(n) for n in re.findall(r"\d+", group(b, "vendors")) if int(n) in npcs and npcs[int(n)][2] and npcs[int(n)][3]]
            shops.update((n, npcs[n]) for n in sellers)
            where = ",".join(str(n) for n in sellers)
        used.update(g["item"] for g in r["reagents"])
        used.update(x for x in (makes["item"], teach) if x)
        out.setdefault(LINES[r["profession"]], []).append((learn or 0, r["name"], "|".join(str(x) for x in (
            r["spell"], r["name"], makes["item"], makes["count"], learn if learn is not None else "", skill["yellow"] or learn or 0, skill["grey"], kind, fee, teach, where,
            ",".join("%d:%d" % (g["item"], g["count"]) for g in r["reagents"]), ", ".join(r["tools"] + ([r["station"]] if r["station"] else []))))))
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("-- Made by tools/build_recipes.py from Profit (MIT, Copyright (c) 2026 seth; game build %s) and ForeverProfessional (GPL-3.0). Do not edit; see THIRD-PARTY.md.\n" % data["build"])
        f.write("-- Kept as text and taken apart by Crafting.lua when it is asked for, so it costs next to nothing until then.\n")
        f.write("-- R[skill line]: spell|name|item made|how many|skill to learn|yellow from|grey from|a: comes with the profession, t: trainer, v: recipe from a vendor, o: other|price of learning|recipe item|sellers (their numbers in SELLERS)|materials|tools and place\n")
        f.write("-- I: item|name|a vendor pays|a vendor asks (only for what vendors always have)\n")
        f.write("local _, UF = ...\nlocal R = {}\nUF.RECIPES = R\n")
        for line, rows in sorted(out.items()):
            f.write("R[%d] = [==[\n%s\n]==]\n" % (line, "\n".join(t for _, _, t in sorted(rows))))
        rows = []
        for i in sorted(used):
            x = items.get(str(i))
            if x:
                rows.append("%d|%s|%d|%s" % (i, x["name"], x["sell_price"] or 0, x["buy_price"] if x["vendor"] == "unlimited" and x["buy_price"] else ""))
        f.write("UF.RECIPE_ITEMS = [==[\n%s\n]==]\n" % "\n".join(rows))
        f.write("-- S: number|name|side (A, H or AH)|map|x|y, in percent of the map: who sells a recipe\n")
        f.write("UF.SELLERS = [==[\n%s\n]==]\n" % "\n".join("%d|%s|%s|%d|%s|%s" % (n, v[0], v[1] or "AH", v[2], v[3], v[4]) for n, v in sorted(shops.items())))
    print({k: len(v) for k, v in out.items()}, len(rows), "items", os.path.getsize(OUT) // 1024, "KB")


main(sys.argv[1], sys.argv[2])

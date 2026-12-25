#!/usr/bin/env python3
"""Adds the items a quest hands you or needs along the way (D.U: quest id -> item ids) to Ubermoc-Forever-QuestData/QuestData.lua.

usage: python3 tools/build_questitems.py <a released QuestieDB addon folder>     (run it after tools/build_questdata.sh, which leaves D.U out)
The data is QuestieDB's (GPL-3.0). A released QuestieDB keeps every quest in its .toc as base64 of CBOR: the field numbers are those of its
src/meta/questMeta.lua (11 sourceItemId, 21 requiredSourceItems), one line per field or many in the -S line. Only quests our own data has are kept.
"""
import base64, os, re, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(HERE, "Ubermoc-Forever-QuestData", "QuestData.lua")


def cbor(b, i=0):
    """One CBOR value (whole numbers, texts, lists, maps, nil and booleans) and where the next one starts."""
    kind, n = b[i] >> 5, b[i] & 31
    i += 1
    if kind == 7:
        if n in (20, 21, 22, 23):
            return {20: False, 21: True}.get(n), i
        size = {25: 2, 26: 4, 27: 8}[n]
        return 0.0, i + size                      # a fraction: not needed here
    if n >= 24:
        size = 1 << (n - 24)
        n = int.from_bytes(b[i:i + size], "big")
        i += size
    if kind == 0:
        return n, i
    if kind == 1:
        return -1 - n, i
    if kind in (2, 3):
        return b[i:i + n], i + n
    if kind == 4:
        out = []
        for _ in range(n):
            v, i = cbor(b, i)
            out.append(v)
        return out, i
    if kind == 5:
        out = {}
        for _ in range(n):
            k, i = cbor(b, i)
            out[k], i = cbor(b, i)
        return out, i
    raise ValueError("CBOR type %d" % kind)


def ids(v):
    if isinstance(v, dict):
        v = list(v.values())
    return [x for x in (v if isinstance(v, list) else [v]) if isinstance(x, int) and x > 0]


def main(folder):
    toc = open(os.path.join(folder, "QuestieDB_Forever.toc"), encoding="utf-8").read()
    version = re.search(r"^## Version: (\S+)", toc, re.M).group(1)
    assert "['sourceItemId'] = 11," in open(os.path.join(folder, "src/meta/questMeta.lua"), encoding="utf-8").read(), "the fields have other numbers now"
    src = open(OUT, encoding="utf-8").read()
    ours = set(int(x) for x in re.findall(r"^\[(\d+)\]=\{", src[src.index("D.Q = {"):src.index("D.N = {")], re.M))
    found = {}
    for quest, field, data in re.findall(r"^## X-Quest-(\d+)-(11|21|S): (\S+)$", toc, re.M):
        value, _ = cbor(base64.b64decode(data))
        if field == "S" and isinstance(value, list):          # the first fields with none missing
            value = dict(enumerate(value, 1))
        got = {f: value.get(f) for f in (11, 21)} if field == "S" else {int(field): value}
        for f, v in got.items():
            if v is not None:
                found.setdefault(int(quest), {})[f] = ids(v[0] if field != "S" and isinstance(v, list) and len(v) == 1 and isinstance(v[0], list) else v)
    lines = []
    for quest in sorted(found):
        items = list(dict.fromkeys(found[quest].get(11, []) + found[quest].get(21, [])))
        if quest in ours and items:
            lines.append("[%d]={%s}," % (quest, ",".join(map(str, items))))
    src = re.sub(r"-- D\.U .*?\n\}\n", "", src, flags=re.S)
    src = src.rstrip("\n") + "\n-- D.U (tools/build_questitems.py, QuestieDB %s): the items a quest hands you or needs along the way\nD.U = {\n%s\n}\n" % (version, "\n".join(lines))
    open(OUT, "w", encoding="utf-8").write(src)
    print("%d quests with an item" % len(lines))


if __name__ == "__main__":
    main(sys.argv[1])

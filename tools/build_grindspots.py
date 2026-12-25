#!/usr/bin/env python3
"""Makes Ubermoc-Forever/GrindSpots.lua from tools/grindspots.txt and the creatures of an installed QuestieDB (GPL-3.0).
Usage: python3 -I tools/build_grindspots.py <QuestieDB addon folder> <shortest-path-forever folder>
Every spot must have at least 12 ordinary (not elite) mobs within 90 yards of its middle, or this stops."""
import base64, collections, os, re, struct, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
qdb, spf = sys.argv[1], sys.argv[2]
RADIUS, FEWEST = 90, 12

def cbor(b, i=0):
    kind, a = b[i] >> 5, b[i] & 31; i += 1
    if kind == 7:
        if a in (20, 21): return a == 21, i
        if a in (22, 23): return None, i
        n = {25: 2, 26: 4, 27: 8}[a]; return struct.unpack({2: ">e", 4: ">f", 8: ">d"}[n], b[i:i+n])[0], i + n
    if a < 24: v = a
    elif a == 31: v = None
    else: n = 1 << (a - 24); v = int.from_bytes(b[i:i+n], "big"); i += n
    if kind == 0: return v, i
    if kind == 1: return -1 - v, i
    if kind in (2, 3):
        if v is not None: return b[i:i+v].decode("utf8", "replace"), i + v
        s = ""
        while b[i] != 255: x, i = cbor(b, i); s += x
        return s, i + 1
    if kind == 6: return cbor(b, i)
    out, n = ([] if kind == 4 else {}), v
    while (n is None and b[i] != 255) or n:
        x, i = cbor(b, i)
        if kind == 4: out.append(x)
        else: out[x], i = cbor(b, i)
        if n is not None: n -= 1
    return out, i + (v is None)

# creatures: name 1, levels 4 and 5, rank 6, spawns 7, friendly to 13, what it does for you 15 (src/meta/npcMeta.lua)
store = {}
for line in open(os.path.join(qdb, "QuestieDB_Forever.toc"), encoding="utf8"):
    if line.startswith("## X-Npc-"):
        k, v = line[9:].rstrip("\n").split(": ", 1); store[k] = v
    elif line.startswith("## X-BUILD-COMMIT:"): commit = line.split(": ")[1].strip()
def read(key):
    v = store.get(key)
    if v is None: return None
    if v[0] == "~": v = "".join(store["%s-%d" % (key, i)] for i in range(1, int(re.search(r"\d+", v).group()) + 1))
    return cbor(base64.b64decode(v + "=" * (-len(v) % 4)))[0]
def table(t): return t if isinstance(t, dict) else dict(enumerate(t or [], 1))
areas = {}
for line in open(os.path.join(qdb, "support/Forever/Zones/areaIdToUiMapId.lua"), encoding="utf8"):
    m = re.match(r"\s*\[(\d+)\] = (\d+),(?: -- (.*))?", line)
    if m and int(m[1]) not in areas: areas[int(m[1])] = (int(m[2]), (m[3] or "").split(" ->")[0].strip().lower())
places = {v for v in areas.values()}
size = {2521: (4000, 2700), 2482: (4000, 2700), 2652: (4000, 2700)}       # yards; these three are not in the list, so about
for line in open(os.path.join(spf, "Data/Zones.lua")):
    m = re.match(r"\s*\[(\d+)\] = \{(.*)\}", line)
    d = dict(re.findall(r"(\w+) = (-?[\w.]+)", m[2])) if m else {}
    if "minX" in d: size[int(m[1])] = (float(d["maxY"]) - float(d["minY"]), float(d["maxX"]) - float(d["minX"]))
N, points = {}, collections.defaultdict(list)
for key in store:
    if not re.fullmatch(r"\d+-S", key): continue
    i = key[:-2]; r = table(read(key))
    if r.get(6) or r.get(15) or i + "-10" in store or i + "-11" in store or not r.get(4): continue
    N[i] = r
    for area, spawns in table(read(i + "-7")).items():
        m = areas.get(int(area), (0,))[0]
        if m in size:
            w, h = size[m]
            points[m] += [(p[0] * w / 100, p[1] * h / 100, i) for p in spawns or [] if p[0] >= 0 and not (len(p) > 2 and p[2])]

def label(names):                 # "Grimtotem Brute", "Grimtotem Sorcerer" -> "Grimtotem"; else the two there are most of
    one = [n for n in names if all(n in o for o in names)]
    if one: return one[0]
    words = os.path.commonprefix([n.split(" ") for n in names])
    return " ".join(words) if words else ", ".join(names[:2])
q = lambda s: '"' + s.replace('"', '\\"') + '"'
rows, bad = [], 0
for line in open(os.path.join(root, "tools/grindspots.txt")):
    if line.startswith("#") or not line.strip(): continue
    m, side, place, xy, mobs, flags = line.rstrip("\n").split("|"); m = int(m); mobs = mobs.split(",")
    w, h = size[m]; x, y = [float(v) for v in xy.split(",")]; x, y = x * w / 100, y * h / 100
    mine = [p for p in points[m] if N[p[2]].get(1) in mobs]
    near = lambda x, y, r: [p for p in mine if (p[0] - x) ** 2 + (p[1] - y) ** 2 <= r * r]
    around = near(x, y, 260)
    if around:
        b = max(around, key=lambda p: len(near(p[0], p[1], RADIUS))); at = near(b[0], b[1], RADIUS)
        for _ in range(4): x, y = sum(p[0] for p in at) / len(at), sum(p[1] for p in at) / len(at); at = near(x, y, RADIUS)
    else: at = []
    if len(at) < FEWEST or (place and (m, place.lower()) not in places): print("NOT GOOD:", len(at), line.strip()); bad += 1; continue
    count = collections.Counter(p[2] for p in at)
    friends = "".join(sorted({N[i].get(13) or "" for i in count}))
    if friends in ("A", "H"): side = "H" if friends == "A" else "A"
    names = [n for n, _ in collections.Counter({}).most_common()] or sorted({N[i][1] for i in count}, key=lambda n: -sum(c for i, c in count.items() if N[i][1] == n))
    lo, hi = min(N[i][4] for i in count), max(N[i][5] for i in count)
    rows.append((lo, hi, "{%d,%.1f,%.1f,%d,%d,%s,%s,%s%s%s}," % (m, x / w * 100, y / h * 100, lo, hi, q(label(names)), q(place) if place else "nil", q(side) if side else "nil",
        ",true" if "fast" in flags else ",false", ",true" if "tried" in flags else ",false")))
if bad: sys.exit("%d spots do not hold; nothing written" % bad)
rows.sort()
with open(os.path.join(root, "Ubermoc-Forever/GrindSpots.lua"), "w") as f:
    f.write("""-- Grinding spots, generated by tools/build_grindspots.py from tools/grindspots.txt and QuestieDB's Forever creatures (build %s).
-- The creature data is QuestieDB's (https://github.com/Questie/QuestieDB), licensed GPL-3.0; see LICENSE and THIRD-PARTY.md. Do not edit by hand.
-- map, x, y, lowest and highest mob level, the mobs, the place, side (nil: both), respawns fast, tried by a player
local _, UF = ...
UF.GRIND = {
%s
}
""" % (commit[:12], "\n".join(r[2] for r in rows)))
print(len(rows), "spots written")
for side in "AH":
    few = []
    for l in range(5, 61):
        n = sum(1 for lo, hi, r in rows if lo <= l + 1 and hi >= l - 2 and '"%s"' % ("H" if side == "A" else "A") not in r[-20:] and not r.startswith("{2521"))
        if n < 4: few.append("%d:%d" % (l, n))
    print(side, "levels with fewer than four spots:", " ".join(few) or "none")

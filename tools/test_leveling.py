#!/usr/bin/env python3
"""Plays the leveling guide (Leveling.lua) through on the REAL quest data in Lua 5.1, the game's Lua, offline: a made-up character does what the
guide says, step by step, from its first level to 60. Must end with LEVELING TEST PASSED.
What is faked: the game's functions, the walk (straight to the stop), the fights (a visit finishes a quest) and the experience (V.need quests a level).
Give names of characters to play only those."""
import os, re, subprocess, sys, time
from lupa.lua51 import LuaRuntime
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = root + "/Ubermoc-Forever"
L = LuaRuntime(encoding="latin-1", unpack_returned_tuples=True)
G = L.globals()
G.MS = lambda: time.perf_counter() * 1000
L.execute("""
function CreateVector2D(x, y) return { x = x, y = y, GetXY = function(s) return s.x, s.y end } end
function geterrorhandler() return error end
function canaccessvalue() return true end
function GetTime() return TIME end
function InCombatLockdown() return false end
C_Timer = { After = function() end }
debugprofilestop = function() return 0 end
Enum = { CompressionMethod = { Zlib = 1 }, SpellBookSpellBank = { Player = 0 } }
TIME, ME, LOG, DONE, DB = 0, {}, {}, {}, {}
UbermocForever = { DB = function() return DB end, guid = function() return "g" end, say = function() end, try = function(_, fn, ...) return true, fn(...) end }
C_QuestLog = {
    GetNumQuestLogEntries = function() return #LOG end,
    GetInfo = function(i) return LOG[i] end,
    ReadyForTurnIn = function(id) for _, q in ipairs(LOG) do if q.questID == id then return q.ready end end end,
    IsComplete = function() return false end,
    IsOnQuest = function(id) for _, q in ipairs(LOG) do if q.questID == id then return true end end return false end,
    IsQuestFlaggedCompleted = function(id) return DONE[id] end,
    GetMaxNumQuestsCanAccept = function() return 20 end,
}
function UnitLevel() return ME.level end
function UnitRace() return "", "", ME.race end
function UnitClass() return "", "", ME.class end
function UnitFactionGroup() return ME.side end
""")
def load(path, ns):
    src = open(path, encoding="latin-1").read()
    L.eval("function(s, n, a, ns) local f, e = loadstring(s, n); if not f then error(e) end f(a, ns) end")(src, "=" + os.path.relpath(path, root), "x", ns)
UF = G.UbermocForever
load(root + "/Ubermoc-Forever-QuestData/QuestData.lua", UF)
load(A + "/QuestGuide.lua", UF)
load(A + "/Leveling.lua", UF)
# where every zone lies in the world, from Shortest Path Forever's checkout (Data/Zones.lua, made from the game's own map tables)
research = os.environ.get("UBF_RESEARCH") or os.path.expanduser("~/Projects/Ubermoc-Forever/Project Support/Ubermoc-Forever - WoW Research and Tools")
box = L.table()
for m, cont, x0, y0, x1, y1 in re.findall(r"\[(\d+)\] = \{[^}]*?map = (\d+),\s*minX = (-?[\d.]+),\s*minY = (-?[\d.]+),\s*maxX = (-?[\d.]+),\s*maxY = (-?[\d.]+)", open(research + "/shortest-path-forever/Data/Zones.lua").read()):
    box[int(m)] = L.table(int(cont), float(x0), float(y0), float(x1), float(y1))
# Zephras Isle, Mount Hyjal and Shen'dralas have no numbers there: about where they are
for m, b in {2521: (2991, 1200, 0, 4700, 2700), 2482: (1, 4100, -4250, 6200, -1100), 2652: (1, -3200, 400, -1950, 1600)}.items():
    if not box[m]: box[m] = L.table(*b)
G.BOX = box
L.execute("""
NOBOX = {}
C_Map = { GetWorldPosFromMapPos = function(m, p) local b = BOX[m]; if not b then NOBOX[m] = (NOBOX[m] or 0) + 1; return nil end
    return b[1], CreateVector2D(b[4] - p.y * (b[4] - b[2]), b[5] - p.x * (b[5] - b[3])) end }
Q, V, D = UbermocForever.QuestGuide, UbermocForever.Leveling, UbermocForever.QuestData
Q.here = function() return { map = ME.map, cont = ME.cont, wx = ME.x, wy = ME.y } end
-- any ride there is: the first place on the other side (Crossing.lua has a test of its own in test_paths.py)
UbermocForever.Crossing = { across = function(_, pts) for _, p in ipairs(pts) do if Q.world(p.map, p.x, p.y) then return p end end end }
Q.logQuests = function() local o = {} for i, q in ipairs(LOG) do o[i] = q.questID end return o end
-- one character from its first level to 60; what was done where, as a list
function play(side, race, class, map, x, y, first)
    DB, LOG, DONE, TIME = {}, {}, {}, 0
    ME = { side = side, race = race, class = class, level = first or 1 }
    ME.map, ME.cont, ME.x, ME.y = map, Q.world(map, x, y)
    V.forget(); Q.invalidate(); Q.invalidateAvailable(); Q.again()
    local s = { steps = 0, yards = 0, rides = 0, idle = 0, quests = 0, slow = 0, ms = 0, over = 0, stuck = 0, chapters = {} }
    local have = 0
    while ME.level < 60 and s.steps < 12000 do
        TIME, s.steps = TIME + 1, s.steps + 1
        Q.invalidate()
        local t0 = MS()
        local a = Q.aim()
        local t = MS() - t0; s.slow = math.max(s.slow, t)
        if a and s.steps % 7 == 0 then TIME = TIME + 1; t0 = MS(); Q.aim(); s.ms, s.looks = s.ms + MS() - t0, (s.looks or 0) + 1 end       -- nothing new: what it costs twice a second
        local ch = V.mine().map
        local last = s.chapters[#s.chapters]
        if ch and (not last or last.map ~= ch) then last = { map = ch, from = ME.level, n = 0, yards = 0 }; s.chapters[#s.chapters + 1] = last end
        if last then last.to = ME.level end
        if not a or a.mode ~= "guide" then
            s.idle = s.idle + 1; s.idles = (s.idles or "") .. ME.level .. (a and "!" or "") .. "@" .. tostring(ch) .. "/" .. #LOG .. " "                       -- nothing to do: a level of killing
            ME.level, have = ME.level + 1, 0; Q.invalidateAvailable()
        else
            local p = a.point
            local cont, wx, wy = Q.world(p.map, p.x, p.y)
            if cont ~= ME.cont then s.rides = s.rides + 1 else
                local d = math.sqrt((wx - ME.x) ^ 2 + (wy - ME.y) ^ 2); s.yards = s.yards + d; if last then last.yards = last.yards + d end end
            ME.map, ME.cont, ME.x, ME.y = p.map, cont, wx, wy
            local q = D.Q[p.quest]
            if p.kind == "pickup" then
                assert(#LOG < 20, "the log is full"); assert(not DONE[p.quest], "done before")
                assert((q.r or 1) <= ME.level and (q.l or 1) <= ME.level + 2, "too hard: " .. p.label)
                local e = { questID = p.quest, suggestedGroup = 0 }
                LOG[#LOG + 1] = e
                if not (q.c or q.i or q.o or q.k or q.t) then e.ready = true end
                if not e.ready and #Q.targetsFor(p.quest, false, nil) == 0 then e.ready, s.stuck = true, s.stuck + 1 end       -- the data has no place for it
                Q.invalidateAvailable()
            elseif p.kind == "turnin" then
                for i, e in ipairs(LOG) do if e.questID == p.quest then table.remove(LOG, i) break end end
                DONE[p.quest], s.quests, have = true, s.quests + 1, have + 1
                if last then last.n = last.n + 1 end
                if have >= V.need(ME.level) then ME.level, have = ME.level + 1, 0 end
                Q.invalidateAvailable()
            else
                for _, e in ipairs(LOG) do if e.questID == p.quest then assert(not e.ready); e.ready = true end end
            end
        end
    end
    return s
end
function plan(side, race, class, map, x, y)
    DB, LOG, DONE = {}, {}, {}; ME = { side = side, race = race, class = class, level = 1 }; ME.map, ME.cont, ME.x, ME.y = map, Q.world(map, x, y)
    V.forget(); Q.invalidate(); Q.invalidateAvailable(); Q.again()
    return V.route(V.me(), Q.here())
end
""")

NAMES = dict(zip(range(1411, 1414), ["Durotar", "Mulgore", "Barrens"])) | dict(zip(range(1416, 1453), """Alterac|Arathi|Badlands|Blasted Lands|Tirisfal|Silverpine|Western Plaguelands|
Eastern Plaguelands|Hillsbrad|Hinterlands|Dun Morogh|Searing Gorge|Burning Steppes|Elwynn|Deadwind|Duskwood|Loch Modan|Redridge|Stranglethorn|Swamp of Sorrows|Westfall|Wetlands|
Teldrassil|Darkshore|Ashenvale|Thousand Needles|Stonetalon|Desolace|Feralas|Dustwallow|Tanaris|Azshara|Felwood|Un'Goro|Moonglade|Silithus|Winterspring""".replace("\n", "").split("|"))) \
    | {2521: "Zephras Isle", 2548: "Riverglades", 2652: "Shen'dralas", 2482: "Hyjal"}
WHO = {"human": ("Alliance", 1, 1, 1429, .48, .42), "dwarf": ("Alliance", 3, 3, 1426, .29, .70), "nightelf": ("Alliance", 4, 11, 1438, .58, .44),
       "orc": ("Horde", 2, 1, 1411, .43, .68), "tauren": ("Horde", 6, 11, 1412, .45, .77), "undead": ("Horde", 5, 9, 1420, .30, .72),
       "skyborne-a": ("Alliance", 95, 1, 2521, .5, .5), "skyborne-h": ("Horde", 96, 1, 2521, .5, .5)}
if len(sys.argv) != 2:                       # all of them side by side, each in a run of its own
    runs = [(w, subprocess.Popen([sys.executable, __file__, w], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)) for w in sys.argv[1:] or WHO]
    bad = [w for w, r in runs if (print(r.communicate()[0].rstrip()), r.returncode)[1]]
    if bad: sys.exit("LEVELING TEST FAILED: " + ", ".join(bad))
    print("LEVELING TEST PASSED"); sys.exit()
who = sys.argv[1]
t = time.time(); s = G.play(*WHO[who]); ch, end = list(s.chapters.values()), G.ME.level
print("%s: level %d, %d quests, %d steps, %.0f km, %d rides, levels without a quest: %s; a look %.1f ms, after something new at most %.0f (%.1f s)" % (who, G.ME.level, s.quests, s.steps, s.yards / 1000, s.rides, s.idles or "none", s.ms / (s.looks or 1), s.slow, time.time() - t))
print("   " + " > ".join("%s %d-%d (%d)" % (NAMES.get(c.map, c.map), c["from"], c.to, c.n) for c in ch))
plan = list(G.plan(*WHO[who]).values())
print("   plan: " + " > ".join("%s %d-%d" % (NAMES.get(c.map, c.map), c["from"], c.to) for c in plan))
home = WHO[who][3]
assert end == 60 and s.quests > 400, "did not get to 60"
assert len((s.idles or "").split()) <= 2, "too many levels without a quest: " + s.idles
assert ch[0].map == home and ch[0].to >= 9 and plan[0].map == home, "left the start zone too early"
assert len(ch) <= 22, "too much to and fro"
assert who.startswith("sky") or 2521 not in [c.map for c in ch + plan], "sent to the island of the Skyborne"
assert plan[-1].to == 60 and all(a.to <= b["from"] for a, b in zip(plan, plan[1:])), "the plan has holes"

#!/usr/bin/env python3
"""Tests the quest trail on the REAL walking maps (Ubermoc-Forever-Paths) in Lua 5.1, the game's Lua, offline. Must end with PATHS TEST PASSED.
What is faked: the game's functions, the clock, and the base64 and zlib of C_EncodingUtil (Python's). The maps, the search and QuestTrail.lua are real."""
import base64, os, re, sys, time, zlib
from lupa.lua51 import LuaRuntime
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A, P = root + "/Ubermoc-Forever", root + "/Ubermoc-Forever-Paths"
L = LuaRuntime(encoding="latin-1", unpack_returned_tuples=True)
G = L.globals()
G.b64 = lambda s: base64.b64decode(s + "=" * (-len(s) % 4)).decode("latin-1")
G.unzip = lambda s, *_: zlib.decompress(s.encode("latin-1")).decode("latin-1")
G.clock_ms = lambda: time.perf_counter() * 1000
L.execute("""
C_EncodingUtil = { DecodeBase64 = b64, DecompressString = unzip }
Enum = { CompressionMethod = { Zlib = 1 }, SpellBookSpellBank = { Player = 0 } }
debugprofilestop = clock_ms
TIME, FRAMES, ME = 0, {}, { x = 0, y = 0, cont = 0 }
function GetTime() return TIME end
function GetFramerate() return 60 end
function InCombatLockdown() return false end
function UnitOnTaxi() return false end
function IsInInstance() return false end
FALLING = false
function IsFalling() return FALLING end        -- the game says so while you drop off a ledge
function IsSwimming() return false end
function canaccessvalue() return true end
function geterrorhandler() return error end
C_Timer = { After = function(s, fn) if (s or 0) < 1 then FRAMES[#FRAMES + 1] = fn end end }
function CreateFrame() return { RegisterEvent = function() end, SetScript = function() end, UnregisterEvent = function() end } end
function CreateVector2D(x, y) return { x = x, y = y, GetXY = function(s) return s.x, s.y end } end
-- FAKE map 1: its fractions are world yards / 100000 + 0.5 on the continent you are on
C_Map = { GetWorldPosFromMapPos = function(m, p) return ME.cont, CreateVector2D((p.x - 0.5) * 100000, (p.y - 0.5) * 100000) end,
          GetMapPosFromWorldPos = function() end }
ARROW = { on = true }
UbermocForever = { DB = function() DBT = DBT or {}; return DBT end, guid = function() return "g" end, say = function() end,
    QuestArrow = { cfg = function() return ARROW end, facing = function() return 0 end },
    QuestGuide = { here = function() return { wx = ME.x, wy = ME.y, cont = ME.cont } end,
        bearing = function(dx, dy) local a = math.atan2(dy, dx); if a < 0 then a = a + 2 * math.pi end return a end },
    try = function(_, fn, ...) return true, fn(...) end }
""")
def load(path, ns):
    src = open(path, encoding="latin-1").read()
    L.eval("function(s, n, a, ns) local f, e = loadstring(s, n); if not f then error(e) end f(a, ns) end")(src, "=" + os.path.relpath(path, root), "x", ns)
def toc(folder):
    for line in open(folder + "/" + os.path.basename(folder) + ".toc"):
        line = line.strip().replace("\\", "/")
        if not line or line.startswith("#"): continue
        if line.endswith(".xml"):
            d = os.path.dirname(line)
            for f in re.findall(r'file="([^"]+)"', open(folder + "/" + line).read()): yield d + "/" + f
        else: yield line
load(A + "/QuestTrail.lua", G.UbermocForever)
def load_paths():
    ns = L.table(); t = time.time()
    for f in toc(P): load(P + "/" + f, ns)
    L.eval("collectgarbage")("collect")
    print("maps loaded in %.2f s, %.0f MB" % (time.time() - t, L.eval("collectgarbage('count')") / 1024))
    return True
G.C_AddOns = L.table(LoadAddOn=lambda name: load_paths())
L.execute("""
T = UbermocForever.QuestTrail
function stopAt(x, y) return { map = 1, x = x / 100000 + 0.5, y = y / 100000 + 0.5 } end
function here() return { wx = ME.x, wy = ME.y, cont = ME.cont } end
function frames() local n = 0; while #FRAMES > 0 do n = n + 1; table.remove(FRAMES, 1)() end return n end
-- walks after the arrow's bearing, one step at a time, until the stop is within `reach` yards; what the arrow said on the way
function walk(stop, reach, step, most)
    local said, r, moved, idle = {}, nil, 0, 0
    for i = 1, most or 6000 do
        TIME = TIME + 0.25
        r = T.guide(stop, here()); frames()
        r = T.guide(stop, here())
        local gx, gy = (stop.x - 0.5) * 100000, (stop.y - 0.5) * 100000
        local flat = math.sqrt((gx - ME.x) ^ 2 + (gy - ME.y) ^ 2)
        if r and r.level then said[#said + 1] = r.level end
        if flat < reach and not (r and r.level) then return "there", moved, said end
        if r and r.bearing then
            local c = T.current()
            FALLING = false
            for k = c.at, math.min(c.at + 2, #c.points) do      -- over a ledge the trail drops from: you fall
                local p = c.points[k]
                if p.jump and math.sqrt((p.x - ME.x) ^ 2 + (p.y - ME.y) ^ 2) < 2.5 then FALLING = true end
            end
            ME.x, ME.y, idle = ME.x + step * math.cos(r.bearing), ME.y + step * math.sin(r.bearing), 0
            moved = moved + step
        else
            idle = idle + 1                 -- still searching: stand and wait, as long as the addon waits before it tries again
            if idle > 40 then return "no way: " .. tostring(T.why), moved, said end
        end
    end
    return "lost", moved, said
end
""")
walk = G.walk
def go(name, a, b, longest, z=None, reach=5):
    L.execute("T.forget(); ME.x, ME.y = %f, %f; UbermocForever.Paths = UbermocForever.Paths" % a[:2])
    if len(a) > 2: L.execute("if UbermocForever.Paths then UbermocForever.Paths.Floor.Forget() end; T.charDB().floor = { map = 0, x = %f, y = %f, z = %f, nav = 'f88d0477' }" % a)
    t = time.time()
    how, moved, said = walk(G.stopAt(b[0], b[1]), reach, 2)
    s = [round(v) for v in said.values()]
    straight = ((a[0]-b[0])**2 + (a[1]-b[1])**2) ** .5
    print("%s: %s after %.0f yd (straight %.0f), %.1f s of work; level %s" % (name, how, moved, straight, time.time() - t, (s[0], s[len(s)//2], s[-1], len(s)) if s else "never said"))
    assert how == "there" and straight * 0.95 - reach <= moved <= longest, (name, how, moved)
    return s
# Goldshire to Stormwind's flight master goes round by the gate (the places are the ones of Shortest Path Forever's own path_spec.lua)
s = go("Goldshire to Stormwind", (-9459, 43), (-8840.56, 489.7), 1350)
s = go("Northshire to Goldshire", (-8914, -135), (-9459, 43), 800)
# Undercity: from the Magic Quarter down to the canal below its ramp, and back up
s = go("Undercity, down to the canal", (1773.47, 61.121, -46.321), (1747.3, 107.5), 400)
s2 = go("Undercity, up again", (1747.3, 107.5, -62), (1773.47, 61.121), 400)
print("PATHS TEST PASSED")

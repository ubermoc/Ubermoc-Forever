#!/usr/bin/env python3
"""Tests the quest trail on the REAL walking maps (Ubermoc-Forever-Paths) in Lua 5.1, the game's Lua, offline. Must end with PATHS TEST PASSED.
Whole journeys with a boat, a zeppelin, the tram and a portal too (Crossing.lua). What is faked: the game's functions, the ride itself, the clock, and the base64 and zlib of C_EncodingUtil (Python's). The maps, the search and QuestTrail.lua are real."""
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
C_Map = { GetWorldPosFromMapPos = function(m, p) return GOALCONT or ME.cont, CreateVector2D((p.x - 0.5) * 100000, (p.y - 0.5) * 100000) end,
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
load(A + "/Ways.lua", G.UbermocForever)
load(A + "/QuestTrail.lua", G.UbermocForever)
load(A + "/Crossing.lua", G.UbermocForever)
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
    TILT = {}
    for i = 1, most or 6000 do
        TIME = TIME + 0.25
        r = T.guide(stop, here()); frames()
        r = T.guide(stop, here())
        local gx, gy = (stop.x - 0.5) * 100000, (stop.y - 0.5) * 100000
        local flat = math.sqrt((gx - ME.x) ^ 2 + (gy - ME.y) ^ 2)
        if r and r.level then said[#said + 1] = r.level end
        if r and r.bearing and r.slope then TILT[#TILT + 1] = math.deg(math.max(-math.rad(20), math.min(math.rad(45), r.slope))) end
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
    global tilt; tilt = list(G.TILT.values()); print("   tilt: " + " ".join("%d" % v for v in tilt[::max(1, len(tilt) // 40)]))
    assert how == "there" and straight * 0.95 - reach <= moved <= longest, (name, how, moved)
    return s
# Goldshire to Stormwind's flight master goes round by the gate (the places are the ones of Shortest Path Forever's own path_spec.lua)
s = go("Goldshire to Stormwind", (-9459, 43), (-8840.56, 489.7), 1350)
s = go("Northshire to Goldshire", (-8914, -135), (-9459, 43), 800)
# into Northshire through its gate, not up the face beside it (1.4.29)
s = go("Goldshire to Northshire", (-9459, 43), (-8914, -135), 850)
TOP = "(function() local z = 0; for _, p in ipairs(T.current().points) do z = math.max(z, p.z or 0) end return z end)()"
assert L.eval("#T.current().climbs") == 0 and L.eval(TOP) < 95, L.eval(TOP)      # the hill is 107 high
L.execute("ARROW.roads = false")
s = go("Goldshire to Northshire across country", (-9459, 43), (-8914, -135), 850)
assert L.eval("#T.current().climbs") == 0 and L.eval(TOP) < 95, L.eval(TOP)
L.execute("ARROW.roads = true")
# Something the maps do not know stands across the road: you run against it, the arrow leads you round it, and the next trip
# goes round it from the start. When it is gone and you walk through, it is forgotten (Ways.lua, 1.4.30).
L.execute("""
W, FACE = UbermocForever.Ways, 0
UbermocForever.QuestArrow.facing = function() return FACE end
function walled(a, b, wall, most)
    local stop, held, moved = stopAt(b[1], b[2]), 0, 0
    T.forget(); ME.x, ME.y = a[1], a[2]
    GetUnitSpeed = function() return 7 end
    for i = 1, 3000 do
        TIME = TIME + 0.1
        frames()
        local r = T.guide(stop, here())
        if math.sqrt((b[1] - ME.x) ^ 2 + (b[2] - ME.y) ^ 2) < 8 then GetUnitSpeed = nil; return "there", held * 0.1, moved end
        if r and r.bearing then
            FACE = r.bearing
            local x, y = ME.x + 0.7 * math.cos(FACE), ME.y + 0.7 * math.sin(FACE)
            local function hits(px, py)
                for _, o in ipairs(wall and (FENCE or { { 0, 0 } }) or {}) do
                    local ox, oy = wall[1] + o[1], wall[2] + o[2]
                    if (px - ox) ^ 2 + (py - oy) ^ 2 < WALL ^ 2 then return ox, oy end
                end
            end
            local ox, oy = hits(x, y)
            if ox then
                -- along the obstacle, as in the game: only the part of the step that does not go into it
                local nx, ny = ME.x - ox, ME.y - oy
                local n = math.sqrt(nx * nx + ny * ny)
                local along = (-ny * math.cos(FACE) + nx * math.sin(FACE)) / n * 0.7
                x, y = ME.x - ny / n * along, ME.y + nx / n * along
                local out = math.max(1, (WALL + 0.01) / math.sqrt((x - ox) ^ 2 + (y - oy) ^ 2))
                x, y = ox + (x - ox) * out, oy + (y - oy) * out
                if math.abs(along) < 0.1 or hits(x, y) then held = held + 1 else ME.x, ME.y, moved = x, y, moved + math.abs(along) end
            else ME.x, ME.y, moved = x, y, moved + 0.7 end
        end
    end
    GetUnitSpeed = nil
    return "lost", held * 0.1, moved
end""")
a, b = L.table(-9459, 43), L.table(-8914, -135)
G.walled(a, b, None)
assert L.eval("W.count()")[0] == 0       # nothing is learned on a free road
mid = L.eval("(function() local p, best = T.current().points; for _, q in ipairs(p) do if q.x > -9200 and not best then best = q end end return { best.x, best.y } end)()")
for wide in (3, 7.5, 12):
    L.execute("DBT.ways = nil; WALL = %f" % wide)
    first, again, third = [G.walled(a, b, mid) for _ in range(3)]
    print("something %d yd wide on the road: held %.1f s and %.0f yd, the next times %.1f s and %.1f s; places learned %s" % (wide * 2, first[1], first[2], again[1], third[1], L.eval("W.count()")))
    assert first[0] == again[0] == third[0] == "there" and first[1] < 16 and first[2] < 900 and third[1] < 5, (first, again, third)
# a fence of 45 yards: posts side by side, with nothing to slide along
L.execute("DBT.ways = nil; WALL = 4.5; FENCE = {}; for k = -3, 3 do FENCE[#FENCE + 1] = { 0, k * 6 } end")
first, again, third = [G.walled(a, b, mid) for _ in range(3)]
print("a fence of 45 yd: held %.1f s and %.0f yd, the next times %.1f s and %.1f s; places learned %s" % (first[1], first[2], again[1], third[1], L.eval("W.count()")))
assert first[0] == again[0] == third[0] == "there" and 2 <= first[1] < 30 and first[2] < 1000 and third[1] < 10, (first, again, third)
L.execute("FENCE = nil")
L.execute("DBT.ways = nil")
# Undercity: from the Magic Quarter down to the canal below its ramp, and back up
s = go("Undercity, down to the canal", (1773.47, 61.121, -46.321), (1747.3, 107.5), 400)
assert min(tilt) < -19 and max(tilt) < 10, tilt      # the arrow tilts down the ramp
s2 = go("Undercity, up again", (1747.3, 107.5, -62), (1773.47, 61.121), 400)
assert max(tilt) > 30 and min(tilt) > -10, tilt      # and up it
# Journeys: to the dock on foot, across, and on from the other side. The boat is faked: it takes you straight across at 30 yards a second.
L.execute("""
X = UbermocForever.Crossing
UbermocForever.QuestGuide.invalidate = function() end
UbermocForever.QuestGuide.world = function(_, x, y) return GOALCONT or ME.cont, (x - 0.5) * 100000, (y - 0.5) * 100000 end
SIDE, SPEED = "Alliance", 0
function UnitFactionGroup() return SIDE end
function UnitRace() return "Human", "Human", 1 end
function GetUnitSpeed() return SPEED end
function journey(cont, stop, step)
    local log, last, moved = {}, nil, 0
    local function say(s) if s ~= last then log[#log + 1] = s; last = s end end
    for i = 1, 12000 do
        TIME = TIME + step / 7
        local leg = X.guide(stop, here())
        if leg and leg.riding then return table.concat(log, " > ") .. " > aboard while still walking", moved end
        local goal = leg and leg.stop or stop
        local r = T.guide(goal, here()); frames(); r = T.guide(goal, here())
        say(leg and leg.label or "walk")
        local g = goal.world or { x = (stop.x - 0.5) * 100000, y = (stop.y - 0.5) * 100000 }
        local flat = math.sqrt((g.x - ME.x) ^ 2 + (g.y - ME.y) ^ 2)
        if not leg and flat < 8 then return table.concat(log, " > "), moved end
        local first = leg and X.first(stop, here())
        if leg and flat < 6 and (first.kind == "portal" or first.kind == "tram" or first.kind == "flight") then
            ME.cont, ME.x, ME.y = first.to.cont, first.to.x, first.to.y; T.forget(); UbermocForever.Paths.Floor.Forget()
        elseif leg and (flat < 6 or leg.label:find("^Wait") and not (r and r.bearing and r.yards > 3)) then
            -- on board: you stand still and the boat moves
            local a, b = first.from, first.to
            SPEED = 0
            ME.x, ME.y = a.ship.x, a.ship.y
            for k = 1, 5 do TIME = TIME + 1; X.guide(stop, here()) end
            local n = 40
            for k = 1, n do
                TIME = TIME + 1
                if k <= n / 2 then ME.x, ME.y = a.ship.x + 30 * k, a.ship.y + 5 * k
                else ME.cont, ME.x, ME.y = b.cont, b.ship.x + 30 * (n - k), b.ship.y + 5 * (n - k) end
                local now = X.guide(stop, here())
                say(now and now.label or "walk")
            end
            ME.x, ME.y = b.x, b.y
            T.forget(); UbermocForever.Paths.Floor.Forget()
        elseif r and r.bearing then
            SPEED = 7
            ME.x, ME.y, moved = ME.x + step * math.cos(r.bearing), ME.y + step * math.sin(r.bearing), moved + step
        else SPEED = 0 end
    end
    return table.concat(log, " > ") .. " > lost", moved
end
""")
def trip(name, side, a, b, want):
    L.execute("T.forget(); X.forget(); UbermocForever.Paths.Floor.Forget(); SIDE = '%s'; ME.cont, ME.x, ME.y = %d, %f, %f; GOALCONT = %d" % ((side,) + a + (b[0],)))
    L.execute("FALLING = false")
    how, moved = G.journey(a[0], G.stopAt(b[1], b[2]), 2)
    print("%s: %s (%.0f yd on foot)" % (name, how, moved))
    assert how == want, (name, how)
trip("Stormwind to Darkshore", "Alliance", (0, -8840, 489), (1, 6430, 480), "Boat to Auberdine > Wait here: boat to Auberdine > On the boat to Auberdine > walk")
trip("Ironforge to Goldshire", "Alliance", (0, -4980, -880), (0, -9459, 43), "Deeprun Tram to Stormwind > walk")
trip("Darkshore to Dolanaar", "Alliance", (1, 6430, 480), (1, 9856, 960), "Boat to Rut'theran Village > Wait here: boat to Rut'theran Village > On the boat to Rut'theran Village > Portal to Darnassus > walk")
trip("Brill to Durotar", "Horde", (0, 2260, 290), (1, 1430, -4400), "Zeppelin to Orgrimmar > Wait here: zeppelin to Orgrimmar > On the zeppelin to Orgrimmar > walk")
trip("Orgrimmar to Grom'gol", "Horde", (1, 1430, -4400), (0, -12390, 170), "Zeppelin to Grom'gol > Wait here: zeppelin to Grom'gol > On the zeppelin to Grom'gol > walk")
trip("Theramore to Darkshore", "Alliance", (1, -3730, -4420), (1, 6430, 480), "Boat to Menethil Harbor > Wait here: boat to Menethil Harbor > On the boat to Menethil Harbor > Boat to Auberdine > Wait here: boat to Auberdine > On the boat to Auberdine > walk")
trip("Goldshire to Northshire", "Alliance", (0, -9459, 43), (0, -8914, -135), "walk")
trip("Goldshire to Westfall", "Alliance", (0, -9459, 43), (0, -10628, 1037), "walk")
# Flights, on the real lines and times: only what the character has found, and the cost of the choice with every point of a side found
L.execute("""
KNOWN = {}
UbermocForever.FlightPaths = { version = 1, known = function() return KNOWN end }
function know(...) KNOWN = {}; for _, id in ipairs({ ... }) do KNOWN[id] = true end UbermocForever.FlightPaths.version = UbermocForever.FlightPaths.version + 1 end
""")
trip("Stormwind to Darkshire, no flights found", "Alliance", (0, -8913, 554), (0, -10515, -1200), "walk")
L.execute("know(2, 4, 12)")
trip("Stormwind to Darkshire", "Alliance", (0, -8913, 554), (0, -10515, -1200), "Fly to Darkshire > Talk to the flight master: fly to Darkshire > walk")
# One quest in two places (the author's report): the goretusks over the border are nearer to Stormwind, those beside Sentinel Hill's master sooner
L.execute("know(2, 4, 6)")
r = L.eval("""(function()
    ME.cont, ME.x, ME.y, GOALCONT = 0, -8932, 425, 0
    X.forget()
    local out = {}
    local border, hill = stopAt(-9689, 972), stopAt(-10545, 952)
    local function pick(points)
        X.forget()
        local pt, by = X.sooner(here(), points, border)
        out[#out + 1] = pt == hill and "hill by " .. by.kind .. " to " .. by.to.name or pt == border and "border" or "nearest"
    end
    pick({ border, hill })
    pick({ border })
    know(2, 6); pick({ border, hill })                          -- Sentinel Hill's flight point not found
    know(2, 4, 6)
    ME.x, ME.y = -9500, 700; pick({ border, hill })             -- nearly there: on foot
    return table.concat(out, ", ")
end)()""")
print("one quest in two places, from Stormwind:", r)
assert r == "hill by flight to Sentinel Hill, nearest, nearest, nearest", r
# Beside the gryphon you fly to all of Westfall, and it does not go back and forth; from the gate the near side of it is walked to (the author's report, 1.4.126)
r = L.eval("""(function()
    local out = {}
    for _, me in ipairs({ { -8833, 479 }, { -9060, 420 } }) do
        for _, g in ipairs({ { -9689, 972 }, { -9900, 1300 }, { -10628, 1037 } }) do
            T.forget(); X.forget(); ME.cont, ME.x, ME.y, GOALCONT = 0, me[1], me[2], 0
            local stop, last, changes = stopAt(g[1], g[2]), nil, 0
            for i = 1, 150 do
                TIME = TIME + 0.1; frames()
                local a = X.first(stop, here())
                local now = a and a.kind or "walk"
                T.guide(a and { map = "dock", x = a.from.x, y = a.from.y, world = { map = 0, x = a.from.x, y = a.from.y, z = a.from.z } } or stop, here())
                if last and now ~= last then changes = changes + 1 end
                last = now
            end
            out[#out + 1] = last .. (changes > 1 and " after " .. changes or "")
        end
    end
    return table.concat(out, ", ")
end)()""")
print("Stormwind to Westfall, beside the gryphon and from the gate:", r)
assert r == "flight, flight, flight, walk, walk, flight", r
L.execute("know(2, 4, 12)")
trip("Goldshire to Northshire, flights found", "Alliance", (0, -9459, 43), (0, -8914, -135), "walk")
L.execute("for id in pairs(UbermocForever.Paths.TaxiNodes) do KNOWN[id] = true end UbermocForever.FlightPaths.version = 99")
trip("Stormwind to Southshore", "Alliance", (0, -8913, 554), (0, -800, -540), "Deeprun Tram to Ironforge > Fly to Southshore > Talk to the flight master: fly to Southshore > walk")
trip("Stormwind to Astranaar", "Alliance", (0, -8913, 554), (1, 2750, -400), "Boat to Auberdine > Wait here: boat to Auberdine > On the boat to Auberdine > Fly to Astranaar > Talk to the flight master: fly to Astranaar > walk")
cost = L.eval("""(function()
    ME.cont, ME.x, ME.y, GOALCONT = 0, -8840, 489, 0
    local stop, worst, t0 = stopAt(-10515, -1200), 0, clock_ms()
    for i = 1, 50 do TIME = TIME + 1; local a = clock_ms(); X.first(stop, here()); worst = math.max(worst, clock_ms() - a) end
    return ("%.2f ms each, %.2f ms at worst"):format((clock_ms() - t0) / 50, worst)
end)()""")
print("the choice with every flight point found:", cost)
# The Hearthstone, by the real ways: out of Stormwind it is twice the straight line (the author's report, 1.4.70)
L.execute("""
function GetBindLocation() return "Inn" end
C_Item = { GetItemCount = function() return 1 end, GetItemCooldown = function() return 0, 0, true end }
function offered(cont, x, y, ix, iy, gx, gy)
    T.forget(); X.forget(); KNOWN = {}; UbermocForever.FlightPaths.version = UbermocForever.FlightPaths.version + 1
    ME.cont, ME.x, ME.y, GOALCONT = cont, x, y, cont
    UbermocForever.DB().hearthPlaces = { g = { name = "Inn", cont = cont, x = ix, y = iy } }
    local stop, said = stopAt(gx, gy), nil
    for i = 1, 200 do TIME = TIME + 0.1; frames(); T.guide(stop, here()); said = X.offer(stop, here()) end
    return tostring(said)
end
""")
farley, allison = (-9464.3, 16.7), (-8868.0, 673.2)
for name, me, inn, goal, want in (
        ("the Mage Quarter to Deputy Rainer, inn in Goldshire", (-8932.7, 976.0), farley, (-9663.9, 695.3), "Or use your Hearthstone to Inn: about 2 min instead of 3"),
        ("Goldshire to the Mage Quarter, inn in Stormwind", (-9460.3, 88.0), allison, (-8982.6, 1041.7), "Or use your Hearthstone to Inn: about 2 min instead of 3"),
        ("Goldshire to Northshire, inn in Goldshire", (-9459, 43), farley, (-8914, -135), "nil")):
    got = G.offered(0, *me, *inn, *goal)
    print("Hearthstone,", name + ":", got)
    assert got == want, (name, got)
print("PATHS TEST PASSED")

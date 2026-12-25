----------------------------------------------------------------------
-- Ubermoc Forever: boats, zeppelins, the Deeprun Tram and the Darnassus portal (UF.Crossing), 1.4.14. When the quest arrow's stop lies across
-- the water, or a ride gets you there much sooner than walking, the arrow leads to the dock instead, says what to take, and goes on from the
-- other side. More than one ride in a row is fine.
-- The docks, lines and times are Shortest Path Forever's (cjber, GPL-3.0-or-later), in the folder Ubermoc-Forever-Paths (Data\\Routes.lua,
-- Transports.lua, Portals.lua). When a boat comes is not known here: half its round is counted as waiting.
-- Walks are estimated for the choice (a straight line and a bit); the way to the dock itself is QuestTrail.lua's.
-- Positions are world yards, x to the north and y to the west. Display only: nothing here clicks, uses or targets.
----------------------------------------------------------------------
local _, UF = ...
local C = {}
UF.Crossing = C

C.WALK = 7             -- yards a second on foot
C.DETOUR = 1.3         -- a way on foot is about this much longer than the straight line
C.SAVES = 60           -- seconds a ride must save before it is taken where you could walk too
C.HERE = 20            -- yards: this close to the spot at the dock you are there
C.DOCK = 60            -- yards from where the boat lies: on it, or beside it
C.LOOK = 1             -- seconds between two looks at how you move
C.KEEP = 0.5           -- seconds the rides worked out from where you stand are kept
C.GROUND = 4           -- looks in a row on firm ground before a ride counts as over

-- what the places are called (the lines and spots come without names)
C.NAMES = { "Ratchet", "Booty Bay", "Grom'gol", "Orgrimmar", "Menethil Harbor", "Theramore", "Rut'theran Village", "Auberdine", "Menethil Harbor",
    "Auberdine", "Grom'gol", "Undercity", "Orgrimmar", "Undercity", "Feathermoon Stronghold", "the Feralas coast", "Southshore", "Steamwheedle Port",
    "Powderfuse Port", "Dalaran", "Zephras Isle", "Mulgore", "Zephras Isle", "Auberdine", "Stormwind Harbor", [1101] = "Ironforge", [1102] = "Stormwind" }
-- The platforms of the zeppelin towers, looked up on the walking maps: the data has only the zeppelin's own place there, 17 yards higher, and one
-- spot that is not on the tower.
C.SPOTS = { [3] = { x = -12445, y = 222, z = 32 }, [4] = { x = 1350, y = -4635, z = 54 }, [11] = { x = -12406.9, y = 211.8, z = 32 },
    [12] = { x = 2062.6, y = 235.3, z = 100 }, [13] = { x = 1318.1, y = -4658, z = 54 }, [14] = { x = 2062.4, y = 293, z = 98 } }
-- not marked in the data: these lie in a city of one side
C.SIDE = { ["Portal to Rut'theran Village"] = "Alliance", ["Portal to Darnassus"] = "Alliance", tram = "Alliance" }

local function cfg()
    local a = UF.QuestArrow.cfg()
    if a.cross == nil then a.cross = true end
    return a
end
function C.enabled() return cfg().cross end
function C.toggle()
    local a = cfg()
    a.cross = not a.cross
    C.forget()
    UF.QuestGuide.invalidate()
end

-- Ground you cannot leave on foot, though the continent goes on: Teldrassil's top, the village at its foot, Feathermoon's island.
function C.region(cont, x, y)
    if cont == 1 then
        if y > 0 and x > 8950 then return "Teldrassil" end
        if y > 0 and x > 8350 then return "Rut'theran" end
        if y > 2900 and x > -4900 and x < -3900 then return "Feathermoon" end
    end
    return cont
end
local function far(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
local function walk(a, b)
    if a.region ~= b.region then return math.huge end
    return far(a, b) * C.DETOUR / C.WALK
end

---------------------------------------------------------------- the lines
-- one entry for each way: { from, to, kind, secs = waiting and riding, side }; a place: { cont, x, y, z, region, name, ship = where it lies }
local function spot(cont, x, y, z, name, ship)
    return { cont = cont, x = x, y = y, z = z, region = C.region(cont, x, y), name = name, ship = ship or { x = x, y = y } }
end
local links, linksOf
function C.links()
    local P = UF.QuestTrail.paths()
    if not (P and P.Docks and P.Routes) then return nil end
    if links and linksOf == P then return links end
    links, linksOf = {}, P
    local places = {}
    local function place(id)
        if not places[id] then
            local d = P.Docks[id]
            local at = d.pin or d                                   -- the tram's platforms are places of their own: its doors in the cities
            local w = C.SPOTS[id] or d.walk or at
            places[id] = spot(at.map, w.x, w.y, w.z, C.NAMES[id] or "the other side", { x = at.x, y = at.y })
        end
        return places[id]
    end
    for _, r in pairs(P.Routes) do
        if r.kind ~= "lift" then
            for _, a in ipairs(r.stops) do
                for _, b in ipairs(r.stops) do
                    if a ~= b then
                        links[#links + 1] = { from = place(a.dock), to = place(b.dock), kind = r.kind, side = r.faction or C.SIDE[r.kind],
                            secs = (r.period / 2 + (b.arrive - a.depart) % r.period) / 1000, period = r.period / 1000 }
                    end
                end
            end
        end
    end
    for _, p in ipairs(P.Portals or {}) do
        if p.kind == "portal" then
            local from, to = p.from, p.to
            links[#links + 1] = { from = spot(from.map, from.x, from.y, from.z, "the portal"), to = spot(to.map, to.x, to.y, to.z, (p.name:gsub("^Portal to ", ""))),
                kind = "portal", side = p.faction or C.SIDE[p.name], race = p.raceID, secs = p.seconds, period = 0 }
        end
    end
    return links
end

---------------------------------------------------------------- the choice
-- For every line: how soon you can be at its other end from where you stand, and the first ride of the way there.
local field, fieldAt
local function reach(here)
    local t = GetTime()
    if field and field.cont == here.cont and t >= fieldAt and t - fieldAt < C.KEEP then return field end
    local all = C.links()
    if not all then return nil end
    local side = UnitFactionGroup and UnitFactionGroup("player")
    local race = UnitRace and select(3, UnitRace("player"))
    local me = { x = here.wx, y = here.wy, region = C.region(here.cont, here.wx, here.wy) }
    local f = { cont = here.cont, me = me }
    for _, l in ipairs(all) do
        if (not l.side or l.side == side) and (not l.race or l.race == race) then
            f[#f + 1] = { link = l, first = l, secs = walk(me, l.from) + l.secs }
        end
    end
    local changed = true
    while changed do
        changed = false
        for _, a in ipairs(f) do
            for _, b in ipairs(f) do
                local s = a.secs + walk(a.link.to, b.link.from) + b.link.secs
                if s < b.secs - 0.001 then b.secs, b.first, changed = s, a.first, true end
            end
        end
    end
    field, fieldAt = f, t
    return f
end
-- the soonest way to a place with rides: seconds, the first ride
local function ride(f, goal)
    local best, first = math.huge, nil
    for _, e in ipairs(f) do
        local s = e.secs + walk(e.link.to, goal)
        if s < best then best, first = s, e.first end
    end
    return best, first
end
local function goalOf(stop)
    local cont, x, y = UF.QuestGuide.world(stop.map, stop.x, stop.y)
    return cont and { x = x, y = y, region = C.region(cont, x, y) } or nil
end

-- the ride to take now on the way to `stop`, or nil: walk
function C.first(stop, here)
    local goal = C.enabled() and stop and here and goalOf(stop)
    local f = goal and reach(here)
    if not f then return nil end
    local secs, first = ride(f, goal)
    if first and secs + C.SAVES < walk(f.me, goal) then return first end
end

-- for QuestGuide.lua, when nothing of `points` is on your continent: the one you can be at first, or nil
function C.across(here, points)
    if not (C.enabled() and here and points and #points > 0) then return nil end
    local f = reach(here)
    if not f then return nil end
    local best, bestSecs = nil, math.huge
    for _, pt in ipairs(points) do
        local goal = goalOf(pt)
        if goal then
            local secs = ride(f, goal)
            if secs < bestSecs then best, bestSecs = pt, secs end
        end
    end
    return best
end

---------------------------------------------------------------- in the tram's tunnel
-- The game gives no position in there (Forever++ found the same, CHANGELOG.md), so there is no direction to show: only which end to ride to.
C.TRAM = 369           -- the tunnel's own map
function C.inTram() return GetInstanceInfo ~= nil and select(8, GetInstanceInfo()) == C.TRAM end
local tramFor, tramEnd = nil, nil
-- "Take the tram to Ironforge": the end that `stop` is sooner reached from; nil when that is not known or this is switched off
function C.tram(stop)
    if not (C.enabled() and stop) then return nil end
    if tramFor ~= stop then
        local goal, all, best = goalOf(stop), C.links(), math.huge
        if not (goal and all) then return nil end
        tramFor, tramEnd = stop, nil
        for _, l in ipairs(all) do
            if l.kind == "tram" then
                field = nil                               -- what was worked out from another place
                local f = reach({ cont = l.to.cont, wx = l.to.x, wy = l.to.y })
                local secs = f and math.min(walk(l.to, goal), (ride(f, goal))) or math.huge
                if secs < best then best, tramEnd = secs, l.to.name end
            end
        end
        field = nil
    end
    return tramEnd and "Take the tram to " .. tramEnd or nil
end

---------------------------------------------------------------- on board
-- The game does not say that you are on a boat. You are when you left the dock without walking: you stand still, and your place moves.
local on = {}            -- link: the ride you are at or on; aboard; at = since when; x, y, seen: the last look; moved, ground: looks in a row
C.on = on                -- for the offline test
function C.forget()
    for k in pairs(on) do on[k] = nil end
    field = nil
end
local function speed()
    local v = GetUnitSpeed and GetUnitSpeed("player")
    if type(v) ~= "number" or (issecretvalue and issecretvalue(v)) then return 0 end
    return v
end
function C.watch(link, here)
    local t = GetTime()
    if UnitOnTaxi and UnitOnTaxi("player") then C.forget(); return end
    local me = { x = here.wx, y = here.wy }
    if link and not on.aboard and link.kind ~= "portal" and link.kind ~= "tram" and link.from.cont == here.cont and far(me, link.from.ship) < C.DOCK then
        if on.link ~= link then on.moved, on.seen = 0, nil end
        on.link, on.at = link, t
    end
    if not on.link then return end
    if on.aboard and here.cont == on.link.to.cont and far(me, on.link.to.ship) < C.DOCK or t - on.at > on.link.period then C.forget(); return end
    if on.seen and t - on.seen < C.LOOK then return end
    local moved = on.seen and far(me, on) or 0
    local v = speed()
    -- firm ground: you stand and stay, or you walk just as far as your feet carry you
    local ground = on.seen and math.abs(moved - v * (t - on.seen)) < 2
    on.x, on.y, on.seen = me.x, me.y, t
    if ground then on.moved, on.ground = 0, (on.ground or 0) + 1 else on.ground = 0; if moved > 0 then on.moved = (on.moved or 0) + 1 end end
    if on.aboard then
        if on.ground >= C.GROUND then C.forget() end
    elseif v == 0 and on.moved >= 2 then on.aboard, on.at = true, t end
end

---------------------------------------------------------------- for the arrow
local KIND = { boat = "Boat", zeppelin = "Zeppelin", tram = "Deeprun Tram", portal = "Portal" }
-- { riding, label } on board; { stop, yards, bearing, label } on the way to a dock; nil: walk
function C.guide(stop, here)
    if not (C.enabled() and stop and here) then return nil end
    local sailed = on.aboard
    local link = not sailed and C.first(stop, here) or nil
    C.watch(link, here)
    if sailed and not on.aboard then link = C.first(stop, here) end        -- just arrived: is there another ride to take?
    if on.aboard then return { riding = true, label = "On the " .. on.link.kind .. " to " .. on.link.to.name } end
    if not link then return nil end
    local a = link.from
    if not link.stop then link.stop = { map = "dock", x = a.x, y = a.y, world = { map = a.cont, x = a.x, y = a.y, z = a.z } } end
    local dx, dy = a.x - here.wx, a.y - here.wy
    local yards = math.sqrt(dx * dx + dy * dy)
    local what = KIND[link.kind] .. " to " .. link.to.name
    local there = math.max(yards, UF.QuestTrail.left(link.stop)) < C.HERE and     -- at the foot of a tower there is still the stair
         link.kind ~= "portal" and link.kind ~= "tram" and not UF.QuestTrail.apart(link.stop, here)
    -- or you stand on the boat, which has only just cast off
    if there or on.link == link and yards < C.DOCK * 2 and speed() == 0 then what = "Wait here: " .. what:lower():sub(1, 1) .. what:sub(2) end
    return { stop = link.stop, yards = yards, bearing = UF.QuestGuide.bearing(dx, dy), label = what }
end

----------------------------------------------------------------------
-- Ubermoc Forever: the quest trail (UF.QuestTrail), 1.4.9. The way on foot to the quest arrow's stop: round the lake, through the gate and
-- up the stairs, not straight through the hill; along the roads and round the hills where that
-- is not much further (1.4.29). The arrow follows it, dots show it on the minimap and the world map, and near the stop the
-- arrow says whether it is above or below you.
-- The walking maps and the search are Shortest Path Forever's (cjber, GPL-3.0-or-later), in the folder Ubermoc-Forever-Paths, which the game
-- loads only when this asks for it. The search works in small slices, 2.5 ms a frame, and not in a fight; until it has an answer (or when
-- there is none) everything is as without it: the arrow points straight at the stop.
-- Your height is something the game does not tell. Floor.lua (theirs) works it out from the surfaces you walked over; while it cannot tell
-- two floors apart nothing is said about above and below.
-- Positions are world yards: x to the north, y to the west (QuestGuide.lua). Display only: nothing here clicks, uses or targets.
----------------------------------------------------------------------
local _, UF = ...
local T = {}
UF.QuestTrail = T

T.AHEAD = 12           -- yards: the arrow points at the trail this far in front of you
T.BEND = 0.82          -- a turn sharper than this (its cosine, 35 degrees) is a bend, and the arrow points no further than it
T.PASS = 2.5           -- a bend this close (yards) is behind you
T.CUT = 8              -- further than this from your piece of the trail, a later piece that is much closer is taken: you cut a corner
T.NEAR = 5             -- this close (yards) you are on the trail, and its height is yours
T.OFF = 25             -- further than this from the trail and a new one is searched
T.AGAIN = 4            -- seconds between two searches because you left the trail
T.SETTLE = 1           -- seconds a new stop must stay the stop before it is searched (the nearest of many moves about as you do)
T.RETRY = 30           -- seconds before a stop without a way is tried again
T.FLOOR_WAIT = 2       -- seconds the first search waits for the floor you are on
T.STEP = 0.25          -- seconds between two looks at the floor you are on
T.FLOOR = 4.5          -- yards: a height difference of less is the same floor
T.FLOOR_LATE = 1.5     -- seconds you must seem to be on another floor than the trail before that is believed
T.FALL = 3             -- seconds after a drop off a ledge in which it is not asked
T.LEVEL_MIN = 5        -- yards up or down before the arrow says so
T.LEVEL_NEAR = 80      -- and only this close to the stop
T.SLOPE_RUN = 15       -- yards of the trail ahead whose rise or drop tilts the arrow
T.SLOPE_FLAT = 1.5     -- yards up or down over that which are still flat (the maps know heights to 2 yards)
T.SLOPE_MORE = 1.5     -- the arrow tilts this much more than the ground does, so a hill can be seen
T.SLOPE_LONG, T.SLOPE_LONG_MORE = 35, 2.5      -- the same two for a gradual climb
T.SLOPE_GENTLE = math.rad(20)                  -- and no more than this from there: a stair further on tilts it fully once you are near

-- What going up is worth going round for. HILL and FACE are slopes (yards up for each yard on; 1 is 45 degrees, the game walks up to 50, and the maps
-- know heights to 2 yards), each with the yards up from which it counts and the yards of walking each yard up counts as.
T.HILL, T.HILL_MIN, T.HILL_COST = 0.6, 8, 8
T.FACE, T.FACE_MIN, T.FACE_COST = 1, 5, 40
T.CLIMB_COST = 8       -- a yard near a climb counts as this many while the next way is searched
T.ROUNDS = 5           -- searches for one way, at most
T.PATIENCE = 4         -- seconds after which no better way is searched for
T.QUIET = 0.4          -- seconds without a way before the arrow says that it is being worked out
T.OFFROAD = 1.5        -- a yard off the road counts as this many (the maps' roads are worked out for this number)

local function cfg()
    local a = UF.QuestArrow.cfg()
    if a.road == nil then a.road = true end
    if a.dots == nil then a.dots = true end
    if a.roads == nil then a.roads = true end
    return a
end
function T.enabled() return cfg().road end
function T.toggle() local a = cfg(); a.road = not a.road; if not a.road then T.forget() end end
function T.roadsOn() return cfg().roads end
function T.toggleRoads() local a = cfg(); a.roads = not a.roads; T.forget() end
function T.dotsOn() return cfg().dots end
function T.toggleDots() local a = cfg(); a.dots = not a.dots end

-- the floor you logged out on, per character (Floor.lua keeps it there for the first look after a login)
function T.charDB()
    local d, g = UF.DB(), UF.guid() or "?"
    d.trailFloor = d.trailFloor or {}
    d.trailFloor[g] = d.trailFloor[g] or {}
    return d.trailFloor[g]
end

---------------------------------------------------------------- the folder with the maps
local FOLDER, asked = "Ubermoc-Forever-Paths", false
function T.paths()
    if not UF.Paths and not asked and not InCombatLockdown() then
        asked = true
        local load = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
        local ok, loaded, why = UF.try("QuestTrail loads its maps", load, FOLDER)
        if not (ok and loaded) then T.why = "the folder " .. FOLDER .. " is missing or switched off (" .. tostring(why) .. ")" end
    end
    return UF.Paths
end

---------------------------------------------------------------- the trail
local function now() return GetTime() end
local route, job, jobKey       -- the trail walked now; the search under way and the stop it is for
local failed, goals = {}, {}   -- stop -> when it had no way; stop -> its place in the world
local wantKey, wantSince       -- the stop asked for last, and since when
local searchedAt, sampledAt = -math.huge, -math.huge
local waitSince                -- since when the arrow has no way and one is looked for

local function cancel()
    if job and UF.Paths then UF.Paths.Path.Cancel(job) end
    job, jobKey = nil, nil
end
function T.forget() cancel(); route, waitSince = nil, nil end
function T.current() return route end

local function keyOf(stop) return stop.map .. ":" .. stop.x .. ":" .. stop.y end
-- the stop in the world, with the height it stands at where that is known (a cave, a tower, a city under a city)
local function goalOf(P, stop, key)
    local g = goals[key]
    if g == nil then
        g = stop.world or P.WorldPoint(stop.map, stop.x, stop.y) or false      -- a dock (Crossing.lua) comes with its place
        if g and not stop.world then g.z = P.SpawnHeight(g.map, g.x, g.y, 12) or g.z end
        goals[key] = g
    end
    return g or nil
end

-- The shortest way goes over the hill beside Northshire's gate, up faces the game slides you off, where the road through the gate is 70 yards
-- further. So a way that was found is looked over, its climbs are made expensive, and it is searched again, until none is left or nothing new comes
-- of it; the best of those ways is taken. Down a hill is as good as any way. Returns the climbs (where, how wide, yards up) and what they cost.
function T.climbs(points, cont)
    local out, cost, i = {}, 0, 1
    while i < #points do
        local a, run, hit = points[i], 0, nil
        if a.z then
            for k = i + 1, #points do
                local b, c = points[k], points[k - 1]
                if not (b.z and c.z) or b.jump or c.jump or b.z <= c.z then break end
                run = run + math.sqrt((b.x - c.x) ^ 2 + (b.y - c.y) ^ 2)
                local up = b.z - a.z
                local face = up >= T.FACE_MIN and up > run * T.FACE
                if face and cont and UF.Ways.climbed(cont, (a.x + b.x) / 2, (a.y + b.y) / 2) then face = false end      -- you got up there
                if face or up >= T.HILL_MIN and up > run * T.HILL then
                    hit, cost = k, cost + up * (face and T.FACE_COST or T.HILL_COST)
                    out[#out + 1] = { x = (a.x + b.x) / 2, y = (a.y + b.y) / 2, r = run / 2 + 8, up = up, face = face }
                    break
                end
            end
        end
        i = hit or i + 1
    end
    return out, cost
end
-- adds what is new to the climbs already charged for; false when nothing is
function T.learn(known, climbs)
    local new = false
    for _, c in ipairs(climbs) do
        local old = false
        for _, k in ipairs(known) do if (c.x - k.x) ^ 2 + (c.y - k.y) ^ 2 < k.r * k.r / 4 then old = true end end
        if not old then known[#known + 1] = c; new = true end
    end
    return new
end

-- what the search charges for (the shape Path.lua asks for, Shortest Path Forever's Journey/Hazards.lua): places where you were held
-- before, climbs, and the ground off the roads
local costs = 0
function T.costs(known, list)
    costs = costs + 1
    local climbs = {}                                 -- its own copy: more are found later
    for _, c in ipairs(known) do climbs[#climbs + 1] = c end
    for _, c in ipairs(list) do climbs[#climbs + 1] = c end
    local h = { key = "ubf" .. (#climbs > 0 and costs or 0) }
    if cfg().roads then h.roads, h.roadFactor = true, T.OFFROAD end
    -- a climb costs the same all over; a place you were held at costs the most in its middle, so that from beside it the way leads away from it
    local function at(c, d2)
        if d2 >= c.r * c.r then return 1 end
        return c.cost and 1 + c.cost * (1 - math.sqrt(d2) / c.r) or T.CLIMB_COST
    end
    function h.Point(_, x, y)
        local most = 1
        for _, c in ipairs(climbs) do most = math.max(most, at(c, (c.x - x) ^ 2 + (c.y - y) ^ 2)) end
        return most
    end
    function h.Charged(_, x0, y0, x1, y1)
        for _, c in ipairs(climbs) do if c.x + c.r > x0 and c.x - c.r < x1 and c.y + c.r > y0 and c.y - c.r < y1 then return true end end
        return false
    end
    h.Near = h.Charged
    function h.Chord(_, ax, ay, bx, by)
        local dx, dy = bx - ax, by - ay
        local len2, most = dx * dx + dy * dy, 1
        for _, c in ipairs(climbs) do
            local t = len2 > 0 and math.max(0, math.min(1, ((c.x - ax) * dx + (c.y - ay) * dy) / len2)) or 0
            most = math.max(most, at(c, (ax + t * dx - c.x) ^ 2 + (ay + t * dy - c.y) ^ 2))
        end
        return most
    end
    return h
end

-- yards from each point to the end, along the trail
local function measure(points)
    local left = { [#points] = 0 }
    for i = #points - 1, 1, -1 do
        local a, b = points[i], points[i + 1]
        left[i] = left[i + 1] + math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
    end
    return left
end

local avoid = {}               -- the climbs found on the ways to the stop searched last: a new way to it starts with them
local function search(P, here, goal, key, bx, by)          -- bx, by: go back there first
    cancel()
    searchedAt = now()
    if avoid.key ~= key then avoid = { key = key } end
    local known = UF.Ways.round(here.cont, { x = here.wx, y = here.wy }, goal)      -- where you could not go on before
    local z = P.Floor.Height(here.cont, here.wx, here.wy)
    local from, best = { x = bx or here.wx, y = by or here.wy, z = z }, nil
    local function take()
        if route and route.points == best.points then return end
        T.version = (T.version or 0) + 1
        route = { points = best.points, left = best.left, key = key, goal = goal, at = 1, along = 0, version = T.version, climbs = best.climbs }
    end
    local function look(round)
        local mine
        mine = P.Path.Find(here.cont, from, goal, function(points, cost)
            if job ~= mine then return end
            job, jobKey = nil, nil
            if points and #points >= 2 then
                if bx then points[1].back = true; table.insert(points, 1, { x = here.wx, y = here.wy, z = z }) end
                local left, climbs, cost = measure(points), T.climbs(points, here.cont)
                cost = cost + left[1]
                if not best or cost < best.cost then best = { points = points, left = left, cost = cost, climbs = climbs } end
                if round < T.ROUNDS and now() - searchedAt < T.PATIENCE and T.learn(avoid, climbs) then
                    if round == 1 then T.why = nil; take() end         -- walked until there is a better one
                    look(round + 1)
                    return
                end
            end
            if not best then
                failed[key] = now()
                T.why = "no way on foot was found (" .. tostring(cost) .. ")"
                if route and route.key == key then route = nil end
                return
            end
            T.why = nil
            take()
        end, nil, T.costs(known, avoid), true)
        job, jobKey = mine, key
    end
    look(1)
end

-- how far along piece i of the trail you are (0-1), and yards from it
function T.on(points, i, x, y)
    local a, b = points[i], points[i + 1]
    local dx, dy = b.x - a.x, b.y - a.y
    local len2 = dx * dx + dy * dy
    local t = len2 > 0 and math.max(0, math.min(1, ((x - a.x) * dx + (y - a.y) * dy) / len2)) or 0
    return t, math.sqrt((a.x + t * dx - x) ^ 2 + (a.y + t * dy - y) ^ 2)
end
-- the height there, or nil; the two ends of a trail can be without one
function T.heightAt(points, i, t)
    local a, b = points[i].z or points[i + 1].z, points[i + 1].z or points[i].z
    return a and a + t * (b - a) or nil
end
-- is that place on another floor than yours? not known counts as no
function T.otherFloor(points, i, t, z)
    local h = T.heightAt(points, i, t)
    return z and h and math.abs(h - z) > T.FLOOR or false
end
-- the piece of the trail nearest to you, on your floor: its number, how far along it, yards from it
function T.nearest(points, x, y, z, from, to)
    local best, bestT, bestD
    for i = math.max(1, from), math.min(#points - 1, to) do
        local t, d = T.on(points, i, x, y)
        if (not bestD or d < bestD) and not T.otherFloor(points, i, t, z) then best, bestT, bestD = i, t, d end
    end
    return best, bestT, bestD
end

-- the point `yards` further along from piece i, and whether that is the end
function T.ahead(points, i, t, yards)
    while i < #points do
        local a, b = points[i], points[i + 1]
        local len = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        local rest = len * (1 - t)
        if rest >= yards and len > 0 then
            local u = t + yards / len
            return a.x + u * (b.x - a.x), a.y + u * (b.y - a.y), false
        end
        yards, i, t = yards - rest, i + 1, 0
    end
    local e = points[#points]
    return e.x, e.y, true
end

-- how much the trail rises (more than 0) or drops over the next `most` yards, and over how many yards that is; nil when no height is known
function T.rise(points, i, t, most)
    local from = T.heightAt(points, i, t)
    if not from then return nil end
    local run, to = 0, from
    while i < #points and run < most do
        local a, b = points[i], points[i + 1]
        local len = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        local rest = len * (1 - t)
        if run + rest > most then
            to, run = T.heightAt(points, i, t + (most - run) / len) or to, most
        else
            to, run, i, t = T.heightAt(points, i, 1) or to, run + rest, i + 1, 0
        end
    end
    return to - from, run
end
function T.tilt(dz, run, more)
    if math.abs(dz) <= T.SLOPE_FLAT then return 0 end
    dz = dz - (dz > 0 and T.SLOPE_FLAT or -T.SLOPE_FLAT)
    return math.atan2(dz, math.max(run, T.SLOPE_RUN / 2)) * (more or T.SLOPE_MORE)
end
-- The tilt of the arrow, in radians, up is more than 0. A stair or a ramp shows in the next yards; a gradual climb only over more of them, so
-- the steeper of the two is taken, but the next yards decide whether it is up or down.
function T.slope(points, i, t)
    local dz, run = T.rise(points, i, t, T.SLOPE_RUN)
    if not dz then return nil end
    local near = T.tilt(dz, run)
    dz, run = T.rise(points, i, t, T.SLOPE_LONG)
    local far = math.max(-T.SLOPE_GENTLE, math.min(T.SLOPE_GENTLE, T.tilt(dz, run, T.SLOPE_LONG_MORE)))
    return (near * far < 0 or math.abs(near) >= math.abs(far)) and near or far
end

-- where the arrow points: T.AHEAD yards on, or the next bend when that comes first, so it does not lead you through a corner
function T.aim(points, i, t)
    local a, b = points[i], points[i + 1]
    local yards = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2) * (1 - t)
    local way = math.atan2(b.y - a.y, b.x - a.x)
    local last = true
    for k = i + 1, #points - 1 do
        local c, d = points[k], points[k + 1]
        local more = math.sqrt((d.x - c.x) ^ 2 + (d.y - c.y) ^ 2)
        if yards >= T.AHEAD or more > 0 and math.cos(math.atan2(d.y - c.y, d.x - c.x) - way) < T.BEND then last = false break end
        yards = yards + more
    end
    local x, y = T.ahead(points, i, t, math.min(T.AHEAD, yards))
    return x, y, last and yards <= T.AHEAD
end

-- Where you are on the trail, kept in the route; false when you left it. You only move forward along it, one piece after the other: a stair
-- that winds and a way that turns back on itself pass close to pieces that are not your turn yet.
local function locate(r, x, y, z, now)
    local points, i = r.points, r.at
    local t, d = T.on(points, i, x, y)
    while i < #points - 1 do
        local joint = points[i + 1]
        local t2, d2 = T.on(points, i + 1, x, y)
        local close = math.sqrt((joint.x - x) ^ 2 + (joint.y - y) ^ 2) < T.PASS
        -- on your floor, or a stair that starts on it
        local mine = not T.otherFloor(points, i + 1, t2, z) or not T.otherFloor(points, i + 1, 0, z)
        if not (close or (d2 <= d and t2 > 0 and mine and not joint.back)) then break end      -- back means all the way back
        i, t, d = i + 1, t2, d2
        if joint.jump then r.fallen = now end                     -- the trail drops off a ledge here
    end
    if d > T.CUT then
        local i2, t2, d2 = T.nearest(points, x, y, z, i + 1, i + 8)
        if i2 and d2 < d / 2 then i, t, d = i2, t2, d2 end
    end
    -- Your floor is worked out, not told, and on a stair or off a ledge it can stay behind. When the trail changed height and your floor did
    -- not, the trail is right, as long as you are on it; when your floor changed and the trail did not, you left it.
    local wrong, trust = false, nil
    if not z then r.doubt = nil
    elseif T.otherFloor(points, i, t, z) then
        if now - (r.fallen or -math.huge) > T.FALL then
            r.doubt = r.doubt or now
            if now - r.doubt > T.FLOOR_LATE then
                if d < T.NEAR and math.abs(z - (r.agreed or z)) < T.FLOOR then trust = true else wrong = true end
            end
        end
    else r.doubt, r.agreed = nil, z end
    if d > T.OFF or wrong then
        i, t, d = T.nearest(points, x, y, z, 1, #points)
        if not i or d > T.OFF then return false end
        r.doubt, r.agreed = nil, z
    end
    r.at, r.along = i, t
    return true, d < T.NEAR and T.heightAt(points, i, t) or nil, trust
end

-- above (yards > 0) or below (yards < 0) you, or nil: the same level, too far away to matter, or not known
function T.levelOf(goalZ, myZ, flat)
    if not (goalZ and myZ and flat) or flat > T.LEVEL_NEAR then return nil end
    local dz = goalZ - myZ
    if math.abs(dz) < T.LEVEL_MIN or math.abs(dz) < flat / 4 then return nil end
    return dz
end
local function endHeight(r, goal) return goal.z or (r and r.points[#r.points].z) end

-- Is the way still being worked out? "search", or "fight" when that has to wait for the end of a fight; nil when there is one, or none to be had.
-- Said only after T.QUIET seconds: most ways are there sooner, and it should not flash up.
local function finding(key, t)
    if job == nil and failed[key] and t - failed[key] < T.RETRY then waitSince = nil; return nil end
    waitSince = waitSince or t
    if t - waitSince < T.QUIET then return nil end
    return InCombatLockdown() and "fight" or "search"
end
function T.waiting() return waitSince ~= nil end

-- For the arrow, twenty times a second: { bearing, yards, level, slope } along the trail to `stop`, or nil (point straight at it).
-- Without a bearing it points straight at the stop, and `finding` says whether a way is on its way.
function T.guide(stop, here)
    if not (T.enabled() and stop and here) then return nil end
    if UnitOnTaxi and UnitOnTaxi("player") then return nil end
    local P = T.paths()
    if not P and not asked and InCombatLockdown() then return { finding = "fight" } end      -- the maps are loaded after it
    if not (P and P.Path.HasData(here.cont)) then return nil end
    local key = keyOf(stop)
    local goal = goalOf(P, stop, key)
    if not goal or goal.map ~= here.cont then return nil end
    local x, y, t = here.wx, here.wy, now()
    if t - sampledAt >= T.STEP then
        sampledAt = t
        P.Floor.Sample(here.cont, x, y)
    end
    local z = P.Floor.Height(here.cont, x, y)
    if key ~= wantKey then wantKey, wantSince = key, t end

    local on, height, trust
    if route and route.goal.map == here.cont then on, height, trust = locate(route, x, y, z, t) end
    if on and trust then                                               -- the floor followed is put on the trail's
        P.Floor.Forget()
        P.charDB.floor = { map = here.cont, x = x, y = y, z = height, nav = P.NavVersion() }
        sampledAt, route.doubt, route.agreed = -math.huge, nil, height
    end
    if on and height then z = height end
    local mine = route and route.key == key
    if not (mine and on) and jobKey ~= key and not (failed[key] and t - failed[key] < T.RETRY) then
        local wait
        if mine then wait = t - searchedAt < T.AGAIN                  -- you left the trail
        else wait = route and t - wantSince < T.SETTLE end            -- another stop
        -- a search from the wrong floor finds the wrong way: the maps around you are read first (nil: not read yet)
        if not wait and P.Floor.Split(here.cont, x, y) == nil then wait = t - wantSince < T.FLOOR_WAIT end
        if not wait then search(P, here, goal, key) end
    end
    local flat = math.sqrt((goal.x - x) ^ 2 + (goal.y - y) ^ 2)
    local level = T.levelOf(endHeight(mine and route, goal), z, flat)
    if not (mine and on) then return { level = level, slope = level and T.tilt(level, flat), finding = finding(key, t) } end
    waitSince = nil
    local r = route
    local ax, ay, last = T.aim(r.points, r.at, r.along)
    local a, b = r.points[r.at], r.points[r.at + 1]
    local yards = r.left[r.at + 1] + (1 - r.along) * math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
    if last then                                                       -- the trail can end a few yards short of the stop
        if yards < 5 then ax, ay = goal.x, goal.y end
        yards = math.max(yards, flat)
    end
    local bearing = UF.QuestGuide.bearing(ax - x, ay - y)
    if UF.Ways.feed(here.cont, x, y, bearing, r, t) and jobKey ~= key then search(P, here, goal, key, UF.Ways.back(x, y)) end      -- blocked: round it
    return { bearing = bearing, yards = yards, level = level, slope = T.slope(r.points, r.at, r.along) }
end

-- the yards left on the trail to this stop, 0 when that is not the trail walked now
function T.left(stop)
    local r = route
    if not (r and r.key == keyOf(stop)) then return 0 end
    return r.left[r.at + 1] + (1 - r.along) * (r.left[r.at] - r.left[r.at + 1])
end

-- the yards on foot from a place { cont, x, y } to a stop, for the Hearthstone (Crossing.lua). nil when it is not known, and then true while it is
-- being looked for. It waits until the arrow has its own way, and every pair is looked for once.
local between = {}
function T.between(from, stop)
    local P = T.enabled() and UF.Paths
    if not (P and P.Path and P.Path.HasData(from.cont)) then return nil end
    local key = from.cont .. ":" .. from.x .. ":" .. from.y .. ">" .. keyOf(stop)
    local known = between[key]
    if known ~= nil then return known or nil end
    local goal = goalOf(P, stop, keyOf(stop))
    if not goal or goal.map ~= from.cont then return nil end
    if job or between.busy then return nil, true end
    between.busy = true
    P.Path.Find(from.cont, { x = from.x, y = from.y, z = P.SpawnHeight(from.cont, from.x, from.y, 12) }, goal, function(points)
        between.busy = nil
        between[key] = points and #points >= 2 and measure(points)[1] or false
    end, nil, T.costs({}, {}), true)
    return nil, true
end

-- Is this stop on another floor than you? QuestGuide.lua asks before it counts a stop as reached: standing under it is not there yet.
function T.apart(stop, here)
    local P = T.enabled() and UF.Paths
    local goal = P and stop and here and goals[keyOf(stop)]
    if not goal then return false end
    local mine = route and route.key == keyOf(stop) and route or nil
    return T.levelOf(endHeight(mine, goal), P.Floor.Height(here.cont, here.wx, here.wy), 0) ~= nil
end

---------------------------------------------------------------- the dots
-- Round gold dots with a black edge, from two of the game's own textures (a white square under the round portrait mask).
local function round(parent, layer, r, g, b)
    local d = parent:CreateTexture(nil, layer)
    d:SetTexture("Interface\\Buttons\\WHITE8x8")
    d:SetVertexColor(r, g, b)
    local mask = parent:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(d)
    d:AddMaskTexture(mask)
    return d
end
local function dot(pool, parent, i)
    local d = pool[i]
    if not d then
        d = round(parent, "OVERLAY", 1, 0.9, 0.1)
        d.edge = round(parent, "ARTWORK", 0, 0, 0)          -- a layer lower, so no edge covers the dot beside it
        d.edge:SetPoint("CENTER", d, "CENTER", 0, 0)
        pool[i] = d
    end
    return d
end
local function hideFrom(pool, n)
    for i = n, pool.shown or 0 do pool[i]:Hide(); pool[i].edge:Hide() end
    pool.shown = n - 1
end
local function put(pool, parent, i, x, y, size, corner, edge)
    local d = dot(pool, parent, i)
    d:ClearAllPoints()
    d:SetPoint("CENTER", parent, corner, x, y)
    d:SetSize(size, size)
    d.edge:SetSize(size + 2 * edge, size + 2 * edge)
    d:Show()
    d.edge:Show()
end

-- a point on the minimap: to the right and up from its middle, in shares of its radius. `turn` is the way you face when the minimap turns.
function T.onMinimap(dx, dy, radius, turn)
    local c, s = math.cos(turn), math.sin(turn)
    return (dx * s - dy * c) / radius, (dx * c + dy * s) / radius
end

T.MINI_GAP, T.MINI_SIZE, T.MINI_EDGE = 10, 5, 1.5        -- pixels between two dots on the minimap, their size and the width of their black edge
local mini, miniDots
local miniFor = {}          -- what the dots were last placed for: nothing of it changed, nothing is placed again
local function drawMinimap(r, here)
    if not (r and Minimap and C_Minimap and C_Minimap.GetViewRadius) then
        if miniDots then hideFrom(miniDots, 1) end
        miniFor.version = nil
        return
    end
    local radius = C_Minimap.GetViewRadius()
    if type(radius) ~= "number" or (issecretvalue and issecretvalue(radius)) or radius <= 0 then return end
    if not mini then
        mini, miniDots = CreateFrame("Frame", nil, Minimap), {}
        mini:SetAllPoints(Minimap)
        mini:EnableMouse(false)
    end
    local turn = GetCVar("rotateMinimap") == "1" and UF.QuestArrow.facing() or 0
    local square = _G.GetMinimapShape and _G.GetMinimapShape() == "SQUARE"      -- what addons that make it square answer to
    local half = Minimap:GetWidth() / 2
    local m = miniFor
    if m.version == r.version and m.at == r.at and m.along == r.along and m.x == here.wx and m.y == here.wy and m.radius == radius and m.turn == turn
        and m.square == square and m.half == half then return end
    m.version, m.at, m.along, m.x, m.y, m.radius, m.turn, m.square, m.half = r.version, r.at, r.along, here.wx, here.wy, radius, turn, square, half
    local gap, n = T.MINI_GAP * radius / half, 0
    local i, t = r.at, r.along
    local total = r.left[1]
    local walked = total - (r.left[i + 1] + (1 - t) * (r.left[i] - r.left[i + 1]))
    local first = gap - walked % gap                  -- dots stay where they are on the ground while you walk past them
    for k = 0, 40 do
        local px, py, last = T.ahead(r.points, i, t, first + k * gap)
        local u, v = T.onMinimap(px - here.wx, py - here.wy, radius, turn)
        local out
        if square then out = math.max(math.abs(u), math.abs(v)) > 0.95 else out = u * u + v * v > 0.9 end
        if not out then
            n = n + 1
            put(miniDots, mini, n, u * half, v * half, T.MINI_SIZE, "CENTER", T.MINI_EDGE)
        end
        if last then break end
    end
    hideFrom(miniDots, n + 1)
end

T.MAP_GAP, T.MAP_SIZE, T.MAP_EDGE, T.MAP_MOST = 20, 11, 2.5, 160    -- the same for the world map, in pixels of the screen, and the most dots there
local big, bigDots, bigFor = nil, nil, {}
local function onMap(cont, x, y, map)
    local id, pos = C_Map.GetMapPosFromWorldPos(cont, CreateVector2D(x, y), map)
    if id ~= map or not pos then return nil end
    if pos.GetXY then return pos:GetXY() end
    return pos.x, pos.y
end
-- The map's own order of layers: the pictures of the areas you have explored are a frame at level 2000 and up (Blizzard's
-- MapCanvas_PinFrameLevelsManager.lua, "PIN_FRAME_LEVEL_MAP_EXPLORATION"), so anything lower only shows where you have not been.
-- The dots go above those and the quest areas, and below the icons.
function T.mapLevel(map, canvas)
    local m = map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
    local level = m and m.GetValidFrameLevel and m:GetValidFrameLevel("PIN_FRAME_LEVEL_MAP_HIGHLIGHT")
    return type(level) == "number" and level or canvas:GetFrameLevel() + 2100
end
local function drawMap(r)
    local map = _G.WorldMapFrame
    if not (map and map:IsShown() and map.GetCanvas) then return end
    local canvas = map:GetCanvas()
    if not big then
        big, bigDots = CreateFrame("Frame", nil, canvas), {}
        big:SetAllPoints(canvas)
        big:EnableMouse(false)
    end
    if not r then hideFrom(bigDots, 1); bigFor.version = nil; return end
    local level = T.mapLevel(map, canvas)
    if big:GetFrameLevel() ~= level then big:SetFrameLevel(level) end
    local id, scale = map:GetMapID(), map:GetCanvasScale()
    local w, h = canvas:GetSize()
    if bigFor.version == r.version and bigFor.id == id and bigFor.scale == scale and bigFor.at == r.at then return end
    bigFor.version, bigFor.id, bigFor.scale, bigFor.at = r.version, id, scale, r.at
    local gap, size, n, carry = T.MAP_GAP / scale, T.MAP_SIZE / scale, 0, 0
    local lx, ly
    for i = r.at, #r.points do
        local p = r.points[i]
        local x, y = onMap(r.goal.map, p.x, p.y, id)
        if x then x, y = x * w, y * h end
        if x and lx then
            local len = math.sqrt((x - lx) ^ 2 + (y - ly) ^ 2)
            while carry <= len and len > 0 and n < T.MAP_MOST do
                local u = carry / len
                n = n + 1
                put(bigDots, big, n, lx + u * (x - lx), -(ly + u * (y - ly)), size, "TOPLEFT", T.MAP_EDGE / scale)
                carry = carry + gap
            end
            carry = carry - len
        end
        lx, ly = x, y
    end
    hideFrom(bigDots, n + 1)
end

-- after the arrow, at its pace; `stop` nil: nothing to show
function T.draw(stop, here)
    local r = route
    if not (r and stop and here and T.enabled() and T.dotsOn() and r.key == keyOf(stop) and r.goal.map == here.cont) then r = nil end
    drawMinimap(r, here)
    drawMap(r)
end

-- for /ubf arrow
function T.report()
    if not T.enabled() then UF.say("Quest trail: off"); return end
    local r = route
    if r then UF.say(("Quest trail: %d points, %.0f yd in all, you are at point %d, %d climbs"):format(#r.points, r.left[1], r.at, #r.climbs))
    else UF.say("Quest trail: " .. (job and "searching" or T.why or "none yet")) end
end

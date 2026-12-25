----------------------------------------------------------------------
-- Ubermoc Forever: the way learns from your walking (UF.Ways), 1.4.30. The walking maps are worked out from the game's files and have mistakes.
-- While you follow the arrow this notes, in the saved settings (DB.ways, for all your characters):
--   * where you could not go on: you run the way the arrow points and stay where you are for two seconds. The way is searched again round that
--     spot, now and on every later trip. Walk through it later and it is forgotten: it was a closed door, or you were held.
--   * a steep face you did get up: it is no longer treated as one the game slides you off.
-- It cannot add a way the maps do not have. Nothing is sent anywhere. Fed by QuestTrail.lua, which knows where you are; no timer of its own.
-- Positions are world yards, x to the north, y to the west.
----------------------------------------------------------------------
local _, UF = ...
local W = {}
UF.Ways = W

W.STEP = 0.5           -- seconds between two looks
W.HELD = 2             -- seconds of running on the spot before the way counts as blocked
W.SLOW = 0.3           -- less than this part of your running speed is staying where you are
W.TURN = math.cos(math.rad(50))      -- only while you face about where the arrow points
W.REACH = 4            -- yards in front of you: there the obstacle is
W.WIDE, W.MORE, W.WIDEST = 8, 4, 28      -- yards round it that are avoided; more each time you are held there again, up to the last
W.SAME = 6             -- two spots this close are one
W.PASSED = 2.5         -- this close to a spot you are walking through it
W.BACK = 12            -- yards you are led back the way you came, before the way round starts
W.COST = 60            -- a yard in its middle counts as this many more, less towards its edge
W.MAX = 400            -- spots kept for a continent; the oldest goes first
W.NEAR, W.MOST = 500, 60      -- a search is given the spots this far (yards) round the trip, and at most this many

function W.enabled() return UF.QuestArrow.cfg().learn ~= false end
function W.toggle() UF.QuestArrow.cfg().learn = not W.enabled(); UF.QuestTrail.forget() end

local function list(kind, cont, create)
    local d = UF.DB()
    if not d.ways then if not create then return nil end d.ways = {} end
    local k = d.ways[kind]
    if not k then if not create then return nil end k = {}; d.ways[kind] = k end
    if not k[cont] and create then k[cont] = {} end
    return k[cont]
end
local function find(l, x, y, r)
    for i, s in ipairs(l or {}) do if (s[1] - x) ^ 2 + (s[2] - y) ^ 2 < r * r then return i, s end end
end
-- adds a place, or counts it once more; true when it is new
function W.note(kind, cont, x, y)
    local l = list(kind, cont, true)
    local i, s = find(l, x, y, W.SAME)
    if s then s[3] = s[3] + 1; table.remove(l, i); l[#l + 1] = s; return false end
    if #l >= W.MAX then table.remove(l, 1) end
    l[#l + 1] = { math.floor(x + 0.5), math.floor(y + 0.5), 1 }
    return true
end
function W.count()
    local n, m = 0, 0
    local d = UF.DB().ways or {}
    for _, l in pairs(d.blocked or {}) do n = n + #l end
    for _, l in pairs(d.climbed or {}) do m = m + #l end
    return n, m
end
function W.clear() UF.DB().ways = nil; UF.QuestTrail.forget() end
function W.text()
    local n, m = W.count()
    return n + m == 0 and "Nothing yet" or n + m == 1 and "1 place" or ("%d places"):format(n + m)
end

-- the blocked places round a trip, as the search wants them
function W.round(cont, a, b)
    local out = {}
    if not W.enabled() then return out end
    local x0, x1 = math.min(a.x, b.x) - W.NEAR, math.max(a.x, b.x) + W.NEAR
    local y0, y1 = math.min(a.y, b.y) - W.NEAR, math.max(a.y, b.y) + W.NEAR
    local l = list("blocked", cont) or {}
    for i = #l, 1, -1 do
        local s = l[i]
        if #out < W.MOST and s[1] > x0 and s[1] < x1 and s[2] > y0 and s[2] < y1 then out[#out + 1] = { x = s[1], y = s[2], r = math.min(W.WIDEST, W.WIDE + W.MORE * (s[3] - 1)), cost = W.COST } end
    end
    return out
end
function W.climbed(cont, x, y) return W.enabled() and find(list("climbed", cont), x, y, W.WIDE) ~= nil end

local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local last                -- the look before: where and when, and how long you have been held
local steps = {}          -- where you came along, a place every 3 yards, the newest last
-- a place you came by, W.BACK yards off or as far as is known. The search starts there: from beside the obstacle it would start inside it, as the
-- squares of the maps are 8 yards wide.
function W.back(x, y)
    for i = #steps, 1, -1 do
        local s = steps[i]
        if i == 1 or (s.x - x) ^ 2 + (s.y - y) ^ 2 >= W.BACK ^ 2 then return s.x, s.y end
    end
end
-- Called while you are on the trail. bearing: where the arrow points. route: its climbs. Returns true when the way turned out blocked just now.
function W.feed(cont, x, y, bearing, route, now)
    if not W.enabled() then return false end
    if last and last.cont == cont and now - last.at < W.STEP then return false end
    local was = last
    last = { cont = cont, x = x, y = y, at = now, held = 0 }
    if not was or was.cont ~= cont or now - was.at > W.STEP * 3 then steps = {}; return false end
    local falling, riding = IsFalling and IsFalling(), UnitInVehicle and UnitInVehicle("player")
    if plain(falling) ~= falling or falling or plain(riding) ~= riding or riding then return false end
    local speed = GetUnitSpeed and plain((GetUnitSpeed("player"))) or 0
    if speed < 2 then return false end                                   -- standing, or held by a spell
    local moved = math.sqrt((x - was.x) ^ 2 + (y - was.y) ^ 2)
    if moved > speed * (now - was.at) * W.SLOW then
        local s = steps[#steps]
        if not s or (s.x - x) ^ 2 + (s.y - y) ^ 2 >= 9 then
            steps[#steps + 1] = { x = x, y = y }
            if #steps > 12 then table.remove(steps, 1) end
        end
        local l = list("blocked", cont)
        local i = find(l, x, y, W.PASSED)
        if i then table.remove(l, i) end
        for _, c in ipairs(route and route.climbs or {}) do
            if c.face and not c.done and (c.x - x) ^ 2 + (c.y - y) ^ 2 < W.PASSED ^ 2 then c.done = true; W.note("climbed", cont, c.x, c.y) end
        end
        return false
    end
    local face = UF.QuestArrow.facing()
    if not (face and bearing) or math.cos(face - bearing) < W.TURN then return false end
    last.held = was.held + now - was.at
    if last.held < W.HELD then return false end
    last.held = 0
    W.note("blocked", cont, x + W.REACH * math.cos(face), y + W.REACH * math.sin(face))
    return true
end

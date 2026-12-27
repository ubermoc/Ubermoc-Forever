----------------------------------------------------------------------
-- Ubermoc Forever: flights (1.4.63), boats, zeppelins, the Deeprun Tram and the Darnassus portal (UF.Crossing), 1.4.14. When the quest arrow's stop lies across
-- the water, or a ride gets you there much sooner than walking, the arrow leads to the dock instead, says what to take, and goes on from the
-- other side. More than one ride in a row is fine.
-- The docks, lines and times are Shortest Path Forever's (cjber, GPL-3.0-or-later), in the folder Ubermoc-Forever-Paths (Data\\Routes.lua,
-- Transports.lua, Portals.lua, Taxi.lua). When a boat comes is not known here: half its round is counted as waiting.
-- Walks are estimated for the choice (a straight line and a bit); the way to the dock itself is QuestTrail.lua's.
-- Your Hearthstone too (1.4.62): when it is ready and gets you there much sooner, the arrow says so below the way (C.offer). How the place of your
-- inn is learned, from binding and from landing, is after Shortest Path Forever's Transport/Teleports.lua.
-- Positions are world yards, x to the north and y to the west. Display only: nothing here clicks, uses or targets.
----------------------------------------------------------------------
local _, UF = ...
local C = {}
UF.Crossing = C

C.WALK = 7             -- yards a second on foot
C.DETOUR = 1.3         -- a way on foot is about this much longer than the straight line
C.SAVES = 60           -- seconds a ride must save before it is taken where you could walk too
C.FLY_SAVES = 30       -- and a flight: nothing to wait for, so its time is known better
C.BESIDE = 100         -- yards: this close to the flight master you are there anyway, and a flight may even take
C.BESIDE_MORE = 30     -- this many seconds longer than running (the author's report, 1.4.126)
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

---------------------------------------------------------------- flights
-- The flight points and times are the Paths folder's too (Data\\Taxi.lua). Only flights between points this character has found (FlightPaths.lua).
C.BOARD = 10           -- seconds: talking to the flight master
function C.flyOn() return cfg().fly ~= false end
function C.toggleFly() cfg().fly = not C.flyOn(); C.forget(); UF.QuestGuide.invalidate() end
local function shortName(name) return (tostring(name or "?"):gsub(",.*$", "")) end

---------------------------------------------------------------- the choice
-- Everything this character can ride now: { places, from = { [place] = links leaving it }, walks }. Made again when something about that changes.
local net, netKey
local function network()
    local P = UF.QuestTrail.paths()
    local rides, fly = C.enabled(), C.flyOn() and P and P.TaxiPaths and UF.FlightPaths
    local side = UnitFactionGroup and UnitFactionGroup("player")
    local race = UnitRace and select(3, UnitRace("player"))
    local class = UnitClass and select(2, UnitClass("player"))
    local key = table.concat({ tostring(P), tostring(rides), tostring(fly and UF.FlightPaths.version), tostring(side), tostring(race), tostring(class), tostring(UF.guid()) }, ":")
    if net and netKey == key then return net end
    net, netKey = { places = {}, from = {}, walks = {} }, key
    local function put(place)
        if net.from[place] then return end
        net.from[place], net.walks[place] = {}, {}
        net.places[#net.places + 1] = place
    end
    local function add(l) put(l.from); put(l.to); table.insert(net.from[l.from], l) end
    for _, l in ipairs(rides and C.links() or {}) do
        if (not l.side or l.side == side) and (not l.race or l.race == race) then add(l) end
    end
    if fly then
        local mine, at = UF.FlightPaths.known(), {}
        local function point(id)
            local n = P.TaxiNodes[id]
            if not n or n.faction and n.faction ~= side or n.class and n.class ~= class or not (mine[id] or n.class) then return nil end
            at[id] = at[id] or spot(n.map, n.x, n.y, n.z, shortName(n.name))
            return at[id]
        end
        for _, p in ipairs(P.TaxiPaths) do
            local a, b = point(p.from), point(p.to)
            if a and b then add({ from = a, to = b, kind = "flight", secs = p.seconds, period = 0 }) end
        end
    end
    return net
end
-- one flight with stops on the way is one ride: from where you get on to where you get off
local through = setmetatable({}, { __mode = "k" })
local function flight(from, to)
    through[from] = through[from] or {}
    through[from][to] = through[from][to] or { from = from, to = to, kind = "flight", secs = 0, period = 0 }
    return through[from][to]
end

-- For every place: how soon you can be there from where you stand, and the first ride of the way (Dijkstra over the places).
local function spread(here)
    local n = network()
    local me = { x = here.wx, y = here.wy, region = C.region(here.cont, here.wx, here.wy) }
    local f = { cont = here.cont, me = me }
    local open = {}
    for _, p in ipairs(n.places) do open[p] = { place = p, secs = walk(me, p) } end
    while true do
        local e
        for _, o in pairs(open) do if o.secs < math.huge and (not e or o.secs < e.secs) then e = o end end
        if not e then break end
        local p = e.place
        open[p] = nil
        if e.first then f[#f + 1] = e end
        for _, l in ipairs(n.from[p]) do
            local o = open[l.to]
            if o then
                local flies = l.kind == "flight"
                local secs = e.secs + l.secs + (flies and not e.air and C.BOARD or 0)
                if secs < o.secs then
                    o.secs, o.air = secs, flies
                    -- `air`: you come flying, and `one`: with nothing before it, so it is still the first ride
                    o.one = flies and (not e.first or e.one)
                    if o.one then o.start = e.one and e.start or p; o.first = flight(o.start, l.to)
                    else o.first = e.first or l end
                end
            end
        end
        if e.first then                     -- on foot from here to the next one
            local walks = n.walks[p]
            for q, o in pairs(open) do
                local w = walks[q]
                if not w then w = walk(p, q); walks[q] = w end
                if e.secs + w < o.secs then o.secs, o.first, o.air, o.one, o.start = e.secs + w, e.first, nil, nil, nil end
            end
        end
    end
    return f
end
local field, fieldAt
local function reach(here)
    local t = GetTime()
    if field and field.cont == here.cont and t >= fieldAt and t - fieldAt < C.KEEP then return field end
    field, fieldAt = spread(here), t
    return field
end
-- the soonest way to a place with rides: seconds, the first ride
local function ride(f, goal)
    local best, first, last = math.huge, nil, nil
    for _, e in ipairs(f) do
        local s = e.secs + walk(e.place, goal)
        if s < best then best, first, last = s, e.first, e.place end
    end
    return best, first, last
end
local function goalOf(stop)
    local cont, x, y = UF.QuestGuide.world(stop.map, stop.x, stop.y)
    return cont and { x = x, y = y, region = C.region(cont, x, y) } or nil
end

-- On foot the straight line and a bit is far too little where a city's walls are in between: out of Stormwind it is up to half as much again. So as soon
-- as the arrow has its real way to a stop, how much longer that is than the guess is kept for the stop, also while the arrow leads to the flight master.
local longer, longerN = {}, 0
local function keyOf(stop) return tostring(stop.map) .. ":" .. tostring(stop.x) .. ":" .. tostring(stop.y) end
local function measured(me, goal, stop)
    local guess, left, key = walk(me, goal), UF.QuestTrail.left(stop), keyOf(stop)
    if left > 0 and guess > 30 and guess < math.huge then
        if not longer[key] then
            if longerN >= 50 then longer, longerN = {}, 0 end
            longerN = longerN + 1
        end
        longer[key] = math.max(0.7, math.min(1.6, left / C.WALK / guess))
    end
    return longer[key] or 1
end
-- seconds a ride must save: a flight you were sent on before none, and beside the flight master it may even take a little longer
local took, tookFor
local function head(first, me, stop)
    if first.kind ~= "flight" then return C.SAVES end
    if far(me, first.from) < C.BESIDE then return -C.BESIDE_MORE end
    return took == first and tookFor == keyOf(stop) and 0 or C.FLY_SAVES
end
-- the ride to take now on the way to `stop`, or nil: walk
function C.first(stop, here)
    local goal = (C.enabled() or C.flyOn()) and stop and here and goalOf(stop)
    local f = goal and reach(here)
    if not f then return nil end
    local secs, first, last = ride(f, goal)
    local foot = first and walk(f.me, goal) * measured(f.me, goal, stop)
    if first and first.kind == "flight" and foot < math.huge and math.abs(secs - foot) < 120 then
        local yards = UF.QuestTrail.between(last, stop)         -- a close call: the real way from where you land counts too
        if yards then secs = secs - walk(last, goal) + yards / C.WALK end
    end
    if first and secs + head(first, f.me, stop) < foot then took, tookFor = first, keyOf(stop); return first end
    took, tookFor = nil, nil
end
-- A quest is often done in several places, and the nearest of them need not be the one you are at first: from Stormwind the goretusks just over the border
-- of Westfall are nearer, those beside Sentinel Hill's flight master sooner (the author's report, 1.4.90). The one of `points` that a ride gets you to
-- sooner than you walk to `near`, or nil. The one chosen before needs no head start, so it does not change back and forth.
C.FAR = 600            -- yards: a stop closer than this is simply walked to
local sooner
function C.sooner(here, points, near)
    local goal = (C.enabled() or C.flyOn()) and here and near and goalOf(near)
    local f = goal and reach(here)
    if not f or #f == 0 or far(f.me, goal) < C.FAR then sooner = nil; return nil end
    local more = measured(f.me, goal, near)
    local best, bestSecs, by = nil, walk(f.me, goal) * more, nil
    for _, pt in ipairs(points) do
        local g = goalOf(pt)
        if g then
            local secs, first = ride(f, g)
            local flies = first and first.kind == "flight"
            local need = (pt == sooner or flies and far(f.me, first.from) < C.BESIDE) and 0 or flies and C.FLY_SAVES or C.SAVES
            -- and it is a ride you would be sent on: walking to that spot must not be about as quick
            if first and secs + need < (best and bestSecs + need or bestSecs) and secs + math.min(need, flies and C.FLY_SAVES or C.SAVES) < walk(f.me, g) * more then best, bestSecs, by = pt, secs, first end
        end
    end
    sooner = best
    return best, by
end

local on = {}            -- link: the ride you are at or on; aboard; at = since when; x, y, seen: the last look; moved, ground: looks in a row
C.on = on                -- for the offline test

---------------------------------------------------------------- your Hearthstone
C.STONE = 6948
C.HEARTH = 20          -- seconds: the cast and the loading screen
C.HEARTH_SAVES = 30    -- seconds it must save (the author's choice; it was 180, then 60)
-- What the game calls the home of each innkeeper our quest data has (npc id). Another inn, or a game in another language: known once you bind there
-- or land there. A name that is not in here offers nothing, so a wrong place is never shown.
C.INNS = { ["goldshire"] = 295, ["lion's pride inn"] = 295, ["kharanos"] = 1247, ["thunderbrew distillery"] = 1247, ["ironforge"] = 5111,
    ["city of ironforge"] = 5111, ["the commons"] = 5111, ["brill"] = 5688, ["gallows' end tavern"] = 5688, ["theramore isle"] = 6272,
    ["darnassus"] = 6735, ["craftsmen's terrace"] = 6735, ["dolanaar"] = 6736, ["stormwind city"] = 6740, ["stormwind"] = 6740, ["trade district"] = 6740, ["the gilded rose"] = 6740,
    ["undercity"] = 6741, ["the trade quarter"] = 6741, ["thunder bluff"] = 6746, ["bloodhoof village"] = 6747, ["ratchet"] = 6791, ["razor hill"] = 6928,
    ["orgrimmar"] = 6929, ["valley of strength"] = 6929, ["gadgetzan"] = 7733, ["feathermoon stronghold"] = 7736, ["aerie peak"] = 7744,
    ["everlook"] = 11118, ["stonetalon peak"] = 16458 }
C.HEARTHS = { [8690] = true, [556] = true }          -- Hearthstone, Astral Recall: both land at your inn
local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end
function C.hearthOn() return cfg().hearth ~= false end
function C.toggleHearth() cfg().hearth = not C.hearthOn(); C.forget(); UF.QuestGuide.invalidate() end
local function homes()
    local d = UF.DB()
    d.hearthPlaces = d.hearthPlaces or {}
    return d.hearthPlaces
end
local function bindName()
    local n = GetBindLocation and plain(GetBindLocation())
    return type(n) == "string" and n ~= "" and n or nil
end
-- your inn: { name, cont, x, y } or nil. What was learned on this character first, else the innkeeper of that name.
function C.home()
    local name = bindName()
    if not name then return nil end
    local h = homes()[UF.guid() or "?"]
    if h and h.name == name then return h end
    local G, id = UF.QuestGuide, C.INNS[name:lower()]
    local d = id and G.data()
    local all = d and d.N and d.N[id] and G.spawns(d.N[id])
    for zone, pts in pairs(all or {}) do
        local p = pts[1] and G.point(zone, pts[1][1], pts[1][2])
        local cont, x, y
        if p then cont, x, y = G.world(p.map, p.x, p.y) end
        if cont then return { name = name, cont = cont, x = x, y = y } end
    end
end
-- for the options page: which inn it is, and whether its place is known
function C.homeText()
    local name = bindName()
    if not name then return "The game does not say where your inn is right now." end
    return "Your inn: " .. name .. (C.home() and "." or ". The addon does not know where that is yet: use the stone once, or make the inn your home again.")
end
-- carried, and not cooling down (the pause after every spell does not count)
function C.stoneReady()
    local n = C_Item and C_Item.GetItemCount and plain(C_Item.GetItemCount(C.STONE))
    if not (type(n) == "number" and n > 0 and C_Item.GetItemCooldown) then return false end
    local from, long = C_Item.GetItemCooldown(C.STONE)
    from, long = plain(from), plain(long)
    if type(from) ~= "number" or type(long) ~= "number" then return false end
    return from == 0 or long <= 1.5 or from + long <= GetTime()
end
-- where the stone brings you, and what can be reached from there; kept, since your inn rarely moves
local inn, innField, innSide
local function fromHome()
    local h = C.home()
    if not h then return nil end
    local lines = network()             -- another one once the maps are there or a flight is found: then it is worked out again
    if not (inn and innField and inn.cont == h.cont and inn.x == h.x and inn.y == h.y and innSide == lines) then
        innField, innSide = spread({ cont = h.cont, wx = h.x, wy = h.y }), lines
    end
    inn = h
    return innField, h
end
-- seconds to the stop with the stone, and your inn; endless when it is not to be had, or when it can never beat `other`. On foot the real way counts
-- (QuestTrail.between), not only the straight line: out of Stormwind it is twice that. nil while that way is looked for.
-- Without `other` (many stops to choose from, C.across) the straight line has to do.
local function hearth(goal, stop, other)
    local f, h
    if C.hearthOn() and C.stoneReady() then f, h = fromHome() end
    if not f then return math.huge end
    local foot, rides = walk(f.me, goal), (ride(f, goal))
    if other and foot < math.huge and C.HEARTH + math.min(foot / C.DETOUR, rides) + C.HEARTH_SAVES < other then
        local yards, busy = UF.QuestTrail.between(h, stop)
        if busy then return nil end
        if yards then foot = yards / C.WALK end
    end
    return C.HEARTH + math.min(foot, rides), h
end
-- "2 min instead of 3"; with the seconds, to the nearest ten, when the minutes are the same
function C.bothTimes(a, b)
    local x, y = math.max(1, math.floor(a / 60 + 0.5)), math.max(1, math.floor(b / 60 + 0.5))
    if x ~= y then return ("%d min instead of %d"):format(x, y) end
    local function clock(s) s = math.floor(s / 10 + 0.5) * 10; return ("%d:%02d"):format(math.floor(s / 60), s % 60) end
    return clock(a) .. " min instead of " .. clock(b)
end
-- the words for the arrow when the stone gets you to `stop` sooner, else nil
local offerFor, offerAt, offer
function C.offer(stop, here)
    if not (C.hearthOn() and stop and here) or on.aboard or UnitOnTaxi and UnitOnTaxi("player") then return nil end
    local t = GetTime()
    if offerFor == stop and t >= offerAt and t - offerAt < C.LOOK then return offer end
    offerFor, offerAt, offer = stop, t, nil
    local goal = goalOf(stop)
    if not goal then return nil end
    local f = reach(here)
    local foot, left = walk(f.me, goal), UF.QuestTrail.left(stop)
    if left > 0 then foot = left / C.WALK end          -- the way you are on
    local other = math.min(foot, (ride(f, goal)))
    local secs, h = hearth(goal, stop, other)
    if not h or secs == math.huge then return nil end
    if other == math.huge then offer = "Use your Hearthstone to " .. h.name
    elseif secs + C.HEARTH_SAVES < other then
        -- both times: "about 2 min quicker" was read as the length of the run (1.4.71)
        offer = ("Or use your Hearthstone to %s: about %s"):format(h.name, C.bothTimes(secs, other))
    end
    return offer
end

-- A button beside the arrow with the stone while it is offered, or with the item of the quest you are at (QuestGuide.questItem): a click, or holding Start
-- (Start.lua), uses it. It is a secure button, so it is never fastened to the arrow (the arrow could then not move or hide in a fight). The stone goes when
-- a fight starts; a quest's item stays, to be clicked: nothing about the button can change until the fight is over, and Start only clears the target then.
C.STONE_BUTTON, C.STONE_PX = "UbermocForeverStone", 34
local stone
function C.buttonOn() return cfg().hearthButton ~= false end
function C.toggleButton() cfg().hearthButton = not C.buttonOn() end
function C.stoneShown() return stone ~= nil and stone:IsShown() and true or false end
local function buildStone()
    local b = CreateFrame("Button", C.STONE_BUTTON, UIParent, "SecureActionButtonTemplate")
    b:SetFrameStrata("MEDIUM")
    b:SetSize(C.STONE_PX, C.STONE_PX)
    b:RegisterForClicks("AnyUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetAttribute("type", "item")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    local fit = UF.Look.actionFrame(b, b.icon)        -- it looks like a button of the action bars
    if fit then fit(C.STONE_PX) else b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD") end
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    local gap = fit and C.STONE_PX * 3 / 45 or 0      -- the cooldown stays inside the frame, as it does there
    b.cd:ClearAllPoints()
    b.cd:SetPoint("TOPLEFT", gap, -gap); b.cd:SetPoint("BOTTOMRIGHT", -gap, gap)
    b.cd:SetDrawEdge(false); b.cd:SetDrawBling(false)
    b.glow = UF.Look.art(b, "OVERLAY", "UI-HUD-ActionBar-IconFrame-Mouseover", 1, 1, 1, 0.3)      -- held long enough: let go
    b.glow:SetBlendMode("ADD")
    b.glow:Hide()
    b.hint = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b:SetScript("OnUpdate", function(self) self.glow:SetShown(UF.startHeld()) end)
    b:Hide()
    return b
end
function C.stoneItem() return stone and stone.item end
-- as see-through as the arrow (that may change in a fight too)
function C.fadeStone(a)
    if not (stone and type(a) == "number") then return end
    if stone.alpha ~= a then stone.alpha = a; stone:SetAlpha(a) end
    if stone.fresh then stone.fresh = nil; UF.Look.fadeIn(stone) end
end
local function cooling()          -- a quest's item can need a pause
    if not (stone and stone.item and stone:IsShown() and C_Item.GetItemCooldown) then return end
    local from, long = C_Item.GetItemCooldown(stone.item)
    from, long = plain(from), plain(long)
    if type(from) ~= "number" or type(long) ~= "number" or stone.from == from and stone.long == long then return end
    stone.from, stone.long = from, long
    stone.cd:SetCooldown(from, long)
end
-- a fight starts (the event comes just before the lock)
function C.stoneFight()
    if not C.stoneShown() then return end
    if stone.item == C.STONE then stone:Hide() else stone.words = ""; stone.hint:SetText("") end
end
-- x, y: the middle of the button from the middle of the screen, nil: away with it; left: the words go on its left; item: which, else the stone
function C.showStone(x, y, left, item)
    cooling()
    if InCombatLockdown() then return end
    item = item or C.STONE
    if not (x and (item ~= C.STONE or C.buttonOn())) then
        if stone and stone:IsShown() then stone:Hide() end
        return
    end
    stone = stone or buildStone()
    if stone.item ~= item then
        stone.item, stone.from = item, nil
        stone:SetAttribute("item", "item:" .. item)
        stone.icon:SetTexture(C_Item.GetItemIconByID and plain(C_Item.GetItemIconByID(item)) or item == C.STONE and "Interface\\Icons\\INV_Misc_Rune_01" or "Interface\\Icons\\INV_Misc_QuestionMark")
    end
    if stone.atX ~= x or stone.atY ~= y or stone.left ~= left then
        stone.atX, stone.atY, stone.left = x, y, left
        stone:ClearAllPoints()
        stone:SetPoint("CENTER", UIParent, "CENTER", x, y)
        stone.hint:ClearAllPoints()
        stone.hint:SetPoint(left and "RIGHT" or "LEFT", stone, left and "LEFT" or "RIGHT", left and -5 or 5, 0)
    end
    local hint = GetBindingAction("PADFORWARD") == UF.START_BIND and "Hold " .. UF.glyph("PADFORWARD") or ""
    if stone.words ~= hint then stone.words = hint; stone.hint:SetText(hint) end
    if not stone:IsShown() then stone:Show(); stone.fresh = true end
end

-- learning where your inn is: where you stand when you bind, and where the stone sets you down (the first jump no mount could make)
local landing
local function learn(name, here) homes()[UF.guid() or "?"] = { name = name, cont = here.cont, x = here.wx, y = here.wy } end
function C.land()
    local w = landing
    if not w then return end
    local t, here = GetTime(), UF.QuestGuide.here()
    if t > w.stop or bindName() ~= w.name then landing = nil; return end
    if here then
        local l = w.last
        if not l or l.cont ~= here.cont or far({ x = l.wx, y = l.wy }, { x = here.wx, y = here.wy }) > 100 + 20 * (t - w.at) then
            learn(w.name, here); landing = nil
            return
        end
        w.last, w.at = here, t
    end
    C_Timer.After(1, C.land)
end
function C.onEvent(event, _, _, spell)
    local name, here = bindName(), UF.QuestGuide.here()
    if event == "HEARTHSTONE_BOUND" then
        landing = nil
        if name and here then learn(name, here) else homes()[UF.guid() or "?"] = nil end
    elseif name and plain(spell) and C.HEARTHS[spell] then
        landing = { name = name, last = here, at = GetTime(), stop = GetTime() + 60 }
        C_Timer.After(1, C.land)
    end
end
local ev = CreateFrame("Frame")
UF.try("Crossing registers HEARTHSTONE_BOUND", ev.RegisterEvent, ev, "HEARTHSTONE_BOUND")
if ev.RegisterUnitEvent then UF.try("Crossing registers the landing", ev.RegisterUnitEvent, ev, "UNIT_SPELLCAST_SUCCEEDED", "player") end
ev:SetScript("OnEvent", function(_, ...) UF.try("Crossing.onEvent", C.onEvent, ...) end)

-- for QuestGuide.lua, when nothing of `points` is on your continent: the one you can be at first, or nil
function C.across(here, points)
    if not ((C.enabled() or C.hearthOn() or C.flyOn()) and here and points and #points > 0) then return nil end
    local f = reach(here)
    local best, bestSecs = nil, math.huge
    for _, pt in ipairs(points) do
        local goal = goalOf(pt)
        if goal then
            local secs = math.min((ride(f, goal)), (hearth(goal)))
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
function C.forget()
    for k in pairs(on) do on[k] = nil end
    field, innField, offerFor = nil, nil, nil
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
    if link and not on.aboard and link.kind ~= "portal" and link.kind ~= "tram" and link.kind ~= "flight" and link.from.cont == here.cont and far(me, link.from.ship) < C.DOCK then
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
local flying             -- the name of the flight point you took off for
function C.takeOff(slot) flying = TaxiNodeName and plain(TaxiNodeName(slot)); flying = flying and shortName(flying) end
if hooksecurefunc and TakeTaxiNode then hooksecurefunc("TakeTaxiNode", function(slot) UF.try("Crossing.takeOff", C.takeOff, slot) end) end
local KIND = { flight = "Fly", boat = "Boat", zeppelin = "Zeppelin", tram = "Deeprun Tram", portal = "Portal" }
-- { riding, label } on board; { stop, yards, bearing, label } on the way to a dock; nil: walk
function C.guide(stop, here)
    if not ((C.enabled() or C.flyOn()) and stop and here) then return nil end
    if C.flyOn() and UnitOnTaxi and UnitOnTaxi("player") then
        C.forget()
        return { riding = true, label = flying and "Flying to " .. flying or "In the air" }
    end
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
    if link.kind == "flight" then
        what = (math.max(yards, UF.QuestTrail.left(link.stop)) < C.HERE and "Talk to the flight master: fly to " or "Fly to ") .. link.to.name
        return { stop = link.stop, yards = yards, bearing = UF.QuestGuide.bearing(dx, dy), label = what }
    end
    -- or you stand on the boat, which has only just cast off
    if there or on.link == link and yards < C.DOCK * 2 and speed() == 0 then what = "Wait here: " .. what:lower():sub(1, 1) .. what:sub(2) end
    return { stop = link.stop, yards = yards, bearing = UF.QuestGuide.bearing(dx, dy), label = what }
end

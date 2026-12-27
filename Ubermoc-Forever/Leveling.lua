----------------------------------------------------------------------
-- Ubermoc Forever: the leveling guide (UF.Leveling), 1.4.21. Tells the quest arrow what to do next from level 1 to 60: which zone, which quests
-- to pick up there, where to do them and where to hand them in, and then which zone comes after it.
-- It is not a text somebody wrote: it is worked out from the addon's own quest data for your level, race, class and the quests you have done, so
-- it is right again after anything you skip, do elsewhere or level past. Why: docs/RESEARCH-LEVELING.md.
--   * the chapter: one zone. It is kept until it has next to nothing left for you, then the one with the most to do for your level is taken, a
--     near one before a far one.
--   * the steps in it: what is close by first, then the nearest, but it does not run back to hand in one quest while there is more to do out here,
--     and it takes no quest that is too hard for you, wants a group, or belongs to a dungeon.
-- A quest you focus in the tracker, and your own waypoint, still come first (QuestGuide.lua G.search). Display only.
----------------------------------------------------------------------
local _, UF = ...
local V = {}
UF.Leveling = V

V.TOP = 60               -- no guide after this level
V.NEAR = 120             -- yards: a quest giver this close is seen to before anything else, whatever zone the quest is for
V.BACK = 2               -- a step back to hand in counts as this much further than it is, so quests are handed in together
V.NEW = 1.25             -- the same for a quest to pick up
V.AWAY = 2               -- and for a step outside the chapter's zone
V.ABOVE = 2              -- a quest at most this many levels above you
V.BELOW = 3              -- a quest this many levels below you still counts when a zone is judged
V.FEW = 3                -- fewer quests than this left in the zone, and another zone with V.MORE times as many: time to go
V.MORE = 4
V.HOME = 11              -- below this level you stay in the zone you began in, and on your continent
V.LOG = 20               -- quests in the log when the game does not say how many fit
-- Zephras Isle is where the Skyborne begin (races 95 and 96), and nobody else levels there.
V.ISLE = 2521
-- Cities and battlegrounds are no place to level: quests there are taken when you pass by.
V.NOT = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true, [1459] = true, [1460] = true, [1461] = true }

function V.enabled() return UF.DB().leveling ~= false end
function V.toggle() UF.DB().leveling = not V.enabled(); V.forget(); UF.QuestGuide.again() end

-- per character: the chapter, and what you told it to skip
local function mine()
    local d, g = UF.DB(), UF.guid() or "?"
    d.levelingChars = d.levelingChars or {}
    local c = d.levelingChars[g] or {}
    d.levelingChars[g] = c
    c.zones, c.quests = c.zones or {}, c.quests or {}
    return c
end
V.mine = mine

local function nameOf(map)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and info.name or ("map " .. tostring(map))
end
V.nameOf = nameOf

-- the zone a quest belongs to, as a map, when that is a zone to level in; nil for dungeons, cities, holidays and professions
function V.zoneOf(q)
    local d = UF.QuestGuide.data()
    if not q.z or q.z <= 0 or (d.E and d.E[q.z]) then return nil end
    local map = d.Z[q.z]
    if not map or map == 0 or V.NOT[map] then return nil end
    return map
end

-- Does the data know where to do this quest and where to hand it in? One it cannot lead you through is not offered: it would fill the log.
local function placed(d, thing)
    if not (thing and thing.s) then return false end
    for zone in thing.s:gmatch("(%-?%d+):") do
        local id = tonumber(zone)
        if (d.Z[id] or 0) ~= 0 or (d.E and d.E[id]) then return true end
    end
    return false
end
local function any(d, ids, from)
    for _, id in ipairs(ids or {}) do if placed(d, from[id]) then return true end end
    return false
end
function V.leads(d, q)
    if not (q.f and (any(d, q.f[1], d.N) or any(d, q.f[2], d.O))) then return false end
    if not (q.c or q.k or q.o or q.i or q.t) then return true end
    if q.t or any(d, q.c, d.N) or any(d, q.k, d.N) or any(d, q.o, d.O) then return true end
    for _, id in ipairs(q.i or {}) do
        local it = d.I[id]
        if it and (any(d, it.d, d.N) or any(d, it.od, d.O)) then return true end
    end
    return false
end

---------------------------------------------------------------- which zone
-- Could this quest ever be one for you? Level, and what must be done before it, are not looked at.
local function forYou(d, q, me)
    local G = UF.QuestGuide
    if not (q.s and (q.s[1] or q.s[2])) or (q.l or 0) <= 0 or (q.sf and q.sf % 2 == 1) then return false end
    if not G.hasBit(q.ra, G.raceBit(me.race)) then return false end
    if q.cl and q.cl > 0 and not G.hasBit(q.cl, (me.class or 1) - 1) then return false end
    if not V.leads(d, q) then return false end
    if me.race ~= 95 and me.race ~= 96 and V.zoneOf(q) == V.ISLE then return false end
    if q.s[2] then return true end
    for _, n in ipairs(q.s[1]) do
        n = d.N[n]
        if n and (not n.fr or n.fr:find(me.faction, 1, true)) then return true end
    end
    return false
end
-- zone -> the quests there you may do some day, { l, r, id }
local yours, yoursFor, yoursOf      -- all of them, done or not: they stay the same for a character
function V.pool(me, isDone)
    local d, out, skip = UF.QuestGuide.data(), {}, mine().quests
    local key = tostring(me.race) .. ":" .. tostring(me.class) .. ":" .. me.faction
    if yoursFor ~= key or yoursOf ~= d.Q then
        yours, yoursFor, yoursOf = {}, key, d.Q
        for id, q in pairs(d.Q) do
            local map = V.zoneOf(q)
            if map and forYou(d, q, me) then yours[#yours + 1] = { l = q.l, r = q.r or 1, id = id, map = map } end
        end
    end
    for _, q in ipairs(yours) do
        if not isDone(q.id) and not skip[q.id] then
            local list = out[q.map]
            if not list then list = {}; out[q.map] = list end
            list[#list + 1] = q
        end
    end
    return out
end
local function count(list, level, taken)
    local n = 0
    local low = level - V.BELOW
    for _, q in ipairs(list) do
        if not (taken and taken[q.id]) and q.r <= level and q.l >= low and q.l <= level + V.ABOVE then n = n + 1 end
    end
    return n
end
V.count = count

local middles = {}
local function middle(map)
    if middles[map] == nil then
        local cont, x, y = UF.QuestGuide.world(map, 0.5, 0.5)
        middles[map] = cont and { cont = cont, x = x, y = y } or false
    end
    return middles[map] or nil
end
-- the best zone at this level: the most quests for you, less for a long way there. A quest or two more over there is not worth the walk.
-- `now` (zone -> quests you can take this moment): a zone that gives you one quest at a time is not worth a journey, however many there are later.
function V.best(pool, level, from, taken, not_, now)
    local best, bestScore
    for map, list in pairs(pool) do
        local n = not mine().zones[map] and map ~= not_ and count(list, level, taken) or 0
        if now then n = math.min(n, 3 * (now[map] or 0)) end
        if n > 0 then
            local score, m = math.min(n, 25), middle(map)      -- more than 25 is more than you need before you have outgrown it
            if from and m then
                if m.cont ~= from.cont then score = score * (level < V.HOME and 0.01 or 0.4)      -- nobody takes the boat at level 5
                else score = score / (1 + math.sqrt((m.x - from.x) ^ 2 + (m.y - from.y) ^ 2) / 5000) end
            end
            if not best or score > bestScore or (score == bestScore and map < best) then best, bestScore = map, score end
        end
    end
    if bestScore and bestScore < 0.3 then return nil end
    return best, bestScore
end

-- How many quests make a level, about; the rest comes from what you kill on the way. Only for the overview of the way to 60.
function V.need(level) return 2.5 + 0.25 * level end

-- The way to 60 from here, as chapters { map, from, to }. An estimate: it plays the levels through with the quests that are there.
function V.route(me, here)
    local G = UF.QuestGuide
    local pool, taken, out = V.pool(me, G.isDone), {}, {}
    local level, have, from = me.level, 0, here and { cont = here.cont, x = here.wx, y = here.wy } or nil
    local map = V.chapter(me, here)
    while level < V.TOP and #out < 60 do
        map = map or V.best(pool, level, from, taken)
        if not map then                                          -- nothing for this level: you level it by killing
            level, have = level + 1, 0
        else
            local c = { map = map, from = level }
            from = middle(map) or from
            while level < V.TOP do
                -- the lowest quest that suits you, as you would find them
                local low, pick = level - V.BELOW - 1, nil
                for _, q in ipairs(pool[map] or {}) do
                    if not taken[q.id] and q.r <= level and q.l >= low and q.l <= level + V.ABOVE
                        and (not pick or q.l < pick.l or q.l == pick.l and q.id < pick.id) then pick = q end
                end
                if not pick then break end
                taken[pick.id], have, c.any = true, have + 1, true
                if have >= V.need(level) then
                    level, have = level + 1, 0
                    local left = count(pool[map], level, taken)
                    if left < V.FEW + 1 then
                        local other = V.best(pool, level, from, taken, map)
                        if other and count(pool[other], level, taken) >= V.MORE * math.max(1, left) then break end
                    end
                end
            end
            c.to = level
            local last = out[#out]
            if last and last.map == c.map then last.to = c.to elseif c.any then out[#out + 1] = c end
            if not c.any then level, have = level + 1, 0 end
            map = nil
        end
    end
    return out
end

---------------------------------------------------------------- the chapter now
local steps, stepsFor       -- the pick-up points of the quests you can take now, by quest; for which list of them
local function pickups(me)
    local G = UF.QuestGuide
    local ids = G.available(me)
    if stepsFor ~= ids then
        steps, stepsFor = {}, ids
        local d = G.data()
        for _, pt in ipairs(G.pickupPoints(ids, me)) do
            local q = d.Q[pt.quest]
            local holiday = q.z and q.z < 0 and not (q.cl and q.cl > 0)       -- holidays, professions, war effort: not always there
            if not holiday and not (d.E and d.E[q.z]) and (q.l or 1) <= me.level + V.ABOVE and (steps[pt.quest] or V.leads(d, q)) then
                local s = steps[pt.quest] or { map = V.zoneOf(q) }
                steps[pt.quest] = s
                s[#s + 1] = pt
            end
        end
    end
    return steps
end

local chapterFor
function V.forget() chapterFor, stepsFor = nil, nil end

-- a quest in the log that this guide leaves alone: too hard, for a group, a dungeon's, or skipped by you
local function leave(d, id, me, info)
    local q = d.Q[id]
    if not q or mine().quests[id] then return true end
    if (q.l or 0) > me.level + V.ABOVE + 1 or (d.E and d.E[q.z or 0]) then return true end
    return (info[id] or 0) > 1
end
local function groups()
    local out = {}
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return out end
    for i = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
        local info = C_QuestLog.GetInfo(i)
        if info and info.questID and type(info.suggestedGroup) == "number" then out[info.questID] = info.suggestedGroup end
    end
    return out
end

-- what there is to do for you in each zone now, quests to pick up and quests in the log: zone -> how many, and how many of those are not below
-- your level. `per`: the places of the quests in the log; one without a place cannot be led to and does not hold you here.
local function work(me, per)
    local d, all, good, skip = UF.QuestGuide.data(), {}, {}, mine().quests
    local function add(map, q)
        all[map] = (all[map] or 0) + 1
        if (q.l or 0) >= me.level - V.BELOW then good[map] = (good[map] or 0) + 1 end
    end
    for id, s in pairs(pickups(me)) do if s.map and not skip[id] then add(s.map, d.Q[id]) end end
    local info = groups()
    for id, pts in pairs(per or {}) do
        local map = pts[1] and UF.QuestGuide.world(pts[1].map, pts[1].x, pts[1].y) and not leave(d, id, me, info) and V.zoneOf(d.Q[id])
        if map then add(map, d.Q[id]) end
    end
    return all, good
end

-- the zone you stand in: the game's word for it, or a zone around that (a start area is a map of its own in the game, not in the data)
function V.standing(pool, here)
    local map = here.map
    for _ = 1, 4 do
        if not map or pool[map] then break end
        local info = C_Map.GetMapInfo and C_Map.GetMapInfo(map)
        map = info and info.parentMapID
    end
    return map and pool[map] and map or nil
end

-- the zone to level in now, or nil
function V.chapter(me, here, per)
    if me.level >= V.TOP then return nil end
    local c, key = mine(), pickups(me)
    if chapterFor == key and (not c.map or not c.zones[c.map]) then return c.map end
    chapterFor = key
    local all, good = work(me, per or UF.QuestGuide.targets())
    local stay = c.map and not c.zones[c.map]
    if stay and (good[c.map] or 0) >= V.FEW then return c.map end
    local pool = V.pool(me, UF.QuestGuide.isDone)
    -- the first zone is the one you stand in, when it has enough for your level (in the first levels: anything)
    if not c.map and here then
        local at = V.standing(pool, here)
        if at and not c.zones[at] and (good[at] or 0) >= (me.level < V.HOME and 1 or V.FEW) then c.map = at return at end
    end
    -- time to look round
    local other = V.best(pool, me.level, here and { cont = here.cont, x = here.wx, y = here.wy } or nil, nil, c.map, good)
    -- the start zone is kept while the next level or two bring more to do there: they come by themselves
    if stay and me.level < V.HOME and count(pool[c.map] or {}, me.level + 2) >= V.FEW then return c.map end
    if not (stay and all[c.map]) then c.map = other
    elseif other then
        -- what is left here counts too when it only comes one after the other
        local rest = math.max(1, good[c.map] or 0, count(pool[c.map] or {}, me.level) / 2)
        if math.min(count(pool[other], me.level), 3 * good[other]) >= V.MORE * rest then c.map = other end
    end
    return c.map
end

---------------------------------------------------------------- the steps
-- For QuestGuide.lua, when no quest is focused: like its own answers, or nil (it then goes on without the guide). `per`: the places of the quests
-- in your log.
function V.search(here, per, me)
    if not V.enabled() or me.level >= V.TOP then return nil end
    local G = UF.QuestGuide
    local d = G.data()
    if not (d and d.Q) then return nil end
    local map = V.chapter(me, here, per)
    local all, info, inLog = {}, groups(), 0             -- quest -> its places
    for id, pts in pairs(per) do
        inLog = inLog + 1
        if #pts > 0 and not leave(d, id, me, info) then all[id] = pts end
    end
    local most = C_QuestLog and C_QuestLog.GetMaxNumQuestsCanAccept and C_QuestLog.GetMaxNumQuestsCanAccept() or V.LOG
    local skip, zones = mine().quests, mine().zones
    if inLog < most then
        for id, pts in pairs(pickups(me)) do
            if not skip[id] and not all[id] and not G.taken(id) then
                if pts.map and pts.map == map then all[id] = pts
                elseif not (pts.map and zones[pts.map]) then
                    local _, y = G.nearest(here, pts)
                    if y and y < V.NEAR then all[id] = pts end
                end
            end
        end
    end
    -- from where you stand, the next best step, then the next from there
    local out, used, from = {}, {}, here
    for _ = 1, G.TRAIL do
        local best, bestY, bestScore, bestQ
        for id, pts in pairs(all) do
            if not used[id] then
                local pt, y = G.nearest(from, pts)
                if pt then
                    local score = y
                    if y > V.NEAR then
                        if pt.kind == "turnin" then score = score * V.BACK elseif pt.kind == "pickup" then score = score * V.NEW end
                        if map and pt.map ~= map then score = score * V.AWAY end
                    elseif pt.kind == "turnin" or pt.kind == "pickup" then score = score / 4 end
                    if not bestScore or score < bestScore or (score == bestScore and id < bestQ) then best, bestY, bestScore, bestQ = pt, y, score, id end
                end
            end
        end
        if not best then break end
        used[bestQ] = true
        best.yards = bestY
        out[#out + 1] = best
        local cont, wx, wy = G.world(best.map, best.x, best.y)
        from = { cont = cont, wx = wx, wy = wy }
    end
    V.steps = out
    local title = map and ("%s, level %d"):format(nameOf(map), me.level) or nil
    if out[1] then
        local _, y, b = G.nearest(here, { out[1] })
        return { point = out[1], yards = y, bearing = b, mode = "guide", trail = out, title = title }
    end
    -- all there is lies on another continent
    local far = {}
    for _, pts in pairs(all) do for _, p in ipairs(pts) do far[#far + 1] = p end end
    local over = #far > 0 and G.across(here, far, "guide") or nil
    if over then over.title = title end
    return over
end

---------------------------------------------------------------- for the options page and /ubf route
function V.me() return UF.QuestGuide.player() end
local function ready()
    local d = UF.QuestGuide.data()
    return d and d.Q and true or false
end
function V.routeText()
    if not ready() then return "The " .. UF.QuestGuide.noData() .. "." end
    local me = V.me()
    if me.level >= V.TOP then return "You are level " .. me.level .. ". There is nothing left to level." end
    local out = {}
    for _, c in ipairs(V.route(me, UF.QuestGuide.here())) do out[#out + 1] = ("%d to %d: %s"):format(c.from, c.to, nameOf(c.map)) end
    return #out > 0 and table.concat(out, "\n") or "No zone has quests for you right now."
end
function V.stepsText()
    if not V.enabled() then return "The leveling guide is off." end
    if not ready() then return "The " .. UF.QuestGuide.noData() .. "." end
    local a, why = UF.QuestGuide.aim()
    if not a then return "Nothing to do: " .. tostring(why) .. "." end
    local out = { a.title }
    for i, s in ipairs(a.trail or {}) do out[#out + 1] = i .. ". " .. (s.label or "?") end
    return table.concat(out, "\n")
end
function V.zoneText()
    local m = V.enabled() and mine().map
    return m and nameOf(m) or "None"
end
-- leave this zone, or the quest the arrow is at, out of the guide
function V.skipZone()
    local c = mine()
    if c.map then c.zones[c.map] = true; c.map = nil end
    V.forget(); UF.QuestGuide.again()
end
local function questName(id)
    local q = (UF.QuestGuide.data() or {}).Q
    q = q and q[id]
    return q and q.n or "quest " .. id
end
-- the quest that "Skip this quest" leaves out: { id, name, label, arrow }. It is the one the arrow points at (arrow = true), or the guide's next
-- one while the arrow follows a quest you focused or your waypoint. nil when there is none.
function V.next()
    local G = UF.QuestGuide
    if not V.enabled() or not (UF.QuestData and ready()) then return nil end      -- opening the options does not load the quest data
    local a, arrow = G.aim(), true
    if G.only() or a and (a.mode == "focused" or a.mode == "waypoint" or a.mode == "trainer" or a.mode == "inn" or a.mode == "prof" or a.mode == "sell" or a.mode == "auction" or a.mode == "flight" or a.mode == "repair") then
        local here = G.here()
        a, arrow = here and V.search(here, G.targets(), V.me()), false
    end
    local id = a and a.point and a.point.quest
    return id and { id = id, name = questName(id), label = a.point.label, arrow = arrow } or nil
end
function V.skipStep(id)
    if not id then local n = V.next(); id = n and n.id end
    if not id then return end
    mine().quests[id] = true
    V.forget(); UF.QuestGuide.again()
end
-- what you told the guide to skip, by name
function V.skippedNames()
    local out, c = {}, mine()
    for map in pairs(c.zones) do out[#out + 1] = nameOf(map) end
    for id in pairs(c.quests) do out[#out + 1] = questName(id) end
    table.sort(out)
    return out
end
function V.skipped()
    local n, c = 0, mine()
    for _ in pairs(c.zones) do n = n + 1 end
    for _ in pairs(c.quests) do n = n + 1 end
    return n
end
function V.unskip()
    local c = mine()
    c.zones, c.quests = {}, {}
    V.forget(); UF.QuestGuide.again()
end
function V.report()
    UF.say("Leveling guide: " .. (V.enabled() and "on" or "off") .. ", zone: " .. V.zoneText())
    for line in V.stepsText():gmatch("[^\n]+") do UF.say("  " .. line) end
    UF.say("The way to " .. V.TOP .. ":")
    for line in V.routeText():gmatch("[^\n]+") do UF.say("  " .. line) end
end

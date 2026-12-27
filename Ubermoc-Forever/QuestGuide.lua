-- QuestGuide.lua: where to go next for your quests, from the addon's own quest data (Ubermoc-Forever-QuestData, built from QuestieDB's Forever data).
--
-- What it answers (the arrow, QuestArrow.lua, points at the first stop):
--   * the quest you focused in the tracker: its nearest unfinished objective, or where it is turned in once it is complete
--   * nothing focused, and a waypoint of your own on the map: that waypoint
--   * nothing focused, and the leveling guide on: its next step (Leveling.lua)
--   * nothing focused: the nearest unfinished objective or turn-in over every quest in your log
--   * an empty log (or nothing on this continent): the nearest quest you can pick up that suits your level
--   * "Arrow goes to" on the Quests page narrows all that to the quests you still have to finish, or to those ready to turn in (G.only)
--   * before all of these, once you press the button on the world map: the nearest trainer of your class or innkeeper (Grind.lua, UF.Trainers)
--   * the trail: the next few stops in closest-first order
--   * where to level: zones ranked by how many quests suit your level there
-- How "nearest" is measured: world yards on the same continent (C_Map.GetWorldPosFromMapPos), as Questie's DistanceUtils does with
-- HereBeDragons. Map positions in the data are percentages of a zone (AreaTable id), turned into a UiMapID by the data's zone table.

local _, UF = ...
local G = {}
UF.QuestGuide = G

G.TRAIL = 5              -- stops shown in the trail
G.ARRIVE = 15            -- yards: closer than this to a stop and the next one is taken, except for the kinds in G.STAY
G.STAY = { loot = true, use = true, turnin = true, pickup = true, trainer = true, inn = true, prof = true }      -- something to pick up or to use, and people: the stop until it is done
G.PICKUP_ABOVE = 3       -- a quest up to this many levels above you still counts as suitable

-- The data (11 MB in the game's memory) is an addon folder of its own, Ubermoc-Forever-QuestData, that the game loads only when it is asked for:
-- here, the first time the arrow, the zones list or /ubf guide needs it. With the quest arrow off nothing asks.
local DATA_ADDON = "Ubermoc-Forever-QuestData"
local asked
local function D()
    if not UF.QuestData and not asked then
        asked = true
        local load = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn
        if load then
            local ok, loaded, why = UF.try("QuestGuide loads its data", load, DATA_ADDON)
            if not (ok and loaded) then G.dataWhy = tostring(why or "it could not be loaded")
            elseif UF.PlateQuest then UF.PlateQuest.later() end      -- the plates that were there before it
        end
    end
    return UF.QuestData
end
G.data = D
function G.noData()
    return "the quest data is not loaded: the addon folder " .. DATA_ADDON .. " is missing or switched off" .. (G.dataWhy and (" (" .. G.dataWhy .. ")") or "")
end
local NONE = {}           -- the data leaves empty lists out

-- ---------------------------------------------------------------------------------------------- facts about the player
-- QuestieDB's race masks: the legacy bit (race id - 1) for the classic races, bits 32 and 33 for Alliance and Horde Skyborne (95, 96)
-- (QuestieDB docs/api.md, "Race mask encoding"). Masks can exceed 32 bits, so the test is arithmetic, not bit.band.
function G.raceBit(raceID)
    if raceID == 95 then return 32 elseif raceID == 96 then return 33 end
    if type(raceID) == "number" and raceID >= 1 then return raceID - 1 end
end
function G.hasBit(mask, bitIndex)
    if not mask or mask == 0 or not bitIndex then return true end    -- no restriction
    return math.floor(mask / 2 ^ bitIndex) % 2 == 1
end

local function player()
    -- each call stands alone: "UnitRace and UnitRace(...)" would keep only the first of its answers, and the race id is the third
    local level = UnitLevel and UnitLevel("player") or 1
    local raceID, classID, faction
    if UnitRace then raceID = select(3, UnitRace("player")) end
    if UnitClass then classID = select(3, UnitClass("player")) end
    if UnitFactionGroup then faction = UnitFactionGroup("player") end
    return { level = level, race = raceID, class = classID, faction = faction == "Horde" and "H" or "A" }
end
G.player = player

-- ---------------------------------------------------------------------------------------------- positions
local worldCache = {}
local function measure(uiMap, x, y)
    local ok, cont, pos = pcall(C_Map.GetWorldPosFromMapPos, uiMap, CreateVector2D(x, y))
    if not (ok and cont and pos) then return nil end
    if pos.GetXY then return cont, pos:GetXY() end
    return cont, pos.x, pos.y
end
-- continent and world yards for a point on a UiMap (x and y as fractions 0-1)
function G.world(uiMap, x, y)
    if not (uiMap and x and y and C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local key = uiMap * 1e8 + math.floor(x * 1e4) * 1e4 + math.floor(y * 1e4)
    local c = worldCache[key]
    if c == nil then
        local cont, wx, wy = measure(uiMap, x, y)
        c = cont and { cont, wx, wy } or false
        worldCache[key] = c
    end
    if c then return c[1], c[2], c[3] end
end

function G.here()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return nil end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    if not (pos and pos.x and pos.y) then return nil end
    if issecretvalue and (issecretvalue(pos.x) or issecretvalue(pos.y)) then return nil end
    if not CreateVector2D then return nil end
    local cont, wx, wy = measure(map, pos.x, pos.y)      -- not kept: your own position is new twenty times a second (it grew by 3 MB in 17 minutes)
    if not cont then return nil end
    return { map = map, x = pos.x, y = pos.y, cont = cont, wx = wx, wy = wy }
end

-- a data spawn (zone id, x %, y %) as a point the guide can measure; -1,-1 means inside an instance: its entrance stands in
function G.point(zone, x, y, label, quest, kind)
    local d = D()
    if x == -1 or y == -1 then
        local e = d.E and d.E[zone]
        if not e then return nil end
        zone, x, y = e[1], e[2], e[3]
    end
    local map = d.Z and d.Z[zone]
    if not map or map == 0 then return nil end
    return { map = map, x = x / 100, y = y / 100, label = label, quest = quest, kind = kind }
end

-- the data keeps spawns packed in a string ("zone:x,y x,y|zone:...", tenths of a percent) so the quest data takes a fraction of the memory;
-- an entity's spawns are unpacked the first time the guide needs them and kept in a weak table (the game may take them back)
local unpacked = setmetatable({}, { __mode = "k" })
function G.spawns(entity)
    local s = entity and entity.s
    if type(s) ~= "string" then return s end
    local done = unpacked[entity]
    if done then return done end
    done = {}
    for zone, list in s:gmatch("(%-?%d+):([^|]+)") do
        local pts = {}
        for x, y in list:gmatch("(%-?%d+),(%-?%d+)") do pts[#pts + 1] = { tonumber(x) / 10, tonumber(y) / 10 } end
        done[tonumber(zone)] = pts
    end
    unpacked[entity] = done
    return done
end

local function spawnsOf(entity, label, quest, kind, out)
    local all = G.spawns(entity)
    if not all then return end
    for zone, pts in pairs(all) do
        for _, p in ipairs(pts) do
            local pt = G.point(zone, p[1], p[2], label, quest, kind)
            if pt then out[#out + 1] = pt end
        end
    end
end

-- ---------------------------------------------------------------------------------------------- what a quest needs from you
-- the game's objective types mapped to the data's lists: monster -> creatures (and kill credit), item -> who drops it, object -> objects,
-- event / log -> the place in the data's "go here" entry. A type whose objectives are all finished drops out. Within a type the objectives' own
-- texts ("Defias Trapper slain: 10/10") tell which creature, item or object is finished: left.texts[type] = { done = { ... }, open = { ... } }.
local function unfinishedTypes(questID)
    local left = { texts = {} }
    local objs = C_QuestLog and C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(questID)
    if type(objs) ~= "table" or #objs == 0 then return nil end
    for _, o in ipairs(objs) do
        local kind = o.type or "?"
        if not o.finished then left[kind] = (left[kind] or 0) + 1 end
        local text = o.text
        if type(text) == "string" and not (issecretvalue and issecretvalue(text)) then
            local t = left.texts[kind] or { done = {}, open = {} }
            left.texts[kind] = t
            local list = o.finished and t.done or t.open
            list[#list + 1] = text:lower()
        end
    end
    return left
end
G.unfinishedTypes = unfinishedTypes      -- for the offline test

-- Is what is called `name` finished? Only when a finished objective of that kind names it and no unfinished one does; a name no objective
-- carries (another language, an objective in its own words) counts as unfinished, so nothing is left out on a guess.
function G.finished(left, kind, name)
    local t = left and left.texts and left.texts[kind]
    if not t or type(name) ~= "string" or name == "" then return false end
    name = name:lower()
    for _, s in ipairs(t.open) do if s:find(name, 1, true) then return false end end
    for _, s in ipairs(t.done) do if s:find(name, 1, true) then return true end end
    return false
end
-- the ids of a list whose things are not finished; all of them when that would leave nothing (the type itself still has something to do)
local function unfinishedIds(left, kind, ids, from)
    local out = {}
    for _, id in ipairs(ids or NONE) do
        local thing = from[id]
        if not (thing and G.finished(left, kind, thing.n)) then out[#out + 1] = id end
    end
    return #out > 0 and out or ids or NONE
end

local function isComplete(questID)
    if C_QuestLog and C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(questID) then return true end
    if C_QuestLog and C_QuestLog.IsComplete then return C_QuestLog.IsComplete(questID) and true or false end
    return false
end

-- every place that would move a quest in your log forward right now
function G.targetsFor(questID, complete, left, me)
    local d, out = D(), {}
    local q = d.Q[questID]
    if not q then return out end
    me = me or player()
    if complete then
        for _, id in ipairs(q.f[1] or {}) do
            local n = d.N[id]
            if n and (not n.fr or n.fr:find(me.faction, 1, true)) then spawnsOf(n, "Turn in: " .. q.n .. " (" .. (n.n or "?") .. ")", questID, "turnin", out) end
        end
        for _, id in ipairs(q.f[2] or {}) do
            local o = d.O[id]
            if o then spawnsOf(o, "Turn in: " .. q.n .. " (" .. (o.n or "?") .. ")", questID, "turnin", out) end
        end
        return out
    end
    local want = function(t) return (left == nil) or (left[t] or 0) > 0 end
    if want("monster") then
        for _, id in ipairs(unfinishedIds(left, "monster", q.c, d.N)) do local n = d.N[id]; if n then spawnsOf(n, q.n .. ": " .. (n.n or "?"), questID, "kill", out) end end
        for _, id in ipairs(q.k or NONE) do local n = d.N[id]; if n then spawnsOf(n, q.n .. ": " .. (n.n or "?"), questID, "kill", out) end end
    end
    if want("item") then
        for _, id in ipairs(unfinishedIds(left, "item", q.i, d.I)) do
            local it = d.I[id]
            if it then
                for _, nid in ipairs(it.d or {}) do local n = d.N[nid]; if n then spawnsOf(n, q.n .. ": " .. (it.n or "item") .. " from " .. (n.n or "?"), questID, "loot", out) end end
                for _, oid in ipairs(it.od or {}) do local o = d.O[oid]; if o then spawnsOf(o, q.n .. ": " .. (it.n or "item") .. " from " .. (o.n or "?"), questID, "loot", out) end end
            end
        end
    end
    if want("object") then
        for _, id in ipairs(unfinishedIds(left, "object", q.o, d.O)) do local o = d.O[id]; if o then spawnsOf(o, q.n .. ": " .. (o.n or "?"), questID, "use", out) end end
    end
    if (want("event") or want("log")) and q.t then
        for zone, pts in pairs(q.t[2]) do
            for _, p in ipairs(pts) do
                local pt = G.point(zone, p[1], p[2], q.n .. ": " .. tostring(q.t[1] or "go here"), questID, "go")
                if pt then out[#out + 1] = pt end
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------------------------- nearest
local function yardsFrom(here, pt)
    local cont, wx, wy = G.world(pt.map, pt.x, pt.y)
    if not cont or cont ~= here.cont then return nil end
    local dx, dy = wx - here.wx, wy - here.wy
    return math.sqrt(dx * dx + dy * dy), dx, dy
end

-- the nearest of `points` to `here` on the same continent: point, yards, bearing (counter-clockwise from north)
function G.nearest(here, points)
    local best, bestY, bdx, bdy
    for _, pt in ipairs(points) do
        local y, dx, dy = yardsFrom(here, pt)
        if y and (not bestY or y < bestY) then best, bestY, bdx, bdy = pt, y, dx, dy end
    end
    if not best then return nil end
    return best, bestY, G.bearing(bdx, bdy)
end

-- world x is north and y is west (HANDOFF: regression on the maps scan), so the bearing counter-clockwise from north is atan2(dy, dx)
function G.bearing(dx, dy)
    if not dx then return nil end
    local a = math.atan2(dy, dx)
    if a < 0 then a = a + 2 * math.pi end
    return a
end

-- ---------------------------------------------------------------------------------------------- your quest log
function G.logQuests()
    local out = {}
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return out end
    local n = C_QuestLog.GetNumQuestLogEntries() or 0
    for i = 1, n do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and info.questID and info.questID > 0 then out[#out + 1] = info.questID end
    end
    return out
end

local targetCache, cacheValid = {}, false
local mobCache
local kept, keptData = {}, nil           -- quest -> { state, places } (questTargets)
function G.logChanged() cacheValid = false; mobCache = nil end       -- by a kill, for one: only the quests that changed are looked up again
function G.invalidate() G.logChanged(); kept = {} end

-- The creatures your unfinished quests still need, by id: { [id] = "2/8" or "" } (the first quest in the log that needs it). The game's own answer
-- (UnitIsRelatedToActiveQuest) leaves out what only drops an item for a quest: a Young Goretusk for Goretusk Liver Pie, seen on the author's screen.
-- Only from data that is loaded already: nameplates alone do not load it.
function G.questMobs()
    if mobCache then return mobCache end
    local d, out = UF.QuestData, {}
    if not (d and d.Q and d.N and d.I) then return out end
    for _, quest in ipairs(G.logQuests()) do
        local q = d.Q[quest]
        if q and not isComplete(quest) then
            local left = unfinishedTypes(quest)
            local objs = left and C_QuestLog.GetQuestObjectives(quest) or NONE
            local function count(kind, name)      -- how far the objective is that names it
                for _, o in ipairs(objs) do
                    local text, have, need = o.text, o.numFulfilled, o.numRequired
                    if o.type == kind and not o.finished and type(text) == "string" and not (issecretvalue and (issecretvalue(text) or issecretvalue(have) or issecretvalue(need)))
                        and type(name) == "string" and text:lower():find(name:lower(), 1, true) and have and need and need > 1 then return have .. "/" .. need end
                end
                return ""
            end
            local function add(ids, text) for _, id in ipairs(ids or NONE) do if (out[id] or "") == "" then out[id] = text end end end
            local want = function(t) return left == nil or (left[t] or 0) > 0 end
            if want("item") then
                for _, id in ipairs(unfinishedIds(left, "item", q.i, d.I)) do local it = d.I[id]; if it then add(it.d, count("item", it.n)) end end
            end
            if want("monster") then
                for _, id in ipairs(unfinishedIds(left, "monster", q.c, d.N)) do add({ id }, count("monster", d.N[id] and d.N[id].n)) end
                add(q.k, "")
            end
        end
    end
    mobCache = out
    return out
end

-- For the marks on nameplates. Is the quest of this title line in a unit's tooltip ready to hand in? nil when it is not one of yours, or hidden.
function G.titleReady(line)
    local id, text = line.id, line.leftText
    if issecretvalue then
        if issecretvalue(id) then id = nil end
        if issecretvalue(text) then text = nil end
    end
    for _, quest in ipairs(G.logQuests()) do
        if quest == id then return isComplete(quest) end
        if type(text) == "string" and C_QuestLog.GetTitleForQuestID and text == C_QuestLog.GetTitleForQuestID(quest) then return isComplete(quest) end
    end
end
-- Does our data know every quest you still have to do (none left counts too)?
function G.allKnown()
    local d, waiting = UF.QuestData, false
    for _, quest in ipairs(G.logQuests()) do
        if not isComplete(quest) then
            if not (d and d.Q and d.Q[quest]) then return false end
            waiting = true
        end
    end
    return not waiting or (d.N and d.I) and true or false
end

-- What the places of a quest depend on, as a text: which of its objectives are finished, not how far they are. The log changes with every kill, and
-- making the places of every quest anew each time was a megabyte of garbage.
local function stateOf(id, complete)
    if complete then return "complete" end
    local objs, out = C_QuestLog and C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(id), {}
    for _, o in ipairs(type(objs) == "table" and objs or NONE) do
        local text = o.text
        if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then text = "" end
        out[#out + 1] = tostring(o.type) .. (o.finished and "+" or "-") .. text:gsub("%d+", "#")
    end
    return table.concat(out, "|")
end
local function questTargets()
    if cacheValid then return targetCache end
    local before, me, data = kept, player(), UF.QuestData and UF.QuestData.Q      -- not D(): an empty log does not load the data
    if keptData ~= data then before, keptData = {}, data end
    targetCache, kept = {}, {}
    for _, id in ipairs(G.logQuests()) do
        local complete = isComplete(id)
        local state, was = stateOf(id, complete), before[id]
        if not was or was[1] ~= state then was = { state, G.targetsFor(id, complete, (not complete) and unfinishedTypes(id) or nil, me) } end
        kept[id], targetCache[id] = was, was[2]
    end
    cacheValid = true
    return targetCache
end

G.targets = questTargets

function G.focused()
    if not (C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID) then return nil end
    local id = C_SuperTrack.GetSuperTrackedQuestID()
    if type(id) == "number" and id > 0 then return id end
end

-- Was the focused quest focused by you? The game does it by itself when you accept a quest with nothing focused (QuestUtil.CheckAutoSuperTrackQuest);
-- every other call is a press of yours: the tracker, the quest log, the map. Kept for each character, as the game keeps the focus itself.
local function picks() local d = UF.DB(); d.arrowPick = d.arrowPick or {}; return d.arrowPick, UF.guid() or "?" end
local pickedAt
function G.onFocus(id)
    local p, me = picks()
    p[me] = type(id) == "number" and id > 0 and id or nil
    pickedAt = GetTime()
    G.again()
end
function G.onAutoFocus(id)
    local p, me = picks()
    if p[me] == id and pickedAt == GetTime() then p[me] = nil; G.again() end
end
function G.picked()
    local p, me = picks()
    return p[me] ~= nil and p[me] == G.focused()
end
if hooksecurefunc and C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID then
    hooksecurefunc(C_SuperTrack, "SetSuperTrackedQuestID", function(id) UF.try("QuestGuide.onFocus", G.onFocus, id) end)
    if QuestUtil and QuestUtil.CheckAutoSuperTrackQuest then
        hooksecurefunc(QuestUtil, "CheckAutoSuperTrackQuest", function(id) UF.try("QuestGuide.onAutoFocus", G.onAutoFocus, id) end)
    end
end

-- your own map waypoint (C_Map.GetUserWaypoint: a UiMapPoint with uiMapID and position), unless the option is off
function G.waypointOn() return UF.DB().qarrowWaypoint ~= false end
function G.toggleWaypoint() UF.DB().qarrowWaypoint = not G.waypointOn(); G.invalidate() end
local wayPt
function G.waypoint()
    if not (G.waypointOn() and C_Map and C_Map.GetUserWaypoint) then return nil end
    local w = C_Map.GetUserWaypoint()
    if type(w) ~= "table" or not (w.uiMapID and w.position) then return nil end
    local x, y = w.position.x, w.position.y
    if not (x and y) then return nil end
    if not (wayPt and wayPt.map == w.uiMapID and wayPt.x == x and wayPt.y == y) then
        wayPt = { map = w.uiMapID, x = x, y = y, label = "Your map waypoint", kind = "waypoint" }
    end
    return wayPt
end

-- ---------------------------------------------------------------------------------------------- quests you can pick up
local function done(id) return C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(id) end
G.isDone = function(id) return done(id) and true or false end
local function onQuest(id) return C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id) end

function G.trivialBelow(level)
    if UnitQuestTrivialLevelRange then
        local ok, r = pcall(UnitQuestTrivialLevelRange, "player")
        if ok and type(r) == "number" then return level - r end
    end
    return level - 5 - math.floor(level / 10)
end

-- true when a quest in the data could be picked up by you now and is worth your time at your level
function G.suits(q, id, me, isDone, isOn)
    if not q.s or not (q.s[1] or q.s[2]) then return false end           -- started by an item: nothing to walk to
    if (q.r or 1) > me.level then return false end
    if q.mx and q.mx > 0 and me.level > q.mx then return false end
    local lvl = q.l or q.r or 1
    if lvl > 0 and (lvl < G.trivialBelow(me.level) or lvl > me.level + G.PICKUP_ABOVE) then return false end
    if not G.hasBit(q.ra, G.raceBit(me.race)) then return false end
    if q.cl and q.cl > 0 and not G.hasBit(q.cl, (me.class or 1) - 1) then return false end
    if q.sf and q.sf % 2 == 1 then return false end                      -- repeatable
    if isDone(id) or isOn(id) then return false end
    for _, p in ipairs(q.pg or {}) do if not isDone(p) then return false end end
    if q.ps and #q.ps > 0 then
        local any = false
        for _, p in ipairs(q.ps) do if isDone(p) then any = true break end end
        if not any then return false end
    end
    for _, x in ipairs(q.ex or {}) do if isDone(x) or isOn(x) then return false end end
    return true
end

local availCache, availFor
local renewing                  -- the list being made anew, a piece a frame
local pickupPts, pickupFor      -- the pick-up points of the current list of suitable quests
function G.available(me)
    me = me or player()
    local key = me.level .. ":" .. tostring(me.race) .. ":" .. tostring(me.class)
    if availCache and (availFor == key or renewing or G.renewAvailable()) then return availCache end
    local out, d = {}, D()
    for id, q in pairs(d.Q) do
        if G.suits(q, id, me, done, onQuest) then out[#out + 1] = id end
    end
    availCache, availFor = out, key
    return out
end
function G.invalidateAvailable() availCache, renewing = nil, nil end
-- After a quest or a level: the old list stays until the new one is there, a few frames later. Looking at every quest at once could take a whole frame.
-- False when there is nothing to keep meanwhile; the next G.available makes it at once then.
G.SLICE = 250
function G.renewAvailable()
    local d = UF.QuestData
    if not (availCache and d and d.Q and C_Timer and C_Timer.After) then G.invalidateAvailable(); return false end
    local me, all, out, id = player(), d.Q, {}, nil
    local job = {}
    renewing = job
    local function step()
        if renewing ~= job then return end
        local q
        for _ = 1, G.SLICE do
            id, q = next(all, id)
            if id == nil then
                availCache, availFor, renewing = out, me.level .. ":" .. tostring(me.race) .. ":" .. tostring(me.class), nil
                G.searchNow()
                return
            end
            if G.suits(q, id, me, done, onQuest) then out[#out + 1] = id end
        end
        C_Timer.After(0, step)
    end
    C_Timer.After(0, step)
    return true
end
-- while the old list is still in use: is this quest one you took or did since?
function G.taken(id) return renewing ~= nil and (onQuest(id) or done(id)) and true or false end

function G.pickupPoints(ids, me)
    local d, out = D(), {}
    me = me or player()
    for _, id in ipairs(ids) do
        local q = d.Q[id]
        for _, nid in ipairs(q.s[1] or {}) do
            local n = d.N[nid]
            if n and (not n.fr or n.fr:find(me.faction, 1, true)) then spawnsOf(n, "Pick up: " .. q.n .. " (" .. (n.n or "?") .. ", level " .. tostring(q.l) .. ")", id, "pickup", out) end
        end
        for _, oid in ipairs(q.s[2] or {}) do
            local o = d.O[oid]
            if o then spawnsOf(o, "Pick up: " .. q.n .. " (" .. (o.n or "?") .. ", level " .. tostring(q.l) .. ")", id, "pickup", out) end
        end
    end
    return out
end

-- zones ranked by how many suitable quests start there: { {map, name, count, low, high}, ... }
function G.zones(me)
    local d = D()
    if not (d and d.Q) then return {} end
    local per = {}
    for _, id in ipairs(G.available(me)) do
        local q = d.Q[id]
        local map = q.z and q.z > 0 and d.Z[q.z]
        if map and map > 0 then
            local z = per[map] or { map = map, count = 0, low = 999, high = 0 }
            z.count = z.count + 1
            local l = q.l or 0
            if l > 0 then z.low, z.high = math.min(z.low, l), math.max(z.high, l) end
            per[map] = z
        end
    end
    local list = {}
    for _, z in pairs(per) do
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(z.map)
        z.name = info and info.name or ("map " .. z.map)
        list[#list + 1] = z
    end
    table.sort(list, function(a, b) if a.count ~= b.count then return a.count > b.count end return a.map < b.map end)
    return list
end

-- ---------------------------------------------------------------------------------------------- the answer
-- the trail: from where you stand, the nearest stop of any quest, then the nearest of the remaining quests from there, and so on. `first` (the
-- focused quest's stop) starts the trail when given, so what follows is what is nearest from there.
-- `rank` (quest id -> number) puts the lowest first and the nearest only among equals.
function G.trail(here, perQuest, limit, first, rank)
    local ranks = {}
    if rank then for qid in pairs(perQuest) do ranks[qid] = rank(qid) end end
    local stops, used, from = {}, {}, here
    if first then
        stops[1] = first
        if first.quest then used[first.quest] = true end
        local cont, wx, wy = G.world(first.map, first.x, first.y)
        from = { cont = cont, wx = wx, wy = wy }
    end
    for _ = #stops + 1, limit or G.TRAIL do
        local best, bestY, bestQ, bestR
        for qid, pts in pairs(perQuest) do
            if not used[qid] then
                local pt, y = G.nearest(from, pts)
                local r = ranks[qid] or 0
                if pt and (not best or r < bestR or (r == bestR and y < bestY)) then best, bestY, bestQ, bestR = pt, y, qid, r end
            end
        end
        if not best then break end
        used[bestQ] = true
        best.yards = bestY
        stops[#stops + 1] = best
        local cont, wx, wy = G.world(best.map, best.x, best.y)
        from = { cont = cont, wx = wx, wy = wy }
    end
    return stops
end

-- what the arrow should point at now: { point, yards, bearing, why, trail, mode } or nil, reason.
-- The search over every spawn runs at most twice a second (G.RESEARCH); in between only the distance and bearing to the chosen stop are
-- measured again, so the arrow still turns smoothly every frame.
G.RESEARCH = 0.5
G.RESEARCH_ACROSS = 2      -- a stop on another continent is no matter of half a second
G.STILL = 5                -- and this long while you stand still and your log does not change: the answer would be the same
local lastAim, lastAt, lastWhy = nil, -1, nil
local lastFrom             -- where you stood at the last search
local function still(here) return lastFrom and lastFrom.cont == here.cont and (lastFrom.wx - here.wx) ^ 2 + (lastFrom.wy - here.wy) ^ 2 < 1 end
function G.searchNow() lastAt = -math.huge end
function G.aim()
    local now = GetTime and GetTime() or 0
    if not lastAim and lastWhy and cacheValid and now > lastAt and now - lastAt < G.RESEARCH then return nil, lastWhy end      -- nothing to point at: not searched every time either
    if lastAim and cacheValid and now - lastAt < G.STILL then
        local here = G.here()
        if not here then return nil, "the game does not give your position here" end
        if now - lastAt < (lastAim.across and G.RESEARCH_ACROSS or G.RESEARCH) or still(here) then
            if lastAim.across == here.cont then return lastAim end
            local _, y, b = G.nearest(here, { lastAim.point })
            if y then lastAim.yards, lastAim.bearing = y, b; return lastAim end
        end
    end
    lastFrom = G.here()
    local a, why = G.search()
    if a then a = G.bySooner(lastFrom, a) end
    lastAim, lastAt, lastWhy = a, now, why
    return a, why
end

-- The same quest in another place, when a flight or a boat gets you there sooner than you walk to the nearest one (Crossing.lua, C.sooner).
function G.bySooner(here, a)
    local id = a.point.quest
    if not (id and here and a.yards and not a.across and a.trail and a.trail[1] == a.point and UF.Crossing and UF.Crossing.sooner) then return a end
    if a.mode == "pickup" or a.mode == "waypoint" or a.mode == "dungeon" then return a end
    local per, same = questTargets(), {}
    for _, pt in ipairs(per[id] or NONE) do if pt.kind == a.point.kind then same[#same + 1] = pt end end
    if #same < 2 then return a end
    local ok, pt = UF.try("Crossing.sooner", UF.Crossing.sooner, here, same, a.point)
    if not (ok and pt) or pt == a.point then return a end
    local _, y, b = G.nearest(here, { pt })
    if not y then return a end
    pt.yards = y
    local trail = { pt }
    if a.mode == "guide" then for i = 2, #a.trail do trail[i] = a.trail[i] end
    else trail = G.trail(here, per, nil, pt, G.lowestFirst() and G.questLevel or nil) end
    local out = {}
    for k, v in pairs(a) do out[k] = v end
    out.point, out.yards, out.bearing, out.trail = pt, y, b, trail
    return out
end

-- nothing of `points` on this continent: the one a boat, a zeppelin or the like brings you to first (Crossing.lua), without yards and bearing
local function across(here, points, mode)
    if not (UF.Crossing and points) then return nil end
    local ok, pt = UF.try("Crossing.across", UF.Crossing.across, here, points)
    if ok and pt then return { point = pt, mode = mode, trail = { pt }, across = here.cont } end
end
G.across = across
function G.again() lastAim, lastWhy, pickupFor = nil, nil, nil end      -- something about the choice was changed: search now

-- What the arrow goes to: nil for everything as described at the top, "open" for quests you still have to finish, "ready" for those ready to turn in.
-- With one of these it is always the closest one, then the next closest: the leveling guide and new quests are left out. A quest YOU focused comes first
-- until it is handed in (1.4.64); one the game focused by itself counts like any other (the arrow then passed a turn-in close by, 1.4.59).
-- "openlow" and "readylow" are the same two with the lowest quest level first, and the closest among those of one level (1.4.60).
G.ONLY = { "all", "open", "ready", "openlow", "readylow" }
G.ONLY_NAMES = { all = "Everything", open = "Quests to finish", ready = "Ready to turn in", openlow = "Finish lowest level", readylow = "Turn in lowest level" }
local ONLY = { open = "open", ready = "ready", openlow = "open", readylow = "ready" }
function G.only() return ONLY[UF.DB().arrowOnly or "all"] end
function G.lowestFirst() local o = UF.DB().arrowOnly; return o == "openlow" or o == "readylow" end
function G.onlyName() return G.ONLY_NAMES[G.only() and UF.DB().arrowOnly or "all"] end
-- the level the quest log shows for a quest, else the data's; one that goes with your own level counts as that
function G.questLevel(id)
    local l
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetInfo then
        local ok, info = pcall(function() local i = C_QuestLog.GetLogIndexForQuestID(id); return i and C_QuestLog.GetInfo(i) end)
        l = ok and type(info) == "table" and info.level or nil
    end
    if not (type(l) == "number" and l > 0) then local d = D(); l = d and d.Q and d.Q[id] and d.Q[id].l end
    return type(l) == "number" and l > 0 and l or UnitLevel and UnitLevel("player") or 1
end
function G.nextOnly(dir)
    local at = 1
    for i, v in ipairs(G.ONLY) do if v == UF.DB().arrowOnly then at = i end end
    local v = G.ONLY[UF.stepIndex(at, #G.ONLY, dir)]
    UF.DB().arrowOnly = v ~= "all" and v or nil
    G.again()
end
-- said in the arrow's place when there is no such quest, so an empty screen does not look like a fault
function G.nothingLeft() local o = G.only(); return o == "ready" and "No quest is ready to turn in" or o == "open" and "No quest left to finish" or nil end

function G.search()
    local d = D()
    local focus = G.focused()
    local way = not focus and G.waypoint() or nil
    if not way and not (d and d.Q) then return nil, G.noData() end
    local here = G.here()
    if not here then return nil, "the game does not give your position here" end
    -- to the nearest class trainer or innkeeper, asked for with a button on the world map (Grind.lua, UF.Trainers)
    if d and d.Q and UF.Trainers and UF.Trainers.running() then
        local ok, a = UF.try("Trainer way", UF.Trainers.guide, here)
        if ok and a then return a end
    end
    -- on the way to a dungeon and its quests, chosen in the window of the dungeons (Grind.lua); a quest you focus yourself comes first
    if d and d.Q and UF.Grind and UF.Grind.run and not (focus and G.picked()) and UF.Grind.run() then
        local ok, a = UF.try("Dungeon way", UF.Grind.guide, here, questTargets())
        if ok and a then return a end
    end
    -- the waypoint you put on the map yourself, while no quest is focused (a flight path pin sets it too, FlightPaths.lua)
    if way then
        local pt, y, b = G.nearest(here, { way })
        if pt then return { point = pt, yards = y, bearing = b, mode = "waypoint", trail = { pt } } end
        local over = across(here, { way }, "waypoint")
        if over then return over end
        if not (d and d.Q) then return nil, G.noData() end
    end
    local per, skip = questTargets(), UF.Leveling and UF.Leveling.enabled() and UF.Leveling.mine().quests or NONE
    if next(skip) then              -- a quest you told the guide to skip is not the nearest one either, unless you focus it
        local rest = {}
        for id, pts in pairs(per) do if id == focus or not skip[id] then rest[id] = pts end end
        per = rest
    end
    local only = G.only()
    local first = focus and (not only or G.picked()) and per[focus] or nil
    if only then
        local kept = {}
        for id, pts in pairs(per) do if pts[1] and (pts[1].kind == "turnin") == (only == "ready") then kept[id] = pts end end
        per = kept
    end
    if first and #first > 0 then
        local pt, y, b = G.nearest(here, first)
        if pt then
            pt.yards = y
            return { point = pt, yards = y, bearing = b, mode = "focused", trail = G.trail(here, per, nil, pt) }
        end
        local over = across(here, first, "focused")
        if over then return over end
    end
    if UF.Leveling and not focus and not only then
        local ok, a = UF.try("Leveling.search", UF.Leveling.search, here, per, player())
        if ok and a then return a end
    end
    local trail = G.trail(here, per, nil, nil, G.lowestFirst() and G.questLevel or nil)
    if trail[1] then
        local pt = trail[1]
        local _, y, b = G.nearest(here, { pt })
        return { point = pt, yards = y, bearing = b, mode = only == "ready" and "turnins" or "nearest", trail = trail }
    end
    local all = {}
    for _, pts in pairs(per) do for _, p in ipairs(pts) do all[#all + 1] = p end end
    local over = across(here, all, "nearest")                  -- your quests across the water come before new ones here
    if over then return over end
    if only then return nil, G.nothingLeft() end
    local me = player()
    local ids = G.available(me)
    if pickupFor ~= ids then
        local want = {}
        for _, id in ipairs(ids) do if not skip[id] then want[#want + 1] = id end end
        pickupPts, pickupFor = G.pickupPoints(want, me), ids
    end   -- built once per list of suitable quests, not twice a second
    local pt, y, b = G.nearest(here, pickupPts)
    if pt then return { point = pt, yards = y, bearing = b, mode = "pickup", trail = { pt } } end
    return nil, "nothing to do on this continent: no quest in your log has a place here and no suitable quest starts here"
end

-- Are you in the blue area the game draws on the map for this stop's quest? Only for what is done in an area (not for people you talk to). An area is
-- flat: under or above the stop is not there yet, and neither is another area of the same quest, further off than G.AREA.
-- C_Minimap.IsInsideQuestBlob is what the game's own quest list asks (Blizzard_ObjectiveTrackerShared.lua:133).
G.AREA = 150
G.IN_AREA = { kill = true, loot = true, use = true, go = true }
function G.areaOn() return UF.DB().arrowArea ~= false end
function G.toggleArea() UF.DB().arrowArea = not G.areaOn() end
function G.inArea(pt, yards)
    if not (G.areaOn() and pt and pt.quest and G.IN_AREA[pt.kind] and yards and yards < G.AREA and C_Minimap and C_Minimap.IsInsideQuestBlob) then return false end
    local ok, inside = pcall(C_Minimap.IsInsideQuestBlob, pt.quest)
    if not ok or (issecretvalue and issecretvalue(inside)) or not inside then return false end
    local here = G.here()
    return not (here and UF.QuestTrail and UF.QuestTrail.apart(pt, here))
end

-- The item to use for a quest, once you are where it is used: at the arrow's stop, or in the area of another quest you have. The game names it for some
-- quests (the item its quest list shows); else it is what the quest handed you or needs along the way (D.U), when you carry it and it does something.
-- Something to wear is left out: the button would put it on.
G.ITEM_NEAR = 60        -- yards to the stop, where the game draws no area
function G.itemOn() return UF.DB().questItem ~= false end
function G.toggleItem() UF.DB().questItem = not G.itemOn() end
local function known(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local function carried(id)
    local n = known(C_Item.GetItemCount(id))
    return type(n) == "number" and n > 0
end
function G.itemOf(questID)
    if not (C_Item and C_Item.GetItemCount and C_Item.GetItemSpell) then return nil end
    local at = GetQuestLogSpecialItemInfo and C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID)
    local link = at and known(GetQuestLogSpecialItemInfo(at))
    local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    if id and carried(id) then return id end
    local d = D()
    for _, i in ipairs(d and d.U and d.U[questID] or NONE) do
        if carried(i) and C_Item.GetItemSpell(i) and not (C_Item.IsEquippableItem and C_Item.IsEquippableItem(i)) then return i end
    end
end
local function inBlob(questID)
    if not (C_Minimap and C_Minimap.IsInsideQuestBlob) then return false end
    local ok, inside = pcall(C_Minimap.IsInsideQuestBlob, questID)
    return ok and known(inside) and true or false
end
local itemFor, itemAt, itemId
function G.questItem(stop, yards, there)
    if not G.itemOn() then return nil end
    local t, quest = GetTime(), stop and G.IN_AREA[stop.kind] and stop.quest or nil
    local near = quest and (there or yards and yards < G.ITEM_NEAR) and quest or nil
    if itemAt and itemFor == near and t >= itemAt and t - itemAt < 0.5 then return itemId end
    itemFor, itemAt, itemId = near, t, near and G.itemOf(near) or nil
    if itemId then return itemId end
    for _, id in ipairs(G.logQuests()) do
        if id ~= near and not isComplete(id) then
            local item = G.itemOf(id)
            if item and inBlob(id) then itemId = item; break end
        end
    end
    return itemId
end

-- what to show for an aim: the stop, its yards, its bearing, and whether you are in its area already. A stop of G.STAY, a focused quest and the narrow choices stay until they are done. Closer than
-- G.ARRIVE to any other stop, the next one of the trail is taken,
-- measured from where you stand (kept at the first one when the game cannot measure the next).
function G.showing(a)
    if G.inArea(a.point, a.yards) then return a.point, a.yards, a.bearing, true end
    -- a quest you focused, or one of a kind you chose, is not left before it is done (the author's report: at the turn-in the arrow went on, 1.4.61)
    if G.STAY[a.point.kind] or a.mode == "focused" or G.only() then return a.point, a.yards, a.bearing end
    if a.yards and a.yards < G.ARRIVE and a.trail and a.trail[2] then
        local here = G.here()
        if here and not (UF.QuestTrail and UF.QuestTrail.apart(a.point, here)) then      -- right above or below it is not there yet
            local _, y, b = G.nearest(here, { a.trail[2] })
            if y then return a.trail[2], y, b end
        end
    end
    return a.point, a.yards, a.bearing
end

-- /ubf guide: the trail and where to level
function G.report()
    local a, why = G.aim()
    if not a then UF.say("Quest guide: " .. tostring(why)) else
        UF.say(("Quest guide (%s): %s, "):format(a.mode, a.point.label or "?") .. (a.across and "on another continent" or ("%.0f yd"):format(a.yards or 0)))
        for i, s in ipairs(a.trail or {}) do
            if i > 1 then UF.say(string.format("  then %s, %.0f yd from the stop before", s.label or "?", s.yards or 0)) end
        end
    end
    if not D() then UF.say("Quest guide: " .. G.noData()); return end
    local me = player()
    local z = G.zones(me)
    if #z == 0 then UF.say("No quest in the data suits level " .. me.level .. " for you."); return end
    UF.say("Where to level at " .. me.level .. " (quests that suit you):")
    for i = 1, math.min(4, #z) do
        UF.say(string.format("  %s: %d quests, levels %d-%d", z[i].name, z[i].count, z[i].low, z[i].high))
    end
end

-- the quest log and levels change: the cached targets are read again
local ev = CreateFrame and CreateFrame("Frame")
if ev then
    for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "UNIT_QUEST_LOG_CHANGED", "SUPER_TRACKING_CHANGED", "USER_WAYPOINT_UPDATED", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD" }) do
        UF.try("QuestGuide registers " .. e, ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", function(_, e)
        G.logChanged()
        if e ~= "QUEST_LOG_UPDATE" and e ~= "UNIT_QUEST_LOG_CHANGED" and e ~= "SUPER_TRACKING_CHANGED" and e ~= "USER_WAYPOINT_UPDATED" then UF.try("QuestGuide.renewAvailable", G.renewAvailable) end
    end)
end

----------------------------------------------------------------------
-- Drop the unfinished quests of one zone (the author's request, 1.4.75). The zones are the headings of the quest log. What is ready to turn in
-- stays, and so does what the game does not let you drop. The steps are the game's own (QuestMapFrame.lua, QuestMapQuestOptions_AbandonQuest).
-- It always asks first, with the names, and drops only what the question named and what is still unfinished at that moment.
----------------------------------------------------------------------
local L = {}
G.Drop = L
local function started(id)
    for _, o in ipairs(C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(id) or NONE) do
        if o.finished or (type(o.numFulfilled) == "number" and o.numFulfilled > 0) then return true end
    end
    return false
end
local function droppable(id)
    return not isComplete(id) and not (C_QuestLog.CanAbandonQuest and not C_QuestLog.CanAbandonQuest(id))
end
-- { { name = zone, quests = { { id, title } } } } in the order of the log; zones with nothing to drop are left out
function L.zones()
    local out, zone = {}, nil
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and C_QuestLog.AbandonQuest) then return out end
    for i = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
        local q = C_QuestLog.GetInfo(i)
        if q and q.isHeader then zone = { name = q.title or "?", quests = {} }
        elseif q and zone and not q.isHidden and not q.isTask and not q.isBounty and q.questID and q.questID > 0 and droppable(q.questID) then
            if #zone.quests == 0 then out[#out + 1] = zone end
            zone.quests[#zone.quests + 1] = { id = q.questID, title = q.title or "?" }
        end
    end
    return out
end
-- the zone you chose; else the one you are in; else the first
function L.zone()
    local all = L.zones()
    local here = GetRealZoneText and GetRealZoneText()
    local mine
    for i, z in ipairs(all) do
        if z.name == L.chosen then return z, i, all end
        if z.name == here then mine = i end
    end
    return all[mine or 1], mine or 1, all
end
function L.name() local z = L.zone(); return z and z.name or "None" end
function L.next(dir)
    local _, i, all = L.zone()
    if #all > 0 then L.chosen = all[(i - 1 + (dir or 1)) % #all + 1].name end
end
function L.count() local z = L.zone(); return z and #z.quests or 0 end
function L.ask()
    local z = L.zone()
    if not z then return end
    local names = {}
    for _, q in ipairs(z.quests) do names[#names + 1] = q.title .. (started(q.id) and " (started)" or "") end
    L.asked = z
    StaticPopup_Show("UBERMOCFOREVER_DROPQUESTS", ("%d unfinished %s in %s"):format(#names, #names == 1 and "quest" or "quests", z.name), table.concat(names, "\n"))
end
function L.drop()
    local z = L.asked
    L.asked = nil
    if not z then return 0 end
    local was, n = C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest(), 0
    for _, q in ipairs(z.quests) do
        if C_QuestLog.IsOnQuest(q.id) and droppable(q.id) then
            C_QuestLog.SetSelectedQuest(q.id)
            C_QuestLog.SetAbandonQuest()
            if C_QuestLog.GetAbandonQuest() == q.id then      -- never another quest than the one meant
                C_QuestLog.AbandonQuest()
                n = n + 1
                -- the arrow does not send you back for it, until you take it again
                local V = UF.Leveling
                if V and V.mine then local skip = V.mine().quests; skip[q.id] = skip[q.id] or "dropped" end
            end
        end
    end
    if was and was > 0 and C_QuestLog.IsOnQuest(was) then C_QuestLog.SetSelectedQuest(was) end
    G.invalidate(); G.invalidateAvailable()
    if UF.Leveling and UF.Leveling.forget then UF.Leveling.forget() end
    G.again()
    UF.say(("Dropped %d %s in %s."):format(n, n == 1 and "quest" or "quests", z.name))
    return n
end
function L.taken(id)
    local V = UF.Leveling
    local skip = V and V.mine and V.mine().quests
    if skip and skip[id] == "dropped" then skip[id] = nil; G.invalidateAvailable(); if V.forget then V.forget() end; G.again() end
end
if CreateFrame then
    local f = CreateFrame("Frame")
    UF.try("Dropped quests register QUEST_ACCEPTED", f.RegisterEvent, f, "QUEST_ACCEPTED")
    f:SetScript("OnEvent", function(_, _, id) UF.try("QuestGuide.taken", L.taken, id) end)
end

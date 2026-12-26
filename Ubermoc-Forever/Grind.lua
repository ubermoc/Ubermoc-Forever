----------------------------------------------------------------------
-- Ubermoc Forever: grinding spots for your level (UF.Grind), 1.4.24. A window with the best spots on the left and, for the highlighted one, a
-- small map, the area and every mob worth killing there with its level on the right. A puts your waypoint on it, the bumpers change the level, X on a
-- dungeon has the quest arrow fetch its quests first, Y gives the arrow back to the leveling guide.
-- Above the spots stand the two best dungeons for the level (1.4.36), with the quests you have not done there.
-- The spots are in GrindSpots.lua and the dungeons in Dungeons.lua (both generated); where they come from: docs/RESEARCH-GRINDING.md.
-- Only the game's own art: its window, its zone maps (C_Map.GetMapArtLayerTextures, drawn like Blizzard_MapCanvasDetailLayer.lua) and its waypoint pin.
----------------------------------------------------------------------
local _, UF = ...
local V = {}
UF.Grind = V

V.SHOW = 7              -- how many cards the list shows
V.DUNGEONS = 2          -- how many of them are dungeons, when there are any for the level
V.LOW, V.TOP = 5, 60    -- the levels there are spots for
V.ISLE = 2521           -- Zephras Isle, for the Skyborne only

local function value(s, me, here)
    if s[8] and s[8] ~= me.side then return nil end
    if s[1] == V.ISLE and me.race ~= 95 and me.race ~= 96 then return nil end
    local level = math.max(V.LOW, math.min(V.TOP, me.level))
    if s[4] > level + 1 or s[5] < level - 3 then return nil end
    local v = math.abs((s[4] + s[5]) / 2 - (level - 0.5))       -- mobs of your level or one below are the best
    if s.fast then v = v - 0.4 end
    if s.xp then v = v - 0.4 end
    if s.busy then v = v + 0.4 end
    if here then
        local cont, x, y = UF.QuestGuide.world(s[1], s[2] / 100, s[3] / 100)
        if cont ~= here.cont then v = v + 2
        elseif x then v = v + math.min(1.5, math.sqrt((x - here.wx) ^ 2 + (y - here.wy) ^ 2) / 4000) end
    end
    return v
end

-- the best spots for a level (yours when none is given), best first
function V.list(level)
    local p = UF.QuestGuide.player()
    local me = { level = level or p.level or 1, race = p.race, side = p.faction }
    local here, out = UF.QuestGuide.here(), {}
    for _, s in ipairs(UF.GRIND) do
        local v = value(s, me, here)
        if v then out[#out + 1] = { s = s, v = v } end
    end
    table.sort(out, function(a, b) if a.v ~= b.v then return a.v < b.v end return a.s[2] < b.s[2] end)
    local top = {}
    for i = 1, math.min(V.SHOW, #out) do top[i] = out[i].s end
    return top, me.level
end

----------------------------------------------------------------------
-- Dungeons. Nobody has published timed experience for them in Forever, so the order is worked out: how well the level fits, the quests you have
-- not done there (most of a dungeon's experience), what players pick at that level, and how hard the entrance is to reach for your side.
----------------------------------------------------------------------
local CITY = { [1453] = "A", [1455] = "A", [1454] = "H", [1458] = "H" }
-- the quests of a dungeon that you can take at this level and have not done: { { name, level } }, the lowest first
function V.quests(d, me)
    local G, out, seen = UF.QuestGuide, {}, {}
    local done = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    for _, q in ipairs(UF.DUNGEON_QUESTS[d[7]] or {}) do
        if q[4] <= me.level and not seen[q[2]] and G.hasBit(q[5], G.raceBit(me.race)) and G.hasBit(q[6], (me.class or 1) - 1) and not (done and done(q[1])) then
            seen[q[2]] = true
            out[#out + 1] = { q[2], q[3], id = q[1] }
        end
    end
    return out
end
local function picked(d, me) local p = d[me.side]; return p and me.level >= p[1] and me.level <= p[2] end
local function dungeonValue(d, me, here, quests)
    if me.level < d[4] or me.level > d[5] then return nil end
    local enemy = d.home ~= "N" and d.home ~= me.side
    if enemy and CITY[d[1]] and quests == 0 then return nil end       -- in the other side's city, with nothing to do there
    local v = math.abs(me.level - (d[4] + (d[5] - d[4]) * 0.4)) / math.max(2, (d[5] - d[4]) / 2) - 0.25 * math.min(5, quests)
    if picked(d, me) then v = v - 1 end
    if enemy then v = v + (CITY[d[1]] and 2 or 0.5) end
    if here then
        local cont, x, y = UF.QuestGuide.world(d[1], d[2] / 100, d[3] / 100)
        if cont ~= here.cont then v = v + 0.5
        elseif x then v = v + math.min(0.5, math.sqrt((x - here.wx) ^ 2 + (y - here.wy) ^ 2) / 12000) end
    end
    return v
end
-- the best dungeons for a level (yours when none is given), best first: { { d = dungeon, quests = ..., pick = players' pick } }
function V.dungeons(level)
    local p = UF.QuestGuide.player()
    local me = { level = level or p.level or 1, race = p.race, class = p.class, side = p.faction }
    local here, out = UF.QuestGuide.here(), {}
    for _, d in ipairs(UF.DUNGEONS) do
        local quests = V.quests(d, me)
        local v = dungeonValue(d, me, here, #quests)
        if v and v < 1.5 then out[#out + 1] = { d = d, v = v, quests = quests, pick = picked(d, me), side = me.side } end
    end
    table.sort(out, function(a, b) if a.v ~= b.v then return a.v < b.v end return a.d[6] < b.d[6] end)
    while #out > V.DUNGEONS do out[#out] = nil end
    return out
end
function V.questsText(n) return n == 0 and "No quests left for you" or n == 1 and "1 quest for you" or n .. " quests for you" end
function V.dungeonRemarks(e)
    local out = {}
    if #e.quests > 0 then out[1] = V.questsText(#e.quests) .. ". Take them before you go in: they are most of the experience." end
    if e.pick then out[#out + 1] = "A popular pick for this level in Classic." end
    local note = e.d.note
    if type(note) == "table" then note = note[e.side] end
    out[#out + 1] = note
    if e.d.home ~= "N" and e.d.home ~= e.side then out[#out + 1] = "It is on the other side's ground." end
    return table.concat(out, "\n")
end

----------------------------------------------------------------------
-- The way to a dungeon with its quests (1.4.91): the arrow leads to everyone who has one of them for you, the nearest first, then to the entrance. A quest
-- that comes at the end of others leads through those. It ends when you walk into a dungeon, when you take the arrow somewhere else from this window,
-- or with X again. A quest YOU focus, and a waypoint you set afterwards, come first meanwhile. The choice is kept for each character.
----------------------------------------------------------------------
local function runs() local d = UF.DB(); d.dungeonRun = d.dungeonRun or {}; return d.dungeonRun, UF.guid() or "?" end
local function wayKey()
    local w = UF.QuestGuide.waypoint()
    return w and ("%s:%.4f:%.4f"):format(tostring(w.map), w.x, w.y) or nil
end
-- the dungeon you are on the way to, and what is kept about it
function V.run()
    local all, me = runs()
    local r = all[me]
    for _, d in ipairs(r and UF.DUNGEONS or {}) do if d[6] == r.name then return d, r end end
end
function V.stop()
    local all, me = runs()
    if not all[me] then return end
    all[me] = nil
    UF.QuestGuide.again()
end
function V.start(d)
    local all, me = runs()
    all[me] = { name = d[6], way = wayKey() }
    if UF.QuestGuide.focused() then UF.try("Dungeon: no quest is focused now", C_SuperTrack.SetSuperTrackedQuestID, 0) end
    UF.QuestGuide.again()
    UF.say("The quest arrow leads you to the quests of " .. d[6] .. ", then to its entrance." .. (UF.QuestArrow.cfg().on and "" or " It is switched off: turn it on, on the Quests page."))
end

-- Back to what the arrow does by itself, the leveling guide or your quests: the waypoint, the way to a dungeon and a quest you focused all go before it.
-- nil when nothing does; else what it follows now, in words.
function V.away()
    local G, d = UF.QuestGuide, V.run()
    if G.focused() and G.picked() then return "a quest you focused" end
    if d and (not wayKey() or wayKey() == select(2, V.run()).way) then return "the way to " .. d[6] end
    if G.focused() then return "the focused quest" end
    return wayKey() and "your map waypoint" or nil
end
function V.homeName() return UF.Leveling and UF.Leveling.enabled() and (UF.QuestGuide.player().level or 1) < UF.Leveling.TOP and "Leveling guide" or "Your quests" end
function V.dropWaypoint()
    if C_Map.ClearUserWaypoint and UF.QuestGuide.waypoint() then UF.try("Dungeons: the waypoint goes", C_Map.ClearUserWaypoint) end
end
function V.goBack()
    if not V.away() then return false end
    V.stop()
    V.dropWaypoint()
    if UF.QuestGuide.focused() then UF.try("Dungeons: no quest is focused now", C_SuperTrack.SetSuperTrackedQuestID, 0) end
    UF.QuestGuide.again()
    UF.say(V.homeName() == "Leveling guide" and "The quest arrow follows the leveling guide again." or "The quest arrow goes on with your quests.")
    return true
end

local places = {}               -- quest -> the places it is picked up at
local function placesOf(id, me)
    places[id] = places[id] or UF.QuestGuide.pickupPoints({ id }, me)
    return places[id]
end
-- what is to be done for one quest of a dungeon now, put into `out` (quest -> places); `log`: the places of the quests you have
function V.toGet(id, me, log, out, first, seen)
    local G = UF.QuestGuide
    local q = G.data().Q[id]
    if not q or seen[id] or G.isDone(id) then return end
    seen[id] = true
    if log[id] then                               -- you have it: one of the dungeon's own is done in there, one that comes before it is done now
        if not first and #log[id] > 0 then out[id] = log[id] end
        return
    end
    if (q.r or 1) > me.level or not G.hasBit(q.ra, G.raceBit(me.race)) or q.cl and q.cl > 0 and not G.hasBit(q.cl, (me.class or 1) - 1) then return end
    for _, x in ipairs(q.ex or {}) do if G.isDone(x) or log[x] then return end end
    local open = false
    for _, p in ipairs(q.pg or {}) do             -- all of these come before it
        if not G.isDone(p) then open = true; V.toGet(p, me, log, out, false, seen) end
    end
    local any, had = q.ps and #q.ps > 0, nil      -- one of these does
    for _, p in ipairs(q.ps or {}) do
        if G.isDone(p) then any = false elseif log[p] then had = p end
    end
    if any then
        open = true
        if had then V.toGet(had, me, log, out, false, seen)
        else for _, p in ipairs(q.ps) do V.toGet(p, me, log, out, false, seen) end end
    end
    if not open and q.s and (q.s[1] or q.s[2]) then
        local pts = placesOf(id, me)
        if #pts > 0 then out[id] = pts end
    end
end

local doors = {}
local function door(d)
    doors[d] = doors[d] or { map = d[1], x = d[2] / 100, y = d[3] / 100, label = d[6] .. ": the entrance", kind = "enter" }
    return doors[d]
end
-- for QuestGuide.lua (G.search): where the arrow goes on the way to a dungeon, or nil
function V.guide(here, log)
    local d, r = V.run()
    local G = UF.QuestGuide
    if not d or wayKey() and wayKey() ~= r.way then return nil end
    local data = G.data()
    if not (data and data.Q) then return nil end
    local me = G.player()
    me.side = me.faction
    local out, skip = {}, UF.Leveling and UF.Leveling.mine().quests or {}
    for _, m in ipairs(V.quests(d, me)) do if not skip[m.id] then V.toGet(m.id, me, log, out, true, {}) end end
    local trail, last = G.trail(here, out), door(d)
    if trail[1] then
        if #trail < G.TRAIL then trail[#trail + 1] = last end
    else trail[1] = last end                      -- nothing left to fetch on this side of the water
    local _, y, b = G.nearest(here, { trail[1] })
    if y then return { point = trail[1], yards = y, bearing = b, mode = "dungeon", trail = trail } end
    return G.across(here, { last }, "dungeon")
end

local inside = CreateFrame("Frame")
inside:RegisterEvent("PLAYER_ENTERING_WORLD")
function V.entered()
    local is, kind = false, nil
    if IsInInstance then is, kind = IsInInstance() end
    if not (is and kind == "party") then return end
    V.stop()
    -- you are where the waypoint led: outside again, the arrow goes on by itself
    local w = UF.QuestGuide.waypoint()
    for _, d in ipairs(w and UF.DUNGEONS or {}) do
        if d[1] == w.map and math.abs(d[2] / 100 - w.x) < 0.001 and math.abs(d[3] / 100 - w.y) < 0.001 then V.dropWaypoint(); return end
    end
end
inside:SetScript("OnEvent", function() UF.try("Dungeon entered", V.entered) end)

----------------------------------------------------------------------
-- The words
----------------------------------------------------------------------
local HAVE = "|A:common-icon-checkmark:13:13|a "      -- before a quest you have already
function V.zone(s) return UF.Leveling.nameOf(s[1]) end
function V.range(low, high) return low == high and tostring(low) or (low .. " - " .. high) end
function V.mobNames(s)
    local out = {}
    for i, m in ipairs(s[7]) do out[i] = m[1] end
    return table.concat(out, ", ")
end
-- what players say about it, one thing a line
function V.remarks(s)
    local out = {}
    if s.xp then out[#out + 1] = ("A player timed about %d,%03d experience an hour here."):format(math.floor(s.xp / 1000), s.xp % 1000) end
    if s.fast or s.busy then
        out[#out + 1] = "Players say it " .. (s.fast and s.busy and "respawns fast and is often crowded." or s.fast and "respawns fast." or "is often crowded.")
    end
    if s.skin then out[#out + 1] = "Beasts here can be skinned." end
    return table.concat(out, "\n")
end
-- the game's own colour for a mob of this level
local function levelColor(level)
    local get = _G.GetCreatureDifficultyColor
    local c = get and get(level)
    if c then return c.r, c.g, c.b end
    return 1, 0.82, 0
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
local W, H, LIST_W, CARD_H, HEAD_H = 800, 556, 412, 58, 22
local MAP_W, MAP_H, TEXT_W = 300, 200, 336
local BELOW = -10 - MAP_H           -- the lower edge of the map
local win, legend, cards, entry, back, level, marked
local hint              -- what the buttons do for the highlighted one
local detail = { dungeon = {} }          -- dungeon: what V.dungeons said about the ones in the list

local function text(parent, font, justify, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    if width then fs:SetWidth(width) end
    return fs
end

-- the zone's map as the game draws it, made small
local function drawMap(s)
    local f = detail.map
    for _, t in ipairs(f.tiles) do t:Hide() end
    local layers = C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(s[1])
    local layer = layers and layers[1]
    local art = layer and C_Map.GetMapArtLayerTextures(s[1], 1)
    if art and #art > 0 then
        local kx, ky = MAP_W / layer.layerWidth, MAP_H / layer.layerHeight
        local cols = math.ceil(layer.layerWidth / layer.tileWidth)
        for i, file in ipairs(art) do
            local t = f.tiles[i] or f:CreateTexture(nil, "BACKGROUND")
            f.tiles[i] = t
            t:SetTexture(file)
            t:SetSize(layer.tileWidth * kx, layer.tileHeight * ky)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", f, "TOPLEFT", ((i - 1) % cols) * layer.tileWidth * kx, -math.floor((i - 1) / cols) * layer.tileHeight * ky)
            t:Show()
        end
    end
    detail.pin:ClearAllPoints()
    detail.pin:SetPoint("CENTER", f, "TOPLEFT", s[2] / 100 * MAP_W, -s[3] / 100 * MAP_H)
end

local function showDetail(s)
    if not s or detail.now == s then return end
    detail.now = s
    UF.try("Grind map", drawMap, s)
    detail.title:SetText(s[6])
    local e = detail.dungeon[s]
    detail.zone:SetText(e and ("%s, for level %d to %d"):format(V.zone(s), s[4], s[5]) or V.zone(s))
    local rows = e and e.quests or s[7]
    if #rows > #detail.mobs then
        local short = {}
        for i = 1, #detail.mobs - 1 do short[i] = rows[i] end
        short[#detail.mobs] = { "and " .. (#rows - #short) .. " more" }
        rows = short
    end
    for i, r in ipairs(detail.mobs) do
        local m = rows[i]
        local have = m and m.id and C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(m.id)
        r.name:SetText(m and (have and HAVE or "") .. m[1] or "")
        r.level:SetText(m and m[2] and V.range(m[2], m[3] or m[2]) or "")
        if m and m[2] then r.level:SetTextColor(levelColor(m[3] or m[2])) end
    end
    detail.note:ClearAllPoints()
    detail.note:SetPoint("TOPLEFT", detail.map:GetParent(), "TOPLEFT", 11, BELOW - 58 - #rows * 17)
    detail.note:SetText(e and V.dungeonRemarks(e) or V.remarks(s))
    hint(s)
end

local restX, restY
local function rest() if GetCursorPosition then restX, restY = GetCursorPosition() end end
local function mouseMoved()
    if not (restX and GetCursorPosition) then return true end
    local x, y = GetCursorPosition()
    return x ~= restX or y ~= restY
end

local function card()
    local b = CreateFrame("Button", nil, win)
    b:SetSize(LIST_W, CARD_H)
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    local rule = UF.Rows.color(b, "BACKGROUND", 1, 1, 1, 0.07)
    rule:SetPoint("BOTTOMLEFT", 4, 0); rule:SetPoint("BOTTOMRIGHT", -4, 0); rule:SetHeight(1)
    UF.Look.art(b, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.06)
    UF.Rows.focusBox(b)
    b.area = text(b, "GameFontNormalLarge", "LEFT", LIST_W - 124)
    b.area:SetPoint("TOPLEFT", 12, -7)
    b.level = text(b, "GameFontNormalLarge", "RIGHT", 72)
    b.level:SetPoint("TOPRIGHT", -12, -7)
    b.zone = text(b, "GameFontHighlightSmall", "RIGHT", 150)
    b.zone:SetPoint("BOTTOMRIGHT", -12, 9)
    b.mobs = text(b, "GameFontHighlightSmall", "LEFT", LIST_W - 186)
    b.mobs:SetPoint("BOTTOMLEFT", 12, 9)
    b.mobs:SetTextColor(0.75, 0.75, 0.75)
    b.here = b:CreateTexture(nil, "OVERLAY")
    b.here:SetSize(20, 20); b.here:SetPoint("LEFT", b, "LEFT", LIST_W - 108, 10)
    UF.try("Grind pin", b.here.SetAtlas, b.here, "Waypoint-MapPin-Tracked")
    b.here:Hide()
    b:SetScript("OnClick", function(_, button)
        UF.Nav.SetFocus(b); showDetail(b.spot)
        if button == "RightButton" then V.lead(b.spot) else V.go(b.spot) end
    end)
    -- a mouse that lies still does not take the highlight from the controller
    b:SetScript("OnEnter", function() if b.spot and mouseMoved() then UF.Nav.SetFocus(b); showDetail(b.spot) end end)
    return b
end

local function shownCards()
    local out = {}
    for _, b in ipairs(cards) do if b.spot then out[#out + 1] = { b } end end
    return out
end
local function mark()
    local way = V.run() or marked
    for _, b in ipairs(cards) do b.here:SetShown(b.spot ~= nil and b.spot == way) end
end
function hint(s)
    local t, e = { PAD1 = "Take me there", PAD2 = "Back", PADLSHOULDER = "", PADRSHOULDER = "Level" }, detail.dungeon[s]
    if s and V.run() == s then t.PAD3 = "Stop" elseif e and #e.quests > 0 then t.PAD3 = "Its quests first" end
    if V.away() then t.PAD4 = V.homeName() end
    legend:Set(t)
end
-- X on a dungeon: the way to its quests and then to it, or no longer
function V.lead(s)
    local e = s and detail.dungeon[s]
    if s and V.run() == s then V.stop(); UF.say("The quest arrow goes on with your own quests.")
    elseif e and #e.quests > 0 then marked = nil; V.start(s); UF.Look.sound("place")
    else return end
    mark(); hint(s)
end

local function fill(l)
    level = l
    rest()
    local best, spots, list, y = V.dungeons(l), V.list(l), {}, -60
    detail.dungeon = {}
    for i, e in ipairs(best) do list[i] = e.d; detail.dungeon[e.d] = e end
    for _, s in ipairs(spots) do if #list < V.SHOW then list[#list + 1] = s end end
    local function heading(h)
        h:ClearAllPoints(); h:SetPoint("TOPLEFT", win, "TOPLEFT", 16, y - 4)
        y = y - HEAD_H
        h.line:ClearAllPoints(); h.line:SetPoint("TOPLEFT", win, "TOPLEFT", 12, y + 3)
    end
    win.heads[1]:SetShown(#best > 0)
    win.heads[1].line:SetShown(#best > 0)
    if #best > 0 then heading(win.heads[1]) end
    for i, b in ipairs(cards) do
        local s = list[i]
        if i == #best + 1 then heading(win.heads[2]) end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", win, "TOPLEFT", 12, y)
        y = y - CARD_H
        b.spot = s
        b:SetShown(s ~= nil)
        if s then
            b.area:SetText(s[6])
            b.level:SetText(V.range(s[4], s[5]))
            b.level:SetTextColor(levelColor(s[5]))
            b.zone:SetText(V.zone(s))
            local e = detail.dungeon[s]
            b.mobs:SetText(e and V.questsText(#e.quests) or V.mobNames(s))
        end
    end
    win.head:SetText("Level " .. level)
    mark()
    UF.Nav.ClearFocus()
    detail.now = nil
    if list[1] then UF.Nav.SetFocus(cards[1]); showDetail(list[1]) end
end
function V.turn(dir)
    local l = math.max(V.LOW, math.min(V.TOP, level + dir))
    if l ~= level then UF.Look.sound("tab"); fill(l) end
end

-- the map waypoint on a spot; the quest arrow follows it while no quest is focused
function V.go(s)
    if not s then return false end
    if not UF.FlightPaths.goTo({ map = s[1], x = s[2] / 100, y = s[3] / 100, name = V.zone(s) .. ", " .. s[6] }) then
        UF.say("The game does not allow a waypoint there.")
        return false
    end
    marked = s
    V.stop()                 -- there, and not first to a dungeon's quests
    UF.Look.sound("place")
    if cards then mark(); hint(s) end
    return true
end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverGrind", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverGrind", UIParent, "BackdropTemplate")
    if not (ok and f) then UF.Look.dialog(win) end
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, win) end
    if win.SetTitle then UF.try("Grind title", win.SetTitle, win, "Dungeons and grinding spots") end
    win:SetSize(W, H)
    win:SetPoint("CENTER")
    win:SetFrameStrata("FULLSCREEN")         -- over the options window it is opened from
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverGrind") end
    win.head = text(win, "GameFontNormalLarge", "CENTER")
    win.head:SetPoint("TOP", win, "TOPLEFT", 12 + LIST_W / 2, -36)
    win.lb = text(win, "GameFontNormalLarge")
    win.lb:SetPoint("RIGHT", win.head, "LEFT", -12, 0)
    win.rb = text(win, "GameFontNormalLarge")
    win.rb:SetPoint("LEFT", win.head, "RIGHT", 12, 0)

    cards = {}
    for i = 1, V.SHOW do cards[i] = card() end
    win.heads = { text(win, "GameFontNormal"), text(win, "GameFontNormal") }
    win.heads[1]:SetText("Best dungeons for this level")
    win.heads[2]:SetText("Grinding spots")
    for _, h in ipairs(win.heads) do h.line = UF.Look.divider(win, LIST_W) end

    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", win, "TOPLEFT", LIST_W + 18, -66)
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 34)
    UF.Look.well(side)
    detail.map = CreateFrame("Frame", nil, side)
    detail.map.tiles = {}
    detail.map:SetSize(MAP_W, MAP_H)
    detail.map:SetPoint("TOP", 0, -10)
    UF.Look.rim(side, detail.map)
    if detail.map.SetClipsChildren then detail.map:SetClipsChildren(true) end      -- the last pictures of a map reach past its edge
    detail.pin = detail.map:CreateTexture(nil, "OVERLAY")
    detail.pin:SetSize(30, 30)
    UF.try("Grind pin", detail.pin.SetAtlas, detail.pin, "Waypoint-MapPin-Tracked")
    detail.title = text(side, "GameFontNormalLarge", "LEFT", TEXT_W)
    detail.title:SetPoint("TOPLEFT", side, "TOPLEFT", 11, BELOW - 8)
    detail.zone = text(side, "GameFontHighlight", "LEFT", TEXT_W)
    detail.zone:SetPoint("TOPLEFT", side, "TOPLEFT", 11, BELOW - 28)
    detail.mobs = {}
    for i = 1, 6 do
        local r = { name = text(side, "GameFontHighlight", "LEFT", TEXT_W - 80), level = text(side, "GameFontNormal", "RIGHT", 70) }
        r.name:SetPoint("TOPLEFT", side, "TOPLEFT", 11, BELOW - 51 - (i - 1) * 17)
        r.level:SetPoint("TOPRIGHT", side, "TOPRIGHT", -11, BELOW - 51 - (i - 1) * 17)
        detail.mobs[i] = r
    end
    detail.note = text(side, "GameFontGreenSmall", "LEFT", TEXT_W)
    detail.note:SetWordWrap(true)

    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 4)

    local function move(dir)
        rest()
        UF.Nav.Move(dir, shownCards, 1)
        showDetail(UF.Nav.focus and UF.Nav.focus.spot)
    end
    local navMap = {
        PADDUP = function() move("UP") end,
        PADDDOWN = function() move("DOWN") end,
        PADDLEFT = function() V.turn(-1) end,
        PADDRIGHT = function() V.turn(1) end,
        PADLSHOULDER = function() V.turn(-1) end,
        PADRSHOULDER = function() V.turn(1) end,
        PAD1 = function() local b = UF.Nav.focus; if b and b.spot then V.go(b.spot) end end,
        PAD3 = function() local b = UF.Nav.focus; if b and b.spot then V.lead(b.spot) end end,
        PAD4 = function()
            if V.goBack() then marked = nil; UF.Look.sound("place"); mark(); hint(UF.Nav.focus and UF.Nav.focus.spot) end
        end,
        PAD2 = function() win:Hide() end,
    }
    win:SetScript("OnShow", function()
        UF.Look.sound("open")
        back = UF.Nav.focus
        entry = UF.Nav.Push(navMap)
        win.lb:SetText(UF.glyph("PADLSHOULDER")); win.rb:SetText(UF.glyph("PADRSHOULDER"))
        legend:SetMaxWidth(W - 24, true)
        fill(math.max(V.LOW, math.min(V.TOP, UF.QuestGuide.player().level or V.LOW)))
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        if entry then UF.Nav.Pop(entry); entry = nil end
        UF.Nav.ClearFocus()
        if back and back.IsVisible and back:IsVisible() then UF.Nav.SetFocus(back) end      -- the line it was opened from
        back = nil
    end)
end

function V.open()
    if UF.Nav.InCombat() then UF.say("Can't open this in combat."); return end
    if not win then build() end
    win:Show()
end
function V._parts() return win, cards, detail end      -- for the offline test

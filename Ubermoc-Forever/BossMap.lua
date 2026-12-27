----------------------------------------------------------------------
-- Ubermoc Forever: the dungeon maps (UF.BossMap), 1.4.108. A window with the map of a dungeon or raid, a numbered pin on every boss and the bosses in order
-- beside it. It opens by itself with the world map while you are in one, and from the dungeon list and the options anywhere.
-- Up and down go through the bosses (the floor follows), the bumpers change the floor, left and right the dungeon, A sets the waypoint on the entrance.
-- The maps are pictures the game has: its old dungeon maps, or its minimap where it has none (Forever's own dungeons); DungeonMaps.lua says which and where.
-- A boss that died is ticked off (ENCOUNTER_END). Where you stand is not shown: the game does not tell addons inside a dungeon.
----------------------------------------------------------------------
local _, UF = ...
local M = {}
UF.BossMap = M

M.ART_W, M.ART_H = 1002, 668            -- a floor in the game's pixels
M.ROWS = 23                             -- bosses the list has room for
M.FRESH = { party = 1800, raid = 43200 }    -- seconds after which bosses you killed count as back: a dungeon nobody is in starts afresh after half an hour

local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end

function M.enabled() return UF.DB().dungeonMap ~= false end
function M.toggle() UF.DB().dungeonMap = not M.enabled(); if not M.enabled() then M.close() end end

----------------------------------------------------------------------
-- Which map
----------------------------------------------------------------------
-- the dungeon or raid you are in: its number and sort, or nil
function M.inside()
    if not (IsInInstance and GetInstanceInfo) then return nil end
    local is, kind = IsInInstance()
    if not (is and (kind == "party" or kind == "raid")) then return nil end
    return plain((select(8, GetInstanceInfo()))), kind
end
-- the maps of an instance: several for the wings of the Scarlet Monastery, Dire Maul and Blackrock Spire
function M.of(instance)
    local out = {}
    for i, d in ipairs(UF.DUNGEON_MAPS) do if instance and d.instance == instance then out[#out + 1] = i end end
    return out
end
-- by the name it has in Dungeons.lua
function M.named(name)
    for i, d in ipairs(UF.DUNGEON_MAPS) do if d.list == name then return i end end
end
-- outside: the best one for your level (Grind.lua), else the first that is not below it
function M.forLevel(level)
    local ok, best = UF.try("Dungeon map: best dungeon", UF.Grind.dungeons, level)
    local i = ok and best and best[1] and M.named(best[1].d[6])
    if i then return i end
    for i, d in ipairs(UF.DUNGEON_MAPS) do if level <= d.high then return i end end
    return 1
end
-- inside: the wing and floor whose name the game gives the place you are in, else the wing where a boss is dead already, else the first
function M.where(instance)
    local list = M.of(instance)
    local here = {}
    for _, get in ipairs({ "GetSubZoneText", "GetMinimapZoneText" }) do
        local text = _G[get] and plain(_G[get]())
        if type(text) == "string" and text ~= "" then here[text] = true end
    end
    for _, i in ipairs(list) do
        local floors = UF.DUNGEON_MAPS[i].floors
        for f, floor in ipairs(floors) do if here[floor.name] and (#floors > 1 or #list > 1) then return i, f end end
    end
    for _, i in ipairs(list) do if M.dead(UF.DUNGEON_MAPS[i]) > 0 then return i end end
    return list[1]
end

----------------------------------------------------------------------
-- Which bosses are dead
----------------------------------------------------------------------
local function kills() local d = UF.DB(); d.bossKills = d.bossKills or {}; return d.bossKills, UF.guid() or "?" end
function M.forget() local all, me = kills(); all[me] = nil; M.refresh() end
-- you are in this instance now: what is known about another one, or from a visit long ago, is dropped
function M.seen(instance, kind)
    local all, me = kills()
    local r, now = all[me], time()
    if not r or r.instance ~= instance or now - r.at > (M.FRESH[kind] or 1800) then r = { instance = instance, dead = {} }; all[me] = r end
    r.at = now
    return r
end
function M.isDead(d, boss)
    local all, me = kills()
    local r, id = all[me], boss[6]
    if not (r and id and r.instance == d.instance) then return false end
    for _, i in ipairs(type(id) == "table" and id or { id }) do if r.dead[i] then return true end end
    return false
end
function M.dead(d)
    local n = 0
    for _, b in ipairs(d.bosses) do if M.isDead(d, b) then n = n + 1 end end
    return n
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
local MAP_W, MAP_H, LIST_W, ROW_H = 780, 520, 246, 22
local W, H = 12 + MAP_W + 10 + LIST_W + 12, 660
local K = MAP_W / M.ART_W
local TITLES = { "optional", "rare" }
local COLORS = { [0] = { 1, 0.82, 0 }, { 0.8, 0.8, 0.8 }, { 0.45, 0.75, 1 } }      -- a boss, an optional one, a rare one
local win, map, legend, entry, back, rows, pins, now, floor, pick
local withMap           -- it came with the world map and goes with it

local function text(parent, font, justify, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    if width then fs:SetWidth(width) end
    return fs
end

local function tile(i)
    local t = map.tiles[i] or map:CreateTexture(nil, "BACKGROUND")
    map.tiles[i] = t
    t:ClearAllPoints()
    t:Show()
    return t
end
-- the pictures of a floor; true when there are any
function M.draw(f)
    for _, t in ipairs(map.tiles) do t:Hide() end
    if f.art then
        for i, file in ipairs(f.art) do
            local t = tile(i)
            t:SetTexture(file)
            t:SetTexCoord(0, 0, 0, 1, 1, 0, 1, 1)
            t:SetDrawLayer("BACKGROUND", 0)
            t:SetSize(256 * K, 256 * K)
            t:SetPoint("TOPLEFT", map, "TOPLEFT", (i - 1) % 4 * 256 * K, -math.floor((i - 1) / 4) * 256 * K)
        end
        return true
    end
    local n = 0
    for part in (f.parts or ""):gmatch("[^;]+") do
        local v = {}
        for x in part:gmatch("[^,]+") do v[#v + 1] = tonumber(x) end
        n = n + 1
        local t = tile(n)
        t:SetTexture(v[1])
        if v[14] then t:SetTexCoord(v[7], v[8], v[9], v[10], v[11], v[12], v[13], v[14]) else t:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0) end
        t:SetDrawLayer("BACKGROUND", v[6])
        t:SetSize(v[4] * K, v[5] * K)
        t:SetPoint("TOPLEFT", map, "TOPLEFT", v[2] * K, -v[3] * K)
    end
    return n > 0
end

-- a round pin like the game's own buttons on the maps, with the boss's number
local function pin(i)
    if pins[i] then return pins[i] end
    local p = CreateFrame("Button", nil, map)
    p:SetSize(24, 24)
    local disc = p:CreateTexture(nil, "BACKGROUND")
    disc:SetSize(20, 20); disc:SetPoint("CENTER")
    disc:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    disc:SetVertexColor(0, 0, 0, 0.85)
    local ring = p:CreateTexture(nil, "ARTWORK")
    ring:SetSize(42, 42); ring:SetPoint("TOPLEFT", 0, 0)
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    p.glow = p:CreateTexture(nil, "OVERLAY")
    p.glow:SetSize(34, 34); p.glow:SetPoint("CENTER")
    p.glow:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    p.glow:SetBlendMode("ADD")
    p.number = text(p, "GameFontNormalSmall", "CENTER")
    p.number:SetPoint("CENTER", 0, 0)
    p.tick = p:CreateTexture(nil, "OVERLAY")
    p.tick:SetSize(18, 18); p.tick:SetPoint("CENTER")
    UF.try("Dungeon map: tick", p.tick.SetAtlas, p.tick, "common-icon-checkmark")
    p:SetScript("OnClick", function() M.choose(i) end)
    pins[i] = p
    return p
end

local function hint()
    local d = UF.DUNGEON_MAPS[now]
    local t = { PAD2 = withMap and "World map" or "Back", PADDUP = "Boss, other dungeon" }
    if #d.floors > 1 then t.PADLSHOULDER = ""; t.PADRSHOULDER = "Floor" end
    if M.door() then t.PAD1 = "Take me there" end
    legend:Set(t)
end

local function show()
    local d = UF.DUNGEON_MAPS[now]
    local f = d.floors[floor]
    if win.SetTitle then win:SetTitle(("%s, level %s"):format(d.name, d.low == d.high and d.low or d.low .. " to " .. d.high)) end
    win.floor:SetText(#d.floors > 1 and ("%s (%d of %d)"):format(f.name, floor, #d.floors) or f.name)
    win.lb:SetShown(#d.floors > 1); win.rb:SetShown(#d.floors > 1)
    local ok, drawn = UF.try("Dungeon map", M.draw, f)
    win.none:SetShown(not (ok and drawn))
    for i, x in ipairs(win.wrong) do
        local at = f.wrong and f.wrong[i]
        x:SetShown(at ~= nil)
        if at then x:ClearAllPoints(); x:SetPoint("CENTER", map, "TOPLEFT", at[1] / 10000 * MAP_W, -at[2] / 10000 * MAP_H) end
    end
    local dead = M.dead(d)
    win.count:SetText(dead > 0 and ("%d of %d down"):format(dead, #d.bosses) or "")
    for i = 1, math.max(#d.bosses, #pins) do
        local b, p = d.bosses[i], pin(i)
        p:SetShown(b ~= nil and b[1] == floor)
        if b then
            local gone, c = M.isDead(d, b), COLORS[b[5] or 0]
            p:ClearAllPoints()
            p:SetPoint("CENTER", map, "TOPLEFT", b[2] / 10000 * MAP_W, -b[3] / 10000 * MAP_H)
            p:SetFrameLevel(map:GetFrameLevel() + (i == pick and 60 or 10 + i))
            p.number:SetText(gone and "" or i)
            p.number:SetTextColor(c[1], c[2], c[3])
            p.tick:SetShown(gone)
            p.glow:SetShown(i == pick)
        end
    end
    for i, r in ipairs(rows) do
        local b = d.bosses[i]
        r:SetShown(b ~= nil)
        if b then
            local gone, c = M.isDead(d, b), COLORS[b[5] or 0]
            r.number:SetText(gone and "|A:common-icon-checkmark:13:13|a" or i)
            r.name:SetText(b[4])
            r.sort:SetText(TITLES[b[5]] or "")
            r.name:SetWidth(LIST_W - 46 - (b[5] and 52 or 0))
            local dim = gone and 0.5 or b[1] == floor and 1 or 0.7      -- those on another floor are a little darker
            r.number:SetTextColor(c[1], c[2], c[3])
            r.name:SetTextColor(c[1] * dim, c[2] * dim, c[3] * dim)
            r.sort:SetTextColor(0.6, 0.6, 0.6)
        end
    end
    local b = d.bosses[pick]
    win.note:SetText(b and ("|cffffd100%d. %s:|r %s"):format(pick, b[4], b[7] or d.floors[b[1]].name) or "")
    win.rough:SetText(d.rough and "The places in this dungeon are approximate." or "")
    hint()
end
function M.refresh() if win and win:IsShown() then show() end end

-- the boss that is up next on a floor (or on any): the optional and rare ones only when no other is left; else its first
local function upNext(d, f)
    local first, extra
    for i, b in ipairs(d.bosses) do
        if not f or b[1] == f then
            if not M.isDead(d, b) then
                if not b[5] then return i end
                extra = extra or i
            end
            first = first or i
        end
    end
    return extra or first
end
function M.choose(i)
    local b = UF.DUNGEON_MAPS[now].bosses[i]
    if not b then return end
    pick, floor = i, b[1]
    UF.Nav.SetFocus(rows[i])
    show()
end
function M.go(i, f)
    now = i
    local d = UF.DUNGEON_MAPS[i]
    pick = upNext(d, f)
    floor = f or pick and d.bosses[pick][1] or 1
    if pick then UF.Nav.SetFocus(rows[pick]) else UF.Nav.ClearFocus() end
    show()
end
function M.turnFloor(dir)
    local n = #UF.DUNGEON_MAPS[now].floors
    if n < 2 then return end
    UF.Look.sound("tab")
    M.go(now, (floor - 1 + dir) % n + 1)
end
function M.turnDungeon(dir)
    UF.Look.sound("tab")
    M.go((now - 1 + dir) % #UF.DUNGEON_MAPS + 1)
end
local function move(dir)
    local n = #UF.DUNGEON_MAPS[now].bosses
    M.choose(math.max(1, math.min(n, (pick or 0) + dir)))
end

-- the entrance of the dungeon shown, for the waypoint: only from outside
function M.door()
    if M.inside() then return nil end
    local name = UF.DUNGEON_MAPS[now].list
    local instance = UF.DUNGEON_MAPS[now].instance
    for _, d in ipairs(UF.DUNGEONS) do if d[6] == name then return d end end
    for _, i in ipairs(M.of(instance)) do           -- another wing of one that has a single line there
        for _, d in ipairs(UF.DUNGEONS) do if d[6] == UF.DUNGEON_MAPS[i].list then return d end end
    end
end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverBossMap", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverBossMap", UIParent, "BackdropTemplate")
    if not (ok and f) then UF.Look.dialog(win) end
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, win) end
    win:SetSize(W, H)
    win:SetPoint("CENTER")
    win:SetFrameStrata("FULLSCREEN_DIALOG")      -- over the world map and over the list it is opened from
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverBossMap") end

    win.floor = text(win, "GameFontNormalLarge", "CENTER")
    win.floor:SetPoint("TOP", win, "TOPLEFT", 12 + MAP_W / 2, -34)
    win.lb = text(win, "GameFontNormalLarge"); win.lb:SetPoint("RIGHT", win.floor, "LEFT", -12, 0)
    win.rb = text(win, "GameFontNormalLarge"); win.rb:SetPoint("LEFT", win.floor, "RIGHT", 12, 0)
    local head = text(win, "GameFontNormalLarge")
    head:SetPoint("TOPLEFT", win, "TOPLEFT", 12 + MAP_W + 18, -34)
    head:SetText("Bosses")
    win.count = text(win, "GameFontHighlightSmall", "RIGHT")
    win.count:SetPoint("TOPRIGHT", win, "TOPRIGHT", -18, -38)

    map = CreateFrame("Frame", nil, win)
    map.tiles = {}
    map:SetSize(MAP_W, MAP_H)
    map:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -58)
    if map.SetClipsChildren then map:SetClipsChildren(true) end       -- the last pictures reach past the edge
    local dark = map:CreateTexture(nil, "BACKGROUND", nil, -8)
    dark:SetAllPoints(map)
    dark:SetColorTexture(0, 0, 0, 1)
    map:EnableMouseWheel(true)
    map:SetScript("OnMouseWheel", function(_, d) M.turnFloor(-d) end)
    UF.Look.rim(win, map)
    win.none = text(map, "GameFontHighlight", "CENTER")
    win.none:SetPoint("BOTTOM", 0, 12)
    win.none:SetText("The game has no picture of this floor.")
    win.wrong = {}
    for i = 1, 2 do                               -- "not here": over a skull that is painted on the game's map
        local x = map:CreateTexture(nil, "OVERLAY")
        x:SetSize(26, 26)
        UF.try("Dungeon map: cross", x.SetAtlas, x, "common-icon-redx")
        x:Hide()
        win.wrong[i] = x
    end
    pins = {}

    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", map, "TOPRIGHT", 10, 0)
    side:SetSize(LIST_W, MAP_H)
    UF.Look.well(side)
    rows = {}
    for i = 1, M.ROWS do
        local r = CreateFrame("Button", nil, side)
        r:SetSize(LIST_W - 8, ROW_H)
        r:SetPoint("TOPLEFT", 4, -6 - (i - 1) * ROW_H)
        UF.Look.art(r, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.06)
        UF.Rows.focusBox(r)
        r.number = text(r, "GameFontNormal", "RIGHT", 22); r.number:SetPoint("LEFT", 4, 0)
        r.name = text(r, "GameFontNormal", "LEFT"); r.name:SetPoint("LEFT", 32, 0)
        r.sort = text(r, "GameFontHighlightSmall", "RIGHT", 52); r.sort:SetPoint("RIGHT", -6, 0)
        r:SetScript("OnClick", function() M.choose(i) end)
        rows[i] = r
    end

    win.note = text(win, "GameFontHighlight", "LEFT", MAP_W)
    win.note:SetWordWrap(true)
    win.note:SetJustifyV("TOP")
    win.note:SetPoint("TOPLEFT", map, "BOTTOMLEFT", 0, -8)
    win.rough = text(win, "GameFontDisableSmall", "RIGHT", LIST_W)
    win.rough:SetPoint("TOPRIGHT", side, "BOTTOMRIGHT", 0, -8)

    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 4)

    local navMap = {
        PADDUP = function() move(-1) end, PADDDOWN = function() move(1) end,
        PADDLEFT = function() M.turnDungeon(-1) end, PADDRIGHT = function() M.turnDungeon(1) end,
        PADLSHOULDER = function() M.turnFloor(-1) end, PADRSHOULDER = function() M.turnFloor(1) end,
        PAD1 = function() local d = M.door(); if d then UF.Grind.go(d) end end,
        PAD2 = function() win:Hide() end,
    }
    win:SetScript("OnShow", function()
        UF.Look.sound("open")
        back = UF.Nav.focus
        local room = UIParent:GetHeight()
        win:SetScale(math.min(1, (tonumber(room) or H) * 0.96 / H))
        entry = UF.Nav.Push(navMap)
        win.lb:SetText(UF.glyph("PADLSHOULDER")); win.rb:SetText(UF.glyph("PADRSHOULDER"))
        legend:SetMaxWidth(W - 24, true)
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        withMap = nil
        if entry then UF.Nav.Pop(entry); entry = nil end
        UF.Nav.ClearFocus()
        if back and back.IsVisible and back:IsVisible() then UF.Nav.SetFocus(back) end
        back = nil
    end)
end

-- i: which map; else the one you are in, else one for your level
function M.open(i, f, fromMap)
    if not fromMap and UF.Nav.InCombat() then UF.say("Can't open this in combat."); return end
    if not i then
        local instance = M.inside()
        if instance then i, f = M.where(instance) end
        i = i or M.forLevel(UF.QuestGuide.player().level or 1)
    end
    if not win then build() end
    if win:IsShown() then back = nil else win:Show() end
    withMap = fromMap
    M.go(i, f)
end
function M.close() if win and win:IsShown() then win:Hide() end end

-- the world map opened: in a dungeon ours lies over it. In a fight too, only without the controller until it is over (Nav.lua)
function M.mapOpened()
    if not M.enabled() then return end
    local instance = M.inside()
    local i, f = nil, nil
    if instance then i, f = M.where(instance) end
    if i then M.open(i, f, true) end
end
function M.attach()
    local wm = _G.WorldMapFrame
    if M.attached or not (wm and wm.HookScript) then return end
    M.attached = true
    wm:HookScript("OnShow", function() UF.try("Dungeon map opened", M.mapOpened) end)
    wm:HookScript("OnHide", function() if withMap then M.close() end end)
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "GROUP_JOINED", "CHAT_MSG_SYSTEM" }) do
    UF.try("Dungeon map: " .. e, events.RegisterEvent, events, e)
end
function M.event(e, a, _, _, _, success)
    if e == "ADDON_LOADED" then
        if a == "Blizzard_WorldMap" then M.attach() end
    elseif e == "ENCOUNTER_END" then
        local instance, kind = M.inside()
        if instance and plain(success) == 1 and plain(a) then M.seen(instance, kind).dead[a] = true; M.refresh() end
    elseif e == "GROUP_JOINED" then
        if not M.inside() then M.forget() end       -- another group has a dungeon of its own
    elseif e == "CHAT_MSG_SYSTEM" then
        local reset = _G.INSTANCE_RESET_SUCCESS
        a = plain(a)
        if type(a) == "string" and type(reset) == "string" and not M.inside() then
            local pattern = reset:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", ".+")
            if a:find("^" .. pattern .. "$") then M.forget() end
        end
    else
        local instance, kind = M.inside()
        if instance then M.seen(instance, kind) end
    end
end
events:SetScript("OnEvent", function(_, ...) UF.try("Dungeon map event", M.event, ...) end)
if UF.OnLogin then UF.OnLogin(function() UF.try("Dungeon map", M.attach) end) end
function M._parts() return win, rows, pins, map end      -- for the offline test
function M._now() return now, floor, pick, withMap end

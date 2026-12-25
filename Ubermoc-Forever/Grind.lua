----------------------------------------------------------------------
-- Ubermoc Forever: grinding spots for your level (UF.Grind), 1.4.24. A window with the best spots on the left and, for the highlighted one, a
-- small map, the area and every mob worth killing there with its level on the right. A puts your waypoint on it, the bumpers change the level.
-- The spots are in GrindSpots.lua (generated); where they come from: docs/RESEARCH-GRINDING.md.
-- Only the game's own art: its window, its zone maps (C_Map.GetMapArtLayerTextures, drawn like Blizzard_MapCanvasDetailLayer.lua) and its waypoint pin.
----------------------------------------------------------------------
local _, UF = ...
local V = {}
UF.Grind = V

V.SHOW = 7              -- how many the list shows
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
-- The words
----------------------------------------------------------------------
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
local W, H, LIST_W, CARD_H = 800, 516, 412, 58
local MAP_W, MAP_H, TEXT_W = 300, 200, 336
local win, legend, cards, entry, back, level, marked
local detail = {}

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
    detail.zone:SetText(V.zone(s))
    for i, r in ipairs(detail.mobs) do
        local m = s[7][i]
        r.name:SetText(m and m[1] or "")
        r.level:SetText(m and V.range(m[2], m[3]) or "")
        if m then r.level:SetTextColor(levelColor(m[3])) end
    end
    detail.note:ClearAllPoints()
    detail.note:SetPoint("TOPLEFT", detail.map:GetParent(), "TOPLEFT", 11, -MAP_H - 64 - #s[7] * 17)
    detail.note:SetText(V.remarks(s))
end

local restX, restY
local function rest() if GetCursorPosition then restX, restY = GetCursorPosition() end end
local function mouseMoved()
    if not (restX and GetCursorPosition) then return true end
    local x, y = GetCursorPosition()
    return x ~= restX or y ~= restY
end

local function card(i)
    local b = CreateFrame("Button", nil, win)
    b:SetSize(LIST_W, CARD_H)
    b:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -66 - (i - 1) * CARD_H)
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp") end
    local rule = UF.Rows.color(b, "BACKGROUND", 1, 1, 1, 0.07)
    rule:SetPoint("BOTTOMLEFT", 4, 0); rule:SetPoint("BOTTOMRIGHT", -4, 0); rule:SetHeight(1)
    UF.Rows.color(b, "HIGHLIGHT", 1, 1, 1, 0.06):SetAllPoints(b)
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
    b:SetScript("OnClick", function() UF.Nav.SetFocus(b); showDetail(b.spot); V.go(b.spot) end)
    -- a mouse that lies still does not take the highlight from the controller
    b:SetScript("OnEnter", function() if b.spot and mouseMoved() then UF.Nav.SetFocus(b); showDetail(b.spot) end end)
    return b
end

local function shownCards()
    local out = {}
    for _, b in ipairs(cards) do if b.spot then out[#out + 1] = { b } end end
    return out
end
local function mark() for _, b in ipairs(cards) do b.here:SetShown(b.spot ~= nil and b.spot == marked) end end

local function fill(l)
    local list
    level = l
    rest()
    list = V.list(level)
    for i, b in ipairs(cards) do
        local s = list[i]
        b.spot = s
        b:SetShown(s ~= nil)
        if s then
            b.area:SetText(s[6])
            b.level:SetText(V.range(s[4], s[5]))
            b.level:SetTextColor(levelColor(s[5]))
            b.zone:SetText(V.zone(s))
            b.mobs:SetText(V.mobNames(s))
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
    if l ~= level then fill(l) end
end

-- the map waypoint on a spot; the quest arrow follows it while no quest is focused
function V.go(s)
    if not s then return false end
    if not UF.FlightPaths.goTo({ map = s[1], x = s[2] / 100, y = s[3] / 100, name = V.zone(s) .. ", " .. s[6] }) then
        UF.say("The game does not allow a waypoint there.")
        return false
    end
    marked = s
    if cards then mark() end
    return true
end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverGrind", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverGrind", UIParent, "BackdropTemplate")
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, win) end
    if win.SetTitle then UF.try("Grind title", win.SetTitle, win, "Grinding spots") end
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
    for i = 1, V.SHOW do cards[i] = card(i) end

    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", win, "TOPLEFT", LIST_W + 18, -66)
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 34)
    UF.Rows.box(side, { 0, 0, 0, 0.35 }, { 0.42, 0.33, 0.18, 0.8 })
    detail.map = CreateFrame("Frame", nil, side)
    detail.map.tiles = {}
    detail.map:SetSize(MAP_W, MAP_H)
    detail.map:SetPoint("TOP", 0, -6)
    if detail.map.SetClipsChildren then detail.map:SetClipsChildren(true) end      -- the last pictures of a map reach past its edge
    detail.pin = detail.map:CreateTexture(nil, "OVERLAY")
    detail.pin:SetSize(30, 30)
    UF.try("Grind pin", detail.pin.SetAtlas, detail.pin, "Waypoint-MapPin-Tracked")
    detail.title = text(side, "GameFontNormalLarge", "LEFT", TEXT_W)
    detail.title:SetPoint("TOPLEFT", side, "TOPLEFT", 11, -MAP_H - 14)
    detail.zone = text(side, "GameFontHighlight", "LEFT", TEXT_W)
    detail.zone:SetPoint("TOPLEFT", side, "TOPLEFT", 11, -MAP_H - 34)
    detail.mobs = {}
    for i = 1, 6 do
        local r = { name = text(side, "GameFontHighlight", "LEFT", TEXT_W - 80), level = text(side, "GameFontNormal", "RIGHT", 70) }
        r.name:SetPoint("TOPLEFT", side, "TOPLEFT", 11, -MAP_H - 57 - (i - 1) * 17)
        r.level:SetPoint("TOPRIGHT", side, "TOPRIGHT", -11, -MAP_H - 57 - (i - 1) * 17)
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
        PAD2 = function() win:Hide() end,
    }
    win:SetScript("OnShow", function()
        back = UF.Nav.focus
        entry = UF.Nav.Push(navMap)
        win.lb:SetText(UF.glyph("PADLSHOULDER")); win.rb:SetText(UF.glyph("PADRSHOULDER"))
        legend:SetMaxWidth(W - 24, true)
        legend:Set({ PAD1 = "Take me there", PAD2 = "Back", PADLSHOULDER = "", PADRSHOULDER = "Level" })
        fill(math.max(V.LOW, math.min(V.TOP, UF.QuestGuide.player().level or V.LOW)))
    end)
    win:SetScript("OnHide", function()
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

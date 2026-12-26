----------------------------------------------------------------------
-- Ubermoc Forever: quest direction arrow.
-- Blizzard's own quest arrow art (claim C10), drawn at the size the game gives that atlas (claims C39,
-- C42) and turned the way the game turns it: SetRotation of the negative angle between your facing and
-- the bearing to the point (claims C7, C8, C9). The place is dragged with the mouse and saved for this
-- character, and the size is a setting. An addon frame cannot join Move bars in Forever, so this frame
-- takes its own left-button drags (claim C22) with the games handler names (claim C37) and follows the
-- cursor with the games own conversion (claims C31, C32, C33, C34, C35, C36, C43).
-- Where it points comes from the quest guide (QuestGuide.lua). It shows only while there is something to point at, and writes the distance
-- under it as the game does (claims C39, C40, C41). The older ways of aiming (route, obstacle, learned trail) went in 1.4.7; they are in git.
-- In 3D (1.4.18) the same picture lies flat on the ground, seen from behind and above, and tilts up or down with the next yards of the way.
-- Display only: nothing here clicks, uses or targets, so nothing can taint.
----------------------------------------------------------------------
local ADDON, UF = ...
local Q = {}
UF.QuestArrow = Q

-- the sizes the picture is drawn at, as a share of the size the game gives its own arrow (claims C39, C42)
Q.SIZESTEPS = { 16, 20, 24, 28, 32, 36, 40, 44, 48, 56, 64, 72, 80, 96, 112, 128 }   -- the arrow's size in pixels, one step per press
-- the size, opacity and place a brand-new install starts with are the author's own settings (claim C159: what his live
-- saved-settings file holds); UF.SEED in Core.lua carries the same numbers
Q.DEFAULTPX = 56
Q.DEFAULTOPACITY = 50
Q.DEFAULTPLACE = { fx = 0.4992, fy = 0.2322 }  -- the spot he dragged it to (claim C159)

local function cfg()
    local d = UF.DB()
    d.qarrow = d.qarrow or {}
    local a = d.qarrow
    if a.on == nil then a.on = true end
    if not a.px then a.px = Q.DEFAULTPX end
    if not a.opacity then a.opacity = Q.DEFAULTOPACITY end
    if not a.place then a.place = {} end
    if a.solid == nil then a.solid = true end
    return a
end
Q.cfg = cfg

-- places a button press can choose (centre-based fractions of the screen as Q.place keeps them); a dragged place is "Custom"
Q.POSITIONS = {
    { name = "Top right", fx = 0.88, fy = 0.90 }, { name = "Top centre", fx = 0.50, fy = 0.90 }, { name = "Top left", fx = 0.12, fy = 0.90 },
    { name = "Middle left", fx = 0.12, fy = 0.55 }, { name = "Middle right", fx = 0.88, fy = 0.55 }, { name = "Above the action bars", fx = 0.50, fy = 0.28 },
}
function Q.positionName()
    local p = Q.place()
    for _, c in ipairs(Q.POSITIONS) do
        if math.abs(c.fx - p.fx) < 0.005 and math.abs(c.fy - p.fy) < 0.005 then return c.name end
    end
    return "Custom"
end
function Q.nextPosition(dir)
    local p = Q.place()
    local at = 0
    for i, c in ipairs(Q.POSITIONS) do
        if math.abs(c.fx - p.fx) < 0.005 and math.abs(c.fy - p.fy) < 0.005 then at = i end
    end
    local n = UF.stepIndex(at == 0 and 1 or at, #Q.POSITIONS, at == 0 and 0 or (dir or 1))
    Q.setPlace(Q.POSITIONS[n].fx, Q.POSITIONS[n].fy)
    return Q.POSITIONS[n].name
end

-- The arrow's picture: the old minimap quest arrow only (no other pictures, not selectable). The setting beside it is how opaque the
-- arrow is, from 100 down to 10 percent in steps of ten (a press of A is one step less opaque, X one step more, and it wraps round).
Q.ART = "Interface\\Minimap\\MiniMap-QuestArrow"
Q.OPACITY = { 100, 90, 80, 70, 60, 50, 40, 30, 20, 10 }
function Q.opacityName() return tostring(cfg().opacity) .. "%" end
function Q.nextOpacity(dir)
    local a = cfg()
    local at, best = 1, math.huge
    for i, v in ipairs(Q.OPACITY) do
        if math.abs(v - a.opacity) < best then at, best = i, math.abs(v - a.opacity) end
    end
    a.opacity = Q.OPACITY[UF.stepIndex(at, #Q.OPACITY, dir)]
    return a.opacity
end
-- the whole arrow (picture and distance) at the chosen opacity; set again only when it changed
function Q.applyOpacity(f)
    local v = cfg().opacity
    if f.opacity ~= v then
        f:SetAlpha(v / 100)
        f.opacity = v
    end
end

function Q.sizeName() return tostring(cfg().px) .. " px" end
-- one step up or down the list, from the step nearest the size now (the size is a width in pixels, whatever picture is drawn)
function Q.nextSize(dir)
    local a = cfg()
    local at, best = 1, math.huge
    for i, v in ipairs(Q.SIZESTEPS) do
        if math.abs(v - a.px) < best then at, best = i, math.abs(v - a.px) end
    end
    local n = at + ((dir or 1) < 0 and -1 or 1)
    if n < 1 then n = #Q.SIZESTEPS elseif n > #Q.SIZESTEPS then n = 1 end
    a.px = Q.SIZESTEPS[n]
    return a.px
end

function Q.sizePx() return cfg().px end

-- the place, as a fraction of the screen from its centre, kept for this character
function Q.place()
    local a = cfg()
    local g = UF.guid()
    if not g then return Q.DEFAULTPLACE end
    local p = a.place[g]
    if not p then
        p = { fx = Q.DEFAULTPLACE.fx, fy = Q.DEFAULTPLACE.fy }
        a.place[g] = p
    end
    return p
end

function Q.setPlace(fx, fy)
    if not fx or not fy then return nil end
    local a = cfg()
    local g = UF.guid()
    if not g then return nil end
    local p = a.place[g] or {}
    p.fx, p.fy = fx, fy
    a.place[g] = p
    return p
end

-- the same fractions as offsets from the centre of the screen (claims C33, C35)
function Q.pointFor(fx, fy)
    if not fx or not fy then return nil end
    local left, bottom, width, height = UIParent:GetRect()  -- claim C33
    if not left or not width or not height or width == 0 or height == 0 then return nil end
    return (fx - 0.5) * width, (fy - 0.5) * height
end

-- where the cursor is, as the same fractions: the cursor numbers are screen pixels, so divide by the
-- scale and put them in the rect (claims C31, C32, C33)
function Q.moveFromCursor()
    local left, bottom, width, height = UIParent:GetRect()
    if not left or not width or not height or width == 0 or height == 0 then return nil end
    if not GetCursorPosition then return nil end
    local ok, x, y = pcall(GetCursorPosition)
    if not ok or not x or not y then return nil end
    local scale = UIParent:GetEffectiveScale()
    if not scale or scale == 0 then return nil end
    x, y = x / scale, y / scale
    return (x - left) / width, (y - bottom) / height
end

-- An arrow that points up by default. The bearing (claim C7) and GetPlayerFacing (claim C6) are both counter-clockwise from north,
-- so angle - facing is how far counter-clockwise from straight ahead the objective lies, and SetRotation turns a picture
-- counter-clockwise by what it is given (Blizzard's own arrow gives it the negative of a clockwise angle,
-- SuperTrackedFrame.lua:152; ForeverPlusPlus's waypoint arrow gives it angle - facing and works in the game). Facing east with the
-- objective north: 0 - 3 pi / 2 = a quarter turn counter-clockwise, the arrow points left, and north is on your left.
function Q.rotation(angle, facing) return angle - facing end

function Q.facing()
    if not GetPlayerFacing then return nil end
    local ok, f = pcall(GetPlayerFacing)
    if not ok or type(f) ~= "number" then return nil end
    if issecretvalue and issecretvalue(f) then return nil end   -- the game may hide it from addons
    return f
end

---------------------------------------------------------------- the arrow in 3D
-- The picture is cut into Q.CELLS x Q.CELLS pieces, and every piece's corners are put where they are seen (SetVertexOffset): the game draws a
-- picture bent only by moving its four corners, and in small pieces that is as good as perspective. Four layers: the shadow, which stays on the
-- ground, two darker ones under the picture for its thickness, and the picture.
Q.CELLS = 4
Q.EYE = math.rad(32)          -- how far above the ground you look from: 90 would be straight down, the old flat arrow; at 42 (1.4.18) "ahead" still
                              -- looked much like "up"
Q.FAR = 2.6                   -- the distance of the eye, in halves of the arrow; less is more perspective
Q.BIGGER = 1.15               -- lying down makes it smaller, this makes up for some of it
Q.UP, Q.DOWN = math.rad(45), math.rad(-20)      -- the steepest it is drawn; further down it would be seen from its edge
Q.LAYERS = {
    { h = 0, ground = true, r = 0, g = 0, b = 0, a = 0.35 },
    { h = -0.12, r = 0.45, g = 0.32, b = 0.05, under = true },
    { h = -0.06, r = 0.45, g = 0.32, b = 0.05, under = true },
    { h = 0, r = 1, g = 1, b = 1 },
}

-- A point of the arrow on the screen, from its middle, in halves of its size. On the arrow: u to its right, v to its tip, h out of its face.
-- `turn` counter-clockwise from straight ahead, `pitch` up from the ground.
local CE, SE = math.cos(Q.EYE), math.sin(Q.EYE)
local function project(u, v, h, cp, sp, ct, st)
    local f, z = v * cp - h * sp, v * sp + h * cp
    local x, y = u * ct - f * st, u * st + f * ct                                  -- on the ground: to the right, and away from you
    local k = Q.FAR / (Q.FAR + y * CE - z * SE)          -- what is further away is smaller
    return x * k, (y * SE + z * CE) * k
end
function Q.project(u, v, h, turn, pitch) return project(u, v, h, math.cos(pitch), math.sin(pitch), math.cos(turn), math.sin(turn)) end

local function buildSolid(f)
    local s = CreateFrame("Frame", nil, f)
    s:SetAllPoints(f)
    s:EnableMouse(false)
    s.cells = {}
    local n = Q.CELLS
    for l, layer in ipairs(Q.LAYERS) do
        for row = 0, n - 1 do
            for col = 0, n - 1 do
                local c = s:CreateTexture(nil, "OVERLAY", nil, l)
                c:SetTexture(Q.ART)
                c:SetTexCoord(col / n, (col + 1) / n, row / n, (row + 1) / n)
                if c.SetSnapToPixelGrid then c:SetSnapToPixelGrid(false); c:SetTexelSnappingBias(0) end      -- or the pieces shake against each other
                s.cells[#s.cells + 1] = { art = c, layer = layer, col = col, row = row }
            end
        end
    end
    f.solid = s
    return s
end

local CORNERS = { { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }      -- the game's order: upper left, lower left, upper right, lower right
function Q.drawSolid(f, turn, pitch, down)
    local s = f.solid or buildSolid(f)
    local n, px, half, solid = Q.CELLS, f.atPx or Q.sizePx(), (f.atPx or Q.sizePx()) / 2, cfg().opacity / 100
    if s.px ~= px or s.opacity ~= solid then
        for _, c in ipairs(s.cells) do
            local l = c.layer
            c.art:SetSize(px / n, px / n)
            c.art:ClearAllPoints()
            c.art:SetPoint("TOPLEFT", f, "CENTER", c.col * px / n - half, half - c.row * px / n)
            c.art:SetVertexColor(l.r, l.g, l.b, l.a or (l.under and solid) or 1)      -- see-through: what lies under it must not show much
        end
        s.px, s.opacity, s.turn = px, solid, nil
    end
    if s.down ~= down then      -- standing on its tip it has no shadow
        s.down = down
        for _, c in ipairs(s.cells) do if c.layer.ground then c.art:SetShown(not down) end end
    end
    if s.turn and math.abs(s.turn - turn) < 0.004 and math.abs(s.pitch - pitch) < 0.004 then return end
    s.turn, s.pitch = turn, pitch
    local cp, sp, ct, st = math.cos(pitch), math.sin(pitch), math.cos(turn), math.sin(turn)      -- once for all 256 corners
    for _, c in ipairs(s.cells) do
        local ground = c.layer.ground
        for i, k in ipairs(CORNERS) do
            local u, v = (c.col + k[1]) * 2 / n - 1, 1 - (c.row + k[2]) * 2 / n
            local x, y = project(u, v, c.layer.h, ground and 1 or cp, ground and 0 or sp, ct, st)
            c.art:SetVertexOffset(i, (x * Q.BIGGER - u) * half, (y * Q.BIGGER - v) * half)
        end
    end
end

-- the tilt drawn now, on its way to the one asked for: the ground is not smooth and the arrow should not nod
function Q.tilt(f, slope)
    local want = math.max(Q.DOWN, math.min(Q.UP, slope or 0))
    f.pitch = (f.pitch or 0) + (want - (f.pitch or 0)) * 0.2
    if math.abs(f.pitch - want) < 0.01 then f.pitch = want end
    return f.pitch
end

-- the arrow's picture, in 3D or flat on the screen; no turn: put away; down: you are there, it stands on its tip and points at the ground
function Q.showPicture(f, turn, slope, down)
    if down then turn = math.pi end
    local solid = turn and cfg().solid and f.art.SetVertexOffset and true or false
    if solid and down then f.pitch = nil; Q.drawSolid(f, turn, -math.pi / 2, true)
    elseif solid then Q.drawSolid(f, turn, Q.tilt(f, slope)) end
    if turn then f.art:SetRotation(turn) end  -- claims C8 and C9
    f.art:SetShown(turn ~= nil and not solid)
    if f.solid then f.solid:SetShown(solid) end
end
function Q.solidOn() return cfg().solid end
function Q.toggleSolid() local a = cfg(); a.solid = not a.solid end

local arrow

local function build()
    if arrow then return arrow end
    arrow = CreateFrame("Frame", "UbermocForeverQuestArrow", UIParent)
    arrow:SetFrameStrata("MEDIUM")
    arrow:EnableMouse(true)              -- claim C34: a frame only hears the mouse once it is enabled
    arrow:RegisterForDrag("LeftButton")  -- claim C22
    arrow:SetClampedToScreen(true)       -- claim C38
    arrow.art = arrow:CreateTexture(nil, "OVERLAY")
    arrow.art:SetPoint("CENTER", arrow, "CENTER", 0, 0)   -- a texture with no point is never drawn
    arrow.art:SetTexture(Q.ART)
    -- the games own distance font (claim C39), under the arrow like Blizzard's
    arrow.text = arrow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    arrow.text:SetPoint("TOP", arrow, "BOTTOM", 0, 4)
    -- under the distance: what the stop is, and the one after it
    arrow.note = arrow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    arrow.note:SetPoint("TOP", arrow.text, "BOTTOM", 0, -2)
    arrow.note:SetWidth(Q.WORDS)
    -- a font string only wraps when it is asked to (claim C166), and a stop's words can be long
    arrow.note:SetWordWrap(true)
    arrow.ruler = arrow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")      -- never shown: how wide a line is
    arrow.ruler:Hide()
    -- the games handler names for a frame that registers for drags (claim C37): start keeps it moving,
    -- stop leaves the place saved for this character
    arrow:SetScript("OnDragStart", function(self)
        self.moving = true
    end)
    arrow:SetScript("OnDragStop", function(self)
        self.moving = nil
        local fx, fy = Q.moveFromCursor()
        if fx then Q.setPlace(fx, fy) end
    end)
    arrow:Hide()
    return arrow
end

function Q.frame() return build() end

local function hide()
    if arrow and arrow:IsShown() then arrow:Hide() end
    if UF.QuestTrail then UF.QuestTrail.draw() end       -- no arrow, no dots
end

-- the distance line, as the game writes it (claims C39, C40, C41); cross-map yards are approximate
-- `level`: yards the stop is above you, or below you when negative; nil when it is on your level or that is not known
function Q.showDistance(f, yards, approximate, level)
    if not f.text then return end
    local text = yards and (approximate and "~" or "") .. tostring(math.floor(yards + 0.5)) .. " yd" .. (level and (level > 0 and ", above you" or ", below you") or "") or ""
    if f.distText ~= text then f.distText = text; f.text:SetText(text) end
end

-- While the way on foot is worked out the arrow points straight at the stop, through whatever is there: the game's own loading ring turns beside
-- it and the words say so. what: "search", "fight" (it has to wait for the end of one) or nil.
Q.FINDING = { search = "Finding the way...", fight = "The way comes after the fight" }
function Q.showFinding(f, what)
    if what and f.ring == nil then
        local ok, ring = pcall(CreateFrame, "Frame", nil, f, "LoadingSpinnerTemplate")
        f.ring = ok and ring or false
        if f.ring then
            f.ring:SetSize(26, 26)
            f.ring:SetPoint("RIGHT", f, "LEFT", -2, 0)
            f.ring:Hide()
        end
    end
    local turning = what == "search"
    if f.ring and f.ringOn ~= turning then f.ringOn = turning; f.ring:SetShown(turning) end
    return Q.FINDING[what]
end

-- A line wider than the words may be is cut at the space nearest its middle: left to the game, its last word stood on a line of its own.
-- width(text): how wide it is drawn. A line that needs more than two is left to the game.
Q.WORDS = 300
function Q.twoLines(line, width)
    if width(line) <= Q.WORDS then return line end
    local best, at
    for i in line:gmatch("() ") do
        local longer = math.max(width(line:sub(1, i - 1)), width(line:sub(i + 1)))
        if longer <= Q.WORDS and not (best and best <= longer) then best, at = longer, i end
    end
    return at and line:sub(1, at - 1) .. "\n" .. line:sub(at + 1) or line
end

-- the line under the distance: the stop and the one after it, put away when there is nothing to say
function Q.setNote(f, text)
    if not f.note then return end
    if f.noteText ~= text then
        local function width(s) f.ruler:SetText(s); return f.ruler:GetStringWidth() or 0 end
        f.note:SetText(((text or ""):gsub("[^\n]+", function(line) return Q.twoLines(line, width) end)))
        f.noteText = text
    end
    local want = (text ~= nil and text ~= "") and true or false
    if f.note:IsShown() ~= want then
        if want then f.note:Show() else f.note:Hide() end
    end
end

local function appear(f) if not f:IsShown() then f:Show(); UF.Look.fadeIn(f) end end

-- no direction to show: only what to do now and where it goes from there
local function onlyWords(f, label, stop)
    Q.why = nil
    Q.applyOpacity(f)
    Q.showPicture(f, nil)
    Q.showDistance(f, nil)
    Q.showFinding(f, nil)
    Q.setNote(f, label .. (stop and "\nThen: " .. (stop.label or "?") or ""))
    if UF.QuestTrail then UF.try("QuestTrail.draw", UF.QuestTrail.draw) end
    appear(f)
end
-- Where you were going is kept for the tram, also over a /reload in there.
local function keepStop(a, stop)
    local l = a.last
    if l and l.map == stop.map and l.x == stop.x and l.y == stop.y and l.label == stop.label and l.who == UF.guid() then return end
    if type(stop.map) == "number" then a.last = { map = stop.map, x = stop.x, y = stop.y, label = stop.label, who = UF.guid() } end
end
-- in the tram's tunnel, where the game gives no position; true when it showed something
local function inTram(f, a)
    local X = UF.Crossing
    if not (X and a.last and a.last.who == UF.guid() and X.inTram()) then return false end
    local _, label = UF.try("Crossing.tram", X.tram, a.last)
    if type(label) ~= "string" then return false end
    onlyWords(f, label, a.last)
    return true
end

local acc = 0
local drv = CreateFrame("Frame")

-- where the button with the Hearthstone or a quest's item goes (Crossing.lua): beside the arrow, on the side with room; in the arrow's place when there are only words
local function stoneAt(f, alone, item)
    local left = Q.place().fx > 0.85
    local side = alone and 0 or (f.atPx / 2 + 8 + UF.Crossing.STONE_PX / 2) * (left and -1 or 1)
    Q.stone = { f.atX + side, f.atY, left, item }
end
local function update()
    Q.stone = nil
    local a = cfg()
    if not a.on then Q.why = "switched off"; hide(); return end
    local f = build()
    if not f.art then Q.why = "no picture for the arrow"; hide(); return end

    -- follow the cursor while the drag is held, then the place is kept (claims C33, C35, C43)
    if f.moving then
        local fx, fy = Q.moveFromCursor()
        if fx then Q.setPlace(fx, fy) end
    end
    local p = Q.place()
    local ox, oy = Q.pointFor(p.fx, p.fy)
    if not ox then Q.why = "the screen size is not known yet"; hide(); return end
    local px = Q.sizePx()
    if f.atX ~= ox or f.atY ~= oy or f.atPx ~= px then          -- only when the place or size changed, not twenty times a second
        f:ClearAllPoints()
        f:SetPoint("CENTER", UIParent, "CENTER", ox, oy)
        f:SetSize(px, px)
        f.art:SetSize(px, px)
        f.atX, f.atY, f.atPx = ox, oy, px
    end

    local here
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, m = pcall(C_Map.GetBestMapForUnit, "player")  -- claim C13
        if ok then here = m end
    end
    if not here and inTram(f, a) then return end
    if not here then Q.why = "the game does not say which map you are on"; hide(); return end

    local pos
    if C_Map and C_Map.GetPlayerMapPosition then
        local ok, v = pcall(C_Map.GetPlayerMapPosition, here, "player")  -- claim C14
        if ok then pos = v end
    end
    if (not pos or not pos.x or not pos.y) and inTram(f, a) then return end
    if not pos or not pos.x or not pos.y then Q.why = "the game does not give your position on this map"; hide(); return end
    if issecretvalue and (issecretvalue(pos.x) or issecretvalue(pos.y)) then hide(); return end

    -- where to go comes from the quest guide (QuestGuide.lua, the addon's own quest data): the focused quest's nearest unfinished objective
    -- or turn-in, else the nearest over the whole log, else the nearest quest to pick up for your level. One way of turning: the bearing
    -- to that stop minus the way you face (as ThePath and ForeverPlusPlus draw theirs; docs/RESEARCH-QUEST-ARROW.md).
    local g, gwhy
    if UF.QuestGuide then g, gwhy = UF.QuestGuide.aim() end
    if not g and gwhy and gwhy == UF.QuestGuide.nothingLeft() then onlyWords(f, gwhy); Q.why = gwhy; return end
    if not g then Q.why = gwhy or "the quest guide is not loaded"; hide(); return end
    local face = Q.facing()  -- claim C6
    if not face then Q.why = "the game does not give the direction you face"; hide(); return end
    -- a stop reached: the next one in the trail is shown (the guide picks it again as objectives finish), and the distance and the direction are
    -- the shown stop's own, so the words and the arrow always speak of the same place
    -- there: in the blue area of its quest already. The words stay, the arrow points down at 0 yards, and there is no way to follow (1.4.48).
    local stop, yards, angle, there = UF.QuestGuide.showing(g)
    local atStop = yards
    keepStop(a, stop)
    -- the way on foot (QuestTrail.lua): the arrow follows it, and without one it points straight at the stop
    local way, spot, _ = nil, UF.QuestGuide.here(), nil
    -- a boat, a zeppelin, the tram or a portal first (Crossing.lua): the arrow then leads to that
    local leg, goal = nil, stop
    if UF.Crossing and spot and not there then
        _, leg = UF.try("Crossing.guide", UF.Crossing.guide, stop, spot)
        if type(leg) ~= "table" then leg = nil end
        if leg then goal, yards, angle = leg.stop, leg.yards, leg.bearing end
    end
    if leg and leg.riding then                    -- on board there is nothing to walk to: only the words
        onlyWords(f, leg.label, stop)
        return
    end
    -- your Hearthstone, offered when it is much quicker; the only way there: just the words
    local offer
    if UF.Crossing and spot and not there then
        _, offer = UF.try("Crossing.offer", UF.Crossing.offer, stop, spot)
        if type(offer) ~= "string" then offer = nil end
    end
    if not angle and offer then onlyWords(f, offer, stop); stoneAt(f, true); return end
    if not angle then Q.why = "the stop is on another continent"; hide(); return end
    if there then yards = 0 end
    if UF.QuestTrail and spot and not there then
        _, way = UF.try("QuestTrail.guide", UF.QuestTrail.guide, goal, spot)
        if type(way) ~= "table" then way = nil end
        if way and way.bearing then angle, yards = way.bearing, way.yards end
    end
    local level = way and way.level
    local turn = Q.rotation(angle, face)
    Q.last = { here = here, target = stop.map, source = g.mode, quest = stop.quest }
    f.source = g.mode

    Q.why = nil
    Q.applyOpacity(f)
    Q.showPicture(f, turn, way and way.slope, there)
    -- the numbers behind the arrow (DB.qarrow.debug, written at /reload or logout, printed by /ubf arrow)
    local d = a.debug or {}
    a.debug = d
    d.mode, d.quest, d.here, d.aimMap = g.mode, stop.quest, here, stop.map
    d.px, d.py, d.ax, d.ay = pos.x, pos.y, stop.x, stop.y
    d.facing, d.bearing, d.turn, d.yards = face, angle, turn, yards
    d.label, d.there = stop.label, there
    d.tilt = f.pitch
    if UF.Crossing and GetBindLocation then d.inn, d.offer = UF.Crossing.homeText(), offer or "none" end
    local okR, applied = pcall(f.art.GetRotation, f.art)
    d.applied = (okR and type(applied) == "number") and applied or nil
    -- the stop after the one shown
    local nextStop
    for i, s in ipairs(g.trail or {}) do if s == stop then nextStop = g.trail[i + 1] end end
    if leg then nextStop = stop end
    local note = leg and leg.label or stop.label or ""
    if g.title then note = g.title .. "\n" .. note end      -- the leveling guide: the zone and your level
    if nextStop then note = note .. "\nThen: " .. (nextStop.label or "?") end
    if offer then
        note = note .. "\n|cffffd100" .. offer .. "|r"
        stoneAt(f)
    end
    -- the item of the quest you are at goes before the stone
    local _, item = UF.try("QuestGuide.questItem", UF.QuestGuide.questItem, stop, atStop, there)
    if type(item) == "number" and UF.Crossing then
        local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(item)
        if type(name) == "string" and not (issecretvalue and issecretvalue(name)) then note = note .. "\n|cffffd100Use: " .. name .. "|r" end
        stoneAt(f, false, item)
    end
    local words = Q.showFinding(f, way and way.finding)
    if words then note = "|cffffd100" .. words .. "|r\n" .. note end
    Q.setNote(f, note)
    Q.showDistance(f, yards, false, level)
    if UF.QuestTrail then UF.try("QuestTrail.draw", UF.QuestTrail.draw, not there and goal or nil, spot) end
    appear(f)
end

-- the button follows what the arrow shows
local function updateStone()
    if not UF.Crossing then return end
    local s = arrow and arrow:IsShown() and Q.stone
    if s then UF.Crossing.showStone(s[1], s[2], s[3], s[4]) else UF.Crossing.showStone(nil) end
    if s then UF.Crossing.fadeStone(arrow:GetAlpha()) end
end
Q.update, Q.updateStone = update, updateStone      -- for the offline test
drv:RegisterEvent("PLAYER_REGEN_DISABLED")         -- comes just before the lock of a fight: the button can still go
drv:SetScript("OnEvent", function() if UF.Crossing then UF.try("Hearthstone button", UF.Crossing.stoneFight) end end)
drv:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    if acc < 0.05 then return end
    acc = 0
    UF.try("QuestArrow.update", update)   -- an error here is kept for /ubf errors, not thrown away
    UF.try("Hearthstone button", updateStone)
end)

-- /ubf arrow: what the game answers for the arrow right now, so a mode that does nothing can be read instead of guessed
function Q.report()
    local a = cfg()
    UF.say("Quest arrow: " .. (a.on and "on" or "off") .. ", aims at the quest guide's next stop (/ubf guide lists the trail)")
    if Q.why then UF.say("The arrow is hidden: " .. Q.why .. ".") end
    if UF.QuestTrail then UF.QuestTrail.report() end
    if UF.Crossing and GetBindLocation then
        UF.say("Hearthstone: " .. tostring(GetBindLocation()) .. (UF.Crossing.home() and ", its place is known" or ", its place is not known yet: bind there or use the stone once")
            .. (UF.Crossing.stoneReady() and ", ready." or ", not ready."))
    end
    local d = cfg().debug
    if d and d.facing then
        local function deg(r) return string.format("%.0f", (r or 0) * 180 / math.pi) end
        UF.say(string.format("Numbers: you at %.4f %.4f on map %s, aiming at %.4f %.4f on map %s, %.0f yd",
            d.px or 0, d.py or 0, tostring(d.here), d.ax or 0, d.ay or 0, tostring(d.aimMap), d.yards or 0))
        UF.say("You face " .. deg(d.facing) .. " deg counter-clockwise from north, the bearing is " .. deg(d.bearing) .. ", the arrow is turned "
            .. deg(d.turn) .. " (the picture reports " .. (d.applied and deg(d.applied) or "nothing") .. "), aim " .. tostring(d.mode))
    end
    local l = Q.last
    if not l then UF.say("Nothing has been pointed at yet."); return end
    UF.say("Standing on map " .. tostring(l.here) .. ", objective on map " .. tostring(l.target) .. ", quest " .. tostring(l.quest)
        .. ", aiming by: " .. tostring(l.source))
end

-- Settings buttons (the options window calls these).
function Q.toggle() local a = cfg(); a.on = not a.on; if not a.on then hide() end end
function Q.name() return cfg().on and "On" or "Off" end

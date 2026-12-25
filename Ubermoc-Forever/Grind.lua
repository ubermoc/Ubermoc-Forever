----------------------------------------------------------------------
-- Ubermoc Forever: grinding spots for your level (UF.Grind), 1.4.23. The Quests page lists them and sends you to one.
-- The spots are in GrindSpots.lua (generated); where they come from: docs/RESEARCH-GRINDING.md.
----------------------------------------------------------------------
local _, UF = ...
local V = {}
UF.Grind = V

V.SHOW = 6              -- how many the list shows
V.ISLE = 2521           -- Zephras Isle, for the Skyborne only

local function value(s, me, here)
    if s[8] and s[8] ~= me.side then return nil end
    if s[1] == V.ISLE and me.race ~= 95 and me.race ~= 96 then return nil end
    local level = math.max(5, math.min(60, me.level))
    if s[4] > level + 1 or s[5] < level - 3 then return nil end
    local v = math.abs((s[4] + s[5]) / 2 - (level - 0.5))       -- mobs of your level or one below are the best
    if s[9] then v = v - 0.4 end
    if s[10] then v = v - 0.4 end
    if here then
        local cont, x, y = UF.QuestGuide.world(s[1], s[2] / 100, s[3] / 100)
        if cont ~= here.cont then v = v + 2
        elseif x then v = v + math.min(1.5, math.sqrt((x - here.wx) ^ 2 + (y - here.wy) ^ 2) / 4000) end
    end
    return v
end

-- the best spots for you, best first
function V.list()
    local p = UF.QuestGuide.player()
    local me = { level = p.level or 1, race = p.race, side = p.faction }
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

local picks, at, level
local function fresh()
    local list, l = V.list()
    picks, at, level = list, 0, l
end
function V.name(s)
    local zone = UF.Leveling.nameOf(s[1])
    return s[7] and (zone .. ", " .. s[7]) or zone
end
function V.line(s)
    local mobs = s[4] == s[5] and ("level " .. s[4]) or ("level " .. s[4] .. " to " .. s[5])
    return ("%s: %s, %s%s"):format(V.name(s), s[6], mobs, s[9] and " (respawns fast)" or "")
end
function V.text()
    fresh()
    if #picks == 0 then return "No spot in the list suits your level." end
    local out = {}
    for i, s in ipairs(picks) do out[i] = i .. ". " .. V.line(s) end
    return table.concat(out, "\n")
end
-- the waypoint on the next spot of the list
function V.go()
    if not picks or #picks == 0 or level ~= UF.QuestGuide.player().level then fresh() end
    if #picks == 0 then return end
    at = at % #picks + 1
    local s = picks[at]
    if not UF.FlightPaths.goTo({ map = s[1], x = s[2] / 100, y = s[3] / 100, name = V.name(s) }) then at = 0 end
end
function V.where() return picks and (at or 0) > 0 and (at .. " of " .. #picks) or "Go" end
function V.whereText()
    local s = picks and (at or 0) > 0 and picks[at]
    if not s then return "Puts your map waypoint on the first spot of the list, and the quest arrow leads you there while no quest is focused. Press again for the next spot." end
    return "Your waypoint is on " .. V.line(s) .. ". Press again for the next spot."
end
function V.forget() picks, at, level = nil, nil, nil end

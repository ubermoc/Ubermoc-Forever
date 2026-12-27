----------------------------------------------------------------------
-- Ubermoc Forever: the guide button on the world map (UF.MapMenu, 1.4.111). What you use while playing sits here, not among the options: the best zones
-- for your level, dungeons and grinding spots, the dungeon maps, what the arrow goes to, the leveling guide's steps and skips, dropping the quests of
-- a zone, the flight pins. The round button is made with the others (Grind.lua, UF.Trainers); the lists are the game's own menus. A longer list opens
-- as a menu of its own in the same place, never as a submenu (those are easily refused when opened by our click).
----------------------------------------------------------------------
local _, UF = ...
local M = {}
UF.MapMenu = M

local GREY = "|cff9d9d9d"
local function nameOf(map)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and info.name or ("Map " .. map)
end
-- the world map goes to that zone
function M.toMap(map)
    local wm = _G.WorldMapFrame
    if not (wm and wm:IsShown() and wm.SetMapID) then return end
    if securecallfunction then securecallfunction(wm.SetMapID, wm, map) else wm:SetMapID(map) end
end
-- another list in the place of the one that closes with this press
local function then_(list) C_Timer.After(0, function() UF.try("Map menu: list", UF.Trainers.menu, UF.Trainers._buttons().guide, list) end) end
local function line(root, text, fn) return root:CreateButton(text, function() if fn then UF.try("Map menu: " .. text, fn) end end) end
local function nothing(root, text) line(root, GREY .. text .. "|r") end

function M.zones(_, root)
    local G = UF.QuestGuide
    local z = G.zones()
    root:CreateTitle("Best zones for my level")
    if not G.data() then nothing(root, "The " .. G.noData()); return end
    if #z == 0 then nothing(root, "No quest in the data suits your level right now"); return end
    for i = 1, math.min(8, #z) do
        line(root, ("%s  %s%d quests, level %d to %d|r"):format(z[i].name, GREY, z[i].count, z[i].low, z[i].high), function() M.toMap(z[i].map) end)
    end
end
function M.arrow(_, root)
    local G = UF.QuestGuide
    root:CreateTitle("The arrow goes to")
    for _, v in ipairs(G.ONLY) do
        root:CreateRadio(G.ONLY_NAMES[v], function() return (G.only() and UF.DB().arrowOnly or "all") == v end, function() UF.try("Map menu: arrow", G.setOnly, v) end)
    end
end
function M.steps(_, root)
    root:CreateTitle("My next steps")
    for s in UF.Leveling.stepsText():gmatch("[^\n]+") do line(root, s) end
end
function M.route(_, root)
    local V, G = UF.Leveling, UF.QuestGuide
    root:CreateTitle("My way to 60")
    local me = V.me()
    local list = G.data() and me.level < V.TOP and V.route(me, G.here()) or {}
    if #list == 0 then for s in V.routeText():gmatch("[^\n]+") do nothing(root, s) end end
    for _, c in ipairs(list) do line(root, ("%d to %d: %s"):format(c.from, c.to, nameOf(c.map)), function() M.toMap(c.map) end) end
end
function M.drop(_, root)
    local L = UF.QuestGuide.Drop
    root:CreateTitle("Drop the unfinished quests of")
    local all = L.zones()
    if #all == 0 then nothing(root, "You have no unfinished quests") end
    for _, z in ipairs(all) do line(root, ("%s  %s%d|r"):format(z.name, GREY, #z.quests), function() L.chosen = z.name; L.ask() end) end
end
function M.buttons(_, root)
    local T = UF.Trainers
    root:CreateTitle("Buttons on the map")
    for _, kind in ipairs(T.ORDER) do
        if kind ~= "guide" then root:CreateCheckbox(T.KINDS[kind].title, function() return T.enabled(kind) end, function() UF.try("Map menu: button", T.toggle, kind) end) end
    end
    root:CreateTitle("Elsewhere")
    root:CreateCheckbox("Profession guide: its tabs, and asking at vendors", UF.Crafting.enabled, function() UF.try("Map menu: profession guide", UF.Crafting.toggle) end)
end

function M.entries(_, root)
    local G, GR, V, FP = UF.QuestGuide, UF.Grind, UF.Leveling, UF.FlightPaths
    local on, guide = UF.QuestArrow.cfg().on, V.enabled()
    root:CreateTitle("Where to go")
    line(root, "Best zones for my level", function() then_(M.zones) end)
    line(root, "Dungeons and grinding spots", GR.open)
    line(root, "Dungeon quests and their chains", function() UF.DungeonQuests.open() end)
    line(root, "Dungeon and raid maps", function() UF.BossMap.open() end)
    line(root, "Professions: level up, shop, make money", function() UF.Crafting.open(1) end)
    if on then
        root:CreateTitle("Quest arrow")
        line(root, "Goes to: " .. G.onlyName(), function() then_(M.arrow) end)
        local away = GR.away()
        if away then line(root, ("Back to %s  %s(from %s)|r"):format(GR.homeName() == "Leveling guide" and "the leveling guide" or "your quests", GREY, away), GR.goBack) end
    end
    if on and guide then
        root:CreateTitle("Leveling guide")
        line(root, "My next steps", function() then_(M.steps) end)
        line(root, "My way to 60", function() then_(M.route) end)
        local nextUp = V.next()
        if nextUp then line(root, "Skip quest: " .. nextUp.name, function() V.skipStep(nextUp.id) end) end
        if V.mine().map then line(root, "Skip zone: " .. V.zoneText(), V.skipZone) end
        if V.skipped() > 0 then line(root, "Bring back what I skipped (" .. V.skipped() .. ")", V.unskip) end
    end
    root:CreateTitle("Quests and map")
    line(root, "Drop unfinished quests of a zone", function() then_(M.drop) end)
    root:CreateCheckbox("Flight paths I have not found", function() return FP.cfg().on end, function() UF.try("Map menu: flight paths", FP.togglePins) end)
    if FP.hiddenCount() > 0 then line(root, "Bring back hidden flight pins (" .. FP.hiddenCount() .. ")", FP.unhideAll) end
    line(root, "Choose the buttons here", function() then_(M.buttons) end)
end

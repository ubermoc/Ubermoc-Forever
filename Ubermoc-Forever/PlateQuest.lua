----------------------------------------------------------------------
-- Ubermoc Forever: a quest mark and the quest progress on nameplates (UF.PlateQuest), 1.3.129.
-- A unit that one of your active quests is about gets a small quest icon beside its name, and the progress of its objective
-- ("3/8", "45%") is written next to the icon. Two settings on the Combat page, both on by default.
--
-- Where the answers come from (Blizzard_APIDocumentationGenerated):
--   * C_QuestLog.UnitIsRelatedToActiveQuest(unit) -> bool (QuestLogDocumentation.lua:1287-1299): is this unit part of an active quest.
--     Its documentation gives no secret return, so the answer is read like any plain value (a secret one is treated as "no").
--   * C_TooltipInfo.GetUnit(unit) -> TooltipData (TooltipInfoDocumentation.lua:1181-1196) whose lines carry a type and a leftText; the
--     line types QuestObjective (8) and QuestTitle (17) are in TooltipInfoSharedDocumentation.lua:34-52. The objective line is
--     the same text the unit's tooltip shows ("Defias Thug slain: 3/8"), so the progress is taken from it: "a/b" or "n%".
--   * UNIT_QUEST_LOG_CHANGED (UnitDocumentation.lua:4563) and QUEST_LOG_UPDATE: when progress changes the plates are asked again.
-- The game's own nameplate code has nothing about quests (nothing in Blizzard_NamePlates), so this is ours entirely: our own
-- icon (the game's "QuestNormal" atlas) and our own font string, children of the plate's unit frame so the plate's own fading
-- carries over. Nothing is written on a game frame, no hook, no update loop. Everything is inside pcall.
-- A unit whose objectives are all finished is not marked any more, and neither is one the game still calls related when its quest is ready to hand in
-- (it does, with no counter in the tooltip: the mark stayed on those until 1.4.97).
----------------------------------------------------------------------
local _, UF = ...
local PQ = {}
UF.PlateQuest = PQ

local objs = setmetatable({}, { __mode = "k" })   -- plate unit frame -> our icon and text

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.quest == nil then d.plates.quest = true end
    if d.plates.questText == nil then d.plates.questText = true end
    return d.plates
end
PQ.db = db

function PQ.enabled() return db().quest == true end
function PQ.textEnabled() return db().questText == true end

-- one of the two settings ("quest" = the icon, "text" = the progress); the plates on screen are redone at once
function PQ.toggle(which)
    local d = db()
    if which == "quest" then d.quest = not d.quest
    elseif which == "text" then d.questText = not d.questText
    else return end
    PQ.applyAll()
end

-- The progress in the objective lines of a unit's tooltip: { any = something was there to tell by, done = every one is finished,
-- text = the first unfinished one's progress }. In a group the lines of the others stand there as well, below their names: those do not count.
-- `finished(line)` says whether the quest of a title line is ready to hand in: true, false, or nil when it cannot tell.
function PQ.parse(lines, finished)
    local T = Enum and Enum.TooltipDataLineType or {}
    local want, title, player = T.QuestObjective or 8, T.QuestTitle or 17, T.QuestPlayer or 18
    local me = UnitName and plain(UnitName("player"))
    local any, open, text = false, false, nil
    local ready, other = nil, false
    for _, l in ipairs(type(lines) == "table" and lines or {}) do
        local kind = type(l) == "table" and plain(l.type)
        local t = kind and plain(l.leftText)
        if kind == title then
            other, ready = false, finished and finished(l)
            if ready ~= nil then any = true; open = open or not ready end
        elseif kind == player then
            other = type(t) == "string" and type(me) == "string" and not t:find(me, 1, true)
        elseif kind == want and not other and not ready and type(t) == "string" then
            local a, b = t:match("(%d+)%s*/%s*(%d+)")
            local p = not a and t:match("(%d+)%s*%%")
            if plain(l.completed) == true then any = true
            elseif a then
                any = true
                if tonumber(a) < tonumber(b) then
                    open = true
                    text = text or (a .. "/" .. b)
                end
            elseif p then
                any = true
                if tonumber(p) < 100 then open = true; text = text or (p .. "%") end
            elseif plain(l.completed) == false then any, open = true, true end
        end
    end
    return { any = any, done = any and not open, text = text }
end

-- What our own quest data says: this creature drops something a quest still needs, or is one to kill. The game's answer below leaves out the ones that
-- only drop something. A creature's id is in its GUID; it is kept while the plate is there, since the game may hide it in a fight.
local ids = {}
local function creature(unit)
    local guid = UnitGUID and plain(UnitGUID(unit))
    local id = type(guid) == "string" and tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)") or guid:match("^Vehicle%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
    if id then ids[unit] = id end
    return id or (guid == nil and ids[unit]) or nil
end
function PQ.fromData(unit)
    local G = UF.QuestGuide
    if type(unit) ~= "string" or not (G and G.questMobs) then return nil end
    local ok, id = pcall(creature, unit)
    if not (ok and id) then return nil end
    local ok2, mobs = pcall(G.questMobs)
    local text = ok2 and type(mobs) == "table" and mobs[id]
    if type(text) ~= "string" then return nil end
    return { done = false, text = text ~= "" and text or nil }
end

-- nil when the unit has nothing to do with an active quest; else { done = bool, text = string or nil }
function PQ.state(unit)
    local s = PQ.fromGame(unit)
    if s and not s.done and s.text then return s end
    return PQ.fromData(unit) or s
end
function PQ.fromGame(unit)
    if type(unit) ~= "string" or not (C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest) then return nil end
    local ok, related = pcall(C_QuestLog.UnitIsRelatedToActiveQuest, unit)
    if not ok or plain(related) ~= true then return nil end
    local lines
    if C_TooltipInfo and C_TooltipInfo.GetUnit then
        local okT, data = pcall(C_TooltipInfo.GetUnit, unit)
        data = okT and plain(data) or nil
        if type(data) == "table" then lines = plain(data.lines) end
    end
    local G = UF.QuestGuide
    local p = PQ.parse(lines, G and G.titleReady)
    -- nothing to tell by: when our data knows every quest you still have to do, it also knows whether one of them needs this creature (PQ.fromData)
    if not p.any and G and G.allKnown then
        local okC, id = pcall(creature, unit)
        local okK, known = pcall(G.allKnown)
        if okC and id and okK and known then return { done = true } end
    end
    return { done = p.done == true, text = p.text }
end

-- our two pieces on one plate, made once (a hidden icon still holds its place, so the text stays where it is when only the text is on)
function PQ.make(uf)
    if not (uf and CreateFrame) then return nil end
    local okF, holder = pcall(CreateFrame, "Frame", nil, uf)
    if not okF or not holder then return nil end
    local o = { holder = holder }
    o.icon = holder:CreateTexture(nil, "OVERLAY")
    o.icon:SetSize(16, 16)
    if o.icon.SetAtlas then pcall(o.icon.SetAtlas, o.icon, "QuestNormal") end
    o.text = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmallOutline")
    local name = uf.name
    if name then
        pcall(o.icon.SetPoint, o.icon, "RIGHT", name, "LEFT", -2, 0)
    else
        pcall(o.icon.SetPoint, o.icon, "LEFT", uf, "LEFT", 0, 0)
    end
    pcall(o.text.SetPoint, o.text, "RIGHT", o.icon, "LEFT", -2, 0)
    pcall(o.text.SetTextColor, o.text, 1, 0.82, 0)
    o.icon:Hide(); o.text:Hide()
    return o
end

local function pieces(uf)
    local o = objs[uf]
    if o == nil then
        o = PQ.make(uf) or false
        objs[uf] = o
    end
    return o or nil
end

function PQ.clear(uf)
    local o = uf and objs[uf]
    if o then
        pcall(o.icon.Hide, o.icon)
        pcall(o.text.Hide, o.text)
    end
end

-- one plate: the mark and the progress for its unit, or nothing
function PQ.show(uf, unit)
    if not uf then return end
    local want = (PQ.enabled() or PQ.textEnabled()) and PQ.state(unit) or nil
    if not want or want.done then PQ.clear(uf); return end
    local o = pieces(uf)
    if not o then return end
    -- beside a rare's star, else beside the level we draw (PlateLevel.lua), else beside the name
    local lv = UF.PlateLevel and UF.PlateLevel.shown(uf)
    local PR = UF.PlateRare
    if PR then UF.try("PlateRare.show", PR.show, uf, unit) end      -- the mark goes to the left of the star
    local anchor = PR and PR.piece(uf) or lv
    if anchor then
        pcall(o.icon.ClearAllPoints, o.icon)
        pcall(o.icon.SetPoint, o.icon, "RIGHT", anchor, "LEFT", anchor == lv and -4 or -2, 0)
    elseif UF.NameHealth then UF.NameHealth.beside(o.icon, uf, 2) end
    if PQ.enabled() then pcall(o.icon.Show, o.icon) else pcall(o.icon.Hide, o.icon) end
    if PQ.textEnabled() and want.text then
        pcall(o.text.SetText, o.text, want.text)
        pcall(o.text.Show, o.text)
    else
        pcall(o.text.Hide, o.text)
    end
end

local function plateOf(unit)
    if type(unit) ~= "string" or not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok and type(plate) == "table" then return plate end
end

function PQ.applyAll()
    if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
    local ok, plates = pcall(C_NamePlate.GetNamePlates)
    if not ok or type(plates) ~= "table" then return end
    for _, plate in ipairs(plates) do
        local uf = plate.UnitFrame
        if type(uf) == "table" then
            local unit = plate.namePlateUnitToken
            if type(unit) ~= "string" then unit = uf.unit end
            pcall(PQ.show, uf, unit)
        end
    end
end

-- asked again at most once in a short while, however many events arrive together
local waiting = false
function PQ.later()
    if waiting then return end
    waiting = true
    local function run() waiting = false; PQ.applyAll() end
    if C_Timer and C_Timer.After then C_Timer.After(0.2, run) else run() end
end

-- a plate that appears is marked on the next frame, by itself (waiting for the shared pass above left the mark of the plate's last unit on it)
local fresh = {}
function PQ.soon(unit)
    if type(unit) ~= "string" then return end
    local first = next(fresh) == nil
    fresh[unit] = true
    if not first then return end
    local function run()
        local list = fresh
        fresh = {}
        for u in pairs(list) do
            local plate = plateOf(u)
            if plate and type(plate.UnitFrame) == "table" then UF.try("PlateQuest.show", PQ.show, plate.UnitFrame, u) end
        end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
end

local f = CreateFrame("Frame")
PQ._frame = f   -- for the offline test
f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
-- Who a creature is may be hidden when its plate appears, in a fight: looked at again when you target something and when the fight is over
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, event, unit)
    if type(unit) == "string" and (event == "NAME_PLATE_UNIT_ADDED" or event == "NAME_PLATE_UNIT_REMOVED") then ids[unit] = nil end      -- another creature now
    if event == "NAME_PLATE_UNIT_ADDED" then
        PQ.soon(unit)      -- not inside the game's own event dispatch (Nameplates.lua, N.later)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        local plate = plateOf(unit)
        local uf = plate and plate.UnitFrame
        if type(uf) == "table" then PQ.clear(uf) end
    else
        PQ.later()
    end
end)

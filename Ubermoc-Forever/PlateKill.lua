----------------------------------------------------------------------
-- Ubermoc Forever: a skull on the target's nameplate when the damage still
-- to come will kill it (UF.PlateKill).
--
-- What is counted, all of it plain numbers of ours:
--   * the class's finisher (Execute, Hammer of Wrath, Shadow Word: Death,
--     Shadowburn, Eviscerate, Ferocious Bite),
--   * the DoTs still running on the target, counted tick by tick until they
--     run out,
--   * a spell the player has started casting, counted from the moment the cast
--     begins until it lands (UNIT_SPELLCAST_START, then SUCCEEDED or
--     STOP/FAILED/INTERRUPTED; UnitDocumentation.lua:4819-4870).
--
-- Health is secret for our code (UnitDocumentation.lua:1526), so it is never
-- compared, only passed to SetValue (SimpleStatusBarAPIDocumentation.lua:355),
-- the way NameHealth.lua does it: a hidden bar of ours with
-- SetMinMaxValues(damage, damage + 1) is empty while the unit has damage worth
-- no more than our total and full above it. A clipping frame from the fill's
-- right edge holds the game's own skull (the same atlas the game's nameplate
-- level badge uses, Blizzard_NamePlateLevelFrame.xml:26).
--
-- DoTs cannot be read from the game (secret auras), so they are tracked from
-- the player's own casts: UNIT_SPELLCAST_SUCCEEDED for one of the class's DoT
-- spells starts a tick clock of our own. Only the current target is tracked:
-- NPC GUIDs are secret, so which plate a DoT landed on cannot be told.
----------------------------------------------------------------------
local _, UF = ...
local PK = {}
UF.PlateKill = PK

PK.SKULL_ATLAS = "ui-hud-nameplates-levelindicator-skull"
PK.SKULL_TEXTURE = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
PK.CAST_WINDOW = 4        -- seconds a cast in the air still counts after it started
PK.REREAD = 0.25          -- seconds between re-reads while the target is hurt

-- The class's finisher, from docs/KILL-MARKER.md:28-39.
PK.FINISHERS = {
    WARRIOR = { name = "Execute", ids = { 5308, 20658, 20660, 20661, 20662 } },
    PALADIN = { name = "Hammer of Wrath", ids = { 24275, 24274, 24239 } },
    PRIEST = { name = "Shadow Word: Death", ids = { 1309595, 1309633, 1309635, 1309636 } },
    WARLOCK = { name = "Shadowburn", ids = { 17877, 18867, 18868, 18869, 18870, 18871 } },
    ROGUE = { name = "Eviscerate", ids = { 2098, 6760, 6761, 6762, 8623, 8624, 11299, 11300, 31016 } },
    DRUID = { name = "Ferocious Bite", ids = { 1328618, 22568, 22827, 22828, 22829, 31018 } },
    HUNTER = nil, MAGE = nil, SHAMAN = nil,
}

-- DoT spells of each class: { spellID, tick in ms, ticks, damage of one tick
-- without spell damage }. The tick counts and periods are the client's own
-- (EffectAuraPeriod / the effect counts); the per-tick numbers are the base
-- damage the same tables give. The spell's own tooltip, which already includes
-- spell damage, is preferred when it can be read.
PK.DOTS = {
    DRUID = {
        { 8921, 3000, 3, 4 },
        { 339, 3000, 4, 5 },
        { 8924, 3000, 4, 6 },
        { 8925, 3000, 4, 9 },
        { 1062, 3000, 5, 9 },
        { 1079, 2000, 6, 4 },
        { 8926, 3000, 4, 13 },
        { 1822, 3000, 3, 20 },
        { 5195, 3000, 6, 12 },
        { 8927, 3000, 4, 19 },
        { 9492, 2000, 6, 5 },
        { 24974, 2000, 6, 15 },
        { 1823, 3000, 3, 26 },
        { 8928, 3000, 4, 23 },
        { 1328616, 3000, 5, 6 },
        { 9005, 3000, 6, 19 },
        { 9493, 2000, 6, 8 },
        { 5196, 3000, 7, 16 },
        { 8929, 3000, 4, 31 },
        { 16914, 1000, 10, 68 },
        { 24975, 2000, 6, 20 },
        { 414644, 3000, 5, 10 },
        { 1824, 3000, 3, 32 },
        { 9752, 2000, 6, 10 },
        { 9823, 3000, 6, 25 },
        { 9833, 3000, 4, 39 },
        { 9852, 3000, 8, 21 },
        { 17401, 1000, 10, 98 },
        { 24976, 2000, 6, 25 },
        { 1235826, 3000, 5, 12 },
        { 9834, 3000, 4, 49 },
        { 9894, 2000, 6, 14 },
        { 9904, 3000, 3, 42 },
        { 9827, 3000, 6, 31 },
        { 9835, 3000, 4, 60 },
        { 9853, 3000, 9, 26 },
        { 1235827, 3000, 5, 15 },
        { 9896, 2000, 6, 19 },
        { 17402, 1000, 10, 132 },
        { 24977, 2000, 6, 31 },
    },
    HUNTER = {
        { 1978, 3000, 5, 3 },
        { 13549, 3000, 5, 7 },
        { 13550, 3000, 5, 14 },
        { 13551, 3000, 5, 26 },
        { 13552, 3000, 5, 40 },
        { 13813, 2000, 10, 15 },
        { 1510, 1000, 6, 70 },
        { 13553, 3000, 5, 58 },
        { 14316, 2000, 10, 24 },
        { 13554, 3000, 5, 75 },
        { 14294, 1000, 6, 91 },
        { 14317, 2000, 10, 33 },
        { 13555, 3000, 5, 100 },
        { 14295, 1000, 6, 112 },
        { 25295, 3000, 5, 135 },
    },
    MAGE = {
        { 143, 2000, 3, 1 },
        { 5143, 1000, 3, 27 },
        { 145, 2000, 3, 2 },
        { 2120, 2000, 4, 11 },
        { 5144, 1000, 4, 38 },
        { 3140, 2000, 4, 3 },
        { 10, 1000, 8, 24 },
        { 2121, 2000, 4, 21 },
        { 5145, 1000, 5, 53 },
        { 8400, 2000, 4, 4 },
        { 12505, 3000, 4, 14 },
        { 6141, 1000, 8, 42 },
        { 8401, 2000, 4, 6 },
        { 12522, 3000, 4, 19 },
        { 8416, 1000, 5, 75 },
        { 8422, 2000, 4, 33 },
        { 8402, 2000, 4, 6 },
        { 8427, 1000, 8, 62 },
        { 12523, 3000, 4, 25 },
        { 8417, 1000, 5, 107 },
        { 8423, 2000, 4, 47 },
        { 401502, 3000, 3, 9 },
        { 10148, 2000, 4, 8 },
        { 12524, 3000, 4, 31 },
        { 10185, 1000, 8, 87 },
        { 10149, 2000, 4, 10 },
        { 10211, 1000, 5, 147 },
        { 10215, 2000, 4, 64 },
        { 12525, 3000, 4, 38 },
        { 1237312, 3000, 3, 13 },
        { 10186, 1000, 8, 114 },
        { 10150, 2000, 4, 12 },
        { 12526, 3000, 4, 46 },
        { 10212, 1000, 5, 193 },
        { 10216, 2000, 4, 83 },
        { 25345, 1000, 5, 236 },
        { 10151, 2000, 4, 14 },
        { 10187, 1000, 8, 146 },
        { 18809, 3000, 4, 53 },
        { 25306, 2000, 4, 15 },
        { 1237313, 3000, 3, 19 },
    },
    PALADIN = {
        { 26573, 1000, 8, 2 },
        { 20116, 1000, 8, 3 },
        { 20922, 1000, 8, 6 },
        { 20923, 1000, 8, 8 },
        { 20924, 1000, 8, 12 },
    },
    PRIEST = {
        { 589, 3000, 6, 5 },
        { 594, 3000, 6, 10 },
        { 10797, 1000, 6, 27 },
        { 970, 3000, 6, 18 },
        { 19296, 1000, 6, 50 },
        { 2944, 3000, 8, 16 },
        { 14914, 2000, 5, 4 },
        { 15262, 2000, 5, 5 },
        { 992, 3000, 6, 30 },
        { 19299, 1000, 6, 88 },
        { 17311, 1000, 3, 34 },
        { 19276, 3000, 8, 29 },
        { 15263, 2000, 5, 6 },
        { 2767, 3000, 6, 48 },
        { 19302, 1000, 6, 127 },
        { 15264, 2000, 5, 7 },
        { 17312, 1000, 3, 51 },
        { 19277, 3000, 8, 43 },
        { 10892, 3000, 6, 71 },
        { 15265, 2000, 5, 9 },
        { 19303, 1000, 6, 178 },
        { 17313, 1000, 3, 75 },
        { 19278, 3000, 8, 61 },
        { 15266, 2000, 5, 10 },
        { 10893, 3000, 6, 97 },
        { 19304, 1000, 6, 240 },
        { 17314, 1000, 3, 98 },
        { 19279, 3000, 8, 82 },
        { 15267, 2000, 5, 13 },
        { 10894, 3000, 6, 127 },
        { 19305, 1000, 6, 300 },
        { 15261, 2000, 5, 15 },
        { 18807, 1000, 3, 130 },
        { 19280, 3000, 8, 106 },
    },
    ROGUE = {
        { 11290, 3000, 6, 109 },
        { 11275, 2000, 3, 41 },
    },
    SHAMAN = {
        { 8050, 3000, 4, 7 },
        { 8052, 3000, 4, 12 },
        { 8053, 3000, 4, 24 },
        { 10447, 3000, 4, 42 },
        { 10448, 3000, 4, 64 },
        { 29228, 3000, 4, 80 },
    },
    WARLOCK = {
        { 348, 3000, 5, 3 },
        { 172, 3000, 4, 10 },
        { 707, 3000, 5, 6 },
        { 1120, 3000, 5, 17 },
        { 689, 1000, 5, 12 },
        { 6222, 3000, 5, 13 },
        { 1094, 3000, 5, 12 },
        { 5740, 2000, 4, 40 },
        { 699, 1000, 5, 17 },
        { 6223, 3000, 6, 22 },
        { 8288, 3000, 5, 34 },
        { 709, 1000, 5, 26 },
        { 1949, 1000, 15, 82 },
        { 2941, 3000, 5, 19 },
        { 6219, 2000, 4, 91 },
        { 7648, 3000, 6, 28 },
        { 7651, 1000, 5, 34 },
        { 8289, 3000, 5, 54 },
        { 18879, 3000, 10, 19 },
        { 11665, 3000, 5, 25 },
        { 11683, 1000, 15, 137 },
        { 11671, 3000, 6, 40 },
        { 11677, 2000, 4, 149 },
        { 11699, 1000, 5, 43 },
        { 18880, 3000, 10, 29 },
        { 11667, 3000, 5, 38 },
        { 11675, 3000, 5, 84 },
        { 11672, 3000, 6, 57 },
        { 11684, 1000, 15, 206 },
        { 11700, 1000, 5, 51 },
        { 11678, 2000, 4, 220 },
        { 18881, 3000, 10, 41 },
        { 11668, 3000, 5, 52 },
        { 25309, 3000, 5, 55 },
        { 25311, 3000, 6, 73 },
    },
    WARRIOR = {
        { 772, 3000, 3, 5 },
        { 6546, 3000, 4, 7 },
        { 6547, 3000, 5, 9 },
        { 6548, 3000, 6, 11 },
        { 11572, 3000, 7, 14 },
        { 11573, 3000, 7, 18 },
    },
}

-- A class name is a fallback for the filename token (UnitClass' first answer).
local CLASS_BY_NAME = {
    Warrior = "WARRIOR", Paladin = "PALADIN", Hunter = "HUNTER", Rogue = "ROGUE",
    Priest = "PRIEST", Warlock = "WARLOCK", Druid = "DRUID", Mage = "MAGE", Shaman = "SHAMAN",
}

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.kill == nil then d.plates.kill = true end
    return d.plates
end
PK.db = db

function PK.enabled() return db().kill == true end
function PK.toggle()
    local d = db()
    d.kill = not PK.enabled()
    local N = UF.Nameplates
    if N and N.applyAll then N.applyAll() end
end

-- The player's class token, or nil when the game cannot give a plain answer.
function PK.classToken()
    if not UnitClass then return nil end
    local ok, className, classFilename = pcall(UnitClass, "player")
    if not ok then return nil end
    className = plain(className)
    classFilename = plain(classFilename)
    if type(classFilename) == "string" then return classFilename end
    if type(className) == "string" then return CLASS_BY_NAME[className] end
    return nil
end

function PK.finisher(token)
    token = plain(token)
    if type(token) ~= "string" then return nil end
    return PK.FINISHERS[token]
end

-- The first one or two numbers in front of the word "damage": the game's own
-- text already carries spell damage, so "288 Shadow damage" is 288 and
-- "36 to 41 Shadow damage" is the average of the two. nil when no number is there.
function PK.parseDamage(text)
    if type(text) ~= "string" or text == "" then return nil end
    local i = text:lower():find("damage", 1, true)
    if not i then return nil end
    local head = text:sub(1, i)
    local a, b
    for num in head:gmatch("%d+") do
        if not a then a = tonumber(num) else b = tonumber(num); break end
    end
    if type(a) ~= "number" then return nil end
    if type(b) == "number" and b > a then return (a + b) / 2 end
    return a
end

-- one spell's damage, read from its own tooltip once and kept
local spellCache = {}
local function spellDamage(id)
    local cached = spellCache[id]
    if cached == nil then
        cached = false
        if C_Spell and C_Spell.GetSpellDescription then
            local ok, text = pcall(C_Spell.GetSpellDescription, id)
            if ok then cached = PK.parseDamage(text) or false end
        end
        spellCache[id] = cached
    end
    return cached or nil
end

-- The class's spells this marker knows: spellID -> what to count. Kept per class,
-- so a change of class (a relog on another character) rebuilds the list.
local function classSpells()
    local token = PK.classToken()
    if PK.KNOWN and PK.KNOWN.token == token then return PK.KNOWN.spells end
    local spells = {}
    local f = PK.finisher(token)
    if f then
        for _, id in ipairs(f.ids) do spells[id] = { kind = "finisher" } end
    end
    local dots = PK.DOTS[token]
    if dots then
        for _, e in ipairs(dots) do
            spells[e[1]] = { kind = "dot", period = e[2] / 1000, ticks = e[3], base = e[4] }
        end
    end
    PK.KNOWN = { token = token, spells = spells }
    return spells
end
PK.classSpells = classSpells

-- What is being counted right now: casts in the air and DoTs still running.
-- Plain numbers of ours, so they can be added and compared freely.
local tracked = { casts = {}, dots = {} }
PK.tracked = tracked

function PK.reset()
    tracked.casts, tracked.dots = {}, {}
end

-- What one tracked entry is worth right now: the spell's own number when it can
-- be read, its base number otherwise; a DoT counts per tick.
local function worth(entry)
    local n = spellDamage(entry.id)
    if not n then n = entry.base end
    if type(n) ~= "number" then return 0 end
    return entry.kind == "dot" and (n / entry.ticks) or n
end

-- A cast that has started: it counts from now on.
function PK.onCastStart(spellID)
    local entry = classSpells()[spellID]
    if not entry then return end
    tracked.casts[#tracked.casts + 1] = { id = spellID, kind = entry.kind, base = entry.base, ticks = entry.ticks,
                                          endsAt = GetTime() + PK.CAST_WINDOW }
end

-- A cast that landed: a DoT starts its tick clock, anything else keeps counting
-- for a moment while it is still in the air.
function PK.onCastSucceeded(spellID)
    local entry = classSpells()[spellID]
    if not entry then return end
    for i = #tracked.casts, 1, -1 do if tracked.casts[i].id == spellID then table.remove(tracked.casts, i) end end
    if entry.kind ~= "dot" then
        tracked.casts[#tracked.casts + 1] = { id = spellID, kind = entry.kind, base = entry.base, ticks = entry.ticks,
                                              endsAt = GetTime() + PK.CAST_WINDOW }
        return
    end
    local perTick = worth({ id = spellID, kind = "dot", base = entry.base, ticks = entry.ticks })
    if not (perTick > 0) then return end
    local period = entry.period
    tracked.dots[#tracked.dots + 1] = { perTick = perTick, period = period, endsAt = GetTime() + period * entry.ticks }
end

-- A cast that stopped, failed or was interrupted: it no longer counts.
function PK.onCastStopped(spellID)
    for i = #tracked.casts, 1, -1 do if tracked.casts[i].id == spellID then table.remove(tracked.casts, i) end end
end

-- The damage still to come as one plain number: casts in the air, DoTs left
-- (tick by tick, until each runs out) and the class's finisher.
function PK.damage()
    local now = GetTime()
    local total = 0
    for _, c in ipairs(tracked.casts) do
        if c.endsAt > now then total = total + worth(c) end
    end
    for _, t in ipairs(tracked.dots) do
        if t.endsAt > now then total = total + t.perTick * math.ceil((t.endsAt - now) / t.period) end
    end
    local f = PK.finisher(PK.classToken())
    if f then
        for _, id in ipairs(f.ids) do
            local n = spellDamage(id)
            if type(n) == "number" then total = total + n; break end
        end
    end
    return total
end

function PK.descriptionFor(token)
    local f = PK.finisher(token)
    if f then
        return "A skull on the target's nameplate when your DoTs, casts in the air or " .. f.name .. " will kill it."
    end
    return "A skull on the target's nameplate when your DoTs or casts in the air will kill it."
end

function PK.description() return PK.descriptionFor(PK.classToken()) end

-- ---------------------------------------------------------------- the marker
local objs = setmetatable({}, { __mode = "k" })   -- plate unit frame -> our pieces

function PK.make(uf)
    if not (uf and CreateFrame) then return nil end
    local okh, holder = pcall(CreateFrame, "Frame", nil, uf)
    local okc, clip = pcall(CreateFrame, "Frame", nil, uf)
    local oks, bar = pcall(CreateFrame, "StatusBar", nil, uf)
    if not (okh and okc and oks) then return nil end
    local o = { holder = holder, clip = clip, bar = bar }
    pcall(bar.SetStatusBarTexture, bar, "Interface\\Buttons\\WHITE8x8")
    o.tex = bar:GetStatusBarTexture()
    if type(o.tex) ~= "table" then return nil end
    pcall(o.tex.SetVertexColor, o.tex, 1, 1, 1, 0)      -- the fill is invisible: only its edge is used
    clip:SetClipsChildren(true)
    o.skull = clip:CreateTexture(nil, "OVERLAY")
    o.skull:SetSize(24, 24)
    if not pcall(o.skull.SetAtlas, o.skull, PK.SKULL_ATLAS) then pcall(o.skull.SetTexture, o.skull, PK.SKULL_TEXTURE) end
    pcall(o.skull.SetPoint, o.skull, "LEFT", clip, "LEFT", 0, 0)
    pcall(bar.SetPoint, bar, "TOPLEFT", uf, "TOPLEFT", 0, 0)
    pcall(bar.SetPoint, bar, "BOTTOMRIGHT", uf, "BOTTOMRIGHT", 0, 0)
    pcall(clip.SetPoint, clip, "TOPLEFT", o.tex, "TOPRIGHT", 0, 0)
    pcall(clip.SetPoint, clip, "BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    bar:Hide(); clip:Hide()
    return o
end

function PK.clear(uf)
    local o = uf and objs[uf]
    if not o then return end
    o.shown = false
    o.unit = nil
    pcall(o.bar.Hide, o.bar)
    pcall(o.clip.Hide, o.clip)
    if o.ev then pcall(o.ev.UnregisterAllEvents, o.ev) end
end

function PK.show(uf, unit)
    if not uf then return end
    if not PK.enabled() then PK.clear(uf); return end
    local total = PK.damage()
    if not (type(total) == "number" and total > 0) then PK.clear(uf); return end
    local o = objs[uf]
    if o == nil then
        o = PK.make(uf) or false
        objs[uf] = o
    end
    if not o then return end
    if not pcall(o.bar.SetMinMaxValues, o.bar, total, total + 1) then PK.clear(uf); return end
    if not pcall(o.bar.SetValue, o.bar, UnitHealth(unit)) then PK.clear(uf); return end
    o.shown, o.unit = true, unit
    if not o.ev then
        local okE, ev = pcall(CreateFrame, "Frame")
        if okE and ev then
            o.ev = ev
            ev:SetScript("OnEvent", function() pcall(PK.show, uf, unit) end)
        end
    end
    if o.ev then
        pcall(o.ev.UnregisterAllEvents, o.ev)
        pcall(o.ev.RegisterUnitEvent, o.ev, "UNIT_HEALTH", unit)
        pcall(o.ev.RegisterUnitEvent, o.ev, "UNIT_MAXHEALTH", unit)
    end
    pcall(o.bar.Show, o.bar)
    pcall(o.clip.Show, o.clip)
    return o
end

-- every plate on screen; one plate failing must not stop the rest
function PK.applyAll()
    if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
    local ok, plates = pcall(C_NamePlate.GetNamePlates)
    if not ok or type(plates) ~= "table" then return end
    for _, plate in ipairs(plates) do
        local uf = plate and plate.UnitFrame
        if type(uf) == "table" then
            local unit = plate.namePlateUnitToken
            if type(unit) ~= "string" then unit = uf.unit end
            pcall(PK.show, uf, unit)
        end
    end
end

-- a plate the game will not show us: nil
local function plateOf(unit)
    if type(unit) ~= "string" or not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok and type(plate) == "table" then return plate end
end

-- Our work is kept out of the event dispatch itself: the game's own
-- nameplate handler runs in the same dispatch, and anything our code calls
-- taints the thread it runs on (CompactUnitFrame.lua:1205, read 2026-12-23).
local queued = false
function PK.later()
    if queued then return end
    queued = true
    local function run() queued = false; PK.applyAll() end
    if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
end

-- DoTs running out and casts landing do not raise a health event, so the plates
-- on screen are read again a few times a second while the target is hurt
local ticker = CreateFrame("Frame")
PK._ticker = ticker   -- for the offline test
local since = 0
ticker:SetScript("OnUpdate", function(_, dt)
    since = since + (dt or 0)
    if since < PK.REREAD then return end
    since = 0
    for uf, o in pairs(objs) do if o.shown then pcall(PK.show, uf, o.unit) end end
    PK.later()
end)

-- the events: the player's casts, the target changing, and the plates
local CASTS = { UNIT_SPELLCAST_START = "onCastStart", UNIT_SPELLCAST_SUCCEEDED = "onCastSucceeded",
                UNIT_SPELLCAST_STOP = "onCastStopped", UNIT_SPELLCAST_FAILED = "onCastStopped",
                UNIT_SPELLCAST_INTERRUPTED = "onCastStopped" }
local f = CreateFrame("Frame")
PK._frame = f   -- for the offline test
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("UNIT_TARGET")
f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
for event in pairs(CASTS) do
    if f.RegisterUnitEvent then pcall(f.RegisterUnitEvent, f, event, "player") else f:RegisterEvent(event) end
end
f:SetScript("OnEvent", function(_, event, a, b, c)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" or event == "UNIT_TARGET" then
        PK.reset()
        PK.later()
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        PK.later()
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        local plate = plateOf(a)
        if plate and type(plate.UnitFrame) == "table" then PK.clear(plate.UnitFrame) end
    else
        local which = CASTS[event]
        if which then PK[which](c) end
    end
end)

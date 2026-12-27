----------------------------------------------------------------------
-- Ubermoc Forever: name-only nameplates (UF.Nameplates)
--
-- Two settings on the Combat page, both On by default (the author's settings, in UF.SEED): an enemy plate and a
-- friendly plate show the unit's name with no health bar. Off gives every piece we hid back the alpha it had BEFORE we hid it.
--
-- Friendly players already have the game's own name-only mode: CVar nameplateShowOnlyNameForFriendlyPlayerUnits
-- (Blizzard_NamePlateConstants.lua:20) and NamePlateUnitFrameMixin:UpdateShowOnlyName
-- (Blizzard_NamePlateUnitFrame.lua:565), which hides the bar, cast bar, auras and classification and clears the click area
-- by itself (the raid icon stays: Blizzard_NamePlateRaidTarget.lua:17). For them our part is only the CVar, no taint.
-- Enemies and friendly NPCs have no such mode, so we put the pieces to alpha 0 with SetAlpha: a plain C call, no game
-- Lua runs and nothing is written on the game's frames. Nothing in Blizzard_NamePlates calls SetAlpha (the only
-- SetAlpha in Blizzard_UnitFrame/Shared/CompactUnitFrame.lua - 1518, 1884, 2001 - hits the compact unit frame itself,
-- which a nameplate never uses), so the game never puts an alpha back for us. The plates are reused frames, so every
-- plate is set both ways on each add.
-- Pieces we hide: HealthBarsContainer (Blizzard_NamePlates.xml:103, no child there ignores its parent alpha),
-- selectionHighlight (299, alpha .25 and ignoreParentAlpha, so it needs its own call), aggroHighlight (307) and the ring
-- behind the player level badge (PlayerLevelDiffFrame.playerLevelDiffIcon, Blizzard_NamePlateLevelFrame.xml:11, a plain
-- texture; its number is anchored to it, not a child, so the number stays). The level (LevelFrame, 273: text only, no
-- border or background in the XML) and the badge number are kept. name (294), CastBarsContainer (173),
-- WidgetContainer (180), RaidTargetFrame (186) and AurasFrame (217) are never touched; ClassificationFrame (196) only while
-- our own rare marker stands in for it (PlateRare.lua).
-- No unit data is read: the health, name and class answers are secret for our code (UnitDocumentation.lua:1526, 2489,
-- 911). The unit calls are UnitCanAttack (763), as Fade.lua's applyPlates, and UnitIsPlayer (PlateLevel.lua draws the level of
-- a friendly player, which the game hides under its own name-only setting).
-- Our state lives in our own weak-keyed table; nothing is written on a game frame.
----------------------------------------------------------------------
local _, UF = ...
local N = {}
UF.Nameplates = N

local CVAR = "nameplateShowOnlyNameForFriendlyPlayerUnits"
-- the pieces we hide, by the name the game gives them on the plate's unit frame
-- (a dotted name is a child of a piece: the ring of the player level badge, so its number stays)
local PIECES = { "HealthBarsContainer", "selectionHighlight", "aggroHighlight", "PlayerLevelDiffFrame.playerLevelDiffIcon" }

local orig = setmetatable({}, { __mode = "k" })   -- piece -> the alpha it had before we hid it (kept the first time only)
N.pending = false                                  -- a CVar change waiting for the fight to end

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.enemy == nil then d.plates.enemy = true end
    if d.plates.friendly == nil then d.plates.friendly = true end
    if d.plates.health == nil then d.plates.health = true end
    if d.plates.percent == nil then d.plates.percent = true end
    return d.plates
end
N.db = db

function N.enabled(kind) return db()[kind] == true end
-- is a piece hidden for this kind of unit? an unknown kind is never wanted
function N.wanted(kind)
    if kind ~= "enemy" and kind ~= "friendly" then return false end
    return db()[kind] == true
end

-- enemy, friendly or nil (unknown). UnitCanAttack is the only unit call allowed here, and its answer can be secret.
function N.kindOf(unit)
    if type(unit) ~= "string" or not UnitCanAttack then return nil end
    local ok, can = pcall(UnitCanAttack, "player", unit)
    if not ok then return nil end
    can = plain(can)
    if can == nil then return nil end
    return can and "enemy" or "friendly"
end

-- the pieces of a unit frame that are there and can be set; a missing piece is skipped
function N.parts(uf)
    local out = {}
    if not uf then return out end
    for _, name in ipairs(PIECES) do
        local p = uf
        for key in string.gmatch(name, "[^%.]+") do
            if type(p) ~= "table" then p = nil; break end
            p = p[key]
        end
        if p and p.SetAlpha then out[#out + 1] = p end
    end
    return out
end

function N.hide(piece)
    if not (piece and piece.SetAlpha) then return end
    if orig[piece] == nil then
        local ok, was = pcall(piece.GetAlpha, piece)
        local v = ok and plain(was) or nil
        if type(v) ~= "number" then v = 1 end   -- a secret or an odd answer: put back 1
        orig[piece] = v
    end
    pcall(piece.SetAlpha, piece, 0)
end

function N.restore(piece)
    if not (piece and piece.SetAlpha) then return end
    local v = orig[piece]
    if v == nil then return end
    pcall(piece.SetAlpha, piece, v)
    orig[piece] = nil
end

-- one plate, both ways: hide what is wanted hidden, else give each piece we hid its own original alpha
function N.style(plate)
    if not plate then return end
    local uf = plate.UnitFrame
    if not uf then return end
    if uf.IsForbidden then
        local ok, forbidden = pcall(uf.IsForbidden, uf)
        if ok and plain(forbidden) then return end
    end
    local unit = plate.namePlateUnitToken
    if type(unit) ~= "string" then unit = uf.unit end
    local kind = N.kindOf(unit)
    local wanted, NH, PL = N.wanted(kind), UF.NameHealth, UF.PlateLevel
    for _, p in ipairs(N.parts(uf)) do if wanted then N.hide(p) else N.restore(p) end end
    if NH then
        local d = db()
        if wanted and (d.health or d.percent) then NH.show(uf, unit, d) else NH.clear(uf) end
    end
    -- what stands beside the name comes after it
    if PL then
        -- a friendly PLAYER under "Friendly: name only": the game hides its level itself in that mode (PlateLevel.lua)
        -- the others have the game's badge at the right: ours stands in for it, so that every level is in the same place
        local isPlayer
        if kind == "friendly" and N.wanted("friendly") and UnitIsPlayer then
            local okP, p = pcall(UnitIsPlayer, unit)
            if okP then isPlayer = plain(p) end      -- a secret answer: nil, left to the game
        end
        local ok, ours = pcall(PL.show, uf, unit, wanted and (kind == "enemy" or isPlayer ~= nil), kind == "enemy" and "enemy" or isPlayer == false and "npc" or nil)
        if kind == "friendly" and isPlayer ~= false and UF.PlateLook then UF.try("PlateLook.look", UF.PlateLook.look, uf, unit) end
        local badge = uf.PlayerLevelDiffFrame
        if badge then if ok and ours then N.hide(badge) else N.restore(badge) end end
    end
    if UF.PlateRare then UF.try("PlateRare.show", UF.PlateRare.show, uf, unit) end
end

function N.applyAll()
    if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
    local ok, plates = pcall(C_NamePlate.GetNamePlates)
    if not ok or type(plates) ~= "table" then return end
    for _, plate in ipairs(plates) do pcall(N.style, plate) end   -- one plate failing must not stop the rest
    if UF.PlateQuest then UF.PlateQuest.applyAll() end            -- its mark stands beside what may have changed
end

-- a plate the game will not show us (includeForbidden defaults to false, NamePlateDocumentation.lua:11): nil, do nothing
local function styleFor(unit)
    if type(unit) ~= "string" or not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if not ok then return end
    pcall(N.style, plate)
end

-- only the one CVar, only out of combat. The value the player had before we first wrote it is kept in the settings
-- and given back when the option goes Off. If it cannot be read, nothing is written.
-- In a dungeon or raid the game closes the plates of friendly players to addons, so our level cannot stand there, and its own is left out under name only
-- (the author's report, 2026-12-27). With "Friendly level in dungeons" (1.4.106) the game's setting is off in there: its own level, with its health bar.
-- Off unless switched on (1.4.107): the author wants the name-only look in there more than the level.
function N.dungeonOn() return db().dungeonLevel == true end
function N.inDungeon()
    if not IsInInstance then return false end
    local ok, _, kind = pcall(IsInInstance)
    kind = ok and plain(kind)
    return kind == "party" or kind == "raid"
end
function N.toggleDungeon()
    db().dungeonLevel = not N.dungeonOn()
    N.syncCVar()
end
function N.syncCVar()
    if InCombatLockdown and InCombatLockdown() then N.pending = true; return end
    local d = db()
    local value
    if N.enabled("friendly") then
        if d.prevOnlyName == nil then
            local ok, was = pcall(GetCVar, CVAR)
            if not ok then return end
            was = plain(was)
            if type(was) ~= "string" then return end
            d.prevOnlyName = was
        end
        value = N.dungeonOn() and N.inDungeon() and "0" or "1"
    elseif d.prevOnlyName == nil then
        return   -- we never wrote it: nothing to give back
    else
        value = d.prevOnlyName
        d.prevOnlyName = nil
    end
    N.pending = false
    pcall(SetCVar, CVAR, value)
end

function N.toggle(kind)
    if kind ~= "enemy" and kind ~= "friendly" then return end
    local d = db()
    d[kind] = not N.enabled(kind)
    N.syncCVar()
    N.applyAll()
end

-- Our work is kept out of the game's event dispatch: its own nameplate handlers run in the same one (a flood of errors at
-- CompactUnitFrame.lua:1205 after login, 2026-12-23). The units are gathered and styled together right after it.
local waiting = {}
function N.later(unit)
    if type(unit) ~= "string" then return end
    local first = next(waiting) == nil
    waiting[unit] = true
    if not first then return end
    local function run()
        local list = waiting
        waiting = {}
        for u in pairs(list) do styleFor(u) end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, run) else run() end
end

local f = CreateFrame("Frame")
N._frame = f   -- for the offline test
f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
f:RegisterEvent("FORBIDDEN_NAME_PLATE_UNIT_ADDED")      -- only counted (Diag.lua, UF.PlateLook)
f:RegisterEvent("UNIT_FACTION")
f:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")   -- PlateRare
f:RegisterEvent("UNIT_NAME_UPDATE")          -- a name the game did not have yet when the plate appeared (it was left as "Unknown")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")   -- NameHealth: a plate that goes away lets go of its unit's health events
f:RegisterEvent("UNIT_LEVEL")                -- PlateLevel, as the four below: a new level of theirs or yours, your target and your focus
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_FOCUS_CHANGED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, event, unit)
    if event == "FORBIDDEN_NAME_PLATE_UNIT_ADDED" then
        if UF.PlateLook then UF.try("PlateLook.closed", UF.PlateLook.closed) end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if N.pending then
            if UF.diag then UF.diag("ours", "nameplate setting written") end
            N.syncCVar()
        end
        return
    end
    if event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        if UF.PlateLevel then UF.try("PlateLevel.marks", UF.PlateLevel.marks) end
        return
    end
    if event == "PLAYER_LEVEL_UP" then
        if C_Timer and C_Timer.After then C_Timer.After(1, N.applyAll) end      -- the game knows the new level a moment later
        return
    end
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        N.syncCVar()
        N.applyAll()
        return
    end
    -- NAME_PLATE_UNIT_ADDED and UNIT_FACTION both hand a unit token
    if event == "NAME_PLATE_UNIT_REMOVED" then
        -- best effort: the game may have taken the plate away already, and then the weak table lets
        -- our objects go with it
        local NH = UF.NameHealth
        if not NH or type(unit) ~= "string" or not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return end
        local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
        if ok and type(plate) == "table" and type(plate.UnitFrame) == "table" then
            NH.clear(plate.UnitFrame)
            if UF.PlateRare then UF.PlateRare.clear(plate.UnitFrame) end
        end
        return
    end
    if (event == "UNIT_NAME_UPDATE" or event == "UNIT_LEVEL" or event == "UNIT_CLASSIFICATION_CHANGED") and not (type(unit) == "string" and unit:find("^nameplate")) then return end      -- party, target ...: not a plate
    N.later(unit)
end)

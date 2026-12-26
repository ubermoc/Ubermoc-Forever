----------------------------------------------------------------------
-- Ubermoc Forever: the level on friendly player nameplates (UF.PlateLevel), 1.3.136.
-- Why it is missing: on Forever the game's own level badge (Blizzard_NamePlates/Camelot/Blizzard_NamePlateLevelFrame.lua,
-- ShouldDisplay) answers "no" for a friendly player while the game's setting nameplateShowOnlyNameForFriendlyPlayerUnits is
-- on (lines 9-11), and the "Friendly: name only" option (Nameplates.lua) switches exactly that setting on. NPCs and enemies
-- keep their level (the same function answers yes for them).
-- Since 1.4.95 an enemy's level stands there too under "Enemies: name only", and since 1.4.96 a friendly NPC's (the author's wish: the same place for all). The game's own badge, at the
-- right end of the hidden health bar, goes to alpha 0 meanwhile (Nameplates.lua), so ours does what it did: the colour for how hard the enemy is, the
-- skull for one far above you, and the frame round the number of your target and your focus.
-- So for those plates we draw the level ourselves: our own font string, to the left of the name, in the game's colour for a
-- unit you cannot attack (UNIT_LEVEL_NON_ATTACKABLE, used by CompactUnitFrame_UpdateLevel, CompactUnitFrame.lua:1726-1728).
-- The level comes from UnitLevel(unit), whose documentation gives no secret return (UnitDocumentation.lua:2474-2490); a secret
-- or odd answer shows nothing. 0 or less is a unit too high to tell ("??"), as the game's own skull stands for.
-- Nothing is written on a game frame; our font string is a child of the plate's unit frame, so the plate's fading carries over.
----------------------------------------------------------------------
local _, UF = ...
local PL = {}
UF.PlateLevel = PL

local objs = setmetatable({}, { __mode = "k" })   -- plate unit frame -> our level text

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.friendlyLevel == nil then d.plates.friendlyLevel = true end
    return d.plates
end

function PL.enemyOn()
    local d = db()
    return d.enemyLevel ~= false
end
function PL.toggleEnemy()
    db().enemyLevel = not PL.enemyOn()
    local N = UF.Nameplates
    if N and N.applyAll then N.applyAll() end
end
function PL.enabled() return db().friendlyLevel == true end
function PL.toggle()
    local d = db()
    d.friendlyLevel = not d.friendlyLevel
    local N = UF.Nameplates
    if N and N.applyAll then N.applyAll() end
end

-- "37", "??" or nil for a unit whose level cannot be read
function PL.levelText(unit)
    if type(unit) ~= "string" or not UnitLevel then return nil end
    local ok, level = pcall(UnitLevel, unit)
    if not ok then return nil end
    level = plain(level)
    if type(level) ~= "number" then return nil end
    if level <= 0 then return "??" end
    return tostring(level)
end

local function color()
    local c = _G.UNIT_LEVEL_NON_ATTACKABLE
    if type(c) == "table" and type(c.r) == "number" then return c.r, c.g, c.b end
    return 0.75, 0.75, 0.75
end

-- an enemy's: the game's own colour for the difference between its level and yours
function PL.enemyColor(uf, unit)
    local ok, r, g, b = pcall(function()
        local c = uf.PlayerLevelDiffFrame:GetDifficultyColor(plain(UnitLevel(unit)) - plain(UnitLevel("player")))
        return c.r, c.g, c.b
    end)
    if ok and type(b) == "number" then return r, g, b end
    return 1, 0.82, 0
end
-- the frame round the number of your target (white) and your focus (orange), as the game's badge has it (NameplateLevelFrameMixin:UpdateSelectionBorder)
local function plateOf(unit)
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    return ok and type(plate) == "table" and plate.UnitFrame or nil
end
function PL.marks()
    local target, focus = plateOf("target"), plateOf("focus")
    for uf, o in pairs(objs) do
        if o and o.border then
            local on = o.badge and (uf == target or uf == focus)
            if on then
                if uf == target then o.border:SetVertexColor(1, 1, 1) else o.border:SetVertexColor(1, 0.49, 0.039) end
            end
            o.border:SetShown(on and true or false)
        end
    end
end

-- The size and the outline. The font as it comes is 9 high, while the game makes the name 16 or so high, by the player's nameplate size
-- (Blizzard_NamePlateUnitFrame.lua:226, NamePlateSetupOptions.healthBarFontHeight): ours is a little higher than the name, with the thick outline.
PL.BIGGER = 1.15
function PL.height()
    local s = _G.NamePlateSetupOptions
    local h = type(s) == "table" and plain(s.healthBarFontHeight)
    if type(h) ~= "number" or h < 6 or h > 60 then h = 16 end
    return math.floor(h * PL.BIGGER + 0.5)
end
function PL.fit(o)
    local h = PL.height()
    if o.height == h then return end
    o.height = h
    local ok, font = pcall(o.fs.GetFont, o.fs)
    local took = false
    if ok and type(font) == "string" then
        local ran, set = pcall(o.fs.SetFont, o.fs, font, h, "THICKOUTLINE")
        took = ran and set ~= false
    end
    if not took then UF.try("PlateLevel.fit", o.fs.SetTextHeight, o.fs, h) end      -- its own outline, only bigger
end

-- our text on one plate, made once (a factory so the offline test can swap it)
function PL.make(uf)
    if not (uf and CreateFrame) then return nil end
    local okF, holder = pcall(CreateFrame, "Frame", nil, uf)
    if not okF or not holder then return nil end
    local o = { holder = holder }
    o.fs = holder:CreateFontString(nil, "OVERLAY", "SystemFont_NamePlate_Outlined")      -- the game's outlined one, as on the names (Blizzard_NamePlateUnitFrame.lua:15-26)
    if uf.name then
        pcall(o.fs.SetPoint, o.fs, "RIGHT", uf.name, "LEFT", -4, 0)
    else
        pcall(o.fs.SetPoint, o.fs, "LEFT", uf, "LEFT", 0, 0)
    end
    pcall(o.fs.SetTextColor, o.fs, color())
    o.fs:Hide()
    o.border = holder:CreateTexture(nil, "BACKGROUND")
    o.border:SetAtlas("ui-hud-nameplates-levelindicator-rectangle-selected")
    o.border:SetPoint("TOPLEFT", o.fs, "TOPLEFT", -3, 3)
    o.border:SetPoint("BOTTOMRIGHT", o.fs, "BOTTOMRIGHT", 3, -3)
    o.border:Hide()
    return o
end

function PL.piece(uf)
    local o = uf and objs[uf]
    return o or nil
end
-- our number on this plate while it shows (PlateRare.lua and PlateQuest.lua put their pictures beside it)
function PL.shown(uf)
    local o = PL.piece(uf)
    return o and o.fs and o.fs.IsShown and o.fs:IsShown() and o.fs or nil
end

function PL.clear(uf)
    local o = uf and objs[uf]
    if not o then return end
    pcall(o.fs.Hide, o.fs)
    o.badge = nil
    if o.border then o.border:Hide() end
end

-- `wanted`: this plate is one whose level the game hides (a friendly player under the game's name-only setting)
-- `kind`: "enemy" or "npc" for a plate that has the game's own badge, which ours stands in for. The answer is true while our number stands there.
function PL.show(uf, unit, wanted, kind)
    if not uf then return end
    local enemy = kind == "enemy"
    wanted = wanted and (enemy and PL.enemyOn() or not enemy and PL.enabled())
    if not wanted then PL.clear(uf); return end
    local text = PL.levelText(unit)
    if not text then PL.clear(uf); return end
    local o = objs[uf]
    if o == nil then
        o = PL.make(uf) or false
        objs[uf] = o
    end
    if not o then return end
    PL.fit(o)
    if UF.NameHealth then UF.NameHealth.beside(o.fs, uf, 4) end
    if kind and text == "??" and CreateAtlasMarkup then      -- far above you: the game's skull, as on its own badge
        local ok, skull = pcall(CreateAtlasMarkup, "ui-hud-nameplates-levelindicator-skull", PL.height(), PL.height())
        if ok and skull then text = skull end
    end
    if enemy then pcall(o.fs.SetTextColor, o.fs, PL.enemyColor(uf, unit)) else pcall(o.fs.SetTextColor, o.fs, color()) end
    pcall(o.fs.SetText, o.fs, text)
    pcall(o.fs.Show, o.fs)
    o.badge = kind and true or nil
    if o.border then PL.marks() end
    return true
end

----------------------------------------------------------------------
-- Ubermoc Forever: the rare marker (UF.PlateRare), 1.4.8. A silver star to the left of a rare enemy's name, a silver dragon for a
-- rare elite: the two pictures the game itself uses for them (Blizzard_NamePlateClassificationFrame.lua:122-125).
-- Why our own: the game's small one sits at the end of the hidden health bar, goes away under a raid marker (line 96) and hangs on a
-- setting (nameplateInfoDisplay, RarityIcon). While ours shows, the game's is at alpha 0 (UF.Nameplates.hide), so there are never two.
-- UnitClassification has no secret return (UnitDocumentation.lua:966); a secret or odd answer still shows nothing.
-- Called from Nameplates.lua (every plate that appears) and PlateQuest.lua (its mark goes to the left of ours). Nothing is written on a game frame.
----------------------------------------------------------------------
local _, UF = ...
local PR = {}
UF.PlateRare = PR

PR.SIZE = 20      -- the size the game gives its own (Blizzard_NamePlates.xml:203)
PR.ART = { rare = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Star", rareelite = "nameplates-icon-elite-silver" }

local objs = setmetatable({}, { __mode = "k" })   -- plate unit frame -> { holder, icon, shown }

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.rare == nil then d.plates.rare = true end
    return d.plates
end
function PR.enabled() return db().rare == true end
function PR.toggle()
    local d = db()
    d.rare = not d.rare
    UF.Nameplates.applyAll()
    if UF.PlateQuest then UF.PlateQuest.applyAll() end      -- its mark moves over
end

-- the picture for a unit, or nil when it is not a rare
function PR.art(unit)
    if type(unit) ~= "string" or not UnitClassification then return nil end
    local ok, kind = pcall(UnitClassification, unit)
    if not ok or (issecretvalue and issecretvalue(kind)) then return nil end
    return PR.ART[kind]
end

-- made once per plate (a factory so the offline test can swap it)
function PR.make(uf)
    local holder = CreateFrame("Frame", nil, uf)
    local icon = holder:CreateTexture(nil, "OVERLAY")
    icon:SetSize(PR.SIZE, PR.SIZE)
    if uf.name then icon:SetPoint("RIGHT", uf.name, "LEFT", -2, 0) else icon:SetPoint("LEFT", uf, "LEFT", 0, 0) end
    icon:Hide()
    return { holder = holder, icon = icon }
end

-- our star on this plate while it shows (PlateQuest.lua puts its mark beside it)
function PR.piece(uf)
    local o = uf and objs[uf]
    return o and o.shown and o.icon or nil
end

function PR.clear(uf)
    local o = uf and objs[uf]
    if not (o and o.shown) then return end
    o.shown = nil
    o.icon:Hide()
    UF.Nameplates.restore(uf.ClassificationFrame)
end

function PR.show(uf, unit)
    if type(uf) ~= "table" then return end
    local art = PR.enabled() and PR.art(unit)
    if not art then PR.clear(uf); return end
    local o = objs[uf]
    if o == nil then
        local ok, made = pcall(PR.make, uf)
        o = ok and made or false
        objs[uf] = o
    end
    if not o then return end
    o.icon:SetAtlas(art)
    local lv = UF.PlateLevel and UF.PlateLevel.shown(uf)      -- to the left of the level, when ours is there
    if lv then
        o.icon:ClearAllPoints()
        o.icon:SetPoint("RIGHT", lv, "LEFT", -4, 0)
    elseif UF.NameHealth then UF.NameHealth.beside(o.icon, uf, 2) end
    o.icon:Show()
    o.shown = true
    UF.Nameplates.hide(uf.ClassificationFrame)
end

----------------------------------------------------------------------
-- Ubermoc Forever: aim mark for ground spells.
-- While the game is waiting for a spot on the ground (a ground spell such as Heroic Leap, Blizzard or Rain of Fire was
-- pressed) a white dot shows where the spell will land. It is only there while that is happening. "Aim distance" moves
-- where the game's centred pointer rests (higher on the screen = further from the character); an addon cannot set an
-- exact number of yards. The game settings changed are saved first and put back. Notes: docs/RESEARCH-GROUND-SPELLS.md.
-- The pointer dot (1.4.10, on by default since 1.4.11) is the same dot, there all the time while you play with the controller. The game's hidden pointer
-- rests at that spot, so what lies under the dot is the game's own "mouseover": the dot takes its colour, macros with [@mouseover] reach it,
-- and with the game's own mouseover casting (enableMouseoverCast) so do the spells on the bars. Notes: docs/RESEARCH-POINTER-DOT.md.
----------------------------------------------------------------------
local ADDON, UF = ...
local A = {}
UF.Aim = A

-- Aim distance steps: where the pointer rests, as a share of the screen height from the bottom.
A.DISTANCES = {
    { name = "Closest", h = 0.40 }, { name = "Close", h = 0.50 }, { name = "Middle", h = 0.60 },
    { name = "Far", h = 0.72 }, { name = "Furthest", h = 0.85 },
}
A.SIZES = { { name = "Small", px = 5 }, { name = "Medium", px = 9 }, { name = "Large", px = 14 } }

local function cfg()
    local d = UF.DB()
    d.aim = d.aim or {}
    local a = d.aim
    if a.on == nil then a.on = true end
    if a.pointer == nil then a.pointer = true end
    if not a.v2 then   -- 1.3.26: new starting values, Middle distance and a Small dot
        a.v2 = true
        a.dist, a.size = 3, 1
    end
    a.dist = a.dist or 3     -- 0 = leave the game's own height alone
    a.size = a.size or 1
    return a
end
A.cfg = cfg

local function getCVar(c) local f = (C_CVar and C_CVar.GetCVar) or GetCVar; return f and f(c) end
local function setCVar(c, v) local f = (C_CVar and C_CVar.SetCVar) or SetCVar; return f(c, v) end

-- Saved first, so every setting can be put back.
local function put(cvar, value)
    local cur = getCVar(cvar)
    if cur == nil then return end
    local d = UF.DB()
    d.aimBackup = d.aimBackup or {}
    if d.aimBackup[cvar] == nil then d.aimBackup[cvar] = cur end
    if cur ~= value then pcall(setCVar, cvar, value) end
end

local function back(cvar)
    local d = UF.DB()
    local b = d.aimBackup
    if not b or b[cvar] == nil then return end
    if UF.try("Aim puts " .. cvar .. " back", setCVar, cvar, b[cvar]) then b[cvar] = nil end
    if next(b) == nil then d.aimBackup = nil end
end

function A.pointerOn() return cfg().pointer and true or false end

-- Spells on the bars go to what is under the dot: never, only while you have no target of your own, or always
A.CASTS = { "Off", "Without a target", "Always" }
local CAST = "enableMouseoverCast"
function A.wantsCast()
    local a = cfg()
    local mode = a.pointer and (a.cast or 2) or 1
    if mode == 2 then return not (UnitExists and UnitExists("target")) end
    return mode == 3
end
function A.applyCast()
    local a = cfg()
    if InCombatLockdown() and C_CVar and C_CVar.GetCVarInfo and select(6, C_CVar.GetCVarInfo(CAST)) then return end   -- a setting the game locks in a fight
    if not a.pointer or a.cast == 1 then back(CAST) else put(CAST, A.wantsCast() and "1" or "0") end
end

-- The aim stays at the centred pointer (the dot's place) instead of a stick-moved cursor; the height is the chosen distance.
function A.apply()
    local a = cfg()
    if a.on then put("GamePadCursorForTargeting", "0") else back("GamePadCursorForTargeting") end
    local step = A.DISTANCES[a.dist]
    if step and (a.on or a.pointer) then put("CursorCenteredYPos", string.format("%.2f", step.h)) else back("CursorCenteredYPos") end
    A.applyCast()
    A.catchAll()
end

----------------------------------------------------------------------
-- Near is enough (1.4.13): an enemy's nameplate takes the pointer in a wider area, round the name and down over the body, so the dot catches it
-- without lying right on it. The area is the game's own (SetHitTestPoints on the nameplate). In a fight the game lets an addon change it only at
-- the moment a nameplate gets its unit, so that is when it is set; the rest follow when the fight ends. Only enemies: a friend's wider area would
-- get in the way of them. Where two areas overlap the game decides, by which nameplate lies on top.
----------------------------------------------------------------------
A.CATCHES = { { name = "Off", px = 0 }, { name = "A little", px = 25 }, { name = "Medium", px = 50 }, { name = "A lot", px = 90 } }
local wide = setmetatable({}, { __mode = "k" })     -- nameplate -> the pixels ours has now
local function catchPx()
    local a = cfg()
    if not a.pointer or not (C_GamePad and C_GamePad.IsEnabled and C_GamePad.IsEnabled()) then return 0 end
    return (A.CATCHES[a.catch or 3] or A.CATCHES[3]).px
end
-- `new`: the nameplate just got this unit; `again`: set it even if it should be there (the game may have set its own meanwhile)
function A.catch(unit, new, again)
    local plate = C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit)
    local uf = plate and plate.UnitFrame
    if not (uf and plate.SetHitTestPoints and plate.CanChangeHitTestPoints and plate:CanChangeHitTestPoints()) then return end
    local ok, enemy = pcall(UnitCanAttack, "player", unit)
    enemy = ok and not (issecretvalue and issecretvalue(enemy)) and enemy
    -- What the nameplate has cannot be asked: GetHitTestPoints is refused to addons ("Can't measure restricted regions", 1.4.13 failed on it). It
    -- need not be: the game sets its own each time a nameplate gets its unit (NamePlateBaseMixin:SetUnit), before we hear of it.
    if new then wide[plate] = nil end
    local px = enemy and catchPx() or 0
    if px == (wide[plate] or 0) and not again then return end
    if px == 0 then
        -- back to the game's own (NamePlateUnitFrameMixin:UpdateHitTestArea): the name and the health bar, and a little round them
        wide[plate] = nil
        local bar = uf.HealthBarsContainer and uf.HealthBarsContainer.healthBar
        if not (uf.name and bar) then return end
        local o = _G.NamePlateSetupOptions
        plate:SetHitTestPoints({
            { point = "TOPLEFT", relativeTo = uf.name, relativePoint = "TOPLEFT", offsetX = -14, offsetY = 0 },
            { point = "BOTTOMRIGHT", relativeTo = bar, relativePoint = "BOTTOMRIGHT", offsetX = 10, offsetY = -(o and o.healthBarHeight or 16) / 2 },
        })
        return
    end
    plate:SetHitTestPoints({
        { point = "TOPLEFT", relativeTo = uf, relativePoint = "TOPLEFT", offsetX = -px, offsetY = px / 2 },
        { point = "BOTTOMRIGHT", relativeTo = uf, relativePoint = "BOTTOMRIGHT", offsetX = px, offsetY = -px * 2 },
    })
    wide[plate] = px
end
function A.catchAll(again)
    if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
    local ok, plates = pcall(C_NamePlate.GetNamePlates)
    for _, p in ipairs(ok and plates or {}) do
        local unit = p.namePlateUnitToken or (p.UnitFrame and p.UnitFrame.unit)
        if unit then UF.try("Dot catches", A.catch, unit, false, again) end
    end
end

----------------------------------------------------------------------
-- The dot
----------------------------------------------------------------------
local mark
local function build()
    if mark then return mark end
    mark = CreateFrame("Frame", "UbermocForeverAimMark", UIParent)
    mark:SetFrameStrata("TOOLTIP")
    mark:SetSize(2, 2)
    mark:EnableMouse(false)
    mark:Hide()
    mark.dot = mark:CreateTexture(nil, "OVERLAY")
    mark.dot:SetColorTexture(1, 1, 1, 1)      -- white
    mark.dot:SetPoint("CENTER")
    -- round: the game's own circle mask
    local ok, m = pcall(mark.CreateMaskTexture, mark)
    if ok and m then
        m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
        m:SetAllPoints(mark.dot)
        mark.dot:AddMaskTexture(m)
    end
    return mark
end

local function centerFraction()
    local v = tonumber(getCVar("CursorCenteredYPos") or "")
    if v and v > 0 and v < 1 then return v end
    return 0.5
end

local function pointerVisible()
    if not IsGamePadCursorControlEnabled then return false end
    local ok, cur = pcall(IsGamePadCursorControlEnabled)
    return ok and cur and true or false
end

-- Is the game waiting for a ground spot right now?
function A.aiming() return (SpellIsTargeting and SpellIsTargeting()) and true or false end

-- What the dot points at: its unit and a colour. Under the dot first; with nothing there and no target of your own, the enemy the game's own
-- soft targeting has picked, which is the one a spell would go to.
A.COLORS = { aim = { 1, 1, 1, 1 }, none = { 1, 1, 1, 0.55 }, enemy = { 1, 0.1, 0.1, 1 }, neutral = { 1, 0.85, 0.1, 1 }, friend = { 0.2, 1, 0.3, 1 }, soft = { 1, 0.5, 0.1, 1 }, dead = { 0.6, 0.6, 0.6, 1 } }
local function ask(f, ...)                       -- the game may keep an answer to itself (a secret value): then it counts as no answer
    local ok, v = pcall(f, ...)
    if not ok or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end
function A.under()
    if ask(UnitExists, "mouseover") then
        if ask(UnitIsDeadOrGhost, "mouseover") then return "dead" end
        if ask(UnitCanAttack, "player", "mouseover") then
            return (ask(UnitReaction, "mouseover", "player") or 1) >= 4 and "neutral" or "enemy"
        end
        return "friend"
    end
    if not ask(UnitExists, "target") and ask(UnitExists, "softenemy") then return "soft" end
    return "none"
end

-- The pointer dot shows while the controller is in use and the game's own cursor is hidden.
function A.pointing()
    if not A.pointerOn() or UF.Nav.Count() > 0 then return false end
    if not (C_GamePad and C_GamePad.IsEnabled and C_GamePad.IsEnabled()) then return false end
    if _G.IsCursorVisible then return not _G.IsCursorVisible() end
    return not pointerVisible()
end

local lastPx, lastFrac, lastH   -- the last anchor looked at (nil until the first show); compared as numbers, no string built per tick
local function update()
    local a = cfg()
    local aiming = a.on and A.aiming() and not pointerVisible()
    local pointing = not aiming and A.pointing()
    if aiming or pointing then
        local m = build()
        local px = (A.SIZES[a.size] or A.SIZES[2]).px
        local h = UIParent:GetHeight() or 768
        local frac = centerFraction()
        if px ~= lastPx or frac ~= lastFrac or h ~= lastH then
            lastPx, lastFrac, lastH = px, frac, h
            m:ClearAllPoints()
            m:SetPoint("CENTER", UIParent, "BOTTOM", 0, h * frac)
            m.dot:SetSize(px, px)
        end
        local c = pointing and A.COLORS[A.under()] or A.COLORS.aim
        if m.color ~= c then m.color = c; m.dot:SetVertexColor(c[1], c[2], c[3], c[4]) end
        if not m:IsShown() then
            m:Show()
            -- the game can leave out what is under its hidden pointer; the dot needs it
            if pointing and C_GamePad.GetAllowHoverEventsWithFreeLook and not C_GamePad.GetAllowHoverEventsWithFreeLook() then
                UF.try("Aim asks for hover events", C_GamePad.SetAllowHoverEventsWithFreeLook, true)
            end
        end
    elseif mark and mark:IsShown() then
        mark:Hide()
    end
end

local acc = 0
local drv = CreateFrame("Frame")
drv:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    if acc < 0.05 then return end
    acc = 0
    update()
end)

-- Settings buttons (the options window calls these).
function A.toggle() local a = cfg(); a.on = not a.on; A.apply() end
function A.togglePointer() local a = cfg(); a.pointer = not a.pointer; A.apply() end
function A.castName() return A.CASTS[cfg().cast or 2] end
function A.nextCast(dir) local a = cfg(); a.cast = UF.stepIndex(a.cast or 2, #A.CASTS, dir); A.applyCast() end
function A.catchName() return (A.CATCHES[cfg().catch or 3] or A.CATCHES[3]).name end
function A.nextCatch(dir) local a = cfg(); a.catch = UF.stepIndex(a.catch or 3, #A.CATCHES, dir); A.catchAll() end
function A.nextDistance(dir)
    local a = cfg()
    a.dist = UF.stepIndex(a.dist, #A.DISTANCES, dir)
    A.apply()
end
function A.nextSize(dir) local a = cfg(); a.size = UF.stepIndex(a.size, #A.SIZES, dir); lastPx, lastFrac, lastH = nil, nil, nil end
function A.distanceName() local s = A.DISTANCES[cfg().dist]; return s and s.name or "Game's own" end
function A.sizeName() return (A.SIZES[cfg().size] or A.SIZES[2]).name end

-- Release to cast was removed (1.3.40). If an earlier version changed the game's press-and-hold settings, they are put back once.
UF.OnLogin(function()
    local d = UF.DB()
    if d.groundBackup then
        for c, v in pairs(d.groundBackup) do pcall(setCVar, c, v) end
        d.groundBackup = nil
    end
    d.ground = nil
    A.apply()
end)

-- your target comes and goes: with "Without a target" the dot stands back while you have one
local watch = CreateFrame("Frame")
watch:RegisterEvent("PLAYER_TARGET_CHANGED")
watch:RegisterEvent("PLAYER_REGEN_ENABLED")
watch:RegisterEvent("NAME_PLATE_UNIT_ADDED")
watch:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then UF.try("Dot catches", A.catch, unit, true); return end
    if A.pointerOn() then A.applyCast() end
    if event == "PLAYER_REGEN_ENABLED" then A.catchAll(true) end
end)
A._watch = watch      -- for the offline test

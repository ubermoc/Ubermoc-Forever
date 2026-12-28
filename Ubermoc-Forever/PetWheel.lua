----------------------------------------------------------------------
-- Ubermoc Forever: the pet's orders on its own frame, and a wheel for them (UF.PetWheel, 1.4.134). In place of the game's pet bar.
--   * Always: a round picture of the stance on the corner of the pet's portrait, and the pet's abilities to the left of it. An ability the pet uses by
--     itself has gold corners, one that is switched off is grey.
--   * While a button is held: the wheel (Wheel.lua). Flick the right stick to an order, or press the button that stands on it. An ability is switched on
--     or off that way (one that cannot be switched is used); Y uses the one pointed at.
-- Every order has its fixed place, so the thumb learns it. A pet with more abilities than there is room for has the rest below the wheel, by button.
-- Switching goes through the game's /petautocasttoggle and not through a right click on its pet buttons: with Shift held those pick the ability up
-- (PetActionBar.lua, PICKUPACTION).
-- Sources: Blizzard_GamepadActionBars (FlyoutRadial.lua, Camelot/PetActionFlyout.lua, PetSpellFlyout.lua), SecureHandlers.lua, SecureTemplates.lua.
----------------------------------------------------------------------
local _, UF = ...
local Wh = UF.Wheel
local plain = Wh.plain
local SLOTS = 10
local PLACE = { PET_ACTION_ATTACK = 1, PET_ACTION_MOVE_TO = 2, PET_MODE_PASSIVE = 3, PET_MODE_DEFENSIVE = 4, PET_MODE_DEFENSIVEASSIST = 4, PET_MODE_ASSIST = 5, PET_MODE_AGGRESSIVE = 5, PET_ACTION_FOLLOW = 8 }
local ROOM = { 7, 6, 5, 4, 3, 2, 8, 1 }               -- the abilities, then what has no place of its own, take the first of these that is empty
local BUTTON = { PET_ACTION_ATTACK = "PAD1", PET_ACTION_FOLLOW = "PAD2", PET_ACTION_MOVE_TO = "PAD3", PET_ACTION_WAIT = "PADDDOWN",
    PET_MODE_ASSIST = "PADDLEFT", PET_MODE_AGGRESSIVE = "PADDLEFT", PET_MODE_DEFENSIVE = "PADDUP", PET_MODE_DEFENSIVEASSIST = "PADDUP", PET_MODE_PASSIVE = "PADDRIGHT" }
local SPELL_BUTTONS = { "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER" }
local WORD = { PET_ACTION_ATTACK = "Attack", PET_ACTION_FOLLOW = "Follow", PET_ACTION_MOVE_TO = "Move to", PET_ACTION_WAIT = "Stay", PET_MODE_ASSIST = "Assist",
    PET_MODE_AGGRESSIVE = "Aggressive", PET_MODE_DEFENSIVE = "Defensive", PET_MODE_DEFENSIVEASSIST = "Defensive", PET_MODE_PASSIVE = "Passive" }
local STANCE = { PET_MODE_ASSIST = true, PET_MODE_AGGRESSIVE = true, PET_MODE_DEFENSIVE = true, PET_MODE_DEFENSIVEASSIST = true, PET_MODE_PASSIVE = true }


local W
-- what the pet can do, as the wheel wants it (Wheel.lua, def.items); nil while the game does not say
local function read()
    local out, spells = {}, {}
    if not (GetPetActionInfo and UnitExists("pet")) then return {} end
    for i = 1, SLOTS do
        local name, icon, isToken, active, auto, on = GetPetActionInfo(i)
        if issecretvalue and issecretvalue(name) then return nil end
        if name then
            local token = plain(isToken) and name or nil
            local e = { id = i, slot = i, token = token, name = token and (WORD[token] or _G[token]) or name, icon = token and _G[icon] or icon, active = plain(active) and true or false,
                can = not token and plain(auto) and true or false, on = plain(on) and true or false }
            e.type, e.type2 = "pet", not token and "pet" or nil
            if e.can then
                e.type, e.macro = "macro", (_G.SLASH_PET_AUTOCASTTOGGLE1 or "/petautocasttoggle") .. " " .. name
                e.auto, e.off = e.on, not e.on
                e.hint = "Turn " .. (e.on and "off" or "on") .. "\n" .. UF.legendGlyph("PAD4", 13) .. " Use"
            else e.hint = token and STANCE[token] and (e.active and "On now" or "Stance") or token and "Order" or "Use it" end
            if token then out[#out + 1] = e else spells[#spells + 1] = e end
        end
    end
    local used, taken, at = {}, W.taken(), 1
    for _, e in ipairs(out) do local p = PLACE[e.token]; if p and not used[p] then e.spot, used[p] = p, true end end
    for _, e in ipairs(spells) do out[#out + 1] = e end
    for _, spell in ipairs({ true, false }) do
        for _, e in ipairs(out) do
            if not e.spot and (e.token == nil) == spell then for _, p in ipairs(ROOM) do if not used[p] then e.spot, used[p] = p, true; break end end end
        end
    end
    for _, e in ipairs(out) do
        local k = e.token and BUTTON[e.token]
        if not e.token then
            while SPELL_BUTTONS[at] and taken[SPELL_BUTTONS[at]] do at = at + 1 end
            k = SPELL_BUTTONS[at]
            at = at + 1
        end
        if k and not taken[k] then taken[k] = true; e.pad = k end
    end
    return out
end
local function hasPet()
    local c = UnitClass and select(2, UnitClass("player"))
    return c == "WARLOCK" or c == "HUNTER"
end

local badge, row, word
W = Wh.new({ name = "UbermocForeverPetWheel", title = "Pet", setting = "petWheel", keySetting = "petWheelKey", first = "SHIFT-PADPADDLE2", usable = hasPet, items = read,
    when = "[overridebar][possessbar][vehicleui] 0; [@pet,exists,nodead] 1; 0",
    events = { "PET_BAR_UPDATE", "PET_BAR_UPDATE_COOLDOWN", "PET_BAR_UPDATE_USABLE", "UNIT_PET" },
    idle = function() return "Flick the right stick" end,
    -- beside the player's and the pet's frames, never over them
    own = function()
        local own = Wh.join(Wh.rect(_G.PlayerFrame), Wh.rect(_G.PetFrame))
        for _, f in ipairs(row or {}) do own = Wh.join(own, Wh.rect(f)) end
        return own and { own[1], own[2] - 14, own[3], own[4] } or nil          -- the stance's name and the pet's auras stand below
    end })
UF.PetWheel = W
W.classHasPet, W.read = hasPet, read

----------------------------------------------------------------------
-- What you see: beside the pet's portrait
----------------------------------------------------------------------
local SMALL = 22
local function buildFrame()
    local pet = _G.PetFrame
    if badge or not pet then return badge ~= nil end
    badge = Wh.round(pet, 18)
    badge:SetFrameLevel((pet:GetFrameLevel() or 1) + 8)
    badge:SetPoint("CENTER", pet, "TOPLEFT", 10, -37)
    badge:EnableMouse(false)
    row = {}
    for i = 1, 4 do
        local r = CreateFrame("Frame", nil, pet)
        r:SetSize(SMALL, SMALL)
        r:EnableMouse(false)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetAllPoints(r)
        local fit = UF.Look.actionFrame(r, r.icon); if fit then fit(SMALL) end
        r.auto = r:CreateTexture(nil, "OVERLAY", nil, 2); r.auto:SetPoint("CENTER")
        Wh.atlas(r.auto, "gamepad-actionbar-squareslot-petautocastcorners", SMALL + 3)
        local ok, cd = pcall(CreateFrame, "Cooldown", nil, r, "CooldownFrameTemplate")
        if ok and cd then cd:SetAllPoints(r); r.cd = cd end
        row[i] = r
    end
    word = pet:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    word:SetPoint("TOPRIGHT", pet, "TOPLEFT", -3, -36)
    word:SetJustifyH("RIGHT")
    return true
end
function W.draw()
    if not buildFrame() then return end
    local now = W.on() and read()
    if now == nil then return end                    -- the game keeps it to itself just now: what stood there stays
    now = now or {}
    local stance, spells = nil, {}
    for _, e in ipairs(now) do
        if e.token and STANCE[e.token] and e.active then stance = e end
        if not e.token then spells[#spells + 1] = e end
    end
    badge:SetShown(stance ~= nil)
    word:SetText(stance and stance.name or "")
    if stance then badge.icon:SetTexture(stance.icon) end
    local n = math.min(#spells, #row)
    for i, r in ipairs(row) do
        local e = i <= n and spells[i]
        r:SetShown(e and true or false)
        if e then
            r:ClearAllPoints()
            r:SetPoint("TOPRIGHT", _G.PetFrame, "TOPLEFT", -3 - (n - i) * (SMALL + 4), -10)
            r.icon:SetTexture(e.icon)
            Wh.grey(r.icon, e.off)
            r.auto:SetShown(e.auto or false)
            if r.cd and GetPetActionCooldown then pcall(function() r.cd:SetCooldown(GetPetActionCooldown(e.slot)) end) end
        end
    end
end


-- the game's own pet bar is hidden while this stands in for it
UF.OnLogin(function() if UF.Fade then UF.Fade.forced.petbar = function() return W.on() end end end)
function W._frame() return badge, row, word end      -- for the offline test

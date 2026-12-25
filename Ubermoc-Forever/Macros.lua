----------------------------------------------------------------------
-- Ubermoc Forever: macros the addon writes for a class (UF.Macros), 1.4.28.
-- Each is an ordinary macro of the character: made once the class knows the spell, kept up to date when it changes, put on a button from the options.
-- Every one starts with #showtooltip, so its button always shows the spell's or the item's tooltip and picture.
--   * Macros can only be written out of combat, so what changes in a fight is written after it.
--   * Only a macro that reads like ours is written to. One you changed or deleted is left alone, and so is another macro with that name.
-- Sources: CreateMacro and EditMacro as Blizzard_MacroUI calls them; character macros are numbered after Constants.MacroConsts.MAX_ACCOUNT_MACROS.
----------------------------------------------------------------------
local _, UF = ...
local M = { all = {} }
UF.Macros = M

local ICON = 134400        -- the question mark: #showtooltip gives the picture

function M.known(id)
    if C_SpellBook and C_SpellBook.IsSpellKnown then return C_SpellBook.IsSpellKnown(id) and true or false end
    return IsPlayerSpell and IsPlayerSpell(id) and true or false
end
function M.spellName(id) return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or nil end
function M.class() return UnitClass and select(2, UnitClass("player")) or nil end

local ready = false          -- the game's list of macros is there a moment after login
local TEXT = { wait = "Not yet", off = "Off", yours = "Changed by you", deleted = "Deleted", full = "No room" }

-- def: key (the saved setting), name (of the macro), class, level (when the first rank is learned). The macro then needs
--   want()      its text now, nil while the spell is not known
--   ours(body)  whether a text is one the addon writes
function M.new(def)
    local H = { state = "wait" }             -- for the options page: wait, low (no rank yet), off, ok, yours, deleted, full
    M.all[#M.all + 1] = H
    function H.mine() return M.class() == def.class end
    function H.enabled() return UF.DB()[def.key] ~= false end

    -- the character's macro of that name: its number and text, or nil
    local function find()
        local base = Constants and Constants.MacroConsts and Constants.MacroConsts.MAX_ACCOUNT_MACROS or 120
        local _, n = GetNumMacros()
        for i = base + 1, base + (n or 0) do
            local name, _, body = GetMacroInfo(i)
            if name == def.name then return i, body end
        end
    end
    local function made(on)
        local d, k = UF.DB(), def.key .. "Made"
        d[k] = d[k] or {}
        local me = UnitGUID("player") or "?"
        if on ~= nil then d[k][me] = on or nil end
        return d[k][me]
    end

    function H.update()
        if not ready or InCombatLockdown() or not H.mine() then return end
        if not H.enabled() then H.state = "off"; return end
        if not (GetNumMacros and GetMacroInfo and CreateMacro and EditMacro) then return end
        if _G.MacroFrame and _G.MacroFrame:IsShown() then return end        -- you may be writing in it
        local want = H.want()
        if not want then H.state = "low"; return end
        local index, body = find()
        if not index then
            if made() then H.state = "deleted"; return end
            local ok, new = pcall(CreateMacro, def.name, ICON, want, true)
            if not (ok and new) then H.state = "full"; return end
            made(true)
            H.state = "ok"
            UF.say(('Your %s macro is ready. To use it: the options, Comfort page, "Put %s on a button".'):format(def.name, def.name))
        elseif not H.ours(body) then
            H.state = "yours"
        else
            made(true)
            H.state = "ok"
            local now = tostring(body):gsub("\r", ""):gsub("%s+$", "")
            if now ~= want then EditMacro(index, nil, nil, want) end
        end
    end
    function H.toggle()
        UF.DB()[def.key] = not H.enabled()
        if H.enabled() then made(false) end          -- switched on again: a deleted one is made anew
        H.update()
    end

    function H.index() local i = find(); return i end
    function H.buttonText() return H.state == "low" and ("From level " .. def.level) or TEXT[H.state] or "Choose button" end
    function H.canPlace() return H.mine() and find() ~= nil end
    -- The options window closes and the next button you press gets the macro, as with a spell from the spellbook.
    function H.place()
        if InCombatLockdown() then UF.say("Not in combat: wait until the fight is over."); return end
        if not find() then return end
        if _G.UbermocForeverOptions then _G.UbermocForeverOptions:Hide() end
        UF.GameNav.beginPlace(nil, { macro = H.index })
    end
    return H
end

local queued = false
local function soon()
    if queued then return end
    queued = true
    C_Timer.After(0.3, function()
        queued = false
        for _, H in ipairs(M.all) do UF.try("Macros.update", H.update) end
    end)
end
M._ready = function() ready = true end           -- for the offline test

local ev = CreateFrame("Frame")
UF.OnLogin(function()
    local any = false
    for _, H in ipairs(M.all) do any = any or H.mine() end
    if not any then return end
    for _, e in ipairs({ "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED", "UPDATE_MACROS" }) do pcall(ev.RegisterEvent, ev, e) end
    C_Timer.After(5, function() ready = true; soon() end)
end)
ev:SetScript("OnEvent", soon)

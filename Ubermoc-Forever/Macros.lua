----------------------------------------------------------------------
-- Ubermoc Forever: macros the addon writes for a class (UF.Macros), 1.4.28.
-- Each is an ordinary macro of the character: made once the class knows the spell, kept up to date when it changes, put on a button from the options.
-- Every one starts with #showtooltip, so its button always shows the spell's or the item's tooltip and picture.
--   * Macros can only be written out of combat, so what changes in a fight is written after it.
--   * Only a macro that reads like ours is written to. One you changed or deleted is left alone, and so is another macro with that name.
--   * One that is gone without you deleting or renaming it is made again and put back on its buttons (1.4.46): the game can come back at a login with an
--     older copy of a character's macros, which empties the buttons too (seen 2026-12-25). A button that holds something else by then is left alone.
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

M.WAIT = 10                -- seconds a macro must be missing before it is made again: the list can arrive late
M.SLOTS = 180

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

    -- what is kept for each character: the buttons it is on, your own text if you changed it, and whether you deleted it
    local function kept()
        local d, k = UF.DB(), def.key .. "Kept"
        d[k] = d[k] or {}
        local me = UnitGUID("player") or "?"
        d[k][me] = d[k][me] or {}
        return d[k][me]
    end
    local function note()
        if not (C_ActionBar and C_ActionBar.GetActionText and GetActionInfo) then return end
        local on = {}
        for s = 1, M.SLOTS do
            if GetActionInfo(s) == "macro" and C_ActionBar.GetActionText(s) == def.name then on[#on + 1] = s end
        end
        kept().slots = on
    end
    -- empty, or left behind by a macro that is no more (the game gives such a button the number 0, ActionBarEditFrame.lua:767)
    local function free(s)
        local kind, id = GetActionInfo(s)
        return not kind or (kind == "macro" and id == 0 and (C_ActionBar.GetActionText(s) or "") == "")
    end
    -- back on its buttons; false when something is on the cursor, so it is tried again later
    local function putBack(index)
        local slots = kept().slots
        if not (slots and #slots > 0 and PickupMacro and GetCursorInfo and C_ActionBar and C_ActionBar.PutActionInSlot and GetActionInfo) then return true end
        if GetCursorInfo() then return false end
        for _, s in ipairs(slots) do
            if free(s) then
                PickupMacro(index)
                if GetCursorInfo() == "macro" then UF.try("Macros.putBack", C_ActionBar.PutActionInSlot, s) end
                ClearCursor()
            end
        end
        return true
    end
    local missing, seen, back           -- since when it is not there; it was there this session; still to go back on its buttons
    -- after you (or another addon) deleted or renamed a macro
    function H.touched()
        if seen and H.mine() and not find() then seen = nil; kept().gone, kept().text = true, nil; H.state = "deleted" end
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
            local k, lost = kept(), made()
            if k.gone then H.state = "deleted"; return end
            if lost then
                H.state = "wait"
                if not missing then missing = GetTime(); C_Timer.After(M.WAIT + 0.5, M.soon) end
                if GetTime() - missing < M.WAIT then return end
            end
            local ok, new = pcall(CreateMacro, def.name, ICON, k.text or want, true)
            if not (ok and new) then H.state = "full"; return end
            made(true)
            H.state = k.text and "yours" or "ok"
            missing, seen = nil, true
            if lost then
                back = not putBack(new)
                UF.say(("Your %s macro was gone from the game: it is back."):format(def.name))
                return
            end
            UF.say(('Your %s macro is ready. To use it: the options, Comfort page, "Put %s on a button".'):format(def.name, def.name))
            return
        end
        local k = kept()
        missing, seen, k.gone = nil, true, nil
        if back then back = not putBack(index) end
        if not back then note() end
        if not H.ours(body) then
            H.state, k.text = "yours", body
        else
            made(true)
            k.text = nil
            H.state = "ok"
            local now = tostring(body):gsub("\r", ""):gsub("%s+$", "")
            if now ~= want then EditMacro(index, nil, nil, want) end
        end
    end
    function H.toggle()
        UF.DB()[def.key] = not H.enabled()
        if H.enabled() then made(false); kept().gone = nil end          -- switched on again: a deleted one is made anew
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
M.soon = soon
M._ready = function() ready = true end           -- for the offline test

local ev = CreateFrame("Frame")
UF.OnLogin(function()
    local any = false
    for _, H in ipairs(M.all) do any = any or H.mine() end
    if not any then return end
    for _, e in ipairs({ "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED", "UPDATE_MACROS" }) do pcall(ev.RegisterEvent, ev, e) end
    -- a macro you delete or rename stays gone
    local function touched() for _, H in ipairs(M.all) do UF.try("Macros.touched", H.touched) end end
    if hooksecurefunc then
        if DeleteMacro then hooksecurefunc("DeleteMacro", touched) end
        if EditMacro then hooksecurefunc("EditMacro", touched) end
    end
    C_Timer.After(5, function() ready = true; soon() end)
end)
ev:SetScript("OnEvent", soon)

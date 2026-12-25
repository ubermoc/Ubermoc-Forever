----------------------------------------------------------------------
-- Ubermoc Forever: the warlock's Healthstone macro (UF.Healthstone), 1.4.27.
-- One button: it uses the best Healthstone you can make when you carry one, and makes one when you do not. It is an ordinary macro of the
-- character, called Healthstone, which the addon writes and keeps up to date: a macro cannot look into the bags by itself, and with "use" and
-- "create" both in it, every use would start the making of the next stone.
--   * With the stone in the bags:  /use item:<the stone>
--   * Without it:                  /use [combat] <the stone>, then /cast Create Healthstone (the highest rank you know). The first line is for a stone made
--     in a fight, when macros cannot be changed.
--   * A lower stone does not count, a higher one from another warlock does.
--   * Macros can only be written out of combat, so what changes in a fight is written after it.
--   * Only a macro that reads like ours is written to. One you changed or deleted is left alone, and so is another macro with that name.
-- Sources: spells and their levels from Forever's spell data (ForeverPlusPlus Lib/Generated/ClassSpells.lua), the stones from its Restores.lua (each
-- rank has three, for the talent that improves them); CreateMacro and EditMacro as Blizzard_MacroUI calls them; character macros are numbered after
-- Constants.MacroConsts.MAX_ACCOUNT_MACROS.
----------------------------------------------------------------------
local _, UF = ...
local H = {}
UF.Healthstone = H

local NAME, ICON = "Healthstone", 134400        -- the question mark: #showtooltip gives the picture
H.RANKS = {                                     -- Create Healthstone, and what it makes; lowest first
    { spell = 6201, items = { 5512, 19004, 19005 } },        -- Minor, level 10
    { spell = 6202, items = { 5511, 19006, 19007 } },        -- Lesser, 22
    { spell = 5699, items = { 5509, 19008, 19009 } },        -- Healthstone, 34
    { spell = 11729, items = { 5510, 19010, 19011 } },       -- Greater, 46
    { spell = 11730, items = { 9421, 19012, 19013 } },       -- Major, 58
}

function H.warlock() return UnitClass and select(2, UnitClass("player")) == "WARLOCK" or false end
function H.enabled() return UF.DB().healthstone ~= false end

-- Pure: the highest rank known, or nil.
function H.rank(known)
    for i = #H.RANKS, 1, -1 do if known(H.RANKS[i].spell) then return i end end
end
-- Pure: the best stone carried of that rank or a higher one, or nil.
function H.carried(rank, count)
    for i = #H.RANKS, rank, -1 do
        for _, id in ipairs(H.RANKS[i].items) do if count(id) > 0 then return id end end
    end
end
-- Pure: the macro's text. have: the stone carried; stone and create: the names of what is made and of the spell.
function H.body(have, stone, create)
    if have then return "#showtooltip\n/use item:" .. have end
    return "#showtooltip " .. create .. "\n/use [combat] " .. stone .. "\n/cast " .. create
end
-- Pure: is this text one of ours?
function H.ours(body)
    body = tostring(body or ""):gsub("\r", ""):gsub("%s+$", "")
    if body:find("^#showtooltip\n/use item:%d+$") then return true end
    local a, b = body:match("^#showtooltip ([^\n]+)\n/use %[combat%] [^\n]+\n/cast ([^\n]+)$")
    return a ~= nil and a == b
end

local function known(id)
    if C_SpellBook and C_SpellBook.IsSpellKnown then return C_SpellBook.IsSpellKnown(id) and true or false end
    return IsPlayerSpell and IsPlayerSpell(id) and true or false
end
local function count(id)
    local n = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id)
    if issecretvalue and issecretvalue(n) then return 0 end
    return type(n) == "number" and n or 0
end

-- The character's macro of that name: its number and text, or nil.
local function find()
    local base = Constants and Constants.MacroConsts and Constants.MacroConsts.MAX_ACCOUNT_MACROS or 120
    local _, n = GetNumMacros()
    for i = base + 1, base + (n or 0) do
        local name, _, body = GetMacroInfo(i)
        if name == NAME then return i, body end
    end
end

local function made(on)
    local d = UF.DB()
    d.healthstoneMade = d.healthstoneMade or {}
    local me = UnitGUID("player") or "?"
    if on ~= nil then d.healthstoneMade[me] = on or nil end
    return d.healthstoneMade[me]
end

local ready = false          -- the game's list of macros is there a moment after login
H.state = "wait"             -- for the options page: wait, low (no rank yet), off, ok, yours, deleted, full
function H.update()
    if not ready or InCombatLockdown() or not H.warlock() then return end
    if not H.enabled() then H.state = "off"; return end
    if not (GetNumMacros and GetMacroInfo and CreateMacro and EditMacro) then return end
    if _G.MacroFrame and _G.MacroFrame:IsShown() then return end        -- you may be writing in it
    local rank = H.rank(known)
    if not rank then H.state = "low"; return end
    local item = H.RANKS[rank].items[1]
    local create = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(H.RANKS[rank].spell)
    if not create then return end
    local want = H.body(H.carried(rank, count), C_Item.GetItemInfo(item) or ("item:" .. item), create)
    local index, body = find()
    if not index then
        if made() then H.state = "deleted"; return end
        local ok, new = pcall(CreateMacro, NAME, ICON, want, true)
        if not (ok and new) then H.state = "full"; return end
        made(true)
        H.state = "ok"
        UF.say('Your Healthstone macro is ready. To use it: the options, Comfort page, "Put it on a button".')
    elseif not H.ours(body) then
        H.state = "yours"
    else
        made(true)
        H.state = "ok"
        if tostring(body):gsub("%s+$", "") ~= want then EditMacro(index, nil, nil, want) end
    end
end

function H.toggle()
    UF.DB().healthstone = not H.enabled()
    if H.enabled() then made(false) end          -- switched on again: a deleted one is made anew
    H.update()
end

function H.index() local i = find(); return i end
local TEXT = { wait = "Not yet", low = "From level 10", off = "Off", yours = "Changed by you", deleted = "Deleted", full = "No room" }
function H.buttonText() return H.warlock() and (TEXT[H.state] or "Choose button") or "Warlocks only" end
function H.canPlace() return H.warlock() and find() ~= nil end
-- The options window closes and the next button you press gets the macro, as with a spell from the spellbook.
function H.place()
    if InCombatLockdown() then UF.say("Not in combat: wait until the fight is over."); return end
    if not find() then return end
    if _G.UbermocForeverOptions then _G.UbermocForeverOptions:Hide() end
    UF.GameNav.beginPlace(nil, { macro = H.index })
end

local queued = false
local function soon()
    if queued then return end
    queued = true
    C_Timer.After(0.3, function() queued = false; UF.try("Healthstone.update", H.update) end)
end
H._ready = function() ready = true end           -- for the offline test

local ev = CreateFrame("Frame")
UF.OnLogin(function()
    if not H.warlock() then return end
    for _, e in ipairs({ "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED", "UPDATE_MACROS" }) do pcall(ev.RegisterEvent, ev, e) end
    C_Timer.After(5, function() ready = true; soon() end)
end)
ev:SetScript("OnEvent", soon)

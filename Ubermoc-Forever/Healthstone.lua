----------------------------------------------------------------------
-- Ubermoc Forever: the warlock's Healthstone macro (UF.Healthstone), 1.4.27.
-- One button: it uses the best Healthstone you can make when you carry one, and makes one when you do not. It is an ordinary macro of the
-- character, called Healthstone, which the addon writes and keeps up to date: a macro cannot look into the bags by itself, and with "use" and
-- "create" both in it, every use would start the making of the next stone.
--   * With the stone in the bags:  /use item:<the stone>
--   * Without it:                  /use [combat] <the stone>, then /cast Create Healthstone (the highest rank you know). The first line is for a stone made
--     in a fight, when macros cannot be changed.
--   * A lower stone does not count, a higher one from another warlock does.
--   * Macros.lua writes it: out of combat only, and never over a macro you changed.
-- Sources: spells and their levels from Forever's spell data (ForeverPlusPlus Lib/Generated/ClassSpells.lua), the stones from its Restores.lua (each
-- rank has three, for the talent that improves them).
----------------------------------------------------------------------
local _, UF = ...
local M = UF.Macros
local H = M.new({ key = "healthstone", name = "Healthstone", class = "WARLOCK", level = 10 })
UF.Healthstone = H

H.RANKS = {                                     -- Create Healthstone, and what it makes; lowest first
    { spell = 6201, items = { 5512, 19004, 19005 } },        -- Minor, level 10
    { spell = 6202, items = { 5511, 19006, 19007 } },        -- Lesser, 22
    { spell = 5699, items = { 5509, 19008, 19009 } },        -- Healthstone, 34
    { spell = 11729, items = { 5510, 19010, 19011 } },       -- Greater, 46
    { spell = 11730, items = { 9421, 19012, 19013 } },       -- Major, 58
}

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

local function count(id)
    local n = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id)
    if issecretvalue and issecretvalue(n) then return 0 end
    return type(n) == "number" and n or 0
end

function H.want()
    local rank = H.rank(M.known)
    if not rank then return nil end
    local item = H.RANKS[rank].items[1]
    local create = M.spellName(H.RANKS[rank].spell)
    return create and H.body(H.carried(rank, count), C_Item.GetItemInfo(item) or ("item:" .. item), create)
end

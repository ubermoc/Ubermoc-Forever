----------------------------------------------------------------------
-- Ubermoc Forever: the warlock's Healthstone macro (UF.Healthstone), 1.4.27.
-- One button: it uses the best Healthstone you can make when you carry one, and makes one when you do not. It is an ordinary macro of the
-- character, called Healthstone, which the addon writes and keeps up to date: a macro cannot look into the bags by itself, and with "use" and
-- "create" both in it, every use would start the making of the next stone.
--   * With a stone of your highest rank (or a higher one from another warlock):  /use item:<the best one you carry>
--   * With only a lower one:  in a fight it uses that, out of a fight it makes your highest; without a Soul Shard it uses the lower one there too
--     (1.4.127: the author wants the highest there is; until then a lower one did not count at all).
--   * Without any:  /use [combat] <the stone>, then /cast Create Healthstone (the highest rank you know). The first line is for a stone made
--     in a fight, when macros cannot be changed.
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
H.SHARD = 6265
-- Pure: the best stone carried and its rank, or nil. Of one rank the one the talent improved comes first: they stand last in the list.
function H.carried(count)
    for i = #H.RANKS, 1, -1 do
        local items = H.RANKS[i].items
        for k = #items, 1, -1 do if count(items[k]) > 0 then return items[k], i end end
    end
end
-- Pure: the macro's text. have: the stone carried; stone and create: the names of what is made and of the spell; better: a higher one can be made.
function H.body(have, stone, create, better)
    if have and better then return "#showtooltip\n/use [combat] item:" .. have .. "\n/cast [nocombat] " .. create end
    if have then return "#showtooltip\n/use item:" .. have end
    return "#showtooltip " .. create .. "\n/use [combat] " .. stone .. "\n/cast " .. create
end
-- Pure: is this text one of ours?
function H.ours(body)
    body = tostring(body or ""):gsub("\r", ""):gsub("%s+$", "")
    if body:find("^#showtooltip\n/use item:%d+$") or body:find("^#showtooltip\n/use %[combat%] item:%d+\n/cast %[nocombat%] [^\n]+$") then return true end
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
    local have, of = H.carried(count)
    return create and H.body(have, C_Item.GetItemInfo(item) or ("item:" .. item), create, have and of < rank and count(H.SHARD) > 0)
end

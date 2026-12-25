----------------------------------------------------------------------
-- Ubermoc Forever: the warlock's Fear macro (UF.Fear), 1.4.28.
-- Fear on the enemy under the mouse or the pointer dot, else on your target. Your target stays what it is. Without a rank in the text the game casts
-- the highest one. Spell ids and levels: Forever's spell data (ForeverPlusPlus Lib/Generated/ClassSpells.lua). Written and kept by Macros.lua.
----------------------------------------------------------------------
local _, UF = ...
local M = UF.Macros
local H = M.new({ key = "fearMacro", name = "Fear", class = "WARLOCK", level = 8 })
UF.Fear = H

local RANKS = { 6215, 6213, 5782 }      -- levels 56, 32 and 8

function H.body(fear) return "#showtooltip " .. fear .. "\n/cast [@mouseover,harm,nodead][] " .. fear end
function H.ours(body)
    body = tostring(body or ""):gsub("\r", ""):gsub("%s+$", "")
    local a, b = body:match("^#showtooltip ([^\n]+)\n/cast %[@mouseover,harm,nodead%]%[%] ([^\n]+)$")
    return a ~= nil and a == b
end
function H.want()
    for _, id in ipairs(RANKS) do
        if M.known(id) then local n = M.spellName(id); return n and H.body(n) end
    end
end

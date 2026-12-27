----------------------------------------------------------------------
-- Ubermoc Forever: the warlock's Fear macro (UF.Fear), 1.4.28, Drain Life (UF.DrainLife) and the demons' macros further down (UF.Demons).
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

----------------------------------------------------------------------
-- Drain Life (UF.DrainLife), 1.4.103: pressed again while it drains, nothing happens, so the drain runs to its end. Another spell you channel does not hold it back.
-- Since 1.4.105 it sends the pet too; the macro as 1.4.103 wrote it still counts as ours, so it is brought up to date.
----------------------------------------------------------------------
local L = M.new({ key = "drainMacro", name = "Drain Life", class = "WARLOCK", level = 14 })
UF.DrainLife = L
local DRAINS = { 11700, 11699, 7651, 709, 699, 689 }      -- levels 54 down to 14
function L.body(drain) return "#showtooltip " .. drain .. "\n/petattack\n/cast [nochanneling:" .. drain .. "] " .. drain end
function L.ours(body)
    body = tostring(body or ""):gsub("\r", ""):gsub("%s+$", "")
    local a, b, c = body:gsub("\n/petattack\n", "\n", 1):match("^#showtooltip ([^\n]+)\n/cast %[nochanneling:([^%]\n]+)%] ([^\n]+)$")
    return a ~= nil and a == b and b == c
end
function L.want()
    for _, id in ipairs(DRAINS) do
        if M.known(id) then local n = M.spellName(id); return n and L.body(n) end
    end
end

----------------------------------------------------------------------
-- The Voidwalker and Succubus macros (UF.Demons), 1.4.69: summon the demon; while it is out, Sacrifice or Seduction (on your target).
-- [pet:X] asks for the demon's kind in the game's own language: the English word until that demon has been out once (UnitCreatureFamily).
-- Seduction counts for the Incubus too. Forever's summons: 697, 712 and 713 (ForeverPlusPlus Data/Buffs.lua). The demon must know the ability:
-- while it does not, pressing the macro with the demon out does nothing.
----------------------------------------------------------------------
local D = {}
UF.Demons = D
local KIND = { [1860] = "Voidwalker", [1863] = "Succubus" }         -- creature ids
local function kinds() local d = UF.DB(); d.demonKinds = d.demonKinds or {}; return d.demonKinds end
local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end
function D.learn()
    local guid = UnitGUID and plain(UnitGUID("pet"))
    local id = type(guid) == "string" and tonumber(guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
    local kind = id and KIND[id] and UnitCreatureFamily and plain(UnitCreatureFamily("pet"))
    if type(kind) == "string" and kind ~= "" then kinds()[id] = kind end
end
-- the two spells by their name in the game's language; the English word only while the game does not give one
local function demon(def, creature, summon, act, english, extra)
    local X = M.new(def)
    function X.body(kind, does, call) return "#showtooltip\n/cast [pet:" .. kind .. "]" .. (extra or "") .. " " .. does .. "; " .. call end
    function X.ours(body)
        body = tostring(body or ""):gsub("\r", ""):gsub("%s+$", "")
        return body:match("^#showtooltip\n/cast %[pet:[^%]\n]+%]" .. (extra or ""):gsub("[%[%]]", "%%%0") .. " [^;\n%[]+; [^;\n%[]+$") ~= nil
    end
    function X.want()
        D.learn()
        local call = M.known(summon) and M.spellName(summon)
        return call and X.body(kinds()[creature] or KIND[creature], M.spellName(act) or english, call) or nil
    end
    return X
end
D.void = demon({ key = "voidMacro", name = "Voidwalker", class = "WARLOCK", level = 10 }, 1860, 697, 7812, "Sacrifice")
D.succubus = demon({ key = "succubusMacro", name = "Succubus", class = "WARLOCK", level = 20 }, 1863, 712, 6358, "Seduction", "[pet:Incubus]")

----------------------------------------------------------------------
-- Ubermoc Forever: what a piece of gear is worth to you (UF.GearScore), 1.4.34. For the upgrade window (GearUp.lua).
-- An item's worth is its stats times your weights, added up. The weights start with ours for your class and what you do (damage, tank, healing)
-- and are yours to change on the Bags and gear page; what you change is kept per class and role.
--   * A weight is for one point as the item carries it. Hit, crit and the like are ratings in Forever (about 10 to 14 points are 1%), though the
--     tooltip writes percent: so a point of them is worth about as much as a point of a main stat.
--   * Our weights are for leveling, on a scale where the main stat (or spell power, or healing) is 1. They are our own estimates.
-- Sources: C_Item.GetItemStats (ItemDocumentation.lua); its keys and that they carry the "Equip:" effects from Forever++ (MIT) Lib/ItemStats.lua
-- and docs/forever-api.md, which looked at them in the game.
----------------------------------------------------------------------
local _, UF = ...
local S = {}
UF.GearScore = S

-- What can be weighed, in the order of the page: key, name, what it says there.
S.STATS = {
    { key = "STR", name = "Strength" }, { key = "AGI", name = "Agility" }, { key = "STA", name = "Stamina" }, { key = "INT", name = "Intellect" },
    { key = "SPI", name = "Spirit" }, { key = "AP", name = "Attack power" },
    { key = "SP", name = "Spell damage", more = "Damage of one school counts for as much as your class uses that school." },
    { key = "HEAL", name = "Healing" }, { key = "HIT", name = "Hit", more = "About 10 points are 1%." },
    { key = "CRIT", name = "Critical strike", more = "About 14 points are 1%." }, { key = "HASTE", name = "Haste", more = "About 10 points are 1%." },
    { key = "MP5", name = "Mana every 5 seconds" }, { key = "HP5", name = "Health every 5 seconds" }, { key = "DPS", name = "Weapon damage per second", more = "In the off hand it counts half." },
    { key = "RDPS", name = "Bow, gun and wand damage", more = "Damage per second of what is in the ranged slot." },
    { key = "ARMOR", name = "Armor", more = "Items have a lot of it, so its weight is small." }, { key = "DEF", name = "Defense", more = "Also dodge, parry and block." },
}
-- a weight always goes up and down by this much, from 0 to the most (the author's choice, 1.4.47)
S.STEP, S.MOST = 0.1, 10

local KEYS = {
    ITEM_MOD_STRENGTH_SHORT = "STR", ITEM_MOD_AGILITY_SHORT = "AGI", ITEM_MOD_STAMINA_SHORT = "STA", ITEM_MOD_INTELLECT_SHORT = "INT", ITEM_MOD_SPIRIT_SHORT = "SPI",
    ITEM_MOD_HEALTH_SHORT = { "STA", 0.1 }, ITEM_MOD_MANA_SHORT = { "INT", 1 / 15 },
    ITEM_MOD_ATTACK_POWER_SHORT = "AP", ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "RAP",
    ITEM_MOD_SPELL_POWER_SHORT = "POWER", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "SP", ITEM_MOD_SPELL_HEALING_DONE_SHORT = "HEAL",
    ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT = "ARCANE", ITEM_MOD_FIRE_DAMAGE_DONE_SHORT = "FIRE", ITEM_MOD_FROST_DAMAGE_DONE_SHORT = "FROST",
    ITEM_MOD_HOLY_DAMAGE_DONE_SHORT = "HOLY", ITEM_MOD_NATURE_DAMAGE_DONE_SHORT = "NATURE", ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT = "SHADOW",
    ITEM_MOD_HIT_RATING_SHORT = "HIT", ITEM_MOD_HIT_MELEE_RATING_SHORT = "HIT", ITEM_MOD_HIT_RANGED_RATING_SHORT = "HIT", ITEM_MOD_HIT_SPELL_RATING_SHORT = "HIT",
    ITEM_MOD_EXPERTISE_RATING_SHORT = "HIT",
    ITEM_MOD_CRIT_RATING_SHORT = "CRIT", ITEM_MOD_CRIT_MELEE_RATING_SHORT = "CRIT", ITEM_MOD_CRIT_RANGED_RATING_SHORT = "CRIT", ITEM_MOD_CRIT_SPELL_RATING_SHORT = "CRIT",
    ITEM_MOD_HASTE_RATING_SHORT = "HASTE", ITEM_MOD_HASTE_MELEE_RATING_SHORT = "HASTE", ITEM_MOD_HASTE_RANGED_RATING_SHORT = "HASTE", ITEM_MOD_HASTE_SPELL_RATING_SHORT = "HASTE",
    ITEM_MOD_MANA_REGENERATION_SHORT = "MP5", ITEM_MOD_POWER_REGEN0_SHORT = "MP5",
    ITEM_MOD_HEALTH_REGEN_SHORT = "HP5", ITEM_MOD_HEALTH_REGENERATION_SHORT = "HP5",
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "DEF", ITEM_MOD_DODGE_RATING_SHORT = "DEF", ITEM_MOD_PARRY_RATING_SHORT = "DEF", ITEM_MOD_BLOCK_RATING_SHORT = "DEF",
    ITEM_MOD_EXTRA_ARMOR_SHORT = "ARMOR", RESISTANCE0_NAME = "ARMOR", ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "DPS",
}
local NAMES = { POWER = "Spell power", RAP = "Ranged attack power", ARCANE = "Arcane damage", FIRE = "Fire damage", FROST = "Frost damage", HOLY = "Holy damage",
    NATURE = "Nature damage", SHADOW = "Shadow damage" }
for _, s in ipairs(S.STATS) do NAMES[s.key] = s.name end
NAMES.DPS, NAMES.RDPS, NAMES.MP5, NAMES.HP5 = "Damage per second", "Damage per second", "Mana per 5 sec", "Health per 5 sec"

-- how much of a class's spell damage is of a school
local SCHOOLS = {
    MAGE = { FROST = 0.5, FIRE = 0.4, ARCANE = 0.2 }, WARLOCK = { SHADOW = 0.8, FIRE = 0.3 }, PRIEST = { SHADOW = 0.8, HOLY = 0.3 },
    PALADIN = { HOLY = 0.6 }, SHAMAN = { NATURE = 0.8, FIRE = 0.3, FROST = 0.2 }, DRUID = { NATURE = 0.4, ARCANE = 0.6 },
}

-- class -> its roles, the usual one for leveling first
local MELEE = { STR = 1, AGI = 0.6, STA = 0.4, SPI = 0.1, AP = 0.5, HIT = 1, CRIT = 0.9, HASTE = 0.7, HP5 = 0.4, DPS = 5, RDPS = 0.2, ARMOR = 0.02, DEF = 0.1 }
local CASTER = { SP = 1, INT = 0.5, SPI = 0.3, STA = 0.3, HIT = 0.8, CRIT = 0.6, HASTE = 0.5, MP5 = 0.5, HP5 = 0.2, HEAL = 0.1, RDPS = 1.5, DPS = 0.1, ARMOR = 0.02 }
local HEALER = { HEAL = 1, INT = 0.6, SPI = 0.6, STA = 0.2, SP = 0.1, MP5 = 2, HP5 = 0.1, CRIT = 0.4, HASTE = 0.4, RDPS = 0.5, DPS = 0.1, ARMOR = 0.02 }
local TANK = { STA = 1, STR = 0.6, AGI = 0.6, AP = 0.2, HIT = 0.5, CRIT = 0.3, HASTE = 0.3, HP5 = 0.5, DPS = 3, RDPS = 0.1, ARMOR = 0.05, DEF = 1 }
local function like(base, change)
    local t = {}
    for k, v in pairs(base) do t[k] = v end
    for k, v in pairs(change) do t[k] = v end
    return t
end
S.ROLES = {
    WARRIOR = { { "Damage", MELEE }, { "Tank", TANK } },
    PALADIN = { { "Damage", like(MELEE, { AGI = 0.4, INT = 0.2, SP = 0.3, MP5 = 0.3 }) }, { "Tank", like(TANK, { STR = 0.4, INT = 0.2, SP = 0.5, MP5 = 0.3 }) },
        { "Healing", like(HEALER, { INT = 0.8, SPI = 0.1, CRIT = 0.6 }) } },
    HUNTER = { { "Damage", like(MELEE, { AGI = 1, STR = 0.1, INT = 0.2, DPS = 0.3, RDPS = 5, MP5 = 0.3 }) } },
    ROGUE = { { "Damage", like(MELEE, { AGI = 1, STR = 0.5 }) } },
    PRIEST = { { "Damage", like(CASTER, { SPI = 0.6 }) }, { "Healing", like(HEALER, { SPI = 0.8 }) } },
    SHAMAN = { { "Melee", like(MELEE, { INT = 0.3, SP = 0.3, MP5 = 0.3, RDPS = 0 }) }, { "Spells", like(CASTER, { SPI = 0.2, MP5 = 0.8, RDPS = 0 }) },
        { "Healing", like(HEALER, { SPI = 0.2, RDPS = 0 }) } },
    MAGE = { { "Damage", CASTER } },
    WARLOCK = { { "Damage", like(CASTER, { STA = 0.6, INT = 0.4, CRIT = 0.5, MP5 = 0.3, HP5 = 0.5, HEAL = 0 }) } },
    DRUID = { { "Cat", like(MELEE, { AGI = 1, INT = 0.1, SPI = 0.2, DPS = 0.2, RDPS = 0 }) }, { "Bear", like(TANK, { AGI = 0.7, DPS = 0.1, RDPS = 0, ARMOR = 0.1, DEF = 0.8 }) },
        { "Spells", like(CASTER, { SPI = 0.4, MP5 = 0.8, RDPS = 0 }) }, { "Healing", like(HEALER, { RDPS = 0 }) } },
}

---------------------------------------------------------------- your weights
function S.class() return UnitClass and select(2, UnitClass("player")) or "MAGE" end
local function roles() return S.ROLES[S.class()] or S.ROLES.MAGE end
function S.roleCount() return #roles() end
local function chosen()
    local d, g = UF.DB(), UF.guid() or "?"
    d.gearRole = d.gearRole or {}
    return d.gearRole, g
end
function S.role()
    local list, g = chosen()
    for i, r in ipairs(roles()) do if r[1] == list[g] then return i, r[1], r[2] end end
    local r = roles()[1]
    return 1, r[1], r[2]
end
function S.roleName() return (select(2, S.role())) end
function S.nextRole(dir)
    local list, g = chosen()
    list[g] = roles()[UF.stepIndex((S.role()), #roles(), dir)][1]
end
local function changes(make)
    local d = UF.DB()
    local key = S.class() .. ":" .. S.roleName()
    if make then d.gearWeights = d.gearWeights or {}; d.gearWeights[key] = d.gearWeights[key] or {} end
    return d.gearWeights and d.gearWeights[key] or {}, key
end
function S.default(stat) return select(3, S.role())[stat] or 0 end
function S.weight(stat)
    local v = changes()[stat]
    if v == nil then v = S.default(stat) end
    return v
end
function S.weightText(stat)
    local v, own = S.weight(stat), S.default(stat)
    return tostring(v) .. (v ~= own and (" (was " .. own .. ")") or "")
end
function S.nextWeight(stat, dir)
    local v = math.max(0, math.min(S.MOST, S.weight(stat) + (dir or 1) * S.STEP))
    v = math.floor(v * 100 + 0.5) / 100
    changes(true)[stat] = v ~= S.default(stat) and v or nil
end
function S.changed() return next((changes())) ~= nil end
function S.reset()
    local _, key = changes()
    if UF.DB().gearWeights then UF.DB().gearWeights[key] = nil end
end

---------------------------------------------------------------- an item
local function plain(v) return not (issecretvalue and issecretvalue(v)) end
-- The stats of a link in our keys, or nil while the game does not know the item yet.
function S.stats(link)
    if not (link and C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(link)) then return nil end
    local out = {}
    for k, v in pairs(C_Item.GetItemStats(link) or {}) do
        local to, by = plain(k) and KEYS[k], 1
        if type(to) == "table" then to, by = to[1], to[2] end
        if to and plain(v) and type(v) == "number" then out[to] = (out[to] or 0) + v * by end
    end
    return out
end
-- What they are worth in an inventory slot.
function S.worth(stats, slot)
    if not stats then return 0 end
    local class, sum, w = S.class(), 0, S.weight
    local schools = SCHOOLS[class] or {}
    for k, v in pairs(stats) do
        if k == "DPS" then sum = sum + v * (slot == 18 and w("RDPS") or w("DPS") * (slot == 17 and 0.5 or 1))
        elseif k == "POWER" then sum = sum + v * (w("SP") + w("HEAL"))
        elseif k == "RAP" then sum = sum + (class == "HUNTER" and v * w("AP") or 0)
        elseif schools[k] then sum = sum + v * w("SP") * schools[k]
        else sum = sum + v * w(k) end
    end
    return sum
end
-- What changes from the old stats to the new: gains first, "+3 Stamina", at most `most` of them.
local ORDER = { "DPS", "ARMOR", "STR", "AGI", "STA", "INT", "SPI", "AP", "RAP", "POWER", "SP", "ARCANE", "FIRE", "FROST", "HOLY", "NATURE", "SHADOW", "HEAL", "HIT", "CRIT", "HASTE", "MP5", "HP5", "DEF" }
function S.difference(new, old, most)
    local up, down = {}, {}
    for _, k in ipairs(ORDER) do
        local d = (new and new[k] or 0) - (old and old[k] or 0)
        d = math.floor(d * 10 + 0.5) / 10
        if d > 0 then up[#up + 1] = "|cff40ff40+" .. ("%g"):format(d) .. " " .. NAMES[k] .. "|r" elseif d < 0 then down[#down + 1] = "|cffff6060" .. ("%g"):format(d) .. " " .. NAMES[k] .. "|r" end
    end
    for _, t in ipairs(down) do up[#up + 1] = t end
    while #up > (most or 8) do up[#up] = nil end
    return table.concat(up, ", ")
end

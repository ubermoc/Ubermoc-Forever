----------------------------------------------------------------------
-- Ubermoc Forever: the kill-marker setting and its class data (UF.PlateKill).
-- Step 1 of docs/KILL-MARKER.md: the Nameplates option and its description.
-- The marker itself is built in the later steps; this file creates no game frames.
--
-- Finisher names and spell IDs are from docs/KILL-MARKER.md:28-39. The same
-- names and IDs are present in ForeverPlusPlus' generated ClassSpells.lua and
-- DamageEstimates.lua (MIT-licensed research data).
-- UnitClass is documented at Blizzard_APIDocumentationGenerated/UnitDocumentation.lua:911-927:
-- its answers can be secret when unit identity is restricted. Both strings used here
-- pass through plain() before they are compared or used as a table key.
----------------------------------------------------------------------
local _, UF = ...
local PK = {}
UF.PlateKill = PK

-- Class tokens are the keys used by ForeverPlusPlus' ClassSpells.lua. Empty
-- entries are classes whose finishers were not found in this game's spell list.
PK.CLASSES = {
    WARRIOR = { finisher = "Execute", ids = { 5308, 20658, 20660, 20661, 20662 } },
    PALADIN = { finisher = "Hammer of Wrath", ids = { 24275, 24274, 24239 } },
    PRIEST = { finisher = "Shadow Word: Death", ids = { 1309595, 1309633, 1309635, 1309636 } },
    WARLOCK = { finisher = "Shadowburn", ids = { 17877, 18867, 18868, 18869, 18870, 18871 } },
    ROGUE = { finisher = "Eviscerate", ids = { 2098, 6760, 6761, 6762, 8623, 8624, 11299, 11300, 31016 } },
    DRUID = { finisher = "Ferocious Bite", ids = { 1328618, 22568, 22827, 22828, 22829, 31018 } },
    HUNTER = {},
    MAGE = {},
    SHAMAN = {},
}

-- UnitClass' className is localized; the filename token is preferred. This
-- fallback uses the class names in docs/KILL-MARKER.md when only that string is readable.
local CLASS_BY_NAME = {
    Warrior = "WARRIOR", Paladin = "PALADIN", Hunter = "HUNTER", Rogue = "ROGUE",
    Priest = "PRIEST", Warlock = "WARLOCK", Druid = "DRUID", Mage = "MAGE", Shaman = "SHAMAN",
}

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function db()
    local d = UF.DB()
    d.plates = d.plates or {}
    if d.plates.kill == nil then d.plates.kill = true end
    return d.plates
end
PK.db = db

function PK.enabled() return db().kill == true end

function PK.toggle()
    local d = db()
    d.kill = not PK.enabled()
end

-- The player's class, or nil when the game cannot give a plain, recognized answer.
function PK.classToken()
    if not UnitClass then return nil end
    local ok, className, classFilename = pcall(UnitClass, "player")
    if not ok then return nil end
    className = plain(className)
    classFilename = plain(classFilename)
    if type(classFilename) == "string" then return classFilename end
    if type(className) == "string" then return CLASS_BY_NAME[className] end
    return nil
end

-- A finisher record for a plain class token; nil for classes without one and
-- for secret or unknown tokens. The IDs stay here for the marker steps.
function PK.finisher(token)
    token = plain(token)
    if type(token) ~= "string" then return nil end
    local class = PK.CLASSES[token]
    if type(class) == "table" and type(class.finisher) == "string" then return class end
    return nil
end

function PK.descriptionFor(token)
    local class = PK.finisher(token)
    if class then
        return "Shows a skull on the target's nameplate when your DoTs, casts or " .. class.finisher .. " will kill it."
    end
    return "Shows a skull on the target's nameplate when your DoTs or casts will kill it."
end

function PK.description()
    return PK.descriptionFor(PK.classToken())
end

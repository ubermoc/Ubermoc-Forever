----------------------------------------------------------------------
-- Ubermoc Forever: what your professions can do with an item, for the Y menu (UF.Professions), 1.4.32.
--   * Disenchant, Prospect and Mill, Pick Lock and the blacksmith's skeleton keys act on the item itself.
--   * A profession with recipes that use the item gets an entry that opens its window. The game only lists the recipes of the window that
--     is open, so what each one uses is noted per character whenever a profession window opens (DB.professionItems).
-- Every entry is a secure button with target-bag and target-slot (SecureTemplates.lua, OnActionButtonClick): the game uses the bag slot only
-- while the spell is waiting for an item. A "/use" line after "/cast" would equip the item when the cast is refused.
-- Sources: Blizzard_Professions/Camelot/Blizzard_ProfessionsFrame.lua (GetProfessions, the spell of each profession),
-- TradeSkillUIDocumentation.lua (recipes and what they take), Forever++ (MIT) Lib/Disenchant.lua and Data/Professions.lua (tooltip lines, keys).
----------------------------------------------------------------------
local _, UF = ...
local P = {}
UF.Professions = P

P.DISENCHANT, P.PROSPECT, P.MILL, P.PICK_LOCK = 13262, 31252, 51005, 1804
P.KEYS = { { id = 15869, skill = 100 }, { id = 15870, skill = 150 }, { id = 15871, skill = 200 }, { id = 15872, skill = 275 } }   -- the weakest first
local WEAPON, ARMOR, RECIPE = 2, 4, 9
-- Things that are no gear and are there to be disenchanted: the Crude Wax Effigy (uncommon trade goods) for the quest An Enchanting Lesson (91753).
P.TO_DISENCHANT = { [247883] = true }
local ENCHANTING = 333      -- the skill line; whoever has it can disenchant
local SLICE = 40            -- recipes read per frame

function P.enabled() return UF.DB().itemProfessions ~= false end
function P.toggle() UF.DB().itemProfessions = not P.enabled() end

local function enchanter()
    if not (_G.GetProfessions and _G.GetProfessionInfo) then return false end
    local a, b = _G.GetProfessions()
    for _, i in ipairs({ a or 0, b or 0 }) do
        if i ~= 0 and select(7, _G.GetProfessionInfo(i)) == ENCHANTING then return true end
    end
    return false
end
function P.known(id)
    if id == P.DISENCHANT and enchanter() then return true end
    if C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(id) then return true end
    if IsPlayerSpell and IsPlayerSpell(id) then return true end
    return _G.IsSpellKnown and _G.IsSpellKnown(id) and true or false
end

-- The game's text with %s and %d in it, as a pattern.
local function pattern(text)
    return (text:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", ".-"):gsub("%%d", "(%%d+)"))
end

-- Whether the item can be disenchanted, and the skill it needs when yours is too low. The item's own tooltip decides where it says something;
-- otherwise green to epic weapons and armor. Things that are neither (quest items too) count when their tooltip speaks of disenchanting. For those
-- "Cannot be disenchanted" does not count: databases have that mark on the wax effigy, whose own text says that Disenchanting works on it (1.4.37).
function P.canDisenchant(classID, quality, lines, word, itemID)
    local gear = (classID == WEAPON or classID == ARMOR) and quality ~= nil and quality >= 2 and quality <= 4
    local never = _G.ITEM_DISENCHANT_NOT_DISENCHANTABLE
    local skill = _G.ITEM_DISENCHANT_MIN_SKILL and pattern(_G.ITEM_DISENCHANT_MIN_SKILL)
    local named, need = itemID ~= nil and P.TO_DISENCHANT[itemID] == true, nil
    word = (word or "Disenchant"):lower()
    for i, l in ipairs(lines or {}) do
        local t = l.leftText
        if i > 1 and type(t) == "string" then
            if never and t == never then
                if gear then return false end
            elseif t:lower():find(word, 1, true) then
                named = true
            end
            local n = skill and t:match(skill)
            local c = l.leftColor
            if n and c and c.r and c.r > 0.9 and c.g < 0.3 and c.b < 0.3 then need = tonumber(n) end
        end
    end
    if gear then return true, need end
    return named and classID ~= WEAPON and classID ~= ARMOR and classID ~= RECIPE, need
end

-- The skeleton key in your bags for a lock: the weakest that opens it. What a lock needs is not always on the tooltip; then any key is offered.
function P.keyFor(need)
    local count = C_Item and C_Item.GetItemCount
    if not count then return nil end
    for _, k in ipairs(P.KEYS) do
        if k.skill >= (need or 0) and (count(k.id) or 0) > 0 then
            local usable = not C_Item.IsUsableItem or C_Item.IsUsableItem(k.id)
            if usable then return k.id end
        end
    end
    return nil
end

-- Your professions that have a window with recipes: name, skill line and the spell that opens it.
function P.mine()
    local out = {}
    if not (_G.GetProfessions and _G.GetProfessionInfo and C_SpellBook and C_SpellBook.GetSpellBookItemInfo) then return out end
    local all = { _G.GetProfessions() }
    for i = 1, 7 do
        if all[i] then
            local name, _, _, _, spells, offset, line = _G.GetProfessionInfo(all[i])
            for s = 1, spells or 0 do
                local info = C_SpellBook.GetSpellBookItemInfo(offset + s, Enum.SpellBookSpellBank.Player)
                local id = info and info.spellID
                if id and C_TradeSkillUI.CanTradeSkillShowCraftingUI(id) then
                    out[#out + 1] = { name = name, line = line, spell = id }
                    break
                end
            end
        end
    end
    return out
end

local function store()
    local d, g = UF.DB(), UF.guid()
    if not g then return nil end
    d.professionItems = d.professionItems or {}
    d.professionItems[g] = d.professionItems[g] or {}
    return d.professionItems[g]
end

-- The professions with recipes that use this item: { name, spell, n } each, the one with the most recipes first.
function P.uses(itemID)
    local seen, out = store(), {}
    if not seen then return out end
    for _, p in ipairs(P.mine()) do
        local n = seen[p.line] and seen[p.line][itemID]
        if n then out[#out + 1] = { name = p.name, spell = p.spell, n = n } end
    end
    table.sort(out, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    return out
end

-- Whose recipes the open window shows; nothing for somebody else's.
local function openLine()
    local T = C_TradeSkillUI
    if (T.IsTradeSkillLinked and T.IsTradeSkillLinked()) or (T.IsTradeSkillGuild and T.IsTradeSkillGuild()) or (T.IsNPCCrafting and T.IsNPCCrafting()) then return nil end
    local lines = {}
    for _, p in ipairs(P.mine()) do lines[p.line] = p.line; lines[p.name] = p.line end
    for _, get in ipairs({ "GetChildProfessionInfo", "GetBaseProfessionInfo" }) do
        local i = T[get] and T[get]()
        local line = i and (lines[i.parentProfessionID or 0] or lines[i.professionID or 0] or lines[i.professionName or ""])
        if line then return line end
    end
end

local reading
-- Notes what the learned recipes of the open window use, a few recipes a frame.
function P.read()
    local T = C_TradeSkillUI
    local line = T and T.GetAllRecipeIDs and openLine()
    local ids = line and T.GetAllRecipeIDs()
    if not ids or #ids == 0 then return end
    local run, items, known, at, learned = {}, {}, {}, 0, 0
    reading = run
    local function slice()
        if reading ~= run then return end
        if openLine() ~= line then reading = nil; return end     -- closed, or another profession: what was read so far is not the whole
        for _ = 1, SLICE do
            at = at + 1
            local id = ids[at]
            if not id then
                reading = nil
                local s = store()
                if s and learned > 0 then s[line] = items; UF.Crafting.learned(line, known) end
                return
            end
            local info = T.GetRecipeInfo(id)
            if info and info.learned then
                learned = learned + 1
                known[id] = true
                local plan, had = T.GetRecipeSchematic(id, false), {}
                for _, slot in ipairs(plan and plan.reagentSlotSchematics or {}) do
                    for _, r in ipairs(slot.reagents or {}) do
                        if r.itemID and not had[r.itemID] then had[r.itemID] = true; items[r.itemID] = (items[r.itemID] or 0) + 1 end
                    end
                end
            end
        end
        C_Timer.After(0, function() UF.try("Reading your recipes", slice) end)
    end
    slice()
end

local waiting
local f = CreateFrame("Frame")
P._event = f
f:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
f:SetScript("OnEvent", function()
    if waiting or not (P.enabled() or UF.Crafting.enabled()) then return end
    waiting = true
    C_Timer.After(0.5, function() waiting = nil; UF.try("Reading your recipes", P.read) end)
end)

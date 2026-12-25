----------------------------------------------------------------------
-- Ubermoc Forever: the kill marker (UF.PlateKill), 1.4.6. A skull above an enemy's name, next to your debuffs (since 1.4.8):
--   * plain skull: the DoTs you have running on THAT enemy will kill it;
--   * red skull, on your target only: the spell you are casting, or your class's finisher pressed now, will finish it
--     (your DoTs still to tick are counted with it).
--
-- The enemy's health is secret (UnitDocumentation.lua:1526). It is never compared: it goes straight into a bar of ours with
-- SetMinMaxValues(damage, damage + 1), which is empty when the health is at most the damage and full above it. A clipping frame
-- from the fill's right edge to the bar's right edge holds the skull, so it shows only on an empty bar (NameHealth.lua's method).
-- The damage is a plain number of ours, read from the spell's own tooltip text (C_Spell.GetSpellDescription), which has the
-- player's spell damage in it. A range counts as its low end. Not in it: armor, resistance, critical hits.
--
-- Auras on the enemy are secret in combat, so DoTs are followed from the player's own casts (UNIT_SPELLCAST_*, readable for the
-- player). They belong to one enemy each: by GUID where it is readable, else by nameplate token until that plate goes away.
-- Not counted: weapon poisons and procs (no cast of ours to see), and ground effects (nobody says who stands in them).
-- A miss or resist on the target takes the DoT away again (UNIT_COMBAT, the event word only; the amount is not used).
-- All work runs from our own update, never inside the game's nameplate events.
----------------------------------------------------------------------
local _, UF = ...
local PK = {}
UF.PlateKill = PK

PK.SKULL_ATLAS = "ui-hud-nameplates-levelindicator-skull"   -- Blizzard_NamePlateLevelFrame.xml:26
PK.EVERY = 0.15       -- seconds between two looks
PK.FLIGHT = 1.5       -- how long a cast that has left the hand may still be flying
PK.MISS = 0.8         -- a miss this soon after a DoT was cast is that DoT's

-- The finisher of each class that has one; the ranks from low to high (ForeverPlusPlus' ClassSpells.lua). power: what the
-- spell turns into extra damage (Enum.PowerType: Rage 1, Energy 3).
PK.FINISHERS = {
    WARRIOR = { name = "Execute", power = 1, ids = { 5308, 20658, 20660, 20661, 20662 } },
    PALADIN = { name = "Hammer of Wrath", ids = { 24275, 24274, 24239 } },
    PRIEST = { name = "Shadow Word: Death", ids = { 1309595, 1309633, 1309635, 1309636 } },
    WARLOCK = { name = "Shadowburn", ids = { 17877, 18867, 18868, 18869, 18870, 18871 } },
    ROGUE = { name = "Eviscerate", ids = { 2098, 6760, 6761, 6762, 8623, 8624, 11299, 11300, 31016 } },
    DRUID = { name = "Ferocious Bite", power = 3, ids = { 1328618, 22568, 22827, 22828, 22829, 31018 } },
}
PK.NO_DOTS = { PALADIN = true }

-- Spells that leave damage on their target: one rank of each and the seconds between ticks (ForeverPlusPlus' damage-ticks.csv;
-- Bane of Agony is 12 ticks in 24 sec; Black Arrow's is not in that table). Other ranks are found by the spell's name.
-- group: only one of them can be on an enemy. bleed: a physical one.
PK.DOTS = {
    { 172, 3 }, { 348, 3 }, { 980, 2, group = "bane" }, { 603, 60, group = "bane" }, { 18265, 3 }, { 689, 1 }, { 1120, 3 }, { 1316697, 1 },
    { 589, 3 }, { 2944, 3 }, { 14914, 2 }, { 15407, 1 }, { 10797, 1 },
    { 772, 3, bleed = true }, { 1943, 2, bleed = true }, { 703, 3, bleed = true },
    { 1079, 2, bleed = true }, { 1822, 3, bleed = true }, { 9005, 3, bleed = true }, { 414644, 3, bleed = true },
    { 8921, 3 }, { 5570, 2 }, { 339, 3 }, { 8050, 3 }, { 1978, 3 }, { 3674, 3 },
    { 133, 2 }, { 11366, 3 }, { 401502, 3 }, { 5143, 1 },
}

-- A class name is a fallback for the filename token (UnitClass' first answer).
local CLASS_BY_NAME = {
    Warrior = "WARRIOR", Paladin = "PALADIN", Hunter = "HUNTER", Rogue = "ROGUE",
    Priest = "PRIEST", Warlock = "WARLOCK", Druid = "DRUID", Mage = "MAGE", Shaman = "SHAMAN",
}

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
-- a game function's first two answers, nil when it is missing, raises or answers a secret
local function ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    return plain(a), plain(b)
end
local function now() return GetTime() end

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
    PK.refresh()
end

-- The player's class token, or nil when the game cannot give a plain answer.
function PK.classToken()
    local className, token = ask(UnitClass, "player")
    if type(token) == "string" then return token end
    if type(className) == "string" then return CLASS_BY_NAME[className] end
    return nil
end
function PK.finisher(token)
    if type(plain(token)) ~= "string" then return nil end
    return PK.FINISHERS[token]
end

---------------------------------------------------------------- what a tooltip says
local function seconds(n, word)
    n = tonumber(n)
    if not n then return nil end
    return (word or ""):find("^min") and n * 60 or n
end
-- "Fire", "additional Fire" or nothing between a number and "damage"; anything else is another sentence ("3 sec ... damage")
local function schoolWords(w)
    local count = 0
    for one in w:gmatch("%a+") do
        count = count + 1
        if one:find("^sec") or one:find("^min") or one:find("^yard") then return false end
    end
    return count <= 2
end

-- { direct = , dot = total, dur = seconds, points = { [combo points] = { low, seconds or nil } }, extra = per point of rage or energy }
-- from the English spell text; a part that is not there is nil. nil when it says nothing about damage.
function PK.parse(text)
    if type(text) ~= "string" or text == "" then return nil end
    local s = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""):gsub("|4[^:;]*:([^;]*);", "%1"):gsub("\194\160", " ")
    local cut
    repeat s, cut = s:gsub("(%d),(%d%d%d)", "%1%2") until cut == 0
    s = s:lower()
    local out = { extra = tonumber(s:match("into (%d[%d%.]*) additional damage")) }
    local from = 1
    while true do
        local _, b, n, low = s:find("(%d) points?%s*:%s*(%d+)", from)
        if not b then break end
        local rest = s:sub(b + 1, (s:find("%d points?%s*:", b + 1) or #s + 1) - 1)      -- up to the next number of points
        local d, word = rest:match("over (%d+) (%a+)")
        out.points = out.points or {}
        out.points[tonumber(n)] = { tonumber(low), seconds(d, word) }
        from = b + 1
    end
    if out.points then return out end
    local at = 1
    while true do
        local a, b, num, words = s:find("(%d[%d%.]*) ([%a ]-)damage", at)
        if not a then break end
        at = b + 1
        local value = tonumber(num)
        if value and schoolWords(words) and not s:sub(1, a - 1):find("into $") and not s:sub(1, a - 1):find("absorb[%a ]*$") then
            local low = s:sub(1, a - 1):match("(%d+) to $") or s:sub(1, a - 1):match("(%d+)%s*%-%s*$")
            value = tonumber(low) or value
            local tail = s:sub(b + 1)
            local d, word = tail:match("^ over (%d+) (%a+)")
            if not d then d, word = tail:match("^ after (%d+) (%a+)") end
            local each, len, lenWord = tail:match("^ every (%d[%d%.]*) sec for (%d+) (%a+)")
            if not each then
                each, len, lenWord = tail:match("^ (e%a+) second for (%d+) (%a+)")      -- each second, every second
                each = each and 1
            end
            if d then
                if not out.dot then out.dot, out.dur = value, seconds(d, word) end
            elseif each then
                if not out.dot then out.dur = seconds(len, lenWord); out.dot = value * out.dur / tonumber(each) end
            elseif not out.direct and not tail:find("^ e[av]%a+ ") then
                out.direct = value
            end
        end
    end
    -- "Transfers 15 health from the target to the caster every 3 sec. Lasts 30 sec."
    local health = tonumber(s:match("transfers (%d+) health"))
    if health and not out.dot then
        local each = tonumber(s:match("every (%d[%d%.]*) sec")) or (s:find("every second") and 1)
        local len = tonumber(s:match("lasts (%d+) sec")) or tonumber(s:match("for (%d+) sec"))
        if each and each > 0 and len then out.dot, out.dur = health * len / each, len end
    end
    if out.direct or out.dot then return out end
    return nil
end

-- a spell's parsed text. Gear and buffs change it, so it is read again after a second.
local texts = {}
local function said(id)
    local t = texts[id]
    if t and now() - t.at < 1 and now() >= t.at then return t.p end
    local text = ask(C_Spell and C_Spell.GetSpellDescription, id)
    if (text == nil or text == "") and C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, id) end
    local p = PK.parse(text)
    texts[id] = { at = now(), p = p }
    return p
end

local byName = {}
-- the entry of PK.DOTS a spell belongs to, whatever its rank, and the name it goes by
function PK.dotOf(id)
    if type(id) ~= "number" then return nil end
    for _, e in ipairs(PK.DOTS) do
        if e[1] == id then return e end
        if not byName[e] then byName[e] = ask(C_Spell and C_Spell.GetSpellName, e[1]) end
    end
    local name = ask(C_Spell and C_Spell.GetSpellName, id)
    if type(name) ~= "string" then return nil end
    for _, e in ipairs(PK.DOTS) do if byName[e] == name then return e end end
    return nil
end

---------------------------------------------------------------- which enemy
local function plateOf(unit)
    local plate = ask(C_NamePlate and C_NamePlate.GetNamePlateForUnit, unit)
    if type(plate) == "table" then return plate end
end
local function tokenOf(plate)
    local unit = plate and plain(plate.namePlateUnitToken)
    if type(unit) ~= "string" then unit = plate and type(plate.UnitFrame) == "table" and plain(plate.UnitFrame.unit) end
    return type(unit) == "string" and unit or nil
end
-- what an enemy is known by here: its GUID, or its plate's token when the GUID is secret
function PK.keyOf(unit)
    local guid = ask(UnitGUID, unit)
    if type(guid) == "string" then return guid end
    if type(unit) == "string" and unit:find("^nameplate") then return unit end
    return tokenOf(plateOf(unit))
end

---------------------------------------------------------------- the DoTs of each enemy
local marks = {}      -- key -> { [entry or group] = { total, n, period, start, prev } }
PK.marks = marks

function PK.addDot(key, entry, total, dur)
    if not (key and total and dur and dur > 0) then return end
    local period = math.min(entry[2], dur)
    local slot = entry.group or entry
    for k in pairs(marks) do if k ~= key then PK.dotsLeft(k) end end       -- enemies that died or were left behind: what has run out goes
    marks[key] = marks[key] or {}
    local old = marks[key][slot]
    if old then old.prev = nil end
    marks[key][slot] = { total = total, n = math.max(1, math.floor(dur / period + 0.5)), period = period, start = now(), bleed = entry.bleed, prev = old }
end
local function left(dot)
    local done = math.floor((now() - dot.start) / dot.period + 0.001)
    return dot.total * math.max(0, dot.n - done) / dot.n
end
-- the damage still to tick on an enemy, without one slot (the one a new cast replaces); what has run out is forgotten
function PK.dotsLeft(key, without)
    local list, sum = key and marks[key], 0
    if not list then return 0 end
    for slot, dot in pairs(list) do
        local v = left(dot)
        if v <= 0 then list[slot] = nil elseif slot ~= without then sum = sum + v end
    end
    if next(list) == nil then marks[key] = nil end
    return sum
end

---------------------------------------------------------------- the player's casts
local sent, cast, last, flying, channel, usedAt = {}, nil, nil, nil, nil, nil

function PK.reset()
    for k in pairs(marks) do marks[k] = nil end
    sent, cast, last, flying, channel, usedAt = {}, nil, nil, nil, nil, nil
end

local function points()
    local cp = ask(GetComboPoints, "player", "target")
    return type(cp) == "number" and cp > 0 and math.min(cp, 5) or nil
end
-- where a spell goes: noted when it is sent, because the target and the combo points can be gone when it lands
function PK.onSent(id)
    if type(id) == "number" then sent[id] = { key = PK.keyOf("target"), cp = points(), at = now() } end
end
local function sentFor(id)
    local s = sent[id]
    if s and now() - s.at < 12 then return s end
    return { key = PK.keyOf("target"), cp = points() }
end
-- the damage over time a spell leaves: total, seconds
local function overTime(p, cp)
    if not p then return nil end
    if p.points then
        local row = cp and p.points[cp]
        if row and row[2] then return row[1], row[2] end
        return nil
    end
    return p.dot, p.dur
end

function PK.onStart(id)
    if type(id) ~= "number" then return end
    cast = { id = id, key = sentFor(id).key }
    last = nil
end
function PK.onStop(id)
    if cast and cast.id == id then last, cast = { id = id, at = now() }, nil end
end
function PK.onInterrupted(id)
    if cast and cast.id == id then cast = nil end
    last = nil
end
function PK.onSucceeded(id)
    if type(id) ~= "number" then return end
    local to = sentFor(id)
    local hard = (cast and cast.id == id) or (last and last.id == id and now() - last.at < 0.5)
    if cast and cast.id == id then cast = nil end
    last = nil
    local f = PK.finisher(PK.classToken())
    if f then for _, one in ipairs(f.ids) do if one == id then usedAt = now() end end end
    local p, entry = said(id), PK.dotOf(id)
    if channel and channel.id == id then return end        -- the channel's own start has set it
    if entry then PK.addDot(to.key, entry, overTime(p, to.cp)) end
    if hard and p and p.direct and to.key then flying = { key = to.key, amount = p.direct, till = now() + PK.FLIGHT } end
    sent[id] = nil
end
-- a channel counts while it lasts
function PK.onChannel(id)
    local entry = PK.dotOf(id)
    if not entry then return end
    local to = sentFor(id)
    channel = { id = id, key = to.key, slot = entry.group or entry }
    PK.addDot(to.key, entry, overTime(said(id), to.cp))
end
function PK.onChannelStop()
    local c = channel
    channel = nil
    if c and c.key and marks[c.key] then marks[c.key][c.slot] = nil end
end

local MISSED = { MISS = true, RESIST = true, IMMUNE = true, EVADE = true, DODGE = true, PARRY = true, REFLECT = true, DEFLECT = true }
-- something happened to the target: a spell in the air has arrived, or the DoT just cast did not stick
function PK.onCombat(what, school)
    what, school = plain(what), plain(school)
    local key = PK.keyOf("target")
    if not key or type(what) ~= "string" then return end
    local swing = school == 1
    if flying and flying.key == key and not swing then flying = nil end
    if not MISSED[what] then return end
    local list, newest = marks[key], nil
    for slot, dot in pairs(list or {}) do
        if now() - dot.start < PK.MISS and (dot.bleed or not swing) and (not newest or dot.start > list[newest].start) then newest = slot end
    end
    if newest then list[newest] = list[newest].prev end
end

---------------------------------------------------------------- the finisher
-- the highest rank the player knows
function PK.finisherRank(f)
    for i = #f.ids, 1, -1 do
        if ask(C_SpellBook and C_SpellBook.IsSpellKnown, f.ids[i]) == true then return f.ids[i] end
    end
    return nil
end
-- what the finisher would do if pressed now; nil when it cannot be pressed (not learned, wrong form, target not low enough,
-- on cooldown, no combo points). Only too little rage or energy does not hide it: that comes back by itself.
function PK.finisherDamage()
    local f = PK.finisher(PK.classToken())
    local id = f and PK.finisherRank(f)
    if not id then return nil end
    local usable, poor = ask(C_Spell and C_Spell.IsSpellUsable, id)
    if usable == false and poor ~= true then return nil end
    if usedAt then
        local ms = ask(_G.GetSpellBaseCooldown, id)
        if type(ms) == "number" and now() - usedAt < ms / 1000 then return nil end
    end
    local p = said(id)
    if not p then return nil end
    local n = p.direct
    if p.points then
        local cp = points()
        n = cp and p.points[cp] and p.points[cp][1]
    end
    if not n then return nil end
    if f.power and p.extra then
        local have, cost = ask(UnitPower, "player", f.power), nil
        for _, c in ipairs(ask(C_Spell.GetSpellPowerCost, id) or {}) do
            if plain(c.type) == f.power then cost = plain(c.cost) end
        end
        if type(have) == "number" and type(cost) == "number" and have > cost then n = n + p.extra * (have - cost) end
    end
    return n
end

-- the most the next thing to land on the target does, with the DoTs still to tick: the cast, the spell in the air, the finisher
function PK.pressDamage(key)
    if not key then return 0 end
    local best = 0
    if cast and cast.key == key then
        local p, entry = said(cast.id), PK.dotOf(cast.id)
        if p and not p.points then
            local own = (p.direct or 0) + (entry and p.dot or 0)
            if own > 0 then best = own + PK.dotsLeft(key, entry and (entry.group or entry)) end
        end
    end
    if flying and now() > flying.till then flying = nil end
    if flying and flying.key == key then best = math.max(best, flying.amount + PK.dotsLeft(key)) end
    local f = PK.finisherDamage()
    if f then best = math.max(best, f + PK.dotsLeft(key)) end
    return best
end

---------------------------------------------------------------- the words on the options page
function PK.descriptionFor(token)
    local f = PK.finisher(token)
    local name = f and (ask(C_Spell and C_Spell.GetSpellName, f.ids[1]) or f.name)
    if type(name) ~= "string" then name = f and f.name end
    local how = name and ("the spell you are casting, or " .. name .. ",") or "the spell you are casting"
    local text
    if PK.NO_DOTS[token] then
        text = "A red skull shows above your target's name when " .. how .. " will kill it."
    else
        text = "A skull shows next to your debuffs above an enemy's name when your DoTs will kill it. On your target it is red when " .. how .. " will kill it."
    end
    local locale = ask(GetLocale)
    if type(locale) == "string" and locale:sub(1, 2) ~= "en" then text = text .. " It reads the spell texts, so for now it only works with the game in English." end
    return text
end
function PK.description() return PK.descriptionFor(PK.classToken()) end

---------------------------------------------------------------- the marker
local objs = setmetatable({}, { __mode = "k" })   -- plate unit frame -> { dots = piece, press = piece }

-- Where the skull goes: the next free place in the plate's row of debuff icons, in their size. The icons fill the row from its bottom left corner to
-- the right and then a line up (NamePlateAuraListTemplate, NamePlateAurasMixin:RefreshList and UpdateAuraScale), each 25 x the aura scale
-- (NamePlateConstants.AURA_ITEM_HEIGHT). Only shown icons are counted: what they are is secret. nil when the plate has no such row on screen.
PK.ICON, PK.STRIDE = 25, 8
PK.EDGE_X, PK.EDGE_Y = 6, 5      -- how far the border reaches past an icon of 25 (NameplateAuraItemTemplate, Blizzard_NamePlateAuras.xml)
function PK.slot(uf)
    local auras = uf.AurasFrame
    local list = type(auras) == "table" and auras.DebuffListFrame
    if type(list) ~= "table" or ask(list.IsVisible, list) ~= true then return nil end
    local kids, n = { pcall(list.GetChildren, list) }, 0
    if not kids[1] then return nil end
    for i = 2, #kids do
        if ask(kids[i].IsShown, kids[i]) == true then n = n + 1 end
    end
    local scale, stride = plain(auras.auraItemScale), plain(list.stride)
    local size = PK.ICON * (type(scale) == "number" and scale > 0 and scale or 1)
    if type(stride) ~= "number" or stride < 1 then stride = PK.STRIDE end
    return list, (n % stride) * size, math.floor(n / stride) * size, size
end
local function place(o, uf)
    local list, x, y, size = PK.slot(uf)
    if o.placed and o.list == list and o.x == x and o.y == y and o.size == size then return end
    o.placed, o.list, o.x, o.y, o.size = true, list, x, y, size
    size = size or PK.ICON
    local mx, my = PK.EDGE_X * size / PK.ICON, PK.EDGE_Y * size / PK.ICON
    for _, p in ipairs({ o.dots, o.press }) do
        -- the bar is the icon with its border around it: what sticks out of the bar is cut off
        p.bar:ClearAllPoints()
        p.bar:SetSize(size + 2 * mx, size + 2 * my)
        if list then p.bar:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", x - mx, y - my)
        else p.bar:SetPoint("BOTTOM", uf.name or uf, "TOP", 0, 2 - my) end
        for _, r in ipairs(p.inner) do
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", p.bar, "TOPLEFT", mx, -my)
            r:SetPoint("BOTTOMRIGHT", p.bar, "BOTTOMRIGHT", -mx, my)
        end
    end
end

local function piece(uf, level, red)
    local bar, clip = CreateFrame("StatusBar", nil, uf), CreateFrame("Frame", nil, uf)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    local fill = bar:GetStatusBarTexture()
    fill:SetVertexColor(1, 1, 1, 0)                 -- never seen: only its right edge is used
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(uf:GetFrameLevel() + level)
    clip:SetPoint("TOPLEFT", fill, "TOPRIGHT", 0, 0)
    clip:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    -- drawn like the game's own debuff icon (NameplateAuraItemTemplate): a square with the same rounded corners and the same border
    local back = clip:CreateTexture(nil, "ARTWORK", nil, 0)
    back:SetColorTexture(0.07, 0.07, 0.07, 1)
    local skull = clip:CreateTexture(nil, "ARTWORK", nil, 1)
    skull:SetAtlas(PK.SKULL_ATLAS)
    local edge = clip:CreateTexture(nil, "OVERLAY")
    edge:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
    edge:SetAllPoints(bar)
    local inner = { back, skull }
    local mask = clip.CreateMaskTexture and clip:CreateMaskTexture()
    if mask then
        mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
        back:AddMaskTexture(mask); skull:AddMaskTexture(mask)
        inner[3] = mask
    end
    if red then skull:SetDesaturated(true); skull:SetVertexColor(1, 0.15, 0.1) end
    bar:Hide(); clip:Hide()
    return { bar = bar, clip = clip, skull = skull, inner = inner }
end
function PK.make(uf)
    return { press = piece(uf, 5, true), dots = piece(uf, 6, false) }     -- the plain skull covers the red one
end

local function setPiece(o, unit, damage)
    damage = math.floor(damage or 0)
    local ok = damage > 0 and pcall(function()
        o.bar:SetMinMaxValues(damage, damage + 1)
        o.bar:SetValue(UnitHealth(unit))               -- secret: only handed on
    end)
    if ok then
        if not o.on then o.on = true; o.bar:Show(); o.clip:Show() end
    elseif o.on then
        o.on = false; o.bar:Hide(); o.clip:Hide()
    end
end
function PK.clear(uf)
    local o = uf and objs[uf]
    if o then setPiece(o.dots, nil, 0); setPiece(o.press, nil, 0) end
end
function PK.show(uf, unit, dots, press)
    if not (dots >= 1 or press >= 1) then PK.clear(uf); return end
    local o = objs[uf]
    if o == nil then
        local ok, made = pcall(PK.make, uf)
        o = ok and made or false
        objs[uf] = o
    end
    if not o then return end
    place(o, uf)
    setPiece(o.dots, unit, dots)
    setPiece(o.press, unit, press)
end

-- every enemy plate on screen
function PK.refresh()
    local plates = ask(C_NamePlate and C_NamePlate.GetNamePlates)
    if type(plates) ~= "table" then return end
    local on, target = PK.enabled(), plateOf("target")
    for _, plate in ipairs(plates) do
        local uf, unit = plate.UnitFrame, tokenOf(plate)
        if type(uf) == "table" then
            local key = on and unit and (next(marks) or plate == target) and ask(UnitCanAttack, "player", unit) == true
                and ask(UnitIsDead, unit) ~= true and PK.keyOf(unit)
            if key then
                PK.show(uf, unit, PK.dotsLeft(key), plate == target and PK.pressDamage(key) or 0)
            else
                PK.clear(uf)
            end
        end
    end
end

local since = 0
function PK.tick(dt)
    since = since + (dt or 0)
    if since < PK.EVERY then return end
    since = 0
    if PK.enabled() then PK.refresh() end
end
local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function(_, dt) PK.tick(dt) end)

---------------------------------------------------------------- events
local f = CreateFrame("Frame")
PK._frame = f   -- for the offline test
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
local CASTS = {     -- the payload after the unit: cast GUID, spell ID (SENT: target name, cast GUID, spell ID)
    UNIT_SPELLCAST_SENT = PK.onSent, UNIT_SPELLCAST_START = PK.onStart, UNIT_SPELLCAST_STOP = PK.onStop,
    UNIT_SPELLCAST_INTERRUPTED = PK.onInterrupted, UNIT_SPELLCAST_SUCCEEDED = PK.onSucceeded,
    UNIT_SPELLCAST_CHANNEL_START = PK.onChannel, UNIT_SPELLCAST_CHANNEL_STOP = PK.onChannelStop,
}
for event in pairs(CASTS) do pcall(f.RegisterUnitEvent, f, event, "player") end
pcall(f.RegisterUnitEvent, f, "UNIT_COMBAT", "target")
f:SetScript("OnEvent", function(_, event, unit, a, b, c, d)
    if event == "PLAYER_ENTERING_WORLD" then
        PK.reset()
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        if type(plain(unit)) ~= "string" then return end
        marks[unit] = nil                              -- a token is given to another enemy next; a GUID keeps its DoTs
        local plate = plateOf(unit)
        if plate and type(plate.UnitFrame) == "table" then PK.clear(plate.UnitFrame) end
    elseif event == "UNIT_COMBAT" then
        PK.onCombat(a, d)                              -- unit, event, flags, amount, school
    elseif CASTS[event] and PK.enabled() then
        CASTS[event](plain(event == "UNIT_SPELLCAST_SENT" and c or b))
    end
end)

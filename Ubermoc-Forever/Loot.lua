----------------------------------------------------------------------
-- Ubermoc Forever: fast loot
--
-- Ported from Ubermoc UI (Main.lua, "Fast loot"): with the game's Auto Loot on, every slot is taken the moment the loot
-- opens (LOOT_READY, Blizzard_APIDocumentationGenerated/LootDocumentation.lua, payload autoloot) instead of one item per
-- game tick, and the game's loot window stays invisible while that happens. Anything that could not be taken (full
-- bags, a bind-on-pickup item waiting for its question, a roll) shows the window again.
-- As the master looter nothing is taken, so the game's "who gets this item" choice still comes up (the idea of the
-- QuickLooter addon; in Forever the loot method is C_PartyInfo.GetLootMethod, PartyInfoDocumentation.lua: method 2 =
-- Masterlooter, LootConstantsDocumentation.lua, and masterLootPartyID 0 = the player).
-- The game keeps Auto Loot per character, so it is switched on once for each character (as Ubermoc UI does).
--
-- Two ways of taking the slots (the option below, SavedVariables fastLootLoop, default "two"):
--   one   every slot at once, right away (the in-house way)
--   two   one slot every 0.033 s, newest first (SpeedyAutoLoot's way, SpeedyAutoLoot/SpeedyAutoLoot.lua: it staggers
--         the takes instead of running them all in one tick)
-- Both hide the window while taking, show it again if anything is left, and leave the master looter alone.
----------------------------------------------------------------------
local _, UF = ...

local L = {}
UF.Loot = L

local MASTER_LOOTER = 2
local STAGGER = 0.033   -- SpeedyAutoLoot's stagger (SpeedyAutoLoot/SpeedyAutoLoot.lua takes one slot every 0.033 s)

function L.enabled() return UF.DB().fastLoot ~= false end
function L.toggle() local d = UF.DB(); d.fastLoot = not L.enabled() end

-- quick loop one (the in-house way) or two (SpeedyAutoLoot's way)
function L.loop() return UF.DB().fastLootLoop or "two" end
function L.nextLoop() local d = UF.DB(); d.fastLootLoop = (L.loop() == "one") and "two" or "one" end
function L.loopShort() return (L.loop() == "two") and "One by one" or "All at once" end
function L.loopName() return (L.loop() == "two") and "Staggered loop" or "Instant loop" end

-- Are we the master looter? (then the game must ask who gets each item)
function L.isMasterLooter()
    if not (C_PartyInfo and C_PartyInfo.GetLootMethod) then return false end
    local ok, method, partyID = pcall(C_PartyInfo.GetLootMethod)
    if not ok or (issecretvalue and (issecretvalue(method) or issecretvalue(partyID))) then return false end
    return method == MASTER_LOOTER and partyID == 0
end

-- Should this loot be taken now? autoLoot is LOOT_READY's payload (the game's Auto Loot, with the modifier that flips it).
function L.wanted(autoLoot)
    if not L.enabled() then return false end
    local okA, al = pcall(GetCVar, "autoLootDefault")
    local on = okA and al == "1"
    if IsModifiedClick and IsModifiedClick("AUTOLOOTTOGGLE") then on = not on end
    if not (on or autoLoot) then return false end
    return not L.isMasterLooter()
end

local hidden = false
local function reveal()
    if hidden and _G.LootFrame then pcall(_G.LootFrame.SetAlpha, _G.LootFrame, 1) end
    hidden = false
end

-- something left (bags full, a roll in progress, a bind-on-pickup question): show the window again
local function revealSoon()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.3, function()
            if hidden and GetNumLootItems and GetNumLootItems() > 0 then reveal() end
        end)
    end
end

-- quick loop two: one slot a tick, newest first (SpeedyAutoLoot's way)
local run = 0      -- a second LOOT_READY for the same corpse, or the window closing, ends the loop before it
local function takeStaggered(n)
    run = run + 1
    local i, mine = n, run
    local function step()
        if mine ~= run then return end
        if i >= 1 then
            pcall(LootSlot, i)
            i = i - 1
            if i >= 1 then
                if C_Timer and C_Timer.After then C_Timer.After(STAGGER, step) end
            else
                revealSoon()
            end
        end
    end
    step()
end

function L.onReady(autoLoot)
    if not L.wanted(autoLoot) then return end
    local n = GetNumLootItems and GetNumLootItems() or 0
    if n == 0 then return end
    if _G.LootFrame then pcall(_G.LootFrame.SetAlpha, _G.LootFrame, 0); hidden = true end
    if L.loop() == "two" then
        takeStaggered(n)
        return
    end
    -- quick loop one: every slot at once, right away
    for i = n, 1, -1 do pcall(LootSlot, i) end
    revealSoon()
end

local f = CreateFrame("Frame")
f:RegisterEvent("LOOT_READY")
f:RegisterEvent("LOOT_CLOSED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, autoLoot)
    if event == "LOOT_CLOSED" then run = run + 1; reveal(); return end
    if event == "LOOT_READY" then L.onReady(autoLoot); return end
    -- PLAYER_LOGIN: the game's Auto Loot on, once for each character (a new character starts with it off)
    local d = UF.DB()
    local g = UnitGUID and UnitGUID("player")
    if not g or not L.enabled() then return end
    d.autoLootChars = d.autoLootChars or {}
    if d.autoLootChars[g] then return end
    d.autoLootChars[g] = true
    pcall(SetCVar, "autoLootDefault", "1")
end)

----------------------------------------------------------------------
-- One button fishing (1.4.100): the interact button casts Fishing, and while the line is out the same button is the game's own interact again,
-- which takes the bobber. How: nothing secure can interact with an object, and a cast needs a secure button, so the key is switched between the two
-- when the channel starts and ends (the way Forever++ does it, Modules/Automation/Fishing/ModeKey.lua, MIT licence). Bindings cannot change in
-- combat: the key is given back as the fight starts.
--   When   a fishing pole is in the main hand, or for half a minute after a cast made any other way (then until you walk off). Something to talk to,
--          loot or skin beside you keeps the button, and so does being mounted.
--   Sound  the game never tells an addon that a fish bites (no event, and the splash cannot be heard by one), so there is nothing to make the
--          controller vibrate on. What can be done is making the splash easy to hear: music and ambience go down and sound effects up while fishing,
--          and the player's own values come back a few seconds after the last cast (kept in the saved settings, so a crash does not lose them).
----------------------------------------------------------------------
local F = { SPELL = 7620, LINGER = 30, QUIET = 5, BTN = "UbermocForeverFish" }      -- 7620: Fishing in this game's data (Forever++ checked it, Mainline's id is not there)
UF.Fishing = F
local SOUND = { { "Sound_EnableSFX", 1, true }, { "Sound_SFXVolume", 1, true }, { "Sound_MusicVolume", 0.05 }, { "Sound_AmbienceVolume", 0.1 } }      -- true: only ever up, else only ever down

local owner, cast
local bound, state, out, lastEnd, fighting = false, false, false, nil, false

function F.enabled() return UF.DB().fishing ~= false end
function F.toggle() UF.DB().fishing = not F.enabled(); F.apply() end
function F.soundOn() return UF.DB().fishSound ~= false end
function F.toggleSound() UF.DB().fishSound = not F.soundOn(); if not F.soundOn() then F.soundBack() end end

local function known(v) return v ~= nil and not (issecretvalue and issecretvalue(v)) end
local function name()
    local ok, n = pcall(C_Spell.GetSpellName, F.SPELL)
    return ok and known(n) and n or nil
end
function F.isFishing(id)
    if not known(id) then return false end
    if id == F.SPELL then return true end
    local ok, n = pcall(C_Spell.GetSpellName, id)
    return ok and known(n) and n == name()
end
function F.pole()
    local id = GetInventoryItemID and GetInventoryItemID("player", 16)
    if not known(id) or not (C_Item and C_Item.GetItemInfoInstant) then return false end
    local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
    return class == 2 and sub == 20      -- weapon, fishing pole
end
local function recent() return lastEnd ~= nil and GetTime() - lastEnd < F.LINGER end

-- Is the button a fishing button now, line out or not? The target's menu (TargetMenu.lua) stays off it then.
function F.on() return F.enabled() and not fighting and (out or recent() or F.pole()) and name() ~= nil end
-- Does it cast?
function F.casts()
    if out or not F.on() then return false end
    if IsMounted and IsMounted() then return false end
    -- a creature or a corpse beside you keeps the button; an object only when no line was out just now (the bobber stays there for a moment)
    if UF.TargetMenu.softInteract() and (not recent() or (UnitExists and UnitExists("softinteract"))) then return false end
    return true
end

function F.apply()
    if not owner or InCombatLockdown() then return end
    local want = F.casts()
    state = want
    if bound then ClearOverrideBindings(owner); bound = false end
    if want then
        cast:SetAttribute("spell", name())
        for _, k in ipairs({ GetBindingKey("INTERACTTARGET") }) do SetOverrideBindingClick(owner, true, k, F.BTN, "LeftButton"); bound = true end
    end
    UF.TargetMenu.apply()
end

-- The sound: the player's own values are kept until they are given back.
local function get(cv) return GetCVar and tonumber(GetCVar(cv) or "") end
function F.quiet()
    local d = UF.DB()
    if not F.soundOn() or d.fishSoundOwn then return end
    local own = {}
    for _, s in ipairs(SOUND) do
        local v = get(s[1])
        if v and (s[3] and v < s[2] or not s[3] and v > s[2]) then own[s[1]] = GetCVar(s[1]) end
    end
    d.fishSoundOwn = own
    for _, s in ipairs(SOUND) do if own[s[1]] then UF.try("Fishing: sound", SetCVar, s[1], tostring(s[2])) end end
end
function F.soundBack()
    local d = UF.DB()
    local own = d.fishSoundOwn
    if not own then return end
    d.fishSoundOwn = nil
    for _, s in ipairs(SOUND) do
        -- one the player changed meanwhile stays as they set it
        if own[s[1]] and get(s[1]) == s[2] then UF.try("Fishing: sound back", SetCVar, s[1], own[s[1]]) end
    end
end

-- The game's interact button only takes the bobber within its reach (20 yards with a controller) and while soft interact is on: both are raised for
-- as long as the line is out, as values the game itself forgets (SetTempCVar, what its own controller mode uses, Blizzard_Gamepad/Core.lua).
local reach
local function longReach(on)
    local C = C_CVar
    if not (C and C.SetTempCVar and C.RemoveTempCVar) then return end
    if on and not reach then
        reach = {}
        for cv, v in pairs({ SoftTargetInteract = 1, SoftTargetInteractRange = 30 }) do
            local was = get(cv)
            if was and was < v then
                reach[cv] = GetCVar(cv)
                UF.try("Fishing: reach", C.SetTempCVar, cv, cv == "SoftTargetInteract" and 3 or v)      -- 3: controller and keyboard
            end
        end
    elseif not on and reach then
        local pad = InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
        for cv, was in pairs(reach) do
            if pad then UF.try("Fishing: reach back", C.SetTempCVar, cv, was) else UF.try("Fishing: reach back", C.RemoveTempCVar, cv) end
        end
        reach = nil
    end
end

function F.event(event, unit, _, spell)
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        if unit ~= "player" or not F.isFishing(spell) then return end
        out = true
        if F.enabled() then longReach(true) end
        F.quiet()
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if unit ~= "player" or not out then return end
        out, lastEnd = false, GetTime()
        longReach(false)
    elseif event == "PLAYER_REGEN_DISABLED" then
        fighting = true          -- this comes just before the game locks the bindings
    elseif event == "PLAYER_REGEN_ENABLED" then
        fighting = false
    elseif event == "PLAYER_STARTED_MOVING" then
        if out or not lastEnd then return end
        lastEnd = nil
        F.soundBack()
    elseif event == "PLAYER_LOGOUT" then
        longReach(false); F.soundBack()
        return
    end
    F.apply()
end

local since = 0
function F.tick(dt)
    since = since + dt
    if since < 0.25 then return end
    since = 0
    if not out and UF.DB().fishSoundOwn and (not lastEnd or GetTime() - lastEnd >= F.QUIET) then F.soundBack() end
    if owner and not InCombatLockdown() and state ~= F.casts() then F.apply() end
end

UF.OnLogin(function()
    cast = CreateFrame("Button", F.BTN, UIParent, "SecureActionButtonTemplate")
    cast:SetAttribute("type", "spell")
    cast:SetAttribute("useOnKeyDown", true)      -- on the press: the release after taking the fish must not cast again
    cast:RegisterForClicks("AnyDown", "AnyUp")
    owner = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_STARTED_MOVING",
        "PLAYER_EQUIPMENT_CHANGED", "UPDATE_BINDINGS", "PLAYER_LOGOUT" }) do owner:RegisterEvent(e) end
    owner:SetScript("OnEvent", function(_, ...) UF.try("Fishing.event", F.event, ...) end)
    owner:SetScript("OnUpdate", function(_, dt) UF.try("Fishing.tick", F.tick, dt) end)
    F.soundBack()      -- left from a reload or a crash with the line out
    F.apply()
end)

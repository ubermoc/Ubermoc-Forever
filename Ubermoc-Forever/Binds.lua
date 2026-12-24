----------------------------------------------------------------------
-- Ubermoc Forever: default key binds
-- The same layout and order as Ubermoc UI. Four layers: nothing held, the Shift button held, the Ctrl button
-- held, and both held. Each layer fills one of the first four action bars with the buttons below, in order.
-- Right bumper targets the nearest enemy and left bumper the nearest friend, on every layer.
-- A Steam Controller / Steam Deck holds R4 for Shift and R5 for Ctrl; every other controller holds the left
-- trigger for Shift and the right trigger for Ctrl.
-- Interact and jump are on L4 / L5 (or the stick clicks on a controller without back buttons).
-- Start is the stepped Exit button (Start.lua): closes what is open, clears the target, then opens the game menu (with Shift all bags, with
-- Ctrl the professions, with both the group finder).
-- Select is the map (with Shift the character panel, with Ctrl the spellbook, with both the talents), and auto-run is the left stick click (Shift + left stick click on controllers whose
-- left stick click interacts).
----------------------------------------------------------------------
local _, UF = ...

local LAYERS = { "", "SHIFT-", "CTRL-", "CTRL-SHIFT-" }
UF.LAYERS = LAYERS
local MAIN_BARS = { "ACTIONBUTTON", "MULTIACTIONBAR1BUTTON", "MULTIACTIONBAR2BUTTON", "MULTIACTIONBAR3BUTTON" }

-- X, A, B, Y, D-pad left / down / right / up, R1, R2, L1, L2
local STEAM_SLOTS = { "PAD3", "PAD1", "PAD2", "PAD4", "PADDLEFT", "PADDDOWN", "PADDRIGHT", "PADDUP",
                      "PADRSHOULDER", "PADRTRIGGER", "PADLSHOULDER", "PADLTRIGGER" }
local STEAM_SPILL = { "PADRSTICK" }
-- The triggers are the modifiers on every other controller, so they carry no actions there.
local PAD_SLOTS = { "PAD3", "PAD1", "PAD2", "PAD4", "PADDLEFT", "PADDDOWN", "PADDRIGHT", "PADDUP",
                    "PADRSHOULDER", "PADLSHOULDER" }
local PAD_SPILL = {}
local STEAM_INTERACT, STEAM_JUMP = { "F6", "PADPADDLE2" }, { "SPACE", "PADPADDLE4" }
local PAD_INTERACT, PAD_JUMP = { "PADLSTICK" }, { "PADRSTICK" }
local TARGET = { PADRSHOULDER = "TARGETNEARESTENEMY", PADLSHOULDER = "TARGETNEARESTFRIEND" }

-- The order the buttons are listed in the options.
UF.PAD_ORDER = { "PAD3", "PAD1", "PAD2", "PAD4", "PADDLEFT", "PADDDOWN", "PADDRIGHT", "PADDUP",
                 "PADRSHOULDER", "PADLSHOULDER", "PADRTRIGGER", "PADLTRIGGER", "PADLSTICK", "PADRSTICK",
                 "PADFORWARD", "PADBACK", "PADPADDLE2", "PADPADDLE4", "PADPADDLE1", "PADPADDLE3" }

local function isPadKey(key)
    local base = key:match("([^-]+)$")
    return base ~= nil and base:find("^PAD") ~= nil
end

local function save()
    if SaveBindings and GetCurrentBindingSet then pcall(SaveBindings, GetCurrentBindingSet()) end
end
UF.saveBinds = save

local function clearPadBinds()
    local keys = {}
    for i = 1, GetNumBindings() do
        local t = { GetBinding(i) }
        for j = 3, #t do
            if type(t[j]) == "string" and isPadKey(t[j]) then keys[#keys + 1] = t[j] end
        end
    end
    for _, k in ipairs(keys) do SetBinding(k) end
end

local function bindLayers(slots, spill)
    local n = 0
    for li, layer in ipairs(LAYERS) do
        for key, cmd in pairs(TARGET) do SetBinding(layer .. key, cmd) end
        for i, key in ipairs(slots) do
            if not TARGET[key] then SetBinding(layer .. key, MAIN_BARS[li] .. i) end
        end
        for _, key in ipairs(spill) do
            n = n + 1
            SetBinding(layer .. key, "MULTIACTIONBAR" .. (3 + math.ceil(n / 12)) .. "BUTTON" .. ((n - 1) % 12 + 1))
        end
    end
end

local function bindRoles(interact, jump)
    for _, layer in ipairs(LAYERS) do
        for _, key in ipairs(interact) do SetBinding(layer .. key, "INTERACTTARGET") end
        for _, key in ipairs(jump) do SetBinding(layer .. key, "JUMP") end
    end
end

local function bindSystem(steam)
    -- Start does the stepped press (Start.lua): close windows, clear the target, then the game menu.
    UF.bindStart()
    SetBinding("PADBACK", "TOGGLEWORLDMAP")
    -- Start and Select with the modifiers: the panels that are the same for every character (the game's own commands, Bindings_Camelot.xml),
    -- the author's own choice (2026-12-23)
    SetBinding("SHIFT-PADFORWARD", "OPENALLBAGS")
    SetBinding("CTRL-PADFORWARD", "TOGGLEPROFESSIONBOOK")
    SetBinding("CTRL-SHIFT-PADFORWARD", "TOGGLEGROUPFINDER")
    SetBinding("SHIFT-PADBACK", "TOGGLECHARACTER0")
    SetBinding("CTRL-PADBACK", "TOGGLESPELLBOOK")
    SetBinding("CTRL-SHIFT-PADBACK", "TOGGLETALENTS")
    SetBinding(steam and "PADLSTICK" or "SHIFT-PADLSTICK", "TOGGLEAUTORUN")
end

local function setModifiers(shift, ctrl)
    pcall(SetCVar, "GamePadEmulateShift", shift)
    pcall(SetCVar, "GamePadEmulateCtrl", ctrl)
    pcall(SetCVar, "GamePadEmulateAlt", "NONE")
end

local function enablePad()
    local ok, v = pcall(GetCVar, "GamePadEnable")
    if ok and v ~= "1" then pcall(SetCVar, "GamePadEnable", "1") end
end

-- What the defaults are about to replace, so Undo can put it back: what every controller button does on every layer, what the interact and jump
-- keys were, and which buttons are Shift, Ctrl and Alt. Kept per character in the saved settings, so it is still there after a /reload.
local function snapshotBinds()
    local snap = { keys = {}, cvars = {} }
    local function add(k) local a = GetBindingAction(k); snap.keys[k] = (a and a ~= "") and a or false end
    for _, layer in ipairs(LAYERS) do
        for _, pad in ipairs(UF.PAD_ORDER) do add(layer .. pad) end
        for _, list in ipairs({ STEAM_INTERACT, STEAM_JUMP, PAD_INTERACT, PAD_JUMP }) do for _, k in ipairs(list) do add(layer .. k) end end
    end
    for i = 1, GetNumBindings() do
        local t = { GetBinding(i) }
        for j = 3, #t do if type(t[j]) == "string" and (isPadKey(t[j]) or t[1] == "INTERACTTARGET") then snap.keys[t[j]] = t[1] end end
    end
    for _, c in ipairs({ "GamePadEmulateShift", "GamePadEmulateCtrl", "GamePadEmulateAlt" }) do
        local ok, v = pcall(GetCVar, c)
        if ok and v ~= nil then snap.cvars[c] = v end
    end
    return snap
end
local function sameBinds(a, b)
    for k, v in pairs(a.keys) do if (b.keys[k] or false) ~= v then return false end end
    for k, v in pairs(b.keys) do if (a.keys[k] or false) ~= v then return false end end
    for k, v in pairs(a.cvars) do if b.cvars[k] ~= v then return false end end
    return true
end
function UF.canUndoDefaults()
    local g, d = UF.guid(), UF.DB()
    return (g and d.bindBackup and d.bindBackup[g]) and true or false
end
function UF.undoDefaults()
    if InCombatLockdown() then UF.say("Controller binds can't be set in combat."); return false end
    if not UF.canUndoDefaults() then return false end
    local g, d = UF.guid(), UF.DB()
    local snap = d.bindBackup[g]
    clearPadBinds()
    for k, cmd in pairs(snap.keys) do if cmd then SetBinding(k, cmd) else SetBinding(k) end end
    for c, v in pairs(snap.cvars) do UF.try("Binds.undo", SetCVar, c, v) end
    save()
    d.bindBackup[g] = nil
    d.applied[g] = snap.applied
    if not snap.applied then d.declined[g] = true end      -- the defaults were just taken back: not asked again at the next login
    d.padModsOwn = nil
    if UF.steamModifierState() == "lost" then d.padModsOwn = true end       -- what was there before is what the player wants, triggers included
    return true
end

local rightSince      -- when Shift and Ctrl were first seen right this session (UF.watchSteamModifiers)

-- Removes every controller bind, then sets the default layout for the controller kind.
-- Returns true when it was applied. Never runs in combat (the game blocks binding changes there).
function UF.applyDefaults(setId)
    if InCombatLockdown() then UF.say("Controller binds can't be set in combat."); return false end
    if not setId then
        -- look again now: at login the game may not have listed the controller yet, and with none known the kind would fall back to Xbox,
        -- which put a Steam Controller's Shift and Ctrl on the triggers
        pcall(UF.detect)
        if UF.DB().layout == "auto" and #UF.devices == 0 then
            UF.say("The game does not see a controller yet. Press a button on it and try again, or choose yours with Controller on the Binds page.")
            return false
        end
        setId = UF.activeSet()
    end
    local steam = setId == "steam"
    local before = snapshotBinds()
    enablePad()
    clearPadBinds()
    if steam then
        setModifiers("PADPADDLE1", "PADPADDLE3")
        for _, k in ipairs({ GetBindingKey("INTERACTTARGET") }) do SetBinding(k) end
        bindLayers(STEAM_SLOTS, STEAM_SPILL)
        -- the left stick click carries three more abilities with the modifiers (the author's own layout): buttons 9 and 11 of the Shift layer's bar
        -- and button 9 of the Ctrl layer's bar; without a modifier it is auto-run
        SetBinding("SHIFT-PADLSTICK", "MULTIACTIONBAR1BUTTON9")
        SetBinding("CTRL-PADLSTICK", "MULTIACTIONBAR1BUTTON11")
        SetBinding("CTRL-SHIFT-PADLSTICK", "MULTIACTIONBAR2BUTTON9")
        bindRoles(STEAM_INTERACT, STEAM_JUMP)
    else
        setModifiers("PADLTRIGGER", "PADRTRIGGER")
        bindLayers(PAD_SLOTS, PAD_SPILL)
        bindRoles(PAD_INTERACT, PAD_JUMP)
    end
    bindSystem(steam)
    save()
    local g = UF.guid()
    if g then
        local d = UF.DB()
        before.applied = d.applied[g]
        d.padModsOwn, rightSince = nil, nil
        d.applied[g] = steam and "steam" or "standard"
        if not sameBinds(before, snapshotBinds()) then d.bindBackup = d.bindBackup or {}; d.bindBackup[g] = before end      -- pressing it twice keeps the first
    end
    return true
end

-- The game keeps which buttons are Shift and Ctrl in its own settings file, not with the binds, so a new install brings the binds back
-- but not R4 and R5. "wrong": the Xbox layout was set on a Steam Controller (the player is asked, Prompt.lua). "lost": the Steam layout
-- was set, but Shift or Ctrl is back on a trigger or bumper that layout uses for something else.
-- The binds and those two settings are shared by all characters of an account (unless one has its own binds), but `applied` is kept for each
-- character: one that never set the defaults itself still plays with what another one set, so then the settings themselves are looked at.
-- Shift or Ctrl put on one of those while playing (the game's console, another addon) is a choice and stays: DB.padModsOwn, until the defaults are
-- set again. A new install, or settings that arrive late at login, is wrong from the start: a choice comes after it was right, half a minute in.
local TAKEN = { PADLTRIGGER = true, PADRTRIGGER = true, PADLSHOULDER = true, PADRSHOULDER = true }
function UF.steamModifierState()
    local g, d = UF.guid(), UF.DB()
    if not g or UF.activeSet() ~= "steam" then return nil end
    local ok1, s = pcall(GetCVar, "GamePadEmulateShift")
    local ok2, c = pcall(GetCVar, "GamePadEmulateCtrl")
    if not (ok1 and ok2) or not (TAKEN[s] or TAKEN[c]) then return nil end
    if d.applied[g] == "standard" then return "wrong" end
    if d.applied[g] == "steam" then return not d.padModsOwn and "lost" or nil end
    if s == "PADLTRIGGER" and c == "PADRTRIGGER" and GetBindingAction("CTRL-PAD1") == MAIN_BARS[3] .. "2" then return "wrong" end
    return nil
end
function UF.watchSteamModifiers(changed)      -- changed: the game just said one of the two was set
    local g, d = UF.guid(), UF.DB()
    if not g or d.applied[g] ~= "steam" or UF.activeSet() ~= "steam" or d.padModsOwn then return end
    local now = GetTime and GetTime() or 0
    if UF.steamModifierState() ~= "lost" then rightSince = rightSince or now
    elseif changed and rightSince and now - rightSince >= 30 then d.padModsOwn = true end
end
function UF.restoreSteamModifiers()
    if InCombatLockdown() or UF.steamModifierState() ~= "lost" then return false end
    setModifiers("PADPADDLE1", "PADPADDLE3")
    UF.say("R4 is Shift and R5 is Ctrl again.")
    return true
end

-- The key a layer and button make, e.g. "SHIFT-PAD1".
function UF.combo(layerIndex, pad) return LAYERS[layerIndex] .. pad end

function UF.actionOf(combo)
    local a = GetBindingAction(combo)
    if a == nil or a == "" then return nil end
    return a
end

-- Plain names for binds that would otherwise show as a code.
local FRIENDLY = {
    ["CLICK UbermocMenu:LeftButton"] = "Exit / game menu (Start)",   -- Ubermoc UI's Start button
    ["CLICK UbermocForeverStart:LeftButton"] = "Exit / game menu (Start)",
}

-- The game's own name for an action ("Action Button 1", "Jump", ...), else a plain version of the action's code.
function UF.actionName(cmd)
    if not cmd then return nil end
    if FRIENDLY[cmd] then return FRIENDLY[cmd] end
    local n = _G["BINDING_NAME_" .. cmd]
    if type(n) == "string" and n ~= "" then return n end
    -- the game's own name for any action (spells, macros, items too), as its Key Bindings page asks for it
    if GetBindingName then
        local ok, g = pcall(securecallfunction or function(f, ...) return f(...) end, GetBindingName, cmd)
        if ok and type(g) == "string" and g ~= "" and g ~= cmd then return g end
    end
    local kind, rest = cmd:match("^(%u+) (.+)$")
    if kind == "SPELL" or kind == "MACRO" or kind == "ITEM" then return rest end
    if kind == "CLICK" then
        -- "CLICK SomeButton:LeftButton" is a press of a button an addon made
        local frame = rest:match("^([^:]+)")
        return "Press: " .. (frame or rest)
    end
    return cmd
end

-- The Exit option. The game can make one controller button its Escape (the setting GamePadEmulateEsc holds that
-- button's name, or NONE). It is not a key bind, so it needs its own handling. What is seen in the game: on a layer
-- where that button has no bind of its own, pressing it acts as Escape (closes windows, clears the target, stops a
-- cast, then opens the game menu), so a row for that button that has no bind is shown as Exit (Escape). Choosing Exit
-- for a button makes it the game's Escape button and removes the bind on that layer; clearing an Exit row turns the
-- Escape button off. Binding something to a layer takes Escape away on that layer only.
function UF.exitButton()
    local ok, v = pcall(GetCVar, "GamePadEmulateEsc")
    if ok and type(v) == "string" and v:find("^PAD") then return v end
    return nil
end

function UF.setExit(pad, combo)
    if InCombatLockdown() then UF.say("Binds can't be changed in combat."); return false end
    pcall(SetCVar, "GamePadEmulateEsc", pad)
    SetBinding(combo or pad)
    save()
    return true
end

-- Turn the game's Escape button off.
function UF.clearExit()
    if InCombatLockdown() then UF.say("Binds can't be changed in combat."); return false end
    pcall(SetCVar, "GamePadEmulateEsc", "NONE")
    return true
end

-- True when a row (a layer and a button) is the game's Escape: that button is its Escape button and nothing is bound there.
function UF.isExitRow(combo, pad)
    return UF.exitButton() == pad and UF.actionOf(combo) == nil
end

function UF.setBind(combo, cmd)
    if InCombatLockdown() then UF.say("Binds can't be changed in combat."); return false end
    if cmd then SetBinding(combo, cmd) else SetBinding(combo) end
    save()
    return true
end

-- True for the buttons that are standing in for Shift / Ctrl, so they cannot carry an action themselves.
function UF.isModifierButton(pad)
    local ok1, s = pcall(GetCVar, "GamePadEmulateShift")
    local ok2, c = pcall(GetCVar, "GamePadEmulateCtrl")
    return (ok1 and s == pad) or (ok2 and c == pad)
end

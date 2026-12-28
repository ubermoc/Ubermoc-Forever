----------------------------------------------------------------------
-- Ubermoc Forever: core
-- Shared table, saved settings, and a self-check. The game's script commands (/run, /dump) can be switched
-- off in Forever, so this addon tests what it depends on by itself after login and reports the result.
----------------------------------------------------------------------
local ADDON, UF = ...
_G.UbermocForever = UF
UF.title = "Ubermoc Forever"

-- A pcall that does not lose the error: the failure is kept (label, message, how often, last time) and `/ubf errors` prints it.
-- A bare `pcall(f)` throws the message away, so a feature that fails inside it just does nothing and nobody can tell why
-- (X on a bag item, 1.3.155: the whole highlight update ran inside `pcall(G.update)` and its error was never seen).
local failures, failureOrder = {}, {}
function UF.fail(label, err)
    local f = failures[label]
    if not f then
        f = { n = 0 }
        failures[label] = f
        failureOrder[#failureOrder + 1] = label
    end
    f.n = f.n + 1
    f.err = tostring(err)
    f.at = GetTime and GetTime() or 0
end
function UF.try(label, fn, ...)
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then UF.fail(label, a) end
    return ok, a, b, c, d
end
function UF.failures() return failures, failureOrder end
function UF.reportErrors()
    if #failureOrder == 0 then UF.say("No errors recorded since login."); return end
    for _, label in ipairs(failureOrder) do
        local f = failures[label]
        UF.say(label .. " (" .. f.n .. "x): " .. f.err)
    end
end

function UF.say(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff66ccff" .. UF.title .. ":|r " .. tostring(msg))
    end
end

-- The settings a new install starts with: the author's own (2026-11-19), copied once into a brand-new saved-variables table (an install that
-- already has settings is not touched).
UF.SEED = {
    menuSide = "left",
    fadeMouse = 1,
    gbar = { extras = false, faceColor = false, gap = 0, hideEmpty = true, on = true, raise = 0, size = 40 },
    aim = { dist = 3, on = true, size = 1, v2 = true },
    qarrow = { on = true, px = 56, opacity = 50, place = {} },
    flightPins = { on = true, hidden = {} },
    cinemaEdges = 3,
    cinemaBars = 3,
    chat = { auto = { chat = true, chatbtns = true, chatedit = true, chattabs = true, quickjoin = true }, fade = 3, on = true, reveal = true, visible = 5, editTop = false },
    plates = { enemy = true, friendly = true, health = true, percent = true, quest = true, questText = true, friendlyLevel = true, kill = true, rare = true },
    vendor = { repair = true, sell = true, guild = true },
    platerange = { on = true, backup = {} },
    fade = {
    arena = { flight = 0, idle = 0.4 },
    bags = { combat = 0, flight = 0, idle = 0 },
    bar2 = { flight = 0, idle = 0.4 },
    bar3 = { flight = 0, idle = 0.4 },
    bar4 = { flight = 0, idle = 0.4 },
    bar5 = { flight = 0, idle = 0.4 },
    bar6 = { flight = 0 },
    bar7 = { flight = 0 },
    bar8 = { flight = 0 },
    boss = { flight = 0, idle = 0.4 },
    buffs = { flight = 0, idle = 0.4 },
    castbar = { flight = 0, idle = 0.4 },
    cd_bars = { flight = 0 },
    cd_buffs = { flight = 0 },
    classres = { combat = 0.7, flight = 0, idle = 0.3 },
    deadly = { flight = 0, idle = 0.4 },
    debuffs = { flight = 0, idle = 0.4 },
    defensives = { flight = 0, idle = 0.4 },
    extrabtn = { flight = 0, idle = 0.4 },
    focus = { flight = 0, idle = 0.4 },
    focus_art = { flight = 0, idle = 0.4 },
    focus_health = { flight = 0, idle = 0.4 },
    focus_icons = { flight = 0, idle = 0.4 },
    focus_name = { flight = 0, idle = 0.4 },
    focus_portrait = { flight = 0, idle = 0.4 },
    focus_power = { flight = 0, idle = 0.4 },
    fot = { flight = 0, idle = 0.4 },
    gbar = { flight = 0, idle = 0 },
    mainbar = { flight = 0, idle = 0.4 },
    mb_border = { flight = 0, idle = 0.4 },
    mb_leftcap = { flight = 0, idle = 0.4 },
    mb_page = { flight = 0, idle = 0.4 },
    mb_rightcap = { flight = 0, idle = 0.4 },
    micro = { combat = 0, flight = 0, idle = 0 },
    minimap = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_addons = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_back = { flight = 0, idle = 0.4 },
    mm_cal = { flight = 0, idle = 0.4 },
    mm_clock = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_coords = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_diff = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_exp = { combat = 0.7, flight = 0, idle = 0.3 },
    mm_mail = { flight = 0, idle = 0.4 },
    mm_map = { flight = 0, idle = 0.4 },
    mm_track = { flight = 0, idle = 0.4 },
    mm_zone = { flight = 0, idle = 0.4 },
    mm_zoom = { combat = 0.7, flight = 0, idle = 0.3 },
    party = { flight = 0, idle = 0.4 },
    pet = { flight = 0, idle = 0.4 },
    pet_portrait = { flight = 0, idle = 0.4 },
    petbar = { flight = 0, idle = 0.4 },
    petcast = { flight = 0, idle = 0.4 },
    player = { flight = 0, idle = 0.4 },
    player_art = { flight = 0, idle = 0.4 },
    player_health = { flight = 0, idle = 0.4 },
    player_icons = { flight = 0, idle = 0.4 },
    player_name = { flight = 0, idle = 0.4 },
    player_portrait = { flight = 0, idle = 0.4 },
    possess = { flight = 0, idle = 0.4 },
    queue = { combat = 0.7, flight = 0, idle = 0.3 },
    raid = { flight = 0, idle = 0.4 },
    raidmgr = { flight = 0, idle = 0.4 },
    stance = { flight = 0, idle = 0.4 },
    target = { flight = 0, idle = 0.4 },
    target_art = { flight = 0, idle = 0.4 },
    target_health = { flight = 0, idle = 0.4 },
    target_icons = { flight = 0, idle = 0.4 },
    target_name = { flight = 0, idle = 0.4 },
    target_portrait = { flight = 0, idle = 0.4 },
    target_power = { flight = 0, idle = 0.4 },
    tot = { flight = 0, idle = 0.4 },
    totembar = { flight = 0, idle = 0.4 },
    tr_ach = { hide = true, idle = 0.4 },
    tr_bonus = { hide = true, idle = 0.4 },
    tr_campaign = { hide = true, idle = 0.4 },
    tr_month = { hide = true, idle = 0.4 },
    tr_prof = { hide = true, idle = 0.4 },
    tr_quest = { hide = true, idle = 0.4 },
    tr_scen = { hide = true, idle = 0.4 },
    tr_tasks = { hide = true, idle = 0.4 },
    tr_widget = { hide = true, idle = 0.4 },
    tr_world = { hide = true, idle = 0.4 },
    tracker = { hide = true, idle = 0.4 },
    vehicleexit = { flight = 0, idle = 0.4 },
    xpall = { combat = 0, flight = 0, idle = 0 },
    zoneabil = { flight = 0, idle = 0.4 },
    },
}
local function copyDeep(v)
    if type(v) ~= "table" then return v end
    local o = {}
    for k, x in pairs(v) do o[k] = copyDeep(x) end
    return o
end

function UF.DB()
    UbermocForeverDB = UbermocForeverDB or {}
    local d = UbermocForeverDB
    if d.seedChecked == nil then
        d.seedChecked = true
        if next(d) == nil or (next(d) == "seedChecked" and next(d, "seedChecked") == nil) then
            for k, v in pairs(UF.SEED) do d[k] = copyDeep(v) end
        end
    end
    if d.layout == nil then d.layout = "auto" end   -- "auto" or a controller id from Layouts.lua
    d.applied = d.applied or {}                      -- character GUID -> "steam" / "standard"
    d.partsAsked = d.partsAsked or {}                -- character GUID -> true (the move-the-bars question was shown)
    d.declined = d.declined or {}                    -- character GUID -> true
    return d
end

-- Reset all settings (Game page). Only what is on the options pages goes back to what a new install has. Everything else stays: the binds and what
-- is known about them, the controller chosen, the questions already answered, what was learned, and the game's own values we keep to give back
-- (they are the only copy: plates.prevOnlyName, platerange.backup, zoom.own and what the graphics test keeps sit inside a setting, so they are carried over).
UF.SETTINGS = { "menuSide", "fadeMouse", "fadeMouseBy", "fadeMouseOff", "fade", "fadeOwn", "fadePreset", "gbar", "aim", "qarrow", "qarrowWaypoint", "arrowOnly",
    "flightPins", "trainerButton", "innButton", "profButton", "mapButtons", "dungeonMap", "cinema", "cinemaEdges", "cinemaBars", "chat", "plates", "platerange", "vendor", "ahScan", "ahTip", "priceShare", "crafting", "fastLoot", "fastLootLoop", "fullBags", "fullBagsPlace", "fullBagsReagents", "fullBagsShards", "gameNav", "navPointer", "hintsInside", "editPointer", "navApply", "navEnchant", "navCraft", "navPost", "stickFlip", "questItem", "hideTalentTip", "chatPick", "voidMacro", "succubusMacro",
    "targetMenu", "diag", "healthstone", "fearMacro", "drainMacro", "itemProfessions", "gearUp", "gearWeights", "gearRole",
    "petWheel", "petWheelKey", "groundMarkers", "groundMarkersKey", "bestReward", "deTip", "ahButton", "flightButton", "repairButton", "leveling", "arrowArea", "zoom", "graphics", "sounds", "fishing", "fishSound" }
local function putSettings(from)
    local d = UF.DB()
    local onlyName, range = d.plates and d.plates.prevOnlyName, d.platerange and d.platerange.backup
    local zoom, graphics = d.zoom and d.zoom.own, d.graphics
    for _, k in ipairs(UF.SETTINGS) do d[k] = copyDeep(from[k]) end
    if zoom then d.zoom = d.zoom or {}; d.zoom.own = zoom end
    if graphics then      -- only the target frame rate is a setting
        local target = d.graphics and d.graphics.target
        d.graphics = graphics
        graphics.target = target
    end
    if onlyName ~= nil or d.plates then d.plates = d.plates or {}; d.plates.prevOnlyName = onlyName end
    if range or d.platerange then d.platerange = d.platerange or {}; d.platerange.backup = range or {} end
end
function UF.resetSettings()
    local d, old = UF.DB(), {}
    for _, k in ipairs(UF.SETTINGS) do old[k] = copyDeep(d[k]) end
    putSettings(UF.SEED)
    d.beforeReset = old
end
function UF.canUndoReset() return UF.DB().beforeReset ~= nil end
function UF.undoReset()
    local d = UF.DB()
    if not d.beforeReset then return false end
    putSettings(d.beforeReset)
    d.beforeReset = nil
    return true
end
-- The game's own /reload, for a button: typing it with a controller is slow.
function UF.reload()
    if InCombatLockdown() then UF.say("Not in combat: wait until the fight is over."); return false end
    local ok = UF.try("Reload", ReloadUI)
    if not ok then UF.say("The game did not reload. Type /reload in the chat.") end
    return ok
end

-- The version in the TOC, so what is installed can be told at a glance.
function UF.getVersion()
    local ok, v = pcall(function() return C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("Ubermoc-Forever", "Version") end)
    return (ok and v) or "?"
end
-- The title of the options window: the name with the version that is loaded, so it shows on every page.
function UF.windowTitle()
    local v = UF.getVersion()
    return v == "?" and UF.title or (UF.title .. " " .. v)
end

function UF.guid()
    return UnitGUID and UnitGUID("player") or nil
end

-- Things other files want to run once the game has loaded everything.
local loginJobs = {}
function UF.OnLogin(fn) loginJobs[#loginJobs + 1] = fn end

----------------------------------------------------------------------
-- Self-check
----------------------------------------------------------------------
UF.checks = {}
local function check(name, ok, detail)
    UF.checks[#UF.checks + 1] = { name = name, ok = ok and true or false, detail = detail }
end
UF.check = check

local function atlasExists(name)
    if not (C_Texture and C_Texture.GetAtlasInfo) then return nil end
    local ok, info = pcall(C_Texture.GetAtlasInfo, name)
    if not ok then return nil end
    return info ~= nil
end

local startErrors = {}      -- a module that failed at login: kept here, the self-check below wipes and refills its list
function UF.runChecks()
    wipe(UF.checks)
    for _, e in ipairs(startErrors) do check("Error while starting", false, e) end
    check("Gamepad API (C_GamePad)", C_GamePad ~= nil)
    check("Gamepad device list", C_GamePad ~= nil and C_GamePad.GetAllDeviceIDs ~= nil)
    for _, a in ipairs({ "Gamepad_Ltr_A_64", "Gamepad_Shp_Cross_64", "Gamepad_Rev_B_64", "Gamepad_Gen_Paddle1_64", "gamepad-footer-slot-bg", "gamepad-footer-slot-frameneutral",
        "UI-Frame-DiamondMetal-CornerTopLeft", "_UI-Frame-DiamondMetal-Header-Tile", "Options_List_Active", "Options_List_Hover", "Options_ListExpand_Left",
        "Options_HorizontalDivider", "checkbox-minimal", "checkmark-minimal", "Minimal_SliderBar_Button_Right" }) do
        local e = atlasExists(a)
        check("Game art: " .. a, e == true, e == nil and "atlas lookup not available" or nil)
    end
    check("Game button text (KEY_PAD1_LTR)", type(_G.KEY_PAD1_LTR) == "string")
    check("Game menu (GameMenuFrame)", GameMenuFrame ~= nil and GameMenuFrame.InitButtons ~= nil)
    check("Game menu buttons (buttonPool)", GameMenuFrame ~= nil and GameMenuFrame.buttonPool ~= nil)
    check("Key binding list", GetNumBindings ~= nil and (GetNumBindings() or 0) > 0)
    check("Popup dialogs (StaticPopupDialogs)", StaticPopupDialogs ~= nil)
    check("Gamepad cursor helper", CanAutoSetGamePadCursorControl ~= nil and SetGamePadCursorControl ~= nil)
    local okC, v = pcall(GetCVar, "GamePadEnable")
    check("Setting GamePadEnable", okC and v ~= nil)
    check("Setting GamePadEmulateShift", (pcall(GetCVar, "GamePadEmulateShift")) and GetCVar("GamePadEmulateShift") ~= nil)
    local bad = 0
    for _, c in ipairs(UF.checks) do if not c.ok then bad = bad + 1 end end
    UF.checksFailed = bad
    return bad
end

function UF.reportChecks()
    UF.runChecks()
    UF.say("Version " .. UF.getVersion())
    UF.say("Controller the game reports: " .. tostring(UF.deviceName or "none") .. " (read as " .. tostring(UF.detected or "none") .. ")")
    -- the game's own controller settings and what Start does on each layer, as the game has them right now
    local function cv(n) local ok, v = pcall(GetCVar, n); return ok and tostring(v) or "?" end
    UF.say("Shift = " .. cv("GamePadEmulateShift") .. ", Ctrl = " .. cv("GamePadEmulateCtrl") .. ", Alt = " .. cv("GamePadEmulateAlt") .. ", Escape = " .. cv("GamePadEmulateEsc") .. ", cursor clicks = " .. cv("GamePadCursorLeftClick") .. " / " .. cv("GamePadCursorRightClick"))
    if GetBindingAction then
        local parts = {}
        for _, layerPrefix in ipairs({ "", "SHIFT-", "CTRL-", "CTRL-SHIFT-" }) do
            local a = GetBindingAction(layerPrefix .. "PADFORWARD")
            parts[#parts + 1] = (layerPrefix == "" and "Start" or (layerPrefix .. "Start")) .. " = " .. ((a and a ~= "") and a or "(nothing)")
        end
        UF.say(table.concat(parts, ", "))
    end
    for _, c in ipairs(UF.checks) do
        UF.say((c.ok and "|cff44ff44ok|r  " or "|cffff4444MISSING|r  ") .. c.name .. (c.detail and (" (" .. c.detail .. ")") or ""))
    end
    UF.say(UF.checksFailed == 0 and "Every check passed." or (UF.checksFailed .. " check(s) failed."))
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
    UF.DB()
    for _, fn in ipairs(loginJobs) do
        local ok, err = pcall(fn)
        if not ok then
            startErrors[#startErrors + 1] = tostring(err)
            UF.fail("Error while starting", err)      -- /ubf errors and the load log see it too
        end
    end
    C_Timer.After(2, function()
        local bad = UF.runChecks()
        if bad > 0 then
            UF.say((#startErrors > 0 and (#startErrors .. " part(s) of the addon did not start. ") or (bad .. " game feature(s) it needs were not found. "))
                .. "Open the game menu > Ubermoc Forever and press Checks.")
        end
    end)
end)


-- What each load did, kept in the saved settings (DB.loadLog, the last 8): a cold login and a /reload can behave differently (the
-- game's own windows, the controller list and other addons are not all ready at a cold login), and "I have to /reload to get it"
-- needs evidence from both. Ten seconds after the world is entered it notes: which kind of load, the version the game read from
-- the TOC, whether the controller was seen, how many start-up checks failed, and every error UF.try caught. `/ubf loads` prints it.
local loadEv = CreateFrame("Frame")
loadEv:RegisterEvent("PLAYER_ENTERING_WORLD")
loadEv:SetScript("OnEvent", function(_, _, isInitialLogin, isReloadingUi)
    if not (isInitialLogin or isReloadingUi) then return end
    local kind = isInitialLogin and "cold login" or "reload"
    C_Timer.After(10, function()
        UF.try("Core.loadLog", function()
            local db = UF.DB()
            db.loadLog = db.loadLog or {}
            local f, order = UF.failures()
            local errs = {}
            for _, label in ipairs(order) do errs[#errs + 1] = label .. " (" .. f[label].n .. "x): " .. f[label].err end
            db.loadLog[#db.loadLog + 1] = {
                kind = kind, version = UF.getVersion(), at = time and time() or 0,
                controller = tostring(UF.deviceName or "none"), read_as = tostring(UF.detected or "none"),
                checksFailed = UF.checksFailed or 0, errors = errs,
            }
            while #db.loadLog > 8 do table.remove(db.loadLog, 1) end
        end)
    end)
end)
function UF.reportLoads()
    local log = UF.DB().loadLog
    if not log or #log == 0 then UF.say("No loads recorded yet."); return end
    for _, e in ipairs(log) do
        UF.say(e.kind .. ", version " .. tostring(e.version) .. ", controller " .. tostring(e.controller) .. " (" .. tostring(e.read_as) .. "), "
            .. tostring(e.checksFailed) .. " check(s) failed, " .. #(e.errors or {}) .. " error(s)")
    end
end

SLASH_UBERMOCFOREVER1 = "/ubf"
SlashCmdList["UBERMOCFOREVER"] = function(msg)
    msg = (msg or ""):lower()
    if msg == "check" or msg == "checks" then
        UF.reportChecks()
    elseif msg == "nav off" or msg == "nav on" then
        UF.DB().gameNav = (msg == "nav on")
        UF.say("Moving around the game's windows with the controller is " .. (msg == "nav on" and "on." or "off."))
    elseif msg == "scan" or msg:match("^scan ") then
        if UF.scan then UF.scan(msg:match("^scan%s+(.*)$")) end
    elseif msg == "stick flip" then
        UF.DB().stickFlip = not UF.DB().stickFlip
        UF.say("Right stick scrolling is now " .. (UF.DB().stickFlip and "reversed." or "the normal way (up scrolls up)."))
    elseif msg == "cinema on" or msg == "cinema off" then
        UF.DB().cinema = (msg == "cinema on")
        if msg == "cinema off" and UF.Cinematic then UF.Cinematic.stopNow() end
        if UF.DialogButtons then UF.DialogButtons.refresh() end
        UF.say("The cinematic camera while talking to an NPC is " .. (msg == "cinema on" and "on." or "off."))
    elseif msg == "targetmenu on" or msg == "targetmenu off" then
        if UF.TargetMenu then UF.TargetMenu.set(msg == "targetmenu on") end
        UF.say("Interact on a target you cannot interact with opens its menu: " .. (msg == "targetmenu on" and "on." or "off."))
    elseif msg == "targetmenu" then
        if UF.TargetMenu then UF.TargetMenu.report() end
    elseif msg == "bars" then
        if UF.GamepadBar then UF.GamepadBar.report() end
    elseif msg == "bars hold" then
        -- the report in 6 seconds: time to hold both modifier buttons on the controller
        UF.say("Hold the modifiers now: the bars report comes in 6 seconds.")
        C_Timer.After(6, function() if UF.GamepadBar then UF.GamepadBar.report() end end)
    elseif msg == "fade" then
        if UF.Fade then UF.Fade.report() end
    elseif msg == "dialog" then
        if UF.GameNav and UF.GameNav.dialogReport then UF.GameNav.dialogReport() end
    elseif msg == "item" then
        if UF.ItemMenu and UF.GameNav then UF.ItemMenu.report(UF.GameNav.focusFrame()) end
    elseif msg == "x" then
        -- what X would do on the highlighted node, and what stands in the way: this is the state the legend uses too
        if UF.GameNav and UF.GameNav.xReport then UF.GameNav.xReport() end
    elseif msg == "errors" then
        UF.reportErrors()
    elseif msg == "docks" or msg == "taxi" or msg == "maps" or msg == "entrances" then
        if UF.NavScan then UF.NavScan.start(msg) end
    elseif msg == "scans clear" then
        local d = UF.DB()
        local had = d.navData ~= nil
        d.navData = nil
        UF.say(had and "The navigation scans are removed from the saved settings (they are written down in the research notes). Type /reload to save that." or "There are no navigation scans saved.")
    elseif msg == "scans" or msg == "scans stop" then
        if UF.NavScan then UF.NavScan.status(msg == "scans stop") end
    elseif msg == "combat" then
        if UF.Diag then UF.Diag.report() end
    elseif msg == "flightpaths" then
        if UF.FlightPaths then UF.FlightPaths.report() end
    elseif msg == "flightpaths show" then
        if UF.FlightPaths then UF.FlightPaths.unhideAll(); UF.say("All the flight path pins you had hidden are back.") end
    elseif msg == "learned" then
        if UF.Trail then UF.Trail.report() end
    elseif msg == "guide" then
        if UF.QuestGuide then UF.QuestGuide.report() else UF.say("The quest guide is not loaded.") end
    elseif msg == "route" then
        if UF.Leveling then UF.Leveling.report() end
    elseif msg == "arrow" then
        if UF.QuestArrow and UF.QuestArrow.report then UF.QuestArrow.report() end
    elseif msg == "loads" then
        UF.reportLoads()
    elseif msg == "tabs" then
        if UF.GameNav then UF.GameNav.report() end
    elseif UF.ToggleOptions then
        UF.ToggleOptions()
    end
end

-- Settings that step through values: A (or a left click) goes forward, X (or a right click) goes back; both wrap around.
function UF.stepRange(v, lo, hi, dir)
    v = (tonumber(v) or lo) + (dir or 1)
    if v > hi then return lo elseif v < lo then return hi end
    return v
end
function UF.stepIndex(i, n, dir) return (((i or 1) - 1 + (dir or 1)) % n) + 1 end
-- A button that steps a setting: step(dir) is called with 1 or -1, then after(). Nav (Options.lua) presses b.ufBack on X.
function UF.cycleButton(b, step, after)
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    b.ufBack = function() step(-1); if after then after() end end
    b:SetScript("OnClick", function(_, button) step(button == "RightButton" and -1 or 1); if after then after() end end)
end

-- Yellow belongs to one place only: the active keybind layer button in the options window (Options.lua), so the layer you
-- are binding is obvious when the bumpers (L1/R1) switch it - the size change alone was too subtle.
UF.KEYBIND_GLOW = { 1, 0.82, 0.12, 1 }
-- Everywhere else the highlight is the game's own button art (ButtonHilight-Square, added to what is underneath) with the
-- warm tint it had before 1.3.116. Nav.lua uses no tint at all: its buttons keep the game's own gold LockHighlight.
UF.HIGHLIGHT = { glow = { 1, 0.9, 0.55, 1 }, wash = { 1, 0.85, 0.4, 0.22 } }
function UF.tintHighlight(frame)
    local h = UF.HIGHLIGHT
    local glow = frame:CreateTexture(nil, "OVERLAY")
    glow:SetAllPoints(frame)
    glow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(h.glow[1], h.glow[2], h.glow[3], h.glow[4])
    local wash = frame:CreateTexture(nil, "ARTWORK")
    wash:SetAllPoints(frame)
    wash:SetColorTexture(h.wash[1], h.wash[2], h.wash[3], h.wash[4])
    wash:SetBlendMode("ADD")
    return glow, wash
end

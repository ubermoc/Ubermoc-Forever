----------------------------------------------------------------------
-- Ubermoc Forever: how far the camera zooms out (UF.Zoom)
--
-- The game keeps the limit in the CVar cameraDistanceMaxZoomFactor: 1 is 15 yards and Forever's default, and the slider in the game's
-- own Settings ends at 2 (Blizzard_SettingsDefinitions_Frame/Camelot/ControlsOverrides.lua). The CVar takes more than the slider offers
-- (ForeverPlusPlus, Locales/enUS/Tools.lua: "Options stops at 2.0; this can go further"). Where the game itself stops in Forever is not
-- known: Classic takes 4 and stops at 50 yards, Retail takes 2.6 and stops at 39 (warcraft.wiki.gg, CVar_cameraDistanceMaxZoomFactor).
-- So the value is read back after it is written, and a smaller one is tried when the game did not take it.
-- This only moves the limit: the camera stays where it is until you zoom out.
----------------------------------------------------------------------
local _, UF = ...
local Z = {}
UF.Zoom = Z

Z.CVAR = "cameraDistanceMaxZoomFactor"
Z.SLIDER = 2                       -- the end of the game's own slider
Z.STEPS = { { to = 0, name = "The game's own" }, { to = 2, name = "2 times as far" }, { to = 3, name = "3 times as far" }, { to = 4, name = "As far as it goes" } }
Z.TRY = { 4, 3.4, 3, 2.6, 2 }      -- what is tried in turn, never more than what is chosen

local function read()
    local ok, v = pcall(GetCVar, Z.CVAR)
    if not ok or (issecretvalue and issecretvalue(v)) then return nil end
    return tonumber(v)
end

local function db()
    local d = UF.DB()
    d.zoom = d.zoom or {}
    if d.zoom.to == nil then d.zoom.to = 4 end
    return d.zoom
end

local function at()
    local to = db().to
    for i, s in ipairs(Z.STEPS) do if s.to == to then return i end end
    return #Z.STEPS
end
function Z.name() return Z.STEPS[at()].name end

function Z.sync()
    local d, now = db(), read()
    if not now then return end                       -- the game has no such setting: nothing is written
    if d.to == 0 then                                -- the player's own limit back
        if d.own then pcall(SetCVar, Z.CVAR, tostring(d.own)); d.own = nil end
        return
    end
    -- the player's own, once. More than the slider gives is what this file wrote before the settings were reset: the default then
    if not d.own then d.own = now <= Z.SLIDER and now or 1 end
    for _, v in ipairs(Z.TRY) do
        if v <= d.to then
            if math.abs(now - v) < 0.05 then return end
            pcall(SetCVar, Z.CVAR, tostring(v))
            now = read() or now
            if now >= v - 0.05 then return end
        end
    end
end

function Z.next(dir)
    db().to = Z.STEPS[UF.stepIndex(at(), #Z.STEPS, dir)].to
    Z.sync()
end

local f = CreateFrame("Frame")
Z._frame = f       -- for the offline test
f:RegisterEvent("PLAYER_ENTERING_WORLD")             -- the game puts its own settings in place before this
f:SetScript("OnEvent", function() UF.try("Zoom.sync", Z.sync) end)

----------------------------------------------------------------------
-- Find my best graphics (UF.Graphics): one press measures what each graphics setting costs on this computer, at this spot, and keeps the
-- best picture that holds the frame rate you chose. Then nothing changes any more by itself. (In this file because a new one would need a full restart of the game.)
--
-- The settings are the game's own quality CVars (Blizzard_SettingsDefinitions_Shared/Graphics.lua and Mainline/GraphicsOverrides.lua); they carry
-- the flag Apply only, so no restart of the graphics. Each level is set alone, the rest at a middle level, and the frame time is measured against
-- that middle level just before and after (weather and people passing by change it slowly). What looks good cannot be measured: `worth` is our own
-- ranking of what you notice: where speed is needed, the step that gives the most speed for the least worth goes first. Left alone: what shows
-- spells and warnings on the ground (nothing of it is on the screen while you stand still), textures (memory, not speed), and the render scale and vertical sync.
----------------------------------------------------------------------
local X = {}
UF.Graphics = X

X.SETTLE, X.SAMPLE = 1.2, 2.2      -- seconds: let the picture settle, then measure
X.TARGETS = { 30, 40, 45, 50, 60, 75, 90, 100, 120, 144, 165 }
local QUALITY = { "Low", "Fair", "Medium", "High", "Ultra" }
local OFFLOW = { "Off", "Low", "Medium", "High" }
local OF10 = { "3 of 10", "5 of 10", "7 of 10", "10 of 10" }
-- at: the levels tried, worth: how much each is worth to the eye, mid: which of them the others are measured with
X.LIST = {
    { cvar = "graphicsShadowQuality", name = "Shadows", at = { 0, 1, 2, 3, 4 }, say = QUALITY, worth = { 0, 6, 10, 12.5, 14 }, mid = 4 },
    { cvar = "graphicsLightMode", name = "Lighting", at = { 0, 1, 2, 3 }, say = { "Fair", "Medium", "High", "Ultra" }, worth = { 0, 3, 6, 7 }, mid = 3 },
    { cvar = "graphicsComputeEffects", name = "Compute effects", at = { 0, 1, 2, 3 }, say = QUALITY, worth = { 0, 2, 4, 5.5 }, mid = 4 },
    { cvar = "graphicsSSAO", name = "Ambient shading", at = { 0, 1, 2, 3 }, say = OFFLOW, worth = { 0, 3, 4.5, 5.5 }, mid = 3 },
    { cvar = "graphicsDepthEffects", name = "Depth effects", at = { 0, 1, 2, 3 }, say = OFFLOW, worth = { 0, 1.5, 2.5, 3 }, mid = 3 },
    { cvar = "graphicsLiquidDetail", name = "Water", at = { 0, 1, 2, 3 }, say = QUALITY, worth = { 0, 3, 5, 6 }, mid = 3 },
    { cvar = "graphicsPBRLiquidDetail", name = "New water", at = { 0, 1 }, say = { "Low", "High" }, worth = { 0, 2 }, mid = 2 },
    { cvar = "graphicsViewDistance", name = "View distance", at = { 2, 4, 6, 9 }, say = OF10, worth = { 0, 4, 7, 9 }, mid = 3 },
    { cvar = "graphicsEnvironmentDetail", name = "Environment detail", at = { 2, 4, 6, 9 }, say = OF10, worth = { 0, 3, 5, 6.5 }, mid = 3 },
    { cvar = "graphicsGroundClutter", name = "Grass", at = { 2, 4, 6, 9 }, say = OF10, worth = { 0, 2, 3.5, 4 }, mid = 3 },
}
-- the game's own limits on the frame rate hide what a setting costs: off while measuring
X.CAPS = { "useMaxFPS", "useTargetFPS" }

local function cvar(name)
    local ok, v = pcall(GetCVar, name)
    if not ok or v == nil or (issecretvalue and issecretvalue(v)) then return nil end
    return tostring(v)
end
local function put(values) for k, v in pairs(values) do if cvar(k) ~= v then pcall(SetCVar, k, v) end end end
local function same(a, b) for k, v in pairs(a) do if tonumber(b[k]) ~= tonumber(v) then return false end end return true end
local function store() local d = UF.DB(); d.graphics = d.graphics or {}; return d.graphics end

-- the frame rate it aims for
function X.target() return store().target or 60 end
function X.targetName() return X.target() .. " per second" end
function X.nextTarget(dir)
    local at = 5
    for i, v in ipairs(X.TARGETS) do if v == X.target() then at = i end end
    store().target = X.TARGETS[UF.stepIndex(at, #X.TARGETS, dir)]
end

-- the settings this game has, each with the levels it supports here
local function usable()
    local out = {}
    for _, s in ipairs(X.LIST) do
        if cvar(s.cvar) then
            local n = { cvar = s.cvar, name = s.name, all = s, at = {}, say = {}, worth = {}, cost = {} }
            for i, v in ipairs(s.at) do
                local ok, err = pcall(IsGraphicsSettingValueSupported or function() end, s.cvar, v, false)
                if not (ok and err and err ~= 0) then
                    local k = #n.at + 1
                    n.at[k], n.say[k], n.worth[k] = v, s.say[i], s.worth[i]
                    if i <= s.mid then n.mid = k end
                end
            end
            if #n.at > 1 then n.mid = n.mid or 1; out[#out + 1] = n end
        end
    end
    return out
end
local function levelName(s, v)
    v = tonumber(v)
    for i, at in ipairs(s.all.at) do if at == v then return s.all.say[i] end end
    if s.all.say == OF10 then return ((v or 0) + 1) .. " of 10" end
    return s.cvar == "graphicsShadowQuality" and "Ultra High" or "Ultra"
end

-- Which level of each setting: all of them at their best, and then down, one step at a time, until the frame rate holds.
function X.choose(list)
    for _, s in ipairs(list) do
        for i = 2, #s.at do s.cost[i] = math.max(s.cost[i], s.cost[i - 1]) end       -- a higher level is never cheaper: that is the measuring
        s.pick = #s.at
    end
end
function X.predict(list, base)
    local t = base
    for _, s in ipairs(list) do t = t + base * (s.cost[s.pick] - s.cost[s.mid]) / 100 end
    return t
end
-- The step down that gives the most speed for what it is worth. blind: nothing measured helps any more and it is nearly there, so the one that is missed least, down to the middle level.
function X.lower(list, blind)
    local best, ratio
    for _, s in ipairs(list) do
        if s.pick > (blind and s.mid or 1) then
            local gain, worth = s.cost[s.pick] - s.cost[s.pick - 1], s.worth[s.pick] - s.worth[s.pick - 1]
            local r = blind and worth or worth / math.max(gain, 0.01)
            if (blind or gain > 0.5) and (not ratio or r < ratio) then best, ratio = s, r end
        end
    end
    if best then best.pick = best.pick - 1 end
    return best ~= nil
end

-- What has to be measured, in order: as it was, then for each setting the middle, its other levels, and the middle again.
local function plan(list)
    local steps = { { before = true } }
    for _, s in ipairs(list) do
        steps[#steps + 1] = { mid = true }
        for i = 1, #s.at do if i ~= s.mid then steps[#steps + 1] = { s = s, i = i } end end
    end
    steps[#steps + 1] = { mid = true }
    return steps
end

function X.minutes()
    return math.max(1, math.ceil((#plan(usable()) + 2) * (X.SETTLE + X.SAMPLE) / 60))
end

local function say(text)
    local fs = X.popup and X.popup.GetTextFontString and X.popup:GetTextFontString()
    if fs then fs:SetText(text) end
end
local function progress()
    local r = X.run
    local done = math.floor(100 * (r.n - 1) / (#r.steps + 2))
    say(("Finding your best graphics: %d%%\n\n%s"):format(math.min(done, 99), r.moving and "Stand still, please. It waits for you." or "Stand still, and leave the camera alone."))
end

local function setStep(step)
    local r = X.run
    if step.before then put(r.own)
    else
        local v = {}
        for _, s in ipairs(r.list) do v[s.cvar] = tostring(s.at[step.pick and s.pick or (step.s == s and step.i) or s.mid]) end
        put(v)
    end
    for _, c in ipairs(X.CAPS) do if cvar(c) then pcall(SetCVar, c, "0") end end
    r.at, r.frames, r.total, r.step = 0, {}, 0, step
    progress()
end

-- Everything back to how it was before the test, and the test over.
function X.stop(why)
    local r = X.run
    if not r then return end
    X.run = nil
    X.frame:SetScript("OnUpdate", nil)
    put(r.own); put(r.caps)
    store().testing = nil
    if StaticPopup_Hide then StaticPopup_Hide("UBERMOCFOREVER_GRAPHICSRUN") end
    if why then UF.say(why .. " Your graphics are back to how they were.") end
end

local function finish(time)
    local r = X.run
    local d, new, lines = store(), {}, {}
    for _, s in ipairs(r.list) do
        new[s.cvar] = tostring(s.at[s.pick])
        if tonumber(r.own[s.cvar]) ~= s.at[s.pick] then lines[#lines + 1] = ("%s: %s, was %s"):format(s.name, s.say[s.pick], levelName(s, r.own[s.cvar])) end
    end
    X.run = nil
    X.frame:SetScript("OnUpdate", nil)
    put(r.caps)
    -- run twice in a row: what can be put back stays what you had before the first
    if not (d.own and d.new and same(d.new, r.own)) then d.own = r.own end
    d.new, d.testing = new, nil
    d.fps = { math.floor(1 / r.before + 0.5), math.floor(1 / time + 0.5) }
    if StaticPopup_Hide then StaticPopup_Hide("UBERMOCFOREVER_GRAPHICSRUN") end
    local text = ("Frames per second here: %d, was %d."):format(d.fps[2], d.fps[1])
    if r.held then text = text .. "\n" .. ("Something other than the graphics holds it at about %d here, like vertical sync or a limit in Steam."):format(math.floor(1 / r.quick + 0.5))
    elseif time > r.goal * 1.05 then text = text .. "\n" .. ("%d is not possible here: this is as close as it gets."):format(X.target()) end
    text = text .. "\n\n" .. (#lines > 0 and table.concat(lines, "\n") or "Your settings were already the best ones.")
    if r.slowest > r.fastest * 1.15 then text = text .. "\n\nA lot changed around you while it was measuring. Somewhere quieter it is more exact." end
    X.result = text
    local function show() StaticPopup_Show("UBERMOCFOREVER_GRAPHICSDONE", text) end
    if C_Timer then C_Timer.After(0, show) else show() end
end

-- One level measured: the middle of its frames, without the slowest ones (a hitch is not the setting).
local function average(frames)
    table.sort(frames)
    local n, sum = math.max(1, math.floor(#frames * 0.95)), 0
    for i = 1, n do sum = sum + frames[i] end
    return sum / n
end
local function measured(time)
    local r, step = X.run, X.run.step
    r.quick, r.slow = math.min(r.quick or time, time), math.max(r.slow or time, time)
    if step.before then r.before = time
    elseif step.mid then
        r.slowest, r.fastest = math.max(r.slowest or time, time), math.min(r.fastest or time, time)
        r.mids[#r.mids + 1] = time
        for _, w in ipairs(r.wait) do                        -- the setting between the two middles
            local mid = (r.mids[#r.mids - 1] + time) / 2
            w.s.cost[w.i], w.s.cost[w.s.mid] = 100 * (w.time - mid) / mid, 0
        end
        r.wait = {}
    elseif step.s then r.wait[#r.wait + 1] = { s = step.s, i = step.i, time = time }
    end
    r.n = r.n + 1
    if r.steps[r.n] then setStep(r.steps[r.n]); return end
    if not step.pick then
        local base = 0
        for _, t in ipairs(r.mids) do base = base + t / #r.mids end
        X.choose(r.list)
        -- every level ran the same, and slower than asked: it is not the graphics that are slow, and giving them up would help nothing
        if r.quick > r.goal and r.slow < r.quick * 1.04 then r.held, r.goal = true, r.quick * 1.02 end
        while X.predict(r.list, base) > r.goal * 0.98 and X.lower(r.list) do end
        setStep({ pick = true })
    elseif time > r.goal * 1.02 and r.tries < 10 and (X.lower(r.list) or time < r.goal * 1.08 and X.lower(r.list, true)) then
        r.tries = r.tries + 1
        setStep({ pick = true })
    else finish(time) end
end

local function moving()
    if not GetUnitSpeed then return false end
    local v = GetUnitSpeed("player")
    return not (issecretvalue and issecretvalue(v)) and (tonumber(v) or 0) > 0
end
function X.tick(dt)
    local r = X.run
    if not r then return end
    if InCombatLockdown() then X.stop("The graphics test stopped: you are in a fight."); return end
    if moving() then
        r.away = r.away + dt
        if r.away > 20 then X.stop("The graphics test stopped: it only works while you stand still."); return end
        if not r.moving then r.moving = true; progress() end
        r.at, r.frames = 0, {}
        return
    elseif r.moving then r.moving = false; progress() end
    r.at = r.at + dt
    if r.at < X.SETTLE then return end
    r.frames[#r.frames + 1] = dt
    if r.at >= X.SETTLE + X.SAMPLE and #r.frames >= 10 then measured(average(r.frames)) end
end

function X.why()
    if X.run then return "It is running already." end
    if InCombatLockdown() then return "Not in a fight." end
    local inside, kind = false, nil
    if IsInInstance then inside, kind = IsInInstance() end
    if inside and (kind == "raid" or kind == "pvp" or kind == "arena") then return "Not in a raid or a battleground: the game has settings of their own for those." end
    if #usable() == 0 then return "This game has none of the settings it knows." end
end
function X.start()
    local why = X.why()
    if why then UF.say(why); return false end
    local own, caps, list = {}, {}, usable()
    for _, s in ipairs(list) do own[s.cvar] = cvar(s.cvar) end
    for _, c in ipairs(X.CAPS) do caps[c] = cvar(c) end
    X.run = { list = list, own = own, caps = caps, steps = plan(list), n = 1, mids = {}, wait = {}, tries = 0, away = 0, goal = 1 / X.target() }
    store().testing = { own = own, caps = caps }             -- for the next login, should the game end in the middle of it
    StaticPopup_Show("UBERMOCFOREVER_GRAPHICSRUN")
    setStep(X.run.steps[1])
    X.frame:SetScript("OnUpdate", function(_, dt) UF.try("Graphics.tick", X.tick, dt) end)
    return true
end
function X.ask()
    local why = X.why()
    if why then UF.say(why); return end
    if _G.UbermocForeverOptions then _G.UbermocForeverOptions:Hide() end
    StaticPopup_Show("UBERMOCFOREVER_GRAPHICS", X.target(), X.minutes())
end

function X.canUndo() return store().own ~= nil and not X.run end
function X.undo()
    local d = store()
    if not X.canUndo() then return false end
    put(d.own)
    d.own, d.new, d.fps, X.result = nil, nil, nil, nil
    return true
end

X.frame = CreateFrame("Frame")
X.frame:RegisterEvent("PLAYER_ENTERING_WORLD")
X.frame:RegisterEvent("PLAYER_LOGOUT")
X.frame:SetScript("OnEvent", function()
    if X.run then X.stop("The graphics test stopped.") end
    local t = store().testing
    if t then put(t.own); put(t.caps); store().testing = nil end
end)

local function later(f) if C_Timer then C_Timer.After(0, f) else f() end end
local function popup(t)
    t.OnShow = t.OnShow or function(self) UF.Nav.TakePopup(self) end
    t.OnHide = t.OnHide or function(self) UF.Nav.ReleasePopup(self) end
    t.timeout, t.whileDead, t.hideOnEscape, t.preferredIndex = 0, 1, 1, 3
    return t
end
StaticPopupDialogs["UBERMOCFOREVER_GRAPHICS"] = popup({
    text = "Find the best graphics for %s frames per second?\n\nStand somewhere you often are, and stand still for about %s minutes. The picture changes while it measures.",
    button1 = "Start", button2 = CANCEL or "Cancel", OnAccept = function() later(X.start) end,
})
StaticPopupDialogs["UBERMOCFOREVER_GRAPHICSRUN"] = popup({
    text = "Finding your best graphics\n\nStand still, and leave the camera alone.", button1 = "Stop",      -- as high as it gets: the window is not measured again
    OnAccept = function() X.stop("You stopped the graphics test.") end,
    OnShow = function(self) X.popup = self; UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self); X.popup = nil; X.stop("You stopped the graphics test.") end,
})
StaticPopupDialogs["UBERMOCFOREVER_GRAPHICSDONE"] = popup({ text = "%s", button1 = "Keep", button2 = "Put back", OnCancel = function(_, _, reason) if reason == "clicked" then X.undo() end end })

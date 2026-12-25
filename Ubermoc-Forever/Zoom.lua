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

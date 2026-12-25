----------------------------------------------------------------------
-- Ubermoc Forever: first-run prompt
-- When a controller is found, once for each character, the game's own question window asks whether to set the
-- default controller binds. Answering No is remembered; the same choice stays in the game menu under Ubermoc Forever.
----------------------------------------------------------------------
local _, UF = ...

StaticPopupDialogs["UBERMOCFOREVER_DEFAULTS"] = {
    text = "Controller detected: %s.\n\nSet the default controller key binds? This replaces your current controller binds. You can change them any time in the game menu under Ubermoc Forever.",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        if UF.applyDefaults() then
            UF.say("Default controller binds set. Change them in the game menu under Ubermoc Forever.")
        end
    end,
    OnCancel = function()
        local g = UF.guid()
        if g then UF.DB().declined[g] = true end
    end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

-- The Xbox layout was set on what is a Steam Controller (it was not recognised at that moment): Shift and Ctrl are on the triggers and
-- R4 / R5 do nothing. Asked once for each character; No is remembered.
StaticPopupDialogs["UBERMOCFOREVER_STEAMFIX"] = {
    text = "This is a Steam Controller, but its binds were set for an Xbox one, so R4 and R5 do nothing.\n\nSet the Steam Controller binds (R4 = Shift, R5 = Ctrl)? This replaces your current controller binds. Undo is on the Binds page.",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        if UF.applyDefaults("steam") then UF.say("Steam Controller binds set: R4 is Shift, R5 is Ctrl.") end
        if UF.RefreshOptions then UF.RefreshOptions() end
    end,
    OnCancel = function()
        local g, d = UF.guid(), UF.DB()
        if g then d.steamFixNo = d.steamFixNo or {}; d.steamFixNo[g] = true end
    end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}
local fixShown = false
local function checkModifiers()
    if InCombatLockdown() then return end
    UF.watchSteamModifiers()
    local state = UF.steamModifierState()       -- also for a character that said No to the defaults: this is another question
    if state == "lost" then UF.restoreSteamModifiers(); return end
    local g, d = UF.guid(), UF.DB()
    if state ~= "wrong" or fixShown or (d.steamFixNo and d.steamFixNo[g]) then return end
    fixShown = true
    StaticPopup_Show("UBERMOCFOREVER_STEAMFIX")
end
UF.checkModifiers = checkModifiers

local shown = false
local function tryPrompt()
    checkModifiers()
    if shown then return end
    local g = UF.guid()
    if not g or not UF.detected then return end
    local d = UF.DB()
    if d.applied[g] or d.declined[g] then return end
    if InCombatLockdown() then return end
    if fixShown or (d.steamFixNo and d.steamFixNo[g]) then return end      -- one question about the binds is enough
    shown = true
    local set = UF.SETS[UF.activeSet()]
    StaticPopup_Show("UBERMOCFOREVER_DEFAULTS", set and set.name or "A")
end
UF.tryPrompt = tryPrompt

UF.OnDetect(function() C_Timer.After(1, tryPrompt) end)
UF.OnLogin(function()
    -- The game can take a moment to list its controllers after login.
    C_Timer.After(3, function() pcall(UF.detect); tryPrompt() end)
    C_Timer.After(10, function() pcall(UF.detect); tryPrompt() end)
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
UF.try("Prompt registers CVAR_UPDATE", ev.RegisterEvent, ev, "CVAR_UPDATE")      -- Shift or Ctrl put on another button while playing
ev:SetScript("OnEvent", function(_, event, name)
    if event == "CVAR_UPDATE" then
        name = type(name) == "string" and name:lower() or ""
        if name == "gamepademulateshift" or name == "gamepademulatectrl" then UF.watchSteamModifiers(true) end
        return
    end
    tryPrompt()
end)
UF._promptFrame = ev      -- for the offline test

----------------------------------------------------------------------
-- Gamepad layout: once for each character, when the layout is on, ask whether to move the micro menu, bags and XP bar now (they are
-- not moved by the layout itself; the game's Edit Mode does it).
----------------------------------------------------------------------
StaticPopupDialogs["UBERMOCFOREVER_MOVEPARTS"] = {
    text = "Gamepad layout is on. The micro menu, bags and experience bar stay where the game puts them.\n\nOpen the game's Edit Mode now to move them? You can do it any time with Move bars on the Bars and chat page.",
    button1 = YES,
    button2 = NO,
    OnAccept = function() if UF.GamepadBar and UF.GamepadBar.openEditMode then UF.GamepadBar.openEditMode() end end,
    -- Yes goes through the secure button (GamepadBar.lua): with A, and with the mouse
    OnShow = function(self)
        local B = UF.GamepadBar
        UF.Nav.TakePopup(self, { PAD1 = { B.EDIT_BUTTON, "LeftButton" } })
        self.ubfYes = self.GetButton1 and self:GetButton1()
        if self.ubfYes then B.watchEditMode(self.ubfYes, true) end
    end,
    OnHide = function(self)
        UF.Nav.ReleasePopup(self)
        if self.ubfYes then UF.GamepadBar.watchEditMode(self.ubfYes, false); self.ubfYes = nil end
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}
local function tryPartsPrompt()
    local g = UF.guid()
    if not g or InCombatLockdown() then return end
    local B = UF.GamepadBar
    if not (B and B.cfg and B.cfg().on) then return end
    local d = UF.DB()
    d.partsAsked = d.partsAsked or {}
    if d.partsAsked[g] then return end
    if StaticPopup_Visible and StaticPopup_Visible("UBERMOCFOREVER_DEFAULTS") then return end
    d.partsAsked[g] = true
    StaticPopup_Show("UBERMOCFOREVER_MOVEPARTS")
end
UF.tryPartsPrompt = tryPartsPrompt
UF.OnLogin(function() C_Timer.After(15, tryPartsPrompt) end)

----------------------------------------------------------------------
-- Gamepad layout: a layer's action bar is switched off in the game's Gameplay > Action Bars settings, so only our icons show when its modifiers are held
-- (GamepadBar.lua standIns). The layout switches the bars on itself (B.barsOn); this asks when that did not work.
-- The game's own question window offers to open that settings page (Settings.OpenToCategory(Settings.ACTION_BAR_CATEGORY_ID), the call the game's
-- Edit Mode makes itself, EditModeSystemTemplates.lua:1211), asks again next time on "Not now", never again on "Don't ask again". Nothing is changed by us.
----------------------------------------------------------------------
StaticPopupDialogs["UBERMOCFOREVER_BARSOFF"] = {
    text = "Gamepad layout: %s switched off in the game's settings, so only the icons show while you hold its modifiers, without cooldowns.\n\nOpen Gameplay > Action Bars now to switch it on?",
    button1 = "Open settings",
    button2 = "Not now",
    button3 = "Don't ask again",
    OnAccept = function()
        local id = _G.Settings and _G.Settings.ACTION_BAR_CATEGORY_ID
        if id and _G.Settings.OpenToCategory then
            if securecallfunction then securecallfunction(_G.Settings.OpenToCategory, id) else _G.Settings.OpenToCategory(id) end
        else
            UF.say("Open the game menu, Options, Gameplay, Action Bars.")
        end
    end,
    OnAlt = function()
        local g = UF.guid()
        if g then UF.DB().barsNever = UF.DB().barsNever or {}; UF.DB().barsNever[g] = true end
    end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}
local barsAsked = false
local function tryBarsPrompt()
    if barsAsked or InCombatLockdown() then return end
    local g = UF.guid()
    local B = UF.GamepadBar
    if not g or not (B and B.cfg and B.cfg().on and B.hiddenBars) then return end
    local d = UF.DB()
    if d.barsNever and d.barsNever[g] then return end
    local names = {}
    for _, i in ipairs(B.hiddenBars()) do
        if not B.barSetting(i) then names[#names + 1] = "action bar " .. i end
    end
    if #names == 0 then return end
    barsAsked = true
    StaticPopup_Show("UBERMOCFOREVER_BARSOFF", table.concat(names, " and ") .. (#names > 1 and " are" or " is"))
end
UF.tryBarsPrompt = tryBarsPrompt
UF.OnLogin(function() C_Timer.After(20, tryBarsPrompt) end)

----------------------------------------------------------------------
-- "You have unspent Talent points." (the author's request, 1.4.74). It is one of the game's help tips (HelpTip.lua: a pool of frames, each with its
-- text in frame.info; MainMenuBarMicroButtons.lua shows this one at the talent button). Closing it for the game would run the game's own
-- code from ours, so it is only made invisible and lets the mouse through. The frames are used again for other tips: every new tip
-- is looked at, and all but this one are put back.
----------------------------------------------------------------------
local TT = { hidden = {} }
UF.TalentTip = TT
function TT.on() return UF.DB().hideTalentTip ~= false end
local function show(f, visible)
    f:SetAlpha(visible and 1 or 0)
    if f.EnableMouse then f:EnableMouse(visible) end
    if f.CloseButton and f.CloseButton.EnableMouse then f.CloseButton:EnableMouse(visible) end
    TT.hidden[f] = not visible or nil
end
function TT.check()
    local tips, text = _G.HelpTip, _G.TALENT_MICRO_BUTTON_UNSPENT_TALENTS
    if not (tips and tips.framePool and tips.framePool.EnumerateActive and text) then return end
    for f in tips.framePool:EnumerateActive() do
        local hide = TT.on() and f.info and f.info.text == text or false
        if hide then show(f, false) elseif TT.hidden[f] then show(f, true) end
    end
end
function TT.toggle()
    local d = UF.DB()
    if TT.on() then d.hideTalentTip = false else d.hideTalentTip = nil end
    TT.check()
end
UF.OnLogin(function()
    if hooksecurefunc and _G.HelpTip and _G.HelpTip.Show then
        hooksecurefunc(_G.HelpTip, "Show", function() UF.try("Talent popup", TT.check) end)
    end
    UF.try("Talent popup", TT.check)
end)

----------------------------------------------------------------------
-- Ubermoc Forever: chat lines fade out by themselves.
-- Every line in every chat window fades a few seconds after it appears (the game's own per-line timers: SetFading,
-- SetTimeVisible, SetFadeDuration, see Blizzard_APIDocumentationGenerated/SimpleMessageFrameAPIDocumentation.lua; the game's own
-- value is 120 s, ChatFrameOverrides.lua). Starting values are the ones Ubermoc UI uses: 5 s visible, 3 s fade-out.
-- The player's own values are saved the first time and put back when this is turned off.
----------------------------------------------------------------------
local ADDON, UF = ...
local Ch = {}
UF.Chat = Ch

Ch.VISIBLE = { 1, 120 }   -- seconds a line stays before it starts to fade, one at a time
Ch.FADE = { 1, 10 }       -- seconds the fade-out takes

Ch.PARTS = { "chat", "chattabs", "chatedit", "chatbtns", "quickjoin" }   -- the parts of the chat (Fade.lua F.CHAT)

local function cfg()
    local d = UF.DB()
    d.chat = d.chat or {}
    local c = d.chat
    if c.on == nil then c.on = true end
    c.visible = c.visible or 5
    c.fade = c.fade or 3
    if c.reveal == nil then c.reveal = true end
    if c.auto == nil then   -- 1.3.57: every chat part can hide itself until used (the edit box setting of 1.3.56 moves over)
        c.auto = {}
        for _, k in ipairs(Ch.PARTS) do c.auto[k] = true end
        if c.editFade == false then c.auto.chatedit = false end
        c.editFade = nil
    end
    return c
end
Ch.cfg = cfg

local function frames()
    local out = {}
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local f = _G["ChatFrame" .. i]
        if f and f.SetTimeVisible then out[#out + 1] = f end
    end
    return out
end

function Ch.apply()
    local c = cfg()
    local d = UF.DB()
    d.chatBackup = d.chatBackup or {}
    for i, f in ipairs(frames()) do
        local key = f:GetName() or tostring(i)
        pcall(function()
            if c.on then
                if not d.chatBackup[key] then d.chatBackup[key] = { f:GetFading() and true or false, f:GetTimeVisible(), f:GetFadeDuration() } end
                f:SetFading(true)
                f:SetTimeVisible(c.visible)
                f:SetFadeDuration(c.fade)
            elseif d.chatBackup[key] then
                local o = d.chatBackup[key]
                f:SetFading(o[1]); f:SetTimeVisible(o[2]); f:SetFadeDuration(o[3])
                d.chatBackup[key] = nil
            end
        end)
    end
    if not c.on and next(d.chatBackup) == nil then d.chatBackup = nil end
end

function Ch.toggle() local c = cfg(); c.on = not c.on; Ch.apply() end
function Ch.nextVisible(dir) local c = cfg(); c.visible = UF.stepRange(c.visible, Ch.VISIBLE[1], Ch.VISIBLE[2], dir); Ch.apply() end
function Ch.nextFade(dir) local c = cfg(); c.fade = UF.stepRange(c.fade, Ch.FADE[1], Ch.FADE[2], dir); Ch.apply() end
function Ch.autoOn(key) return cfg().auto[key] and true or false end
function Ch.toggleAuto(key) local c = cfg(); c.auto[key] = not c.auto[key]; if UF.Fade then UF.Fade.evaluate() end end
function Ch.toggleReveal() local c = cfg(); c.reveal = not c.reveal end
function Ch.get(key) return cfg()[key] end
function Ch.visibleName() return cfg().visible .. " s" end
function Ch.fadeName() return cfg().fade .. " s" end

-- A new line reveals a chat window that is faded on the Fading page; the edit box in use keeps the chat and itself shown until the
-- message is sent (or given up), then they wait the same "visible" time and fade over the same fade-out time. Elements with no fading
-- setting are left alone. Source: ChatFrameUtil.ActivateChat/DeactivateChat set ACTIVE_CHAT_EDIT_BOX (Blizzard_ChatFrameBase/Shared/ChatFrameUtil.lua).
local SHOWN = { "chat" }   -- the tabs are not touched: they follow only their own setting on the Bars and chat page
local function onLine()
    local c = cfg()
    local F = UF.Fade
    -- "Reveal on message" alone decides. It used to need "Chat fade" (the lines' own timer) as well: with that off, a window that hides itself
    -- ("Fade by itself", on by default) stayed invisible and no message brought it back.
    if not (c.reveal and F) then return end
    for _, k in ipairs(SHOWN) do F.reveal(k, c.visible, c.fade) end
end
Ch.onLine = onLine
local hooked = {}
local function hookLines()
    for _, f in ipairs(frames()) do
        -- not the combat log (the game's own test is frame == ChatFrame2, IsCombatLog in FloatingChatFrame.lua): its lines kept chat open all fight
        if f.AddMessage and not hooked[f] and f ~= _G.ChatFrame2 then
            hooked[f] = true
            hooksecurefunc(f, "AddMessage", onLine)
        end
    end
end
Ch.hookLines = hookLines

local typing = false
function Ch.pollTyping()
    local F = UF.Fade
    if not F then return end
    local c = cfg()
    local now = ((c.on or next(c.auto) ~= nil) and _G.ACTIVE_CHAT_EDIT_BOX ~= nil) and true or false
    if now == typing then return end
    typing = now
    for _, k in ipairs(Ch.PARTS) do
        F.hold(k, now)
        if not now then F.reveal(k, c.visible, c.fade) end   -- done typing: wait, then fade
    end
end
local acc = 0
local drv = CreateFrame("Frame")
drv:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    if acc < 0.1 then return end
    acc = 0
    Ch.pollTyping()
end)

-- (the Bars and chat page of the options window sets all of this: Pages.lua)
-- A part with "Fade by itself" On is hidden (0) until the chat is used and has no value of its own for the situation that is on:
-- the chat window also shows on a new message (above), every part while you type (below), then waits and fades.
function Ch.registerAuto()
    for _, k in ipairs(Ch.PARTS) do
        UF.Fade.implicit[k] = function() return Ch.autoOn(k) and 0 or nil end
    end
end   -- Fade.lua loads after this file: called at login
-- The game builds and restyles its chat windows around login, so apply again a little later (as Ubermoc UI does).
UF.OnLogin(function()
    Ch.registerAuto()
    Ch.apply()
    hookLines()
    if C_Timer and C_Timer.After then C_Timer.After(1, function() Ch.apply(); hookLines() end); C_Timer.After(4, Ch.apply) end
end)

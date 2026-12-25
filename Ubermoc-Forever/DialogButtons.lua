----------------------------------------------------------------------
-- Ubermoc Forever: the controller buttons inside the quest and gossip windows.
-- The game's own Accept, Continue, Complete, Decline and Goodbye buttons keep their art, their text and their work. The picture of the controller
-- button that presses each one stands beside its text (the button grows a little to hold it), and what the other buttons do stands between them,
-- on the window's own bottom bar. Nothing hangs below the window.
--   * Everything is a child of the window: under UIParent it faded out with the rest of the screen during a talk, and was never seen (1.4.26).
--   * Sizes from the game: QuestFrame and GossipFrame are 338 wide, their buttons 22 high, 4 above the bottom and 6 from the sides
--     (Blizzard_UIPanels_Game/Mainline QuestFrame.xml, GossipFrame.xml).
-- Part of cinematic mode: /ubf cinema off gives the game's plain buttons and the legend under the window.
----------------------------------------------------------------------
local ADDON, UF = ...
local D = {}
UF.DialogButtons = D

local ICON = 18
local overlays = {}   -- real button -> its picture
local ACCEPT = { QuestFrameAcceptButton = true, QuestFrameCompleteQuestButton = true, QuestFrameCompleteButton = true }

function D.enabled() return UF.DB().cinema ~= false end   -- part of cinematic mode

local function shown(f) return f and f.IsShown and f:IsShown() end

local function overlayFor(b)
    local o = overlays[b]
    if o then return o end
    o = CreateFrame("Frame", nil, b)
    o:EnableMouse(false)
    o:SetFrameLevel((b:GetFrameLevel() or 1) + 5)
    o:SetSize(ICON, ICON)
    o.text = o:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    o.text:SetPoint("CENTER")
    o.width = b:GetWidth()
    o:Hide()
    overlays[b] = o
    return o
end

-- The picture and the button's own text side by side, in the middle of the button; and as the game had it.
local function dress(b, o, pad)
    o.text:SetText(UF.legendGlyph(pad, ICON))
    if o:IsShown() then return end
    local fs = b.GetFontString and b:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("CENTER", b, "CENTER", ICON / 2 + 1, 0)
        o:ClearAllPoints()
        o:SetPoint("RIGHT", fs, "LEFT", -3, 0)
        b:SetWidth(math.max(o.width, (fs:GetStringWidth() or 0) + ICON + 26))
    else
        o:SetPoint("LEFT", b, "LEFT", 4, 0)
    end
    o:Show()
end
local function undress(b, o)
    if not o:IsShown() then return end
    o:Hide()
    local fs = b.GetFontString and b:GetFontString()
    if fs then fs:ClearAllPoints(); fs:SetPoint("CENTER", b, "CENTER", 0, 0) end
    b:SetWidth(o.width)
end

-- Which real button carries which controller button right now: A only where A presses it (not while a reward is highlighted).
local function plan()
    local out = {}
    local G = UF.GameNav
    if not G then return out end
    local q, g = _G.QuestFrame, _G.GossipFrame
    if shown(q) then
        local at = G.focusFrame and G.focusFrame()
        local a = G.direct or (at and G.pressFor(at)) or at
        local an = a and a.GetName and a:GetName()
        if an and ACCEPT[an] then out[a] = "PAD1" end
        local b = G.dialogCloser and G.dialogCloser(q)
        if b and b ~= a then out[b] = "PAD2" end
    elseif shown(g) then
        local b = _G.GossipFrameGreetingGoodbyeButton or (g.GreetingPanel and g.GreetingPanel.GoodbyeButton)
        if b and b.IsVisible and b:IsVisible() then out[b] = "PAD2" end
    end
    return out
end

----------------------------------------------------------------------
-- What the other buttons do, on the bottom bar between the window's buttons
----------------------------------------------------------------------
local strips = {}               -- window -> its prompts
local hintFor, hintTexts        -- the window and the texts GameNav's legend has for it now

-- Is this a window whose prompts go inside it?
function D.takes(w)
    return w ~= nil and (w == _G.QuestFrame or w == _G.GossipFrame) and D.enabled() and shown(w) and true or false
end
function D.hint(w, texts) hintFor, hintTexts = w, texts end

-- Pure: the prompts that still need a place. Those with a picture on a button are left out, and so is a plain right click, which does nothing here.
function D.rest(texts, onButtons)
    local out = {}
    for pad, t in pairs(texts or {}) do
        if not onButtons[pad] and not (pad == "PAD3" and t == "Right-click") then out[pad] = t end
    end
    return out
end
-- Pure: the prompts that fit. `fits` measures a set; what is left out first is what a player knows best.
local LEAVE = { { "PADDUP" }, { "PADLTRIGGER", "PADRTRIGGER" }, { "PADLSHOULDER", "PADRSHOULDER" }, { "PAD4" }, { "PAD3" }, { "PAD2" } }
function D.fitting(texts, fits)
    for i = 1, #LEAVE do
        if fits(texts) then break end
        for _, pad in ipairs(LEAVE[i]) do texts[pad] = nil end
    end
    return texts
end

local function stripFor(w)
    local s = strips[w]
    if s then return s end
    s = CreateFrame("Frame", nil, w)
    s:EnableMouse(false)
    s:SetFrameLevel((w:GetFrameLevel() or 1) + 20)
    s:SetHeight(22)
    s.legend = UF.CreateLegend(s, true)
    s.legend:SetPoint("CENTER", s, "CENTER", 0, 0)
    strips[w] = s
    return s
end

local function firstShown(names, w)
    for _, n in ipairs(names) do
        local b = _G[n]
        if b and b.IsVisible and b:IsVisible() then return b end
    end
    return w == _G.GossipFrame and w.GreetingPanel and w.GreetingPanel.GoodbyeButton or nil
end
local LEFT_BUTTONS = { "QuestFrameAcceptButton", "QuestFrameCompleteQuestButton", "QuestFrameCompleteButton" }
local RIGHT_BUTTONS = { "QuestFrameDeclineButton", "QuestFrameGoodbyeButton", "QuestFrameGreetingGoodbyeButton" }

local function drawHints(p)
    for w, s in pairs(strips) do if w ~= hintFor then s:Hide() end end
    if not (hintFor and D.takes(hintFor)) then return end
    local w = hintFor
    local s = stripFor(w)
    local onButtons = {}
    for _, pad in pairs(p) do onButtons[pad] = true end
    local quest = w == _G.QuestFrame
    local l = quest and firstShown(LEFT_BUTTONS, w) or nil
    local r = firstShown(quest and RIGHT_BUTTONS or {}, w)
    local from, to = 6 + (l and l:GetWidth() or 0) + 8, 6 + (r and r:GetWidth() or 0) + 8
    local room = math.max(20, (w:GetWidth() or 338) - from - to)
    local texts = D.rest(hintTexts, onButtons)
    local sig = { math.floor(room) }
    for pad, t in pairs(texts) do sig[#sig + 1] = pad .. t end
    table.sort(sig, function(a, b) return tostring(a) < tostring(b) end)
    sig = table.concat(sig, ";")
    if sig ~= s.sig then
        s.sig = sig
        s:ClearAllPoints()
        s:SetPoint("BOTTOMLEFT", w, "BOTTOMLEFT", from, 4)
        s:SetWidth(room)
        s.legend:SetMaxWidth(room, true)
        D.fitting(texts, function(t)
            s.legend:Set(t)
            return (s.legend:GetScale() or 1) >= 0.8          -- it shrinks to fit; smaller than this is hard to read
        end)
        s.legend:Set(texts)
    end
    s:SetShown(next(texts) ~= nil)
end

local function release()
    for b, o in pairs(overlays) do undress(b, o) end
    for _, s in pairs(strips) do s:Hide() end
end

local function update()
    if not D.enabled() or InCombatLockdown() then release(); return end
    local p = plan()
    for b, o in pairs(overlays) do if not p[b] then undress(b, o) end end
    for b, pad in pairs(p) do
        local o = overlayFor(b)
        dress(b, o, pad)
        o:SetAlpha(((not b.IsEnabled) or b:IsEnabled()) and 1 or 0.5)
    end
    drawHints(p)
end
D._update, D._strip = update, function(w) return strips[w] end   -- for the offline test

local acc = 0
local drv = CreateFrame("Frame")
drv:Hide()
drv:SetScript("OnUpdate", function(self, dt)
    acc = acc + dt
    if acc < 0.1 then return end
    acc = 0
    if not (shown(_G.QuestFrame) or shown(_G.GossipFrame)) then
        release()
        self:Hide()
        return
    end
    update()
end)

local ev = CreateFrame("Frame")
for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function() drv:Show() end)

function D.refresh() if not D.enabled() then release() else drv:Show() end end

----------------------------------------------------------------------
-- One quest, nothing else to say: open it at once (no list to pick from), so the window is the Accept / Decline page.
-- An NPC with several quests or any other option (a vendor, a trainer) still shows its list. Part of cinematic mode.
-- Calls: C_GossipInfo.GetAvailableQuests / GetActiveQuests / GetOptions and SelectAvailableQuest / SelectActiveQuest, which
-- take the quest ID (the same calls the game's own gossip buttons make, Blizzard_UIPanels_Game/Shared/GossipFrameShared.lua).
----------------------------------------------------------------------
-- Pure: what to open from the lists the game gives. Returns "available" or "active" and the quest ID, or nil.
function D.autoTarget(available, active, options)
    available, active, options = available or {}, active or {}, options or {}
    if #options > 0 or (#available + #active) ~= 1 then return nil end
    if #available == 1 then return "available", available[1].questID end
    if active[1].isComplete then return "active", active[1].questID end   -- a quest to turn in; one still in progress only shows its list
end

local recent = {}   -- npc guid .. quest id -> time it was opened by us (so declining does not open it again at once)
local function seenRecently(key)
    local t = recent[key]
    return t and GetTime() - t < 60
end

local function auto()
    if not (UF.Cinematic and UF.Cinematic.enabled()) or InCombatLockdown() then return end
    local g = _G.GossipFrame
    if not (g and g.IsShown and g:IsShown()) or not C_GossipInfo then return end
    local ok, kind, id = pcall(function()
        return D.autoTarget(C_GossipInfo.GetAvailableQuests(), C_GossipInfo.GetActiveQuests(), C_GossipInfo.GetOptions())
    end)
    if not ok or not kind then return end
    -- the NPC's GUID can be a secret value (instances, combat); a secret used as a table key errors, so it is left out then
    local guid = UnitGUID and UnitGUID("npc")
    if issecretvalue and issecretvalue(guid) then guid = "hidden" end
    local key = tostring(guid) .. ":" .. tostring(id)
    if seenRecently(key) then return end
    recent[key] = GetTime()
    if kind == "available" then C_GossipInfo.SelectAvailableQuest(id) else C_GossipInfo.SelectActiveQuest(id) end
end

local ev2 = CreateFrame("Frame")
pcall(ev2.RegisterEvent, ev2, "GOSSIP_SHOW")
ev2:SetScript("OnEvent", function() C_Timer.After(0.05, auto) end)

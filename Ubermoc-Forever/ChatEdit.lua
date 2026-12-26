----------------------------------------------------------------------
-- Ubermoc Forever: the chat edit box above the chat window (UF.ChatEdit), 1.3.122. One setting on the Bars and chat page, Off by default.
--
-- Where the game puts it: every chat window has an edit box anchored ONCE, in the XML, under the window:
--   TOPLEFT to the window's BOTTOMLEFT (-5, -2) and RIGHT to the scroll bar's RIGHT (+8)   (Blizzard_ChatFrameBase/Mainline/
--   FloatingChatFrame.xml:555-569). Nothing in the game's chat Lua reads or sets the edit box's position (searched
--   Blizzard_ChatFrame*, no call of GetPoint, GetLeft, GetTop, SetPoint, ClearAllPoints on an edit box), so what we set stays.
-- The tab bar sits ABOVE the window: the dock is anchored to the first window's Background top (FCFDock_SetPrimary,
-- FloatingChatFrame.lua:2168) and an undocked window's own tab sits on its Background top (line 1740). So "above" is above
-- the dock for a docked window and above the tab for a floating one, or the box would lie over the tabs.
-- Moving the tabs below the window is a separate step: the game re-anchors them whenever tabs change (lines 2350-2354).
--
-- Taint: only the edit box's own anchors are written (ClearAllPoints, SetPoint, inside pcall), never in combat (what waits is
-- done when the fight ends), and Off puts the game's own anchors back from the XML values above, with no reads of our own.
-- Our state is a setting in our own table; nothing is written on a game table.
----------------------------------------------------------------------
local _, UF = ...
local CE = {}
UF.ChatEdit = CE

CE.pending = false

local function cfg()
    local c = UF.Chat and UF.Chat.cfg()
    if not c then return {} end
    if c.editTop == nil then c.editTop = false end
    return c
end

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

function CE.on() return cfg().editTop == true end

local function windows()
    local out = {}
    for i = 1, (_G.NUM_CHAT_WINDOWS or 10) do
        local f = _G["ChatFrame" .. i]
        if f and f.editBox and f.editBox.SetPoint then out[#out + 1] = f end
    end
    return out
end

-- the game's own anchors (FloatingChatFrame.xml:557-560)
local function putBack(f)
    local eb = f.editBox
    eb:ClearAllPoints()
    eb:SetPoint("TOPLEFT", f, "BOTTOMLEFT", -5, -2)
    if f.ScrollBar then eb:SetPoint("RIGHT", f.ScrollBar, "RIGHT", 8, 0) end
end

-- above the dock (docked window) or above the window's own tab (floating window), with the same left and right edge
local function putOnTop(f)
    local eb = f.editBox
    local docked = plain(f.isDocked)
    local dock = _G.GENERAL_CHAT_DOCK
    eb:ClearAllPoints()
    if docked and dock then
        eb:SetPoint("BOTTOMLEFT", dock, "TOPLEFT", -3, 2)
        eb:SetPoint("BOTTOMRIGHT", dock, "TOPRIGHT", 1, 2)
    else
        local bg = f.Background or f
        local tab = _G[(f:GetName() or "") .. "Tab"]
        local h = 32
        if tab and tab.GetHeight then
            local ok, v = pcall(tab.GetHeight, tab)
            v = ok and plain(v) or nil
            if type(v) == "number" and v > 0 then h = v end
        end
        eb:SetPoint("BOTTOMLEFT", bg, "TOPLEFT", -3, h + 2)
        eb:SetPoint("BOTTOMRIGHT", bg, "TOPRIGHT", 1, h + 2)
    end
end

-- every window, both ways; never in combat
function CE.apply()
    if InCombatLockdown and InCombatLockdown() then CE.pending = true; return end
    CE.pending = false
    local top = CE.on()
    for _, f in ipairs(windows()) do
        pcall(top and putOnTop or putBack, f)
    end
end

function CE.toggle()
    cfg().editTop = not CE.on()
    CE.apply()
end

local f = CreateFrame("Frame")
CE._frame = f
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("UPDATE_CHAT_WINDOWS")
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" and not CE.pending then return end
    -- only act while the setting is on or a change is waiting: a player who never turns this on never gets a call from us
    if CE.on() or CE.pending then CE.apply() end
end)

-- the game builds its chat windows around login; as Chat.lua does, apply again a little later
UF.OnLogin(function()
    if CE.on() then
        CE.apply()
        if C_Timer and C_Timer.After then C_Timer.After(1, CE.apply); C_Timer.After(4, CE.apply) end
    end
end)

----------------------------------------------------------------------
-- Picking the chat channel with the controller (UF.ChatPick, 1.4.76; what the game and other addons do: docs/RESEARCH-CHAT.md).
-- Hold View (PADBACK) for half a second: a list of the channels you can write in now. Choose while holding, let go: the chat is set to that
-- channel, and the next time you open it you write there. The chat box itself is not opened (the author's wish). A tap on View opens the map as always.
--
-- * View is taken with a plain override binding on our own button, only while it is bound to the map, so windows of ours that want it (priority
--   bindings, Nav.lua) still get it. In a fight the game drops it (state driver) and View is the map again: the D-pad cannot be taken then anyway.
-- * The tap is a secure click on the game's own zone name button above the minimap, which toggles the map, so the map is not opened from our code.
-- * What is set is what the game's chat menu sets (ChatFrameMenuButton.lua SetChatTypeAttribute) and the sticky type, which the box goes back to.
----------------------------------------------------------------------
local CP = { HOLD = 0.5 }
UF.ChatPick = CP
local KEY, MAP = "PADBACK", "TOGGLEWORLDMAP"

function CP.on() return UF.DB().chatPick ~= false end

local function box()
    local U = _G.ChatFrameUtil
    return U and U.ChooseBoxForSend and U.ChooseBoxForSend() or (_G.DEFAULT_CHAT_FRAME and _G.DEFAULT_CHAT_FRAME.editBox)
end

-- What you can write in now: { type, text, color, channel = number, tell = name }
function CP.list()
    local out = {}
    local function add(kind, text, more)
        local e = more or {}
        e.type, e.text = kind, text
        local info = _G.ChatTypeInfo and _G.ChatTypeInfo[e.channel and ("CHANNEL" .. e.channel) or kind]
        e.r, e.g, e.b = info and info.r or 1, info and info.g or 1, info and info.b or 1
        out[#out + 1] = e
    end
    local HOME, INSTANCE = _G.LE_PARTY_CATEGORY_HOME or 1, _G.LE_PARTY_CATEGORY_INSTANCE or 2
    add("SAY", _G.SAY or "Say")
    if IsInGroup and IsInGroup(HOME) then add("PARTY", _G.PARTY or "Party") end
    if IsInRaid and IsInRaid(HOME) then add("RAID", _G.RAID or "Raid") end
    if IsInGroup and IsInGroup(INSTANCE) then add("INSTANCE_CHAT", _G.INSTANCE_CHAT or "Instance") end
    if IsInGuild and IsInGuild() then
        add("GUILD", _G.GUILD or "Guild")
        if C_GuildInfo and C_GuildInfo.IsGuildOfficer and C_GuildInfo.IsGuildOfficer() then add("OFFICER", _G.OFFICER or "Officer") end
    end
    local ch = _G.GetChannelList and { _G.GetChannelList() } or {}          -- number, name, switched off, and so on
    for i = 1, #ch, 3 do
        local id, name = plain(ch[i]), plain(ch[i + 1])
        if type(id) == "number" and type(name) == "string" and not ch[i + 2] then
            add("CHANNEL", id .. ". " .. (name:match("^(.-) %- ") or name), { channel = id })
        end
    end
    local U = _G.ChatFrameUtil
    if U and U.GetLastTellTarget then
        local who, kind = U.GetLastTellTarget()
        who, kind = plain(who), plain(kind)
        if type(who) == "string" and who ~= "" and type(kind) == "string" then
            add(kind, "Reply to " .. (kind == "WHISPER" and who:match("^[^%-]+") or who), { tell = who })
        end
    end
    add("YELL", _G.YELL or "Yell")
    return out
end

-- The one the chat is on now
function CP.current(list)
    local b = box()
    local kind = b and b.GetStickyType and plain(b:GetStickyType())
    local n = kind == "CHANNEL" and b.GetChannelTarget and plain(b:GetChannelTarget()) or nil
    for i, e in ipairs(list) do if e.type == kind and (kind ~= "CHANNEL" or e.channel == n) then return i end end
    return 1
end

function CP.set(e)
    local b = box()
    if not (b and b.SetChatType and b.SetStickyType) then UF.say("The chat box was not found."); return false end
    if e.channel then b:SetChannelTarget(e.channel) end
    if e.tell then b:SetTellTarget(e.tell) end
    b:SetChatType(e.type)
    b:SetStickyType(e.type)
    b:UpdateHeader()
    UF.say("You now write in: " .. e.text .. ".")
    return true
end

local win, list, at, token, downAt
local ROW, PAD, WIDE = 22, 24, 230
local function build()
    if win then return win end
    win = CreateFrame("Frame", "UbermocForeverChatPick", UIParent, _G.BackdropTemplateMixin and "BackdropTemplate" or nil)
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:SetWidth(WIDE)
    UF.Look.dialog(win)
    win.title = UF.Look.header(win, WIDE - 30)
    win.title:SetText("Chat channel")
    win.rows = {}
    win.foot = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.foot:SetPoint("BOTTOM", 0, 16)
    win:Hide()
    UF.Look.heard(win, "on", "off")
    return win
end
local function row(i)
    local b = win.rows[i]
    if b then return b end
    b = CreateFrame("Frame", nil, win)
    b:SetSize(WIDE - 36, ROW)
    b:SetPoint("TOP", 0, -PAD - (i - 1) * ROW)
    UF.Rows.focusBox(b)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.text:SetPoint("LEFT", 10, 0); b.text:SetPoint("RIGHT", -6, 0)
    b.text:SetJustifyH("LEFT"); b.text:SetWordWrap(false)
    win.rows[i] = b
    return b
end
local function paint()
    for i, b in ipairs(win.rows) do
        local e = list[i]
        b:SetShown(e ~= nil)
        if e then b.text:SetText(e.text); b.text:SetTextColor(e.r, e.g, e.b) end
        b:ufFocus(i == at)
    end
end
function CP.move(by)
    if not list then return end
    at = (at - 1 + by) % #list + 1
    paint()
end
function CP.isOpen() return list ~= nil end
function CP.chosen() return list and list[at] end

local stick
local function takeStick(on)
    if not stick then
        stick = CreateFrame("Frame", "UbermocForeverChatPickStick", UIParent)
        stick:SetScript("OnGamePadStick", function() end)
    end
    if stick.EnableGamePadStick then UF.try("Chat channels: the stick", stick.EnableGamePadStick, stick, on) end
end

-- use: set the chosen channel; else nothing changes
function CP.close(use)
    if not list then return end
    local e = list[at]
    list, downAt = nil, nil
    win:Hide()
    takeStick(false)
    if token then UF.Nav.Pop(token); token = nil end
    if use and e then CP.set(e) end
end
function CP.open()
    if list or InCombatLockdown() then return false end
    build()
    list = CP.list()
    at = CP.current(list)
    for i = 1, #list do row(i) end
    win:SetHeight(PAD + #list * ROW + 38)
    win.foot:SetText("Let go to choose     " .. UF.legendGlyph("PAD2", 16) .. " Cancel")
    win:ClearAllPoints()
    if _G.ChatFrame1 then win:SetPoint("BOTTOMLEFT", _G.ChatFrame1, "BOTTOMLEFT", 0, 0) else win:SetPoint("CENTER") end
    paint()
    win:Show()
    takeStick(true)
    -- the bumpers too: View and the D-pad are under the same thumb
    local up, down = function() CP.move(-1) end, function() CP.move(1) end
    token = UF.Nav.Push({ PADDUP = up, PADDDOWN = down, PADLSHOULDER = up, PADRSHOULDER = down,
        PAD1 = function() CP.close(true) end, PAD2 = function() CP.close(false) end }, nil, true)
    return true
end

-- The right stick, and whether View is still down (in case its release does not arrive while other buttons are being bound)
local stickAt, keyAt, seenDown, nextStick
local function find()
    if keyAt or not (C_GamePad and C_GamePad.ButtonIndexToBinding and C_GamePad.StickIndexToConfigName) then return end
    for i = 0, 40 do if C_GamePad.ButtonIndexToBinding(i) == KEY then keyAt = i + 1; break end end
    for i = 0, 16 do if C_GamePad.StickIndexToConfigName(i) == "Right" then stickAt = i + 1; break end end
end
local function poll()
    find()
    local s = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    if type(s) ~= "table" then return end
    local isDown = keyAt and type(s.buttons) == "table" and s.buttons[keyAt]
    if isDown then seenDown = true elseif seenDown and isDown == false then CP.close(true); return end
    local y = stickAt and type(s.sticks) == "table" and s.sticks[stickAt] and s.sticks[stickAt].y
    if type(y) ~= "number" or math.abs(y) < 0.5 then nextStick = 0
    elseif GetTime() >= (nextStick or 0) then
        CP.move(y > 0 and -1 or 1)
        nextStick = GetTime() + 0.25
    end
end
local watch = CreateFrame("Frame")
watch:Hide()
local function tick()
    if list then UF.try("Chat channels: the stick and the button", poll); return end
    if not downAt then watch:Hide(); return end
    if GetTime() - downAt >= CP.HOLD then
        seenDown, nextStick = nil, 0
        if not UF.try("Chat channels: the list", CP.open) then downAt = nil end
        if not list then watch:Hide() end
    end
end
CP._tick = tick          -- for the offline test
watch:SetScript("OnUpdate", tick)

local button = CreateFrame("Button", "UbermocForeverView", UIParent, "SecureActionButtonTemplate")
button:RegisterForClicks("AnyDown", "AnyUp")
button:SetAttribute("useOnKeyDown", false)
button:SetScript("PreClick", function(_, _, down)
    if InCombatLockdown() then return end
    if down then
        downAt = GetTime()
        button:SetAttribute("type", nil)
        watch:Show()
        return
    end
    local tap = downAt ~= nil and not list
    if list then CP.close(true) end
    downAt = nil
    watch:Hide()
    if not tap then return end
    local map = _G.MinimapCluster and _G.MinimapCluster.ZoneTextButton
    if map and securecallfunction then
        securecallfunction(button.SetAttribute, button, "clickbutton", map)      -- as GameNav does it: set from our own code the click would be ours
        button:SetAttribute("type", "click")
    elseif _G.ToggleWorldMap then
        if securecallfunction then securecallfunction(_G.ToggleWorldMap) else _G.ToggleWorldMap() end
    end
end)
button:SetScript("PostClick", function(_, _, down) if not down and not InCombatLockdown() then button:SetAttribute("type", nil) end end)

local owner = CreateFrame("Frame", "UbermocForeverViewOwner", UIParent, "SecureHandlerStateTemplate")
owner:SetAttribute("_onstate-combat", [[ if newstate == "1" then self:ClearBindings() end ]])
if RegisterStateDriver then UF.try("Chat channels: combat", RegisterStateDriver, owner, "combat", "[combat] 1; 0") end
local taken = false
function CP.bind()
    if InCombatLockdown() then return end
    local want = CP.on() and GetBindingAction and GetBindingAction(KEY) == MAP or false
    if want == taken then return end
    taken = want
    ClearOverrideBindings(owner)
    if want then SetOverrideBindingClick(owner, false, KEY, "UbermocForeverView", "LeftButton") end
end
function CP.taken() return taken end
function CP.toggle()
    local d = UF.DB()
    if CP.on() then d.chatPick = false else d.chatPick = nil end
    CP.bind()
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UPDATE_BINDINGS" }) do ev:RegisterEvent(e) end
ev:SetScript("OnEvent", function(_, e)
    if e == "PLAYER_REGEN_DISABLED" then CP.close(false); downAt, taken = nil, false; return end
    UF.try("Chat channels: View", CP.bind)
end)
UF.OnLogin(function() UF.try("Chat channels: View", CP.bind) end)

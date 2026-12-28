----------------------------------------------------------------------
-- Ubermoc Forever: a wheel that opens while a button is held and works in a fight (UF.Wheel, 1.4.135). The pet's orders (PetWheel.lua) and the markers on
-- the ground (GroundMarkers.lua) are such wheels.
--   * Flick the right stick to a place and back to the middle: that is the choice. Letting go of the held button over a place chooses it too (1.4.137), with
--     the stick in the middle it only closes the wheel. You go on running:
--     only the right stick is taken, the left one is passed on (what OnGamePadStick answers, as in Blizzard_SharedXML/Blizzard_RadialWheel.lua).
--   * A place can also have a controller button of its own, and Y does a second thing with the one pointed at.
-- In a fight only secure code may act, and nothing secure hears a stick. The game's setting GamePadStickAxisButtons makes the four directions of a stick
-- into buttons (PADRSTICKUP and so on), and those can be bound to secure buttons while the wheel is open. Their snippet keeps which directions are pressed:
-- that is one of eight places; when the last one comes up the stick is back in the middle, and the place it had is clicked. On the way back from a corner one
-- direction comes up before the other: while the stick is no longer at its edge that changes nothing.
-- Until such a button was heard once, the place is read from the stick itself when you let go, so the wheel is of use even where the game does not send them.
-- What each place does is written into attributes out of combat (sync); what is drawn is what the snippets say was picked.
-- The held button is an override binding under a condition (a pet, a group): the character's own binds are not touched, and it takes one that with a
-- modifier only repeats what the button does alone.
----------------------------------------------------------------------
local _, UF = ...
local Wh = { SPOTS = 8, EXTRAS = 4, RADIUS = 60, ICON = 36, SIZE = 183, SCALE = 1.3, all = {} }
UF.Wheel = Wh

local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end
Wh.plain = plain

-- Pure: which of the eight places the stick points at, up is the first and on clockwise; nil in the middle. The snippets have the same sum.
function Wh.pointed(x, y)
    if not (x and y) or x * x + y * y < 0.25 then return nil end
    return math.floor(math.atan2(x, y) / (math.pi / 4) + 0.5) % 8 + 1
end

----------------------------------------------------------------------
-- The button that is held
----------------------------------------------------------------------
Wh.KEYS = { "SHIFT-PADPADDLE2", "CTRL-PADPADDLE2", "SHIFT-PADPADDLE4", "CTRL-PADPADDLE4", "CTRL-PADLSHOULDER", "SHIFT-PADLSHOULDER", "CTRL-PADRSHOULDER", "SHIFT-PADRSHOULDER" }
-- with the modifier it does what it does without, or nothing: free to take
local function free(k)
    local base = k:match("([^-]+)$")
    local own, alone = GetBindingAction(k) or "", GetBindingAction(base) or ""
    return alone ~= "" and (own == "" or own == alone)
end
local CVAR = { SHIFT = "GamePadEmulateShift", CTRL = "GamePadEmulateCtrl" }
local function modifier(which) local ok, v = pcall(GetCVar, CVAR[which]); return ok and type(v) == "string" and v:find("^PAD") and v or nil end
function Wh.keyWords(k)
    if not k then return "none free" end
    local which, base = k:match("^(%u+)-(.+)$")
    local m = modifier(which)
    return (m and UF.label(m) or which:sub(1, 1) .. which:sub(2):lower()) .. " + " .. UF.label(base)
end

----------------------------------------------------------------------
-- The secure part
----------------------------------------------------------------------
-- spot: the place pointed at now. Heard by the stick's buttons, else read from the stick itself.
local SPOT = [[
    local spot, reach = nil, 0
    local pad = GetGamePadState()
    local at = owner:GetAttribute("stick")
    local stick = pad and at and pad.sticks and pad.sticks[at]
    if stick and stick.x and stick.y then
        reach = stick.x * stick.x + stick.y * stick.y
        if reach >= 0.25 then spot = math.floor(math.atan2(stick.x, stick.y) / (math.pi / 4) + 0.5) % 8 + 1 end
    end
    if owner:GetAttribute("flick") == 1 then spot = owner:GetAttribute("spot") end
    if spot == 0 then spot = nil end
]]
local CLOSE = [[
    owner:ClearBindings()
    owner:GetFrameRef("stick"):EnableGamePadStick(false)
    owner:SetAttribute("open", 0)
    owner:SetAttribute("spot", 0)
    owner:CallMethod("Closed")
]]
local ACT = [[
    owner:SetAttribute("used", 1)
    self:SetAttribute("type", owner:GetAttribute("type" .. spot))
    self:SetAttribute("action", owner:GetAttribute("slot" .. spot))
    self:SetAttribute("macrotext", owner:GetAttribute("macro" .. spot))
]]
Wh.SNIPPET = {
    -- The held button. Down: the wheel opens, the right stick is taken off the camera and the other buttons get their work. Up: what is pointed at is done, and it closes.
    -- A stick that already pointed there when the button went down is somebody looking round, not choosing.
    hold = SPOT .. [[
        if down then
            if (owner:GetAttribute("n") or 0) == 0 then return false end
            owner:SetAttribute("open", 1)
            owner:SetAttribute("used", 0)
            owner:SetAttribute("spot", 0)
            owner:SetAttribute("from", spot or 0)
            for i = 1, 4 do owner:SetAttribute("way" .. i, 0) end
            owner:GetFrameRef("stick"):EnableGamePadStick(true)
            for i = 1, owner:GetAttribute("binds") or 0 do
                owner:SetBindingClick(true, owner:GetAttribute("key" .. i), owner:GetAttribute("to" .. i), "LeftButton")
            end
            owner:CallMethod("Opened")
            return false
        end
        local open, used, from = owner:GetAttribute("open"), owner:GetAttribute("used"), owner:GetAttribute("from")
    ]] .. CLOSE .. [[
        if open ~= 1 or used == 1 or not spot or spot == from or not owner:GetAttribute("type" .. spot) then return false end
    ]] .. ACT,
    -- a direction of the stick, pressed or let go: 1 up, 2 right, 3 down, 4 left
    flick = SPOT .. [[
        owner:SetAttribute("flick", 1)
        owner:SetAttribute("way" .. self:GetAttribute("way"), down and 1 or 0)
        if owner:GetAttribute("open") ~= 1 or owner:GetAttribute("used") == 1 then return false end
        spot = owner:GetAttribute("spot")
        local x = owner:GetAttribute("way2") - owner:GetAttribute("way4")
        local y = owner:GetAttribute("way1") - owner:GetAttribute("way3")
        if x ~= 0 or y ~= 0 then
            if down or reach >= 0.64 then
                spot = math.floor(math.atan2(x, y) / (math.pi / 4) + 0.5) % 8 + 1
                owner:SetAttribute("spot", spot)
                owner:CallMethod("Picked", spot)
            end
            return false
        end
        if down or reach >= 0.72 or not spot or spot == 0 then return false end
        if not owner:GetAttribute("type" .. spot) then
            owner:SetAttribute("spot", 0)
            owner:CallMethod("Picked", 0)
            return false
        end
    ]] .. ACT .. CLOSE,
    -- a button that stands on a place. When the release of the held one never arrived, this gives the buttons back.
    direct = [[
        local pad = GetGamePadState()
        local held = owner:GetAttribute("held")
        owner:SetAttribute("used", 1)
        if pad and held and pad.buttons and pad.buttons[held] == false then
    ]] .. CLOSE .. [[
            return false
        end
    ]],
    -- Y: the second thing a place does; with none pointed at, what the wheel has for that
    second = SPOT .. [[
        if not spot then spot = 0 end
        if not owner:GetAttribute("type2" .. spot) then return false end
        owner:SetAttribute("used", 1)
        self:SetAttribute("type", owner:GetAttribute("type2" .. spot))
        self:SetAttribute("action", owner:GetAttribute("slot" .. spot))
        self:SetAttribute("macrotext", owner:GetAttribute("macro2" .. spot))
    ]] .. CLOSE,
    bind = [[
        self:ClearBindings()
        local key = self:GetAttribute("holdkey")
        if tostring(self:GetAttribute("state-when")) == "1" and key and key ~= "" then self:SetBindingClick(true, key, self:GetAttribute("holdname"), "LeftButton") end
    ]],
}
local WAYS = { "PADRSTICKUP", "PADRSTICKRIGHT", "PADRSTICKDOWN", "PADRSTICKLEFT" }

-- The stick's directions as buttons, while a wheel is on; what it was is kept and given back.
function Wh.stickButtons()
    if InCombatLockdown() then return end
    local d, on = UF.DB(), false
    for _, W in ipairs(Wh.all) do if W.on() then on = true end end
    local ok, now = pcall(GetCVar, "GamePadStickAxisButtons")
    if not ok or now == nil then return end
    if on and now ~= "1" then
        if d.stickButtons == nil then d.stickButtons = now end
        pcall(SetCVar, "GamePadStickAxisButtons", "1")
    elseif not on and d.stickButtons ~= nil then
        pcall(SetCVar, "GamePadStickAxisButtons", d.stickButtons)
        d.stickButtons = nil
    end
end

----------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------
function Wh.atlas(t, name, size) if UF.Look.has(name) then t:SetAtlas(name); if size then t:SetSize(size, size) end return true end t:Hide(); return false end
local atlas = Wh.atlas
function Wh.round(parent, size)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(size, size)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetPoint("CENTER"); r.icon:SetSize(size, size)
    if UF.Look.has("gamepad-flyout-circular-slot-mask") then
        local m = r:CreateMaskTexture()
        m:SetAtlas("gamepad-flyout-circular-slot-mask"); m:SetPoint("CENTER"); m:SetSize(size * 56 / 36, size * 56 / 36)
        r.icon:AddMaskTexture(m)
    end
    r.ring = r:CreateTexture(nil, "OVERLAY"); r.ring:SetPoint("CENTER")
    atlas(r.ring, "gamepad-flyout-circular-slot-normal", size * 56 / 36)
    r.auto = r:CreateTexture(nil, "OVERLAY", nil, 2); r.auto:SetPoint("CENTER")
    atlas(r.auto, "gamepad-actionbar-circleslot-petautocastcorners", size * 1.12)
    r.auto:Hide()
    return r
end
function Wh.grey(tex, off) tex:SetDesaturated(off and true or false); local v = off and 0.55 or 1; tex:SetVertexColor(v, v, v) end

-- Pure: where a square of this size goes: below what it belongs to, else right, above or left of it; on the screen, and on none of the rest.
-- Rectangles are { left, bottom, right, top }.
function Wh.place(size, w, h, own, others)
    local gap, half = 10, size / 2
    local x, y = (own[1] + own[3]) / 2 - half, (own[2] + own[4]) / 2 - half
    local function within(v, most) return math.max(4, math.min(most - size - 4, v)) end
    local spots = { { within(x, w), own[2] - gap - size }, { own[3] + gap, within(y, h) }, { within(x, w), own[4] + gap }, { own[1] - gap - size, within(y, h) } }
    local fits
    for _, s in ipairs(spots) do
        if s[1] >= 0 and s[2] >= 0 and s[1] + size <= w and s[2] + size <= h then
            local free_ = true
            for _, o in ipairs(others) do if s[1] < o[3] and s[1] + size > o[1] and s[2] < o[4] and s[2] + size > o[2] then free_ = false end end
            if free_ then return s[1], s[2] end
            fits = fits or s
        end
    end
    if fits then return fits[1], fits[2] end
    return w / 2 - half, h / 2 - half
end
function Wh.rect(f)          -- in UIParent's own units
    if not (type(f) == "table" and f.GetRect and f.IsVisible and f:IsVisible()) then return nil end
    local l, b, w, h = f:GetRect()
    l, b, w, h = plain(l), plain(b), plain(w), plain(h)
    if not (l and b and w and h) then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return { l * k, b * k, (l + w) * k, (b + h) * k }
end
function Wh.join(a, b) if not a or not b then return a or b end return { math.min(a[1], b[1]), math.min(a[2], b[2]), math.max(a[3], b[3]), math.max(a[4], b[4]) } end

----------------------------------------------------------------------
-- A wheel. def: name (of its frames), title, when (the condition it can be opened under), setting and keySetting (in the saved settings), first (which of
-- the keys it would like), avoid() (a key it must leave alone), usable(), own() (what it stands beside: a rectangle, or nil for the middle of the screen),
-- items(): { { spot (1 to 8, or nil: only by its button), pad, type, slot, macro, type2, macro2, name, hint, icon, square, active, off, auto } }, nil while
-- the game does not say; none: { type2, macro2 } for Y with nothing pointed at; idle(): the words in the middle
----------------------------------------------------------------------
function Wh.new(def)
    local W = { def = def }
    Wh.all[#Wh.all + 1] = W
    local items, late, boundKey, stickAt, heldAt = {}, false, nil, nil, nil

    function W.enabled() return UF.DB()[def.setting] ~= false end
    function W.free()
        local l, no = {}, def.avoid and def.avoid()
        for _, k in ipairs(Wh.KEYS) do if k ~= no and free(k) then l[#l + 1] = k end end
        return l
    end
    function W.key()
        local want, l = UF.DB()[def.keySetting] or def.first, W.free()
        for _, k in ipairs(l) do if k == want then return k end end
        return l[1]
    end
    function W.keyWords() return Wh.keyWords(W.key()) end
    function W.on() return W.enabled() and (not def.usable or def.usable()) and W.key() ~= nil end

    local header = CreateFrame("Frame", def.name .. "Owner", UIParent, "SecureHandlerStateTemplate")
    local binder = CreateFrame("Frame", def.name .. "Binder", UIParent, "SecureHandlerStateTemplate")
    local stick = CreateFrame("Frame", def.name .. "Stick", UIParent, "SecureHandlerBaseTemplate")
    function W.passes(which) return which ~= "Right" and which ~= "Camera" end
    stick:SetScript("OnGamePadStick", function(_, which) return W.passes(which) end)
    if stick.EnableGamePadStick then UF.try("Wheel: the stick", stick.EnableGamePadStick, stick, false) end
    local function secure(name, snippet, both)
        local b = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
        if both then b:RegisterForClicks("AnyDown", "AnyUp") else b:RegisterForClicks("AnyDown") end
        b:SetAttribute("useOnKeyDown", not both)
        if SecureHandlerWrapScript then UF.try("Wheel: " .. name, SecureHandlerWrapScript, b, "OnClick", header, snippet) end
        return b
    end
    secure(def.name, Wh.SNIPPET.hold, true)
    secure(def.name .. "Second", Wh.SNIPPET.second)
    for i in ipairs(WAYS) do secure(def.name .. "Way" .. i, Wh.SNIPPET.flick, true):SetAttribute("way", i) end
    local direct = {}
    for i = 1, Wh.SPOTS + Wh.EXTRAS do direct[i] = secure(def.name .. "Do" .. i, Wh.SNIPPET.direct) end
    if SecureHandlerSetFrameRef then UF.try("Wheel: the stick's place", SecureHandlerSetFrameRef, header, "stick", stick) end
    binder:SetAttribute("holdname", def.name)
    binder:SetAttribute("_onstate-when", Wh.SNIPPET.bind)
    if RegisterStateDriver then UF.try("Wheel: its condition", RegisterStateDriver, binder, "when", def.when) end

    local function find()
        if not C_GamePad then return end
        if C_GamePad.StickIndexToConfigName then for i = 0, 16 do if C_GamePad.StickIndexToConfigName(i) == "Right" then stickAt = i + 1; break end end end
        heldAt = nil
        local base = boundKey and boundKey:match("([^-]+)$")
        if base and C_GamePad.ButtonIndexToBinding then for i = 0, 40 do if C_GamePad.ButtonIndexToBinding(i) == base then heldAt = i + 1; break end end end
    end
    -- the buttons nothing may be put on: the held one, Shift, Ctrl, and Y
    function W.taken()
        local t, k = { PAD4 = true }, W.key()
        if k then t[k:match("([^-]+)$")] = true end
        for _, m in ipairs({ "SHIFT", "CTRL" }) do local b = modifier(m); if b then t[b] = true end end
        return t
    end
    -- writes the places into the secure part; out of combat only
    function W.sync()
        if InCombatLockdown() then late = true; return false end
        late = false
        local on = W.on()
        local now = not on and {} or def.items()
        if not now then return false end
        items = now
        local key = on and W.key() or nil
        if key ~= boundKey then
            boundKey = key
            binder:SetAttribute("holdkey", key or "")
            if SecureHandlerExecute then UF.try("Wheel: its button", SecureHandlerExecute, binder, Wh.SNIPPET.bind) end
        end
        Wh.stickButtons()
        find()
        header:SetAttribute("n", #items)
        header:SetAttribute("stick", stickAt)
        header:SetAttribute("held", heldAt)
        for i = 0, Wh.SPOTS do for _, a in ipairs({ "type", "slot", "macro", "type2", "macro2" }) do header:SetAttribute(a .. i, nil) end end
        local b = 0
        local function bind(pad, to)
            for _, layer in ipairs(UF.LAYERS) do b = b + 1; header:SetAttribute("key" .. b, layer .. pad); header:SetAttribute("to" .. b, to) end
        end
        for i, e in ipairs(items) do
            if e.spot then for _, a in ipairs({ "type", "slot", "macro", "type2", "macro2" }) do header:SetAttribute(a .. e.spot, e[a]) end end
            local d = direct[i]
            if d then
                d:SetAttribute("type", e.type); d:SetAttribute("action", e.slot); d:SetAttribute("macrotext", e.macro)
                if e.pad then bind(e.pad, def.name .. "Do" .. i) end
            end
        end
        if def.none then header:SetAttribute("type20", def.none.type2); header:SetAttribute("macro20", def.none.macro2) end
        bind("PAD4", def.name .. "Second")
        for i, k in ipairs(WAYS) do bind(k, def.name .. "Way" .. i) end
        header:SetAttribute("binds", b)
        return true
    end
    function W.late() return late end

    local wheel, spots, extras
    local chosen, startedAt, sawHeld
    local function slotFrame(size)
        local s = Wh.round(wheel, size)
        s.over = s:CreateTexture(nil, "OVERLAY", nil, 1); s.over:SetPoint("CENTER"); atlas(s.over, "gamepad-flyout-circular-slot-over", size * 56 / 36); s.over:Hide()
        s.active = s:CreateTexture(nil, "OVERLAY", nil, 1); s.active:SetPoint("CENTER"); atlas(s.active, "gamepad-flyout-circular-slot-selected", size * 56 / 36); s.active:Hide()
        local top = CreateFrame("Frame", nil, s); top:SetAllPoints(s)
        s.pad = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        return s
    end
    local function build()
        if wheel then return end
        wheel = CreateFrame("Frame", def.name .. "Art", UIParent)
        wheel:SetSize(Wh.SIZE, Wh.SIZE)
        wheel:SetScale(Wh.SCALE)
        wheel:SetFrameStrata("DIALOG")
        wheel:EnableMouse(false)
        wheel:Hide()
        local back = wheel:CreateTexture(nil, "BACKGROUND"); back:SetPoint("CENTER")
        atlas(back, "gamepad-flyout-circular-base", Wh.SIZE)
        wheel.name = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal"); wheel.name:SetPoint("BOTTOM", wheel, "CENTER", 0, 2); wheel.name:SetWidth(78)
        wheel.hint = wheel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); wheel.hint:SetPoint("TOP", wheel, "CENTER", 0, -1); wheel.hint:SetWidth(78)
        spots, extras = {}, {}
        for i = 1, Wh.SPOTS do
            local a, s = (i - 1) * math.pi / 4, slotFrame(Wh.ICON)
            s:SetPoint("CENTER", wheel, "CENTER", math.sin(a) * Wh.RADIUS, math.cos(a) * Wh.RADIUS)
            s.pad:SetPoint("CENTER", s, "CENTER", math.sin(a) * 19, math.cos(a) * 19)
            spots[i] = s
        end
        for i = 1, Wh.EXTRAS do local s = slotFrame(26); s.pad:SetPoint("CENTER", s, "BOTTOM", 0, -2); extras[i] = s end
        wheel:SetScript("OnUpdate", function() UF.try("Wheel: " .. def.title, W.look) end)
    end
    local function show(s, e, on)
        s:SetShown(e ~= nil)
        if not e then return end
        s.icon:SetTexture(e.icon)
        if e.square then s.icon:SetSize(Wh.ICON * 0.72, Wh.ICON * 0.72) end
        Wh.grey(s.icon, e.off)
        s.auto:SetShown(e.auto and true or false)
        s.active:SetShown(e.active and not on or false)
        s.over:SetShown(on or false)
        s.pad:SetText(e.pad and UF.legendGlyph(e.pad, 15) or "")
    end
    function W.isOpen() return wheel ~= nil and wheel:IsShown() end
    -- the places are the ones written down; how each of them looks right now is asked again
    function W.paint()
        if not wheel then return end
        local now, by, rest = {}, {}, {}
        for _, e in ipairs(def.items() or {}) do now[e.id] = e end
        for _, e in ipairs(items) do
            local l = now[e.id] or e
            local shown = { icon = l.icon, square = e.square, off = l.off, auto = l.auto, active = l.active, pad = e.pad, name = e.name, hint = l.hint }
            if e.spot then by[e.spot] = shown else rest[#rest + 1] = shown end
        end
        for i, s in ipairs(spots) do show(s, by[i], i == chosen) end
        for i, s in ipairs(extras) do
            show(s, rest[i])
            if rest[i] then s:ClearAllPoints(); s:SetPoint("TOP", wheel, "BOTTOM", (i - (math.min(#rest, #extras) + 1) / 2) * 34, -2) end
        end
        local e = chosen and by[chosen]
        wheel.name:SetText(e and e.name or def.title)
        wheel.hint:SetText(e and e.hint or def.idle())
    end
    local function pad() return C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState() end
    local function pointing()
        local s = pad()
        local v = type(s) == "table" and stickAt and type(s.sticks) == "table" and s.sticks[stickAt]
        return v and Wh.pointed(plain(v.x), plain(v.y)) or nil
    end
    local function pick(at) if at ~= chosen then chosen = at; W.paint() end end
    function W.look()
        local s = pad()
        local down = type(s) == "table" and type(s.buttons) == "table" and heldAt and s.buttons[heldAt]
        if down then sawHeld = true
        elseif sawHeld and down == false and not InCombatLockdown() then      -- the release did not arrive: give everything back
            ClearOverrideBindings(header)
            if stick.EnableGamePadStick then stick:EnableGamePadStick(false) end
            header:SetAttribute("open", 0)
            header.Closed(); return
        end
        if header:GetAttribute("flick") == 1 then return end                 -- the snippets say what is picked
        local at = pointing()
        pick(at ~= startedAt and at or nil)
    end
    function header.Picked(_, at) UF.try("Wheel: picked", pick, at and at > 0 and at or nil) end
    function header.Opened()
        UF.try("Wheel: opening", function()
            build()
            chosen, startedAt, sawHeld = nil, pointing(), nil
            local w, h = UIParent:GetWidth(), UIParent:GetHeight()
            local own, others = def.own and def.own(), {}
            for _, n in ipairs({ "PlayerFrame", "PetFrame", "TargetFrame", "FocusFrame", "PartyFrame", "CompactRaidFrameContainer", "CompactPartyFrame" }) do others[#others + 1] = Wh.rect(_G[n]) end
            local size = Wh.SIZE * Wh.SCALE
            local x, y = w / 2 - size / 2, h * 0.36 - size / 2
            if own then x, y = Wh.place(size, w, h, own, others) end
            wheel:ClearAllPoints()
            wheel:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / Wh.SCALE, y / Wh.SCALE)
            W.paint()
            wheel:Show()
            UF.Look.fadeIn(wheel)
        end)
    end
    function header.Closed() if wheel then wheel:Hide() end end

    function W.refresh() W.sync(); if W.draw then W.draw() end if UF.Fade and UF.Fade.evaluate then UF.Fade.evaluate() end end
    local function refreshAll() for _, x in ipairs(Wh.all) do x.refresh() end end      -- the button one of them gives up may suit the other
    function W.toggle() UF.DB()[def.setting] = not W.enabled(); refreshAll() end
    function W.nextKey()
        local l, now = W.free(), W.key()
        local at = 0
        for i, k in ipairs(l) do if k == now then at = i end end
        if #l > 0 then UF.DB()[def.keySetting] = l[at % #l + 1] end
        refreshAll()
    end
    function W._parts() return header, items, wheel, spots end      -- for the offline test

    local ev = CreateFrame("Frame")
    W._event = ev
    local soon = false
    UF.OnLogin(function()
        for _, e in ipairs(def.events) do pcall(ev.RegisterEvent, ev, e) end
        for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UPDATE_BINDINGS", "GAME_PAD_CONNECTED", "GAME_PAD_ACTIVE_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
        W.refresh()
    end)
    ev:SetScript("OnEvent", function(_, e, unit)
        if e == "UNIT_PET" and unit ~= "player" or e == "PLAYER_REGEN_ENABLED" and not late then return end
        if soon then return end
        soon = true                                       -- several of them come at once
        C_Timer.After(0.05, function()
            soon = false
            UF.try("Wheel: the places", W.sync)
            if W.draw then UF.try("Wheel: beside it", W.draw) end
            if W.isOpen() then UF.try("Wheel: drawing", W.paint) end
        end)
    end)
    return W
end

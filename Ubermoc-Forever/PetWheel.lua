----------------------------------------------------------------------
-- Ubermoc Forever: the pet's orders on its own frame, and a wheel for them (UF.PetWheel, 1.4.134). In place of the game's pet bar.
--   * Always: a round picture of the stance on the corner of the pet's portrait, and the pet's abilities to the left of it. An ability the pet uses by
--     itself has gold corners, one that is switched off is grey.
--   * While a button is held (W.key): the wheel of the game's own controller mode. Point the left stick at an order and let go, or press the button that
--     stands on it. An ability is switched on or off that way (one that cannot be switched is used); Y uses the one pointed at.
-- It works in a fight: the held button is a secure one, and what it does is worked out on the release by a secure snippet that reads the stick itself
-- (GetGamePadState, RestrictedEnvironment.lua). Ordinary code only draws. Which order sits where is written into attributes out of combat, so a pet
-- called in a fight has the old places until the fight is over: the drawing uses the same written places, so it never shows something else than it does.
-- Switching goes through the game's /petautocasttoggle and not through a right click on its pet buttons: with Shift held those pick the ability up
-- (PetActionBar.lua, PICKUPACTION).
-- The held button is bound only while there is a pet, above the character's own binds, which are not touched. It takes one that with a modifier does
-- the same as without, so nothing is lost.
-- Sources: Blizzard_GamepadActionBars (FlyoutRadial.lua, Camelot/PetActionFlyout.lua, PetSpellFlyout.lua), SecureHandlers.lua, SecureTemplates.lua.
----------------------------------------------------------------------
local _, UF = ...
local W = {}
UF.PetWheel = W

local NAME = "UbermocForeverPetWheel"
W.SLOTS, W.RADIUS, W.ICON, W.SIZE, W.SCALE = 10, 60, 36, 183, 1.3
-- clockwise from the top; the pet's abilities stand where 0 is
W.ORDER = { "PET_ACTION_ATTACK", "PET_ACTION_MOVE_TO", "PET_ACTION_WAIT", "PET_MODE_PASSIVE", "PET_MODE_DEFENSIVE", "PET_MODE_DEFENSIVEASSIST", "PET_MODE_ASSIST", "PET_MODE_AGGRESSIVE", 0, "PET_ACTION_FOLLOW" }
W.BUTTON = { PET_ACTION_ATTACK = "PAD1", PET_ACTION_FOLLOW = "PAD2", PET_ACTION_MOVE_TO = "PAD3", PET_ACTION_WAIT = "PADDDOWN",
    PET_MODE_ASSIST = "PADDLEFT", PET_MODE_AGGRESSIVE = "PADDLEFT", PET_MODE_DEFENSIVE = "PADDUP", PET_MODE_DEFENSIVEASSIST = "PADDUP", PET_MODE_PASSIVE = "PADDRIGHT" }
W.SPELL_BUTTONS = { "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER" }
local WORD = { PET_ACTION_ATTACK = "Attack", PET_ACTION_FOLLOW = "Follow", PET_ACTION_MOVE_TO = "Move to", PET_ACTION_WAIT = "Stay", PET_MODE_ASSIST = "Assist",
    PET_MODE_AGGRESSIVE = "Aggressive", PET_MODE_DEFENSIVE = "Defensive", PET_MODE_DEFENSIVEASSIST = "Defensive", PET_MODE_PASSIVE = "Passive" }
local STANCE = { PET_MODE_ASSIST = true, PET_MODE_AGGRESSIVE = true, PET_MODE_DEFENSIVE = true, PET_MODE_DEFENSIVEASSIST = true, PET_MODE_PASSIVE = true }

local function plain(v) if issecretvalue and issecretvalue(v) then return nil end return v end

----------------------------------------------------------------------
-- What the pet can do
----------------------------------------------------------------------
-- { { slot, token (nil for an ability), name, icon, active, auto (can be switched), on } } in the order of the wheel. nil while the game does not say.
function W.read()
    local by, spells = {}, {}
    if not (GetPetActionInfo and UnitExists("pet")) then return {} end
    for i = 1, W.SLOTS do
        local name, icon, isToken, active, auto, on = GetPetActionInfo(i)
        if issecretvalue and issecretvalue(name) then return nil end
        if name then
            local token = plain(isToken) and name or nil
            local e = { slot = i, token = token, name = token and (WORD[token] or _G[token]) or name, icon = token and _G[icon] or icon, active = plain(active) and true or false, auto = plain(auto) and true or false, on = plain(on) and true or false }
            if token then by[token] = e else spells[#spells + 1] = e end
        end
    end
    local out = {}
    for _, k in ipairs(W.ORDER) do
        if k == 0 then for _, e in ipairs(spells) do out[#out + 1] = e end
        elseif by[k] then out[#out + 1] = by[k] end
    end
    return out
end
-- Pure: which button stands for each of them, the held one and the modifiers left out
function W.buttons(items, held, taken)
    local out, used, at = {}, { PAD4 = true }, 1
    local base = held and held:match("([^-]+)$")
    if base then used[base] = true end
    for _, k in ipairs(taken or {}) do used[k] = true end
    for i, e in ipairs(items) do
        local k = e.token and W.BUTTON[e.token]
        if not e.token then
            while W.SPELL_BUTTONS[at] and used[W.SPELL_BUTTONS[at]] do at = at + 1 end
            k = W.SPELL_BUTTONS[at]
            at = at + 1
        end
        if k and not used[k] then used[k] = true; out[i] = k end
    end
    return out
end
-- Pure: which of n the stick points at, up is the first and on clockwise; nil in the middle. The secure snippet has the same sum.
function W.pointed(x, y, n)
    if not (x and y) or n < 1 or x * x + y * y < 0.25 then return nil end
    return math.floor(math.atan2(x, y) / (2 * math.pi / n) + 0.5) % n + 1
end

----------------------------------------------------------------------
-- The button that is held
----------------------------------------------------------------------
W.KEYS = { "SHIFT-PADPADDLE2", "SHIFT-PADPADDLE4", "CTRL-PADPADDLE2", "CTRL-PADPADDLE4", "CTRL-PADLSHOULDER", "SHIFT-PADLSHOULDER", "CTRL-PADRSHOULDER", "SHIFT-PADRSHOULDER" }
-- with the modifier it does what it does without, or nothing: free to take
local function free(k)
    local base = k:match("([^-]+)$")
    local own, alone = GetBindingAction(k) or "", GetBindingAction(base) or ""
    return alone ~= "" and (own == "" or own == alone)
end
function W.free() local l = {}; for _, k in ipairs(W.KEYS) do if free(k) then l[#l + 1] = k end end return l end
function W.key()
    local want, l = UF.DB().petWheelKey, W.free()
    for _, k in ipairs(l) do if k == want then return k end end
    return l[1]
end
local CVAR = { SHIFT = "GamePadEmulateShift", CTRL = "GamePadEmulateCtrl" }
local function modifier(which) local ok, v = pcall(GetCVar, CVAR[which]); return ok and type(v) == "string" and v:find("^PAD") and v or nil end
function W.keyWords(k)
    k = k or W.key()
    if not k then return "none free" end
    local which, base = k:match("^(%u+)-(.+)$")
    local m = modifier(which)
    return (m and UF.label(m) or which:sub(1, 1) .. which:sub(2):lower()) .. " + " .. UF.label(base)
end
function W.enabled() return UF.DB().petWheel ~= false end
function W.on() return W.enabled() and W.key() ~= nil end
function W.classHasPet()
    local c = UnitClass and select(2, UnitClass("player"))
    return c == "WARLOCK" or c == "HUNTER"
end

----------------------------------------------------------------------
-- The secure part
----------------------------------------------------------------------
local PICK = [[
    local pick
    local pad = GetGamePadState()
    local at = owner:GetAttribute("stick")
    local stick = pad and at and pad.sticks and pad.sticks[at]
    local n = owner:GetAttribute("n") or 0
    if stick and stick.x and stick.y and n > 0 and stick.x * stick.x + stick.y * stick.y >= 0.25 then
        pick = math.floor(math.atan2(stick.x, stick.y) / (2 * math.pi / n) + 0.5) % n + 1
    end
]]
local CLOSE = [[
    owner:ClearBindings()
    owner:GetFrameRef("stick"):EnableGamePadStick(false)
    owner:SetAttribute("open", 0)
    owner:CallMethod("Closed")
]]
W.SNIPPET = {
    -- the held button. Down: the wheel opens, the stick is taken off the character and the other buttons get their orders. Up: what is pointed at.
    -- A stick that already pointed there when the button went down is somebody running, not choosing.
    hold = PICK .. [[
        if down then
            if n == 0 then return false end
            owner:SetAttribute("open", 1)
            owner:SetAttribute("used", 0)
            owner:SetAttribute("from", pick or 0)
            owner:GetFrameRef("stick"):EnableGamePadStick(true)
            for i = 1, owner:GetAttribute("binds") or 0 do
                owner:SetBindingClick(true, owner:GetAttribute("key" .. i), owner:GetAttribute("to" .. i), "LeftButton")
            end
            owner:CallMethod("Opened")
            return false
        end
        local open, used, from = owner:GetAttribute("open"), owner:GetAttribute("used"), owner:GetAttribute("from")
    ]] .. CLOSE .. [[
        if open ~= 1 or used == 1 or not pick or pick == from then return false end
        self:SetAttribute("type", owner:GetAttribute("type" .. pick))
        self:SetAttribute("action", owner:GetAttribute("slot" .. pick))
        self:SetAttribute("macrotext", owner:GetAttribute("macro" .. pick))
    ]],
    -- a button that stands on an order. When the release of the held one never arrived, this gives the buttons back.
    direct = [[
        local pad = GetGamePadState()
        local held = owner:GetAttribute("held")
        owner:SetAttribute("used", 1)
        if pad and held and pad.buttons and pad.buttons[held] == false then
    ]] .. CLOSE .. [[
            return false
        end
    ]],
    use = PICK .. [[
        if not pick then return false end
        owner:SetAttribute("used", 1)
        self:SetAttribute("type", "pet")
        self:SetAttribute("action", owner:GetAttribute("slot" .. pick))
    ]],
    pet = [[
        self:ClearBindings()
        local key = self:GetAttribute("holdkey")
        if tostring(self:GetAttribute("state-pet")) == "1" and key and key ~= "" then self:SetBindingClick(true, key, "UbermocForeverPetWheel", "LeftButton") end
    ]],
}
local header = CreateFrame("Frame", NAME .. "Owner", UIParent, "SecureHandlerStateTemplate")
local binder = CreateFrame("Frame", NAME .. "Binder", UIParent, "SecureHandlerStateTemplate")
local stick = CreateFrame("Frame", NAME .. "Stick", UIParent, "SecureHandlerBaseTemplate")
stick:SetScript("OnGamePadStick", function() end)
if stick.EnableGamePadStick then UF.try("Pet wheel: the stick", stick.EnableGamePadStick, stick, false) end
local function secure(name, snippet, both)
    local b = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    if both then b:RegisterForClicks("AnyDown", "AnyUp") else b:RegisterForClicks("AnyDown") end
    b:SetAttribute("useOnKeyDown", not both)
    if SecureHandlerWrapScript then UF.try("Pet wheel: " .. name, SecureHandlerWrapScript, b, "OnClick", header, snippet) end
    return b
end
local hold = secure(NAME, W.SNIPPET.hold, true)
local use = secure(NAME .. "Use", W.SNIPPET.use)
local direct = {}
for i = 1, W.SLOTS do direct[i] = secure(NAME .. "Do" .. i, W.SNIPPET.direct) end
if SecureHandlerSetFrameRef then UF.try("Pet wheel: the stick's place", SecureHandlerSetFrameRef, header, "stick", stick) end
binder:SetAttribute("_onstate-pet", W.SNIPPET.pet)
if RegisterStateDriver then UF.try("Pet wheel: the pet", RegisterStateDriver, binder, "pet", "[overridebar][possessbar][vehicleui] 0; [@pet,exists,nodead] 1; 0") end

local items, keys, late, boundKey, stickAt, heldAt = {}, {}, false, nil, nil, nil
local function find()
    if not C_GamePad then return end
    if C_GamePad.StickIndexToConfigName then for i = 0, 16 do if C_GamePad.StickIndexToConfigName(i) == "Left" then stickAt = i + 1; break end end end
    heldAt = nil
    local base = boundKey and boundKey:match("([^-]+)$")
    if base and C_GamePad.ButtonIndexToBinding then for i = 0, 40 do if C_GamePad.ButtonIndexToBinding(i) == base then heldAt = i + 1; break end end end
end
-- Pure: what a click on one of them does: the kind of secure action and its macro
function W.action(e)
    if e.auto and not e.token then return "macro", (_G.SLASH_PET_AUTOCASTTOGGLE1 or "/petautocasttoggle") .. " " .. e.name end
    return "pet", nil
end
-- writes the places into the secure part; out of combat only
function W.sync()
    if InCombatLockdown() then late = true; return false end
    late = false
    local now = W.read()
    if not now then return false end
    items = W.on() and now or {}
    local key = W.on() and W.key() or nil
    if key ~= boundKey then
        boundKey = key
        binder:SetAttribute("holdkey", key or "")
        if SecureHandlerExecute then UF.try("Pet wheel: its button", SecureHandlerExecute, binder, W.SNIPPET.pet) end
    end
    find()
    keys = W.buttons(items, key, { modifier("SHIFT"), modifier("CTRL") })
    header:SetAttribute("n", #items)
    header:SetAttribute("stick", stickAt)
    header:SetAttribute("held", heldAt)
    local b = 0
    local function bind(pad, to)
        for _, layer in ipairs(UF.LAYERS) do b = b + 1; header:SetAttribute("key" .. b, layer .. pad); header:SetAttribute("to" .. b, to) end
    end
    for i, e in ipairs(items) do
        local kind, macro = W.action(e)
        header:SetAttribute("type" .. i, kind); header:SetAttribute("slot" .. i, e.slot); header:SetAttribute("macro" .. i, macro)
        local d = direct[i]
        d:SetAttribute("type", kind); d:SetAttribute("action", e.slot); d:SetAttribute("macrotext", macro)
        if keys[i] then bind(keys[i], NAME .. "Do" .. i) end
    end
    bind("PAD4", NAME .. "Use")
    header:SetAttribute("binds", b)
    return true
end

----------------------------------------------------------------------
-- What you see: beside the pet's portrait
----------------------------------------------------------------------
local function atlas(t, name, size) if UF.Look.has(name) then t:SetAtlas(name); if size then t:SetSize(size, size) end return true end t:Hide(); return false end
local function round(parent, size)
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
local badge, row, word
local SMALL = 22
local function buildFrame()
    local pet = _G.PetFrame
    if badge or not pet then return badge ~= nil end
    badge = round(pet, 18)
    badge:SetFrameLevel((pet:GetFrameLevel() or 1) + 8)
    badge:SetPoint("CENTER", pet, "TOPLEFT", 10, -37)
    badge:EnableMouse(false)
    row = {}
    for i = 1, 4 do
        local r = CreateFrame("Frame", nil, pet)
        r:SetSize(SMALL, SMALL)
        r:EnableMouse(false)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetAllPoints(r)
        local fit = UF.Look.actionFrame(r, r.icon); if fit then fit(SMALL) end
        r.auto = r:CreateTexture(nil, "OVERLAY", nil, 2); r.auto:SetPoint("CENTER")
        atlas(r.auto, "gamepad-actionbar-squareslot-petautocastcorners", SMALL + 3)
        local ok, cd = pcall(CreateFrame, "Cooldown", nil, r, "CooldownFrameTemplate")
        if ok and cd then cd:SetAllPoints(r); r.cd = cd end
        row[i] = r
    end
    word = pet:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    word:SetPoint("TOPRIGHT", pet, "TOPLEFT", -3, -36)
    word:SetJustifyH("RIGHT")
    return true
end
local function grey(tex, off) tex:SetDesaturated(off and true or false); local v = off and 0.55 or 1; tex:SetVertexColor(v, v, v) end
function W.draw()
    if not buildFrame() then return end
    local now = W.on() and W.read()
    if now == nil then return end                    -- the game keeps it to itself just now: what stood there stays
    now = now or {}
    local stance, spells = nil, {}
    for _, e in ipairs(now) do
        if e.token and STANCE[e.token] and e.active then stance = e end
        if not e.token then spells[#spells + 1] = e end
    end
    badge:SetShown(stance ~= nil)
    word:SetText(stance and stance.name or "")
    if stance then badge.icon:SetTexture(stance.icon) end
    local n = math.min(#spells, #row)
    for i, r in ipairs(row) do
        local e = i <= n and spells[i]
        r:SetShown(e and true or false)
        if e then
            r:ClearAllPoints()
            r:SetPoint("TOPRIGHT", _G.PetFrame, "TOPLEFT", -3 - (n - i) * (SMALL + 4), -10)
            r.icon:SetTexture(e.icon)
            grey(r.icon, e.auto and not e.on)
            r.auto:SetShown(e.auto and e.on)
            if r.cd and GetPetActionCooldown then pcall(function() r.cd:SetCooldown(GetPetActionCooldown(e.slot)) end) end
        end
    end
    if W.isOpen() then W.paint() end
end

----------------------------------------------------------------------
-- The wheel
----------------------------------------------------------------------
-- Pure: where a square of this size goes: below what it belongs to, else right, above or left of it; on the screen, and on none of the rest.
-- Rectangles are { left, bottom, right, top }.
function W.place(size, w, h, own, others)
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
local wheel, spots
local function rect(f)          -- in UIParent's own units
    if not (type(f) == "table" and f.GetRect and f.IsVisible and f:IsVisible()) then return nil end
    local l, b, w, h = f:GetRect()
    l, b, w, h = plain(l), plain(b), plain(w), plain(h)
    if not (l and b and w and h) then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return { l * k, b * k, (l + w) * k, (b + h) * k }
end
local function join(a, b) if not a or not b then return a or b end return { math.min(a[1], b[1]), math.min(a[2], b[2]), math.max(a[3], b[3]), math.max(a[4], b[4]) } end
local function buildWheel()
    if wheel then return end
    wheel = CreateFrame("Frame", NAME .. "Art", UIParent)
    wheel:SetSize(W.SIZE, W.SIZE)
    wheel:SetScale(W.SCALE)
    wheel:SetFrameStrata("DIALOG")
    wheel:EnableMouse(false)
    wheel:Hide()
    local back = wheel:CreateTexture(nil, "BACKGROUND"); back:SetPoint("CENTER")
    atlas(back, "gamepad-flyout-circular-base", W.SIZE)
    wheel.name = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormal"); wheel.name:SetPoint("BOTTOM", wheel, "CENTER", 0, 2); wheel.name:SetWidth(78)
    wheel.hint = wheel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); wheel.hint:SetPoint("TOP", wheel, "CENTER", 0, -1); wheel.hint:SetWidth(78)
    spots = {}
    for i = 1, W.SLOTS do
        local s = round(wheel, W.ICON)
        s.over = s:CreateTexture(nil, "OVERLAY", nil, 1); s.over:SetPoint("CENTER"); atlas(s.over, "gamepad-flyout-circular-slot-over", 56); s.over:Hide()
        s.active = s:CreateTexture(nil, "OVERLAY", nil, 1); s.active:SetPoint("CENTER"); atlas(s.active, "gamepad-flyout-circular-slot-selected", 56); s.active:Hide()
        local top = CreateFrame("Frame", nil, s); top:SetAllPoints(s)
        s.pad = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        spots[i] = s
    end
    wheel:SetScript("OnUpdate", function() UF.try("Pet wheel", W.look) end)
end
local chosen, startedAt, sawHeld
function W.isOpen() return wheel ~= nil and wheel:IsShown() end
function W.paint()
    local live = {}
    for _, e in ipairs(W.read() or {}) do live[e.slot] = e end
    local n = #items
    for i, s in ipairs(spots) do
        local e = items[i]
        s:SetShown(e ~= nil)
        if e then
            local now = live[e.slot] or e
            local a = (i - 1) * 2 * math.pi / n
            s:ClearAllPoints(); s:SetPoint("CENTER", wheel, "CENTER", math.sin(a) * W.RADIUS, math.cos(a) * W.RADIUS)
            s.icon:SetTexture(now.icon)
            grey(s.icon, now.auto and not now.on)
            s.auto:SetShown(now.auto and now.on)
            s.active:SetShown(now.active and i ~= chosen)
            s.over:SetShown(i == chosen)
            s.pad:ClearAllPoints(); s.pad:SetPoint("CENTER", s, "CENTER", math.sin(a) * 19, math.cos(a) * 19)
            s.pad:SetText(keys[i] and UF.legendGlyph(keys[i], 15) or "")
        end
    end
    local e = chosen and items[chosen]
    if not e then wheel.name:SetText("Pet"); wheel.hint:SetText("Point the left stick")
    else
        local now = live[e.slot] or e
        wheel.name:SetText(e.name)
        wheel.hint:SetText(e.token and "Let go" or e.auto and ("Let go: " .. (now.on and "off" or "on") .. "\n" .. UF.legendGlyph("PAD4", 13) .. " Use") or "Let go to use")
    end
end
local function pad() return C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState() end
local function pointing()
    local s = pad()
    local v = type(s) == "table" and stickAt and type(s.sticks) == "table" and s.sticks[stickAt]
    return v and W.pointed(plain(v.x), plain(v.y), #items) or nil
end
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
    local at = pointing()
    if at == startedAt then at = nil end               -- as the snippet has it
    if at ~= chosen then
        chosen = at
        W.paint()
    end
end
function header.Opened()
    UF.try("Pet wheel: opening", function()
        buildWheel()
        chosen, startedAt, sawHeld = nil, pointing(), nil
        local own = join(rect(_G.PlayerFrame), rect(_G.PetFrame))
        if badge then for _, f in ipairs(row) do own = join(own, rect(f)) end end
        if own then own = { own[1], own[2] - 14, own[3], own[4] } end          -- the stance's name and the pet's auras stand below
        local others = {}
        for _, n in ipairs({ "TargetFrame", "FocusFrame", "PartyFrame", "CompactRaidFrameContainer", "CompactPartyFrame" }) do others[#others + 1] = rect(_G[n]) end
        local x, y = W.place(W.SIZE * W.SCALE, UIParent:GetWidth(), UIParent:GetHeight(), own or { 0, UIParent:GetHeight(), 0, UIParent:GetHeight() }, others)
        wheel:ClearAllPoints()
        wheel:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / W.SCALE, y / W.SCALE)
        W.paint()
        wheel:Show()
        UF.Look.fadeIn(wheel)
    end)
end
function header.Closed() if wheel then wheel:Hide() end end

----------------------------------------------------------------------
-- Settings and events
----------------------------------------------------------------------
function W.refresh()
    W.sync()
    W.draw()
    if UF.Fade and UF.Fade.evaluate then UF.Fade.evaluate() end
end
function W.toggle() UF.DB().petWheel = not W.enabled(); W.refresh() end
function W.nextKey()
    local l, now = W.free(), W.key()
    local at = 0
    for i, k in ipairs(l) do if k == now then at = i end end
    if #l > 0 then UF.DB().petWheelKey = l[at % #l + 1] end
    W.refresh()
end
function W._parts() return header, items, keys, wheel, spots, badge, row, word end      -- for the offline test

local ev = CreateFrame("Frame")
W._event = ev
UF.OnLogin(function()
    -- the game's own pet bar is hidden while this stands in for it
    if UF.Fade then UF.Fade.forced.petbar = function() return W.on() end end
    for _, e in ipairs({ "PET_BAR_UPDATE", "PET_BAR_UPDATE_COOLDOWN", "PET_BAR_UPDATE_USABLE", "UNIT_PET", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UPDATE_BINDINGS", "GAME_PAD_CONNECTED", "GAME_PAD_ACTIVE_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
    W.refresh()
end)
local soon = false
ev:SetScript("OnEvent", function(_, e, unit)
    if e == "UNIT_PET" and unit ~= "player" or e == "PLAYER_REGEN_ENABLED" and not late then return end
    if soon then return end
    soon = true                                       -- several of them come at once
    C_Timer.After(0.05, function()
        soon = false
        UF.try("Pet wheel: the places", W.sync)
        UF.try("Pet wheel: the pet's frame", W.draw)
    end)
end)

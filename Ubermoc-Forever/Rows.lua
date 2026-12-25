----------------------------------------------------------------------
-- Ubermoc Forever: the lines of the options window: one setting per line, its name on the left and its value on the right.
-- A page is a list of lines (Pages.lua): headings, switches (the game's check box), values that step (the game's page arrows, with a bar when
-- the value is a share of something) and things to do. Up and down go from line to line, left and right change the value, A steps forward
-- (or switches, or does it), X steps back. Every line says what it does in the description panel (Describe.lua).
-- The check box, the arrows, the highlight and the line under a heading are those of the game's Settings window (Look.lua); without them the older
-- UI-CheckBox-Up / -Check and UI-SpellbookIcon-Prev/NextPage-Up (Interface\Buttons).
----------------------------------------------------------------------
local ADDON, UF = ...
local R = {}
UF.Rows = R

R.H = 30            -- a line
R.HEAD = 32         -- a heading
local GOLD = { 1, 0.82, 0.12 }
local SLIDER = { [-1] = "Minimal_SliderBar_Button_Left", [1] = "Minimal_SliderBar_Button_Right" }      -- the arrows of the game's Settings
local ARROW = { [-1] = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up", [1] = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" }

local function color(parent, layer, r, g, b, a)
    local t = parent:CreateTexture(nil, layer)
    t:SetColorTexture(r, g, b, a)
    return t
end
R.color = color

-- A box: a fill and four edges, plain colours. Returns the edges so their colour can change.
function R.box(f, fill, edge, w)
    w = w or 1
    f.boxFill = color(f, "BACKGROUND", fill[1], fill[2], fill[3], fill[4])
    f.boxFill:SetAllPoints(f)
    local function side(p1, p2, wide)
        local t = color(f, "BORDER", edge[1], edge[2], edge[3], edge[4] or 1)
        t:SetPoint(p1); t:SetPoint(p2)
        if wide then t:SetHeight(w) else t:SetWidth(w) end
        return t
    end
    f.boxEdges = { side("TOPLEFT", "TOPRIGHT", true), side("BOTTOMLEFT", "BOTTOMRIGHT", true), side("TOPLEFT", "BOTTOMLEFT"), side("TOPRIGHT", "BOTTOMRIGHT") }
    return f
end

-- The highlight of a line: the game's own for a chosen line of its Settings, with a thin gold edge so it is seen from a couch. Shown by Nav while the line has it (b.ufFocus).
function R.focusBox(b)
    local h = CreateFrame("Frame", nil, b)
    h:SetAllPoints(b)
    h:EnableMouse(false)
    local back
    if UF.Look.has("Options_List_Active") then
        back = b:CreateTexture(nil, "BACKGROUND", nil, 2)       -- on the line itself, so it stays behind the words
        back:SetAllPoints(h)
        back:SetAtlas("Options_List_Active")
        back:Hide()
        R.box(h, { 1, 0.75, 0.2, 0.08 }, { GOLD[1], GOLD[2], GOLD[3], 0.7 }, 1)
    else
        R.box(h, { 1, 0.75, 0.2, 0.14 }, { GOLD[1], GOLD[2], GOLD[3], 0.95 }, 2)
    end
    h:Hide()
    b.ufFocus = function(_, on)
        h:SetShown(on and true or false)
        if back then back:SetShown(on and true or false) end
    end
    b.focusFrame = h
    return h
end

-- The game's top tab is 32 high, and its picture stands at the bottom of that: about 24 of it for the open page, 19 for the others (measured on the
-- author's screen). The highlight is only as high as the picture; it stood out above the tab (1.4.66).
R.TAB = { open = 24, other = 19 }
function R.fitTab(b, open)
    local h = b.focusFrame
    h:ClearAllPoints()
    h:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    h:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    h:SetHeight(open and R.TAB.open or R.TAB.other)
end

local function text(parent, font, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

local function val(v) if type(v) == "function" then return v() end return v end

-- One line. spec: { label, kind = "toggle" | "step" | "action", get, set, text, step, share, run, desc, enabled }
function R.line(parent, width, spec, after)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, R.H)
    b.spec = spec
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    local rule = color(b, "BACKGROUND", 1, 1, 1, 0.07)
    rule:SetPoint("BOTTOMLEFT", 4, 0); rule:SetPoint("BOTTOMRIGHT", -4, 0); rule:SetHeight(1)
    UF.Look.art(b, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.06)
    R.focusBox(b)
    b.label = text(b, "GameFontHighlight")
    b.label:SetPoint("LEFT", 12, 0)
    local narrow = width < 420
    b.value = text(b, "GameFontNormal", spec.kind == "step" and "CENTER" or "RIGHT")

    local function done() if after then after() end end
    if spec.kind == "toggle" then
        local box = b:CreateTexture(nil, "ARTWORK")
        box:SetSize(24, 24); box:SetPoint("RIGHT", -8, 0)
        b.tick = b:CreateTexture(nil, "OVERLAY")
        b.tick:SetSize(24, 24); b.tick:SetPoint("CENTER", box, "CENTER", 0, 0)
        if UF.Look.has("checkbox-minimal") and UF.Look.has("checkmark-minimal") then
            box:SetAtlas("checkbox-minimal"); b.tick:SetAtlas("checkmark-minimal")
        else
            box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        end
        b.value:SetPoint("RIGHT", box, "LEFT", -4, 0)
        b.ufStep = function() if val(spec.enabled) ~= false then spec.set(); done() end end
        b:SetScript("OnClick", b.ufStep)
        b.label:SetPoint("RIGHT", b.value, "LEFT", -8, 0)
    elseif spec.kind == "step" then
        local function arrow(dir)
            local a = CreateFrame("Button", nil, b)
            a:SetSize(24, 24)
            local t = a:CreateTexture(nil, "ARTWORK")
            if UF.Look.has(SLIDER[dir]) then
                t:SetPoint("CENTER"); t:SetSize(11, 19); t:SetAtlas(SLIDER[dir])
            else
                t:SetAllPoints(a); t:SetTexture(ARROW[dir])
            end
            a:SetScript("OnClick", function() b.ufStep(dir) end)
            return a
        end
        b.fwd, b.back = arrow(1), arrow(-1)
        b.fwd:SetPoint("RIGHT", -6, 0)
        local w = narrow and 60 or 170
        b.value:SetPoint("RIGHT", b.fwd, "LEFT", -2, 0)
        b.value:SetWidth(w)
        b.back:SetPoint("RIGHT", b.value, "LEFT", -2, 0)      -- the arrows stand in the same two columns on every line
        local left = b.back
        if spec.share then      -- how much: a bar before the arrows
            b.track = color(b, "BORDER", 1, 1, 1, 0.12)
            b.track:SetSize(narrow and 56 or 120, 6)
            b.track:SetPoint("RIGHT", b.back, "LEFT", -6, 0)
            b.bar = color(b, "ARTWORK", 0.86, 0.62, 0.2, 1)
            b.bar:SetPoint("LEFT", b.track, "LEFT", 0, 0); b.bar:SetHeight(6)
            left = b.track
        end
        b.label:SetPoint("RIGHT", left, "LEFT", -6, 0)
        b.ufStep = function(dir) if val(spec.enabled) ~= false then spec.step(dir or 1); done() end end
        b.ufBack = function() b.ufStep(-1) end
        b:SetScript("OnClick", function(_, button) b.ufStep(button == "RightButton" and -1 or 1) end)
    else
        b.value:SetPoint("RIGHT", -12, 0)
        b.label:SetPoint("RIGHT", b.value, "LEFT", -8, 0)
        b:SetScript("OnClick", function() if val(spec.enabled) ~= false then spec.run(); done() end end)
    end

    if spec.secure then      -- pressed through a secure button of ours (its name), with A and with the mouse
        b.navSecure = spec.secure
        b:SetScript("OnShow", function() spec.watch(b, true) end)
        b:SetScript("OnHide", function() spec.watch(b, false) end)
        if b:IsVisible() then spec.watch(b, true) end
    end

    UF.Describe.fn(b, function() return val(spec.title) or val(spec.label), val(spec.desc) end)

    function b:Refresh()
        self.label:SetText(val(spec.label))
        local on = val(spec.enabled) ~= false
        if spec.kind == "toggle" then
            local v = spec.get() and true or false
            self.tick:SetShown(v)
            self.value:SetText(v and "On" or "Off")
            if v then self.value:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) else self.value:SetTextColor(0.6, 0.6, 0.6) end
        elseif spec.kind == "step" then
            self.value:SetText(spec.text())
            if self.bar then
                local s = spec.share()
                self.track:SetShown(s ~= nil)
                self.bar:SetShown(s ~= nil and s > 0)
                if s and s > 0 then self.bar:SetWidth(math.max(1, (self.track.ufW or (narrow and 56 or 120)) * math.min(1, s))) end
            end
        else
            self.value:SetText(val(spec.text) or "")
        end
        self:SetAlpha(on and 1 or 0.4)
    end
    return b
end

-- A page: { frame, refresh(), navRows(), section(dir) }. The lines sit in the game's scroll frame, which only moves when they do not fit.
-- opts: width, preview(frame) builds a picture for the panel on the right, onRefresh.
function R.page(parent, area, items, opts)
    opts = opts or {}
    local P = { lines = {}, starts = {}, heads = {} }
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetPoint("TOPLEFT", area, "TOPLEFT", 10, -8)
    frame:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", -8, 8)
    frame:Hide()
    P.frame = frame
    local sf = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf)
    local width = opts.width or 560
    child:SetSize(width, 10)
    sf:SetScrollChild(child)
    P.scroll = sf
    local y, startNext = 0, true
    for _, it in ipairs(items) do
        if it.head then
            local h = text(child, "GameFontNormalLarge")
            h:SetText(it.head)
            if y > 0 then y = y + 10 end
            h:SetPoint("TOPLEFT", child, "TOPLEFT", 4, -y - 4)
            UF.Look.divider(child, width - 8):SetPoint("TOPLEFT", child, "TOPLEFT", 4, -y - 26)
            P.heads[#P.heads + 1] = h
            y = y + R.HEAD
            startNext = true
        else
            local b = R.line(child, width, it, function() P.refresh() end)
            b:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
            b.navScroll = sf
            P.lines[#P.lines + 1] = b
            if startNext then P.starts[#P.starts + 1] = #P.lines; startNext = false end
            y = y + R.H
        end
    end
    child:SetHeight(y + 6)
    P.height = y
    function P.refresh()
        for _, b in ipairs(P.lines) do b:Refresh() end
        if opts.onRefresh then opts.onRefresh() end
        UF.Describe.refresh()
    end
    function P.navRows()
        local out = {}
        for _, b in ipairs(P.lines) do out[#out + 1] = { b } end
        return out
    end
    function P.first() return P.lines[1] end
    -- the first line of the next (1) or previous (-1) section, wrapping round
    function P.section(dir)
        local at = 1
        for i, b in ipairs(P.lines) do
            if b == UF.Nav.focus then for s, first in ipairs(P.starts) do if first <= i then at = s end end end
        end
        local b = P.lines[P.starts[(at - 1 + dir) % #P.starts + 1]]
        if b then UF.Nav.SetFocus(b) end
    end
    P.preview = opts.preview
    return P
end

----------------------------------------------------------------------
-- Ubermoc Forever: the lines of the options window: one setting per line, its name on the left and its value on the right.
-- A page is a list of lines (Pages.lua): headings that open and close, switches (the game's check box), values that step (the game's page arrows, with a bar when
-- the value is a share of something) and things to do. Up and down go from line to line, left and right change the value, A steps forward
-- (or switches, or does it), X steps back. Every line says what it does in the description panel (Describe.lua).
-- The check box, the arrows, the highlight and the line under a heading are those of the game's Settings window (Look.lua); without them the older
-- UI-CheckBox-Up / -Check and UI-SpellbookIcon-Prev/NextPage-Up (Interface\Buttons).
----------------------------------------------------------------------
local ADDON, UF = ...
local R = {}
UF.Rows = R

R.H = 30            -- a line
R.BAR = 28          -- a heading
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

-- Can this line do anything right now? One that cannot is left out instead of greyed.
function R.usable(spec) return val(spec.enabled) ~= false end

-- The line the highlight was on is gone (it was left out, or its section closed): the nearest one before it takes the highlight.
function R.keepFocus(all)
    local at
    for i, b in ipairs(all) do if b == UF.Nav.focus then at = i end end
    if not at or all[at]:IsShown() then return end
    for i = at, 1, -1 do if all[i]:IsShown() then UF.Nav.SetFocus(all[i]); return end end
    for i = at, #all do if all[i]:IsShown() then UF.Nav.SetFocus(all[i]); return end end
end

-- The heading of a section: a bar like those of the game's Settings, which opens and closes it.
local function heading(parent, width, name)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width - 8, R.BAR)
    local fs = text(b, "GameFontNormal")
    fs:SetPoint("LEFT", 12, 0)
    fs:SetText(name)
    UF.Look.bar(b)
    R.focusBox(b)
    b.state = text(b, "GameFontHighlightSmall", "RIGHT")
    b.state:SetPoint("RIGHT", -34, 0)
    b.head, b.label = name, fs
    b.spec = { kind = "head", label = name }
    return b
end

-- A page: { frame, refresh(), navRows(), section(dir), first(), remember() }. It is a short list of headings; one of them is open at a time, and which one,
-- and the line you left it on, is kept (DB.optPlace). The lines sit in the game's scroll frame, which only moves when they do not fit.
-- opts: key (its name in DB.optPlace), width, preview(frame) builds a picture for the panel on the right, onRefresh.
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
    local all = {}                       -- headings and lines, top to bottom
    local function place()
        local d = UF.DB()
        d.optPlace = d.optPlace or {}
        local k = opts.key or "page"
        d.optPlace[k] = d.optPlace[k] or {}
        return d.optPlace[k]
    end
    local function open(h)               -- nil closes
        place().open = h and h.head or nil
        P.refresh()
        -- the new height is known a moment later: what has the highlight is brought into view again
        local b = UF.Nav.focus
        if h and b and C_Timer then C_Timer.After(0, function() if UF.Nav.focus == b and b:IsVisible() then UF.Nav.SetFocus(b) end end) end
    end
    local h
    for _, it in ipairs(items) do
        if it.head then
            h = heading(child, width, it.head)
            h.lines, h.navScroll = {}, sf
            local me = h
            local function isOpen() return place().open == me.head end
            h:SetScript("OnClick", function() if isOpen() then open(nil) else open(me) end end)
            h.ufStep = function(dir) if dir == 1 and not isOpen() then open(me) elseif dir == -1 and isOpen() then open(nil) end end
            UF.Describe.fn(h, function()
                local names = {}
                for _, b in ipairs(me.lines) do if R.usable(b.spec) then names[#names + 1] = val(b.spec.label) end end
                return me.head, (isOpen() and "A closes it" or "A opens it") .. ", and the bumpers go to the next one.\n\n" .. table.concat(names, "\n")
            end)
            P.heads[#P.heads + 1], all[#all + 1] = h, h
        else
            local b = R.line(child, width, it, function() P.refresh() end)
            b.navScroll, b.section = sf, h
            P.lines[#P.lines + 1], all[#all + 1] = b, b
            if #h.lines == 0 then P.starts[#P.starts + 1] = #P.lines end
            h.lines[#h.lines + 1] = b
        end
    end
    local function layout()
        local y, now = 0, place().open
        for _, hd in ipairs(P.heads) do
            local any, isOpen = false, hd.head == now
            for _, b in ipairs(hd.lines) do any = any or R.usable(b.spec) end
            hd:SetShown(any)
            if any then
                hd:ClearAllPoints()
                hd:SetPoint("TOPLEFT", child, "TOPLEFT", 4, -y)
                hd:SetOpen(isOpen)
                local main = hd.lines[1].spec           -- a section named after its own switch says whether that is on
                hd.state:SetText(main.kind == "toggle" and main.label == hd.head and (main.get() and "On" or "Off") or "")
                y = y + R.BAR + 4
            end
            for _, b in ipairs(hd.lines) do
                local on = isOpen and R.usable(b.spec)
                if on then
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
                    y = y + R.H
                end
                b:SetShown(on)
            end
            if any and isOpen then y = y + 6 end
        end
        child:SetHeight(math.max(y, 10))
        P.height = y
    end
    function P.refresh()
        for _, b in ipairs(P.lines) do b:Refresh() end
        layout()
        R.keepFocus(all)
        if opts.onRefresh then opts.onRefresh() end
        UF.Describe.refresh()
    end
    function P.navRows()
        local out = {}
        for _, b in ipairs(all) do if b:IsShown() then out[#out + 1] = { b } end end
        return out
    end
    -- where the highlight starts: the line it was left on, else the open heading, else the first
    function P.first()
        local p, first = place(), nil
        for _, b in ipairs(all) do
            if b:IsShown() then
                first = first or b
                if b.section and p.line and b.section.head == p.open and val(b.spec.label) == p.line then return b end
            end
        end
        for _, hd in ipairs(P.heads) do if hd:IsShown() and hd.head == (p.open or p.head) then return hd end end
        return first
    end
    function P.remember()
        for _, b in ipairs(all) do
            if b == UF.Nav.focus then
                local p = place()
                p.line, p.head = b.section and val(b.spec.label) or nil, (b.section or b).head
            end
        end
    end
    -- the bumpers: opens the next (1) or previous (-1) section, wrapping round, with its first line highlighted. With the one you are on still closed, that one.
    function P.section(dir)
        local shown, at = {}, 1
        for _, hd in ipairs(P.heads) do
            if hd:IsShown() then
                shown[#shown + 1] = hd
                if UF.Nav.focus and (UF.Nav.focus == hd or UF.Nav.focus.section == hd) then at = #shown end
            end
        end
        if #shown == 0 then return end
        local hd = shown[at]
        if place().open == hd.head or dir == -1 then hd = shown[(at - 1 + dir) % #shown + 1] end
        place().open = hd.head
        P.refresh()
        for _, b in ipairs(hd.lines) do if b:IsShown() then UF.Nav.SetFocus(b); break end end
        open(hd)
    end
    P.preview = opts.preview
    return P
end

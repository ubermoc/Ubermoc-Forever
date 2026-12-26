----------------------------------------------------------------------
-- Ubermoc Forever: the lines of the options window: one setting per line, its name on the left and its value on the right.
-- A page is a list of lines (Pages.lua): headings that open and close, switches (a check box), choices (in a box between two arrows), amounts (a slider
-- between two arrows) and things to do (a red button). Up and down go from line to line, left and right change the value, A steps forward
-- (or switches, or does it), X steps back. Every line says what it does in the description panel (Describe.lua).
-- All of it is drawn with the pieces of the game's Settings window and stands in one column, as it does there (Blizzard_Settings_Shared/
-- Blizzard_SettingControls.xml, Look.lua); without them the older UI-CheckBox-Up / -Check and UI-SpellbookIcon-Prev/NextPage-Up (Interface\Buttons).
----------------------------------------------------------------------
local ADDON, UF = ...
local R = {}
UF.Rows = R

R.H = 30            -- a line
R.BAR = 28          -- a heading
local GOLD = { 1, 0.82, 0.12 }
local SLIDER = { [-1] = "Minimal_SliderBar_Button_Left", [1] = "Minimal_SliderBar_Button_Right" }      -- the arrows of the game's Settings, at a slider
local STEPPER = { [-1] = "SteppersDecrementButtonTemplate", [1] = "SteppersIncrementButtonTemplate" }     -- ... and at a choice
local CHOICE = "common-dropdown-c-button"
local ARROW = { [-1] = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up", [1] = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" }
local ARROW_W = 26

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

-- One of the two arrows of a line
local function arrow(b, dir, slider)
    local a
    if not slider and UF.Look.has(CHOICE) then
        local ok, made = pcall(CreateFrame, "Button", nil, b, STEPPER[dir])
        a = ok and made or nil
    end
    if not a then
        a = CreateFrame("Button", nil, b)
        a:SetSize(ARROW_W, 25)
        local t = a:CreateTexture(nil, "ARTWORK")
        if UF.Look.has(SLIDER[dir]) then
            t:SetAtlas(SLIDER[dir], true)
            t:SetPoint(dir == 1 and "LEFT" or "RIGHT")        -- close to the end of the slider
        else
            t:SetSize(24, 24); t:SetPoint("CENTER"); t:SetTexture(ARROW[dir])
        end
    end
    a:SetScript("OnClick", function() b.ufStep(dir) end)
    return a
end

-- The words on a red button, which is as wide as they need, from least to most.
local function fitButton(go, words, least, most)
    local fs = go:GetFontString()
    if fs then fs:SetWordWrap(false); fs:SetWidth(0) end
    go:SetText(words)
    local w = tonumber(go:GetTextWidth()) or 0
    local wide = math.max(least, math.min(most, w + 30))
    go:SetWidth(wide)
    if fs and w > wide - 20 then fs:SetWidth(wide - 20) end
end

-- One line. spec: { label, kind = "toggle" | "step" | "action", get, set, text, step, share, run, desc, enabled }. share: how much of all there is, 0 to 1.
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
    b.label:SetPoint("LEFT", width < 420 and 12 or 24, 0)      -- a little further in than the headings of a page
    -- The column, from the right edge of the line: an arrow, then `mid` wide for the box or the slider (which ends at `right`), and the other arrow, which
    -- begins at `left`. A check box stands at `left` too, and a red button in the middle, or over all of it on a short line.
    local narrow = width < 420
    local mid, right = narrow and 76 or 200, -6 - ARROW_W - 4
    local left = right - mid - 5 - ARROW_W

    local function done() if after then after() end end
    local lit                -- shows that a red button is under the highlight or the mouse
    if spec.kind == "toggle" then
        local box = b:CreateTexture(nil, "ARTWORK")
        b.tick = b:CreateTexture(nil, "OVERLAY")
        if UF.Look.has("checkbox-minimal") and UF.Look.has("checkmark-minimal") then
            box:SetAtlas("checkbox-minimal", true); b.tick:SetAtlas("checkmark-minimal", true)
        else
            box:SetSize(24, 24); box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
            b.tick:SetSize(24, 24); b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        end
        box:SetPoint("LEFT", b, "RIGHT", left, 0)
        b.tick:SetPoint("CENTER", box, "CENTER", 0, 0)
        b.value = text(b, "GameFontNormal")
        b.value:SetPoint("LEFT", box, "RIGHT", 4, 0)
        b.label:SetPoint("RIGHT", box, "LEFT", -8, 0)
        b.ufStep = function()
            if val(spec.enabled) == false then return end
            spec.set()
            UF.Look.sound(spec.get() and "on" or "off")
            done()
        end
        b:SetScript("OnClick", b.ufStep)
    elseif spec.kind == "step" then
        b.fwd, b.back = arrow(b, 1, spec.share), arrow(b, -1, spec.share)
        b.fwd:SetPoint("RIGHT", -6, 0)
        b.back:SetPoint("LEFT", b, "RIGHT", left, 0)      -- the arrows stand in the same two columns on every line
        if spec.share then
            b.slider = UF.Look.slider(b, mid)
            b.slider:SetPoint("RIGHT", right, 0)
            b.value = text(b, "GameFontNormal", "RIGHT")
            b.value:SetPoint("RIGHT", b.back, "LEFT", 8, 0)
            b.label:SetPoint("RIGHT", b.value, "LEFT", -8, 0)
        else
            if UF.Look.has(CHOICE) then
                local box = b:CreateTexture(nil, "BORDER")      -- the art has a soft edge of 7 round the box itself, which is 25 high
                box:SetAtlas(CHOICE)
                box:SetPoint("TOPLEFT", b, "RIGHT", right - mid - 7, 19.5)
                box:SetPoint("BOTTOMRIGHT", b, "RIGHT", right + 7, -19.5)
            end
            b.value = text(b, "GameFontNormal", "CENTER")
            b.value:SetPoint("RIGHT", right - 10, 0)
            b.value:SetWidth(mid - 20)
            b.label:SetPoint("RIGHT", b.back, "LEFT", -6, 0)
        end
        b.ufStep = function(dir)
            if val(spec.enabled) == false then return end
            spec.step(dir or 1)
            UF.Look.sound("on")
            done()
        end
        b.ufBack = function() b.ufStep(-1) end
        b:SetScript("OnClick", function(_, button) b.ufStep(button == "RightButton" and -1 or 1) end)
    else
        local go = CreateFrame("Button", nil, b, "UIPanelButtonTemplate")
        go:SetHeight(22)
        go:SetPoint("RIGHT", narrow and -6 or right, 0)
        go:EnableMouse(false)                                  -- the line takes the click
        function go:SetWords(words) fitButton(self, words, narrow and -left - 6 or mid, narrow and 190 or 300) end
        b.value = go
        b.label:SetPoint("RIGHT", go, "LEFT", -8, 0)
        lit = function(on) if on then go:LockHighlight() else go:UnlockHighlight() end end
        local focus = b.ufFocus
        b.ufFocus = function(_, on) focus(b, on); lit(on) end
        b:SetScript("OnClick", function()
            if val(spec.enabled) == false then return end
            UF.Look.sound("press")
            spec.run()
            done()
        end)
    end

    if spec.secure then      -- pressed through a secure button of ours (its name), with A and with the mouse
        b.navSecure = spec.secure
        b:SetScript("OnShow", function() spec.watch(b, true) end)
        b:SetScript("OnHide", function() spec.watch(b, false) end)
        if b:IsVisible() then spec.watch(b, true) end
    end

    UF.Describe.fn(b, function() return val(spec.title) or val(spec.label), val(spec.desc) end)
    for _, a in ipairs(b.fwd and { b.fwd, b.back } or {}) do      -- the mouse on an arrow is on its line
        UF.Describe.part(a, b)
        a:HookScript("OnEnter", function() b:LockHighlight() end)
        a:HookScript("OnLeave", function() b:UnlockHighlight() end)
    end
    if lit then
        b:HookScript("OnEnter", function() lit(true) end)
        b:HookScript("OnLeave", function() lit(UF.Nav.focus == b) end)
    end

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
            if self.slider then self.slider:SetShare(spec.share()) end
        else
            self.value:SetWords(val(spec.text) or "")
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
    local sf = UF.Look.scroll(frame, 2 * R.H)
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf)
    local width = opts.width or 588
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
        UF.Look.sound(h and "on" or "off")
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
            local b = R.line(child, width - 8, it, function() P.refresh() end)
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
                    b:SetPoint("TOPLEFT", child, "TOPLEFT", 4, -y)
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

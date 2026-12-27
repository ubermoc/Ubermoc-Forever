----------------------------------------------------------------------
-- Ubermoc Forever: what each button does, inside the game's windows (UF.Hints, 1.4.114). The legend hung below a window and covered what was there.
-- A window of the game has two lanes of its own with room: the button bar under its content (ButtonFrameTemplate: the inset ends 26 above the bottom,
-- SharedUIPanelTemplates.xml) and the title bar (TitleContainer, 20 high). What stands in a lane now is measured, and the prompts go in the gaps between.
-- What a player knows best is left out first. Where even the important ones have no room (a single bag, a popup), the legend stays outside, on one row.
-- The prompts are not children of the window: some windows size themselves by their children.
----------------------------------------------------------------------
local _, UF = ...
local H = {}
UF.Hints = H

function H.on() return UF.DB().hintsInside ~= false end
function H.toggle() UF.DB().hintsInside = not H.on() end

local BETWEEN, MARGIN, MIN_GAP = 12, 6, 24
-- The free stretches of a lane. blocks: { { l, r } }, in any order.
function H.gaps(l, r, blocks)
    table.sort(blocks, function(a, b) return a[1] < b[1] end)
    local out, x = {}, l
    local function add(to) if to - x >= MIN_GAP then out[#out + 1] = { l = x, r = to } end end
    for _, b in ipairs(blocks) do
        if b[2] > l and b[1] < r then
            add(b[1] - MARGIN)
            x = math.max(x, b[2] + MARGIN)
        end
    end
    add(r)
    return out
end

-- The prompts, most important first: { pads, w, must }. measure(texts) gives the width of one.
local PLAIN = { PAD1 = "Select", PAD2 = "Close", PAD3 = "Right-click" }      -- known without being told
local ORDER = { "PAD3", "PAD4", "PAD1", "PAD2", "PADLSHOULDER", "PADLTRIGGER", "PADRSHOULDER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK", "PADBACK", "PADDUP" }
local PAIR = { PADLSHOULDER = "PADRSHOULDER", PADLTRIGGER = "PADRTRIGGER" }
function H.units(texts, measure)
    local out, plain, used = {}, {}, {}
    for _, pad in ipairs(ORDER) do
        if texts[pad] and not used[pad] then
            local u = { t = { [pad] = texts[pad] } }
            local other = PAIR[pad]
            if other and texts[pad] == "" and texts[other] then u.t[other], used[other] = texts[other], true end
            u.w = measure(u.t)
            u.must = (pad == "PAD1" or pad == "PAD2" or pad == "PAD3" or pad == "PAD4") and PLAIN[pad] ~= texts[pad]
            if PLAIN[pad] == texts[pad] or pad == "PADDUP" then plain[#plain + 1] = u else out[#out + 1] = u end
        end
    end
    for _, u in ipairs(plain) do out[#out + 1] = u end
    return out
end
-- Into the gaps, each prompt into the first with room: { { gap, texts } }, how many fit, and whether all that must be there are
local function fill(units, gaps)
    local got, n, ok = {}, 0, true
    for _, u in ipairs(units) do
        local at
        for i, g in ipairs(gaps) do
            local p = got[i] or { gap = g, texts = {}, w = 0 }
            local w = p.w + (p.w > 0 and BETWEEN or 0) + u.w
            if w <= g.r - g.l then got[i], p.w, at = p, w, p; break end
        end
        if at then
            n = n + 1
            for pad, t in pairs(u.t) do at.texts[pad] = t end
        elseif u.must then ok = false end
    end
    local out = {}
    for i = 1, #gaps do if got[i] then out[#out + 1] = got[i] end end
    return out, n, ok
end
-- The bottom bar when all of it fits there, else the title bar, else the one that holds more, else both; nil: outside
function H.pack(units, bottom, title)
    local both = {}
    for _, l in ipairs({ bottom, title }) do for _, g in ipairs(l) do both[#both + 1] = g end end
    local best, most = nil, 0
    for i, gaps in ipairs({ bottom, title, both }) do
        if i == 3 and best then break end                      -- in one place, unless what matters needs both
        local out, n, ok = fill(units, gaps)
        if ok and n > most then best, most = out, n end
        if most == #units then break end
    end
    return best
end
-- for the legend outside when it would need a second row
function H.short(texts)
    local out = {}
    for pad, t in pairs(texts) do if pad ~= "PADDUP" and PLAIN[pad] ~= t then out[pad] = t end end
    return next(out) and out or texts
end

----------------------------------------------------------------------
-- What stands in a lane
----------------------------------------------------------------------
local function number(v) if issecretvalue and issecretvalue(v) then return nil end return type(v) == "number" and v or nil end
local function rect(f)
    if not f.GetCenter then return nil end
    local cx, cy = f:GetCenter()
    local w, h, s = number(f:GetWidth()), number(f:GetHeight()), f.GetEffectiveScale and number(f:GetEffectiveScale()) or 1
    cx, cy = number(cx), number(cy)
    if not (cx and cy and w and h) or w <= 0 or h <= 0 then return nil end
    return { l = (cx - w / 2) * s, r = (cx + w / 2) * s, t = (cy + h / 2) * s, b = (cy - h / 2) * s, s = s }
end
local function visible(f) return f.IsShown and f:IsShown() end
local LIMIT = 1500
-- every button, text and small picture of the window that touches the lane { l, r, t, b }
function H.blocks(win, lane)
    local out, seen = {}, 0
    local function take(r)
        if r and r.b < lane.t and r.t > lane.b and r.r > lane.l and r.l < lane.r then out[#out + 1] = { r.l, r.r } end
    end
    local function text(fs)
        local r, w = rect(fs), number(fs:GetStringWidth())
        if not r or not w or w <= 0 then return end
        w = math.min(w * r.s, r.r - r.l)                       -- a title is as wide as its bar; what counts is its words
        local how = fs.GetJustifyH and fs:GetJustifyH() or "CENTER"
        local l = how == "LEFT" and r.l or how == "RIGHT" and r.r - w or (r.l + r.r - w) / 2
        r.l, r.r = l, l + w
        take(r)
    end
    local wide, high = (lane.r - lane.l) * 0.9, (lane.t - lane.b) * 2
    local function walk(f, depth)
        seen = seen + 1
        if seen > LIMIT or depth > 12 or f.IsForbidden and f:IsForbidden() or not visible(f) then return end
        local r = rect(f)
        if r and depth > 0 then
            if r.b > lane.t or r.t < lane.b then return end
            local name = f.GetName and f:GetName()
            if type(name) == "string" and name:find("^UbermocForever") then return end
            if r.r - r.l < wide and (f.IsMouseEnabled and f:IsMouseEnabled() and r.t - r.b < high * 2 or f.NineSlice and r.t - r.b < high) then take(r); return end
        end
        if f.GetRegions then
            for _, x in ipairs({ f:GetRegions() }) do
                if not (x.IsForbidden and x:IsForbidden()) and visible(x) then
                    if x.GetStringWidth then text(x)
                    else
                        local q = rect(x)
                        if q and q.r - q.l < wide / 2 and q.t - q.b < high then take(q) end
                    end
                end
            end
        end
        if f.GetChildren then
            for _, c in ipairs({ f:GetChildren() }) do if c ~= f.NineSlice then walk(c, depth + 1) end end
        end
    end
    walk(win, 0)
    return out
end

-- the two lanes of a window, each with its gaps in the window's own units from its bottom left corner
local function lanes(win)
    local w = rect(win)
    if not w then return end
    local s = w.s
    local function lane(l, r, t, b)
        local gaps = H.gaps(l, r, H.blocks(win, { l = l, r = r, t = t, b = b }))
        for _, g in ipairs(gaps) do g.l, g.r, g.y = (g.l - w.l) / s, (g.r - w.l) / s, ((t + b) / 2 - w.b) / s end
        return gaps
    end
    local bottom, title = {}, {}
    local inset = win.Inset
    local i = type(inset) == "table" and visible(inset) and rect(inset)
    if i and i.b - w.b >= 20 * s and i.b - w.b <= 60 * s then bottom = lane(w.l + 10 * s, w.r - 10 * s, w.b + 24 * s, w.b + 4 * s) end
    local bar = win.TitleContainer
    local c = type(bar) == "table" and visible(bar) and rect(bar)
    if c and c.t - c.b <= 40 * s then title = lane(c.l + 6 * s, c.r - 6 * s, c.t - 2 * s, c.b + 2 * s) end
    return bottom, title
end
H.lanes = lanes      -- for the offline test

----------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------
local host, legends, ruler, on, at, sig, bottom, title = nil, {}, nil, false, nil, nil, nil, nil
local function measure(texts)
    ruler:Set(texts)
    return number(ruler:GetWidth()) or 0
end
local function draw(win, packed)
    local s = (win:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    host:SetScale(s)
    host:SetFrameStrata(win:GetFrameStrata() or "HIGH")
    host:SetFrameLevel(math.min(9000, (win:GetFrameLevel() or 1) + 600))      -- over the title bar, which is at 510
    for i, p in ipairs(packed) do
        local l = legends[i] or UF.CreateLegend(host, true)
        legends[i] = l
        l:Set(p.texts)
        l:ClearAllPoints()
        l:SetPoint("CENTER", win, "BOTTOMLEFT", (p.gap.l + p.gap.r) / 2, p.gap.y)
        l:Show()
    end
    for i = #packed + 1, #legends do legends[i]:Hide() end
end
function H.hide()
    if on then host:Hide() end
    on, at, sig = false, nil, nil
end
-- True when the prompts stand inside the window. again: something may have changed since the last call.
function H.show(win, texts, again)
    if not H.on() or not texts then H.hide(); return false end
    if win == at and not again then return on end
    if not host then
        host = CreateFrame("Frame", "UbermocForeverHints", UIParent)
        host:SetSize(1, 1)
        host:SetPoint("BOTTOMLEFT")
        host:EnableMouse(false)
        host:Hide()
        ruler = UF.CreateLegend(host, true)
        ruler:SetAlpha(0)
        ruler:SetPoint("BOTTOMLEFT")
    end
    at = win
    local ok, a, b = UF.try("Button hints: the room in the window", lanes, win)
    bottom, title = ok and a or {}, ok and b or {}
    local packed = (#bottom > 0 or #title > 0) and H.pack(H.units(texts, measure), bottom, title) or nil
    if not packed then
        if on then host:Hide() end
        on = false
        return false
    end
    draw(win, packed)
    host:Show()
    on = true
    return true
end
function H._parts() return host, legends end      -- for the offline test

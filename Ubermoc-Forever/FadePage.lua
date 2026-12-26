----------------------------------------------------------------------
-- Ubermoc Forever: the Fading page of the options window.
-- Top: four presets. Left: a small picture of the screen with the big parts on it, each as see-through as it is out of combat, and under it every
-- part there is, in groups (one open at a time). Right: how visible the chosen part is, one setting per line (Rows.lua).
-- On a controller: the D-pad picks a part on the picture or in the list, A goes to its lines, left and right change a value, B goes back to the
-- part, X takes back the last change and Y hides the part for good.
----------------------------------------------------------------------
local ADDON, UF = ...
local P = {}
UF.FadePage = P

local ROW = 24
local COLW = 262
local LISTW = COLW - 16         -- the list, with its scroll bar beside it
local PIC_H = 150
local page, scroll, listChild, headers, items, openCat, sel
local cards, picture, boxes, lines, titleFS, foundFS, moreOpen
local byKey = UF.Fade.byKey

-- A line of the list, in the look of the game's Settings (Look.lua)
local function listButton(w, h, font, indent)
    local b = CreateFrame("Button", nil, listChild)
    b:SetSize(w, h)
    local fs = b:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("LEFT", indent, 0)
    fs:SetPoint("RIGHT", -8, 0)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    b:SetFontString(fs)
    return b
end

-- An element the gamepad layout hides for good (the game's bottom art while the layout is on) has no setting to offer: it is not listed.
local function offered(e)
    local fc = UF.Fade.forced and UF.Fade.forced[e.key]
    return not (fc and fc())
end
local function categoryOffered(c)
    for _, e in ipairs(c.elements) do if offered(e) then return true end end
    return false
end
local function categoryOf(e)
    for ci, c in ipairs(UF.Fade.CATEGORIES) do for _, x in ipairs(c.elements) do if x == e then return ci end end end
end

-- The parts on the picture: where they are on a screen, as shares of its width and height from the top left.
local function gamepadBar() return UF.GamepadBar and UF.GamepadBar.cfg().on and true or false end
local PICTURE = {
    { key = "player", label = "Player", x = 0.03, y = 0.09, w = 0.27, h = 0.15 },
    { key = "target", label = "Target", x = 0.33, y = 0.09, w = 0.27, h = 0.15 },
    { key = "buffs", label = "Buffs", x = 0.62, y = 0.05, w = 0.15, h = 0.13 },
    { key = "minimap", label = "Map", x = 0.79, y = 0.04, w = 0.19, h = 0.3 },
    { key = "tracker", label = "Quests", x = 0.76, y = 0.38, w = 0.22, h = 0.28 },
    { key = "castbar", label = "Cast bar", x = 0.34, y = 0.68, w = 0.32, h = 0.12 },
    { key = "chat", label = "Chat", x = 0.02, y = 0.64, w = 0.28, h = 0.32 },
    { key = "mainbar", label = "Action bar", x = 0.32, y = 0.84, w = 0.36, h = 0.13, when = function() return not gamepadBar() end },
    { key = "gbar", label = "Gamepad bar", x = 0.31, y = 0.84, w = 0.38, h = 0.13, when = gamepadBar },
    { key = "bags", label = "Bags", x = 0.8, y = 0.84, w = 0.18, h = 0.13 },
}

local function layout()
    local y = 0
    for ci, c in ipairs(UF.Fade.CATEGORIES) do
        local h = headers[ci]
        local catOn = categoryOffered(c)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", listChild, "TOPLEFT", 0, -y)
        h.fadeY = y
        h:SetText(c.name)
        h:SetOpen(openCat == ci)
        h:SetShown(catOn)
        if catOn then y = y + ROW + 2 end
        for ei, e in ipairs(c.elements) do
            local b = items[ci][ei]
            if openCat == ci and catOn and offered(e) then
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", listChild, "TOPLEFT", 18, -y)
                b.fadeY = y
                b:Show()
                y = y + ROW
            else
                b:Hide()
            end
        end
        if openCat == ci and catOn then y = y + 4 end
    end
    listChild:SetHeight(math.max(y, 10))
end

-- Scrolls the list so a button of it is in view.
function P.reveal(b)
    if not (scroll and b and b.fadeY) then return end
    local viewH = scroll:GetHeight() or 0
    local range = math.max(0, (listChild:GetHeight() or 0) - viewH)
    local cur = scroll:GetVerticalScroll() or 0
    local top, bottom = b.fadeY, b.fadeY + ROW
    if top < cur then cur = top elseif bottom > cur + viewH then cur = bottom - viewH end
    scroll:SetVerticalScroll(math.max(0, math.min(range, cur)))
end

-- how visible a part is out of combat right now, for the picture
local IDLE = { idle = true }
local function shownAt(key)
    local v = UF.Fade.goal(key, IDLE)
    return v == nil and 1 or v
end

function P.refresh()
    if not page then return end
    local F = UF.Fade
    if sel and not offered(sel) then
        sel = nil
        for _, c in ipairs(F.CATEGORIES) do
            for _, e in ipairs(c.elements) do if not sel and offered(e) then sel = e end end
        end
    end
    layout()
    for ci, c in ipairs(F.CATEGORIES) do
        for ei, e in ipairs(c.elements) do
            local b = items[ci][ei]
            local fs = b:GetFontString()
            if fs then
                if F.found(e) == 0 then fs:SetTextColor(0.5, 0.5, 0.5)
                elseif F.get(e.key) ~= nil then fs:SetTextColor(1, 0.82, 0)
                else fs:SetTextColor(1, 1, 1) end
            end
            b:SetText(e.label)
            b.on:SetShown(sel == e)
        end
    end
    local now = F.preset()
    for _, c in ipairs(cards) do
        c.mark:SetShown(c.preset.key == now)
        if c.preset.key == "own" then
            local n = F.countSet(now ~= "own" and (UF.DB().fadeOwn or {}) or nil)
            c.sub:SetText(n == 1 and "1 part set" or (n .. " parts set"))
        end
    end
    for _, b in ipairs(boxes) do
        b:SetShown((not b.part.when or b.part.when()) and offered(byKey[b.part.key]))
        local a = shownAt(b.part.key)
        b.boxFill:SetAlpha(0.15 + 0.85 * a)
        b.text:SetAlpha(0.35 + 0.65 * a)
        b.chosen:SetShown(sel == byKey[b.part.key])
    end
    titleFS:SetText(sel and sel.label or "Pick a part on the left")
    local found, total = 1, 1
    if sel then found, total = F.found(sel) end
    foundFS:SetText(found == 0 and "Not in this game" or (found < total and ("Found " .. found .. " of " .. total .. " pieces") or ""))
    for _, l in ipairs(lines) do l:Refresh() end
    P.layoutLines()
    UF.Describe.refresh()
end

local function choose(e, open)
    sel = e
    if open then openCat = categoryOf(e) or openCat end
    P.refresh()
end

function P.build(parent, inset)
    if page then return page end
    local F, R, D = UF.Fade, UF.Rows, UF.Describe
    page = CreateFrame("Frame", nil, parent)
    page:SetPoint("TOPLEFT", inset, "TOPLEFT", 10, -8)
    page:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -8, 8)
    page:Hide()

    -- The presets
    cards = {}
    for i, p in ipairs(F.PRESETS) do
        local b = CreateFrame("Button", nil, page)
        b:SetSize(142, 42)
        b:SetPoint("TOPLEFT", page, "TOPLEFT", (i - 1) * 148, 0)
        UF.Look.well(b)
        b.mark = CreateFrame("Frame", nil, b)
        b.mark:SetAllPoints(b)
        UF.Look.art(b.mark, "ARTWORK", "Options_List_Active", 0.5, 0.36, 0.08, 0.45)
        R.focusBox(b)
        local top = CreateFrame("Frame", nil, b)      -- the words above the fills
        top:SetAllPoints(b)
        b.name = top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        b.name:SetPoint("TOPLEFT", 8, -6); b.name:SetText(p.name)
        b.sub = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        b.sub:SetPoint("BOTTOMLEFT", 8, 7); b.sub:SetText(p.text); b.sub:SetWordWrap(false)
        b.preset = p
        b:SetScript("OnClick", function() UF.Look.sound("on"); F.applyPreset(p.key); P.refresh() end)
        D.set(b, p.name, p.key == "own" and "Your own settings, the way you left them. They are put aside while a preset is on and come back when you choose this."
            or (p.text .. ". This sets the action bars, unit frames, buffs, cast bars, minimap and quest list together. You can change single parts afterwards. Your own settings are kept: choose My own to get them back."))
        cards[i] = b
    end

    -- The picture
    picture = CreateFrame("Frame", nil, page)
    picture:SetSize(COLW, PIC_H)
    picture:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -50)
    UF.Look.rim(page, picture)
    local sky = R.color(picture, "BACKGROUND", 0.33, 0.43, 0.5, 1)
    sky:SetPoint("TOPLEFT"); sky:SetPoint("TOPRIGHT"); sky:SetHeight(PIC_H * 0.55)
    local land = R.color(picture, "BACKGROUND", 0.25, 0.31, 0.19, 1)
    land:SetPoint("BOTTOMLEFT"); land:SetPoint("BOTTOMRIGHT"); land:SetHeight(PIC_H * 0.45)
    boxes = {}
    for i, part in ipairs(PICTURE) do
        local b = CreateFrame("Button", nil, picture)
        b:SetSize(part.w * COLW, part.h * PIC_H)
        b:SetPoint("TOPLEFT", picture, "TOPLEFT", part.x * COLW, -part.y * PIC_H)
        R.box(b, { 0.1, 0.09, 0.08, 1 }, { 0.62, 0.5, 0.28, 0.8 })
        b.chosen = CreateFrame("Frame", nil, b)
        b.chosen:SetAllPoints(b)
        R.box(b.chosen, { 0.55, 0.12, 0.08, 0.35 }, { 0.8, 0.62, 0.2, 1 })
        R.focusBox(b)
        local top = CreateFrame("Frame", nil, b)
        top:SetAllPoints(b)
        b.text = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        b.text:SetPoint("CENTER"); b.text:SetText(part.label); b.text:SetWordWrap(false)
        b.part = part
        b.pick = byKey[part.key]
        b:SetScript("OnClick", function() UF.Look.sound("on"); choose(b.pick, true); P.edit(b) end)
        D.fn(b, function() return b.pick.label, "How visible this is out of combat shows in the picture: " .. math.floor(shownAt(part.key) * 100 + 0.5) .. "%. A changes it, on the right. X takes back your last change, Y hides it for good." end)
        boxes[i] = b
    end

    -- Every part, in groups
    scroll = UF.Look.scroll(page, 3 * ROW)
    scroll:SetPoint("TOPLEFT", picture, "BOTTOMLEFT", 0, -10)
    scroll:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)
    scroll:SetWidth(LISTW)
    listChild = CreateFrame("Frame", nil, scroll)
    listChild:SetSize(LISTW, 10)
    scroll:SetScrollChild(listChild)
    headers, items = {}, {}
    openCat = nil
    for ci, c in ipairs(F.CATEGORIES) do
        local h = listButton(LISTW, ROW, "GameFontNormal", 10)
        UF.Look.bar(h)
        R.focusBox(h)
        h:SetScript("OnClick", function() openCat = (openCat ~= ci) and ci or nil; UF.Look.sound(openCat and "on" or "off"); P.refresh(); P.reveal(h) end)
        D.set(h, c.name, "A group of parts of the game's screen. A opens or closes it; one group is open at a time.")
        headers[ci] = h
        items[ci] = {}
        for ei, e in ipairs(c.elements) do
            local b = listButton(LISTW - 18, ROW - 2, "GameFontHighlight", 10)
            b.on = UF.Look.art(b, "BACKGROUND", "Options_List_Active", 1, 0.82, 0.12, 0.2)
            UF.Look.art(b, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.1)
            R.focusBox(b)
            b:Hide()
            b.pick = e
            b:SetScript("OnClick", function() UF.Look.sound("on"); choose(e); P.edit(b) end)
            D.set(b, e.label, "A changes how visible this is, on the right. Gold: you have changed it. Grey: this game does not have it. X takes back your last change, Y hides it for good.")
            items[ci][ei] = b
        end
    end
    sel = byKey.player

    -- The lines of the chosen part
    local LX = COLW + 14
    titleFS = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleFS:SetPoint("TOPLEFT", page, "TOPLEFT", LX + 4, -52)
    titleFS:SetWordWrap(false)
    foundFS = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    foundFS:SetPoint("TOPRIGHT", page, "TOPLEFT", LX + 312, -56)
    local key = function() return sel.key end
    local name = function() return (sel.label:gsub(" %(all of it%)", ""):gsub("^%u", string.lower)) end
    local spec = UF.Pages.opacityLines(key, name)
    local function add(t) spec[#spec + 1] = t end
    local function group() return categoryOf(sel) and F.CATEGORIES[categoryOf(sel)] end
    add({ label = "Hide for good", kind = "toggle", get = function() return F.hidden(sel.key) end, set = function() F.toggleHide(sel.key) end,
        desc = function() return "Keeps the " .. name() .. " invisible all the time, whatever happens and wherever the mouse is." end })
    add({ label = "Reset this part", kind = "action", text = "Reset", run = function() F.reset(sel.key) end, enabled = function() return F.get(sel.key) ~= nil end,
        desc = function() return "Removes every opacity setting of the " .. name() .. ", so it looks the way the game has it." end })
    add(UF.Pages.undoLine())
    add({ label = "More", kind = "action", text = function() return moreOpen and "Close" or "Open" end, run = function() moreOpen = not moreOpen end,
        desc = "Copy these settings to other parts, how visible parts get under the mouse, and a reset of everything here." })
    local few = #spec
    add({ label = "Copy", kind = "action", text = function() return F.hasClipboard() and ("Copied: " .. tostring(F.clipboardFrom())) or "Copy" end, run = function() F.copy(sel.key) end,
        desc = "Remembers these settings, so you can put them on another part with Paste." })
    add({ label = "Paste", kind = "action", text = "Paste", run = function() F.paste(sel.key) end, enabled = F.hasClipboard, desc = "Puts the settings you copied on this part." })
    add({ label = "Use on the whole group", kind = "action", text = "Apply", run = function() F.applyToList(sel.key) end, enabled = function() return group() ~= nil end,
        desc = function() local g = group(); return "Gives every other part in " .. (g and g.name or "the group") .. " the same settings as this one." end })
    add({ label = "Mouse over (all)", kind = "step", text = function() return F.mouse() == nil and "Off" or F.percentText(F.mouse()) end, share = function() return F.mouse() end, step = F.turnMouse,
        desc = "How visible a faded part gets while the mouse is over it, never less than its own value. Off: the mouse changes nothing. A part hidden for good stays hidden." })
    add({ label = "Reset all fading", kind = "action", text = "Reset", run = F.resetAll,
        desc = "Removes the settings of every part on this page, so nothing here fades. The Bars and chat page keeps its own. While a preset is on, My own keeps your own settings. Undo brings everything back." })
    lines = {}
    for i, s in ipairs(spec) do
        local b = R.line(page, 316, s, P.refresh)
        b.more = i > few
        lines[i] = b
    end
    function P.layoutLines()      -- only what can be used now, one under the other
        local n = 0
        for _, b in ipairs(lines) do
            local on = R.usable(b.spec) and (moreOpen or not b.more)
            if on then
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", page, "TOPLEFT", LX, -76 - n * R.H)
                n = n + 1
            end
            b:SetShown(on)
        end
        R.keepFocus(lines)
    end
    P.refresh()
    return page
end

function P.frame() return page end

-- The rows of buttons, top to bottom (used by the tests and to find what the D-pad can reach).
function P.navRows()
    local out = {}
    if not page then return out end
    out[1] = { cards[1], cards[2], cards[3], cards[4] }
    for _, b in ipairs(boxes) do if b:IsShown() then out[#out + 1] = { b } end end
    for ci, c in ipairs(UF.Fade.CATEGORIES) do
        if categoryOffered(c) then
            out[#out + 1] = { headers[ci] }
            if openCat == ci then
                for ei, e in ipairs(c.elements) do if offered(e) then out[#out + 1] = { items[ci][ei] } end end
            end
        end
    end
    for _, l in ipairs(lines) do if l:IsShown() then out[#out + 1] = { l } end end
    return out
end

-- Moving by position: the nearest button in the direction pressed.
-- cands: { { b = button, cx = x, cy = y } ... } (y grows upward, as on screen). Pure, so it can be tested.
function P.pick(cands, fx, fy, dir)
    local best, bestScore
    for _, c in ipairs(cands) do
        local dx, dy = c.cx - fx, c.cy - fy
        local along, across
        if dir == "RIGHT" then along, across = dx, dy
        elseif dir == "LEFT" then along, across = -dx, dy
        elseif dir == "UP" then along, across = dy, dx
        else along, across = -dy, dx end
        if along > 4 then
            local score = along + 3 * math.abs(across)
            if not bestScore or score < bestScore then best, bestScore = c.b, score end
        end
    end
    return best
end

local function lineAt(b) for i, l in ipairs(lines or {}) do if l == b then return i end end end
local function lineFrom(i, dir) while lines[i] do if lines[i]:IsShown() then return lines[i] end i = i + dir end end
P.onLine = function() return lineAt(UF.Nav.focus) ~= nil end

-- A on a part: to its first line; B there: back to the part.
local cameFrom
function P.edit(from) cameFrom = from; if UF.Nav.focus == from then UF.Nav.SetFocus(lineFrom(1, 1)) end end
function P.back()
    if not P.onLine() then return false end
    local b = cameFrom and cameFrom:IsVisible() and cameFrom or P.firstElement()
    UF.Nav.SetFocus(b); P.reveal(b)
    return true
end
-- the part under the highlight (or the chosen one while the highlight is on a line)
local function partHere()
    if P.onLine() then return sel end
    return UF.Nav.focus and UF.Nav.focus.pick
end
function P.hideHere()
    local e = partHere()
    if not e then return false end
    UF.Fade.toggleHide(e.key)
    UF.Look.sound(UF.Fade.hidden(e.key) and "on" or "off")
    choose(e)
    return true
end
function P.undoHere()
    if not UF.Fade.undo() then return false end
    UF.Look.sound("on")
    P.refresh()
    return true
end

-- extra: the buttons of the window above the page (the tabs).
function P.move(dir, extra)
    local Nav = UF.Nav
    local focus = Nav.focus
    local i = lineAt(focus)
    if i then      -- in the lines: up and down only; left and right change the value (Options.lua)
        if dir == "UP" then Nav.SetFocus(lineFrom(i - 1, -1) or cards[3])
        elseif dir == "DOWN" then Nav.SetFocus(lineFrom(i + 1, 1))
        elseif dir == "LEFT" then P.back() end
        return true
    end
    local all = {}
    for _, row in ipairs(P.navRows()) do for _, b in ipairs(row) do if not lineAt(b) then all[#all + 1] = b end end end
    for _, b in ipairs(extra or {}) do if b and b.IsVisible and b:IsVisible() then all[#all + 1] = b end end
    local known = false
    for _, b in ipairs(all) do if b == focus then known = true end end
    if not (focus and known and focus:IsVisible()) then
        local first = P.firstElement()
        Nav.SetFocus(first); P.reveal(first)
        return true
    end
    -- the list scrolls, so inside it up and down go by the order, not by where things are on the screen
    if focus.fadeY and (dir == "UP" or dir == "DOWN") then
        local list, at = {}, nil
        for _, b in ipairs(all) do if b.fadeY then list[#list + 1] = b; if b == focus then at = #list end end end
        local nxt = list[at + (dir == "DOWN" and 1 or -1)]
        if nxt then Nav.SetFocus(nxt); P.reveal(nxt); return true end
        if dir == "DOWN" then return true end
    end
    local fx, fy = focus:GetCenter()
    if not fx then return false end
    local cands = {}
    for _, b in ipairs(all) do
        if b ~= focus and not (b.fadeY and focus.fadeY) then
            local cx, cy = b:GetCenter()
            if cx then cands[#cands + 1] = { b = b, cx = cx, cy = cy } end
        end
    end
    local nxt
    if dir == "DOWN" and not focus.fadeY then      -- below the picture is the list: its first group
        local inPicture = {}
        for _, c in ipairs(cands) do if not c.b.fadeY then inPicture[#inPicture + 1] = c end end
        nxt = P.pick(inPicture, fx, fy, dir)
        if not nxt then for _, b in ipairs(all) do if b.fadeY and not nxt then nxt = b end end end
    else
        nxt = P.pick(cands, fx, fy, dir)
    end
    if nxt then Nav.SetFocus(nxt); P.reveal(nxt)
    elseif dir == "RIGHT" and focus.pick then focus:Click() end
    return true
end

-- Where the highlight starts: the chosen part on the picture, else in the list, else the first preset.
function P.firstElement()
    for _, b in ipairs(boxes or {}) do if b.pick == sel and b:IsShown() then return b end end
    for ci, c in ipairs(UF.Fade.CATEGORIES) do
        for ei, e in ipairs(c.elements) do if e == sel and items[ci][ei]:IsShown() then return items[ci][ei] end end
    end
    return cards and cards[1]
end

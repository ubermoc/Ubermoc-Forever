----------------------------------------------------------------------
-- Ubermoc Forever: options window
-- One window, opened from the game menu (see Menu.lua), with a tab for each page. The first page is the controller binds: pick a layer (nothing
-- held, the Shift button held, the Ctrl button held, both), choose a row to change what that button does, X clears the row, Y sets the defaults.
-- The other pages are lists of settings, one per line (Pages.lua, Rows.lua), and Fading (FadePage.lua).
--
-- It is laid out the way the game lays out its own windows (Blizzard_SharedXML ButtonFrameTemplate): the game's top tabs, the page inside the
-- frame's marble inset with a panel on its right that says what the highlighted setting does (and shows a picture where that helps), and the
-- legend in the bottom bar. Every piece of text in a list is one line, so nothing can wrap into the row below it.
----------------------------------------------------------------------
local _, UF = ...

local WIN_W, WIN_H = 920, 606
local SIDE_W = 270            -- the panel on the right
local ROW_H = 30
local LIST_W = 588            -- width of the bind rows
local win, inset, content, picker, legend, info, layerButtons, rows, hovered
local area                     -- the part of the inset the pages use (the rest is the panel on the right)
local layer = 1
local pageNo = 1
local undoBtn, tabs
local PAGES = {
    { name = "Binds", text = "What every controller button does, on each of the four layers." },
    { key = "screen", name = "Bars and chat", text = "The gamepad bar and the chat: size, place, what they show, and how visible they are." },
    { name = "Fading", text = "How visible each part of the screen is in a fight, out of a fight and on a flight path." },
    { key = "quests", name = "Quests", text = "The quest arrow, the leveling guide, your quest log and the map." },
    { key = "combat", name = "Combat", text = "What nameplates show, the dot in the middle, and macros for your class." },
    { key = "bags", name = "Bags and gear", text = "Loot, vendors, full bags, and better gear you pick up." },
    { key = "game", name = "Game", text = "The controller in the game's windows, the camera, graphics, and what to do when something is wrong." },
}
function UF.optionsLayer() return layer end
function UF.optionsPage() return pageNo end   -- for the offline test
function UF.optionsPages() return PAGES end

StaticPopupDialogs["UBERMOCFOREVER_RESET"] = {
    text = "Set every controller bind to the default for %s?\n\nUndo brings your own binds back.",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        if UF.applyDefaults() then UF.say("Controller binds set to the default. Undo on the Binds page brings the old ones back.") end
        if UF.RefreshOptions then UF.RefreshOptions() end
    end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}

local function oneLine(fs)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    return fs
end

local function actionText(combo, pad)
    local a = UF.actionOf(combo)
    if a then return UF.actionName(a) end
    -- the game's Escape button, with nothing bound on this layer, shows as Exit
    if UF.isExitRow(combo, pad) then return "Exit (Escape)" end
    return "|cffa0a0a0Not bound|r"
end

local function rowVisible(pad)
    if UF.isModifierButton(pad) then return false end
    if pad:find("^PADPADDLE") and not (UF.activeSet() == "steam" or UF.hasPaddles) then return false end
    return true
end

function UF.RefreshOptions()
    if not win then return end
    local setId = UF.activeSet()
    local d = UF.DB()
    local set = UF.SETS[setId]
    local page = PAGES[pageNo]
    if pageNo == 3 then UF.FadePage.refresh() elseif page.built then page.built.refresh() end
    if undoBtn then undoBtn:SetEnabled(UF.canUndoDefaults()) end
    info:SetText((set and set.name or "?") .. (d.layout == "auto" and " (detected)" or " (chosen)"))
    -- A short name on the button, sized to fit: the full name is beside the tabs.
    win.controllerBtn:SetText(d.layout == "auto" and "Auto" or (set and set.short or "?"))
    win.controllerBtn:SetWidth(math.max(110, math.min(190, (win.controllerBtn:GetTextWidth() or 0) + 28)))

    -- layer buttons: what to hold
    local okS, sp = pcall(GetCVar, "GamePadEmulateShift")
    local okC, cp = pcall(GetCVar, "GamePadEmulateCtrl")
    local sg = (okS and sp and sp ~= "NONE") and UF.legendGlyph(sp, 18) or "Shift"
    local cg = (okC and cp and cp ~= "NONE") and UF.legendGlyph(cp, 18) or "Ctrl"
    layerButtons[1]:SetText("Base")
    layerButtons[2]:SetText("Hold " .. sg)
    layerButtons[3]:SetText("Hold " .. cg)
    layerButtons[4]:SetText("Hold " .. sg .. cg)
    -- the chosen layer shows as a pressed button; the highlight is kept for the button the D-pad is on
    for i, b in ipairs(layerButtons) do
        if i == layer then b:SetButtonState("PUSHED", true) else b:SetButtonState("NORMAL", false) end
        if b.ufGlow then b.ufGlow:SetShown(i == layer) end
    end

    local y = 0
    for _, row in ipairs(rows) do
        if rowVisible(row.pad) then
            row:Show()
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            y = y + ROW_H
            row.glyph:SetText(UF.glyph(row.pad, setId))
            row.action:SetText(actionText(UF.combo(layer, row.pad), row.pad))
        else
            row:Hide()
        end
    end
    content:SetHeight(math.max(y, 1))
    legend:Refresh()
end

----------------------------------------------------------------------
-- Choosing an action
----------------------------------------------------------------------
-- The game's own binding categories, the way its Key Bindings page reads them (Blizzard_SettingsDefinitions_Frame):
-- GetBinding gives the name of the header text ("BINDING_HEADER_MOVEMENT"), which is looked up to get the words; a
-- binding with no category at all belongs to "Other"; entries whose action starts with HEADER or PREFACE are spacers
-- and notes, not actions. (A binding with no category used to break this list: a nil can't be a table key.)
local function collectGroups()
    local groups, byTitle = {}, {}
    local other = _G.BINDING_HEADER_OTHER or "Other"
    for i = 1, (GetNumBindings() or 0) do
        local cmd, cat = GetBinding(i)
        if cmd and not cmd:find("^HEADER") and not cmd:find("^PREFACE") then
            local title = other
            if cat then
                local text = _G[tostring(cat)]
                if type(text) ~= "string" then text = _G["BINDING_HEADER_" .. tostring(cat)] end
                title = type(text) == "string" and text or tostring(cat)
            end
            local g = byTitle[title]
            if not g then
                g = { title = title, cmds = {} }
                byTitle[title] = g
                groups[#groups + 1] = g
            end
            g.cmds[#g.cmds + 1] = cmd
        end
    end
    return groups
end

local HEAD_H, ITEM_H = 28, 26

local function buildPicker()
    -- The game's own inset (marble background and border) laid exactly over the window's inset, so it covers the list
    -- underneath completely. Falls back to plain black if the template is missing.
    local ok, f = pcall(CreateFrame, "Frame", nil, win, "InsetFrameTemplate")
    picker = ok and f or CreateFrame("Frame", nil, win)
    -- Drawn in a higher layer than the window, not just a higher level: in the game a raised level alone left the rows and
    -- layer buttons drawing on top of the picker. Its children are created after this, so they follow it.
    picker:SetFrameStrata("FULLSCREEN_DIALOG")
    picker:SetFrameLevel(100)
    picker:SetAllPoints(area)
    local black = picker:CreateTexture(nil, "BACKGROUND", nil, -8)
    black:SetAllPoints()
    black:SetColorTexture(0, 0, 0, 1)
    picker:EnableMouse(true)
    picker:Hide()

    picker.head = oneLine(picker:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"))
    picker.head:SetPoint("TOPLEFT", 14, -14)

    local cancel = CreateFrame("Button", nil, picker, "UIPanelButtonTemplate")
    cancel:SetSize(90, 22)
    cancel:SetPoint("TOPRIGHT", -10, -8)
    cancel:SetText(CANCEL or "Cancel")
    cancel:SetScript("OnClick", function() UF.Look.sound("off"); picker:Hide() end)
    picker.cancel = cancel

    local sf = UF.Look.scroll(picker, 2 * ITEM_H)
    sf:SetPoint("TOPLEFT", 8, -42)
    sf:SetPoint("BOTTOMRIGHT", -28, 8)
    local list = CreateFrame("Frame", nil, sf)
    list:SetSize(LIST_W, 10)
    sf:SetScrollChild(list)
    picker.list, picker.scroll = list, sf

    -- One line of the list: highlight on hover, text on one line.
    local function newLine(parent, height, font, indent)
        local b = CreateFrame("Button", nil, parent)
        b:SetSize(LIST_W - 8, height)
        local t = oneLine(b:CreateFontString(nil, "OVERLAY", font))
        t:SetPoint("LEFT", indent, 0)
        t:SetPoint("RIGHT", -8, 0)
        b:SetFontString(t)
        b.label = t
        b.navScroll = sf
        UF.Look.art(b, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.12)
        UF.Rows.focusBox(b)
        return b
    end

    -- Lay the list out: the Exit line, then every category; only the open category shows its actions.
    local function relayout()
        local y = 0
        picker.groups = picker.groups or {}
        if picker.exit then
            picker.exit:Show()
            picker.exit:ClearAllPoints()
            picker.exit:SetPoint("TOPLEFT", 8, -y)
            y = y + ITEM_H + 6
        end
        for _, g in ipairs(picker.groups) do
            g.header:ClearAllPoints()
            g.header:SetPoint("TOPLEFT", 8, -y)
            g.header:SetOpen(g.open)
            y = y + HEAD_H
            for _, b in ipairs(g.items) do
                if g.open then
                    b:Show()
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", 8, -y)
                    y = y + ITEM_H
                else
                    b:Hide()
                end
            end
        end
        list:SetHeight(y + 10)
    end

    -- Opening a category closes the one that was open: one at a time.
    local function toggle(g)
        local was = g.open
        for _, other in ipairs(picker.groups) do other.open = false end
        g.open = not was
        UF.Look.sound(g.open and "on" or "off")
        relayout()
        -- keep the highlight on the header and in view once the layout has settled
        C_Timer.After(0, function()
            if picker:IsShown() then UF.Nav.SetFocus(g.header) end
        end)
    end

    local function choose(cmd)
        if not UF.setBind(UF.combo(layer, picker.pad), cmd) then return end
        UF.Look.sound("on")
        picker:Hide()
        UF.RefreshOptions()
    end

    local function build()
        picker.groups = {}

        -- Exit first, so it is there even if the categories cannot be built
        local exit = newLine(list, ITEM_H, "GameFontHighlight", 12)
        exit.label:SetText("Exit / game menu (Start)")
        exit:SetScript("OnClick", function() choose(UF.START_BIND) end)
        picker.exit = exit

        local okGroups, groups = pcall(collectGroups)
        if not okGroups then
            UF.say("The list of actions could not be read: " .. tostring(groups))
            UF.check("Action list", false, tostring(groups))
            picker.built = true
            return
        end
        picker.groups = groups
        picker.built = true

        for _, g in ipairs(picker.groups) do
            local h = newLine(list, HEAD_H, "GameFontNormal", 12)
            UF.Look.bar(h)
            h.label:SetText(g.title)
            h:SetScript("OnClick", function() toggle(g) end)
            g.header, g.items, g.open = h, {}, false
            for _, cmd in ipairs(g.cmds) do
                local b = newLine(list, ITEM_H, "GameFontHighlight", 40)
                b.label:SetText(UF.actionName(cmd))
                b:SetScript("OnClick", function() choose(cmd) end)
                g.items[#g.items + 1] = b
            end
        end
    end

    -- The rows the D-pad walks, top to bottom: Cancel, Exit, then each category and, under the open one, its actions.
    function picker.navRows()
        local out = { { cancel } }
        if picker.exit and picker.exit:IsShown() then out[#out + 1] = { picker.exit } end
        for _, g in ipairs(picker.groups or {}) do
            out[#out + 1] = { g.header }
            if g.open then
                for _, b in ipairs(g.items) do out[#out + 1] = { b } end
            end
        end
        return out
    end

    function picker:Open(pad)
        self.pad = pad
        self.head:SetText("Choose what " .. UF.glyph(pad) .. " does")
        if not self.built then
            local ok, err = pcall(build)
            if not ok then
                self.built = false   -- try again next time
                UF.say("The list of actions could not be built: " .. tostring(err))
                UF.check("Action list", false, tostring(err))
            end
        end
        for _, g in ipairs(self.groups or {}) do g.open = false end   -- every category starts closed
        relayout()
        -- The list underneath is hidden while the picker is open, so nothing can show through or draw over it.
        win.scroll:Hide()
        for _, b in ipairs(layerButtons) do b:Hide() end
        self:Show()
        sf:SetVerticalScroll(0)
        legend:Set({ PAD1 = "Select", PAD2 = "Cancel" })
        UF.Nav.ClearFocus()
        UF.Nav.SetFocus(self.exit or ((self.groups or {})[1] and self.groups[1].header) or cancel)
    end
    picker:SetScript("OnHide", function()
        win.scroll:Show()
        for _, b in ipairs(layerButtons) do b:Show() end
        -- back on the row that was being changed
        UF.Nav.ClearFocus()
        for _, r in ipairs(rows) do
            if r.pad == picker.pad and r:IsShown() then UF.Nav.SetFocus(r.btn); break end
        end
        if win and win:IsShown() then
            win.resetLegend()
        end
    end)
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
-- Select reloads the UI while this window is open (and only then: the button is the window's, see Nav.Push). A secure button of the game's runs its own
-- /reload, the way Move bars runs /editmode, so the press never goes through our code.
UF.RELOAD_BUTTON = "UbermocForeverReload"
local reloadBtn = CreateFrame("Button", UF.RELOAD_BUTTON, UIParent, "SecureActionButtonTemplate")
reloadBtn:RegisterForClicks("AnyUp")
reloadBtn:SetAttribute("useOnKeyDown", false)
reloadBtn:SetAttribute("type", "macro")
reloadBtn:SetAttribute("macrotext", _G.SLASH_RELOAD1 or "/reload")

local function makeWindow()
    local f
    local ok = pcall(function() f = CreateFrame("Frame", "UbermocForeverOptions", UIParent, "ButtonFrameTemplate") end)
    if ok and f then
        if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, f) end
        if f.SetTitle then UF.try("Options.title", f.SetTitle, f, UF.windowTitle()) end
    else
        f = CreateFrame("Frame", "UbermocForeverOptions", UIParent, "BackdropTemplate")
        UF.Look.dialog(f)
        local t = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        t:SetPoint("TOP", 0, -16)
        t:SetText(UF.windowTitle())
        local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        x:SetPoint("TOPRIGHT", -4, -4)
    end
    f:SetSize(WIN_W, WIN_H)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    return f
end

-- The frame's own inset, or one made the same way (ButtonFrameTemplate: top left 4,-60, bottom right -6,26).
local function makeInset()
    if win.Inset then return win.Inset end
    local ok, f = pcall(CreateFrame, "Frame", nil, win, "InsetFrameTemplate")
    local i = ok and f or CreateFrame("Frame", nil, win)
    i:SetPoint("TOPLEFT", 4, -60)
    i:SetPoint("BOTTOMRIGHT", -6, 26)
    return i
end

-- A button for the bottom bar: the game's magic button, else a plain panel button.
local function bottomButton(text, width)
    local ok, b = pcall(CreateFrame, "Button", nil, win, "MagicButtonTemplate")
    if not ok or not b then b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate") end
    b:SetSize(width, 22)
    b:SetText(text)
    return b
end

-- One of the game's top tabs, else a plain panel button.
local function makeTab(p)
    local ok, b = pcall(CreateFrame, "Button", nil, win, "PanelTopTabButtonTemplate")
    b = ok and b or nil
    if b and not (b.LeftActive and _G.PanelTemplates_SelectTab) then b:Hide(); b = nil end
    if b then b.gameTab = true else b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate"); b:SetSize(84, 24) end
    b:SetText(p.name)
    if b.gameTab and _G.PanelTemplates_TabResize then pcall(_G.PanelTemplates_TabResize, b, 14) end
    UF.Rows.focusBox(b)
    UF.Describe.set(b, p.name, p.text .. " The left and right triggers go from page to page.")
    return b
end
local function markTabs()
    for i, b in ipairs(tabs) do
        if b.gameTab then
            UF.Rows.fitTab(b, i == pageNo)
            UF.try("Options.tab", i == pageNo and _G.PanelTemplates_SelectTab or _G.PanelTemplates_DeselectTab, b)
        elseif i == pageNo then b:SetButtonState("PUSHED", true) else b:SetButtonState("NORMAL", false) end
    end
end

local function build()
    win = makeWindow()
    inset = makeInset()
    inset:ClearAllPoints()
    inset:SetPoint("TOPLEFT", win, "TOPLEFT", 4, -62)
    inset:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -6, 28)
    table.insert(UISpecialFrames, "UbermocForeverOptions")
    area = CreateFrame("Frame", nil, win)
    area:SetPoint("TOPLEFT", inset, "TOPLEFT", 0, 0)
    area:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -SIDE_W, 0)

    -- The panel on the right: a picture when the page has one, and what the highlighted setting does (Describe.lua).
    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", area, "TOPRIGHT", 0, -8)
    side:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -8, 8)
    UF.Look.well(side)
    local picture = CreateFrame("Frame", nil, side)
    picture:SetPoint("TOPLEFT", 8, -8)
    picture:SetPoint("TOPRIGHT", -8, -8)
    picture:SetHeight(160)
    picture:Hide()
    local descTitle = side:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    descTitle:SetJustifyH("LEFT")
    local descText = side:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    descText:SetPoint("TOPLEFT", descTitle, "BOTTOMLEFT", 0, -8)
    descText:SetWidth(SIDE_W - 34)
    descText:SetJustifyH("LEFT")
    descText:SetJustifyV("TOP")
    if descText.SetSpacing then descText:SetSpacing(2) end
    if descText.SetWordWrap then descTitle:SetWordWrap(true); descText:SetWordWrap(true) end
    descTitle:SetWidth(SIDE_W - 34)
    UF.Describe.bind(descTitle, descText)

    -- The tabs, with the triggers' pictures at both ends, and which controller this is
    tabs = {}
    local lt = oneLine(win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"))
    local rt = oneLine(win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"))
    local prev
    for i, p in ipairs(PAGES) do
        local b = makeTab(p)
        if prev then b:SetPoint("BOTTOMLEFT", prev, "BOTTOMRIGHT", b.gameTab and 6 or 2, 0) else b:SetPoint("BOTTOMLEFT", inset, "TOPLEFT", 42, b.gameTab and -2 or 4) end
        tabs[i], prev = b, b
    end
    -- level with the words on the tabs; from their bottom edge, which stays where it is when a tab opens
    lt:SetPoint("RIGHT", tabs[1], "BOTTOMLEFT", -6, 12)
    rt:SetPoint("LEFT", prev, "BOTTOMRIGHT", 6, 12)
    info = oneLine(win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    info:SetPoint("TOPRIGHT", win, "TOPRIGHT", -32, -6)      -- on the title bar, beside the X
    info:SetJustifyH("RIGHT")

    -- Binds page, top row: the controller. On a Steam Deck, Steam Input can hand the game a pad it calls "Xbox", in which case this button switches
    -- to Steam Deck / Steam Controller and Set defaults applies that layout.
    local cLabel = oneLine(win:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
    cLabel:SetPoint("TOPLEFT", area, "TOPLEFT", 14, -15)
    cLabel:SetText("Controller")
    win.controllerBtn = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    win.controllerBtn:SetSize(140, 22)
    win.controllerBtn:SetPoint("TOPLEFT", area, "TOPLEFT", 100, -10)
    UF.cycleButton(win.controllerBtn, function(dir)
        -- Auto, then each controller in turn
        local d = UF.DB()
        local order = { "auto" }
        for _, id in ipairs(UF.SET_ORDER) do order[#order + 1] = id end
        local idx = 1
        for i, id in ipairs(order) do if id == d.layout then idx = i end end
        d.layout = order[UF.stepIndex(idx, #order, dir)]
        UF.Look.sound("on")
        UF.RefreshOptions()
    end)

    -- The four layers, then the list.
    layerButtons = {}
    local function toLayer(n) layer = n; UF.Look.sound("tab"); UF.RefreshOptions() end
    local widths = { 94, 134, 134, 160 }
    for i = 1, 4 do
        local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
        b:SetSize(widths[i], 22)
        if i == 1 then b:SetPoint("TOPLEFT", area, "TOPLEFT", 10, -41)
        else b:SetPoint("LEFT", layerButtons[i - 1], "RIGHT", 6, 0) end
        b:SetScript("OnClick", function() toLayer(i) end)
        -- glow over the game's own button highlight art (ButtonHilight-Square, Blizzard button template art), on the active layer button and
        -- covering it exactly, so the layer you are binding is obvious when the bumpers change it (UF.KEYBIND_GLOW, Core.lua)
        local h = UF.KEYBIND_GLOW
        local glow = b:CreateTexture(nil, "OVERLAY")
        glow:SetAllPoints(b)
        glow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
        glow:SetBlendMode("ADD")
        glow:SetVertexColor(h[1], h[2], h[3], h[4])
        glow:Hide()
        b.ufGlow = glow
        layerButtons[i] = b
    end

    local sf = UF.Look.scroll(win, 2 * ROW_H)
    sf:SetPoint("TOPLEFT", area, "TOPLEFT", 10, -72)
    sf:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", -32, 8)
    win.scroll = sf
    content = CreateFrame("Frame", nil, sf)
    content:SetSize(LIST_W, 10)
    sf:SetScrollChild(content)

    rows = {}
    for _, pad in ipairs(UF.PAD_ORDER) do
        local r = CreateFrame("Button", nil, content)
        r:SetSize(LIST_W, ROW_H)
        r.pad = pad
        r.glyph = oneLine(r:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"))
        r.glyph:SetPoint("LEFT", 8, 0)
        r.glyph:SetWidth(64)
        r.action = oneLine(r:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
        r.action:SetPoint("LEFT", 80, 0)
        r.action:SetPoint("RIGHT", -104, 0)
        UF.Look.art(r, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.08)
        local sep = r:CreateTexture(nil, "BACKGROUND")
        sep:SetColorTexture(1, 1, 1, 0.06)
        sep:SetPoint("BOTTOMLEFT", 4, 0)
        sep:SetPoint("BOTTOMRIGHT", -4, 0)
        sep:SetHeight(1)
        UF.Rows.focusBox(r)
        r.btn = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
        r.btn:SetSize(92, 22)
        r.btn:SetPoint("RIGHT", -4, 0)
        r.btn:SetText("Change")
        r.btn.navRow = r
        r.btn.navScroll = sf
        r.btn.ufFocus = function(_, on) r.ufFocus(r, on) end
        local function choose()
            if InCombatLockdown() then UF.say("Binds can't be changed in combat."); return end
            UF.Look.sound("on")
            picker:Open(pad)
        end
        r:SetScript("OnClick", choose)
        r.btn:SetScript("OnClick", choose)
        r:SetScript("OnEnter", function() hovered = r end)
        r:SetScript("OnLeave", function() if hovered == r then hovered = nil end end)
        r.btn:HookScript("OnEnter", function() hovered = r end)
        r.btn:HookScript("OnLeave", function() if hovered == r then hovered = nil end end)
        rows[#rows + 1] = r
    end

    -- The bottom bar: the legend on the left, and on the Binds page the defaults and their undo on the right (the game's magic buttons).
    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 3)

    local reset = bottomButton("Set defaults", 120)
    reset:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -6, 4)
    local function askDefaults()
        if UF.DB().layout == "auto" then UF.try("Options.detect", UF.detect) end
        UF.Look.sound("press")
        StaticPopup_Show("UBERMOCFOREVER_RESET", (UF.SETS[UF.activeSet()] or {}).name or "this controller")
    end
    reset:SetScript("OnClick", askDefaults)
    undoBtn = bottomButton("Undo defaults", 120)
    undoBtn:SetPoint("RIGHT", reset, "LEFT", -1, 0)
    undoBtn:SetScript("OnClick", function()
        UF.Look.sound("press")
        if UF.undoDefaults() then UF.say("Your binds from before are back."); UF.RefreshOptions() end
    end)

    -- What each button of this page does, for the description panel (Describe.lua)
    local D = UF.Describe
    D.fn(win.controllerBtn, function()
        return "Controller", "The game reports: " .. (UF.deviceName or "no controller") .. ". Auto follows it; A and X go through the kinds by hand. The button pictures and the default binds follow this. Version " .. UF.getVersion() .. "."
    end)
    local layerText = {
        "What the buttons do with nothing held. Pick a row below to change one.",
        "What the buttons do while you hold the first modifier button (shown on this button).",
        "What the buttons do while you hold the second modifier button (shown on this button).",
        "What the buttons do while you hold both modifier buttons (shown on this button).",
    }
    for i, b in ipairs(layerButtons) do
        D.fn(b, function(self) return "Layer: " .. (self:GetText() or ""), layerText[i] end)
    end
    for _, r in ipairs(rows) do
        D.fn(r.btn, function()
            local now = r.action and r.action:GetText() or "?"
            return "Change what " .. (r.glyph and r.glyph:GetText() or "this button") .. " does",
                "Now: " .. now .. ".\n\nA opens the list of actions to choose from. X clears it. The bumpers change the layer."
        end)
    end
    D.set(reset, "Set defaults", "Sets every controller bind to the defaults for this controller. It asks you first, and Undo defaults brings your own binds back.")
    D.fn(undoBtn, function() return "Undo defaults", UF.canUndoDefaults() and "Brings back the controller binds you had before the defaults were set." or "Nothing to undo: the defaults have not replaced any binds of this character." end)

    buildPicker()

    -- Moving around (Nav.lua): the D-pad moves a highlight from line to line, left and right change a value, A presses, X steps back, B goes back,
    -- the bumpers change layer (Binds) or jump to the next heading, the triggers change page. While this window is open these buttons are taken
    -- from the action bars; they are given back when it closes (and by the game when combat starts).
    local Nav = UF.Nav
    local function pickerOpen() return picker and picker:IsShown() end
    local one = { cLabel, win.controllerBtn, win.scroll, reset, undoBtn }
    for _, b in ipairs(layerButtons) do one[#one + 1] = b end
    local function frameOf(n)      -- a page's frame, built the first time it is shown
        if n == 1 then return nil end
        if n == 3 then return UF.FadePage.build(win, area) end
        local p = PAGES[n]
        if not p.built then p.built = UF.Pages.build[p.key](win, area) end
        return p.built.frame
    end
    local function firstOf(n)
        if n == 3 then return UF.FadePage.firstElement() end
        if PAGES[n].built then return PAGES[n].built.first() end
        for _, r in ipairs(rows) do if r:IsShown() then return r.btn end end
    end
    -- the page, its open section and the line you are on: the window opens there next time, also after a reload
    local function remember()
        local built = PAGES[pageNo].built
        if built and win:IsShown() then built.remember() end
    end
    local function showPage(n)
        local onTab
        for _, b in ipairs(tabs) do if Nav.focus == b then onTab = true end end
        remember()
        if pickerOpen() then picker:Hide() end      -- a tab clicked with the mouse while the list of actions was up: it lay over the new page
        frameOf(n)
        pageNo = n
        local d = UF.DB()
        d.optPlace = d.optPlace or {}
        d.optPlace.page = n
        for _, f in ipairs(one) do f:SetShown(n == 1) end
        for i, p in ipairs(PAGES) do
            local f = (i == 3 and UF.FadePage.frame()) or (p.built and p.built.frame)
            if f then f:SetShown(i == n) end
            if p.picture then p.picture:SetShown(i == n) end
        end
        -- the picture on the right, and the words under it
        local p = PAGES[n]
        local draw = p.built and p.built.preview
        if draw and not p.picture then
            p.picture = CreateFrame("Frame", nil, picture)
            p.picture:SetAllPoints(picture)
            p.picture.w, p.picture.h = SIDE_W - 24, 160
            draw(p.picture)
            local refresh = p.built.refresh
            p.built.refresh = function() refresh(); p.picture.Refresh() end
        end
        picture:SetShown(draw ~= nil)
        descTitle:ClearAllPoints()
        if draw then descTitle:SetPoint("TOPLEFT", picture, "BOTTOMLEFT", 4, -12) else descTitle:SetPoint("TOPLEFT", side, "TOPLEFT", 12, -12) end
        lt:SetText(UF.legendGlyph("PADLTRIGGER", 22)); rt:SetText(UF.legendGlyph("PADRTRIGGER", 22))
        markTabs()
        UF.RefreshOptions()
        -- the highlight moves to the new page, so the words on the right are about it (they stayed those of the page before)
        if win:IsShown() then
            if onTab then Nav.SetFocus(tabs[n]) else Nav.ClearFocus(); Nav.SetFocus(firstOf(n)) end
        end
        win.updateLegend()
    end
    win.showPage = showPage
    local function turnTo(n) UF.Look.sound("tab"); showPage(n) end
    for i, b in ipairs(tabs) do b:SetScript("OnClick", function() turnTo(i) end) end

    -- The legend fits the page and the highlighted button.
    local legendKey
    function win.resetLegend() legendKey = nil; win.updateLegend() end      -- after the list of actions, which shows its own
    function win.updateLegend()
        if pickerOpen() then return end
        local f = Nav.focus
        local kind = f and f.spec and f.spec.kind or (f and f.ufBack and "step") or "press"
        local onLine = pageNo == 3 and UF.FadePage.onLine()
        local part = pageNo == 3 and f and f.pick and "part" or ""
        local key = pageNo .. kind .. tostring(onLine) .. part
        if key == legendKey then return end
        legendKey = key
        local t = { PAD1 = kind == "head" and "Open or close" or kind == "step" and "Next" or kind == "toggle" and "Switch" or "Select", PAD2 = onLine and "Back to the part" or "Close", PADLTRIGGER = "", PADRTRIGGER = "Page", PADBACK = "Reload UI" }
        if kind == "step" then t.PAD3 = "Previous" end
        if pageNo == 1 then
            t.PADLSHOULDER, t.PADRSHOULDER = "", "Layer"
            if kind ~= "step" then t.PAD1 = "Change"; t.PAD3 = "Clear" end
            t.PAD4 = "Defaults"
        elseif pageNo == 3 then
            if not onLine then t.PAD3 = "Undo" end
            if onLine or part ~= "" then t.PAD4 = "Hide for good" end
            if part ~= "" then t.PAD1 = "Change" end
        else
            t.PADLSHOULDER, t.PADRSHOULDER = "", "Section"
        end
        legend:SetMaxWidth(WIN_W - 24 - (pageNo == 1 and 250 or 0), true)      -- one row, shrinking if it must
        legend:Set(t)
    end
    local function navRows()
        if pickerOpen() then return picker.navRows() end
        local header = {}
        for i, b in ipairs(tabs) do header[i] = b end
        if win.CloseButton and win.CloseButton:IsVisible() then header[#header + 1] = win.CloseButton end
        local out = { header }
        if pageNo == 3 then
            for _, r in ipairs(UF.FadePage.navRows()) do out[#out + 1] = r end
            return out
        elseif pageNo ~= 1 then
            for _, r in ipairs(PAGES[pageNo].built.navRows()) do out[#out + 1] = r end
            return out
        end
        out[2] = { win.controllerBtn }
        out[3] = layerButtons
        for _, r in ipairs(rows) do
            if r:IsShown() then out[#out + 1] = { r.btn } end
        end
        out[#out + 1] = { undoBtn, reset }
        return out
    end
    local function startRow() return (pickerOpen() or pageNo ~= 1) and 2 or 4 end
    local function moveTo(dir)
        local f = Nav.focus
        if (dir == "LEFT" or dir == "RIGHT") and f and f.ufStep and f:IsVisible() and not pickerOpen() then f.ufStep(dir == "RIGHT" and 1 or -1); return end
        if pageNo == 3 and not pickerOpen() then
            local onTab
            for _, b in ipairs(tabs) do if f == b then onTab = true end end
            if onTab and dir ~= "DOWN" then Nav.Move(dir, function() return { tabs } end, 1)
            else UF.FadePage.move(dir, tabs) end
        else Nav.Move(dir, navRows, startRow()) end
    end
    local function turnPage(dir) if not pickerOpen() then turnTo(UF.stepIndex(pageNo, #PAGES, dir)) end end
    local function bumper(dir)
        if pickerOpen() then return end
        if pageNo == 1 then toLayer(UF.stepIndex(layer, 4, dir))
        elseif pageNo ~= 3 then PAGES[pageNo].built.section(dir) end
    end
    local navMap = {
        PADDUP = function() moveTo("UP") end,
        PADDDOWN = function() moveTo("DOWN") end,
        PADDLEFT = function() moveTo("LEFT") end,
        PADDRIGHT = function() moveTo("RIGHT") end,
        PAD1 = function() if not Nav.Click() then moveTo("DOWN") end end,
        PADLTRIGGER = function() turnPage(-1) end,
        PADRTRIGGER = function() turnPage(1) end,
        PADLSHOULDER = function() bumper(-1) end,
        PADRSHOULDER = function() bumper(1) end,
        PAD2 = function()
            if pickerOpen() then picker.cancel:Click() elseif pageNo == 3 and UF.FadePage.back() then return else win:Hide() end
        end,
        PAD3 = function()
            if pickerOpen() then return end
            -- a value: X steps back
            local f = Nav.focus
            if f and f.ufBack and f:IsVisible() and (not f.IsEnabled or f:IsEnabled()) then f.ufBack(); return end
            if pageNo == 3 then UF.FadePage.undoHere() end
            if pageNo ~= 1 then return end
            local r = (f and f.navRow) or hovered
            if r then
                local combo = UF.combo(layer, r.pad)
                -- an Exit row has no bind to clear: clearing it turns the Escape button off
                if UF.isExitRow(combo, r.pad) then UF.clearExit() else UF.setBind(combo, nil) end
                UF.Look.sound("off")
                UF.RefreshOptions()
            end
        end,
        PAD4 = function()
            if pickerOpen() then return end
            if pageNo == 1 then askDefaults() elseif pageNo == 3 then UF.FadePage.hideHere() end
        end,
    }
    -- after every controller press the legend follows the highlighted button, and the words on the right the value
    for k, fn in pairs(navMap) do navMap[k] = function(...) fn(...); remember(); D.refresh(); win.updateLegend() end end
    local navToken, opened
    win:SetScript("OnShow", function()
        UF.try("Options.detect", UF.detect)
        if legend then legend:Refresh() end   -- measured again now that the text exists, so it fits
        if CanAutoSetGamePadCursorControl and CanAutoSetGamePadCursorControl(true) then SetGamePadCursorControl(true) end
        navToken = Nav.Push(navMap, { PADBACK = { UF.RELOAD_BUTTON, "LeftButton" } })
        navToken.focusPress = true      -- A on a line with a secure button of its own (Nav.pressKey)
        local last = not opened and UF.DB().optPlace and UF.DB().optPlace.page      -- after a reload: the page from before it
        opened = true
        showPage(last and PAGES[last] and last or pageNo)      -- the page it was closed on, on the line it was left
        UF.Look.sound("open")
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        local built = PAGES[pageNo].built
        if built then built.remember() end
        picker:Hide()
        if navToken then Nav.Pop(navToken); navToken = nil end
        Nav.ClearFocus()
        if CanAutoSetGamePadCursorControl and CanAutoSetGamePadCursorControl(false) then SetGamePadCursorControl(false) end
    end)
    UF.OnDetect(function() if win:IsShown() then UF.RefreshOptions() end end)
end

function UF.ToggleOptions(forceShow)
    if UF.Nav.InCombat() and (forceShow == true or not (win and win:IsShown())) then
        UF.say("Can't open this in combat.")
        return
    end
    if not win then
        local ok, err = pcall(build)
        if not ok then
            win = nil
            UF.check("Options window", false, tostring(err))
            UF.say("The options window could not be built: " .. tostring(err))
            return
        end
    end
    if forceShow == true or not win:IsShown() then win:Show() else win:Hide() end
end

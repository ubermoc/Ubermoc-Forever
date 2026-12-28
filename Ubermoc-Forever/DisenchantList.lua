----------------------------------------------------------------------
-- Ubermoc Forever: what to buy to disenchant (UF.DisenchantList, 1.4.118). A tab at the bottom of the auction house for enchanters, and a line on the
-- "Make money" page of Enchanting: gear for sale for less than its dust, essence and shards bring after the auction house's cut, the most profit first.
-- The sums are in Crafting.lua (C.deals), what gear gives in Disenchant.lua, the prices are the ones saved by UF.Prices. Nothing is bought from here: A has
-- the auction house search for the item, and buying it there is the game's own.
----------------------------------------------------------------------
local _, UF = ...
local C = UF.Crafting
local D = { ROWS = 17, LINES = 13 }
UF.DisenchantList = D

local W, H, LIST_W, ROW_H = 860, 596, 556, 26
local ENCHANTING = 333
local COLUMNS = { { "Item", 260, "LEFT" }, { "Price", 98, "RIGHT" }, { "Pay up to", 98, "RIGHT" }, { "Profit", 100, "RIGHT" } }
local win, legend, entry, back, rows, lines, list, tab
local pick, top, all, tries = 1, 1, false, 0

local function coin(n) return C.coin(n) end
local function mine() for _, p in ipairs(C.lines()) do if p.line == ENCHANTING then return p.mine and p or nil end end end
local function atAuction() return UF.Prices.open and _G.AuctionHouseFrame and _G.AuctionHouseFrame:IsShown() or false end
local function seen(days) return days == 0 and "today" or days == 1 and "yesterday" or days .. " days ago" end
local function text(parent, font, justify, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    if width then fs:SetWidth(width) end
    return fs
end
local function color(quality)
    local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    if type(c) == "table" and type(c.r) == "number" then return c.r, c.g, c.b end
    return 1, 1, 1
end
local function icon(id) return C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id) or 134400 end

-- how old the prices are, in words, and whether that is old enough that others may have bought it
D.OLD = 30 * 60
local function age()
    local s = UF.Prices.age()
    if not s then return "", false end
    local function many(n, word) return n .. " " .. word .. (n == 1 and "" or "s") end
    return s < 60 and "less than a minute" or s < 3600 and many(math.floor(s / 60), "minute") or s < 86400 and many(math.floor(s / 3600), "hour") or many(math.floor(s / 86400), "day"), s >= D.OLD
end

-- the filter of the auction house (level, rarity, only what you can use) hides what we look for: the author's was set to level 16 (1.4.120)
local function openFilter(bar)
    local f, base = _G.g_auctionHouseFilters, _G.AUCTION_HOUSE_DEFAULT_FILTERS
    if not (type(f) == "table" and bar.FilterButton and bar.FilterButton.Reset) then return end
    local set = (f.minLevel or 0) > 0 or (f.maxLevel or 0) > 0
    for k, on in pairs(base or {}) do if (f.filters and f.filters[k] or false) ~= on then set = true end end
    if set then
        bar.FilterButton:Reset()
        UF.say("The auction house's own filter was on and could hide it, so it is cleared.")
    end
end
-- the answer to our search: the price of now, or it is sold and leaves the list
local wanted
function D.answer()
    local w = wanted
    local A = _G.C_AuctionHouse
    if not (w and A and A.GetBrowseResults) then return end
    local box = _G.AuctionHouseFrame and _G.AuctionHouseFrame.SearchBar and _G.AuctionHouseFrame.SearchBar.SearchBox
    if GetTime() - w.at > 15 or box and box.GetSearchString and box:GetSearchString() ~= w.name then wanted = nil; return end      -- something else was searched for
    local price, n = nil, 0
    for _, r in ipairs(A.GetBrowseResults() or {}) do
        if r.itemKey and r.itemKey.itemID == w.id and (r.totalQuantity or 0) > 0 then
            n = n + r.totalQuantity
            if (r.minPrice or 0) > 0 and (not price or r.minPrice < price) then price = r.minPrice end
        end
    end
    if n > 0 then
        wanted = nil
        if price then
            UF.Prices.found(w.id, price, n)
            if price >= w.value then UF.say(("%s now costs %s, more than its materials bring. Leave it."):format(w.name, coin(price))) end
        end
    elseif not A.HasFullBrowseResults or A.HasFullBrowseResults() then
        wanted = nil
        UF.Prices.found(w.id)
        UF.say(w.name .. " is sold: nobody has it up any more. It is off the list.")
    end
end

-- the auction house searches for it by name: gear is listed there by item level, so the game's own list has to show it
function D.find(id, value)
    if not atAuction() then return false end
    local AH, bar = _G.AuctionHouseFrame, _G.AuctionHouseFrame.SearchBar
    if not (bar and bar.SetSearchText and bar.StartSearch) then return false end
    if AuctionHouseFrameDisplayMode then AH:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy) end
    local cats = AH.GetCategoriesList and AH:GetCategoriesList()
    if cats and cats.SetSelectedCategory then cats:SetSelectedCategory(nil) end
    openFilter(bar)
    wanted = { id = id, name = C.itemName(id), value = value or math.huge, at = GetTime() }
    bar:SetSearchText(wanted.name)
    bar:StartSearch()
    return true
end

-- the right side: { name, value, gold } for one deal
function D.details(e)
    local l, deposit = {}, 0
    for _, m in ipairs(e.g.gives) do
        local price = UF.Prices.of(m[1])
        local n = m[3] == m[4] and m[3] .. "" or m[3] .. "-" .. m[4]
        l[#l + 1] = { ("%s x %s"):format(n, C.itemName(m[1])), ("%g%%"):format(m[2] * 100) }
        l[#l + 1] = { "   for sale at", coin(price), "grey" }
        deposit = deposit + C.deposit(m[1], 1) * m[2] * (m[3] + m[4]) / 2
    end
    l[#l + 1] = { "Worth, without luck", coin(e.value), "gold" }
    l[#l + 1] = { "On average, luck and all", coin(e.average), "grey" }
    l[#l + 1] = { "It costs", coin(e.price) }
    l[#l + 1] = { "Profit, without luck", "|cff40d040+" .. coin(e.gain) .. "|r", "gold" }
    l[#l + 1] = { "You come out ahead", C.odds(e.g, e.price) .. " of 100 times", "gold" }
    l[#l + 1] = { "Deposit, back when they sell", coin(deposit) }
    l[#l + 1] = { "Never pay more than", coin(e.value), "gold" }
    return l
end

local TINT = { white = { 1, 1, 1 }, grey = { 0.6, 0.6, 0.6 }, gold = { 1, 0.82, 0 } }
local function draw()
    pick = math.max(1, math.min(pick, #list))
    top = math.max(1, math.min(top, math.max(1, #list - D.ROWS + 1)))
    if pick < top then top = pick elseif pick > top + D.ROWS - 1 then top = pick - D.ROWS + 1 end
    for i, r in ipairs(rows) do
        local e = list[top + i - 1]
        r:SetShown(e ~= nil)
        r.at = e and top + i - 1
        if e then
            r.icon:SetTexture(icon(e.id))
            r.cells[1]:SetText(C.itemName(e.id)); r.cells[1]:SetTextColor(color(e.g.quality))
            r.cells[2]:SetText(coin(e.price)); r.cells[3]:SetText(coin(e.value))
            r.cells[4]:SetText((e.doubt and "|cff999999+" or "|cff40d040+") .. coin(e.gain) .. "|r")
            r.chosen:SetShown(r.at == pick)
        end
    end
    local e, p = list[pick], mine()
    win.head:SetText(p and ("Your Enchanting: %d. %s"):format(p.rank, all and "Showing gear for any skill" or "Showing what you can disenchant") or "Showing gear for any skill")
    local when, old = age()
    if win.SetTitle then win:SetTitle("Buy to disenchant" .. (when ~= "" and (old and " (prices are %s old, some may be sold)" or " (prices from %s ago)"):format(when) or "")) end
    win.none:SetText(e and "" or (UF.Prices.count() or 0) == 0 and "Scan the auction house first, so there are prices to compare." or all and "Nothing is for sale for less than its materials bring." or "Nothing you can disenchant is for sale for less than its materials bring. X also shows what needs more skill.")
    win.count:SetText(e and ("%d of %d"):format(pick, #list) or "")
    win.icon:SetShown(e ~= nil)
    win.title:SetText(e and C.itemName(e.id) or "")
    win.words:SetText(e and ((e.need and "Needs Enchanting " .. e.need .. (p and p.rank < e.need and ", |cffff5040you have " .. p.rank .. "|r" or p and ", you have " .. p.rank or "") .. ". " or "") .. ("%d for sale, seen %s."):format(e.up, seen(e.days)) .. (old and " |cffff8040The prices are " .. when .. " old: it may be sold.|r" or "") .. (e.doubt and " Few of its materials are for sale, so do not count on their price." or "")) or "")
    if e then win.icon:SetTexture(icon(e.id)); win.title:SetTextColor(color(e.g.quality)) end
    local l = e and D.details(e) or {}
    for i, x in ipairs(lines) do
        local v = l[i]
        x.name:SetText(v and v[1] or ""); x.info:SetText(v and v[2] or "")
        local c = TINT[v and v[3] or "white"]
        x.name:SetTextColor(c[1], c[2], c[3])
    end
    if not entry then UF.Nav.ClearFocus()      -- the highlight is in the bags
    elseif e and rows[pick - top + 1] then UF.Nav.SetFocus(rows[pick - top + 1]) else UF.Nav.ClearFocus() end
    legend:Set({ PAD1 = e and atAuction() and "Search for it" or nil, PAD2 = "Back", PAD3 = mine() and (all and "Only my skill" or "Any skill") or nil, PADLTRIGGER = C.standing(win) and "" or nil, PADRTRIGGER = C.standing(win) and "Tab" or nil, PADDUP = (UF.GameNav.bagsBeside(win, "RIGHT") or UF.GameNav.bagsBeside(win, "LEFT")) and "Item, bags" or "Item" })
end
function D.refresh()
    if not (win and win:IsShown()) then return end
    local p, unknown = mine(), nil
    list, unknown = C.deals(p and p.rank or 0, all or not p)
    draw()
    if #unknown > 0 and tries < 4 then         -- the game was asked for items it did not have at hand
        tries = tries + 1
        C_Timer.After(1.5, function() UF.try("Disenchant list", D.refresh) end)
    end
end
function D.move(by) if #list > 0 then pick = math.max(1, math.min(#list, pick + by)); draw() end end
function D.act()
    local e = list[pick]
    if not (e and atAuction()) then return end
    UF.Look.sound("place")
    win:Hide()
    UF.try("Disenchant list: search", D.find, e.id, e.value)
    UF.say(("%s: worth buying for up to %s."):format(C.itemName(e.id), coin(e.value)))
end
function D.more() if mine() then all = not all; pick, top = 1, 1; D.refresh() end end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverDisenchant", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverDisenchant", UIParent, "BackdropTemplate")
    if not (ok and f) then UF.Look.dialog(win) end
    if ButtonFrameTemplate_HidePortrait then UF.try("Disenchant list: portrait", ButtonFrameTemplate_HidePortrait, win) end
    if win.SetTitle then win:SetTitle("Buy to disenchant") end
    win:SetSize(W, H)
    win:SetClampedToScreen(true)
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverDisenchant") end
    win.head = text(win, "GameFontHighlightSmall", "LEFT", LIST_W - 100); win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -36)
    win.count = text(win, "GameFontNormalSmall", "RIGHT"); win.count:SetPoint("TOPRIGHT", win, "TOPLEFT", 8 + LIST_W, -36)
    -- the headers and the rows as the auction house has them
    local x = 12
    for _, c in ipairs(COLUMNS) do
        local fine, h = pcall(CreateFrame, "Button", nil, win, "ColumnDisplayButtonShortTemplate")
        if not fine then h = CreateFrame("Button", nil, win) end
        h:SetSize(c[2], 19)
        h:SetPoint("TOPLEFT", win, "TOPLEFT", x, -58)
        h:SetText(c[1])
        h:EnableMouse(false)
        x = x + c[2]
    end
    rows = {}
    for i = 1, D.ROWS do
        local r = CreateFrame("Button", nil, win)
        r:SetSize(LIST_W, ROW_H)
        r:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -80 - (i - 1) * ROW_H)
        UF.Look.art(r, "BACKGROUND", i % 2 == 1 and "auctionhouse-rowstripe-1" or "auctionhouse-rowstripe-2", 0, 0, 0, i % 2 == 1 and 0.3 or 0.15)
        -- both behind the words, and see-through as in the game's own list: on the HIGHLIGHT layer the bar covered the text (1.4.119)
        r.over = UF.Look.art(r, "BORDER", "auctionhouse-ui-row-highlight", 1, 1, 1, 0.06)
        r.chosen = UF.Look.art(r, "BORDER", "auctionhouse-ui-row-select", 1, 0.82, 0, 0.15)
        r.over:SetBlendMode("ADD"); r.chosen:SetBlendMode("ADD")
        r.over:Hide()
        r:SetScript("OnEnter", function() r.over:Show() end)
        r:SetScript("OnLeave", function() r.over:Hide() end)
        UF.Rows.focusBox(r)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(20, 20); r.icon:SetPoint("LEFT", 6, 0)
        r.cells = {}
        local at = 0
        for n, c in ipairs(COLUMNS) do
            local left = n == 1 and 32 or 0
            local t = text(r, n == 1 and "GameFontHighlight" or "GameFontHighlightSmall", c[3], c[2] - left - 8)
            t:SetPoint("LEFT", at + left, 0)
            r.cells[n], at = t, at + c[2]
        end
        r:SetScript("OnClick", function() if r.at then if pick == r.at then D.act() else pick = r.at; draw() end end end)
        rows[i] = r
    end
    win:EnableMouseWheel(true)
    win:SetScript("OnMouseWheel", function(_, d) D.move(-d) end)
    win.none = text(win, "GameFontHighlight", "LEFT", LIST_W - 20); win.none:SetWordWrap(true); win.none:SetPoint("TOPLEFT", win, "TOPLEFT", 18, -90)
    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", win, "TOPLEFT", LIST_W + 18, -58)
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 34)
    UF.Look.well(side)
    local wide = W - LIST_W - 54
    win.icon = side:CreateTexture(nil, "ARTWORK"); win.icon:SetSize(36, 36); win.icon:SetPoint("TOPLEFT", 12, -12)
    win.title = text(side, "GameFontNormal", "LEFT", wide - 46); win.title:SetWordWrap(true); win.title:SetPoint("LEFT", win.icon, "RIGHT", 10, 0)
    win.words = text(side, "GameFontGreenSmall", "LEFT", wide); win.words:SetWordWrap(true); win.words:SetJustifyV("TOP"); win.words:SetHeight(58); win.words:SetPoint("TOPLEFT", 12, -58)
    lines = {}
    for i = 1, D.LINES do
        local y = -124 - (i - 1) * 24
        local l = { name = text(side, "GameFontHighlightSmall", "LEFT", wide - 90), info = text(side, "GameFontHighlightSmall", "RIGHT", 110) }
        l.name:SetPoint("TOPLEFT", 12, y); l.info:SetPoint("TOPRIGHT", -12, y)
        lines[i] = l
    end
    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 4)
    local navMap = { PADDUP = function() D.move(-1) end, PADDDOWN = function() D.move(1) end, PADDLEFT = function() D.aside("LEFT") end, PADDRIGHT = function() D.aside("RIGHT") end,
        PAD1 = D.act, PAD3 = D.more, PAD2 = function() win:Hide() end }
    -- left and right go to the bags, when they are open on that side; the pages turn by themselves with up and down
    function D.aside(dir)
        UF.GameNav.goBeside(win, dir, rows[pick - top + 1], function()
            if entry then UF.Nav.Pop(entry); entry = nil end
            UF.Nav.ClearFocus()
        end, function()
            if win:IsShown() and not entry then entry = UF.Nav.Push(navMap); draw() end
        end)
    end
    win:SetScript("OnShow", function()
        UF.Look.sound("open")
        back = UF.Nav.focus
        C.tabTriggers(win, navMap, true)
        entry = UF.Nav.Push(navMap)
        legend:SetMaxWidth(W - 24, true)
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        C.unstand(win)
        if entry then UF.Nav.Pop(entry); entry = nil end
        UF.Nav.ClearFocus()
        if back and back.IsVisible and back:IsVisible() then UF.Nav.SetFocus(back) end
        back = nil
    end)
end

-- over: the game's window whose place it takes
function D.open(over)
    if UF.Nav.InCombat() then UF.say("Can't open this in combat."); return end
    if not win then build() end
    pick, top, tries, list = 1, 1, 0, {}
    C.stand(win, over, tab)
    win:Show()
    D.refresh()
    if atAuction() and UF.Prices.scanOn() and UF.Prices.ready() then UF.Prices.ask() end       -- the window was open a while: read them again
end
function D._parts() return win, rows, lines end      -- for the offline test

-- The tab at the auction house, beside "Shopping list", for a character with Enchanting
function D.tab(f) return tab and f == rawget(_G, "AuctionHouseFrame") and tab or nil end
function D.button(f, after)
    local on = C.enabled() and mine() ~= nil
    if on and not tab then tab = C.bottomTab(f, "Disenchant", after, function() D.open(f) end) end
    if tab then tab:SetShown(on) end
end

local f = CreateFrame("Frame")
D._event = f
for _, e in ipairs({ "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" }) do UF.try("Disenchant list: " .. e, f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function() UF.try("Disenchant list: the answer", D.answer) end)

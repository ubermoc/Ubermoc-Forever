----------------------------------------------------------------------
-- Ubermoc Forever: better gear you pick up (UF.GearUp), 1.4.34.
-- When something you can wear lands in your bags and is worth more to you than what you wear there (GearScore.lua), a window shows both, with the
-- game's own tooltips and what changes. A puts it on, B leaves it. The D-pad (or the mouse) moves the window, and it opens there the next time.
--   * Asked once for an item. Not for what you wear or wore since you logged in, and not for what lay in your bags at login; what you were too low
--     for then is suggested once you can wear it.
--   * Never in a fight (armor cannot be changed there), while loot or a conversation is open, or while another window of ours has the buttons:
--     it waits until that is over.
--   * Trinkets that do something when used have no stats to compare: only suggested for an empty slot, or when both have stats.
--   * An item that binds when worn: the game asks its own question after A, which is left to you.
-- Sources: C_PlayerInfo.CanUseItem (class, training and level), the way Blizzard's equipment manager puts a bag item on
-- (Blizzard_FrameXML/Mainline/EquipmentManager.lua: PickupContainerItem, CursorCanGoInSlot, PickupInventoryItem), EQUIP_BIND in GameDialogDefs.lua.
----------------------------------------------------------------------
local _, UF = ...
local U = {}
UF.GearUp = U
local S = UF.GearScore

U.MIN = { 0, 3, 5, 10, 15, 20, 30, 50 }          -- how much better it has to be, in percent
local STEP = 40            -- how far one press of the D-pad moves the window
U.GRACE = 0.6              -- a press this soon after the window opened was meant for something else
local FISHING, WEAPON = 20, 2
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 },
    INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}

local function cfg()
    local d = UF.DB()
    d.gearUp = d.gearUp or {}
    return d.gearUp
end
function U.enabled() return cfg().on ~= false end
function U.min() return cfg().min or 5 end
function U.minText() return U.min() == 0 and "Any better" or ("At least " .. U.min() .. "%") end
function U.nextMin(dir)
    local at = 1
    for i, v in ipairs(U.MIN) do if v == U.min() then at = i end end
    cfg().min = U.MIN[UF.stepIndex(at, #U.MIN, dir)]
end

---------------------------------------------------------------- comparing
-- which item it is, whatever level you are and whatever is on it: its id and its suffix ("of the Bear")
local function keyOf(link)
    local id, rest = tostring(link):match("item:(%d+):?([%-%d:]*)")
    if not id then return nil end
    local n = 0
    for part in (rest .. ":"):gmatch("([%-%d]*):") do n = n + 1; if n == 6 then return id .. ":" .. part end end
    return id .. ":"
end
U.keyOf = keyOf
local function kind(link)
    local _, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(link)
    return loc, class, sub
end
local function gear(link)
    local loc, class, sub = kind(link)
    return SLOTS[loc] and not (class == WEAPON and sub == FISHING) and loc or nil
end
local function usable(id)
    if C_PlayerInfo and C_PlayerInfo.CanUseItem then return C_PlayerInfo.CanUseItem(id) and true or false end
    return true
end

-- How much better an item is in its best slot: { slot, new, old, oldLink, gain, stats, oldStats }, or nil when it is no upgrade.
function U.compare(link)
    local loc = gear(link)
    local stats = loc and S.stats(link)
    if not stats then return nil end
    local function worn(slot) return GetInventoryItemLink("player", slot) end
    local main, off = worn(16), worn(17)
    local twoHands = main and kind(main) == "INVTYPE_2HWEAPON"
    local pole = main and select(3, kind(main)) == FISHING and select(2, kind(main)) == WEAPON      -- you are fishing: no weapon to compare with
    local best
    for _, slot in ipairs(SLOTS[loc]) do
        local old = worn(slot)
        local oldStats = old and S.stats(old)
        local ok = (not old or oldStats ~= nil) and not (pole and (slot == 16 or slot == 17))
        local new, was = S.worth(stats, slot), S.worth(oldStats, slot)
        if loc == "INVTYPE_2HWEAPON" and off then was = was + S.worth(S.stats(off), 17) end                    -- both hands go for it
        if slot == 17 and twoHands then ok = false end                                                         -- it would cost the two-hander
        if loc == "INVTYPE_WEAPON" and slot == 17 and not (_G.CanDualWield and _G.CanDualWield()) then ok = false end
        if #SLOTS[loc] > 1 and slot < 16 then                                                                  -- rings and trinkets: never the same one twice
            local other = worn(slot % 2 == 1 and slot + 1 or slot - 1)
            if other and keyOf(other) == keyOf(link) then ok = false end
        end
        if loc == "INVTYPE_TRINKET" and old and not (was > 0 and new > 0) then ok = false end
        local gain = new - was
        local enough = not old and (new > 0 or loc == "INVTYPE_TRINKET") or gain > 0 and (was <= 0 or gain / was * 100 >= U.min())
        if ok and enough and (not best or gain > best.gain) then
            best = { slot = slot, new = new, old = was, oldLink = old, gain = gain, stats = stats, oldStats = oldStats }
            if loc == "INVTYPE_2HWEAPON" and off then best.off = off end
        end
    end
    return best
end

---------------------------------------------------------------- what is new in the bags
local known, base, pending = {}, nil, {}        -- seen or worn; what lay in the bags at login; to be asked about
function U.toggle()
    cfg().on = not U.enabled()
    if U.enabled() then base, pending = nil, {}; U.soon() else U.close() end      -- what you got meanwhile is not asked about
end
local function eachGear(fn)
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
            local i = C_Container.GetContainerItemInfo(bag, slot)
            if i and i.hyperlink and not i.isLocked and gear(i.hyperlink) then fn(bag, slot, i, keyOf(i.hyperlink)) end
        end
    end
end
local function noteWorn()
    for slot = 1, 18 do
        local link = GetInventoryItemLink("player", slot)
        if link then known[keyOf(link)] = true end
    end
end
-- Returns true when the game does not know an item yet: look again soon.
local function scan()
    local again, first = false, base == nil
    if first then base = {} end
    noteWorn()
    eachGear(function(_, _, i, key)
        if first then base[key] = true end
        if known[key] or pending[key] then return end
        if not C_Item.GetItemInfo(i.hyperlink) then
            again = true
        elseif usable(i.itemID) then
            if base[key] then known[key] = true else pending[key] = true end
        else
            base[key] = nil               -- not for you yet: asked about once it is
        end
    end)
    return again
end
-- The upgrades among them, the biggest first. `all`: everything in the bags, for the button on the Gear page.
function U.list(all)
    local out = {}
    eachGear(function(bag, slot, i, key)
        if (all or pending[key]) and usable(i.itemID) then
            local c = U.compare(i.hyperlink)
            if c then
                c.bag, c.at, c.link, c.id, c.icon, c.bound, c.key = bag, slot, i.hyperlink, i.itemID, i.iconFileID, i.isBound, key
                out[#out + 1] = c
            elseif not all and C_Item.GetItemInfo(i.hyperlink) then pending[key], known[key] = nil, true end
        end
    end)
    table.sort(out, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.bag * 100 + a.at < b.bag * 100 + b.at end)
    return out
end

---------------------------------------------------------------- the window
local win, entry, item, opened, every
local closing = false
local function close()
    if entry then UF.Nav.Pop(entry); entry = nil end
    closing = true
    if win and win:IsShown() then win:Hide() end
    closing = false
end
U.close = close

local function place(fx, fy)
    local c = cfg()
    local p = c.place or { fx = 0.5, fy = 0.3 }
    if fx then
        p = { fx = math.max(0.12, math.min(0.88, fx)), fy = math.max(0.1, math.min(0.8, fy)) }
        c.place = p
    end
    win:ClearAllPoints()
    win:SetPoint("CENTER", UIParent, "BOTTOMLEFT", p.fx * UIParent:GetWidth(), p.fy * UIParent:GetHeight())
    return p
end
function U.move(dx, dy)
    local p = place()
    place(p.fx + dx / UIParent:GetWidth(), p.fy + dy / UIParent:GetHeight())
end

local function row(y, head)
    local r = {}
    r.head = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.head:SetPoint("TOPLEFT", win, "TOPLEFT", 24, y)
    r.head:SetText(head)
    r.icon = win:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(32, 32)
    r.icon:SetPoint("TOPLEFT", win, "TOPLEFT", 24, y - 15)
    r.name = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetWidth(390)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    return r
end
local function button(point, x, run)
    local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    b:SetSize(150, 28)
    b:SetPoint(point, win, point, x, 20)
    b:SetScript("OnClick", run)
    return b
end
local function build()
    if win then return end
    win = CreateFrame("Frame", "UbermocForeverGearUp", UIParent, "BackdropTemplate")
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetSize(480, 252)
    win:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                      tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function()
        win:StopMovingOrSizing()
        local x, y = win:GetCenter()
        if x then place(x / UIParent:GetWidth(), y / UIParent:GetHeight()) end
    end)
    win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    win.title:SetPoint("TOP", win, "TOP", 0, -18)
    win.new = row(-42, "Put this on")
    win.old = row(-96, "instead of this")
    win.what = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    win.what:SetPoint("TOPLEFT", win, "TOPLEFT", 24, -152)
    win.what:SetSize(432, 48)
    win.what:SetJustifyH("LEFT")
    win.what:SetJustifyV("TOP")
    win.yes = button("BOTTOMLEFT", 24, function() U.accept() end)
    win.no = button("BOTTOMRIGHT", -24, function() U.decline() end)
    -- the game's tooltips side by side on top of the window: what you wear left, the new one right
    win.tipOld = CreateFrame("GameTooltip", "UbermocForeverGearUpOld", win, "GameTooltipTemplate")
    win.tipNew = CreateFrame("GameTooltip", "UbermocForeverGearUpNew", win, "GameTooltipTemplate")
    win:SetScript("OnHide", function()
        if closing then return end
        if win:IsShown() then close(); U.soon(1); return end        -- the whole screen was hidden: asked again
        if item then pending[item.key], known[item.key], every = nil, true, nil end      -- Escape: not now
        close()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverGearUp") end
    win:Hide()
end
local function tip(t, point, x, how, ...)
    t:SetOwner(win, "ANCHOR_NONE")
    t:ClearAllPoints()
    t:SetPoint(point, win, "TOP", x, 2)
    UF.try("Upgrade tooltip", t[how], t, ...)
    t:Show()
end
local function show()
    local c = item
    win.title:SetText(c.old > 0 and ("Upgrade: %d%% better"):format(math.floor(c.gain / c.old * 100 + 0.5)) or "Upgrade")
    win.new.icon:SetTexture(c.icon)
    win.new.name:SetText(c.link)
    win.old.head:SetText(c.oldLink and "instead of this" or "in an empty slot")
    win.old.icon:SetTexture(c.oldLink and GetInventoryItemTexture and GetInventoryItemTexture("player", c.slot) or nil)
    win.old.name:SetText((c.oldLink or "") .. (c.off and (" and " .. c.off) or ""))
    local both = c.oldStats
    if c.off then
        both = {}
        for k, v in pairs(c.oldStats or {}) do both[k] = v end
        for k, v in pairs(S.stats(c.off) or {}) do if k ~= "DPS" then both[k] = (both[k] or 0) + v end end
    end
    win.what:SetText(S.difference(c.stats, both))
    win.yes:SetText(UF.glyph("PAD1") .. " Equip")
    win.no:SetText(UF.glyph("PAD2") .. " Not now")
    tip(win.tipNew, c.oldLink and "BOTTOMLEFT" or "BOTTOM", c.oldLink and 2 or 0, "SetBagItem", c.bag, c.at)
    if c.oldLink then tip(win.tipOld, "BOTTOMRIGHT", -2, "SetInventoryItem", "player", c.slot) else win.tipOld:Hide() end
end

local function busy()
    if InCombatLockdown() or (win and win:IsShown()) or (CursorHasItem and CursorHasItem()) then return true end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return true end
    for _, name in ipairs({ "LootFrame", "QuestFrame", "GossipFrame", "TradeFrame", "UbermocForeverFullBags", "UbermocForeverItemMenu", "StaticPopup1" }) do
        local f = _G[name]
        if f and f.IsShown and f:IsShown() then return true end
    end
    if every then return false end                                  -- asked for from the options, which have the buttons
    return UF.Nav.Count() > 0 and UF.Nav.CountOthers(nil) > (UF.GameNav and UF.GameNav.active and UF.GameNav.active() and 1 or 0)
end

-- Shows the biggest upgrade that waits. Returns whether there is one.
function U.ask()
    if busy() then return false end
    local list = U.list(every)
    if every then
        for i = #list, 1, -1 do if every[list[i].key] then table.remove(list, i) end end
    end
    item = list[1]
    if not item then every = nil; return false end
    build()
    place()
    win:Show()
    show()
    opened = GetTime and GetTime() or 0
    entry = UF.Nav.Push({ PAD1 = U.accept, PAD2 = U.decline,
        PADDUP = function() U.move(0, STEP) end, PADDDOWN = function() U.move(0, -STEP) end,
        PADDLEFT = function() U.move(-STEP, 0) end, PADDRIGHT = function() U.move(STEP, 0) end })
    return true
end

local function early() return (GetTime and GetTime() or 0) - (opened or 0) < U.GRACE end
local function done(c)
    pending[c.key], known[c.key] = nil, true
    if every then every[c.key] = true end
    close()
end
function U.decline()
    if early() then return end
    done(item)
    U.soon(0.3)
end
-- Only ever from a press on A or on the button.
function U.accept()
    if early() then return false end
    local c = item
    close()
    if InCombatLockdown() then return false end                     -- it waits, and is asked again after the fight
    done(c)
    local i = C_Container.GetContainerItemInfo(c.bag, c.at)
    if not (i and i.hyperlink == c.link) or i.isLocked then UF.say("Your bags changed: nothing was put on."); return false end
    ClearCursor()
    C_Container.PickupContainerItem(c.bag, c.at)
    local fits = not (C_PaperDollInfo and C_PaperDollInfo.CursorCanGoInSlot) or C_PaperDollInfo.CursorCanGoInSlot(c.slot)
    if not (CursorHasItem() and fits) or IsInventoryItemLocked(c.slot) then
        ClearCursor()
        UF.say("The game would not put on " .. c.link .. ".")
        return false
    end
    PickupInventoryItem(c.slot)
    -- one that binds when worn stays on the cursor until you have answered the game's own question
    if CursorHasItem() and c.bound then ClearCursor(); UF.say("The game would not put on " .. c.link .. ".") end
    U.soon(1)
    return true
end
-- The button on the Gear page: everything in the bags, also what you said no to. Returns whether there was something.
function U.lookNow()
    if InCombatLockdown() then return false end
    every = {}
    local shown = U.ask()
    if not shown then every = nil end
    return shown
end
function U._state() return win, item, pending, known end          -- for the offline test

---------------------------------------------------------------- when
local timer = false
local function look()
    timer = false
    if not U.enabled() and not every then return end
    if InCombatLockdown() then return end                            -- PLAYER_REGEN_ENABLED looks again
    local again = scan()
    if not U.enabled() and not every then return end
    if every or next(pending) then
        if not U.ask() and (every or next(pending)) then again = true end
    end
    if again then U.soon(1) end
end
function U.soon(sec)
    if timer then return end
    timer = true
    C_Timer.After(sec or 0.5, function() UF.try("Upgrades in the bags", look) end)
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do ev:RegisterEvent(e) end
local started = false
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then every = nil; close(); return end      -- what was shown still waits
    if event == "PLAYER_ENTERING_WORLD" then
        if not started then started = true; U.soon(3) end
        return
    end
    if not started then return end
    if event == "PLAYER_EQUIPMENT_CHANGED" then noteWorn() end
    U.soon(event == "PLAYER_LEVEL_UP" and 2 or 0.5)
end)
U._event = ev
function U._fresh() started, timer, known, base, pending = false, false, {}, nil, {} end      -- for the offline test

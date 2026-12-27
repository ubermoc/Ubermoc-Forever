----------------------------------------------------------------------
-- Ubermoc Forever: full bags (UF.FullBags), 1.4.11.
-- When something from a corpse or chest does not fit (UI_ERROR_MESSAGE with the game's ERR_INV_FULL while the loot is open), the best thing left
-- in the loot is compared with the cheapest stack in the bags. If the loot is worth more, a window shows both, with the game's own tooltips and
-- what a vendor pays for them. A destroys the bag item and takes the loot, X shows the next cheapest, B keeps everything. The D-pad (or the mouse)
-- moves the window, and it opens there the next time. Not in combat.
--   * Never offered: what is on your own list (Y in the window, or "Never destroy" in the Y menu of a bag item; 1.4.15), which starts with
--     tools, reagents and keys, and with "Keep crafting reagents" on (the default, 1.4.51) cloth, ore, herbs and the like; quest items and what a quest in your log asks for, locked items, items no vendor buys (the hearthstone; a warlock's Soul Shards are, 1.4.52, with how many there are), rare or better ones, items whose price the
--     game does not know yet, and what is in a bag for one kind of item (a quiver, a soul bag): that room is no use for the loot.
--   * Destroying is what the game's own question does on Yes (Blizzard_StaticPopup_Game/Mainline/GameDialogDefs.lua, DELETE_ITEM): the item on the
--     cursor, then DeleteCursorItem. It needs a real press, so it is done straight from the press on A or the button and nowhere else. What is in
--     the slot is looked at again just before, and on the cursor once more: anything else than what the window shows is put back.
----------------------------------------------------------------------
local _, UF = ...
local FB = {}
UF.FullBags = FB

local RARE = 3             -- Enum.ItemQuality.Rare: not offered from here on
local UNCOMMON = 2
local QUEST_CLASS = 12     -- Enum.ItemClass.Questitem
local STEP = 40            -- how far one press of the D-pad moves the window

function FB.enabled() return UF.DB().fullBags ~= false end
function FB.toggle() UF.DB().fullBags = not FB.enabled() end

local function plain(v) return not (issecretvalue and issecretvalue(v)) end
-- what a vendor pays for one, and the item class; nil while the game does not know the item yet
local function priceOf(link)
    if not (link and plain(link) and C_Item and C_Item.GetItemInfo) then return nil end
    local ok, price, class = pcall(function() local p, c = select(11, C_Item.GetItemInfo(link)); return p, c end)
    if ok and type(price) == "number" and plain(price) then return price, class end
    return nil
end

----------------------------------------------------------------------
-- What to compare
----------------------------------------------------------------------
-- On the list from the start (1.4.16): worth little, but you need them. Ids checked against ForeverPlusPlus's and Profession Planner's item data,
-- but for the ones marked Classic, which are Classic's and not seen in Forever yet.
FB.TOOLS = {
    [7005] = true, [2901] = true, [5956] = true, [6219] = true,                       -- Skinning Knife, Mining Pick, Blacksmith Hammer, Arclight Spanner
    [285279] = true, [285280] = true, [285281] = true,                               -- Cracked, Mithril and Arcanite Blacksmith Hammer (Forever)
    [6218] = true, [6339] = true, [11130] = true, [11145] = true, [16207] = true,      -- Runed Copper, Silver, Golden, Truesilver and Arcanite Rod
    [10498] = true, [260811] = true,                                                 -- Gyromatic Micro-Adjustor, Gnomish Army Knife
    [9149] = true, [15846] = true, [4471] = true,                                     -- Philosopher's Stone, Salt Shaker, Flint and Tinder
    [7996] = true, [19972] = true, [19969] = true,                                    -- fishing hats and boots
    [5060] = true, [5175] = true, [5176] = true, [5177] = true, [5178] = true,          -- Classic: Thieves' Tools; a shaman's Earth, Fire, Water and Air Totem
}
-- and by the kind the game gives an item (Enum.ItemClass and its subclasses, ItemConstantsDocumentation.lua): reagents for spells, keys, profession
-- gear, fishing poles
-- What professions make things from: the game's kind for it (Enum.ItemClass.Tradegoods), or its own mark as a crafting reagent, which some food and
-- drops have too (the 17th thing GetItemInfo gives; nothing while the game does not know the item yet).
function FB.keepReagents() return UF.DB().fullBagsReagents ~= false end
function FB.toggleReagents() UF.DB().fullBagsReagents = not FB.keepReagents() end
local function reagent(id, class)
    if class == 7 then return true end
    if not C_Item.GetItemInfo then return false end
    local ok, mark = pcall(function() return (select(17, C_Item.GetItemInfo(id))) end)
    return ok and plain(mark) and mark == true
end
-- A warlock's Soul Shards: no vendor buys them and they are a reagent, but they fill the bags.
FB.SHARD = 6265
function FB.shards() return UF.DB().fullBagsShards ~= false and UF.Healthstone ~= nil and UF.Healthstone.mine() end      -- mine: a warlock
function FB.toggleShards() UF.DB().fullBagsShards = UF.DB().fullBagsShards == false end
local function useful(id)
    if id == FB.SHARD then return not FB.shards() end
    if FB.TOOLS[id] then return true end
    if not (C_Item and C_Item.GetItemInfoInstant) then return false end
    local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
    if FB.keepReagents() and reagent(id, class) then return true end
    return class == 5 or class == 13 or class == 19 or (class == 2 and sub == 20) or (class == 15 and sub == 1)
end

-- Your own changes to that, for all your characters: item id -> its name (put on the list) or false (a tool you took off it). Not a setting: a
-- reset leaves it alone.
local function list()
    local d = UF.DB()
    d.fullBagsNever = d.fullBagsNever or {}
    return d.fullBagsNever
end
function FB.never(id)
    if id == nil then return false end
    local mine = list()[id]
    if mine ~= nil then return mine ~= false end
    return useful(id)
end
function FB.setNever(id, name, on)
    if not id then return end
    if useful(id) then                                        -- on the list anyway: only that you took it off is kept
        if on then list()[id] = nil else list()[id] = false end
    elseif not on then list()[id] = nil
    else list()[id] = name and plain(name) and name or ("item " .. id) end
end
function FB.neverCount() local n = 0; for _, v in pairs(list()) do if v then n = n + 1 end end return n end
-- what you put on it: { { id, name } }, by name
function FB.neverList()
    local out = {}
    for id, name in pairs(list()) do if name then out[#out + 1] = { id = id, name = name } end end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end
function FB.changed() return next(list()) ~= nil end
function FB.clearNever() UF.DB().fullBagsNever = nil end

-- The menu of the bags window (the picture in its corner) has our lines too (1.4.111): Menu.ModifyMenu is the game's own way in for addons.
function FB.neverMenu(_, root)
    root:CreateTitle("Never destroy: press one to take it off")
    local mine = FB.neverList()
    if #mine == 0 then root:CreateButton("Nothing added. Press Y on an item in your bags.", function() end) end
    for _, it in ipairs(mine) do root:CreateButton(it.name, function() FB.setNever(it.id, it.name, false) end) end
    if FB.changed() then root:CreateButton("Back to how it came", function() FB.clearNever() end) end
end
function FB.bagMenu(owner, root)
    root:CreateDivider()
    root:CreateTitle("Ubermoc Forever")
    root:CreateButton("Look for upgrades in my bags", function()
        local ok, found = UF.try("Bags menu: upgrades", UF.GearUp.lookNow)
        if ok and not found then UF.say(InCombatLockdown() and "Not in combat: wait until the fight is over." or "Nothing in your bags is better than what you wear.") end
    end)
    root:CreateButton(("Never destroy list (%d)"):format(FB.neverCount()), function()
        C_Timer.After(0, function() UF.try("Bags menu: never destroy", UF.Trainers.menu, owner, FB.neverMenu) end)
    end)
end
if Menu and Menu.ModifyMenu then
    UF.try("Bags menu", Menu.ModifyMenu, "MENU_CONTAINER_FRAME_COMBINED", function(owner, root) FB.bagMenu(owner, root) end)
    UF.try("Backpack menu", Menu.ModifyMenu, "MENU_CONTAINER_FRAME", function(owner, root)      -- separate bags: only on the backpack
        local bag = owner and owner.GetParent and owner:GetParent()
        if bag and bag.GetBagID and bag:GetBagID() == 0 then FB.bagMenu(owner, root) end
    end)
end

-- Does a quest in your log ask for this item? Cloth and the like are no quest items to the game. Only when the quest data is loaded (the quest arrow).
function FB.wanted(id)
    local d, G = UF.QuestData, UF.QuestGuide
    if not (d and d.Q and G) then return false end
    for _, quest in ipairs(G.logQuests()) do
        local q = d.Q[quest]
        for _, item in ipairs(q and q.i or {}) do if item == id then return true end end
    end
    return false
end

-- What is in this slot, if it could be offered (the list aside): { bag, slot, link, id, name, icon, count, quality, value }
local function offer(bag, slot)
    local C = C_Container
    local _, family
    if C.GetContainerNumFreeSlots then _, family = C.GetContainerNumFreeSlots(bag) end
    if family and family ~= 0 then return nil end
    local i = C.GetContainerItemInfo(bag, slot)
    if i and i.hyperlink and i.itemID == FB.SHARD and not i.isLocked and FB.shards() then
        return { bag = bag, slot = slot, link = i.hyperlink, id = i.itemID, name = i.itemName, icon = i.iconFileID, count = i.stackCount or 1, quality = i.quality or 0, value = 0, shard = true }
    end
    if not (i and i.hyperlink) or i.isLocked or i.hasNoValue or (i.quality or 0) >= RARE then return nil end
    local price, class = priceOf(i.hyperlink)
    if not price or price <= 0 or class == QUEST_CLASS then return nil end
    local q = C.GetContainerItemQuestInfo and C.GetContainerItemQuestInfo(bag, slot)
    if q and (q.isQuestItem or q.questID) or FB.wanted(i.itemID) then return nil end
    local n = i.stackCount or 1
    return { bag = bag, slot = slot, link = i.hyperlink, id = i.itemID, name = i.itemName, icon = i.iconFileID, count = n, quality = i.quality or 0, value = price * n }
end
-- Then the Y menu of a bag item has the entry for the list.
function FB.couldGo(bag, slot) return offer(bag, slot) ~= nil end

-- How many Soul Shards you carry, a soul bag's too.
function FB.shardCount()
    local n = 0
    for bag = 0, (NUM_BAG_SLOTS or 4) + 1 do      -- a soul bag may sit in the reagent slot
        for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
            local i = C_Container.GetContainerItemInfo(bag, slot)
            if i and i.itemID == FB.SHARD then n = n + (i.stackCount or 1) end
        end
    end
    return n
end

-- What could go from the bags, cheapest stack first. Soul Shards once, second: one press of X away, and first when there is nothing else.
function FB.cheapest()
    local out, shard = {}, nil
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
            local e = offer(bag, slot)
            if e and not FB.never(e.id) then
                if not e.shard then out[#out + 1] = e
                elseif not shard or e.count < shard.count then shard = e end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.value ~= b.value then return a.value < b.value end
        if a.quality ~= b.quality then return a.quality < b.quality end
        return a.bag * 100 + a.slot < b.bag * 100 + b.slot
    end)
    if shard then table.insert(out, math.min(2, #out + 1), shard) end
    return out
end

-- The best thing left in the loot: a quest item first, then by value.
function FB.bestLoot()
    local best
    for i = 1, (GetNumLootItems and GetNumLootItems() or 0) do
        local link = GetLootSlotLink(i)
        local icon, name, count, _, quality, locked, quest = GetLootSlotInfo(i)
        if link and name and not locked and plain(name) then
            local price = priceOf(link)
            local e = { index = i, link = link, name = name, icon = icon, count = count or 1, quality = quality or 0, quest = quest and true or false,
                        value = price and price * (count or 1) or 0 }
            if not best or (e.quest and not best.quest) or (e.quest == best.quest and (e.value > best.value or (e.value == best.value and e.quality > best.quality))) then best = e end
        end
    end
    return best
end

-- Is the loot worth a bag item? A quest item always; else a higher price, or green and better while the bag item is grey or white.
function FB.better(loot, item)
    return loot.quest or loot.value > item.value or (loot.quality >= UNCOMMON and loot.quality > item.quality)
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
local win, entry, items, at, loot
local declined = false     -- B was pressed for this corpse: no second question for it

local function close()
    if entry then UF.Nav.Pop(entry); entry = nil end
    if win and win:IsShown() then win:Hide() end
end
FB.close = close

local function place(fx, fy)
    local d = UF.DB()
    local p = d.fullBagsPlace or { fx = 0.72, fy = 0.36 }     -- on the right, beside where the bags open
    if fx then
        p = { fx = math.max(0.12, math.min(0.88, fx)), fy = math.max(0.1, math.min(0.8, fy)) }
        d.fullBagsPlace = p
    end
    win:ClearAllPoints()
    win:SetPoint("CENTER", UIParent, "BOTTOMLEFT", p.fx * UIParent:GetWidth(), p.fy * UIParent:GetHeight())
    return p
end
function FB.move(dx, dy)
    local p = place()
    place(p.fx + dx / UIParent:GetWidth(), p.fy + dy / UIParent:GetHeight())
end

local function button(point, x, run)
    local b = UF.Look.button(win, 112, 28)
    b:SetPoint(point, win, point, x, 20)
    b:SetScript("OnClick", run)
    return b
end

local function build()
    if win then return end
    win = CreateFrame("Frame", "UbermocForeverFullBags", UIParent, "BackdropTemplate")
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetSize(500, 208)
    UF.Look.dialog(win)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function()
        win:StopMovingOrSizing()
        local x, y = win:GetCenter()
        if x then place(x / UIParent:GetWidth(), y / UIParent:GetHeight()) end
    end)
    win.title = UF.Look.header(win, 380)
    win.title:SetText("Your bags are full")
    win.mine = UF.Look.itemRow(win, -42, "Destroy this from your bags", 408, true)
    win.theirs = UF.Look.itemRow(win, -100, "to take this", 408, true)
    win.yes = button("BOTTOMLEFT", 20, function() FB.destroy() end)
    win.next = button("BOTTOMLEFT", 136, function() FB.next() end)
    win.never = button("BOTTOMRIGHT", -136, function() FB.neverThis() end)
    win.no = button("BOTTOMRIGHT", -20, function() FB.keep() end)
    -- the game's tooltips side by side on top of the window, the bag item left and the loot right
    win.tipMine = CreateFrame("GameTooltip", "UbermocForeverFullBagsMine", win, "GameTooltipTemplate")
    win.tipTheirs = CreateFrame("GameTooltip", "UbermocForeverFullBagsLoot", win, "GameTooltipTemplate")
    win:SetScript("OnHide", function() if entry then UF.Nav.Pop(entry); entry = nil end end)
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverFullBags") end     -- Escape keeps everything
    win:Hide()
    UF.Look.heard(win, "ask", "answered")
end

local function paint(r, e)
    r.icon:SetItem(e.icon, e.link, e.count)
    r.name:SetText(e.link .. (e.count > 1 and (" x" .. e.count) or ""))
    if e.shard then
        local n = FB.shardCount()
        r.value:SetText("You have " .. n .. (n == 1 and " Soul Shard" or " Soul Shards"))
        return
    end
    r.value:SetText(e.value > 0 and ("Worth " .. UF.Vendor.coinText(e.value)) or (e.quest and "Quest item" or "No vendor price"))
end

local function tip(t, point, x, how, ...)
    t:SetOwner(win, "ANCHOR_NONE")
    t:ClearAllPoints()
    t:SetPoint(point, win, "TOP", x, UF.Look.HEAD_UP)      -- above the title plate
    UF.try("Full bags tooltip", t[how], t, ...)
    t:Show()
end

local function show()
    local e = items[at]
    paint(win.mine, e)
    paint(win.theirs, loot)
    win.next:SetEnabled(#items > 1)
    win.yes:SetWords("PAD1", "Destroy")
    win.next:SetWords("PAD3", "Another")
    win.never:SetWords("PAD4", "Never this")
    win.no:SetWords("PAD2", "Keep")
    tip(win.tipMine, "BOTTOMRIGHT", -2, "SetBagItem", e.bag, e.slot)
    tip(win.tipTheirs, "BOTTOMLEFT", 2, "SetLootItem", loot.index)
end

function FB.next()
    at = UF.stepIndex(at, #items, 1)
    show()
end
-- Y: this item goes on the list, and the next cheapest is shown; with nothing else to offer the window closes
function FB.neverThis()
    local e = items[at]
    FB.setNever(e.id, e.name, true)
    UF.say(e.link .. " will never be offered again. Y on it in your bags takes it off the list.")
    local rest = {}
    for _, i in ipairs(items) do if i.id ~= e.id then rest[#rest + 1] = i end end
    items = rest
    if #items == 0 then close(); return end
    at = math.min(at, #items)
    show()
end
function FB.keep()
    declined = true
    close()
end

-- Is it still what the window shows?
local function same(e)
    local i = C_Container.GetContainerItemInfo(e.bag, e.slot)
    return i ~= nil and i.itemID == e.id and i.hyperlink == e.link and (i.stackCount or 1) == e.count and not i.isLocked
end
local function sameLoot(l) return GetLootSlotLink(l.index) == l.link end

-- Only ever from a press on A or on the button.
function FB.destroy()
    local e, l = items[at], loot
    close()
    if InCombatLockdown() then UF.say("Not in combat: nothing was destroyed."); return false end
    if not same(e) or not sameLoot(l) then UF.say("Your bags or the loot changed: nothing was destroyed."); return false end
    ClearCursor()
    C_Container.PickupContainerItem(e.bag, e.slot)
    local kind, id = GetCursorInfo()
    if kind ~= "item" or id ~= e.id then
        ClearCursor()
        UF.say("The item could not be picked up: nothing was destroyed.")
        return false
    end
    UF.try("Full bags destroy", DeleteCursorItem)
    C_Timer.After(0.4, function()
        if C_Container.GetContainerItemInfo(e.bag, e.slot) then
            if CursorHasItem() then ClearCursor() end
            UF.say("The game did not destroy " .. e.link .. ". You can do it by hand from your bags.")
            return
        end
        UF.say("Destroyed " .. e.link .. (e.count > 1 and (" x" .. e.count) or "") .. "." .. (e.shard and (" Soul Shards left: " .. FB.shardCount() .. ".") or ""))
        if sameLoot(l) then UF.try("Full bags loot", LootSlot, l.index) end
    end)
    return true
end

function FB.ask()
    if not FB.enabled() or declined or InCombatLockdown() or (win and win:IsShown()) then return false end
    if CursorHasItem and CursorHasItem() then return false end
    loot = FB.bestLoot()
    if not loot then return false end
    local list = FB.cheapest()
    items = {}
    for _, e in ipairs(list) do if FB.better(loot, e) then items[#items + 1] = e end end
    if #items == 0 then return false end
    at = 1
    build()
    place()
    win:Show()
    show()
    local map = { PAD1 = FB.destroy, PAD2 = FB.keep, PAD3 = function() if #items > 1 then FB.next() end end, PAD4 = FB.neverThis,
                  PADDUP = function() FB.move(0, STEP) end, PADDDOWN = function() FB.move(0, -STEP) end,
                  PADDLEFT = function() FB.move(-STEP, 0) end, PADDRIGHT = function() FB.move(STEP, 0) end }
    for _, k in ipairs({ "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER" }) do map[k] = function() end end
    entry = UF.Nav.Push(map)
    return true
end
function FB._state() return win, items, at, loot end     -- for the offline test

----------------------------------------------------------------------
-- When
----------------------------------------------------------------------
local waiting = false
local ev = CreateFrame("Frame")
ev:RegisterEvent("UI_ERROR_MESSAGE")
ev:RegisterEvent("LOOT_OPENED")
ev:RegisterEvent("LOOT_CLOSED")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:SetScript("OnEvent", function(_, event, _, message)
    if event == "UI_ERROR_MESSAGE" then
        -- once for a whole corpse: every slot that does not fit says it, and what does fit is taken meanwhile
        if waiting or message == nil or not plain(message) or message ~= _G.ERR_INV_FULL or not FB.enabled() then return end
        waiting = true
        C_Timer.After(0.4, function() waiting = false; UF.try("Full bags", FB.ask) end)
    elseif event == "LOOT_OPENED" then
        declined = false
    else      -- the loot is gone, or a fight starts: nothing to decide any more
        close()
    end
end)
FB._event = ev

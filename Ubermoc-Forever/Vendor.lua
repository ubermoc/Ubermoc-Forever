----------------------------------------------------------------------
-- Ubermoc Forever: selling junk and repairing at a vendor
--
-- Ported from Ubermoc UI (Main.lua, sellGrayItems / repairGear / onMerchantShow). When a vendor opens (MERCHANT_SHOW):
-- - Repair: if the vendor repairs and something is damaged, the guild bank pays when you are allowed to use it for
--   repairs and both your daily allowance and the bank cover the whole cost (CanGuildBankRepair,
--   GetGuildBankWithdrawMoney (-1 = no limit), GetGuildBankMoney, RepairAllItems(true)); otherwise your own money
--   pays (RepairAllItems(false)), or a chat line says it is not enough.
-- - Sell junk: grey items are sold with the game's own "Sell all junk" (C_MerchantFrame.SellAllJunkItems, the vendor
--   window's button), only at a vendor that buys (C_MerchantFrame.IsSellAllJunkEnabled); if that call is missing they
--   are sold a few per moment from the bags.
-- Every call above is in the Forever API (forever-addon-kit data/forever_api.json). A chat line says what was sold and
-- what the repair cost.
----------------------------------------------------------------------
local _, UF = ...

local V = {}
UF.Vendor = V

local function cfg()
    local d = UF.DB()
    d.vendor = d.vendor or {}
    local v = d.vendor
    if v.sell == nil then v.sell = true end
    if v.repair == nil then v.repair = true end
    if v.guild == nil then v.guild = true end
    return v
end
V.cfg = cfg
function V.toggleSell() local v = cfg(); v.sell = not v.sell end
function V.toggleRepair() local v = cfg(); v.repair = not v.repair end
function V.toggleGuild() local v = cfg(); v.guild = not v.guild end

local function coinText(copper)
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then
        local ok, s = pcall(C_CurrencyInfo.GetCoinTextureString, copper)
        if ok and s then return s end
    end
    local g, sv, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    return g .. "g " .. sv .. "s " .. c .. "c"
end
V.coinText = coinText

-- Who pays for a repair of this cost: "guild", "self" or nil (not enough money). Pure, for the test.
function V.payer(cost, useGuild, inGuild, canGuild, allowance, bank, money)
    if useGuild and inGuild and canGuild and (allowance == -1 or allowance >= cost) and bank >= cost then return "guild" end
    if money >= cost then return "self" end
    return nil
end

function V.repair()
    if not (CanMerchantRepair and CanMerchantRepair()) then return end
    local cost, canRepair = GetRepairAllCost()
    if not canRepair or not cost or cost <= 0 then return end
    local v = cfg()
    local who = V.payer(cost, v.guild, IsInGuild and IsInGuild(), CanGuildBankRepair and CanGuildBankRepair(),
        GetGuildBankWithdrawMoney and GetGuildBankWithdrawMoney() or 0, GetGuildBankMoney and GetGuildBankMoney() or 0, GetMoney())
    if not who then
        UF.say("Not enough money to repair (" .. coinText(cost) .. ").")
        return
    end
    RepairAllItems(who == "guild")
    UF.say("Repaired for " .. coinText(cost) .. (who == "guild" and " (guild bank)." or "."))
end

-- The grey items in the bags: count, their sell value and where they are.
function V.junk()
    local C = C_Container
    local total, slots = 0, {}
    if not (C and C.GetContainerNumSlots and C.GetContainerItemInfo) then return 0, 0, slots end
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (C.GetContainerNumSlots(bag) or 0) do
            local info = C.GetContainerItemInfo(bag, slot)
            if info and info.quality == 0 and not info.hasNoValue and not info.isLocked then
                local price = 0
                if info.hyperlink then
                    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
                    local ok, _, _, _, _, _, _, _, _, _, _, sellPrice = pcall(get, info.hyperlink)
                    price = (ok and sellPrice) or 0
                end
                total = total + price * (info.stackCount or 1)
                slots[#slots + 1] = { bag, slot }
            end
        end
    end
    return #slots, total, slots
end

function V.sell()
    if MerchantFrame and MerchantFrame.IsShown and not MerchantFrame:IsShown() then return end      -- closed again in the moment we waited: nothing is sold, nothing is said
    local count, total, slots = V.junk()
    if count == 0 then return end
    local MF = C_MerchantFrame
    local soldAll = MF and MF.SellAllJunkItems and pcall(MF.SellAllJunkItems)
    if not soldAll and C_Container and C_Container.UseContainerItem then
        -- a few per moment so a full bag does not freeze the game
        local i = 0
        local function step()
            if not (MerchantFrame and MerchantFrame:IsShown()) then return end
            for _ = 1, 6 do
                i = i + 1
                local sl = slots[i]
                if not sl then break end
                pcall(C_Container.UseContainerItem, sl[1], sl[2])
            end
            if i < #slots and C_Timer then C_Timer.After(0.05, step) end
        end
        step()
    end
    UF.say("Sold " .. count .. " grey item" .. (count == 1 and "" or "s") .. (total > 0 and (" for " .. coinText(total)) or "") .. ".")
end

function V.onMerchantShow()
    local v = cfg()
    if v.repair then UF.try("Vendor: repair", V.repair) end
    if v.sell then
        local buys = true
        if C_MerchantFrame and C_MerchantFrame.IsSellAllJunkEnabled then
            local ok, enabled = pcall(C_MerchantFrame.IsSellAllJunkEnabled)
            if ok and enabled == false then buys = false end
        end
        -- wait a moment: the vendor window is not open yet when the vendor event arrives
        if buys and C_Timer then C_Timer.After(0.3, function() UF.try("Vendor: sell junk", V.sell) end) end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("MERCHANT_SHOW")
f:SetScript("OnEvent", function() V.onMerchantShow() end)

----------------------------------------------------------------------
-- Auction prices (UF.Prices), 1.4.98: the whole auction house is read when you open it, and an item's tooltip then says what it goes for, anywhere.
--
-- C_AuctionHouse.ReplicateItems (AuctionHouseDocumentation.lua:946, "to query the entire auction house"): one request, which the game answers at most
-- once in about 15 minutes for an account; REPLICATE_ITEM_LIST_UPDATE says the list is there. Item, number, bid and buyout are there at once, names and
-- links come later (warcraft.wiki.gg, C_AuctionHouse.ReplicateItems), so prices are kept by item: gear whose stats differ by its suffix has one price.
-- It leaves the auction window alone, unlike a search. Another addon's scan is used as well. The list is read in slices of a few milliseconds.
-- Kept: the lowest buyout for one, how many are up, and the day, for each realm and faction; the goblins' auction houses apart. An item that is not up
-- now keeps its last price.
-- Auctioneer (Auc-Advanced), 1.4.113: the game's list is one for all addons, so with Auctioneer loaded its own full scan makes the request
-- (AucAdvanced.Scan.StartScan with GetAll, what its button calls) and both read the answer. It wants the window open until it is through.
----------------------------------------------------------------------
local P = {}
UF.Prices = P
P.WAIT = 15 * 60          -- seconds between two scans
P.SLICE = 4               -- milliseconds a frame
local MANY = 100000       -- number and day are kept as one: day * MANY + number

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function now() return (GetServerTime and GetServerTime()) or time() end

function P.scanOn() return UF.DB().ahScan ~= false end
function P.toggleScan() UF.DB().ahScan = not P.scanOn() end
function P.tipOn() return UF.DB().ahTip ~= false end
function P.toggleTip() UF.DB().ahTip = not P.tipOn() end

-- the auction houses of the goblins: Booty Bay, Gadgetzan and Everlook have their own prices
local GOBLIN = { [1434] = true, [1446] = true, [1452] = true }
function P.key(here)
    local realm = GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName and GetRealmName() or "?"
    local side = UnitFactionGroup and UnitFactionGroup("player") or "Neutral"
    if here and C_Map and C_Map.GetBestMapForUnit and GOBLIN[C_Map.GetBestMapForUnit("player") or 0] then side = "Goblin" end
    return realm .. "-" .. side
end
-- The prices that count now: those of the auction house whose window is open, else your faction's (1.4.128: at the goblins' it was your faction's)
function P.side() return P.here or P.key() end
function P.atGoblins() return P.here ~= nil and P.here:find("-Goblin", 1, true) ~= nil end
function P.book(key, make)
    local d = UF.DB()
    if make then
        d.prices = d.prices or {}
        d.prices[key] = d.prices[key] or { p = {}, n = {}, at = 0 }
    end
    return d.prices and d.prices[key]
end

-- what is known of an item: copper for one, how many were up (0: nobody sells it any more, the price is the last one), days ago
function P.of(id)
    local b = id and P.book(P.side())
    local price = b and b.p[id]
    if not price then return nil end
    local n = b.n[id] or 0
    return price, b.gone and b.gone[id] and 0 or n % MANY, math.max(0, math.floor(now() / 86400) - math.floor(n / MANY))
end
-- What one costs when you need a number of them: the average of the cheapest P.BULK, for the one cheapest is often alone (1.4.128). Second and third as P.of.
function P.buy(id)
    local price, up, days = P.of(id)
    if not price then return nil end
    local b = P.book(P.side())
    return b and b.m and b.m[id] or price, up, days
end
function P.ids()             -- every item with a price
    local b, out = P.book(P.side()), {}
    for id in pairs(b and b.p or {}) do out[#out + 1] = id end
    return out
end
function P.isUp(id)          -- false: the last scan or a search did not find it any more
    local b = P.book(P.side())
    return not (b and b.gone and b.gone[id])
end
-- what a search in the auction house found of one item: the lowest price and how many, or nothing
function P.found(id, price, n)
    local b = P.book(P.side(), true)
    b.gone = b.gone or {}
    if b.m and price ~= b.p[id] then b.m[id] = nil end
    if price then
        b.p[id], b.n[id], b.gone[id] = price, math.floor(now() / 86400) * MANY + math.min(n, MANY - 1), nil
    else b.gone[id] = true end
end
function P.age()             -- seconds since the last scan
    local _, at = P.count()
    return at > 0 and math.max(0, now() - at) or nil
end
function P.count()
    local b, n = P.book(P.side()), 0
    for _ in pairs(b and b.p or {}) do n = n + 1 end
    return n, b and b.at or 0
end

-- The cheapest P.BULK of an item while the list is read: { price, how many, price, how many ..., all = how many together }, the lowest first
P.BULK = 20
local function among(out, id, one, count)
    local l = out[id]
    if not l then out[id] = { one, count, all = count }; return end
    local n = #l
    if l.all >= P.BULK and one >= l[n - 1] then return end
    local at = n + 1
    while at > 1 and l[at - 2] > one do at = at - 2 end
    table.insert(l, at, count)
    table.insert(l, at, one)
    l.all = l.all + count
    while l.all - l[#l] >= P.BULK do l.all = l.all - l[#l]; l[#l] = nil; l[#l] = nil end
end
-- their average, without those at more than three times the one in the middle: nobody buys these
local function mean(l)
    local all, seen, middle = math.min(P.BULK, l.all), 0, nil
    for i = 1, #l, 2 do seen = seen + l[i + 1]; if seen * 2 >= all then middle = l[i]; break end end
    local sum, n = 0, 0
    for i = 1, #l, 2 do
        if l[i] > middle * 3 or n >= all then break end
        local k = math.min(l[i + 1], all - n)
        sum, n = sum + l[i] * k, n + k
    end
    return sum / n
end
-- one auction into the list; false when the game no longer has it
function P.read(i, out)
    local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id = C_AuctionHouse.GetReplicateItemInfo(i)
    count, buyout, id = plain(count), plain(buyout), plain(id)
    if type(id) ~= "number" or type(count) ~= "number" or id <= 0 then return false end
    if count > 0 and type(buyout) == "number" and buyout > 0 then      -- without a buyout there is only a bid
        local one = math.max(1, math.floor(buyout / count))
        if not out.p[id] or one < out.p[id] then out.p[id] = one end
        out.n[id] = (out.n[id] or 0) + count
        among(out.l, id, one, count)
    end
    return true
end
-- whole: the list was read to its end, so what is not on it is not for sale any more (1.4.120: b.gone; its last price stays)
function P.keep(out, key, whole)
    local b, day, items = P.book(key, true), math.floor(now() / 86400), 0
    b.gone, b.m = b.gone or {}, b.m or {}
    if whole then for id in pairs(b.p) do b.gone[id] = not out.p[id] or nil end end
    for id, price in pairs(out.p) do
        b.gone[id] = nil
        local each = out.l and out.l[id] and mean(out.l[id])
        b.m[id] = each and each > price * 1.02 and math.floor(each + 0.5) or nil        -- only where it is another price
        b.p[id], b.n[id] = price, day * MANY + math.min(out.n[id], MANY - 1)
        items = items + 1
    end
    b.at = now()
    return items
end

local worker = CreateFrame("Frame")
worker:Hide()
P._worker = worker      -- for the offline test
function P.start()
    local total = C_AuctionHouse.GetNumReplicateItems()
    if P.job or type(total) ~= "number" or total == 0 then return end
    P.asked = nil
    P.job = { i = 0, total = total, bad = 0, out = { p = {}, n = {}, l = {} }, key = P.key(true) }
    worker:Show()
end
function P.work()
    local j = P.job
    if not j then worker:Hide(); return end
    local clock = debugprofilestop
    local stop = clock and clock() + P.SLICE
    for k = 1, 5000 do
        if j.i >= j.total then break end
        if not P.read(j.i, j.out) then j.bad = j.bad + 1 end
        j.i = j.i + 1
        if j.i == j.total then j.total = math.max(j.total, C_AuctionHouse.GetNumReplicateItems() or 0) end      -- more of it came meanwhile
        if stop and k % 50 == 0 and clock() > stop then break end
    end
    if j.i < j.total then return end
    P.job = nil
    worker:Hide()
    if j.bad > j.total / 2 then return end      -- the list was gone before we were through
    local items = P.keep(j.out, j.key, j.bad * 50 <= j.total)
    UF.DB().pricesAt = now()
    UF.say("Auction prices saved for " .. items .. " items.")
    if UF.DisenchantList then UF.try("Disenchant list: new prices", UF.DisenchantList.refresh) end
end
worker:SetScript("OnUpdate", function()
    local ok = UF.try("Auction prices: reading", P.work)
    if not ok then P.job = nil; worker:Hide() end
end)

function P.ready() return now() - (UF.DB().pricesAt or 0) >= P.WAIT end
-- Auctioneer's full scan: true when it runs, false when there is none to start; second: seconds until the game answers it again
function P.auctioneer()
    local A = _G.AucAdvanced
    local S = type(A) == "table" and A.Scan
    if not (type(S) == "table" and S.StartScan and S.IsScanning) then return false, 0 end
    if S.IsScanning() then return true, 0 end
    local wait = S.GetAllCooldown and S.GetAllCooldown() or 0
    if wait > 0 then return false, wait end
    UF.try("Auction prices: Auctioneer", function() S.StartScan(nil, nil, nil, nil, nil, true) end)
    return S.IsScanning() and true or false, 0
end
-- second, when it could not: seconds to wait
function P.ask()
    if P.job or not (P.open and C_AuctionHouse and C_AuctionHouse.ReplicateItems) then return false end
    local runs, wait = P.auctioneer()
    if wait > 0 then return false, wait end
    P.asked = now()
    if runs then
        UF.say("Reading the auction house for Auctioneer as well. Keep the window open until Auctioneer says it is finished.")
        return true
    end
    UF.try("Auction prices: asking", C_AuctionHouse.ReplicateItems)
    return true
end
function P.shown()
    P.open, P.here = true, P.key(true)
    if P.scanOn() and P.ready() and C_Timer then
        C_Timer.After(1, function() if P.open and P.ready() then P.ask() end end)      -- the window comes first
    end
end
-- the line on the options page
function P.text()
    if P.job then return "Reading" end
    local n = P.count()
    return n > 0 and (n .. " items") or "None yet"
end
function P.about()
    local n, at = P.count()
    if n == 0 then return "Open the auction house and wait a moment: the prices are read and saved by themselves." end
    local ago = math.max(0, now() - at)
    local when = ago < 3600 and "less than an hour ago" or ago < 86400 and math.floor(ago / 3600) .. " hours ago" or math.floor(ago / 86400) .. " days ago"
    return "Prices of " .. n .. " items are saved, last read " .. when .. ". Each visit to the auction house reads them again, at most once in 15 minutes. Press at the auction house to read them now."
end
function P.press()
    local ok, wait = P.ask()
    if ok then UF.say("Asking for the auction prices. The game answers at most once in 15 minutes.")
    elseif wait then UF.say(("The game gives the prices again in %d minutes."):format(math.ceil(wait / 60)))
    else UF.say("Open the auction house first.") end
end

-- Our prices for Profession Planner (1.4.115). It asks Auctionator, else TradeSkillMaster's public TSM_API.GetCustomPriceValue("DBMinBuyout", "i:<item>"),
-- the lowest buyout of the last scan, which is what we keep. With neither of them installed we answer that one question, and only while it is loaded.
function P.shareOn() return UF.DB().priceShare ~= false end
function P.toggleShare() UF.DB().priceShare = not P.shareOn() end
function P.share()
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded
    if not (loaded and loaded("ProfPlanner")) or rawget(_G, "Auctionator") or rawget(_G, "TSM_API") then return false end
    rawset(_G, "TSM_API", { GetCustomPriceValue = function(source, item)
        if not P.shareOn() or source ~= "DBMinBuyout" and source ~= "DBMarket" then return nil end
        local id = type(item) == "string" and item:match("^i:(%d+)")
        return id and (P.of(tonumber(id))) or nil
    end })
    return true
end
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")      -- every addon that is going to be there is there
login:SetScript("OnEvent", function() UF.try("Auction prices: for Profession Planner", P.share) end)

-- The tooltip: only for an item you can sell, and not in a fight.
local function stackAt(tip)
    local owner = tip.GetOwner and tip:GetOwner()
    if type(owner) ~= "table" or not (owner.GetBagID and owner.GetID) then return 1, false end
    local ok, bag = pcall(owner.GetBagID, owner)
    local slot = ok and owner:GetID()
    if not (ok and type(bag) == "number" and type(slot) == "number" and slot > 0 and C_Container and C_Container.GetContainerItemInfo) then return 1, false end
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if type(info) ~= "table" then return 1, false end
    return plain(info.stackCount) or 1, plain(info.isBound) and true or false
end
function P.tip(tip, data)
    if not P.tipOn() or tip ~= _G.GameTooltip and tip ~= _G.ItemRefTooltip or InCombatLockdown() then return end
    local id = type(data) == "table" and plain(data.id)
    if type(id) ~= "number" then return end
    local price, up, days = P.of(id)
    if not price then return end
    local n, bound = stackAt(tip)
    if bound then return end
    tip:AddDoubleLine("Auction house", V.coinText(price), 1, 0.82, 0, 1, 1, 1)
    if n > 1 then tip:AddDoubleLine("All " .. n, V.coinText(price * n), 1, 0.82, 0, 1, 1, 1) end
    tip:AddLine((up > 0 and up .. " for sale, " or "None for sale now, ") .. (days == 0 and "seen today" or days == 1 and "seen yesterday" or "seen " .. days .. " days ago"), 0.5, 0.5, 0.5)
end
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data) UF.try("Auction prices: the tooltip", P.tip, tip, data) end)
end

local ah = CreateFrame("Frame")
P._frame = ah      -- for the offline test
for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "REPLICATE_ITEM_LIST_UPDATE" }) do UF.try("Auction prices: " .. e, ah.RegisterEvent, ah, e) end
ah:SetScript("OnEvent", function(_, event)
    if event == "AUCTION_HOUSE_SHOW" then P.shown()
    elseif event == "AUCTION_HOUSE_CLOSED" then P.open, P.here = false, nil
    elseif not P.job and (P.asked or P.scanOn() and P.ready()) then P.start() end      -- it comes many times while names load: only the first counts
end)

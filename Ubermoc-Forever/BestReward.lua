----------------------------------------------------------------------
-- Ubermoc Forever: the quest reward that sells for the most (UF.BestReward), 1.4.26.
-- When a quest lets you choose, a gold coin sits on the corner of the reward a vendor pays the most for (the whole stack counts). It shows on the
-- page where you accept the quest and on the one where you choose. No coin when there is nothing to choose, when all pay the same, or while the
-- game does not know every price yet (it is asked for them, and looked at again).
--   * The buttons: QuestInfoRewardsFrame.RewardButtons, a choice has type "choice" and its number as ID
--     (Blizzard_UIPanels_Game/Mainline/QuestInfo.lua, QuestInfo_ShowRewards). They are only read; the coin is a frame of ours on top.
--   * The coin is the game's own (atlas coin-gold, Blizzard_MoneyFrame).
----------------------------------------------------------------------
local _, UF = ...
local R = {}
UF.BestReward = R

local SIZE = 24          -- on an icon of 39

function R.enabled() return UF.DB().bestReward ~= false end

-- Pure. list: one { price = what one sells for, or nil when not known; count = how many }. Returns the best numbers as a set, or nil.
function R.best(list)
    if #list < 2 then return nil end
    local top, low
    for _, it in ipairs(list) do
        if not it.price then return nil end
        local v = it.price * math.max(1, it.count or 1)
        top, low = math.max(top or v, v), math.min(low or v, v)
    end
    if top == low then return nil end
    local out = {}
    for i, it in ipairs(list) do if it.price * math.max(1, it.count or 1) == top then out[i] = true end end
    return out
end

local function plain(v) return not (issecretvalue and issecretvalue(v)) end
local function priceOf(link)
    if not (link and plain(link) and C_Item and C_Item.GetItemInfo) then return nil end
    local price = select(11, C_Item.GetItemInfo(link))       -- asking also makes the game fetch an item it does not know yet
    return type(price) == "number" and plain(price) and price or nil
end

local coins = {}          -- reward button -> its coin
local function coinFor(b)
    local c = coins[b]
    if c then return c end
    c = CreateFrame("Frame", nil, b)
    c:EnableMouse(false)
    c:SetFrameLevel((b:GetFrameLevel() or 1) + 6)
    c:SetSize(SIZE, SIZE)
    c:SetPoint("CENTER", b.Icon or b, b.Icon and "TOPRIGHT" or "TOPLEFT", -4, -4)
    c.tex = c:CreateTexture(nil, "OVERLAY")
    c.tex:SetAllPoints(c)
    if not (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("coin-gold")) then
        c.tex:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    else
        c.tex:SetAtlas("coin-gold")
    end
    c:Hide()
    coins[b] = c
    return c
end

-- the enchanting picture on the other corner: disenchanted it brings more than a vendor pays
local marks = {}
local function markFor(b)
    local m = marks[b]
    if m then return m end
    m = CreateFrame("Frame", nil, b)
    m:EnableMouse(false)
    m:SetFrameLevel((b:GetFrameLevel() or 1) + 6)
    m:SetSize(18, 18)
    m:SetPoint("CENTER", b.Icon or b, "TOPLEFT", 4, -4)
    m.tex = m:CreateTexture(nil, "OVERLAY")
    m.tex:SetAllPoints(m)
    m.tex:SetTexture("Interface\\Icons\\Trade_Engraving")
    m:Hide()
    marks[b] = m
    return m
end

local function talking() local q = _G.QuestFrame; return q and q:IsShown() end

local function disenchantBetter(b)
    if b.objectType ~= "item" or b.type ~= "choice" and b.type ~= "reward" then return false end
    local link = GetQuestItemLink(b.type, b:GetID())
    local id = link and plain(link) and tonumber(tostring(link):match("item:(%d+)"))
    local a = id and UF.Crafting.advise(id, nil, true)
    return a ~= nil and a.best == "disenchant"
end

function R.update()
    local rf = _G.QuestInfoRewardsFrame
    local on, de = {}, {}
    if talking() and rf and rf.IsVisible and rf:IsVisible() and rf.RewardButtons and UF.Crafting.adviceOn() then
        for _, b in ipairs(rf.RewardButtons) do if b:IsShown() and disenchantBetter(b) then de[b] = true end end
    end
    if R.enabled() and talking() and rf and rf.IsVisible and rf:IsVisible() and rf.RewardButtons then
        local list, buttons = {}, {}
        for _, b in ipairs(rf.RewardButtons) do
            if b:IsShown() and b.type == "choice" then
                local i = b:GetID()
                local it = { price = 0, count = 1 }             -- a currency: no vendor buys it
                if b.objectType == "item" then
                    it.price = priceOf(GetQuestItemLink("choice", i))
                    local n = select(3, GetQuestItemInfo("choice", i))
                    it.count = type(n) == "number" and plain(n) and n or 1
                end
                list[#list + 1], buttons[#buttons + 1] = it, b
            end
        end
        for i in pairs(R.best(list) or {}) do on[buttons[i]] = true end
    end
    for b, c in pairs(coins) do if not on[b] then c:Hide() end end
    for b in pairs(on) do coinFor(b):Show() end
    for b, m in pairs(marks) do if not de[b] then m:Hide() end end
    for b in pairs(de) do markFor(b):Show() end
end

function R.toggle() UF.DB().bestReward = not R.enabled(); R.update() end

local drv, acc = CreateFrame("Frame"), 0
drv:Hide()
drv:SetScript("OnUpdate", function(self, dt)
    acc = acc + dt
    if acc < 0.2 then return end
    acc = 0
    UF.try("BestReward.update", R.update)
    if not talking() then self:Hide() end
end)
local ev = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_DETAIL", "QUEST_COMPLETE" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", function() acc = 0; drv:Show() end)

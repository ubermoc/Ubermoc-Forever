----------------------------------------------------------------------
-- Ubermoc Forever: the profession guide (UF.Crafting, 1.4.116). For every profession, yours first: the cheapest way from your skill to 300 (what to make
-- and how many), the shopping list for it with help buying at the auction house and at vendors, and what your recipes earn at the auction house and at a
-- vendor. The recipes are in Recipes.lua (tools/build_recipes.py); the prices are the ones saved by UF.Prices (Vendor.lua) and seen at vendors.
-- Nothing is bought without your press: at the auction house the game's own Buy button and question do it, at a vendor our question does.
----------------------------------------------------------------------
local _, UF = ...
local C = {}
UF.Crafting = C

C.TOP = 300
C.CAPS = { { 75, "Journeyman" }, { 150, "Expert" }, { 225, "Artisan" } }     -- the skill where a rank ends and the next one, needed to go on
C.CUT, C.CUT_GOBLINS = 0.05, 0.15       -- what the auction house keeps of a sale: your faction's, and the goblins' in Booty Bay, Gadgetzan and Everlook
function C.cut() return UF.Prices.atGoblins() and C.CUT_GOBLINS or C.CUT end
local EFFORT = 10           -- copper: of two ways that cost the same, the one with fewer crafts
local SWITCH = 60           -- and the one that changes recipes less often
-- where a rank does not come from a trainer
local RANKS = { [185] = { Expert = "Learned from a book, the Expert Cookbook, that vendors sell.", Artisan = "Learned by a quest, from level 35." },
    [129] = { Expert = "Learned from a book, Expert First Aid, that vendors sell.", Artisan = "Learned by a quest, from level 35." },
    [356] = { Expert = "Learned from a book, Expert Fishing, that vendors sell.", Artisan = "Learned by a quest, from level 35." } }
-- What you gather, by the skill it needs (as in Classic; skinning goes by the level of the animal, so about). Fishing has no list: any water trains it.
local GATHER = {
    [182] = { { 1, 2447, "Peacebloom" }, { 1, 765, "Silverleaf" }, { 15, 2449, "Earthroot" }, { 50, 785, "Mageroyal" }, { 70, 2450, "Briarthorn" }, { 85, 3820, "Stranglekelp" }, { 100, 2453, "Bruiseweed" },
        { 115, 3355, "Wild Steelbloom" }, { 120, 3369, "Grave Moss" }, { 125, 3356, "Kingsblood" }, { 150, 3357, "Liferoot" }, { 160, 3818, "Fadeleaf" }, { 170, 3821, "Goldthorn" },
        { 185, 3358, "Khadgar's Whisker" }, { 195, 3819, "Wintersbite" }, { 205, 4625, "Firebloom" }, { 210, 8831, "Purple Lotus" }, { 220, 8836, "Arthas' Tears" }, { 230, 8838, "Sungrass" },
        { 235, 8839, "Blindweed" }, { 245, 8845, "Ghost Mushroom" }, { 250, 8846, "Gromsblood" }, { 260, 13464, "Golden Sansam" }, { 270, 13463, "Dreamfoil" }, { 280, 13465, "Mountain Silversage" },
        { 285, 13466, "Plaguebloom" }, { 290, 13467, "Icecap" }, { 300, 13468, "Black Lotus" } },
    [186] = { { 1, 2770, "Copper Ore" }, { 65, 2771, "Tin Ore" }, { 75, 2775, "Silver Ore" }, { 125, 2772, "Iron Ore" }, { 155, 2776, "Gold Ore" }, { 175, 3858, "Mithril Ore" }, { 230, 7911, "Truesilver Ore" },
        { 245, 10620, "Thorium Ore" } },
    [393] = { { 1, 2318, "Light Leather" }, { 75, 2319, "Medium Leather" }, { 125, 4234, "Heavy Leather" }, { 180, 4304, "Thick Leather" }, { 230, 8170, "Rugged Leather" } },
}
C.GATHER = GATHER

function C.enabled() return UF.DB().crafting ~= false end
function C.toggle()
    UF.DB().crafting = not C.enabled()
    C.buttons()
    if not C.enabled() and C.hide then C.hide() end
end

----------------------------------------------------------------------
-- The recipes and the items
----------------------------------------------------------------------
local recipes, items, makers = {}, nil, nil
function C.recipes(line)
    if recipes[line] then return recipes[line] end
    local out = {}
    recipes[line] = out
    for row in ((UF.RECIPES or {})[line] or ""):gmatch("[^\n]+") do
        local f = {}
        for v in (row .. "|"):gmatch("([^|]*)|") do f[#f + 1] = v end
        local r = { spell = tonumber(f[1]), name = f[2], item = tonumber(f[3]), count = tonumber(f[4]), learn = tonumber(f[5]), yellow = tonumber(f[6]), grey = tonumber(f[7]),
            kind = f[8], fee = tonumber(f[9]) or 0, teach = tonumber(f[10]) or 0, where = f[11], line = line, mats = {}, tools = f[13] ~= "" and f[13] or nil }
        r.slow = r.name:find("^Transmute") and true or r.spell == 18560 or nil        -- (Mooncloth) once in a day or more: no way to level and nothing to count on as a material
        for id, n in (f[12] or ""):gmatch("(%d+):(%d+)") do r.mats[#r.mats + 1] = { tonumber(id), tonumber(n) } end
        out[#out + 1] = r
    end
    return out
end
local function itemRow(id)
    if not items then
        items = {}
        for i, name, sells, asks in (UF.RECIPE_ITEMS or ""):gmatch("(%d+)|([^|\n]*)|(%d+)|(%d*)") do items[tonumber(i)] = { name, tonumber(sells), tonumber(asks) } end
    end
    return items[id]
end
-- what makes an item, in any profession
local function makersOf(id)
    if not makers then
        makers = {}
        for line in pairs(UF.RECIPES or {}) do
            for _, r in ipairs(C.recipes(line)) do
                if r.item > 0 then makers[r.item] = makers[r.item] or {}; table.insert(makers[r.item], r) end
            end
        end
    end
    return makers[id] or {}
end
function C.itemName(id)
    local n = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
    if type(n) == "string" and n ~= "" and not (issecretvalue and issecretvalue(n)) then return n end
    return itemRow(id) and itemRow(id)[1] or "Item " .. id
end
function C.sells(id) return itemRow(id) and itemRow(id)[2] or 0 end        -- what a vendor pays for one
-- what a vendor asks for one, for what vendors always have: as you saw it, else from the list
function C.asks(id) return (UF.DB().vendorPrices or {})[id] or itemRow(id) and itemRow(id)[3] or nil end

----------------------------------------------------------------------
-- You: skill, known recipes, what you have
----------------------------------------------------------------------
-- every profession, yours first: { line, name, icon, rank, max, mine }
function C.lines()
    local out, had = {}, {}
    for _, p in ipairs(UF.Trainers.professions()) do p.mine = true; had[p.line] = true; out[#out + 1] = p end
    for _, k in ipairs(UF.Trainers.SKILLS) do if not had[k[1]] then out[#out + 1] = { line = k[1], name = k[2], rank = 0, max = 0 } end end
    return out
end
function C.known(line)
    local g = UF.guid()
    local all = g and UF.DB().knownRecipes and UF.DB().knownRecipes[g]
    return all and all[line]
end
function C.learned(line, set)       -- from Professions.lua, after it read an opened profession window
    local d, g = UF.DB(), UF.guid()
    if not g then return end
    d.knownRecipes = d.knownRecipes or {}
    d.knownRecipes[g] = d.knownRecipes[g] or {}
    d.knownRecipes[g][line] = set
    C.changed()
end
local function knows(r)
    local set = C.known(r.line)
    if set and set[r.spell] then return true end
    if r.kind ~= "a" then return false end
    for _, p in ipairs(UF.Trainers.professions()) do if p.line == r.line then return true end end
    return false
end
local function mail() local d, g = UF.DB(), UF.guid() or "?"; d.boughtMail = d.boughtMail or {}; d.boughtMail[g] = d.boughtMail[g] or {}; return d.boughtMail[g] end
C.mail = mail
-- bags and bank, and what you bought that is still in the mail
function C.have(id)
    local count = C_Item and C_Item.GetItemCount or _G.GetItemCount
    local n = count and count(id, true)
    if type(n) ~= "number" or issecretvalue and issecretvalue(n) then n = 0 end
    return n + (mail()[id] or 0)
end

----------------------------------------------------------------------
-- What things cost
----------------------------------------------------------------------
-- a material you can buy and make: the cheaper way, unless you chose the other one yourself ("buy" or "make", for each character)
function C.way(id) local g, all = UF.guid(), UF.DB().matWay; return g and all and all[g] and all[g][id] or nil end
function C.setWay(id, way)
    local d, g = UF.DB(), UF.guid()
    if not g then return end
    d.matWay = d.matWay or {}
    d.matWay[g] = d.matWay[g] or {}
    d.matWay[g][id] = way
    C.changed()
end
-- M.cost(id, skill): the cheapest way to one of an item: copper, "vendor", "auction", "craft" (from what you know, or can learn by that skill in this
-- profession), "gone" (nobody sells it now: its last price) or "guess" (no price known), and for a craft the recipe
function C.market(line, rank)
    local M, memo, visiting = {}, {}, {}
    local mineToo = {}
    for _, p in ipairs(UF.Trainers.professions()) do mineToo[p.line] = p.rank end
    local function can(r, skill)
        if r.line == line then return knows(r) or (r.kind == "a" or r.kind == "t") and (r.learn or 999) <= skill end
        return mineToo[r.line] and knows(r)
    end
    -- both ways to one of an item: what buying costs and where, what making costs, with which recipe, and whether that is a guess (1.4.125)
    function M.ways(id, skill)
        skill = math.max(skill or 0, rank or 0)
        local buy, from = C.asks(id), "vendor"
        local a, up = UF.Prices.buy(id)
        if a and (not buy or a < buy and up ~= 0) then buy, from = a, up == 0 and "gone" or "auction" end
        local make, recipe, guess
        visiting[id] = true
        for _, r in ipairs(makersOf(id)) do
            if not r.slow and can(r, skill) then
                local sum, about = 0, false
                for _, m in ipairs(r.mats) do
                    local each, how = M.cost(m[1], skill)
                    sum, about = sum + each * m[2], about or how == "guess" or how == "gone"
                end
                sum = sum / r.count
                if sum < (make or math.huge) then make, recipe, guess = sum, r, about end
            end
        end
        visiting[id] = nil
        return buy, buy and from or nil, make, recipe, guess
    end
    function M.cost(id, skill)
        skill = math.max(skill or 0, rank or 0)
        local key = id * 1000 + skill
        if memo[key] then return memo[key][1], memo[key][2], memo[key][3] end
        if visiting[id] then return math.huge, "guess" end
        local best, from, make, recipe = M.ways(id, skill)
        local way = C.way(id)
        if recipe and (not best or way == "make" or way ~= "buy" and (make < best or from == "gone")) then best, from = make, "craft" else recipe = nil end
        if not best then best, from = math.max(50, C.sells(id) * 4), "guess" end
        if not next(visiting) then memo[key] = { best, from, recipe } end        -- not what was found on the way through a circle
        return best, from, recipe
    end
    -- the materials of one craft, and whether a price in it is a guess
    function M.craft(r, skill)
        local sum, guess = 0, false
        for _, m in ipairs(r.mats) do
            local c, from = M.cost(m[1], math.max(skill or 0, r.learn or 0))
            sum = sum + c * m[2]
            guess = guess or from == "guess" or from == "gone"
        end
        return sum, guess
    end
    -- what learning it costs: copper and how, or nil when there is no known way
    function M.fee(r)
        if knows(r) or r.kind == "a" then return 0, "known" end
        local ah = r.teach > 0 and UF.Prices.of(r.teach)
        if r.kind == "t" then return r.fee, "trainer" end
        if r.kind == "v" and (not ah or r.fee <= ah) then return r.fee, "vendor" end
        if ah then return ah, "auction" end
    end
    return M
end

----------------------------------------------------------------------
-- The way to 300
----------------------------------------------------------------------
-- how likely a craft gives a point (orange always; yellow and green about as in Classic)
function C.chance(r, skill)
    if skill < r.yellow then return 1 end
    if skill >= r.grey then return 0 end
    return skill < (r.yellow + r.grey) / 2 and 0.75 or 0.25
end
-- { { r, from, to, crafts, fee, how } } : what to make from this skill on, for the least money. For each skill from the top down: the cheapest way on from
-- there with every recipe in hand, which either goes on with it for the next point or changes to the best one there (paying for learning it).
function C.route(line, rank, top)
    local M, use = C.market(line, rank), {}
    rank, top = math.max(1, rank), top or C.TOP
    for _, r in ipairs(C.recipes(line)) do
        local fee, how = M.fee(r)
        local learn = how == "known" and math.min(r.learn or 1, rank) or r.learn
        if fee and learn and r.grey > rank and not r.slow then
            use[#use + 1] = { r = r, fee = fee, how = how, learn = learn, each = math.max(0, M.craft(r) - C.sells(r.item) * r.count) + EFFORT }
        end
    end
    local best, pick, hold, stay = { [top] = 0 }, {}, {}, {}
    for s = top - 1, rank, -1 do
        stay[s] = {}
        for i, u in ipairs(use) do
            local cost
            if s >= u.learn and s < u.r.grey then
                local on, change = hold[i], best[s + 1]
                local go = on and (not change or on <= change)
                local rest = go and on or change
                if rest then
                    cost = u.each / C.chance(u.r, s) + rest
                    stay[s][i] = go or nil
                    local all = cost + u.fee + SWITCH
                    if not best[s] or all < best[s] then best[s], pick[s] = all, i end
                end
            end
            hold[i] = cost
        end
    end
    local out, s, i = {}, rank, nil
    while s < top do
        if not pick[s] and not i then break end
        i = i or pick[s]
        local u, from, crafts = use[i], s, 0
        repeat
            crafts = crafts + 1 / C.chance(u.r, s)
            local go = stay[s][i]
            s = s + 1
        until not go or s >= top
        out[#out + 1] = { r = u.r, from = from, to = s, crafts = math.ceil(crafts - 0.001), fee = u.fee, how = u.how }
        i = nil
    end
    return out, M
end

-- the route with the ranks to train on the way: { rank = "Expert", cap } among the steps
function C.withRanks(route, max)
    local out, n = {}, 1
    if max == 0 then out[1] = { rank = "Apprentice", cap = 0 } end
    while C.CAPS[n] and C.CAPS[n][1] < math.max(max, 75) do n = n + 1 end
    for _, step in ipairs(route) do
        while C.CAPS[n] and step.to > C.CAPS[n][1] do out[#out + 1] = { rank = C.CAPS[n][2], cap = C.CAPS[n][1] }; n = n + 1 end
        out[#out + 1] = step
    end
    return out
end

----------------------------------------------------------------------
-- The shopping list
----------------------------------------------------------------------
C.SCOPES = { "next", "rank", "all" }
C.SCOPE_NAMES = { next = "the next step", rank = "up to the next rank", all = "all the way" }
-- What these steps need beyond what you have: { { id, n, each, from } }, the sum, and what to make first on the way { item id: crafts }. What one step
-- makes is there for the next. Last: the same for each step, { step: { buy = { those }, make = { { id, crafts } } } } (1.4.122).
function C.shopping(steps, M, have)
    have = have or C.have
    local stock, need, order, first, by, cur = {}, {}, {}, {}, {}, nil
    local function left(id) if not stock[id] then stock[id] = have(id) end return stock[id] end
    local function want(id, n, skill, depth)
        local use = math.min(n, left(id))
        stock[id] = stock[id] - use
        n = n - use
        if n <= 0 then return end
        local _, from, r = M.cost(id, skill)
        if from == "craft" and depth < 6 then
            local runs = math.ceil(n / r.count)
            first[id] = (first[id] or 0) + runs
            if not cur.made[id] then cur.made[id] = { id, 0 }; cur.make[#cur.make + 1] = cur.made[id] end
            cur.made[id][2] = cur.made[id][2] + runs
            for _, m in ipairs(r.mats) do want(m[1], m[2] * runs, skill, depth + 1) end
            stock[id] = left(id) + runs * r.count - n
            return
        end
        if not need[id] then need[id] = 0; order[#order + 1] = id end
        need[id] = need[id] + n
        if not cur.at[id] then cur.at[id] = { id = id, n = 0 }; cur.buy[#cur.buy + 1] = cur.at[id] end
        cur.at[id].n = cur.at[id].n + n
    end
    for _, s in ipairs(steps) do
        if s.r then
            cur = { buy = {}, make = {}, at = {}, made = {} }
            by[s] = cur
            for _, m in ipairs(s.r.mats) do want(m[1], m[2] * s.crafts, s.r.learn or 0, 1) end
            if s.r.item > 0 then stock[s.r.item] = left(s.r.item) + s.crafts * s.r.count end
        end
    end
    local out, sum, of = {}, 0, {}
    for _, id in ipairs(order) do
        local each, from = M.cost(id)
        if from == "craft" then each, from = C.asks(id) or UF.Prices.of(id) or each, C.asks(id) and "vendor" or UF.Prices.of(id) and "auction" or "guess" end
        of[id] = { id = id, n = need[id], each = each, from = from }
        out[#out + 1] = of[id]
        sum = sum + each * need[id]
    end
    local rankOf = { auction = 1, guess = 2, gone = 3, vendor = 4 }
    for _, g in pairs(by) do for _, e in ipairs(g.buy) do e.each, e.from = of[e.id].each, of[e.id].from end end
    local function before(a, b)
        if a.from ~= b.from then return rankOf[a.from] < rankOf[b.from] end
        if a.each * a.n ~= b.each * b.n then return a.each * a.n > b.each * b.n end
        return a.id < b.id
    end
    table.sort(out, before)
    for _, g in pairs(by) do table.sort(g.buy, before) end
    return out, sum, first, by
end
-- the steps a scope takes in
function C.within(route, scope, max)
    local out, cap = {}, math.max(75, max)
    for i, s in ipairs(route) do
        if scope == "rank" and s.from < cap and s.to > cap then          -- goes on after the rank: only its part up to there
            local n = 0
            for skill = s.from, cap - 1 do n = n + 1 / C.chance(s.r, skill) end
            out[#out + 1] = { r = s.r, from = s.from, to = cap, crafts = math.ceil(n - 0.001), fee = s.fee, how = s.how }
        elseif scope == "all" or scope == "next" and i == 1 or scope == "rank" and s.from < cap then out[#out + 1] = s end
    end
    return out
end

----------------------------------------------------------------------
-- The deposit of an auction. It comes back when the item sells and is lost when it does not (MailFrame.lua adds it to what a seller gets). The game works it out
-- itself (CalculateCommodityDeposit); what share of the vendor's price that is gets saved at the auction house, for when the game does not answer elsewhere.
----------------------------------------------------------------------
local SHARE = { 0.15, 0.3, 0.6 }        -- by how long it is up, until the real shares were seen
local SAMPLES = { 4306, 2592, 2841, 3575, 4338, 2589 }      -- silk, wool, bronze, iron, mageweave, linen
local function ask(id, long, n)
    local f = C_AuctionHouse and C_AuctionHouse.CalculateCommodityDeposit
    if not f then return nil end
    local stack = C_Item and C_Item.GetItemInfo and select(8, C_Item.GetItemInfo(id))
    if stack == 1 then return nil end           -- it answers for goods sold by the piece; gear has a sum of its own, which wants the very item
    local ok, v = pcall(f, id, long, n)
    if ok and type(v) == "number" and not (issecretvalue and issecretvalue(v)) and v > 0 then return v end
end
-- how long you put things up, as the auction house remembers it: 1, 2 or 3
function C.long() local v = GetCVar and tonumber(GetCVar("auctionHouseDurationDropdown")); return v and SHARE[v] and v or 2 end
function C.learnDeposit()
    for long in ipairs(SHARE) do
        for _, id in ipairs(SAMPLES) do
            local v = C.sells(id) > 0 and ask(id, long, 200)
            if v then local d = UF.DB(); d.depositShare = d.depositShare or {}; d.depositShare[long] = v / (C.sells(id) * 200); break end
        end
    end
end
-- copper for n of an item, and whether that is only about right
function C.deposit(id, n)
    local long = C.long()
    local v = ask(id, long, n)
    if v then return v, false end
    local seen = (UF.DB().depositShare or {})[long]
    return math.max(1, math.floor(C.sells(id) * n * (seen or SHARE[long]))), not seen
end

----------------------------------------------------------------------
-- Making money
----------------------------------------------------------------------
-- { { r, cost, guess, up, price, days, auction, vendor, best, where, doubt } } for one craft each, the best first. learnable: also what you could learn.
-- doubt: only one is for sale, or a few at more than twice what it costs: that is a wish and not a price.
function C.money(line, rank, learnable)
    local M, out = C.market(line, rank), {}
    for _, r in ipairs(C.recipes(line)) do
        local known = knows(r)
        local _, how = M.fee(r)
        if r.item > 0 and (known or learnable and how) then
            local cost, guess = M.craft(r)
            local price, up, days = UF.Prices.of(r.item)
            local e = { r = r, cost = cost, guess = guess, price = price, up = up, days = days, known = known, how = how, vendor = C.sells(r.item) * r.count - cost }
            if price then
                e.auction = math.floor(price * r.count * (1 - C.cut())) - cost
                e.deposit, e.depositGuess = C.deposit(r.item, r.count)
                e.doubt = up <= 1 or up <= 3 and e.auction > cost
            end
            e.where = e.auction and e.auction - e.deposit > e.vendor and "auction" or "vendor"       -- it has to be worth it even when it fails to sell once
            e.best = e.where == "auction" and e.auction or e.vendor
            if price or C.sells(r.item) > 0 then out[#out + 1] = e end
        end
    end
    local function class(e) return (e.doubt or e.guess) and 1 or 0 end
    table.sort(out, function(a, b)
        if class(a) ~= class(b) then return class(a) < class(b) end
        if a.best ~= b.best then return a.best > b.best end
        return a.r.spell < b.r.spell
    end)
    return out
end

----------------------------------------------------------------------
-- Buying gear to disenchant (1.4.118): what is for sale for less than what its dust, essence and shards bring
----------------------------------------------------------------------
local groups, groupOf
local function readGroups()
    if groups then return end
    groups, groupOf = {}, {}
    for row in (UF.DISENCHANT or ""):gmatch("[^\n]+") do
        local cl, q, lo, hi, s, gives, ids = row:match("^(%d+)|(%d+)|(%d+)|(%d+)|(%d*)|([^|]*)|(.*)$")
        local g = { class = tonumber(cl), quality = tonumber(q), lo = tonumber(lo), hi = tonumber(hi), skill = tonumber(s), gives = {} }
        for id, chance, from, to in gives:gmatch("(%d+),([%d.]+),(%d+),(%d+)") do g.gives[#g.gives + 1] = { tonumber(id), tonumber(chance) / 100, tonumber(from), tonumber(to) } end
        groups[#groups + 1] = g
        for id in ids:gmatch("%d+") do groupOf[tonumber(id)] = g end
    end
    for id in (UF.DISENCHANT_NEVER or ""):gmatch("%d+") do groupOf[tonumber(id)] = false end
end
-- the group of an item, false for one that cannot be disenchanted; nil with true: the game has to be asked for it first
local function groupFor(id)
    readGroups()
    if groupOf[id] ~= nil then return groupOf[id] end
    local I = C_Item
    local instant = I and I.GetItemInfoInstant
    local class = instant and select(6, instant(id))
    if class ~= 2 and class ~= 4 then return false end
    local name, _, quality, level = I.GetItemInfo(id)
    if type(name) ~= "string" or type(level) ~= "number" then return nil, true end
    groupOf[id] = false
    for _, g in ipairs(groups) do if g.class == class and g.quality == quality and level >= g.lo and level <= g.hi then groupOf[id] = g end end
    return groupOf[id]
end
-- What one of a group is worth after the cut, and whether hardly any of a main material is for sale; nil while one of its materials has no price.
-- Not the plain average (1.4.133): a shard that comes once in twenty and sells for a fortune made anything look like a good buy, while the money was lost
-- nearly every time. So what comes seldom counts for no more than the best of what usually comes, and it is never worth more than the material you get
-- at least half the time. Third: the plain average, luck and all. Fourth: what to pay at most, which also takes the smaller number of pieces into
-- account: for less than that you come out ahead at least two times out of three.
C.SELDOM = 0.15
C.SURE = 2 / 3          -- 1.4.135, it was half: the author wants the price to lean on what you will likely get
local function outcomes(g, each)          -- { { money after the cut, chance, seldom } }, a material with its average number of pieces, or (each) every number by itself
    local l, doubt, keep = {}, false, 1 - C.cut()
    for _, m in ipairs(g.gives) do
        local p, up = UF.Prices.of(m[1])
        if not p then return nil end
        if up <= 3 and m[2] >= C.SELDOM then doubt = true end
        local seldom = m[2] < C.SELDOM
        if each then for n = m[3], m[4] do l[#l + 1] = { p * n * keep, m[2] / (m[4] - m[3] + 1), seldom } end
        else l[#l + 1] = { p * (m[3] + m[4]) / 2 * keep, m[2], seldom } end
    end
    return l, doubt
end
local function sure(l, share)             -- what at least this share of them brings
    table.sort(l, function(x, y) return x[1] > y[1] end)
    local n = 0
    for _, o in ipairs(l) do n = n + o[2]; if n >= share - 0.0001 then return o[1] end end
    return 0
end
function C.dust(g)
    local l, doubt = outcomes(g)
    if not l then return nil end
    local usual, average, sum = 0, 0, 0
    for _, o in ipairs(l) do if not o[3] then usual = math.max(usual, o[1]) end end
    for _, o in ipairs(l) do
        average = average + o[1] * o[2]
        sum = sum + (o[3] and math.min(o[1], usual) or o[1]) * o[2]
    end
    local value = math.min(sum, sure(l, 0.5))
    return value, doubt, average, math.min(value, sure(outcomes(g, true), C.SURE))
end
-- how often, of 100, one bought for this price brings more than it cost
function C.odds(g, price)
    local n = 0
    for _, o in ipairs(outcomes(g, true) or {}) do if o[1] > price then n = n + o[2] end end
    return math.floor(n * 100 + 0.5)
end
-- What the game says on the item itself: whether it can be disenchanted at all, and the skill it asks for when yours is too low. Read once for a skill.
local says, saysAt = {}, nil
function C.gameSays(id, g, skill)
    if saysAt ~= skill then says, saysAt = {}, skill end
    if says[id] == nil then
        local ok, data = pcall(function() return C_TooltipInfo and C_TooltipInfo.GetItemByID and C_TooltipInfo.GetItemByID(id) end)
        local l = ok and type(data) == "table" and data.lines
        if type(l) ~= "table" or #l < 2 then return true end          -- not there yet
        local can, need = UF.Professions.canDisenchant(g.class, g.quality, l, nil, id)
        says[id] = { can and true or false, need }
    end
    return says[id][1], says[id][2]
end
-- { { id, price, up, days, g, value, gain, doubt, average (what it is worth with luck) } }, the most money for one first and the doubtful ones last, and the items to ask the game for. all: also those your Enchanting is too low for
function C.deals(skill, all)
    local out, ask_, worth, doubt, average = {}, {}, {}, {}, {}
    for _, id in ipairs(UF.Prices.ids()) do
        local g, unknown = groupFor(id)
        if unknown then ask_[#ask_ + 1] = id
        elseif g and UF.Prices.isUp(id) and (all or g.skill and g.skill <= skill) then
            if worth[g] == nil then local _; _, doubt[g], average[g], worth[g] = C.dust(g); worth[g] = worth[g] or false end
            local price, up, days = UF.Prices.of(id)
            if worth[g] and price < worth[g] then
                local can, need = C.gameSays(id, g, skill)
                if can and (all or not need) then
                    out[#out + 1] = { id = id, price = price, up = up, days = days, g = g, need = need or g.skill, value = worth[g], gain = worth[g] - price, doubt = doubt[g], average = average[g] }
                end
            end
        end
    end
    table.sort(out, function(a, b) if a.doubt ~= b.doubt then return b.doubt end if a.gain ~= b.gain then return a.gain > b.gain end return a.id < b.id end)
    return out, ask_
end

----------------------------------------------------------------------
-- One of your own things: disenchant it or sell it (1.4.131). In the tooltip of gear and, on quest rewards, by BestReward.lua. Only with Enchanting.
----------------------------------------------------------------------
local function coin(n) n = math.floor(n + 0.5); return n < 0 and "-" .. UF.Vendor.coinText(-n) or UF.Vendor.coinText(n) end
function C.adviceOn() return UF.DB().deTip ~= false end
function C.toggleAdvice() UF.DB().deTip = not C.adviceOn() end
function C.enchanting()          -- your skill, or nil without it
    for _, p in ipairs(UF.Trainers.professions()) do if p.line == 333 then return p.rank end end
end
-- nil when it cannot be disenchanted (or the game does not know it yet). lines: its tooltip's, when there is one. bound: it cannot be auctioned.
-- { g, skill, need (the Enchanting it asks, when yours is lower), disenchant, vendor, auction (all after the cut; nil: no price), best }
function C.advise(id, lines, bound)
    if not (C.adviceOn() and id) then return nil end
    local skill = C.enchanting()
    local g = skill and groupFor(id)
    if not g then return nil end
    local need
    if lines then
        local can, asks = UF.Professions.canDisenchant(g.class, g.quality, lines, nil, id)
        if not can then return nil end
        need = asks
    elseif g.skill and g.skill > skill then need = g.skill end
    local vendor = C_Item and C_Item.GetItemInfo and select(11, C_Item.GetItemInfo(id))
    local a = { g = g, skill = skill, need = need, disenchant = C.dust(g), vendor = type(vendor) == "number" and vendor or 0 }
    local price, up = UF.Prices.of(id)
    if not bound and price and up > 0 then a.auction = price * (1 - C.cut()) end
    if a.disenchant then
        a.best = "vendor"
        local most = a.vendor
        if a.auction and a.auction > most then a.best, most = "auction", a.auction end
        if not need and a.disenchant > most then a.best = "disenchant" end
    end
    return a
end
local BEST = { disenchant = "Best: disenchant it", vendor = "Best: sell it to a vendor", auction = "Best: sell it at the auction house" }
function C.adviceTip(tip, data)
    if tip ~= _G.GameTooltip and tip ~= _G.ItemRefTooltip or InCombatLockdown() then return end
    local id = type(data) == "table" and data.id
    if type(id) ~= "number" or issecretvalue and issecretvalue(id) then return end
    local bound = false
    for _, l in ipairs(data.lines or {}) do
        local s = l.leftText
        if type(s) == "string" and not (issecretvalue and issecretvalue(s)) and (s == _G.ITEM_SOULBOUND or s == _G.ITEM_BIND_ON_PICKUP or s == _G.ITEM_BIND_QUEST) then bound = true end
    end
    local a = C.advise(id, data.lines, bound)
    if not a then return end
    tip:AddLine("Disenchants into:", 1, 0.82, 0)
    for _, m in ipairs(a.g.gives) do
        tip:AddDoubleLine("  " .. C.itemName(m[1]) .. (m[3] == m[4] and "" or " x" .. m[3] .. "-" .. m[4]), ("%d%%"):format(math.floor(m[2] * 100 + 0.5)), 1, 1, 1, 0.7, 0.7, 0.7)
    end
    if a.need then tip:AddLine(("Needs Enchanting %d, yours is %d"):format(a.need, a.skill), 1, 0.3, 0.3) end
    if a.disenchant then tip:AddDoubleLine("Disenchanted, without luck", coin(a.disenchant), 1, 0.82, 0, 1, 1, 1)
    else tip:AddLine("No price for its materials yet: open the auction house.", 0.5, 0.5, 0.5) end
    tip:AddDoubleLine("Vendor", coin(a.vendor), 1, 0.82, 0, 1, 1, 1)
    if a.auction then tip:AddDoubleLine("Auction house, after its cut", coin(a.auction), 1, 0.82, 0, 1, 1, 1) end
    if a.best then tip:AddLine(BEST[a.best], 0.25, 0.85, 0.25) end
end
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data) UF.try("Disenchant advice: the tooltip", C.adviceTip, tip, data) end)
end

----------------------------------------------------------------------
-- Buying
----------------------------------------------------------------------
C.coin = coin
local function atAuction() return UF.Prices.open and _G.AuctionHouseFrame and _G.AuctionHouseFrame:IsShown() end

local plans = {}
function C.changed() plans = {} end
function C._reset() recipes, items, makers, plans, C.shops, groups, groupOf = {}, nil, nil, {}, nil, nil, nil end      -- for the offline test
-- the route of a profession, kept until something it depends on changes
function C.plan(p)
    local _, at = UF.Prices.count()
    local key = p.rank .. ":" .. p.max .. ":" .. at
    local k = plans[p.line]
    if not (k and k.key == key) then
        local route, M = C.route(p.line, p.rank)
        k = { key = key, route = route, M = M }
        plans[p.line] = k
    end
    return k.route, k.M
end
-- The list for making money (1.4.124): how many of each thing you want to make to sell, saved for each character and profession: { spell: crafts }
function C.wanted(line)
    local g, all = UF.guid(), UF.DB().moneyList
    return g and all and all[g] and all[g][line] or {}
end
function C.want(line, spell, by)
    local d, g = UF.DB(), UF.guid()
    if not g then return end
    d.moneyList = d.moneyList or {}
    d.moneyList[g] = d.moneyList[g] or {}
    local l = d.moneyList[g][line] or {}
    d.moneyList[g][line] = l
    local n = math.max(0, (l[spell] or 0) + by)
    l[spell] = n > 0 and n or nil
end
-- these as steps, like those of the way to 300, the best profit first; and every craft that can be on the page
function C.sellSteps(p)
    local want, steps, all = C.wanted(p.line), {}, {}
    for _, e in ipairs(C.money(p.line, p.rank, false)) do
        local n = want[e.r.spell] or 0
        if n > 0 or e.best > 0 and not e.doubt then
            local s = { r = e.r, crafts = math.max(1, n), n = n, e = e }
            all[#all + 1] = s
            if n > 0 then steps[#steps + 1] = s end
        end
    end
    return steps, all
end
-- one made: one less to buy for
function C.crafted(spell)
    local g, all = UF.guid(), UF.DB().moneyList
    for line, l in pairs(g and all and all[g] or {}) do if l[spell] then C.want(line, spell, -1); C.refresh(); return end end
end
-- your list, the one of the two you last looked at: its steps, the market, whose profession
local function current()
    local g = UF.guid()
    local l = g and UF.DB().shopList and UF.DB().shopList[g]
    for _, p in ipairs(l and C.lines() or {}) do
        if p.line == l.line then
            local route, M = C.plan(p)
            if l.scope == "money" then return (C.sellSteps(p)), M, p, l.scope end
            return C.within(route, l.scope, p.max), M, p, l.scope
        end
    end
end
-- what to buy next at the auction house, in the order of the page: { id, n } of the first step that still needs something from there
function C.nextBuy()
    local steps, M = current()
    if not steps then return end
    local _, _, _, by = C.shopping(steps, M)
    for _, s in ipairs(steps) do for _, e in ipairs(by[s] and by[s].buy or {}) do if e.from == "auction" then return e end end end
end
function C.list()
    local steps, M, p, scope = current()
    if not steps then return nil end
    local out, sum, first = C.shopping(steps, M)
    return out, sum, first, p, scope
end
function C.setList(line, scope)
    local d, g = UF.DB(), UF.guid()
    if not g then return end
    d.shopList = d.shopList or {}
    d.shopList[g] = { line = line, scope = scope }
end

-- The auction house goes to an item, with the amount filled in as soon as the game has the offers. Buy and the question after it are the game's.
local going
function C.find(id, n)
    if not atAuction() then return false end
    local AH = _G.AuctionHouseFrame
    local key = C_AuctionHouse.MakeItemKey(id)
    local run = { id = id, n = n, tries = 0 }
    going = run
    local function go()
        if going ~= run or not atAuction() then return end
        local info = C_AuctionHouse.GetItemKeyInfo(key)
        if not info then                    -- the game asks its server for the item first
            run.tries = run.tries + 1
            if run.tries < 15 then C_Timer.After(0.2, function() UF.try("Shopping list: the item", go) end) else UF.say("The auction house does not know " .. C.itemName(id) .. " right now. Try again.") end
            return
        end
        run.commodity = info.isCommodity
        if AuctionHouseFrameDisplayMode then AH:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy) end        -- so the page of the item opens anew and asks for its offers
        AH:SelectBrowseResult({ itemKey = key, minPrice = UF.Prices.of(id) or 0 })
        UF.say(("%d %s to buy%s."):format(n, C.itemName(id), UF.Prices.of(id) and ", about " .. coin(UF.Prices.buy(id) * n) or ""))
    end
    go()
    return true
end
function C.fill()           -- the offers are there: the amount
    local run = going
    if not (run and run.commodity and not run.filled and atAuction()) then return end
    run.filled = true
    C_Timer.After(0.2, function()
        if going == run and atAuction() then
            UF.try("Shopping list: the amount", function() _G.AuctionHouseFrame:TriggerEvent(_G.AuctionHouseFrameMixin.Event.CommoditiesQuantitySelectionChanged, run.n) end)
        end
    end)
end
-- something was bought: it is in the mail, and the next thing on the list comes up
local pressed
function C.bought(id, n)
    local m = mail()
    m[id] = (m[id] or 0) + n
    if not (going and going.id == id) then return end
    going = nil
    C_Timer.After(1, function()
        if going or not atAuction() then return end
        local e = C.nextBuy()
        if e then C.find(e.id, e.n); return end
        UF.say("You have bought everything on your shopping list that the auction house has. It is in your mail.")
    end)
end

-- a vendor's goods: { id: { index, price of one, how many at a time } }, only what never runs out and costs money alone
local function goods()
    local out = {}
    for i = 1, GetMerchantNumItems and GetMerchantNumItems() or 0 do
        local id = GetMerchantItemID and GetMerchantItemID(i)
        local price, stack, left, extra
        if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
            local t = C_MerchantFrame.GetItemInfo(i)
            if type(t) == "table" then price, stack, left, extra = t.price, t.stackCount, t.numAvailable, t.hasExtendedCost end
        elseif _G.GetMerchantItemInfo then
            local _, _, p, s, a, _, _, x = _G.GetMerchantItemInfo(i)
            price, stack, left, extra = p, s, a, x
        end
        if id and type(price) == "number" and price > 0 and left == -1 and not extra then out[id] = { i, price / math.max(1, stack or 1), math.max(1, stack or 1) } end
    end
    return out
end
C.goods = goods
-- what this vendor has of your list: { { id, n, cost, index } } and the sum
function C.here()
    local have, out, sum = goods(), {}, 0
    for _, e in ipairs(C.list() or {}) do
        local g = have[e.id]
        if g then
            local n = math.ceil(e.n / g[3]) * g[3]
            out[#out + 1] = { id = e.id, n = n, cost = n * g[2], index = g[1] }
            sum = sum + n * g[2]
        end
    end
    return out, sum
end
function C.buyHere(only)
    local list, spent = C.here(), 0
    for _, b in ipairs(list) do
        if (not only or b.id == only) and spent + b.cost <= GetMoney() then
            local most = GetMerchantItemMaxStack and GetMerchantItemMaxStack(b.index) or 1
            local left = b.n
            while left > 0 do local n = math.min(left, math.max(1, most)); BuyMerchantItem(b.index, n); left = left - n end
            spent = spent + b.cost
        end
    end
    UF.say(spent > 0 and "Bought from your shopping list for " .. coin(spent) .. "." or "You do not have the money for that.")
    return spent
end
StaticPopupDialogs["UBERMOCFOREVER_SHOP"] = {
    text = "This vendor has things on your shopping list:\n\n%s\n\nBuy them for %s?",
    button1 = YES,
    button2 = NO,
    OnAccept = function() UF.try("Shopping list: buying", C.buyHere) end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
local refused            -- No to this list: not asked again until it changes or you reload
function C.atVendor()
    local d, seen = UF.DB(), goods()
    for id, g in pairs(seen) do
        if itemRow(id) and g[2] ~= C.asks(id) then d.vendorPrices = d.vendorPrices or {}; d.vendorPrices[id] = g[2]; C.changed() end
    end
    if not C.enabled() or InCombatLockdown() then return end
    local list, sum = C.here()
    if #list == 0 then return end
    local words = {}
    for i, b in ipairs(list) do if i <= 6 then words[i] = b.n .. " " .. C.itemName(b.id) elseif i == 7 then words[i] = "and more" end end
    local text = table.concat(words, "\n")
    if text == refused then return end
    refused = text
    StaticPopup_Show("UBERMOCFOREVER_SHOP", text, coin(sum))
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
local W, H, LIST_W, ROW_H = 860, 596, 440, 24         -- as large as the profession window and the auction house, whose place it takes
C.ROWS, C.LINES = 18, 15
local TEXT_W = W - LIST_W - 60
local PAGES = { "Level up", "Shop to level", "Shop to sell", "Make money" }
local TINT = { orange = { 1, 0.5, 0.25 }, yellow = { 1, 1, 0 }, green = { 0.25, 0.75, 0.25 }, grey = { 0.5, 0.5, 0.5 }, white = { 1, 1, 1 }, gold = { 1, 0.82, 0 } }
local FROM = { auction = "auction house", vendor = "vendor", guess = "no price yet", gone = "nobody sells it now" }
local win, legend, entry, back, rows, info, lines, now, data, none, sum
local page, pick, top, scope, learnable = 1, 1, 1, "rank", false

local function text(parent, font, justify, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    if width then fs:SetWidth(width) end
    return fs
end
local function profit(n) return (n >= 0 and "|cff40d040+" or "|cffff5040") .. coin(n) .. "|r" end
-- who sells a recipe (ids: "66,3364"), of your side, each with where they stand: { name, map, x, y }
function C.sellers(ids)
    local shops = C.shops
    if not shops then
        shops = {}
        for id, name, side, map, x, y in (UF.SELLERS or ""):gmatch("(%d+)|([^|\n]*)|(%a+)|(%d+)|([%d.]+)|([%d.]+)") do
            shops[tonumber(id)] = { name = name, side = side, map = tonumber(map), x = tonumber(x) / 100, y = tonumber(y) / 100 }
        end
        C.shops = shops
    end
    local side, out = UF.QuestGuide.player().faction, {}
    for id in (ids or ""):gmatch("%d+") do
        local s = shops[tonumber(id)]
        if s and s.side:find(side, 1, true) then out[#out + 1] = s end
    end
    return out
end
-- the line that leads to one of them: the arrow goes to the nearest, and pressed again it stops
local function toSeller(r)
    if r.kind ~= "v" or #C.sellers(r.where) == 0 then return nil end
    local kind, ids = UF.Trainers.running()
    local on = kind == "sell" and ids == r.where
    return function()
        if on then UF.Trainers.stop(); C.refresh()
        else
            if win then win:Hide() end
            UF.Trainers.start("sell", r.where)
        end
    end, on and "Stop leading me there" or "Take me there"
end
-- where to learn a recipe
function C.how(r, fee, how)
    if how == "trainer" then return "Learn it from a trainer" .. (fee > 0 and " (" .. coin(fee) .. ")" or "") .. "." end
    if how == "vendor" then
        local all = C.sellers(r.where)
        if all[1] then
            local here = UF.QuestGuide.here()
            local s = here and UF.QuestGuide.nearest(here, all) or all[1]
            return ("Recipe from %s, %s (%s)%s."):format(s.name, UF.Leveling.nameOf(s.map), coin(fee), #all > 1 and ", or " .. #all - 1 .. " other" .. (#all > 2 and "s" or "") or "")
        end
        return "A vendor sells the recipe (" .. coin(fee) .. ")."
    end
    if how == "auction" then return "Recipe at the auction house (" .. coin(fee) .. ")." end
    return ""
end
local function seen(days) return days == 0 and "today" or days == 1 and "yesterday" or days .. " days ago" end

local function iconOf(id) return C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id) or 134400 end

-- The lines of a page: head and sub stand for a thing to make and what goes into it: { name, info, tint, title, side, words, list = { { name, info, tint } }, act, does }
local function gathered(p, out)
    for _, g in ipairs(GATHER[p.line] or {}) do
        local price, up, days = UF.Prices.of(g[2])
        local deposit, about = C.deposit(g[2], 1)
        out[#out + 1] = { name = C.itemName(g[2]), info = price and coin(price) or "no price yet", tint = p.rank >= g[1] and "white" or "grey", title = C.itemName(g[2]), side = "From skill " .. g[1],
            words = p.line == 393 and "Skinned from animals. The skill you need goes by their level." or "You gather this yourself, so all of it is profit.",
            list = { { "Auction house, each", price and coin(price) or "no price yet" }, { "After the auction house's cut", price and coin(price * (1 - C.cut())) or "-" }, { "Deposit, back when it sells", (about and "about " or "") .. coin(deposit) }, { "For sale", price and up .. ", " .. seen(days) or "-" }, { "A vendor pays", C.sells(g[2]) > 0 and coin(C.sells(g[2])) or "?" } } }
    end
    return out
end
local function openRecipe(r)
    local T = C_TradeSkillUI
    if not (T and T.OpenTradeSkill) then return end
    win:Hide()
    local open = _G.ProfessionsFrame and _G.ProfessionsFrame:IsShown() and T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
    if type(open) == "table" and open.professionID == r.line then securecallfunction(T.OpenRecipe, r.spell); return end
    securecallfunction(T.OpenTradeSkill, r.line)
    C_Timer.After(0.4, function() if T.OpenRecipe then UF.try("Profession guide: the recipe", function() securecallfunction(T.OpenRecipe, r.spell) end) end end)
end
local function toTrainer(p) return function() win:Hide(); UF.Trainers.start("prof", p.line) end end

-- a rank to train
local function rankRow(p, s)
    local other = RANKS[p.line] and RANKS[p.line][s.rank]
    return { name = "Train " .. s.rank .. " " .. p.name, info = other and "" or "Trainer", tint = "gold", head = true, icon = 136241, title = s.rank .. " " .. p.name, side = s.cap > 0 and "At skill " .. s.cap or "",
        words = other or (s.cap > 0 and "Your skill stops at " .. s.cap .. " until you have trained this. You can train it a little earlier." or "Learn the profession from a trainer to begin."), list = {},
        act = not other and toTrainer(p) or nil, does = "Take me there" }
end
-- what to make: how many, and for which part of your skill
local function makeRow(p, s, M)
    local r, list = s.r, {}
    local cost, guess = M.craft(r)
    for _, m in ipairs(r.mats) do
        local want, have = m[2] * s.crafts, C.have(m[1])
        list[#list + 1] = { C.itemName(m[1]), ("%d of %d"):format(math.min(have, want), want), have >= want and "green" or "white" }
    end
    list[#list + 1] = { "Materials", (guess and "about " or "") .. coin(cost * s.crafts), "gold" }
    if C.sells(r.item) > 0 then list[#list + 1] = { "A vendor gives back", coin(C.sells(r.item) * r.count * s.crafts), "gold" } end
    local known = s.how == "known"
    local trainer = s.how == "trainer" and p.rank >= (r.learn or 0)
    local act, does = nil, known and "Open the recipe" or "Take me there"
    if known then act = p.mine and function() openRecipe(r) end or nil
    elseif trainer then act = p.mine and toTrainer(p) or nil
    elseif s.how == "vendor" then
        local go, words = toSeller(r)
        act, does = go, words or does
    end
    return { name = ("%d x %s"):format(s.crafts, r.name), info = ("Skill %d to %d"):format(s.from, s.to), tint = "gold", head = true, icon = r.item > 0 and iconOf(r.item) or 136244, title = r.name, side = ("Skill %d to %d"):format(s.from, s.to),
        words = ("Make about %d."):format(s.crafts) .. (known and "" or " " .. C.how(r, s.fee, s.how)) .. (r.tools and " Needs: " .. r.tools .. "." or ""), list = list,
        act = act, does = does }
end
-- a material under it, still to buy
local function buyRow(e, shop, atAH)
    local price, up, days = UF.Prices.of(e.id)
    local about = (e.from == "guess" or e.from == "gone") and "about " or ""
    local l = { { "To buy", e.n .. "" }, { "You have", C.have(e.id) .. "" }, { "Each", about .. coin(e.each) }, { "Together", about .. coin(e.each * e.n), "gold" } }
    if price then l[#l + 1] = { "Auction house", ("%s, %d up, %s"):format(coin(price), up, seen(days)) } end
    if C.asks(e.id) then l[#l + 1] = { "Vendor", coin(C.asks(e.id)) } end
    local act, does
    if shop[e.id] then act, does = function() C.buyHere(e.id) end, "Buy it"
    elseif atAH and e.from ~= "vendor" then act, does = function() win:Hide(); C.find(e.id, e.n) end, "Find it" end
    return { name = ("%d x %s"):format(e.n, C.itemName(e.id)), info = e.from == "guess" and "no price yet" or coin(e.each * e.n) .. (e.from == "vendor" and ", vendor" or e.from == "gone" and ", none for sale" or ""), tint = "white", sub = true, icon = iconOf(e.id), title = C.itemName(e.id), side = FROM[e.from],
        words = shop[e.id] and "This vendor has it." or e.from == "gone" and "Nobody has it up at the auction house right now. The price is the last one seen." or e.from == "vendor" and "Vendors with trade goods have this. When you talk to one, you are asked whether to buy it." or atAH and "The auction house opens it with the amount filled in. You press Buy." or "Open this list at the auction house to buy it there.",
        list = l, act = act, does = does }
end
-- the other way to a material that can be bought and made: what it takes and how much more or less it costs; A changes to it
local function otherRow(id, n, skill, M, deep)
    local buy, where, make, r, guess = M.ways(id, skill)
    if not (buy and r and n > 0) then return nil end
    local _, from = M.cost(id, skill)
    local made = from == "craft"
    local more = (made and buy - make or make - buy) * n
    local about = guess and "about " or ""
    local runs = math.ceil(n / r.count)
    local parts, l = {}, { { "Buy " .. n, coin(buy * n), buy <= make and "green" or "white" }, { "Make " .. n, about .. coin(make * n), make < buy and "green" or "white" }, { "" } }
    for _, m in ipairs(r.mats) do
        parts[#parts + 1] = m[2] * runs .. " x " .. C.itemName(m[1])
        l[#l + 1] = { "Takes " .. parts[#parts], coin(M.cost(m[1], skill) * m[2] * runs) }
    end
    local _, up = UF.Prices.of(id)
    local cheaper = where == "gone" and "Nobody sells it right now, so make it" or make < buy and "Making it is cheaper" or make > buy and "Buying it is cheaper" or "Both cost the same"
    return { name = made and "or buy " .. n or "or make: " .. table.concat(parts, ", "), info = about .. coin(math.abs(more)) .. (more < 0 and " less" or " more"), tint = more < 0 and "green" or "grey", sub = true, deep = deep, way = true, icon = iconOf(made and id or r.mats[1][1]),
        title = C.itemName(id), side = made and FROM[where] or "Make it yourself",
        words = cheaper .. (where ~= "gone" and make ~= buy and ", by " .. about .. coin(math.abs(make - buy) * n) or "") .. "." .. (where == "auction" and up and up < n and (" Only %d for sale."):format(up) or "") .. " The cheaper way is used unless you choose the other.",
        list = l, does = made and "Buy it instead" or "Make it instead",
        act = function()
            local to = made and "buy" or "make"
            local cheapest = (make < buy or where == "gone") and "make" or "buy"
            C.setWay(id, to ~= cheapest and to or nil)          -- the cheaper one again: follow the prices from here on
        end }
end
local function firstMake(id, runs, words)
    return { name = ("First make %d x %s"):format(runs, C.itemName(id)), info = "", tint = "white", sub = true, icon = iconOf(id), title = C.itemName(id), side = "", words = words, list = {} }
end
-- all that stands under a thing to make
local function under(out, s, needs, shop, atAH, M)
    local function other(id, n) out[#out + 1] = otherRow(id, n, s.r.learn or 0, M, true) end
    for _, e in ipairs(needs.buy) do out[#out + 1] = buyRow(e, shop, atAH); other(e.id, e.n) end
    for _, m in ipairs(needs.make) do
        out[#out + 1] = firstMake(m[1], m[2], "Made from what stands above it, and then used for " .. s.r.name .. ".")
        local _, _, r = M.cost(m[1], s.r.learn or 0)
        other(m[1], m[2] * (r and r.count or 1))
    end
    if #needs.buy == 0 and #needs.make == 0 then out[#out + 1] = { name = "You have everything for this", info = "", tint = "green", sub = true, title = s.r.name, words = "Nothing left to buy for this one.", list = {} } end
end
-- a material a step uses: all of it, and what you have; under one you make what goes into it, and under one with two ways the other one
local function useRows(out, id, n, s, M, atAH, depth)
    local skill, have = s.r.learn or 0, C.have(id)
    local each, from, made = M.cost(id, skill)
    local short = n - have
    out[#out + 1] = { name = ("%d x %s"):format(n, C.itemName(id)), info = have >= n and "you have it" or from == "craft" and "make it" or "you have " .. have, tint = have >= n and "green" or "white", sub = true, deep = depth > 0, icon = iconOf(id), title = C.itemName(id), side = FROM[from] or "",
        words = "For " .. s.crafts .. " x " .. s.r.name .. "." .. (from == "craft" and " You make this one yourself, from what stands under it." or ""),
        list = { { "Needed", n .. "" }, { "You have", have .. "" }, { "Each", (from == "guess" and "about " or "") .. coin(each) } },
        act = atAH and short > 0 and from == "auction" and function() win:Hide(); C.find(id, short) end or nil, does = "Find it" }
    if short <= 0 or depth > 3 then return end
    if from == "craft" then for _, m in ipairs(made.mats) do useRows(out, m[1], m[2] * math.ceil(short / made.count), s, M, atAH, depth + 1) end end
    out[#out + 1] = otherRow(id, short, skill, M, true)
end
-- The way to 300: each thing to make, how many and for which skill, and under it the materials it uses.
function C.levelRows(p)
    if #C.recipes(p.line) == 0 or p.line == 186 then
        local out = {}
        if not p.mine then out[1] = { name = "Learn " .. p.name, info = "Trainer", tint = "gold", title = "Learn " .. p.name, words = "Learn it from a trainer.", list = {}, act = toTrainer(p), does = "Take me there" } end
        gathered(p, out)
        if #out == 0 or not GATHER[p.line] then out[#out + 1] = { name = "Fish anywhere", tint = "white", title = p.name, words = "There is nothing to buy or make: every catch can raise your skill, in any water.", list = {} } end
        return out
    end
    local route, M = C.plan(p)
    local out, atAH = {}, atAuction()
    for _, s in ipairs(C.withRanks(route, p.max)) do
        if s.rank then out[#out + 1] = rankRow(p, s)
        else
            out[#out + 1] = makeRow(p, s, M)
            for _, m in ipairs(s.r.mats) do useRows(out, m[1], m[2] * s.crafts, s, M, atAH, 0) end
        end
    end
    return out
end
-- The shopping list for leveling: everything still to buy, each material once with its whole amount; beside it what it is for.
function C.shopRows(p)
    if #C.recipes(p.line) == 0 or p.line == 186 then return {}, "Nothing to buy: you gather with this one." end
    local route, M = C.plan(p)
    local steps = C.within(route, scope, p.max)
    local list, sum, first, by = C.shopping(steps, M)
    local out, atAH, shop = {}, atAuction(), _G.MerchantFrame and _G.MerchantFrame:IsShown() and goods() or {}
    for _, e in ipairs(list) do
        local row = buyRow(e, shop, atAH)
        row.sub = nil
        row.list[#row.list + 1] = { "" }
        for _, s in ipairs(steps) do for _, b in ipairs(by[s].buy) do if b.id == e.id then row.list[#row.list + 1] = { ("For %d x %s"):format(s.crafts, s.r.name), b.n .. "" } end end end
        out[#out + 1] = row
        out[#out + 1] = otherRow(e.id, e.n, 0, M, false)
    end
    local make = {}
    for id in pairs(first) do make[#make + 1] = id end
    table.sort(make)
    for _, id in ipairs(make) do
        local skill = 0
        for _, s in ipairs(steps) do for _, m in ipairs(by[s].make) do if m[1] == id then skill = math.max(skill, s.r.learn or 0) end end end
        local _, _, r = M.cost(id, skill)
        local row = firstMake(id, first[id], "Made from the materials on this list.")
        row.sub = nil
        out[#out + 1] = row
        out[#out + 1] = otherRow(id, first[id] * (r and r.count or 1), skill, M, false)
    end
    return out, #out == 0 and "You have everything for this." or nil, sum
end
-- The list for making money: what you can make at a profit, how many you want of it, and what to buy for that. One you have not chosen shows what a single
-- one takes; buying for it puts one on the list.
local remember
function C.sellRows(p)
    if #C.recipes(p.line) == 0 or p.line == 186 then return {}, "Nothing to buy: you gather with this one." end
    if not p.mine then return {}, "You have not learned this one yet." end
    if not C.known(p.line) then return {}, "Open your " .. p.name .. " window once, so your recipes are known." end
    local steps, all = C.sellSteps(p)
    local _, M = C.plan(p)
    local _, sum, _, by = C.shopping(steps, M)
    local out, atAH, shop = {}, atAuction(), _G.MerchantFrame and _G.MerchantFrame:IsShown() and goods() or {}
    for _, s in ipairs(all) do
        local r, e, n = s.r, s.e, s.n
        local about = e.guess and "about " or ""
        local function add(by) return function() C.want(p.line, r.spell, by); remember() end end
        local l = { { "On your list", n .. "" }, { "Materials for one", about .. coin(e.cost) }, { "Profit for one", profit(e.best) }, { "Profit for " .. s.crafts, profit(e.best * s.crafts), "gold" },
            { "Auction house, each", e.price and coin(e.price) .. ", " .. e.up .. " up" or "none seen" } }
        if e.where == "auction" then l[#l + 1] = { "Deposit, back when it sells", (e.depositGuess and "about " or "") .. coin(e.deposit * s.crafts) } end
        out[#out + 1] = { name = n > 0 and ("%d x %s"):format(n, r.name) or r.name, info = profit(e.best * s.crafts) .. (n > 0 and "" or " each"), tint = n > 0 and "gold" or "white", head = true, icon = iconOf(r.item), title = r.name,
            side = e.where == "auction" and "Sell it at the auction house" or "Sell it to a vendor", words = (n > 0 and "On your shopping list." or "Not on your list yet. Under it is what one takes.") .. (e.doubt and " Few are for sale, so do not count on this price." or ""), list = l, act = add(1), does = n > 0 and "One more" or "Put on the list", less = n > 0 and add(-1) or nil }
        local from = #out
        under(out, s, n > 0 and by[s] or select(4, C.shopping({ s }, M))[s], shop, atAH, M)
        for i = from + 1, #out do
            local x = out[i]
            x.less = out[from].less
            if n == 0 then
                x.tint = "grey"
                if x.act and not x.way then local go = x.act; x.act = function() add(1)(); go() end end
            end
        end
    end
    return out, #out == 0 and "Nothing you can make brings a profit at the prices you have seen." or nil, sum
end
function C.moneyRows(p)
    if #C.recipes(p.line) == 0 then return gathered(p, {}), GATHER[p.line] and "" or "Sell what you catch: the tooltip of a fish has its auction price." end
    local out, M = {}, C.market(p.line, p.rank)
    if p.line == 333 and UF.DisenchantList then
        out[1] = { name = "Buy gear to disenchant", info = #C.deals(p.mine and p.rank or 0, not p.mine) .. " worth it", tint = "gold", title = "Buy gear to disenchant",
            words = "Gear for sale for less than its dust, essence and shards bring.", list = {}, act = function() win:Hide(); UF.DisenchantList.open(atAuction() and _G.AuctionHouseFrame or nil) end, does = "Show the list" }
    end
    for _, e in ipairs(C.money(p.line, p.rank, learnable or not p.mine)) do
        local r, l = e.r, {}
        for i, m in ipairs(r.mats) do
            local c, from = M.cost(m[1], r.learn)
            if i <= 6 then l[#l + 1] = { m[2] .. " x " .. C.itemName(m[1]), (from == "guess" and "about " or "") .. coin(c * m[2]) } end
        end
        l[#l + 1] = { "Costs you", (e.guess and "about " or "") .. coin(e.cost), "gold" }
        l[#l + 1] = { "Auction house" .. (r.count > 1 and ", " .. r.count .. " of them" or ""), e.price and coin(e.price * r.count) .. ", " .. e.up .. " up" or "none seen" }
        l[#l + 1] = { "Profit at the auction house", e.auction and profit(e.auction) or "-" }
        if e.auction then
            l[#l + 1] = { "Deposit, back when it sells", (e.depositGuess and "about " or "") .. coin(e.deposit) }
            l[#l + 1] = { "Profit if it fails to sell once", profit(e.auction - e.deposit) }
        end
        l[#l + 1] = { "Profit at a vendor", profit(e.vendor) }
        local words = e.best <= 0 and "This one loses money right now." or e.where == "auction" and "Best: sell it at the auction house." or "Best: sell it to a vendor."
        if e.doubt then words = (e.up == 1 and "Only one is" or "Only " .. e.up .. " are") .. " for sale, so do not count on this price." elseif e.guess then words = words .. " A material has no price yet, so this is a guess." end
        if r.slow then words = words .. " You can only make it once every few days or so." end
        local act, does = p.mine and e.known and function() openRecipe(r) end or nil, "Open the recipe"
        if not e.known then
            local fee, how = M.fee(r)
            words = words .. " " .. C.how(r, fee, how)
            if how == "vendor" then
                local go, what = toSeller(r)
                act, does = go, what or does
            end
        end
        out[#out + 1] = { name = r.name, info = (e.where == "auction" and "AH " or "Vendor ") .. profit(e.best), tint = (e.doubt or e.guess) and "grey" or e.known and "white" or "gold", title = r.name,
            side = e.price and "Seen " .. seen(e.days) or "", words = words, list = l, act = act, does = does }
    end
    return out, #out == 0 and (C.known(p.line) and "Nothing you can make sells yet. X also shows what you could learn." or "Open your " .. p.name .. " window once, so your recipes are known.") or nil
end

local function draw()          -- a move of the highlight only draws; the sums are done by show()
    local p, list = data[now], info
    if win.SetTitle then win:SetTitle(p.name .. (p.mine and ("  %d / %d"):format(p.rank, p.max) or "  (not learned)")) end
    for i, t in ipairs(win.tabs) do local c = i == page and TINT.gold or TINT.grey; t:SetTextColor(c[1], c[2], c[3]) end
    pick = math.max(1, math.min(pick, #list))
    top = math.max(1, math.min(top, math.max(1, #list - C.ROWS + 1)))
    if pick < top then top = pick elseif pick > top + C.ROWS - 1 then top = pick - C.ROWS + 1 end
    for i, r in ipairs(rows) do
        local e = list[top + i - 1]
        r:SetShown(e ~= nil)
        r.at = e and top + i - 1
        if e then
            r.name:SetText(e.name); r.info:SetText(e.info or "")
            local c = TINT[e.tint or "white"]
            r.name:SetTextColor(c[1], c[2], c[3])
            r.icon:SetShown(e.icon ~= nil)
            if e.icon then r.icon:SetTexture(e.icon) end
            r.icon:SetPoint("LEFT", e.deep and 54 or e.sub and 30 or 6, 0)
            local x = (e.deep and 54 or e.sub and 30 or 6) + (e.icon and 24 or 4)
            r.name:SetPoint("LEFT", x, 0); r.name:SetWidth((r.wide or LIST_W) - ((e.info or "") == "" and 10 or 142) - x)
            r.name:SetFontObject(e.head and "GameFontNormal" or "GameFontHighlight"); r.name:SetTextColor(c[1], c[2], c[3])
            r.back:SetShown(e.head and true or false)
        end
    end
    win.count:SetText((page == 2 or page == 3) and sum and sum > 0 and "Together about " .. coin(sum) or #list > C.ROWS and ("%d of %d"):format(pick, #list) or "")
    local known = not p.mine or #C.recipes(p.line) == 0 or C.known(p.line)
    win.head:SetText(not known and "Open your " .. p.name .. " window once: your recipes are not known yet" or page == 1 and "Cheapest way at the prices you have seen" or page == 2 and "To buy for " .. C.SCOPE_NAMES[scope] or page == 3 and "What you make to sell, and what to buy for it" or "Profit for one craft")
    win.none:SetText(#list == 0 and none or "")
    local e = list[pick]
    win.title:SetText(e and e.title or ""); win.side:SetText(e and e.side or ""); win.words:SetText(e and e.words or "")
    for i, l in ipairs(lines) do
        local x = e and e.list[i]
        l.name:SetText(x and x[1] or ""); l.info:SetText(x and x[2] or "")
        local c = TINT[x and x[3] or "white"]
        l.name:SetTextColor(c[1], c[2], c[3])
    end
    if entry and e and rows[pick - top + 1] then UF.Nav.SetFocus(rows[pick - top + 1]) else UF.Nav.ClearFocus() end      -- without its buttons: the highlight is in the bags
    legend:Set({ PAD1 = e and e.act and e.does or nil, PAD2 = "Back", PAD3 = page == 2 and #C.recipes(p.line) > 0 and "How far" or page == 3 and e and e.less and "One less" or page == 4 and p.mine and #C.recipes(p.line) > 0 and (learnable and "Only mine" or "What I could learn") or nil,
        PADLSHOULDER = (C.standing(win) or C.besideTabs(win)) and "" or nil, PADRSHOULDER = C.standing(win) and "Page" or C.besideTabs(win) and "Side tab" or nil, PADLTRIGGER = "", PADRTRIGGER = "Tab", PADDUP = "Line, profession" })
end
local function show()
    local p = data[now]
    none, sum = nil, nil
    if page == 1 then info = C.levelRows(p) elseif page == 2 then info, none, sum = C.shopRows(p) elseif page == 3 then info, none, sum = C.sellRows(p) else info, none = C.moneyRows(p) end
    draw()
end
function C.refresh()
    if not (win and win:IsShown()) then return end
    local line = data[now].line
    data = C.lines()
    for i, p in ipairs(data) do if p.line == line then now = i end end
    show()
end
function remember()
    local p = data[now]
    if page ~= 2 and page ~= 3 or not p.mine or #C.recipes(p.line) == 0 then return end
    if page == 2 then C.setList(p.line, scope); refused = nil
    elseif next(C.wanted(p.line)) then C.setList(p.line, "money"); refused = nil end
end
function C.turn(dir)
    if C.standing(win) and (page + dir < 1 or page + dir > #PAGES) then C.stepAuction(dir); return end      -- past its pages: the next tab of the auction house
    page = (page - 1 + dir) % #PAGES + 1; pick, top = 1, 1; UF.Look.sound("tab"); remember(); show()
end
function C.other(dir) now = (now - 1 + dir) % #data + 1; pick, top = 1, 1; UF.Look.sound("tab"); remember(); show() end
function C.move(dir) if #info > 0 then pick = math.max(1, math.min(#info, pick + dir)); draw() end end
function C.act()
    local e = info[pick]
    if e and e.act then UF.Look.sound("place"); e.act(); C.refresh() end
end
function C.more()
    if page == 2 then
        for i, s in ipairs(C.SCOPES) do if s == scope then scope = C.SCOPES[i % #C.SCOPES + 1]; break end end
        remember()
    elseif page == 3 then
        local e = info[pick]
        if e and e.less then UF.Look.sound("place"); e.less(); C.refresh() end
        return
    elseif page == 4 then learnable = not learnable
    else return end
    pick, top = 1, 1
    show()
end
function C.hide() if win then win:Hide() end end

-- The window at another size: that of the profession window when it stands on it, so its tabs on the side stay in sight (1.4.124)
local wide = W
local sidePanel
local function layout(w, h, scale)
    wide = w
    local listW = math.floor(LIST_W - (W - w) * 0.4)
    local textW = w - listW - 60
    local infoW = math.min(160, math.floor(textW * 0.46))
    win:SetSize(w, h); win:SetScale(scale)
    for i, t in ipairs(win.tabs) do t:SetPoint("TOPLEFT", win, "TOPLEFT", 16 + (i - 1) * math.floor((w - 20) / #PAGES), -34) end
    win.head:SetWidth(listW - 140); win.none:SetWidth(listW - 20)
    win.count:SetPoint("TOPRIGHT", win, "TOPLEFT", 12 + listW - 4, -60)
    for _, r in ipairs(rows) do r:SetSize(listW, ROW_H); r.wide = listW; r.info:SetWidth(130) end
    sidePanel:SetPoint("TOPLEFT", win, "TOPLEFT", listW + 18, -58)
    win.title:SetWidth(textW - 104); win.side:SetWidth(98); win.words:SetWidth(textW)
    for _, l in ipairs(lines) do l.name:SetWidth(textW - infoW - 4); l.info:SetWidth(infoW) end
end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverCrafting", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverCrafting", UIParent, "BackdropTemplate")
    if not (ok and f) then UF.Look.dialog(win) end
    if ButtonFrameTemplate_HidePortrait then UF.try("Profession guide: portrait", ButtonFrameTemplate_HidePortrait, win) end
    win:SetSize(W, H)
    win:SetClampedToScreen(true)
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverCrafting") end
    win.tabs = {}
    for i, name in ipairs(PAGES) do
        local t = text(win, "GameFontNormalLarge", "LEFT", 140)
        t:SetPoint("TOPLEFT", win, "TOPLEFT", 16 + (i - 1) * 160, -34)
        t:SetText(name)
        win.tabs[i] = t
    end
    win.head = text(win, "GameFontHighlightSmall", "LEFT", LIST_W - 140); win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -60)
    win.count = text(win, "GameFontNormalSmall", "RIGHT"); win.count:SetPoint("TOPRIGHT", win, "TOPLEFT", 12 + LIST_W - 4, -60)
    win.none = text(win, "GameFontHighlight", "LEFT", LIST_W - 20); win.none:SetWordWrap(true); win.none:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -86)
    rows = {}
    for i = 1, C.ROWS do
        local r = CreateFrame("Button", nil, win)
        r:SetSize(LIST_W, ROW_H)
        r:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -78 - (i - 1) * ROW_H)
        UF.Look.art(r, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.06)
        UF.Rows.focusBox(r)
        r.back = UF.Look.art(r, "BACKGROUND", "auctionhouse-rowstripe-1", 1, 1, 1, 0.08); r.back:Hide()      -- behind a thing to make
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(18, 18)
        r.name = text(r, "GameFontHighlight", "LEFT", LIST_W - 180); r.name:SetPoint("LEFT", 10, 0)
        r.info = text(r, "GameFontNormalSmall", "RIGHT", 160); r.info:SetPoint("RIGHT", -8, 0)
        r:SetScript("OnClick", function() if r.at then pick = r.at; draw(); C.act() end end)
        rows[i] = r
    end
    local side = CreateFrame("Frame", nil, win)
    sidePanel = side
    side:SetPoint("TOPLEFT", win, "TOPLEFT", LIST_W + 18, -58)
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 34)
    UF.Look.well(side)
    win.title = text(side, "GameFontNormalLarge", "LEFT", TEXT_W - 124); win.title:SetPoint("TOPLEFT", 12, -10)
    win.side = text(side, "GameFontHighlightSmall", "RIGHT", 118); win.side:SetPoint("TOPRIGHT", -12, -13)
    win.words = text(side, "GameFontGreenSmall", "LEFT", TEXT_W)
    win.words:SetWordWrap(true); win.words:SetJustifyV("TOP"); win.words:SetHeight(58); win.words:SetPoint("TOPLEFT", 12, -34)
    lines = {}
    for i = 1, C.LINES do
        local y = -100 - (i - 1) * 24
        local l = { name = text(side, "GameFontHighlight", "LEFT", TEXT_W - 164), info = text(side, "GameFontHighlightSmall", "RIGHT", 160) }
        l.name:SetPoint("TOPLEFT", 12, y); l.info:SetPoint("TOPRIGHT", -12, y - 1)
        lines[i] = l
    end
    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 4)
    local navMap = {
        PADDUP = function() C.move(-1) end, PADDDOWN = function() C.move(1) end, PADDLEFT = function() C.aside("LEFT") end, PADDRIGHT = function() C.aside("RIGHT") end,
        PADLSHOULDER = function() C.turn(-1) end, PADRSHOULDER = function() C.turn(1) end, PAD1 = C.act, PAD3 = C.more, PAD2 = function() win:Hide() end,
    }
    -- left and right go through your professions; twice quickly at the auction house: to the bags on that side, with the profession as it was before
    function C.aside(dir)
        local step, was = dir == "RIGHT" and 1 or -1, now
        local second, from = UF.GameNav.twice(dir, now)
        if second and atAuction() and UF.GameNav.goBeside(win, dir, nil, function()
            if entry then UF.Nav.Pop(entry); entry = nil end
            UF.Nav.ClearFocus()
        end, function()
            if win:IsShown() and not entry then entry = UF.Nav.Push(navMap); draw() end
        end) then
            if type(from) == "number" and from ~= was and data[from] then now = from; pick, top = 1, 1; remember(); show(); UF.Nav.ClearFocus() end
            return
        end
        C.other(step)
    end
    win:SetScript("OnShow", function()
        UF.Look.sound("open")
        back = UF.Nav.focus
        C.tabTriggers(win, navMap)
        entry = UF.Nav.Push(navMap)
        legend:SetMaxWidth(wide - 24, true)
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        C.unstand(win); C.leaveSide(win)
        if entry then UF.Nav.Pop(entry); entry = nil end
        UF.Nav.ClearFocus()
        if back and back.IsVisible and back:IsVisible() then UF.Nav.SetFocus(back) end
        back = nil
    end)
    local soon
    for _, e in ipairs({ "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "MERCHANT_CLOSED", "AUCTION_HOUSE_CLOSED" }) do UF.try("Profession guide: " .. e, win.RegisterEvent, win, e) end
    win:SetScript("OnEvent", function()
        if soon or not win:IsShown() then return end
        soon = true
        C_Timer.After(0.5, function() soon = nil; UF.try("Profession guide", C.refresh) end)
    end)
end

-- which: 1 level up, 2 shopping list (the one for selling when you last looked at that), 3 that one, 4 make money; line: a profession, else the one last looked at or your first; over: the game's window whose place it takes
function C.open(which, line, over)
    if UF.Nav.InCombat() then UF.say("Can't open this in combat."); return end
    if not win then build() end
    local want = line or data and data[now] and data[now].line
    local g = UF.guid()
    local list = g and UF.DB().shopList and UF.DB().shopList[g]
    if (which == 2 or which == 3) and list then
        if not line then want = list.line; if list.scope ~= "money" then scope = list.scope end end
        if which == 2 and list.scope == "money" and want == list.line and next(C.wanted(want)) then which = 3 end
    end
    data, now = C.lines(), 1
    for i, p in ipairs(data) do if p.line == want then now = i end end
    page, pick, top = which or 1, 1, 1
    remember()
    if win:IsShown() then win:Hide() end      -- from one window to the other: its buttons are taken anew
    C.leaveSide(win)
    local prof = over and over == rawget(_G, "ProfessionsFrame") and over
    if prof then
        local a, b, w = tonumber(prof:GetEffectiveScale()), tonumber(UIParent:GetEffectiveScale()), tonumber(prof:GetWidth())
        layout(math.max(640, math.min(W, w or W)), math.max(H - 10, tonumber(prof:GetHeight()) or H), a and b and b > 0 and a / b or 1)
        C.standSide(win, prof, C.tab(prof))
    else
        layout(W, H, 1)
        C.stand(win, over, over and C.tab(over))
    end
    win:Show()
    show()
    if (page == 2 or page == 3) and atAuction() then for i, e in ipairs(info) do if (page == 2 or e.sub) and e.act and not e.way then pick = i; draw(); break end end end      -- there to buy: on the first thing to buy
end
function C._parts() return win, rows, lines, legend end      -- for the offline test

----------------------------------------------------------------------
-- A tab of the game's own kind on its windows: on the side of the profession window under the professions, and at the bottom of the auction house.
-- GameNav.lua steps to them with the others (C.tab). They are never put into the game's own lists of tabs.
----------------------------------------------------------------------
local made = {}
C._made = made
local function sideTab(f)
    local ok, b = pcall(CreateFrame, "Frame", nil, f, "LargeSideTabButtonTemplate")
    if not ok then return nil end
    if b.SetFillToInterior then b:SetFillToInterior(true) end
    b.Icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
    if b.SetChecked then b:SetChecked(false) end
    b:EnableMouse(true)
    b:SetScript("OnMouseUp", function(self, button, inside)
        if SidePanelTabButtonMixin and SidePanelTabButtonMixin.OnMouseUp then SidePanelTabButtonMixin.OnMouseUp(self, button, inside) end
        if button ~= "LeftButton" or inside == false then return end
        local T = C_TradeSkillUI
        local i = T and T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
        C.open(1, type(i) == "table" and i.professionID or nil, f)
    end)
    b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText("Level up and make money"); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- under the last profession that shows: how many there are changes
    local function place()
        local last = f.ProfessionsOverviewTab
        for _, x in ipairs(f.rightProfessionTabs or {}) do if x:IsShown() then last = x end end
        b:ClearAllPoints()
        if last then b:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, -2) else b:SetPoint("TOPLEFT", f, "TOPRIGHT", 0, -60) end
    end
    if f.RefreshRightTabs then hooksecurefunc(f, "RefreshRightTabs", function() UF.try("Profession guide: the tab", place) end) end
    place()
    return b
end
-- Our window stands on the bottom edge of the auction house, so the tabs under it stay in sight. Our tab looks chosen while it is open; a tab of the
-- game's closes it. `standing` is { window, auction house, our tab }.
local standing, watched
function C.stand(w, f, b)
    w:ClearAllPoints()
    if not (f and f == rawget(_G, "AuctionHouseFrame")) then w:SetPoint("CENTER", f or UIParent, "CENTER"); return end
    if standing and standing[1] ~= w then standing[1]:Hide() end
    w:SetPoint("BOTTOM", f, "BOTTOM")
    standing = { w, f, b }
    if not watched and hooksecurefunc and f.SetDisplayMode then
        watched = true
        hooksecurefunc(f, "SetDisplayMode", function() if standing then standing[1]:Hide() end end)
    end
    if PanelTemplates_DeselectTab and PanelTemplates_SelectTab then
        UF.try("Auction house tabs", function()
            for _, x in ipairs(f.Tabs or {}) do PanelTemplates_DeselectTab(x) end
            if b then PanelTemplates_SelectTab(b) end
        end)
    end
end
function C.unstand(w)
    if not (standing and standing[1] == w) then return end
    local f, b = standing[2], standing[3]
    standing = nil
    UF.try("Auction house tabs", function()
        if b and PanelTemplates_DeselectTab then PanelTemplates_DeselectTab(b) end
        if PanelTemplates_UpdateTabs and f.Tabs then PanelTemplates_UpdateTabs(f) end
    end)
end

-- The same on the profession window: ours lies exactly on it, our tab on its side looks chosen, and the bumpers go on through the tabs there.
-- `beside` is { window, profession window, our tab, the tab that was chosen }.
local beside
local watchedSide = {}
local function sideTabs(f, all)
    local list = {}
    if f.ProfessionsOverviewTab then list[1] = f.ProfessionsOverviewTab end
    for _, b in ipairs(f.rightProfessionTabs or {}) do if all or b:IsShown() then list[#list + 1] = b end end
    return list
end
local function lookSide()
    if not beside then return end
    for _, b in ipairs(sideTabs(beside[2])) do if b.SelectedTexture then b.SelectedTexture:Hide() end end
    if beside[3] and beside[3].SelectedTexture then beside[3].SelectedTexture:Show() end
end
function C.standSide(w, f, b)
    w:ClearAllPoints()
    w:SetPoint("TOPLEFT", f, "TOPLEFT")
    beside = { w, f, b }
    for _, x in ipairs(sideTabs(f)) do if x.SelectedTexture and x.SelectedTexture:IsShown() then beside[4] = x end end
    if not watchedSide[f] and f.HookScript then
        watchedSide[f] = true
        UF.try("Profession guide: its window", function()
            f:HookScript("OnHide", function() if beside then beside[1]:Hide() end end)
            for _, x in ipairs(sideTabs(f, true)) do x:HookScript("OnMouseUp", function() if beside then beside[4] = x; beside[1]:Hide() end end) end
            if f.RightTabSelected then hooksecurefunc(f, "RightTabSelected", function(_, x) if beside then beside[4] = x; lookSide() end end) end
        end)
    end
    lookSide()
end
function C.leaveSide(w)
    if not (beside and beside[1] == w) then return end
    local b, was = beside[3], beside[4]
    beside = nil
    if b and b.SelectedTexture then b.SelectedTexture:Hide() end
    if was and was.SelectedTexture then was.SelectedTexture:Show() end
end
function C.besideTabs(w) return beside and beside[1] == w or false end
function C.stepSide(dir)
    if not beside then return end
    local list, w, was = sideTabs(beside[2]), beside[1], beside[4]
    if #list == 0 then return end
    local to = dir < 0 and list[#list] or list[1]          -- ours is the last one
    w:Hide()
    if to == was then return end                            -- still open under ours
    local up = to:GetScript("OnMouseUp")
    if up then UF.try("Profession window: the next tab", up, to, "LeftButton", true) end
end

function C.standing(w) return standing and standing[1] == w or false end
-- The tabs under the auction house from left to right, the game's and ours, and which one is open; the triggers go through them, from our windows too (1.4.120).
function C.auctionTabs()
    local f = rawget(_G, "AuctionHouseFrame")
    if not (f and f:IsShown()) then return {}, 1 end
    local list, at = {}, 1
    local seen_ = {}      -- the game's template puts our tabs into f.Tabs as well (parentArray, SharedUIPanelTemplates.xml): each counts once (1.4.121)
    local function add(b, on)
        if not (b and b.IsShown and b:IsShown()) then return end
        if not seen_[b] then list[#list + 1] = b; seen_[b] = #list end
        if on then at = seen_[b] end
    end
    for i, b in ipairs(f.Tabs or {}) do add(b, not standing and i == f.selectedTab) end
    for _, b in ipairs({ C.tab(f) or false, UF.DisenchantList and UF.DisenchantList.tab(f) or false }) do add(b, standing and standing[3] == b) end
    return list, at
end
function C.stepAuction(dir)
    local list, at = C.auctionTabs()
    if #list < 2 then return end
    local f, to = _G.AuctionHouseFrame, list[(at - 1 + dir) % #list + 1]
    UF.try("Auction house: the next tab", function()
        if standing and to ~= C.tab(f) and to ~= UF.DisenchantList.tab(f) then standing[1]:Hide() end      -- to one of the game's
        to:Click()
    end)
end
-- the triggers in the buttons of one of our windows: only while it stands on the auction house
function C.tabTriggers(w, map, bumpers)
    local on = C.standing(w)
    local left, right = on and function() C.stepAuction(-1) end or nil, on and function() C.stepAuction(1) end or nil
    map.PADLTRIGGER, map.PADRTRIGGER = left, right
    if not on and not bumpers then map.PADLTRIGGER, map.PADRTRIGGER = function() C.turn(-1) end, function() C.turn(1) end end      -- on its own: its two pages are the tabs
    if bumpers then map.PADLSHOULDER, map.PADRSHOULDER = left, right
    elseif C.besideTabs(w) then map.PADLSHOULDER, map.PADRSHOULDER = function() C.stepSide(-1) end, function() C.stepSide(1) end
    else map.PADLSHOULDER, map.PADRSHOULDER = function() C.turn(-1) end, function() C.turn(1) end end
end

function C.bottomTab(f, label, last, click)
    local ok, b = pcall(CreateFrame, "Button", nil, f, "PanelTabButtonTemplate")
    if not ok then ok, b = pcall(CreateFrame, "Button", nil, f, "CharacterFrameTabButtonTemplate") end
    if not ok then return nil end
    b:SetText(label)
    if PanelTemplates_DeselectTab then PanelTemplates_DeselectTab(b) end
    local function size() if PanelTemplates_TabResize then PanelTemplates_TabResize(b, 20, nil, 70) end end
    size()
    b:SetScript("OnShow", size)
    b:SetScript("OnClick", function() UF.Look.sound("tab"); click() end)
    if last then
        local _, _, _, x = last:GetPoint(1)         -- as far from the one before as the game's own
        b:SetPoint("LEFT", last, "RIGHT", type(x) == "number" and x or 0, 0)
    else b:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 20, 2) end
    return b
end
local function shoppingTab(f) return C.bottomTab(f, "Shopping list", f.AuctionsTab, function() C.open(2, nil, f) end) end
function C.tab(f)              -- ours on this window, for the bumpers and triggers
    for name, b in pairs(made) do if rawget(_G, name) == f then return b end end
    return nil
end
function C.buttons()
    for name, make in pairs({ ProfessionsFrame = sideTab, AuctionHouseFrame = shoppingTab }) do
        local f = rawget(_G, name)
        if f and not made[name] and C.enabled() then
            local ok, b = UF.try("Profession guide: " .. name, make, f)
            made[name] = ok and b or nil
        end
        if made[name] then made[name]:SetShown(C.enabled()) end
    end
    if made.AuctionHouseFrame and UF.DisenchantList then UF.try("Disenchant list: the tab", UF.DisenchantList.button, _G.AuctionHouseFrame, made.AuctionHouseFrame) end
end

local f = CreateFrame("Frame")
C._event = f
for _, e in ipairs({ "TRADE_SKILL_SHOW", "AUCTION_HOUSE_SHOW", "MERCHANT_SHOW", "MAIL_CLOSED", "COMMODITY_SEARCH_RESULTS_UPDATED", "COMMODITY_PURCHASE_SUCCEEDED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "AUCTION_HOUSE_CLOSED" }) do
    UF.try("Profession guide: " .. e, f.RegisterEvent, f, e)
end
UF.try("Profession guide: what you make", function() f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player") end)
local hooked
f:SetScript("OnEvent", function(_, event, id, _, spell)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if spell and not (issecretvalue and issecretvalue(spell)) then C.crafted(spell) end
        return
    end
    if event == "TRADE_SKILL_SHOW" then C_Timer.After(0, function() UF.try("Profession guide: buttons", C.buttons) end)
    elseif event == "AUCTION_HOUSE_SHOW" then
        C_Timer.After(0, function() UF.try("Profession guide: buttons", C.buttons); UF.try("Profession guide: the deposit", C.learnDeposit) end)
        if not hooked and hooksecurefunc and C_AuctionHouse and C_AuctionHouse.StartCommoditiesPurchase then
            hooked = true
            hooksecurefunc(C_AuctionHouse, "StartCommoditiesPurchase", function(item, n) pressed = { item, n } end)
        end
    elseif event == "MERCHANT_SHOW" then C_Timer.After(0.3, function() if _G.MerchantFrame and _G.MerchantFrame:IsShown() then UF.try("Shopping list: vendor", C.atVendor) end end)
    elseif event == "MAIL_CLOSED" then wipe(mail()); C.refresh()
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then if going and going.id == id then C.fill() end
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then if pressed then local p = pressed; pressed = nil; UF.try("Shopping list: bought", C.bought, p[1], p[2]) end
    elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then if going and going.commodity == false then UF.try("Shopping list: bought", C.bought, going.id, 1) end
    elseif event == "AUCTION_HOUSE_CLOSED" then going, pressed = nil, nil end
end)

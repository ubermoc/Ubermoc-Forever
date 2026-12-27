----------------------------------------------------------------------
-- Ubermoc Forever: the quests of a dungeon and what comes before each (UF.DungeonQuests, 1.4.112). A window opened with the left trigger on a dungeon in
-- the list (Grind.lua) or from the map button: the dungeon's quests on the left, on the right the whole chain of the highlighted one with what you have
-- done, what you have and what is next. A leads the quest arrow through that chain, pickup by pickup, until you have the dungeon's quest.
-- What comes before a quest: pg (all of them) and ps (one of them) of the quest data.
----------------------------------------------------------------------
local _, UF = ...
local M = {}
UF.DungeonQuests = M

local NEVER = 1000
local function plays(q, me) return UF.QuestGuide.hasBit(q.ra, UF.QuestGuide.raceBit(me.race)) and not (q.cl and q.cl > 0 and not UF.QuestGuide.hasBit(q.cl, (me.class or 1) - 1)) end
local function onIt(id) return C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id) and true or false end
local function me_() local p = UF.QuestGuide.player(); p.side = p.faction; return p end

----------------------------------------------------------------------
-- The chain
----------------------------------------------------------------------
-- how much is left to do up to and with a quest; of several that would do, the way with the least is the one shown
local function cost(id, me, memo)
    local G = UF.QuestGuide
    if memo[id] then return memo[id] end
    local q = G.data().Q[id]
    if not q or G.isDone(id) then memo[id] = 0; return 0 end
    if onIt(id) then memo[id] = 0.5; return 0.5 end
    if not plays(q, me) then memo[id] = NEVER; return NEVER end
    memo[id] = NEVER                    -- while it is being looked at: a circle in the data is no way
    local n, best = 1, nil
    for _, p in ipairs(q.pg or {}) do n = n + cost(p, me, memo) end
    for _, p in ipairs(q.ps or {}) do local c = cost(p, me, memo); if not best or c < best then best = c end end
    memo[id] = math.min(NEVER, n + (best or 0))
    return memo[id]
end

local places = {}
local function placesOf(id, me)
    local q = UF.QuestGuide.data().Q[id]
    if not (q.s and (q.s[1] or q.s[2])) then return {} end
    places[id] = places[id] or UF.QuestGuide.pickupPoints({ id }, me)
    return places[id]
end

-- { { id, q, state } } from the first quest to this one. state: done, ready (to turn in), have, open (can be picked up now), level (too high for you
-- yet), item (starts from an item you find), taken (you did another one instead), locked (something before it is not done)
function M.chain(id, me)
    local G = UF.QuestGuide
    local Q, memo, out, seen = G.data().Q, {}, {}, {}
    local function visit(i, over)              -- over: a later one is done, so this one is behind you
        local q = Q[i]
        if not q or seen[i] then return end
        seen[i] = true
        local done = over or G.isDone(i)
        for _, p in ipairs(q.pg or {}) do visit(p, done) end
        local pick, best
        for _, p in ipairs(q.ps or {}) do
            local c = cost(p, me, memo)
            if Q[p] and (not best or c < best) then pick, best = p, c end
        end
        if pick then visit(pick, done) end
        local s = { id = i, q = q }
        out[#out + 1] = s
        if done then s.state = "done"; return end
        if onIt(i) then
            local r = C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(i) or C_QuestLog.IsComplete and C_QuestLog.IsComplete(i)
            s.state = r and "ready" or "have"
            return
        end
        for _, x in ipairs(q.ex or {}) do if G.isDone(x) or onIt(x) then s.state = "taken"; return end end
        for _, p in ipairs(q.pg or {}) do if Q[p] and not G.isDone(p) then s.state = "locked"; return end end
        if pick and not G.isDone(pick) then s.state = "locked"; return end
        if (q.r or 1) > me.level then s.state = "level"; return end
        s.state = #placesOf(i, me) > 0 and "open" or "item"
    end
    visit(id)
    return out
end
-- the steps to do now, and how far you are: the number of the first one that is not done
local ACTIVE = { ready = true, have = true, open = true }
function M.now(chain)
    local todo, at = {}, nil
    for i, s in ipairs(chain) do
        if s.state ~= "done" and s.state ~= "locked" and not at then at = i end
        if ACTIVE[s.state] then todo[#todo + 1] = s end
    end
    return todo, at or #chain
end
-- what stands in the way when there is nothing to do
function M.why(chain)
    for _, s in ipairs(chain) do
        if s.state == "level" then return ("%s can be taken from level %d."):format(s.q.n, s.q.r) end
        if s.state == "item" then
            local id = s.q.s and s.q.s[3] and s.q.s[3][1]
            local it = id and UF.QuestGuide.data().I[id]
            return ("%s starts from an item you find%s, so there is nobody to lead you to."):format(s.q.n, it and it.n and " (" .. it.n .. ")" or "")
        end
        if s.state == "taken" then return ("%s can't be taken any more: you took another quest in its place."):format(s.q.n) end
    end
end

-- the quests of a dungeon for your side and class, done ones last: { { id, name, level, chain } }
function M.list(d, me)
    local G = UF.QuestGuide
    local out, byName = {}, {}
    for _, q in ipairs(UF.DUNGEON_QUESTS[d[7]] or {}) do
        if G.data().Q[q[1]] and G.hasBit(q[5], G.raceBit(me.race)) and G.hasBit(q[6], (me.class or 1) - 1) then
            local had, mine = byName[q[2]], G.isDone(q[1]) or onIt(q[1])
            if not had then
                had = { id = q[1], name = q[2], level = q[3], mine = mine }
                byName[q[2]], out[#out + 1] = had, had
            elseif mine and not had.mine then had.id, had.level, had.mine = q[1], q[3], true end      -- one quest in several versions: yours
        end
    end
    for i, e in ipairs(out) do
        e.chain = M.chain(e.id, me)
        e.order = i + (e.chain[#e.chain].state == "done" and 1000 or 0)
    end
    table.sort(out, function(a, b) return a.order < b.order end)
    return out
end
-- for the short list in Grind.lua: " (3 of 5)" behind a quest that others come before
function M.step(id)
    local chain = M.chain(id, me_())
    return #chain > 1 and ("  |cff9d9d9dstep %d of %d|r"):format((select(2, M.now(chain))), #chain) or nil
end
-- a few words for the list
function M.short(e)
    local last = e.chain[#e.chain]
    local _, at = M.now(e.chain)
    if last.state == "done" then return "Done" end
    if last.state == "ready" then return "Turn it in" end
    if last.state == "have" then return "You have it" end
    if #e.chain > 1 then return ("Step %d of %d"):format(at, #e.chain) end
    return last.state == "open" and "Pick it up" or last.state == "level" and "From level " .. last.q.r or last.state == "item" and "From an item" or "Not for you"
end

----------------------------------------------------------------------
-- The arrow (Grind.lua V.guide asks this while one quest is chosen)
----------------------------------------------------------------------
-- where to: the next steps of that chain. Second: true when the way is over, with the words for it.
function M.guide(here, log, id)
    local G, me = UF.QuestGuide, me_()
    local q = G.data().Q[id]
    if not q then return nil, true end
    if G.isDone(id) or onIt(id) then return nil, true, ("You have %s now. The quest arrow goes on as before."):format(q.n) end
    local chain = M.chain(id, me)
    local todo = M.now(chain)
    if #todo == 0 then return nil, true, (M.why(chain) or "") .. " The quest arrow goes on as before." end
    local out, all = {}, {}
    for _, s in ipairs(todo) do
        local pts = s.state == "open" and placesOf(s.id, me) or log[s.id] or {}
        if #pts > 0 then
            out[s.id] = pts
            for _, p in ipairs(pts) do all[#all + 1] = p end
        end
    end
    if #all == 0 then return nil end          -- you have the next one, and the data does not know where it is done
    local trail = G.trail(here, out)
    if trail[1] then
        local _, y, b = G.nearest(here, { trail[1] })
        if y then return { point = trail[1], yards = y, bearing = b, mode = "dungeon", trail = trail } end
    end
    return G.across(here, all, "dungeon")
end

----------------------------------------------------------------------
-- The window
----------------------------------------------------------------------
local W, H, LIST_W, ROW_H = 800, 556, 390, 24
M.ROWS, M.STEPS = 18, 15
local STEP_H, TEXT_W = 20, W - LIST_W - 60
local MARK = { done = "|A:common-icon-checkmark:14:14|a", ready = "|cff1aff1a?|r", have = "|cffffd100?|r", open = "|cffffd100!|r" }
local COLOR = { done = { 0.5, 0.5, 0.5 }, ready = { 0.1, 1, 0.1 }, have = { 1, 0.82, 0 }, open = { 1, 1, 1 }, locked = { 0.6, 0.6, 0.6 }, level = { 1, 0.35, 0.3 }, item = { 1, 1, 1 }, taken = { 1, 0.35, 0.3 } }
local win, legend, entry, back, rows, steps, now, quests, pick, top

local function text(parent, font, justify, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    if width then fs:SetWidth(width) end
    return fs
end

-- who has it for you and where
local function giver(s, me)
    local d = UF.QuestGuide.data()
    local p = placesOf(s.id, me)[1]
    local n
    for _, i in ipairs(s.q.s[1] or {}) do local c = d.N[i]; if c and not n and (not c.fr or c.fr:find(me.faction, 1, true)) then n = c.n end end
    for _, i in ipairs(s.q.s[2] or {}) do n = n or d.O[i] and d.O[i].n end
    return (n or "?") .. (p and p.map and ", " .. UF.Leveling.nameOf(p.map) or "")
end
function M.words(e, me)
    local todo = M.now(e.chain)
    local s = todo[1]
    if e.chain[#e.chain].state == "done" then return "You have done this quest." end
    if e.chain[#e.chain].state == "have" then return "You have it. It is done in the dungeon." end
    if not s then return M.why(e.chain) or "" end
    if s.state == "open" then return ("Next: pick up %s from %s."):format(s.q.n, giver(s, me)) end
    if s.state == "ready" then return ("Next: turn in %s."):format(s.q.n) end
    return ("Next: finish %s, you have it."):format(s.q.n)
end
-- the part of a long chain that is shown: { first, last }
function M.part(n, at, room)
    if n <= room then return 1, n end
    local first = math.max(1, math.min(at - 3, n - room + 1))
    return first, first + room - 1
end

local function chosen() local d, r = UF.Grind.run(); return d and r.quest or nil, d and not r.quest and d or nil end
local function show()
    local d, me = UF.DUNGEONS[now], me_()
    if win.SetTitle then win:SetTitle(d[6] .. ": quests") end
    local e = quests[pick]
    top = math.max(1, math.min(top or 1, math.max(1, #quests - M.ROWS + 1)))
    if pick and pick < top then top = pick elseif pick and pick > top + M.ROWS - 1 then top = pick - M.ROWS + 1 end
    local way, all = chosen()
    for i, r in ipairs(rows) do
        local x = quests[top + i - 1]
        r:SetShown(x ~= nil)
        r.at = x and top + i - 1
        if x then
            local state = x.chain[#x.chain].state
            local c = COLOR[state == "locked" and "open" or state]
            r.name:SetText((state == "done" and MARK.done .. " " or "") .. x.name)
            r.name:SetTextColor(c[1], c[2], c[3])
            r.info:SetText(M.short(x))
            r.here:SetShown(way == x.id)
        end
    end
    win.count:SetText(#quests == 0 and "" or ("%d of %d"):format(pick, #quests))
    win.none:SetShown(#quests == 0)
    win.title:SetText(e and e.name or "")
    win.level:SetText(e and "Level " .. e.level or "")
    win.words:SetText(e and M.words(e, me) or "")
    local n, first, last = e and #e.chain or 0, 1, 0
    if e then first, last = M.part(n, (select(2, M.now(e.chain))), M.STEPS) end
    win.before:SetText(first > 1 and (first - 1) .. " before these" or "")
    win.after:SetText(last < n and (n - last) .. " after these" or "")
    for i, f in ipairs(steps) do
        local s = e and first + i - 1 <= last and e.chain[first + i - 1]
        f.mark:SetText(s and (MARK[s.state] or (first + i - 1) .. ".") or "")
        f.name:SetText(s and s.q.n or "")
        f.info:SetText(s and (s.state == "level" and "From level " .. s.q.r or s.state == "item" and "From an item" or s.state == "ready" and "Turn in" or s.state == "have" and "You have it"
            or s.state == "open" and "Pick up" or "") or "")
        if s then local c = COLOR[s.state]; f.name:SetTextColor(c[1], c[2], c[3]) end
    end
    if e and rows[pick - top + 1] then UF.Nav.SetFocus(rows[pick - top + 1]) else UF.Nav.ClearFocus() end
    local t = { PAD2 = "Back", PADDUP = "Quest, other dungeon" }
    if e then
        if way == e.id then t.PAD1 = "Stop" elseif e.chain[#e.chain].state ~= "done" and not onIt(e.id) and #M.now(e.chain) > 0 then t.PAD1 = "Take me there" end
        t.PAD3 = all == d and "Stop" or "All its quests"
    end
    legend:Set(t)
end
function M.refresh()
    if not (win and win:IsShown()) then return end
    local id = quests[pick] and quests[pick].id
    quests = M.list(UF.DUNGEONS[now], me_())
    pick = #quests > 0 and 1 or nil
    for i, e in ipairs(quests) do if e.id == id then pick = i end end
    show()
end
function M.go(i)
    now, top = i, 1
    quests = M.list(UF.DUNGEONS[i], me_())
    pick = #quests > 0 and 1 or nil
    show()
end
function M.turn(dir) UF.Look.sound("tab"); M.go((now - 1 + dir) % #UF.DUNGEONS + 1) end
function M.move(dir)
    if not pick then return end
    pick = math.max(1, math.min(#quests, pick + dir))
    show()
end
-- A: the arrow goes through the chain of the highlighted quest, or no longer
function M.lead()
    local e = quests[pick]
    if not e then return end
    if chosen() == e.id then UF.Grind.stop(); UF.say("The quest arrow goes on as before."); show(); return end
    if e.chain[#e.chain].state == "done" or onIt(e.id) then UF.say(M.words(e, me_())); return end
    if #M.now(e.chain) == 0 then UF.say(M.why(e.chain) or "There is nothing to do for this quest now."); return end
    UF.Grind.start(UF.DUNGEONS[now], e.id)
    UF.Look.sound("place")
    show()
end
-- X: all quests of the dungeon that you can get, then the entrance
function M.leadAll()
    local d, _, all = UF.DUNGEONS[now], chosen()
    if #quests == 0 then return end
    if all == d then UF.Grind.stop(); UF.say("The quest arrow goes on as before.") else UF.Grind.start(d); UF.Look.sound("place") end
    show()
end

local function build()
    local ok, f = pcall(CreateFrame, "Frame", "UbermocForeverDungeonQuests", UIParent, "ButtonFrameTemplate")
    win = ok and f or CreateFrame("Frame", "UbermocForeverDungeonQuests", UIParent, "BackdropTemplate")
    if not (ok and f) then UF.Look.dialog(win) end
    if ButtonFrameTemplate_HidePortrait then UF.try("Dungeon quests: portrait", ButtonFrameTemplate_HidePortrait, win) end
    win:SetSize(W, H)
    win:SetPoint("CENTER")
    win:SetFrameStrata("FULLSCREEN_DIALOG")      -- over the list it is opened from
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:Hide()
    if UISpecialFrames then table.insert(UISpecialFrames, "UbermocForeverDungeonQuests") end
    local head = text(win, "GameFontNormal")
    head:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -36)
    head:SetText("The dungeon's quests")
    win.count = text(win, "GameFontHighlightSmall", "RIGHT")
    win.count:SetPoint("TOPRIGHT", win, "TOPLEFT", 12 + LIST_W - 4, -38)
    win.none = text(win, "GameFontHighlight")
    win.none:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -70)
    win.none:SetText("The data has no quests for you here.")

    rows = {}
    for i = 1, M.ROWS do
        local r = CreateFrame("Button", nil, win)
        r:SetSize(LIST_W, ROW_H)
        r:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -58 - (i - 1) * ROW_H)
        UF.Look.art(r, "HIGHLIGHT", "Options_List_Hover", 1, 1, 1, 0.06)
        UF.Rows.focusBox(r)
        r.name = text(r, "GameFontHighlight", "LEFT", LIST_W - 140); r.name:SetPoint("LEFT", 10, 0)
        r.info = text(r, "GameFontNormalSmall", "RIGHT", 90); r.info:SetPoint("RIGHT", -8, 0)
        r.here = r:CreateTexture(nil, "OVERLAY")
        r.here:SetSize(18, 18); r.here:SetPoint("RIGHT", -102, 0)
        UF.try("Dungeon quests: pin", r.here.SetAtlas, r.here, "Waypoint-MapPin-Tracked")
        r:SetScript("OnClick", function() if r.at then pick = r.at; show(); M.lead() end end)
        rows[i] = r
    end

    local side = CreateFrame("Frame", nil, win)
    side:SetPoint("TOPLEFT", win, "TOPLEFT", LIST_W + 18, -34)
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 34)
    UF.Look.well(side)
    win.title = text(side, "GameFontNormalLarge", "LEFT", TEXT_W - 80); win.title:SetPoint("TOPLEFT", 12, -10)
    win.level = text(side, "GameFontHighlightSmall", "RIGHT", 74); win.level:SetPoint("TOPRIGHT", -12, -13)
    win.words = text(side, "GameFontGreenSmall", "LEFT", TEXT_W)
    win.words:SetWordWrap(true); win.words:SetJustifyV("TOP"); win.words:SetHeight(44)
    win.words:SetPoint("TOPLEFT", 12, -32)
    win.before = text(side, "GameFontDisableSmall", "LEFT", TEXT_W); win.before:SetPoint("TOPLEFT", 40, -80)
    steps = {}
    for i = 1, M.STEPS do
        local y = -96 - (i - 1) * STEP_H
        local s = { mark = text(side, "GameFontNormal", "CENTER", 26), name = text(side, "GameFontHighlight", "LEFT", TEXT_W - 122), info = text(side, "GameFontNormalSmall", "RIGHT", 90) }
        s.mark:SetPoint("TOPLEFT", 10, y); s.name:SetPoint("TOPLEFT", 40, y); s.info:SetPoint("TOPRIGHT", -12, y - 1)
        steps[i] = s
    end
    win.after = text(side, "GameFontDisableSmall", "LEFT", TEXT_W); win.after:SetPoint("TOPLEFT", 40, -96 - M.STEPS * STEP_H)

    legend = UF.CreateLegend(win)
    legend:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 4)
    local navMap = {
        PADDUP = function() M.move(-1) end, PADDDOWN = function() M.move(1) end,
        PADDLEFT = function() M.turn(-1) end, PADDRIGHT = function() M.turn(1) end,
        PADLSHOULDER = function() M.turn(-1) end, PADRSHOULDER = function() M.turn(1) end,
        PAD1 = M.lead, PAD3 = M.leadAll,
        PAD2 = function() win:Hide() end,
    }
    win:SetScript("OnShow", function()
        UF.Look.sound("open")
        back = UF.Nav.focus
        entry = UF.Nav.Push(navMap)
        legend:SetMaxWidth(W - 24, true)
    end)
    win:SetScript("OnHide", function()
        UF.Look.sound("close")
        if entry then UF.Nav.Pop(entry); entry = nil end
        UF.Nav.ClearFocus()
        if back and back.IsVisible and back:IsVisible() then UF.Nav.SetFocus(back) end
        back = nil
        UF.Grind.refresh()
    end)
    for _, e in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }) do UF.try("Dungeon quests: " .. e, win.RegisterEvent, win, e) end
    win:SetScript("OnEvent", function() if win:IsShown() then C_Timer.After(0.5, function() UF.try("Dungeon quests", M.refresh) end) end end)
end

-- d: a dungeon of Dungeons.lua; else the best one for your level
function M.open(d)
    if UF.Nav.InCombat() then UF.say("Can't open this in combat."); return end
    if not UF.QuestGuide.data() then UF.say("Dungeon quests: the " .. UF.QuestGuide.noData() .. "."); return end
    local best = not d and UF.Grind.dungeons()[1]
    d = d or best and best.d or UF.DUNGEONS[1]
    local i = 1
    for n, x in ipairs(UF.DUNGEONS) do if x == d then i = n end end
    if not win then build() end
    win:Show()
    M.go(i)
end
function M._parts() return win, rows, steps, quests, pick, now end      -- for the offline test

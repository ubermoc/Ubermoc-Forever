----------------------------------------------------------------------
-- Ubermoc Forever: moving around the game's own windows (bags, character, map, game menu, question windows ...)
--
-- While one of the game's windows is open (and it is not combat), the controller buttons are taken (through Nav) and
-- used like this:
--   D-pad          move a drawn highlight from button to button (the mouse never moves)
--   A / X          left / right click on the highlighted button, from a real secure button, so protected things
--                  (using an item, picking it up) work the way a mouse click would
--   B              closes the window the highlight is in (its own close button, or for a question window its second
--                  button); the highlight then jumps to another open window, so B three times closes three windows
--   bumpers        the previous / next tab or page of the group of tabs nearest the highlight, wrapping round; the side tabs too
--   triggers       scroll the list the highlight is in (the D-pad moves it along as well); in a window with tabs across the top
--                  and down the side, the side ones while the highlight is not in a list
--
-- How it was designed (docs/RESEARCH-NAVIGATION.md, sections 2, 5 and 7): the highlight and the secure click on the
-- highlighted button are what ConsolePort does; the bumpers for tabs, a modal question window and the closing steps are
-- what Ubermoc UI does. The code here is written fresh; nothing is copied from either.
-- Nothing happens in combat: the game gives every button back to the player's own binds (see Nav.lua).
----------------------------------------------------------------------
local _, UF = ...

local G = {}
UF.GameNav = G

----------------------------------------------------------------------
-- Pure helpers (tested offline)
----------------------------------------------------------------------
-- Nodes are { cx, cy, l, r, t, b } in screen units, y up. Pick the best node from `cur` in direction UP/DOWN/LEFT/RIGHT.
-- The rule is Ubermoc UI's (Extras.lua, move): up and down keep to a column, left and right keep to a row.
--   1. what lies straight that way (it covers the column or row the run started in, `keep`, or shares it with `cur`): the nearest, unless
--      it is more than a couple of rows further than something else roughly that way
--   2. else what lies within 45 degrees, by distance times (1 + the angle off the direction / 45)
--   3. else the same out to 80 degrees, so there is always a way to a button off to the side
-- The old rule was the last one alone: a button 45 units away at a steep angle beat the one 125 units straight below.
local function off(v, lo, hi)
    if v < lo then return lo - v elseif v > hi then return v - hi end
    return 0
end
function G.pick(nodes, cur, dir, keep)
    local vertical = dir == "UP" or dir == "DOWN"
    local curLo, curHi, mine, size
    if vertical then curLo, curHi, mine, size = cur.l or cur.cx, cur.r or cur.cx, cur.cx, (cur.t or cur.cy) - (cur.b or cur.cy)
    else curLo, curHi, mine, size = cur.b or cur.cy, cur.t or cur.cy, cur.cy, (cur.r or cur.cx) - (cur.l or cur.cx) end
    keep = keep or mine
    local near, line, lineRank, lineAlong, cone, coneScore
    for _, n in ipairs(nodes) do
        if n ~= cur then
            local along
            if dir == "UP" then along = n.cy - cur.cy elseif dir == "DOWN" then along = cur.cy - n.cy
            elseif dir == "LEFT" then along = cur.cx - n.cx else along = n.cx - cur.cx end
            local lo, hi, ns
            if vertical then lo, hi, ns = n.l or n.cx, n.r or n.cx, (n.t or n.cy) - (n.b or n.cy) else lo, hi, ns = n.b or n.cy, n.t or n.cy, (n.r or n.cx) - (n.l or n.cx) end
            if along >= math.max(6, math.min(size, ns) * 0.5) then      -- beside it in the same row never counts as above or below
                local kept = off(keep, lo, hi) == 0
                local shares = math.min(hi, curHi) - math.max(lo, curLo) > 0
                if kept or shares then
                    if not near or along < near then near = along end
                    local rank = kept and 0 or 1
                    -- the kept column first when it is not much further than one that only shares it
                    if not line or (rank == lineRank and along < lineAlong) or (rank < lineRank and along <= lineAlong + 2.2 * math.max(28, size))
                        or (rank > lineRank and along + 2.2 * math.max(28, size) < lineAlong) then
                        line, lineRank, lineAlong = n, rank, along
                    end
                elseif off(mine, lo, hi) <= along then
                    if not near or along < near then near = along end
                    local across = (vertical and n.cx or n.cy) - mine
                    local score = math.sqrt(along * along + across * across) * (1 + math.deg(math.atan(math.abs(across) / along)) / 45)
                    if not coneScore or score < coneScore then cone, coneScore = n, score end
                end
            end
        end
    end
    if line and lineAlong <= near + 2.2 * math.max(28, size) then return line end
    if cone then return cone end
    if line then return line end
    local best, bestScore
    for _, n in ipairs(nodes) do
        if n ~= cur then
            local dx, dy = n.cx - cur.cx, n.cy - cur.cy
            local along, across
            if dir == "UP" then along, across = dy, dx
            elseif dir == "DOWN" then along, across = -dy, dx
            elseif dir == "LEFT" then along, across = -dx, dy
            else along, across = dx, dy end
            if along >= 6 then
                local angle = math.deg(math.atan(math.abs(across) / along))
                if angle < 80 then
                    local score = math.sqrt(dx * dx + dy * dy) * (1 + angle / 45)
                    if not bestScore or score < bestScore then best, bestScore = n, score end
                end
            end
        end
    end
    return best
end

function G.nearest(nodes, x, y)
    local best, bestD
    for _, n in ipairs(nodes) do
        local d = (n.cx - x) ^ 2 + (n.cy - y) ^ 2
        if not bestD or d < bestD then best, bestD = n, d end
    end
    return best
end

function G.inside(f, ancestor)
    local depth = 0
    while f and depth < 30 do
        if f == ancestor then return true end
        f, depth = f.GetParent and f:GetParent(), depth + 1
    end
    return false
end

-- Next tab, wrapping round: step is +1 or -1.
function G.stepTab(count, current, step)
    if count < 1 then return nil end
    return ((current - 1 + step) % count) + 1
end

----------------------------------------------------------------------
-- Finding the windows
----------------------------------------------------------------------
local POPUPS = { "StaticPopup1", "StaticPopup2", "StaticPopup3", "StaticPopup4" }
-- The game's other question windows (1.4.111): a battleground or a dungeon group is ready, a role check, an invite of the group finder, a ready check.
-- { window, its yes, its no }. Asked only while the yes button is there: after you accepted a dungeon the same window shows who is ready.
local READY = {
    { "PVPReadyDialog", "PVPReadyDialogEnterBattleButton", "PVPReadyDialogLeaveQueueButton" },
    { "PVPFramePopup", "PVPFramePopupAcceptButton", "PVPFramePopupDeclineButton" },
    { "LFGDungeonReadyPopup", "LFGDungeonReadyDialogEnterDungeonButton", "LFGDungeonReadyDialogLeaveQueueButton" },
    { "PVPRoleCheckPopup", "PVPRoleCheckPopupAcceptButton", "PVPRoleCheckPopupDeclineButton" },
    { "LFDRoleCheckPopup", "LFDRoleCheckPopupAcceptButton", "LFDRoleCheckPopupDeclineButton" },
    { "LFGInvitePopup", "LFGInvitePopupAcceptButton", "LFGInvitePopupDeclineButton" },
    { "LFGListInviteDialog", "AcceptButton", "DeclineButton" },
    { "ReadyCheckFrame", "ReadyCheckFrameYesButton", "ReadyCheckFrameNoButton" },
}
G.READY_WAIT = 0.6          -- seconds after it came up before A and B are its buttons: they were yours a moment ago, and leaving a queue cannot be taken back
local FIXED = { "WorldMapFrame", "SettingsPanel", "ContainerFrameCombinedBags" }
local SIDES = { "left", "center", "right", "doublewide", "fullscreen" }

local function shown(f) return type(f) == "table" and f.IsShown and f:IsShown() and true or false end

-- the one that is up: the window, its yes and its no (nil when it has none to press)
local function visible(b) return type(b) == "table" and b.IsVisible and b:IsVisible() and b or nil end
function G.ready()
    for _, r in ipairs(READY) do
        local w = _G[r[1]]
        if shown(w) then
            local yes = visible(_G[r[2]]) or visible(rawget(w, r[2])) or visible(rawget(w, "AcknowledgeButton"))
            if yes then
                local now = GetTime and GetTime() or 0
                if G.readyWin ~= w then G.readyWin, G.readyAt = w, now end
                if now - G.readyAt >= G.READY_WAIT then return w, yes, visible(_G[r[3]]) or visible(rawget(w, r[3])) end
                return nil
            end
        end
    end
    G.readyWin = nil
end

local function isOurs(f)
    if f.ubfNavOk then return false end   -- our own menu (ItemMenu) is moved through like a game window
    local n = f.GetName and f:GetName()
    return n and n:find("^UbermocForever") and true or false
end

local function addWindow(list, seen, f)
    if shown(f) and not seen[f] and not isOurs(f) then
        seen[f] = true
        list[#list + 1] = f
    end
end

-- Returns the open windows, and the question window when one is up (it is modal: only its buttons count).
local BAR_BUTTONS = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
                      "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }

-- While a spell is waiting for a slot, only the action bars count: every bar the game or another addon shows, found by
-- looking for the buttons that stand for an action slot (so a bar whose buttons are bound to the back buttons through Steam
-- Input, or any custom bar, is included). The list is made once when placing starts.
local function findBarParents()
    local list, seen = {}, {}
    local function add(b)
        local par = b and b.GetParent and b:GetParent()
        if par and not seen[par] and shown(par) then seen[par] = true; list[#list + 1] = par end
    end
    for _, base in ipairs(BAR_BUTTONS) do
        for i = 1, 12 do add(_G[base .. i]) end
    end
    if EnumerateFrames then
        local f = EnumerateFrames()
        while f do
            if (f.CalculateAction or type(f.action) == "number") and f.IsShown and f:IsShown() and f.IsObjectType
                and (f:IsObjectType("CheckButton") or f:IsObjectType("Button")) and not isOurs(f) then
                add(f)
            end
            f = EnumerateFrames(f)
        end
    end
    return list
end

local function barFrames()
    if G.placing then
        G.placing.bars = G.placing.bars or findBarParents()
        local out = {}
        for _, p in ipairs(G.placing.bars) do if shown(p) then out[#out + 1] = p end end
        return out
    end
    return {}
end

-- Drop-down menus that are open: the game's newer menu (Blizzard_Menu: Menu.GetManager) and the older lists
-- (DropDownList1..3). While one is open it is modal: only its entries count.
-- The buffer is reused (cleared at entry): callers read the result at once, so no caller keeps it across a second call.
local menuList = {}
local function openMenus()
    for i = #menuList, 1, -1 do menuList[i] = nil end
    local list = menuList
    if Menu and Menu.GetManager then
        local ok, m = pcall(Menu.GetManager)
        if ok and m then
            local ok2, any = pcall(m.IsAnyMenuOpen, m)
            if ok2 and any then
                local ok3, menu = pcall(m.GetOpenMenu, m)
                if ok3 and shown(menu) then list[#list + 1] = menu end
            end
        end
    end
    for i = 1, 3 do
        local d = _G["DropDownList" .. i]
        if shown(d) then list[#list + 1] = d end
    end
    -- the submenu the highlight opened (the manager only hands out the first menu): it counts as part of the open menus
    if G.submenu then
        if #list > 0 and shown(G.submenu) then list[#list + 1] = G.submenu else G.submenu = nil end
    end
    return list
end
G.openMenus = openMenus

-- A menu entry that opens a submenu (Target Marker Icon in a unit menu) does it on mouse DOWN or on hover, never on a click, so the
-- press runs the entry's own mouse-down (Menu.lua: frame:SetScript("OnMouseDown", menu.onElementMouseDown) -> CheckForSubmenu). The
-- submenu is a frame anchored to that entry: found by that anchor, since the menu manager only lists the first menu.
function G.opensSubmenu(f)
    if not (f and f.GetElementDescription) then return false end
    local okD, d = pcall(f.GetElementDescription, f)
    if not (okD and d and d.CanOpenSubmenu) then return false end
    local okC, can = pcall(securecallfunction or function(fn, ...) return fn(...) end, d.CanOpenSubmenu, d)
    return okC and can and true or false
end
function G.findSubmenu(owner)
    if not (EnumerateFrames and owner) then return nil end
    local f = EnumerateFrames()
    while f do
        if f ~= owner and shown(f) and f.GetNumPoints and f:GetNumPoints() > 0 then
            local ok, _, rel = pcall(f.GetPoint, f, 1)
            if ok and rel == owner then return f end
        end
        f = EnumerateFrames(f)
    end
end

local function closeMenus()
    local did = false
    if Menu and Menu.GetManager then
        local ok, m = pcall(Menu.GetManager)
        if ok and m then
            local ok2, any = pcall(m.IsAnyMenuOpen, m)
            if ok2 and any then pcall(m.CloseMenus, m); did = true end
        end
    end
    if shown(_G.DropDownList1) and CloseDropDownMenus then pcall(CloseDropDownMenus); did = true end
    return did
end

local bagBarHeld = false
function G.holdBagBar(on)
    on = on and true or false
    if on == bagBarHeld then return end
    bagBarHeld = on
    if UF.Fade and UF.Fade.hold then pcall(UF.Fade.hold, "bags", on) end
end

-- The game's pop-outs with items to choose from: the one of a gear slot, and the one of the profession windows (Blizzard_ProfessionsRecipeFlyoutInstance.lua:
-- one frame without a name, a child of the recipe's page while it is open).
local craftFly
function G.flyout()
    local eq = _G.EquipmentFlyoutFrame
    if shown(eq) then return eq end
    if not (_G.IsProfessionsItemFlyoutOpen and _G.IsProfessionsItemFlyoutOpen()) then return nil end
    if not craftFly then
        local w = _G.ProfessionsFrame
        for _, page in ipairs({ w and w.CraftingPage or false, w and w.OrdersPage and w.OrdersPage.OrderView and w.OrdersPage.OrderView.OrderDetails or false }) do
            local form = page and (page.SchematicForm or page.SchematicFormContainer)
            for _, c in ipairs(form and form.GetChildren and { form:GetChildren() } or {}) do
                if type(c) == "table" and c.UndoItem and c.HideUnownedCheckbox and c.ScrollBox then craftFly = c end
            end
        end
    end
    return craftFly and craftFly:IsVisible() and craftFly or nil
end

-- The two buffers are reused (cleared at entry): every caller reads the result at once, so none keeps it across a second call.
local winList, winSeen = {}, {}
function G.windows()
    for _, n in ipairs(POPUPS) do
        local p = _G[n]
        if shown(p) then return { p }, p end
    end
    local ready = G.ready()
    if ready then return { ready }, ready end
    local drop = openMenus()
    if #drop > 0 then return drop, nil end
    local menu = _G.UbermocForeverItemMenu
    if shown(menu) then return { menu }, nil end   -- the item menu is on top of everything
    -- the game's equipment flyout (the items that fit a gear slot, opened from the character window) takes the highlight like a menu
    -- (and the choice of items or reagents in a profession window)
    local fly = G.flyout()
    if fly then return { fly }, nil end
    local list, seen = winList, winSeen
    for i = #list, 1, -1 do list[i] = nil end
    for k in pairs(seen) do seen[k] = nil end
    if GetUIPanel then
        for _, side in ipairs(SIDES) do
            local ok, f = pcall(GetUIPanel, side)
            if ok then addWindow(list, seen, f) end
        end
    end
    for _, n in ipairs(FIXED) do addWindow(list, seen, _G[n]) end
    -- the bag bar (the bag slots beside the micro menu, BagsBar) can be moved to as well, so Y on a bag slot can swap
    -- the bag in it (ItemMenu.lua); its fading is lifted while bags are open — one pass finds the frames and the state
    local bagsOpen = shown(_G.ContainerFrameCombinedBags)
    for i = 1, 13 do
        local f = _G["ContainerFrame" .. i]
        if shown(f) then
            bagsOpen = true
            addWindow(list, seen, f)
        end
    end
    if bagsOpen then addWindow(list, seen, _G.BagsBar) end
    G.holdBagBar(bagsOpen)
    addWindow(list, seen, _G.GameMenuFrame)
    for _, n in ipairs(UISpecialFrames or {}) do addWindow(list, seen, _G[n]) end
    -- every window the game registered as a panel, and the windows that hang off another one (the open letter in the mail,
    -- the guild pop-ups ...: UIChildWindows, Blizzard_UIParentPanelManager); children go last so they count as on top
    if type(UIPanelWindows) == "table" then
        for n in pairs(UIPanelWindows) do addWindow(list, seen, _G[n]) end
    end
    if type(UIChildWindows) == "table" then
        for _, n in ipairs(UIChildWindows) do
            local f = _G[n]
            if shown(f) and not seen[f] then seen[f] = true; list[#list + 1] = f end
        end
    end
    return G.onlyBeside(list), nil
end

----------------------------------------------------------------------
-- Finding the buttons inside them
----------------------------------------------------------------------
local MAX_DEPTH, MAX_NODES = 14, 900

local function isButton(f)
    return f.IsObjectType and (f:IsObjectType("Button") or f:IsObjectType("CheckButton"))
end

local function rectOf(f)
    local cx, cy = f:GetCenter()
    local w, h = f:GetWidth(), f:GetHeight()
    if not (cx and cy and w and h) or w <= 0 or h <= 0 then return nil end
    local s = f:GetEffectiveScale() or 1
    cx, cy, w, h = cx * s, cy * s, w * s, h * s
    return { cx = cx, cy = cy, l = cx - w / 2, r = cx + w / 2, t = cy + h / 2, b = cy - h / 2 }
end

local function isScroller(f)
    return f.GetScrollTarget or f.ScrollTarget or (f.IsObjectType and f:IsObjectType("ScrollFrame"))
end

local function visit(f, out, depth, clip)
    if #out >= MAX_NODES or depth > MAX_DEPTH then return end
    if f.IsForbidden and f:IsForbidden() then return end
    if not f.IsShown or not f:IsShown() then return end
    if isOurs(f) then return end
    if isScroller(f) then
        local r = rectOf(f)
        if r then
            if clip then
                clip = { l = math.max(clip.l, r.l), r = math.min(clip.r, r.r), t = math.min(clip.t, r.t), b = math.max(clip.b, r.b) }
            else
                clip = r
            end
        end
    end
    if depth > 0 and isButton(f) and f.IsMouseEnabled and f:IsMouseEnabled() then
        local r = rectOf(f)
        if r and (not clip or (r.cx >= clip.l and r.cx <= clip.r and r.cy >= clip.b and r.cy <= clip.t)) then
            r.frame = f
            out[#out + 1] = r
        end
    end
    if f.GetChildren then
        for _, c in ipairs({ f:GetChildren() }) do visit(c, out, depth + 1, clip) end
    end
end

-- One of our lists stands in the place of a game's window and has the buttons to itself (Buy to disenchant). Left or right there goes over to the bags
-- when they are on that side, and back again from their edge (the author's wish, 1.4.132). While the highlight is in the bags the list stays open, only
-- the bags are looked at, and what lies under the list is left alone. G.beside: win = the list, home = the way back to it, back = gives it the buttons.
local BAGS = { "ContainerFrameCombinedBags" }
for i = 1, 13 do BAGS[#BAGS + 1] = "ContainerFrame" .. i end
function G.bagsBeside(win, dir)
    if not win or not G.enabled() then return nil end
    local open, at = {}, nil
    for _, n in ipairs(BAGS) do
        local f = _G[n]
        local r = shown(f) and rectOf(f)
        at = at or r and rectOf(win)
        if r and at and (dir == "RIGHT" and r.cx > at.cx or dir == "LEFT" and r.cx < at.cx) then open[#open + 1] = f end
    end
    return #open > 0 and open or nil
end
function G.goBeside(win, dir, from, let, back)       -- from: the line the highlight is on; let: gives the buttons up
    local open = not InCombatLockdown() and G.bagsBeside(win, dir)
    local at = open and (from and rectOf(from) or rectOf(win))
    local n = at and G.nearest(G.scan(open), dir == "RIGHT" and rectOf(win).r or rectOf(win).l, at.cy)
    if not n then return false end
    G.beside = { win = win, home = dir == "RIGHT" and "LEFT" or "RIGHT", back = back, first = n.frame }
    let()
    G.kick()
    return true
end
local function besideWindows(list)
    local B = G.beside
    if not B then return list end
    if not shown(B.win) then G.beside = nil; return list end
    local only = {}
    for _, w in ipairs(list) do
        for _, n in ipairs(BAGS) do if w == _G[n] then only[#only + 1] = w end end
    end
    if #only == 0 and not InCombatLockdown() then G.beside = nil; UF.try("GameNav: back to the list", B.back) end     -- the bags were closed
    return only
end

G.onlyBeside = besideWindows

function G.scan(windows)
    local out = {}
    for _, w in ipairs(windows) do visit(w, out, 0, nil) end
    return out
end

----------------------------------------------------------------------
-- The drawn highlight (plain gold edges: the game's own buttons keep their own art underneath)
----------------------------------------------------------------------
local cursor
-- The action bars are the game's protected, edit-mode managed frames. Running one of their scripts from here (the tooltip's
-- OnEnter / OnLeave) leaves values tainted that the bars use later, which showed as blocked-action and "secret value"
-- errors in ActionButton.lua and EditMode. So no tooltip is ever raised on them, and nothing of ours is anchored to them
-- (the highlight is placed by screen position instead).
local BAR_NAMES = { "^ActionButton%d", "^MultiBar", "^MainActionBar", "^MainMenuBar", "^StanceButton", "^PetActionButton",
                    "^OverrideActionBar", "^ExtraActionButton", "^PossessButton", "ActionBar" }
local function onActionBar(f)
    local g, depth = f, 0
    while g and depth < 5 do
        local n = g.GetName and g:GetName()
        if n then
            for _, pat in ipairs(BAR_NAMES) do if n:find(pat) then return true end end
        end
        g, depth = g.GetParent and g:GetParent(), depth + 1
    end
    return false
end
G.onActionBar = onActionBar

local function getCursor()
    if cursor then return cursor end
    cursor = CreateFrame("Frame", "UbermocForeverGameCursor", UIParent)
    cursor:SetFrameStrata("TOOLTIP")
    cursor:EnableMouse(false)
    -- A glow over the button, like the game's own button highlight (its ButtonHilight-Square art, added to what is
    -- underneath) with the warm gold tint it had before 1.3.116 (UF.HIGHLIGHT, Core.lua). No outline, no yellow.
    UF.tintHighlight(cursor)
    -- Round something square (an item) also the white glow the game's bags give a new item: the pale glow alone got lost between the gold
    -- borders some items have (the author's bags, 2026-12-25).
    cursor.ring = cursor:CreateTexture(nil, "OVERLAY", nil, 2)
    cursor.ring:SetAllPoints(cursor)
    cursor.ring:SetAtlas("bags-glow-white")
    cursor.ring:SetBlendMode("ADD")
    cursor.ring:Hide()
    UF.try("GameNav.pointer", G.buildPointer, cursor)      -- without it the highlight still works
    cursor:Hide()
    return cursor
end

-- The pointer of the game's own controller mode, at the left of what is highlighted: its picture, place, size, the way it comes in and how it moves
-- (SmartNavigation.xml: SmartNavigationPointerTemplate, 32 wide with 10 of it over the button). On by default, a line on the Game page.
function G.pointerOn() return UF.DB().navPointer ~= false end
function G.togglePointer() UF.DB().navPointer = not G.pointerOn(); if cursor and cursor.pointer then cursor.pointer:SetShown(G.pointerOn()) end end
function G.buildPointer(c)
    local p = CreateFrame("Frame", nil, c)
    p:SetSize(10, 10)
    p:SetPoint("LEFT", c, "LEFT", -20, 0)
    p:EnableMouse(false)
    local hand = CreateFrame("Frame", nil, p)
    hand:SetAllPoints(p)
    hand:EnableMouse(false)
    p.art = hand:CreateTexture(nil, "OVERLAY", nil, 3)
    p.art:SetAtlas("gamepad-largecursor-white", true)
    p.art:SetScale(0.8)
    p.art:SetPoint("LEFT")
    local color = _G.GAMEPAD_SMARTNAV_CURSOR_COLOR
    if color and color.GetRGB then p.art:SetVertexColor(color:GetRGB()) else p.art:SetVertexColor(1, 0.82, 0) end
    local move, come = p:CreateAnimationGroup(), p:CreateAnimationGroup()
    local function part(group, kind, order, seconds, smooth)
        local t = group:CreateAnimation(kind)
        t:SetTarget(hand)
        t:SetOrder(order)
        t:SetDuration(seconds)
        t:SetSmoothing(smooth)
        return t
    end
    move:SetLooping("REPEAT")
    for order, x in ipairs({ 4, -4 }) do part(move, "Translation", order, 1, "IN_OUT"):SetOffset(x, 0) end
    local seen, size = part(come, "Alpha", 1, 0.25, "IN"), part(come, "Scale", 1, 0.25, "IN")
    seen:SetFromAlpha(0); seen:SetToAlpha(1)
    size:SetScaleFrom(1.5, 1.5); size:SetScaleTo(1, 1)
    p:SetScript("OnShow", function() move:Play(); come:Play() end)
    p:SetShown(G.pointerOn())
    c.pointer = p
end
-- Pure: an item's square, not a line of a list or a whole window.
function G.isSquare(w, h) return w and h and h > 0 and w / h > 0.8 and w / h < 1.25 and w <= 80 or false end

local function drawAt(frame)
    local c = getCursor()
    if not frame then c:Hide(); return end
    c:ClearAllPoints()
    local r = onActionBar(frame) and rectOf(frame)
    if r then
        -- by position, never anchored to an action bar button (see above)
        local ui = UIParent:GetEffectiveScale() or 1
        c:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", r.l / ui - 2, r.t / ui + 2)
        c:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", r.r / ui + 2, r.b / ui - 2)
    else
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 2)
        c:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 2, -2)
    end
    c.ring:SetShown(G.isSquare(frame:GetWidth(), frame:GetHeight()))
    c:Show()
end

----------------------------------------------------------------------
-- The secure buttons: A and X click the highlighted button, B clicks the close button. Their targets are set when the
-- highlight moves (never in combat, where the buttons are not ours anyway).
----------------------------------------------------------------------
local function secureButton(name)
    local b = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetAttribute("type", "click")
    return b
end

local focus          -- the highlighted node's frame (declared here so the click handlers below can see it)
local clicker, backer, rclicker, markBtn

-- Choosing a target marker in the unit menu: clicking the game's own menu entry ends in SetRaidTarget, which the game refuses when the click
-- came through our code (taint log, 1.3.65 to 1.3.66). The game has a secure action for it (SECURE_ACTIONS.raidtarget, SecureTemplates.lua: type
-- "raidtarget" with the attributes "marker" and "action"), so an entry of the Target Marker Icon submenu is pressed through a secure button of
-- ours with that type instead. Which marker: the entry's text is the game's own name (RAID_TARGET_1..8, RAID_TARGET_NONE).
local function entryText(f)
    local list = { f.fontString, f.Text, f.text }
    local ok, regions = pcall(function() return { f:GetRegions() } end)
    if ok then for _, r in ipairs(regions) do list[#list + 1] = r end end
    for _, r in ipairs(list) do
        if type(r) == "table" and r.GetText then
            local okT, t = pcall(r.GetText, r)
            if okT and type(t) == "string" and t ~= "" then return t end
        end
    end
end
-- An entry of a marker menu: the game's submenu or ours (MarkerMenu.lua). Text -> number through UF.MarkerMenu.markerNumber.
function G.markerOf(f)
    if not (f and UF.MarkerMenu) then return nil end
    if not (G.inside(f, G.submenu) or G.inside(f, UF.MarkerMenu.menu)) then return nil end
    return UF.MarkerMenu.markerNumber(entryText(f))
end

-- Mail: the inbox row (or the open letter) the highlight is on, as an inbox index, or nil.
local function mailIndex(f)
    local g, depth = f, 0
    while g and depth < 6 do
        if g == _G.OpenMailFrame then return _G.InboxFrame and _G.InboxFrame.openMailID or _G.OpenMailFrame.openMailID or nil end
        local n = g.GetName and g:GetName()
        if n and n:match("^MailItem%d+") then
            if g.index then return g.index end
            local row = tonumber(n:match("^MailItem(%d+)"))
            local page = (_G.InboxFrame and _G.InboxFrame.pageNum) or 1
            return row and ((page - 1) * (_G.INBOXITEMS_TO_DISPLAY or 7) + row) or nil
        end
        g, depth = g.GetParent and g:GetParent(), depth + 1
    end
end
G.mailIndex = mailIndex

-- True when that mail has something to take (an item or money) and is not cash on delivery.
local function mailTakeable(index)
    if not (index and GetInboxHeaderInfo) then return false end
    local ok, _, _, _, _, money, cod, _, hasItem = pcall(GetInboxHeaderInfo, index)
    if not ok then return false end
    if cod and cod > 0 then return false, true end
    return (hasItem and true or false) or ((money or 0) > 0)
end
G.mailTakeable = mailTakeable

local function takeMail(index)
    local ok, cod = mailTakeable(index)
    if cod then UF.say("That mail is cash on delivery: open it to pay for it.") return end
    if not ok then return end
    if AutoLootMailItem then
        local good, err = pcall(AutoLootMailItem, index)
        if not good then UF.check("Take mail", false, tostring(err)) end
    end
end

-- The group finder (1.4.104). Once you are listed the game searches for groups by itself (Blizzard_LFGVanilla_Listing.lua, LFG_LIST_ACTIVE_ENTRY_UPDATE).
-- After a listing made with A that search counts as ours and comes from no press, so the game refuses it (C_LFGList.Search: BugGrabber, 2026-12-27), and
-- LFGBrowse_DoSearch has "searching" set by then for good: the list spins and its refresh button stays off. So that one search is held back with the
-- game's own "searching" mark, and the highlight goes to the refresh button: A there searches, a press of yours is allowed.
local finder
function G.holdSearch()
    local br = _G.LFGBrowseFrame
    if G.held or not br or br.searching or not (C_Timer and C_Timer.After) then return end
    if not finder then
        finder = CreateFrame("Frame")
        finder:SetScript("OnEvent", function() if G.held then C_Timer.After(0, G.freeSearch) end end)      -- after the game's own handlers of the same event
        finder:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE")
        finder:RegisterEvent("LFG_LIST_ENTRY_CREATION_FAILED")
        G._finder = finder      -- for the offline test
    end
    local mine = {}
    G.held, br.searching = mine, true
    C_Timer.After(10, function() if G.held == mine then G.freeSearch() end end)      -- no answer came
end
function G.freeSearch()
    local br = _G.LFGBrowseFrame
    if not G.held then return end
    G.held = nil
    if not br then return end
    br.searching = false
    UF.try("Group finder, results", br.UpdateResults, br)
    if br:IsVisible() and br.RefreshButton then G.restore = br.RefreshButton end
end

local function buttons()
    if not clicker then
        clicker = secureButton("UbermocForeverGameClick")
        clicker:HookScript("PostClick", function() UF.try("GameNav.syncApply", G.syncApply) end)      -- a point was put in: X applies from now on
        clicker:HookScript("PostClick", function()
            G.clicks = (G.clicks or 0) + 1      -- for /ubf targetmenu
            if G.placing then pcall(G.placeHere); return end
            -- Some of the game's buttons act on the mouse going down or up and have no OnClick at all (the newer drop-down
            -- buttons open on mouse DOWN: DropdownButtonMixin:OnMouseDown_Intrinsic). A click from here sends neither, so
            -- for those the button's own mouse scripts are run, as a real click would (what ConsolePort does for such
            -- buttons too: ConsolePort_Cursor Cursor.lua GetEmuClick). A drop-down that still did not open is toggled
            -- with its own SetMenuOpen call.
            local f = focus
            if f and G.markerOf(f) and not InCombatLockdown() then closeMenus(); return end   -- a marker was set by the secure button: the menus close
            if not f or InCombatLockdown() or not f.GetScript then return end
            local isDrop = f.SetMenuOpen and f.IsMenuOpen
            if G.opensSubmenu(f) then
                -- A user report on 1.3.68: the warning from opening a submenu came thousands of times within seconds. Whatever repeats the press, a
                -- submenu is never opened twice within half a second, and more than 8 tries in 2 seconds pauses it for 5 seconds (said once in chat).
                local now = GetTime and GetTime() or 0
                if G.subPause and now < G.subPause then return end
                if G.subAt and now - G.subAt < 0.5 then return end
                G.subAt = now
                G.subWin = G.subWin or {}
                G.subWin[#G.subWin + 1] = now
                while #G.subWin > 0 and now - G.subWin[1] > 2 do table.remove(G.subWin, 1) end
                if #G.subWin > 8 then
                    G.subPause = now + 5
                    G.subWin = {}
                    UF.say("Opening menu entries' submenus was paused for 5 seconds: it was being repeated too fast.")
                    return
                end
                G.subTries = (G.subTries or 0) + 1
                local t = entryText(f)
                G.lastSub = t or "(no text)"       -- for /ubf targetmenu: which entry the submenu was opened from
                if UF.MarkerMenu and _G.RAID_TARGET_ICON and t == _G.RAID_TARGET_ICON and UF.MarkerMenu.open(f) then
                    -- the marker entry: ours now (MarkerMenu.lua, built with the game's own menu code), because building the
                    -- game's submenu from this hook is what raised the warnings; the game's menu is closed by the open, and
                    -- the highlight lands on the first entry of ours (the title is not a node)
                    if G.kick then G.kick() end   -- scan on the next frame, not up to 0.15 s later
                    return
                end
                local down = f:GetScript("OnMouseDown")
                if down then
                    -- through securecallfunction: built from our hook the submenu would carry our taint, and choosing an entry in it would be
                    -- refused as an addon calling a protected function (SetRaidTarget for a marker: the report from the game)
                    if securecallfunction then pcall(securecallfunction, down, f, "LeftButton") else pcall(down, f, "LeftButton") end
                    G.submenu = G.findSubmenu(f)
                    if not G.submenu then C_Timer.After(0.1, function() G.submenu = G.findSubmenu(f) end) end
                end
                return
            end
            if f == _G.LFGListingFramePostButton then UF.try("Group finder, list yourself", G.holdSearch) end
            if f:GetScript("OnClick") and not isDrop then return end
            local down, up = f:GetScript("OnMouseDown"), f:GetScript("OnMouseUp")
            local wasOpen = isDrop and select(2, pcall(f.IsMenuOpen, f)) or false
            if down then
                local ok, err = pcall(down, f, "LeftButton")
                if not ok then UF.check("Mouse-down on " .. (f:GetName() or "a button"), false, tostring(err)) end
            end
            if up then pcall(up, f, "LeftButton", true) end
            if isDrop then
                local nowOpen = select(2, pcall(f.IsMenuOpen, f))
                if nowOpen == wasOpen then pcall(f.SetMenuOpen, f, not wasOpen) end
                G.menuFrom = f
            end
        end)
    end
    if not backer then
        backer = secureButton("UbermocForeverGameBack")
        -- when the window has no close button of its own, the game's closing steps run before the click
        backer:SetScript("PreClick", function() if not G.closer and G.fallbackClose then pcall(G.fallbackClose) end end)
    end
    -- X: the right click, a button of its own so it can be left without a target where a right click means nothing or is
    -- refused (the game's question windows assert when their buttons get a right click)
    if not markBtn then
        markBtn = secureButton("UbermocForeverMarkBtn")
        markBtn:SetAttribute("type", "raidtarget")
        markBtn:SetAttribute("unit", "target")
        markBtn:SetAttribute("action", "set")
        markBtn:SetAttribute("marker", 1)
    end
    if not rclicker then
        rclicker = secureButton("UbermocForeverGameRClick")
        -- X on a mail with an item or money takes everything in it (the game's own call, run by this press)
        rclicker:HookScript("PostClick", function()
            if InCombatLockdown() or not focus then return end
            if G.applyAt then G.syncApply(); return end      -- X just applied the talents: nothing else for this press
            if G.craftAt then G.syncApply(); return end      -- X just pressed Create All
            if G.postAt then UF.ItemMenu.wasPosted(focus); G.syncApply(); return end      -- X just posted the item
            if G.enchantAt then
                if G.enchantAt == "pick" then UF.try("X opens the items to enchant", G.enchantPick) end      -- else X pressed Enchant itself
                G.syncApply()
                return
            end
            local idx = mailIndex(focus)
            if idx then pcall(takeMail, idx); return end
            -- X on a bag item at the auction house: into the sell slot, the way the game's right click does it
            if UF.ItemMenu and UF.ItemMenu.postToAuction then UF.try("X puts an item up for auction", UF.ItemMenu.postToAuction, focus) end
            if UF.ItemMenu and UF.ItemMenu.bagToPut and UF.ItemMenu.bagToPut(focus) then
                if G.xAction(focus) then UF.try("X puts a bag on", UF.ItemMenu.equipBag, focus) end
                return
            end
            -- X on a bag item at a vendor whose button has no name: sold after the press (ItemMenu.lua, M.vendorSlot)
            if UF.ItemMenu and UF.ItemMenu.vendorSlot then
                local bag, slot = UF.ItemMenu.vendorSlot(focus)
                if bag then
                    if G.xAction(focus) then UF.try("X sells an item", UF.ItemMenu.sellSlot, bag, slot) end
                    return
                end
            end
            G.rightMouse(focus)
        end)
    end
    return clicker, backer, rclicker
end

----------------------------------------------------------------------
-- State
----------------------------------------------------------------------
local entry          -- our place on Nav's stack while active
local wins, popup = {}, nil
G.closer = nil

local function secureCall(fn, ...)
    if securecallfunction then return pcall(securecallfunction, fn, ...) end
    return pcall(fn, ...)
end

-- The close button of a window: its own, in the places the game puts it.
local function closeButtonOf(w)
    local n = w.GetName and w:GetName()
    local c = w.CloseButton or w.ClosePanelButton or (n and (_G[n .. "CloseButton"] or _G[n .. "ClosePanelButton"]))
    if c and c.Click and c.IsShown and c:IsShown() then return c end
end

-- The open window the highlight is in (the innermost one listed), else nil.
function G.windowOfFocus()
    if not focus then return nil end
    for i = #wins, 1, -1 do
        if G.inside(focus, wins[i]) then return wins[i] end
    end
end

-- Conversations: quest and gossip windows start on their first option (or the Accept/Continue/Complete button), B is the
-- window's Decline, and in a trainer X trains the selected skill.
local function visibleButton(name)
    local b = _G[name]
    if b and b.IsVisible and b:IsVisible() then return b end
end

local function dialogCloser(w)
    if w and w == _G.QuestFrame then
        return visibleButton("QuestFrameDeclineButton") or visibleButton("QuestFrameGoodbyeButton")
    end
end

G.dialogCloser = dialogCloser

-- Buying at the auction house (1.4.120). On the page of an item the auction under the highlight is chosen by itself, and A there presses the game's Buyout
-- (Bid for one without a buyout); the game then asks, with the price, and A accepts. The page opens with the highlight on the first auction, or for goods
-- sold by the piece on Buy, and the question of those on Buy Now. Nothing is bought without the game's own question.
local function auctionPage(name)
    local ah = _G.AuctionHouseFrame
    local p = ah and shown(ah) and ah[name]
    return p and p.IsVisible and p:IsVisible() and p or nil
end
local function auctionRow(f)
    local p = f and auctionPage("ItemBuyFrame")
    local row = p and p.ItemList and f.rowData
    if type(row) == "table" and row.auctionID and G.inside(f, p.ItemList) then return p, row end
end
local function usableButton(b) return b and b.IsVisible and b:IsVisible() and b.IsEnabled and b:IsEnabled() and b or nil end
function G.auctionPick(f)
    local p, row = auctionRow(f)
    if not p or not G.shortcutsOn() then return end
    local at = p.ItemList.GetSelectedEntry and p.ItemList:GetSelectedEntry()
    if (at and at.auctionID) ~= row.auctionID then secureCall(p.ItemList.SetSelectedEntry, p.ItemList, row) end
end
-- second: what it is, for the legend
function G.auctionBuy(f)
    local p, row = auctionRow(f)
    if not p or not G.shortcutsOn() then return nil end
    local at = p.ItemList.GetSelectedEntry and p.ItemList:GetSelectedEntry()
    if not at or at.auctionID ~= row.auctionID or p.auctionID ~= row.auctionID then return nil end      -- only what the game has chosen as well
    if (row.buyoutAmount or 0) > 0 then return usableButton(p.BuyoutFrame and p.BuyoutFrame.BuyoutButton), "Buy" end
    return usableButton(p.BidFrame and p.BidFrame.BidButton), "Bid"
end
-- where the highlight goes when one of those pages opens: the page, and its button once it is there
function G.auctionStart()
    local d, goods, item = auctionPage("BuyDialog"), auctionPage("CommoditiesBuyFrame"), auctionPage("ItemBuyFrame")
    if d then
        local b = usableButton(d.BuyNowButton) or usableButton(d.OkayButton)
        return b or "dialog", b
    elseif goods then return goods, usableButton(goods.BuyDisplay and goods.BuyDisplay.BuyButton)
    elseif item then
        local box, best = item.ItemList and item.ItemList.ScrollBox, nil
        for _, r in ipairs(box and box.GetFrames and box:GetFrames() or {}) do
            if r:IsVisible() and auctionRow(r) and (not best or (r:GetTop() or 0) > (best:GetTop() or 0)) then best = r end
        end
        return item, best
    end
end

-- A quest item that is only there to be looked at: what the quest asks for, and the rewards while there is nothing to choose. Clicking one does nothing
-- (QuestInfoItem_OnClick), so A presses the window's Continue, Accept or Complete from there (the author's screen, 1.4.56).
function G.pressFor(f)
    local buy = G.auctionBuy(f)
    if buy then return buy end
    local q = _G.QuestFrame
    if not (f and shown(q) and G.inside(f, q)) then return nil end
    local n = f.GetName and f:GetName()
    if G.picked(f) then return G.dialogAccept() end
    if type(n) ~= "string" then return nil end
    if n:find("^QuestProgressItem%d+$") or (n:find("QuestInfoItem%d+$") and not (_G.QuestInfoFrame and _G.QuestInfoFrame.chooseItems)) then return G.dialogAccept() end
end
-- A reward to choose: the first press on A picks it (the game marks it), and on the picked one A presses Complete Quest. While none is picked the window's
-- Complete is not offered: the game only answers that you have to choose.
local function choosing()
    local i = _G.QuestInfoFrame
    return shown(_G.QuestFrameRewardPanel) and i and i.chooseItems and i or nil
end
function G.picked(f)
    local i = f and choosing()
    return i and f.type == "choice" and f.GetID and (i.itemChoice or 0) > 0 and f:GetID() == i.itemChoice and G.inside(f, _G.QuestFrame) or false
end
function G.mustChoose()
    local i = choosing()
    return i and (i.itemChoice or 0) == 0 and (GetNumQuestChoices and GetNumQuestChoices() or 0) > 1 or false
end
-- Which page the quest window shows: they all share the one window.
function G.questPage()
    if not shown(_G.QuestFrame) then return nil end
    for _, n in ipairs({ "QuestFrameGreetingPanel", "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel" }) do
        if shown(_G[n]) then return n end
    end
end

local function trainButton(f)
    local t = _G.ClassTrainerFrame
    if f and shown(t) and G.inside(f, t) then
        local b = t.TrainButton or _G.ClassTrainerTrainButton
        if b and b.IsVisible and b:IsVisible() then return b end
    end
end
G.trainButton = trainButton

-- The talent window: while there are changes to apply, X presses its Apply Changes, from anywhere in the window, as the game's own controller mode has
-- it (Blizzard_PlayerSpellsFrame.lua: GAMEPAD_FACE_LEFT). The button is only enabled then; the rest of the time X is the right click (takes a point out).
function G.applyOn() return UF.DB().navApply ~= false end
function G.applyButton(f)
    local w = _G.PlayerSpellsFrame
    local b = w and w.TalentsFrame and w.TalentsFrame.ApplyButton
    if not (f and b and G.applyOn()) or G.placing or popup or not shown(w) or not G.inside(f, w) or #openMenus() > 0 then return nil end
    if b:IsVisible() and b:IsEnabled() then return b end
end

-- The enchanting window (ProfessionsFrame; Blizzard_ProfessionsRecipeSchematicForm.lua, enchantSlot), the author's wish (1.4.77): X opens the choice of
-- items for the enchant that is shown, A picks one, and from then on X presses Enchant, as often as you like. From anywhere in the window.
-- "pick": no item yet. "enchant": it can be made. "wait": an item is there but the button is off (something is missing); X does nothing then,
-- because its right click would take the item out again.
function G.enchantOn() return UF.DB().navEnchant ~= false end
local function enchantParts()
    local w = _G.ProfessionsFrame
    local page = w and w.CraftingPage
    local form = page and page.SchematicForm
    return w, page, form, form and form.enchantSlot
end
function G.enchantMode(f)
    local w, page, form, slot = enchantParts()
    if not (f and slot and G.enchantOn()) or G.placing or popup or not shown(w) or not G.inside(f, w) or #openMenus() > 0 then return nil end
    if not (slot.IsVisible and slot:IsVisible()) or not (page.CreateButton and form.GetTransaction) or G.flyout() then return nil end
    local t = form:GetTransaction()
    if not (t and t.GetEnchantAllocation and page.CreateButton:IsVisible()) then return nil end
    if not t:GetEnchantAllocation() then return "pick" end
    return page.CreateButton:IsEnabled() and "enchant" or "wait"
end
-- Opens the choice of items: the slot has no OnClick, it acts on the mouse going down (as A does on it, see the clicker's PostClick).
function G.enchantPick()
    local _, _, _, slot = enchantParts()
    local b = slot and slot.Button
    local down = b and b.GetScript and b:GetScript("OnMouseDown")
    if not down or InCombatLockdown() then return false end
    down(b, "LeftButton")
    if G.kick then G.kick() end
    return true
end
-- The crafting window, the author's wish (1.4.94): X is the game's own Create All for the recipe that is shown, while it can be made. On another
-- recipe of the list X stays the right click (favourite), so that nothing is made that you do not see.
function G.craftOn() return UF.DB().navCraft ~= false end
function G.craftAll(f)
    local w, page, form, slot = enchantParts()
    local b = page and page.CreateAllButton
    if not (f and b and form and G.craftOn()) or G.placing or popup or not shown(w) or not G.inside(f, page) or #openMenus() > 0 or G.flyout() then return nil end
    if slot and slot.IsVisible and slot:IsVisible() then return nil end       -- an enchant: X enchants
    if not (b:IsVisible() and b:IsEnabled()) then return nil end
    if page.RecipeList and G.inside(f, page.RecipeList) then
        local node = f.GetElementData and f:GetElementData()
        local data = type(node) == "table" and node.GetData and node:GetData()
        local row, now = type(data) == "table" and data.recipeInfo, form.GetRecipeInfo and form:GetRecipeInfo()
        if not (row and now and row.recipeID == now.recipeID) then return nil end
    end
    return b
end

-- Y takes a point out of the talent under the highlight, as in the game's controller mode (GAMEPAD_FACE_TOP, "Remove point"): the talent's own right click.
function G.canTakeOut(f)
    local w = _G.PlayerSpellsFrame
    if not (f and w and w.TalentsFrame and G.applyOn()) or G.placing or popup or not (f.CanRefundRank and f.Click) then return false end
    if not shown(w) or not G.inside(f, w.TalentsFrame) or #openMenus() > 0 then return false end
    local ok, can = pcall(f.CanRefundRank, f)
    return ok and can and true or false
end
function G.takeOut(f)
    if InCombatLockdown() or not G.canTakeOut(f) then return false end
    UF.try("Y takes a talent point out", f.Click, f, "RightButton")
    G.syncApply()
    return true
end

-- Y held for half a second takes back everything placed and not applied yet: the window's own Undo button, which the game shows only then (its
-- controller mode has the same on a held Y). The first press has already taken one point out by then; the undo puts that right as well.
G.HOLD = 0.5
function G.undoButton(f)
    local w = _G.PlayerSpellsFrame
    local b = w and w.TalentsFrame and w.TalentsFrame.UndoButton
    if not (f and b and b.Click and G.applyOn()) or G.placing or popup or not shown(w) or not G.inside(f, w) or #openMenus() > 0 then return nil end
    return b:IsVisible() and b or nil
end
function G.talentY(f)
    local took = G.takeOut(f)
    if not (took or G.undoButton(f)) or InCombatLockdown() then return took end
    local press = UF.Nav.Held("PAD4")
    if press and C_Timer then
        C_Timer.After(G.HOLD, function()
            if UF.Nav.Held("PAD4") ~= press or InCombatLockdown() then return end      -- let go, or another press
            local b = G.undoButton(focus)
            if b then UF.try("Y held: undo the talents", b.Click, b); G.syncApply() end
        end)
    end
    return true
end

-- On a gear slot of the character window, A opens the game's equipment flyout: the items that fit that slot. That is what the game's
-- own controller code does (PaperDollFrameMixin:OpenEquipmentFlyoutForFocusedButton clicks the slot's popout button), so the popout button
-- is clicked instead of the slot. A slot with nothing to offer keeps the plain click.
local function flyoutOpener(f)
    if not f or not f.popoutButton or not f.GetParent then return nil end
    if (InRepairMode and InRepairMode()) or (SpellCanTargetItem and SpellCanTargetItem()) then return nil end
    local parent = f:GetParent()
    local fs = parent and parent.flyoutSettings
    if not (fs and fs.getItemsFunc) then return nil end
    local ok, has = pcall(function()
        local t = {}
        fs.getItemsFunc(f:GetID(), t)
        return next(t) ~= nil
    end)
    if ok and has then return f.popoutButton end
end
G.flyoutOpener = flyoutOpener

-- What X should do on the highlighted node, as attributes for the secure right-click button. A bag item
-- cannot be reached by pointing the button at the game's frame: the secure click is refused once the game's
-- slot script calls a protected action (docs/LUA-WOW-GUIDE.md section 3, SecureTemplates.lua:557-564), which
-- is why X did nothing in the bags (the user's report, 1.3.140). ItemMenu answers for those (the secure
-- "item" action or the vendor/auction macro); everything else keeps the plain click, the trainer button and
-- the mail, which are as before.
function G.xAction(f)
    if not f or G.placing or popup then return nil end
    if wins[1] == _G.UbermocForeverItemMenu or #openMenus() > 0 then return nil end
    local tr = trainButton(f)
    if tr then return { type = "click", clickbutton = tr } end
    local apply = G.applyButton(f)
    if apply then return { type = "click", clickbutton = apply } end
    local mode = G.enchantMode(f)
    if mode == "enchant" then return { type = "click", clickbutton = _G.ProfessionsFrame.CraftingPage.CreateButton } end
    local all = G.craftAll(f)
    if all then return { type = "click", clickbutton = all } end
    if mode or (G.flyout() and G.flyout() ~= _G.EquipmentFlyoutFrame) then return nil end       -- "pick" is done in the PostClick hook; in the choice itself A picks
    if mailIndex(f) then return nil end       -- X takes the mail in the PostClick hook, with no target
    local right = UF.ItemMenu and UF.ItemMenu.rightClickAction
    if not right then return { type = "click", clickbutton = f } end
    local act, isBagSlot = right(f)
    if act then return act end
    if isBagSlot then return nil end   -- a bag slot with nothing X can do (no item, or a vendor slot with no name): no click, nothing to show
    return { type = "click", clickbutton = f }
end

-- the game's Create Auction when X on this bag item presses it
function G.postOf(f)
    if not f or G.placing or popup or not (UF.ItemMenu and UF.ItemMenu.postNow) then return nil end
    return UF.ItemMenu.postNow(f)
end

-- Some of the game's buttons have no OnClick and act on the mouse going down or up, which a click from here does not send (A does the same for its left
-- click, in the PostClick hook above): X runs those scripts with the right button. Only where X is a plain right click on that very button;
-- drop-downs and side tabs are left to A and the triggers. Returns true when a script was run.
function G.rightMouse(f)
    if not f or InCombatLockdown() or not f.GetScript then return false end
    if f.SetMenuOpen or (f.SelectedTexture and f.TabGlow) then return false end
    local act = G.xAction(f)
    if not act or act.type ~= "click" or act.clickbutton ~= f or f:GetScript("OnClick") then return false end
    local down, up = f:GetScript("OnMouseDown"), f:GetScript("OnMouseUp")
    if down then UF.try("X, mouse down", down, f, "RightButton") end
    if up then UF.try("X, mouse up", up, f, "RightButton", true) end
    return (down or up) and true or false
end

-- what the legend says for X on the highlighted node: nothing when X has nothing to do there
function G.xLabel(f)
    if not f then return nil end
    if trainButton(f) then return "Train" end
    if G.applyButton(f) then return "Apply" end
    local mode = G.enchantMode(f)
    if mode then return mode == "enchant" and "Enchant" or mode == "pick" and "Choose item" or nil end
    local all = G.craftAll(f)
    if all then local text = all.GetText and all:GetText(); return type(text) == "string" and text ~= "" and text or "Create All" end      -- with the number
    local mi = mailIndex(f)
    if mi and mailTakeable(mi) then return "Take all" end
    if UF.ItemMenu and UF.ItemMenu.auctionSlot and UF.ItemMenu.auctionSlot(f) then return UF.ItemMenu.postLabel(f) end
    local act = G.xAction(f)
    if not act then return nil end
    if UF.ItemMenu and UF.ItemMenu.bagToPut and UF.ItemMenu.bagToPut(f) then return "Equip" end
    if act.type == "item" then return "Use" end       -- the secure use of the item (a recipe, a hearthstone)
    if act.type == "macro" and act.macrotext and act.macrotext:find("^/use ") then return "Use" end   -- the game's use command (1.3.154)
    return "Right-click"
end

-- A restricted button reads an attribute through the suffixed spelling first, then the plain name (C151): with button 2
-- that is macrotext2, then macrotext. Which of the two the game tries first is not in Blizzard's Lua (A1), so X does not
-- depend on it: both spellings are written. R9.
function G.setAttrBoth(f, name, value)
    f:SetAttribute(name, value)
    f:SetAttribute(name .. "2", value)
end

-- /ubf x: what X would do on the highlighted node right now, and why. The legend has no X exactly when this says nothing.
-- `out` defaults to the chat (the offline test passes its own collector).
function G.xReport(f, out)
    f = f or focus
    out = out or UF.say
    if not f then out("X: nothing is highlighted."); return end
    local w, p = G.windows()
    out("X: window " .. tostring(w[1] and w[1]:GetName() or "none") .. ", place mode " .. (G.placing and "yes" or "no") ..
        ", popup " .. (p and "yes" or "no") .. ", menu open " .. (#openMenus() > 0 and "yes" or "no"))
    local act = G.xAction(f)
    if not act then
        out("X on this node: nothing (this is why the legend has no X).")
        return
    end
    local what = act.macrotext or act.item or (act.clickbutton and act.clickbutton:GetName()) or "?"
    out("X on this node: " .. act.type .. " " .. tostring(what))
    if UF.ItemMenu and UF.ItemMenu.xInfo then UF.ItemMenu.xInfo(f, out) end
end

local function setTargets()
    if InCombatLockdown() then return end
    if not G.placing then UF.try("Auction house: the chosen one", G.auctionPick, focus) end
    local c, b, rc = buttons()
    local target = (not G.placing) and (flyoutOpener(focus) or G.pressFor(focus) or focus or G.direct) or nil
    local mark = G.markerOf(target)
    if mark then
        markBtn:SetAttribute("marker", mark == 0 and 1 or mark)
        markBtn:SetAttribute("action", mark == 0 and "clear" or "set")
        c:SetAttribute("clickbutton", markBtn)
    elseif target and target.GetElementDescription and securecallfunction then
        -- An entry of the game's menus: the attribute is written inside securecallfunction, so the frame is stored without our taint
        -- (read by the secure click handler it taints the click, and a marker chosen in the unit menu was refused: taint log, SetRaidTarget).
        -- 1.3.65 tried a frame reference and a restricted snippet instead: the handler then got a handle, not a frame, and every press failed.
        if not pcall(securecallfunction, c.SetAttribute, c, "clickbutton", target) then c:SetAttribute("clickbutton", target) end
    else
        c:SetAttribute("clickbutton", target)
    end
    -- X: the attributes are cleared and rewritten on every move, so a bag slot gets the secure action
    -- (type "item" or a macro) and a plain button gets the plain click, never both
    for _, k in ipairs({ "type", "item", "clickbutton", "macrotext" }) do G.setAttrBoth(rc, k, nil) end
    for k, v in pairs(G.xAction(focus) or {}) do G.setAttrBoth(rc, k, v) end
    G.applyAt, G.pressAt, G.enchantAt, G.craftAt, G.postAt = G.applyButton(focus), G.pressFor(focus), G.enchantMode(focus), G.craftAll(focus), G.postOf(focus)
    local closer
    if G.placing then
        closer = nil   -- B cancels the placing (fallbackClose)
    elseif popup then
        local w, _, no = G.ready()
        closer = w == popup and no or popup.GetButton2 and popup:GetButton2()
        if not (closer and closer:IsShown()) then closer = nil end
    else
        local w = G.windowOfFocus() or wins[#wins]
        closer = dialogCloser(w) or closeButtonOf(w)   -- (was "w or menu": menu is not defined here, it was always nil)
    end
    G.closer = closer
    b:SetAttribute("clickbutton", closer)
    -- Leaving Edit Mode redraws the raid frames like entering it does (see B.EDIT_BUTTON, GamepadBar.lua), and a click on a frame our code stored
    -- carries our taint: there B is the game's own Esc, which closes Edit Mode first (EditModeManagerFrame_EscapePressed) and asks about unsaved changes.
    local em = _G.EditModeManagerFrame
    G.escB = closer ~= nil and em ~= nil and closer == em.CloseButton
    if G.escB ~= G.escBound then G.applyMap() end
end

-- The changes come and go without the highlight moving: X follows.
function G.syncApply()
    if not InCombatLockdown() and (G.applyButton(focus) ~= G.applyAt or G.pressFor(focus) ~= G.pressAt or G.enchantMode(focus) ~= G.enchantAt
        or G.craftAll(focus) ~= G.craftAt or G.postOf(focus) ~= G.postAt) then setTargets() end
end
-- the X and Y of the talent, enchanting and crafting windows and of the auction house, one switch for all (1.4.111)
function G.shortcutsOn() return G.applyOn() or G.enchantOn() or G.craftOn() or UF.ItemMenu.postOn() end
function G.toggleShortcuts()
    local on, d = not G.shortcutsOn(), UF.DB()
    d.navApply, d.navEnchant, d.navCraft, d.navPost = on, on, on, on
    G.syncApply()
end

function G.fallbackClose()
    if G.placing then G.endPlace(true); return end
    if closeMenus() then return end
    local w = G.windowOfFocus() or wins[#wins]
    if w and w ~= _G.EquipmentFlyoutFrame and w == G.flyout() then
        if _G.CloseProfessionsItemFlyout then secureCall(_G.CloseProfessionsItemFlyout) end      -- the highlight goes back by itself (G.flyoutFrom)
        return
    end
    if w and w == _G.EquipmentFlyoutFrame then
        -- B closes the flyout (the game's own function), and the highlight goes back to the gear slot
        if w.button then G.restore = w.button end
        if EquipmentFlyout_Hide then secureCall(EquipmentFlyout_Hide) else secureCall(w.Hide, w) end
        return
    end
    if w then secureCall(HideUIPanel, w) end
end

----------------------------------------------------------------------
-- Placing a spell on an action bar: the spell is on the cursor (ItemMenu picked it up); the highlight moves over the
-- action bars; A drops it on the highlighted slot with C_ActionBar.PutActionInSlot (the call the game itself makes when a
-- slot is picked in quick keybind mode, Blizzard_ActionBar ActionButton.lua); B puts it back.
----------------------------------------------------------------------
-- The spell is not picked up here: the highlight goes over the action bars, and picking the slot places it in one step
-- (so it never sits on the mouse cursor), the way the game's own "change what a slot uses" works.
function G.beginPlace(from, spell)
    G.placing = { from = from, spell = spell }
    focus = nil
    G.scrolled = nil
    if G.applyMap then G.applyMap() end
    if G.setCapture then G.setCapture(true) end
    UF.say("Hold your buttons and press the one to put this " .. (spell and spell.macro and "macro" or "spell") .. " on (a back button that Steam Input turns into a key works too). B cancels.")
end

function G.endPlace(cancel)
    local p = G.placing
    G.placing = nil
    if cancel and ClearCursor then pcall(ClearCursor) end
    focus = nil
    if p and p.from then G.restore = p.from end
    if G.applyMap then G.applyMap() end
    if G.setCapture then G.setCapture(false) end
end

-- The action slot (1 to 180) a bar button stands for. The game's own methods first, then the number it keeps, then the
-- slot worked out from the button's name (ActionButtonN is the page you are on, the other bars have fixed ranges).
local BAR_FIRST = { MultiBarBottomLeftButton = 60, MultiBarBottomRightButton = 48, MultiBarRightButton = 24,
                    MultiBarLeftButton = 36, MultiBar5Button = 144, MultiBar6Button = 156, MultiBar7Button = 168 }
local function slotOf(f)
    local function num(v) return (type(v) == "number" and v > 0) and v or nil end
    if f.CalculateAction then
        local ok, v = pcall(f.CalculateAction, f)
        if ok and num(v) then return v end
    end
    if num(f.action) then return f.action end
    if f.GetAttribute then
        local ok, v = pcall(f.GetAttribute, f, "action")
        if ok and num(v) then return v end
    end
    local n = f.GetName and f:GetName()
    if n then
        local base, i = n:match("^(.-)(%d+)$")
        i = tonumber(i)
        if base and i then
            if BAR_FIRST[base] then return BAR_FIRST[base] + i end
            if base == "ActionButton" then
                local page = (GetActionBarPage and GetActionBarPage()) or 1
                return (page - 1) * 12 + i
            end
        end
    end
end
G.slotOf = slotOf

-- Put the spell being placed into an action slot. Returns true when the slot now holds it.
local function placeSpell(slot, spell)
    local sp = spell or (G.placing and G.placing.spell)
    if sp and sp.macro then              -- a macro (its number is asked for now: the list may have changed)
        local index = sp.macro()
        if index and PickupMacro then UF.try("GameNav.pickupMacro", PickupMacro, index) end
        if not (GetCursorInfo and GetCursorInfo() == "macro") then UF.say("The macro could not be picked up."); return false end
        local ok, err = pcall(C_ActionBar.PutActionInSlot, slot)
        if not ok then UF.check("Place the macro in slot " .. slot, false, tostring(err)) end
        if ClearCursor then UF.try("GameNav.clearCursor", ClearCursor) end
        return (ok and GetActionInfo and GetActionInfo(slot)) and true or false
    end
    if not (sp and C_SpellBook and C_SpellBook.PickupSpellBookItem and C_ActionBar and C_ActionBar.PutActionInSlot) then
        UF.say("This game version cannot place a spell from here.")
        return false
    end
    local ok, err = pcall(C_SpellBook.PickupSpellBookItem, sp.slotIndex, sp.spellBank)
    if not ok then UF.check("Pick up the spell to place it", false, tostring(err)) end
    if not (GetCursorInfo and GetCursorInfo()) then
        UF.say("That spell cannot go on an action bar.")
        return false
    end
    local ok2, err2 = pcall(C_ActionBar.PutActionInSlot, slot)
    if not ok2 then UF.check("Place the spell in slot " .. slot, false, tostring(err2)) end
    if ClearCursor then pcall(ClearCursor) end   -- whatever was in that slot lands on the cursor: let it go
    return (ok2 and GetActionInfo and GetActionInfo(slot)) and true or false
end

-- The first empty slot on a bar that is showing: the side bars first (bars 4 and 5), then the others. Returns the slot and the
-- name of the key bind that triggers it.
local FREE_ORDER = { { "MultiBarRightButton", "MULTIACTIONBAR3BUTTON" }, { "MultiBarLeftButton", "MULTIACTIONBAR4BUTTON" },
                     { "MultiBarBottomRightButton", "MULTIACTIONBAR2BUTTON" }, { "MultiBarBottomLeftButton", "MULTIACTIONBAR1BUTTON" },
                     { "MultiBar5Button", "MULTIACTIONBAR5BUTTON" }, { "MultiBar6Button", "MULTIACTIONBAR6BUTTON" },
                     { "MultiBar7Button", "MULTIACTIONBAR7BUTTON" } }
function G.freeSlot()
    for _, bar in ipairs(FREE_ORDER) do
        for i = 1, 12 do
            local f = _G[bar[1] .. i]
            if f and f.IsShown and f:IsShown() then
                local slot = slotOf(f)
                if slot and GetActionInfo and not GetActionInfo(slot) then return slot, bar[2] .. i, bar[1] .. i end
            end
        end
    end
end

-- A button combination was pressed while placing a spell. A combination that already triggers an action slot gets the spell
-- in that slot. A combination with no bind at all (a back button pair, say) is given one: the spell goes into the first
-- empty slot and the combination is bound to it. A combination that does something else is left alone.
function G.placeKey(key)
    if not G.placing or InCombatLockdown() then return end
    local slot, action = G.slotForKey(key)
    if slot then
        if placeSpell(slot) then UF.say(("Placed on the slot that %s triggers (slot %d)."):format(key, slot))
        else UF.say(("It was not placed in slot %d. /ubf check shows why."):format(slot)) end
        G.endPlace(false)
        return
    end
    if action and action ~= "" then
        -- ask: the game's own question window (A is Replace, B keeps what is there). Placing stops while it is up.
        local sp = G.placing.spell
        G.endPlace(false)
        G.pendingBind = { key = key, spell = sp }
        local name = UF.actionName and UF.actionName(action) or action
        if StaticPopup_Show then
            StaticPopup_Show("UBERMOCFOREVER_REPLACEBIND", key, name)
        else
            G.pendingBind = nil
            UF.say(("%s is already used for %s. Nothing was changed."):format(key, name))
        end
        return
    end
    G.bindToFree(key, G.placing.spell)
end

-- A combination with nothing on it: put the spell in the first empty slot and bind the combination to it. Also used after
-- the player agreed to replace what was there.
function G.bindToFree(key, spell)
    local free, bind, frameName = G.freeSlot()
    if not free then
        UF.say("There is no empty slot on a visible action bar to put it in.")
        if G.placing then G.endPlace(false) end
        return
    end
    if placeSpell(free, spell) then
        if UF.setBind and UF.setBind(key, bind) then
            UF.say(("Placed on %s (slot %d) and %s is now bound to it."):format(frameName, free, key))
        else
            UF.say(("Placed on %s (slot %d), but %s could not be bound to it."):format(frameName, free, key))
        end
    else
        UF.say(("It was not placed in slot %d. /ubf check shows why."):format(free))
    end
    if G.placing then G.endPlace(false) end
end

StaticPopupDialogs["UBERMOCFOREVER_REPLACEBIND"] = {
    text = "%s is already used for %s.\n\nReplace it with what you are placing?",
    button1 = "Replace",
    button2 = "Keep it",
    OnAccept = function()
        local p = G.pendingBind
        G.pendingBind = nil
        if p then G.bindToFree(p.key, p.spell) end
    end,
    OnCancel = function()
        G.pendingBind = nil
        UF.say("Nothing was changed.")
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

-- (a click while placing, kept for the old route: nothing to do now)
local function placeHere() end
G.placeHere = placeHere

----------------------------------------------------------------------
-- Scrolling
----------------------------------------------------------------------
local function scrollerOf(node)
    local f, depth = node, 0
    while f and depth < 14 do
        if f.ScrollToElementDataIndex and f.GetScrollTarget then return f, "box" end
        if f.IsObjectType and f:IsObjectType("ScrollFrame") and f.GetVerticalScrollRange then return f, "frame" end
        f, depth = f.GetParent and f:GetParent(), depth + 1
    end
end

-- Scroll a scroll box by a number of screen pixels (positive = down) using its percentage, which works whatever the
-- row layout. Returns the box's percentage before the move, or nil when it cannot be done.
local function scrollPixels(sc, px)
    if not (sc.GetScrollPercentage and sc.SetScrollPercentage and sc.GetVisibleExtentPercentage) then return nil end
    local okc, cur = pcall(sc.GetScrollPercentage, sc)
    local okv, vis = pcall(sc.GetVisibleExtentPercentage, sc)
    local r = rectOf(sc)
    if not (okc and okv and cur and vis and r and vis > 0 and vis < 1) then return nil end
    local H = r.t - r.b
    local range = H / vis - H
    if range <= 0 then return nil end
    pcall(sc.SetScrollPercentage, sc, math.max(0, math.min(1, cur + px / range)), true)      -- at once: the rows are looked at right after
    return cur
end

-- Can this list go further? up, down, or either way when `dir` is nil. An answer that cannot be had counts as yes.
local function room(sc, kind, dir)
    if kind == "frame" then
        local cur, range = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0
        if dir == nil then return range > 1 end
        return dir == "DOWN" and cur < range - 1 or dir == "UP" and cur > 1
    end
    if not (sc.GetScrollPercentage and sc.GetVisibleExtentPercentage) then return true end
    local okv, vis = pcall(sc.GetVisibleExtentPercentage, sc)
    if okv and vis and vis >= 1 then return false end
    local okc, cur = pcall(sc.GetScrollPercentage, sc)
    if dir == nil or not (okc and cur) then return true end
    return dir == "DOWN" and cur < 0.999 or dir == "UP" and cur > 0.001
end
-- the list the highlight is in, when there is something to scroll
local function scrollable(f)
    local sc, kind = scrollerOf(f)
    if sc and room(sc, kind) then return sc, kind end
end

-- Bring the highlighted button into view, moving the list only as far as needed (never to one of its ends).
local function reveal(node)
    local sc, kind = scrollerOf(node)
    if not sc then return end
    if kind == "box" then
        local rn, rs = rectOf(node), rectOf(sc)
        if rn and rs and sc.GetScrollPercentage then
            local margin, px = 8, nil
            if rn.t > rs.t - margin then px = -(rn.t - (rs.t - margin))
            elseif rn.b < rs.b + margin then px = (rs.b + margin) - rn.b end
            if px == nil then return end
            if scrollPixels(sc, px) ~= nil then return end
        end
        local target = sc:GetScrollTarget()
        local row = node
        while row and row:GetParent() ~= target do row = row:GetParent() end
        local getter = row and row.GetElementDataIndex
        if getter then
            local ok, index = pcall(getter, row)
            if ok and index then pcall(sc.ScrollToElementDataIndex, sc, index) end
        end
    else
        local top, bottom, sTop, sBottom = node:GetTop(), node:GetBottom(), sc:GetTop(), sc:GetBottom()
        if not (top and bottom and sTop and sBottom) then return end
        local cur, range, new = sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0, nil
        if top > sTop - 8 then new = cur - (top - (sTop - 8))
        elseif bottom < sBottom + 8 then new = cur + ((sBottom + 8) - bottom) end
        if new then sc:SetVerticalScroll(math.max(0, math.min(range, new))) end
    end
end

local function scrollBy(step)
    if not focus then return end
    local sc, kind = scrollerOf(focus)
    if not sc then return end
    if kind == "box" then
        -- a page at a time, by percentage, so it can reach both ends of the list (the game's wheel step is small)
        local done = false
        if sc.GetScrollPercentage and sc.SetScrollPercentage then
            local ok, cur = pcall(sc.GetScrollPercentage, sc)
            local okv, vis = pcall(function() return sc.GetVisibleExtentPercentage and sc:GetVisibleExtentPercentage() end)
            if ok and cur then
                local page = (okv and vis and vis > 0 and vis <= 1) and vis * 0.7 or 0.2
                local new = math.max(0, math.min(1, cur + (step > 0 and page or -page)))
                done = pcall(sc.SetScrollPercentage, sc, new)
            end
        end
        if not done then
            local fn = sc:GetScript("OnMouseWheel")
            if fn then pcall(fn, sc, step > 0 and -1 or 1) end    -- the game's wheel: negative scrolls down
        end
    else
        local cur, range = sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0
        local page = math.max(60, (sc:GetHeight() or 100) * 0.7)
        sc:SetVerticalScroll(math.max(0, math.min(range, cur + step * page)))
    end
    G.scrolled = true   -- the next tick re-picks the highlight if it was scrolled out of view
end

----------------------------------------------------------------------
-- Tabs and pages
-- A window can hold several groups of tabs (the character window has its mode tabs and the side tabs; the professions
-- window has its profession tabs down the right; the spellbook has its category tabs). The bumpers move through the group
-- nearest the highlight. The shapes looked for are the ones found in the Blizzard Forever source:
--   TabSystemMixin (`frame.tabs` + `SetTab`, selected = `selectedTabID`)        Blizzard_SharedXML TabSystemTemplates.lua
--   a `Tabs` array of check buttons (CharacterFrame.ModeTabs, PaperDollSidebarTabs)   Camelot CharacterFrame / PaperDollFrame
--   `rightProfessionTabs` (+ `ProfessionsOverviewTab`)                            Blizzard_Professions Camelot ProfessionsFrame.lua
--   the older PanelTemplates (`numTabs`, `selectedTab`, buttons named <frame>Tab<n>)
----------------------------------------------------------------------
-- The big tabs down the side of a window (professions, character, group finder, guild and communities, collections ...)
-- are plain Frames from LargeSideTabButtonTemplate (Blizzard_SharedXML SharedUIPanelTemplates.xml), not Buttons: they have
-- no Click(), they act on OnMouseUp, and they show SelectedTexture when chosen. The template is recognised by those parts.
local function isSideTab(b)
    return type(b) == "table" and b.SelectedTexture and b.TabGlow and b.GetScript and b:GetScript("OnMouseUp") and true or false
end

local function usable(b)
    if type(b) ~= "table" or not (b.IsShown and b:IsShown()) then return false end
    return (b.Click or isSideTab(b)) and true or false
end

local function isSelected(b)
    if b.GetChecked then
        local ok, v = pcall(b.GetChecked, b)
        if ok and v then return true end
    end
    return isSideTab(b) and b.SelectedTexture.IsShown and b.SelectedTexture:IsShown() or false
end

local function checkedIndex(list)
    for i, b in ipairs(list) do
        if isSelected(b) then return i end
    end
end

-- Press a tab the way the mouse does.
local function pressTab(b)
    if b.Click and not isSideTab(b) then pcall(b.Click, b); return end
    local down, up = b:GetScript("OnMouseDown"), b:GetScript("OnMouseUp")
    if down then pcall(down, b, "LeftButton") end
    if up then pcall(up, b, "LeftButton", true) end
end

local function listed(list, b) for _, x in ipairs(list) do if x == b then return true end end return false end
local function collectGroups(f, depth, out, seen)
    if depth > 7 or not (f.IsShown and f:IsShown()) then return end
    local function add(list, cur)
        if #list < 2 then return end
        for _, b in ipairs(list) do if seen[b] then return end end
        for _, b in ipairs(list) do seen[b] = true end
        out[#out + 1] = { buttons = list, cur = cur or checkedIndex(list) or 1 }
    end
    if type(f.tabs) == "table" and f.SetTab then
        local list, cur = {}, nil
        for id, b in ipairs(f.tabs) do
            if usable(b) then
                list[#list + 1] = b
                if id == f.selectedTabID then cur = #list end
            end
        end
        add(list, cur)
    end
    if type(f.Tabs) == "table" then
        local list = {}
        for _, b in ipairs(f.Tabs) do if usable(b) then list[#list + 1] = b end end
        local ours = UF.Crafting and UF.Crafting.tab(f)
        if #list > 0 and usable(ours) and not listed(list, ours) then list[#list + 1] = ours end
        local second = UF.DisenchantList and UF.DisenchantList.tab(f)
        if #list > 0 and usable(second) and not listed(list, second) then list[#list + 1] = second end
        add(list)
    end
    if type(f.rightProfessionTabs) == "table" then
        local list = {}
        if usable(f.ProfessionsOverviewTab) then list[1] = f.ProfessionsOverviewTab end
        for _, b in ipairs(f.rightProfessionTabs) do if usable(b) then list[#list + 1] = b end end
        local ours = UF.Crafting and UF.Crafting.tab(f)
        if usable(ours) then list[#list + 1] = ours end
        add(list)
    end
    if type(f.numTabs) == "number" and f.numTabs > 1 then
        local n = f.GetName and f:GetName()
        local list, cur = {}, nil
        for i = 1, f.numTabs do
            local b = n and _G[n .. "Tab" .. i]
            if usable(b) then
                list[#list + 1] = b
                if i == tonumber(f.selectedTab) then cur = #list end      -- its place among the tabs that show: a hidden one before it used to shift the count
            end
        end
        add(list, cur)
    end
    -- side tabs that sit together under one frame, whatever the window calls them, top to bottom
    if f.GetChildren then
        local kids, side = { f:GetChildren() }, {}
        for _, c in ipairs(kids) do if usable(c) and isSideTab(c) then side[#side + 1] = c end end
        table.sort(side, function(a, b) return (a:GetTop() or 0) > (b:GetTop() or 0) end)
        add(side)
        for _, c in ipairs(kids) do collectGroups(c, depth + 1, out, seen) end
    end
end

function G.groupsFor(w)   -- for the offline test
    local out = {}
    collectGroups(w, 0, out, {})
    return out
end

-- A group is "vertical" when its tabs are stacked more than they are side by side (the profession tabs and the
-- spellbook's category tabs down the right edge of a window).
local function isVertical(g)
    local minX, maxX, minY, maxY
    for _, b in ipairs(g.buttons) do
        local r = rectOf(b)
        if r then
            minX, maxX = math.min(minX or r.cx, r.cx), math.max(maxX or r.cx, r.cx)
            minY, maxY = math.min(minY or r.cy, r.cy), math.max(maxY or r.cy, r.cy)
        end
    end
    return minX ~= nil and (maxY - minY) > (maxX - minX)
end

-- Finding the tabs walks every frame of the window, and one press asks for them several times (the triggers, the legend): the answer is kept for
-- a quarter of a second, or until a tab is pressed or the open windows change.
local tabsFound, tabsAt, tabsSig
local function forgetTabs() tabsFound = nil end
G.forgetTabs = forgetTabs      -- for the offline test
local function allTabs()
    local now = GetTime and GetTime() or 0
    local same = tabsFound and tabsSig and #tabsSig == #wins and now >= tabsAt and now - tabsAt < 0.25
    if same then for i = 1, #wins do if tabsSig[i] ~= wins[i] then same = false end end end
    if same then return tabsFound end
    local all, seen = {}, {}
    for i = #wins, 1, -1 do collectGroups(wins[i], 0, all, seen) end
    tabsFound, tabsAt, tabsSig = all, now, {}
    for i = 1, #wins do tabsSig[i] = wins[i] end
    return all
end
-- One rule for every window (the author's wish, 1.4.123): the triggers go through the tabs that stand side by side, those at the bottom when there are two
-- rows of them, and the bumpers through the ones down the side. The window the highlight is in comes first; own is false when only another one has tabs.
local function nearestOf(groups)
    local fr = focus and rectOf(focus)
    if not fr then return groups[1] end
    local best, bestD
    for _, g in ipairs(groups) do
        local sx, sy, n = 0, 0, 0
        for _, b in ipairs(g.buttons) do
            local r = rectOf(b)
            if r then sx, sy, n = sx + r.cx, sy + r.cy, n + 1 end
        end
        if n > 0 then
            local d = (sx / n - fr.cx) ^ 2 + (sy / n - fr.cy) ^ 2
            if not bestD or d < bestD then best, bestD = g, d end
        end
    end
    return best or groups[1]
end
local function splitTabs()
    local all, w, mine = allTabs(), G.windowOfFocus(), {}
    for _, g in ipairs(all) do if w and G.inside(g.buttons[1], w) then mine[#mine + 1] = g end end
    local own = #mine > 0
    local across, side = {}, {}
    for _, g in ipairs(own and mine or all) do local to = isVertical(g) and side or across; to[#to + 1] = g end
    return across, side, own
end
local function heightOf(g) local r = rectOf(g.buttons[1]); return r and r.cy or math.huge end
local function triggerTabs()
    local across, _, own = splitTabs()
    if not own then return nearestOf(across), false end
    local low
    for _, g in ipairs(across) do if not low or heightOf(g) < heightOf(low) then low = g end end
    return low, low ~= nil
end
-- second: true when they are not the triggers' tabs as well (a window with one row has them on both)
local function bumperTabs()
    local across, side = splitTabs()
    if #side > 0 then return nearestOf(side), true end
    local low, other = triggerTabs(), {}
    for _, g in ipairs(across) do if low and g.buttons[1] ~= low.buttons[1] then other[#other + 1] = g end end
    if #other > 0 then return nearestOf(other), true end
    return low, false
end

local function stepTab(step, bumper)
    forgetTabs()
    local g
    if bumper then g = bumperTabs() else g = triggerTabs() end
    if not g then return false end
    local nxt = G.stepTab(#g.buttons, g.cur, step)
    local b = nxt and g.buttons[nxt]
    if b then pressTab(b) end
    forgetTabs()
    G.scrolled = true
    return true
end

-- Whether the triggers have something to do where the highlight is: the stacked side tabs, or a list under the
-- highlight. When neither has, the triggers are not claimed at all and stay the player's own bind, so a spell put on
-- the right trigger (stealth, say) can still be cast: a key this mod claims never reaches the action bar bind, because
-- the game's own binding stack marks the action binding inactive as soon as another set takes the key
-- (docs/RESEARCH-NAVIGATION.md, InputActionBinding.lua). Before this the triggers were claimed for every window, so
-- a bar bind on a trigger did nothing whenever any window was open -- even one with nothing to scroll, which is what
-- the legend shows (the legend and the claim must agree).
-- Since 1.4.123: the tabs of the window you are in come before scrolling its list (the right stick does that everywhere), a list before the tabs of another window.
-- At the auction house the triggers go through the tabs at the bottom, ours included (the author's wish, 1.4.120); its lists scroll with the right stick.
local function atAuctionTabs()
    local ah = _G.AuctionHouseFrame
    return focus and shown(ah) and not popup and G.inside(focus, ah) and UF.Crafting and #UF.Crafting.auctionTabs() > 1 or false
end
local function triggersUsable()
    return atAuctionTabs() or scrollable(focus) ~= nil or triggerTabs() ~= nil
end
local function trigger(dir)
    if atAuctionTabs() then UF.Crafting.stepAuction(dir); forgetTabs(); G.scrolled = true; return end
    local _, own = triggerTabs()
    if not own and scrollable(focus) then scrollBy(dir) else stepTab(dir) end
end
G.triggersUsable = triggersUsable       -- for the offline test

-- The triggers the mod holds right now, so the map is only rebuilt when they start or stop being wanted.
local claimedTriggers = false
function G.syncTriggers()
    if not entry or InCombatLockdown() then return end
    if triggersUsable() ~= claimedTriggers then G.applyMap() end
end

----------------------------------------------------------------------
-- The highlight
----------------------------------------------------------------------
local nodes = {}

----------------------------------------------------------------------
-- The tooltip beside the highlight: the highlighted button's own OnEnter runs (as if the mouse were on it, so every
-- window shows its own tooltip), then the tooltip is moved next to the button on the side with room: the right when it
-- fits on the screen, otherwise the left (and the other way round when the right has no room).
----------------------------------------------------------------------
local tipFor
local function tooltipHide()
    if tipFor then
        local f = tipFor
        tipFor = nil
        local leave = f.GetScript and f:GetScript("OnLeave")
        if leave then pcall(leave, f) end
    end
    if GameTooltip and GameTooltip:IsShown() then GameTooltip:Hide() end
end
G.tooltipHide = tooltipHide

-- An item in the bags: beside the bags and level with their top, never over the other items. The bag puts the tooltip back at the item each time
-- it refreshes it (five times a second, ContainerFrame.lua:1748), so this comes right after that, and only for the item we highlight; the tooltip of
-- what you wear is put beside it by the game afterwards.
local bagTip
local function bagTooltip(f, tip)
    if f ~= tipFor or tip ~= GameTooltip then return end
    local left, right, top
    for i = 0, 13 do
        local w = i == 0 and _G.ContainerFrameCombinedBags or _G["ContainerFrame" .. i]
        local r = shown(w) and rectOf(w)
        if r then
            left, right = math.min(left or r.l, r.l), math.max(right or r.r, r.r)
            if i == 0 or not top or G.inside(f, w) then top = r.t end
        end
    end
    local s = tip:GetEffectiveScale()
    if not (left and s and s > 0) then return end
    local screen = (UIParent:GetWidth() or 0) * (UIParent:GetEffectiveScale() or 1)
    bagTip = f
    -- the bag gives it the type ANCHOR_LEFT or ANCHOR_RIGHT, and with one of those the game puts it back at its owner whenever its content is set
    if tip.SetAnchorType then tip:SetAnchorType("ANCHOR_NONE", 0, 0) end
    tip:ClearAllPoints()
    if tip.SetClampedToScreen then tip:SetClampedToScreen(true) end
    if left >= screen - right then tip:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", left / s - 8, top / s)
    else tip:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", right / s + 8, top / s) end
end
G.bagTooltip = bagTooltip      -- for the offline test
-- and should anything still move it: back again before it is drawn
function G.keepBagTooltip(tip)
    if not bagTip or bagTip ~= tipFor or tip:GetOwner() ~= bagTip then return end
    local _, to = tip:GetPoint(1)
    if to ~= UIParent then bagTooltip(bagTip, tip) end
end
UF.OnLogin(function()
    if hooksecurefunc and _G.ContainerFrameItemButton_CalculateItemTooltipAnchors then
        hooksecurefunc("ContainerFrameItemButton_CalculateItemTooltipAnchors", function(f, tip) UF.try("GameNav.bagTooltip", bagTooltip, f, tip) end)
        if GameTooltip and GameTooltip.HookScript then GameTooltip:HookScript("OnUpdate", function(tip) if bagTip then UF.try("GameNav.keepBagTooltip", G.keepBagTooltip, tip) end end) end
    end
end)

local function tooltipPlace(f)
    if bagTip == f then return end
    if not (GameTooltip and GameTooltip:IsShown()) then return end
    local ui = UIParent:GetEffectiveScale() or 1
    local sc = (f:GetEffectiveScale() or 1) / ui
    local left, right = f:GetLeft(), f:GetRight()
    local screenW = UIParent:GetWidth() or 0
    local tipScale = (GameTooltip:GetEffectiveScale() or 1) / ui
    local w = (GameTooltip:GetWidth() or 300) * tipScale + 12
    local side = "right"
    if left and right and screenW > 0 then
        local roomLeft, roomRight = left * sc, screenW - right * sc
        if roomRight >= w then side = "right"
        elseif roomLeft >= w then side = "left"
        else side = (roomRight >= roomLeft) and "right" or "left" end
    end
    GameTooltip:ClearAllPoints()
    if GameTooltip.SetClampedToScreen then GameTooltip:SetClampedToScreen(true) end
    if side == "left" then
        GameTooltip:SetPoint("TOPRIGHT", f, "TOPLEFT", -8, 0)
    else
        GameTooltip:SetPoint("TOPLEFT", f, "TOPRIGHT", 8, 0)
    end
end


local function tooltipShow(f)
    tooltipHide()
    if not f or InCombatLockdown() or G.placing or onActionBar(f) then return end
    -- an entry of the game's newer menus (Menu.lua): its OnEnter is the menu's own hover handling, and running it from here taints the menu
    -- (a marker chosen in a unit menu was refused as "AddOn tried to call the protected function SetRaidTarget")
    if f.GetElementDescription then return end
    local enter = f.GetScript and f:GetScript("OnEnter")
    if not enter then return end
    tipFor, bagTip = f, nil
    pcall(enter, f)
    pcall(tooltipPlace, f)
end

local function setFocus(f, noReveal)
    focus = f
    if f then G.lastRect = rectOf(f) end
    drawAt(f)
    setTargets()
    if f and not noReveal then pcall(reveal, f) end
    pcall(tooltipShow, f)
    G.syncTriggers()      -- the new place may have nothing to scroll: give the triggers back
end
G.testFocus = setFocus   -- for the offline test

local function rescan()
    nodes = G.scan(wins)
end

-- The quest window's one action (Accept, Complete, Continue), when it has one to press.
function G.dialogAccept()
    if shown(_G.QuestFrame) and not G.mustChoose() then
        for _, n in ipairs({ "QuestFrameAcceptButton", "QuestFrameCompleteQuestButton", "QuestFrameCompleteButton" }) do
            local b = visibleButton(n)
            if b and (not b.IsEnabled or b:IsEnabled()) then return b end
        end
    end
end

-- The first option of a quest or gossip window (a quest in a list, a gossip line, a reward), not its Accept or Decline.
function G.dialogFirstOption()
    for _, w in ipairs({ _G.QuestFrame, _G.GossipFrame }) do
        if shown(w) then
            local skip = {}
            skip[closeButtonOf(w) or 0] = true
            skip[_G.QuestFrameGoodbyeButton or 0] = true
            skip[_G.QuestFrameDeclineButton or 0] = true
            skip[_G.GossipFrameGreetingGoodbyeButton or 0] = true
            skip[(w.GreetingPanel and w.GreetingPanel.GoodbyeButton) or 0] = true
            -- The choices (quests, gossip lines, rewards) sit in the window's scrolling list; the window's own buttons (its X, tabs,
            -- Goodbye) do not. So a node inside a scroller is preferred, which keeps the highlight off the big X in the corner.
            local function top(onlyScroll)
                local best
                for _, n in ipairs(nodes) do
                    local name = n.frame.GetName and n.frame:GetName() or ""
                    if G.inside(n.frame, w) and not skip[n.frame] and not name:find("Close")
                        and (not onlyScroll or scrollerOf(n.frame))
                        and (not best or n.cy > best.cy + 4 or (math.abs(n.cy - best.cy) <= 4 and n.cx < best.cx)) then
                        best = n
                    end
                end
                return best
            end
            local best = top(true) or top(false)
            if best then return best.frame end
        end
    end
end

-- /ubf dialog: what the highlight logic sees in an open quest or gossip window (to find out why it starts where it does).
function G.dialogReport()
    rescan()
    for _, w in ipairs({ _G.QuestFrame, _G.GossipFrame }) do
        if shown(w) then
            local cb = closeButtonOf(w)
            UF.say("Window " .. tostring(w.GetName and w:GetName()) .. ", close button: " .. tostring(cb and cb.GetName and cb:GetName()))
            local n = 0
            for _, node in ipairs(nodes) do
                if G.inside(node.frame, w) then
                    n = n + 1
                    if n <= 14 then
                        UF.say(string.format("  %s (%s) at %d,%d%s", tostring(node.frame.GetName and node.frame:GetName() or "?"),
                            tostring(node.frame.GetObjectType and node.frame:GetObjectType()), node.cx, node.cy, scrollerOf(node.frame) and " [in a list]" or ""))
                    end
                end
            end
            UF.say("  " .. n .. " buttons found. Accept: " .. tostring((G.dialogAccept() or {}).GetName and G.dialogAccept():GetName())
                .. ", first choice: " .. tostring(G.dialogFirstOption() and (G.dialogFirstOption().GetName and G.dialogFirstOption():GetName() or "unnamed")))
        end
    end
end

function G.dialogStart()
    return G.dialogAccept() or G.dialogFirstOption()
end

local function startNode()
    local menu = _G.UbermocForeverItemMenu
    if wins[1] and wins[1] == menu then
        local e = _G.UbermocForeverItemMenuEntry1
        if e and e:IsShown() then return e end
    end
    if G.placing then
        local b = _G.ActionButton1
        if b and b:IsShown() then return b end
    end
    if popup then
        local w, yes = G.ready()
        local b1 = w == popup and yes or popup.GetButton1 and popup:GetButton1()
        if b1 and b1:IsShown() then return b1 end
    end
    local d = G.dialogStart and G.dialogStart()
    if d then return d end
    -- the top left button of the topmost window
    local best
    for _, n in ipairs(nodes) do
        local name = n.frame.GetName and n.frame:GetName() or ""
        -- a window's own Close button is the last thing to start on: any other button comes first
        if not name:find("Close") and (not best or n.cy > best.cy + 4 or (math.abs(n.cy - best.cy) <= 4 and n.cx < best.cx)) then best = n end
    end
    if not best then
        for _, n in ipairs(nodes) do
            if not best or n.cy > best.cy + 4 or (math.abs(n.cy - best.cy) <= 4 and n.cx < best.cx) then best = n end
        end
    end
    return best and best.frame
end

local function nodeOf(f)
    for _, n in ipairs(nodes) do if n.frame == f then return n end end
end

-- True unless the highlighted button has been scrolled out of the list or text it sits in.
function G.inView(f)
    if not f then return false end
    local sc = scrollerOf(f)
    if not sc then return true end
    local a, b = rectOf(f), rectOf(sc)
    if not (a and b) then return true end
    return a.cy <= b.t and a.cy >= b.b
end

-- A quest with just one thing to do (accept it, turn it in): no highlight is drawn, A presses that button and B declines.
-- The first D-pad press brings the highlight in (on the first reward or option, else on the button itself).
local function startFocus()
    local a = G.dialogAccept and G.dialogAccept()
    if a and not popup and not G.placing and #openMenus() == 0 then
        focus = nil
        G.direct = a
        drawAt(nil)
        setTargets()
        UF.try("GameNav.tooltipHide", tooltipHide)
        G.syncTriggers()
        return
    end
    G.direct = nil
    local dialogUp = shown(_G.QuestFrame) or shown(_G.GossipFrame)
    if dialogUp and not popup and not G.placing and #openMenus() == 0 and not (G.dialogFirstOption and G.dialogFirstOption()) then
        -- a quest window whose list is not built yet: nothing is picked (never its X); it is looked for again a moment later
        focus = nil
        drawAt(nil)
        setTargets()
        G.syncTriggers()
        return
    end
    setFocus(startNode())
end

-- The column (up, down) or row (left, right) a run of presses keeps to: where it started, until the highlight is moved some other way.
function G.columnFor(cur, dir)
    local axis = (dir == "UP" or dir == "DOWN") and "V" or "H"
    if G.ranTo ~= cur.frame or G.ranAxis ~= axis then G.ranAxis, G.ranAt = axis, axis == "V" and cur.cx or cur.cy end
    return G.ranAt
end

-- Up and down keep to the list they are in until its end, a row at a time: at the edge of what is seen the list moves on by about a row and the next
-- one is taken, before anything outside of it (the author's wish, 1.4.99: from the last row in view the highlight went to the buttons below the list).
-- True when that was done. A list with nothing more to pick that way (the text of a quest) is put back, and the move goes on outside of it.
local function inList(list, sc)
    local out = {}
    for _, n in ipairs(list) do if scrollerOf(n.frame) == sc then out[#out + 1] = n end end
    return out
end
local function scrollTo(sc, kind, px)
    if kind == "box" then return scrollPixels(sc, px) ~= nil end
    local s = sc.GetEffectiveScale and sc:GetEffectiveScale() or 1
    local cur, range = sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0
    sc:SetVerticalScroll(math.max(0, math.min(range, cur + px / (s > 0 and s or 1))))
    return true
end
local function moveInList(dir, cur, nxt)
    local sc, kind = scrollerOf(focus)
    if not sc or nxt and scrollerOf(nxt.frame) == sc or not room(sc, kind, dir) then return false end
    local column, was = G.columnFor(cur, dir), nil
    if kind == "box" then was = sc.GetScrollPercentage and sc:GetScrollPercentage() else was = sc:GetVerticalScroll() end
    local step = math.max(16, cur.t - cur.b) * 1.5
    for _ = 1, 6 do
        if not room(sc, kind, dir) or not scrollTo(sc, kind, dir == "DOWN" and step or -step) then break end
        rescan()
        local here = nodeOf(focus) or rectOf(focus) or cur      -- scrolled out of view itself: from where it is now
        local n = G.pick(inList(nodes, sc), here, dir, column)
        if n then setFocus(n.frame); G.ranTo = n.frame; return true end
    end
    if kind == "box" then if was then UF.try("GameNav: the list back", sc.SetScrollPercentage, sc, was, true) end else sc:SetVerticalScroll(was or 0) end
    rescan()
    return false
end

local release
local function backToList()          -- from the bags to our list that stands beside them
    local B = G.beside
    G.beside, G.tap = nil, nil
    release()
    UF.try("GameNav: back to the list", B.back)
end

-- Left or right pressed twice quickly at the auction house: over to the bags when they are on that side, from wherever the highlight is, and the same way
-- back to where it was (the author's wish, 1.4.136). The first press moves as always. A held button is no second press.
G.TWICE = 0.35
function G.twice(dir, from)          -- true for the second press, and what was highlighted before the first
    local t, now = G.tap, GetTime and GetTime() or 0
    G.tap = nil
    if UF.Nav.repeating then return false end
    if t and t.dir == dir and now - t.at <= G.TWICE then return true, t.from end
    G.tap = { dir = dir, at = now, from = from }
    return false
end
local function acrossAuction(dir, from)
    local house = _G.AuctionHouseFrame
    local r, cur = shown(house) and rectOf(house), focus and rectOf(focus)
    if not (r and cur) then return false end
    local n
    if G.inside(focus, house) then
        local open = G.bagsBeside(house, dir)
        n = open and G.nearest(G.scan(open), dir == "RIGHT" and r.r or r.l, cur.cy)
        if n then G.auctionFrom = from and G.inside(from, house) and from or focus end
    else
        local inBag = false
        for _, b in ipairs(G.bagsBeside(house, dir == "RIGHT" and "LEFT" or "RIGHT") or {}) do inBag = inBag or G.inside(focus, b) end
        if not inBag then return false end
        n = G.auctionFrom and nodeOf(G.auctionFrom)
        if not n then
            local own = {}
            for _, o in ipairs(nodes) do if G.inside(o.frame, house) then own[#own + 1] = o end end
            n = G.nearest(own, dir == "RIGHT" and r.l or r.r, cur.cy)
        end
    end
    if not n then return false end
    setFocus(n.frame)
    return true
end

local function move(dir)
    G.userMoved = true
    rescan()
    if dir == "UP" or dir == "DOWN" then G.tap = nil
    elseif not popup and #openMenus() == 0 and wins[1] ~= _G.UbermocForeverItemMenu and not G.flyout() then
        local second, from = G.twice(dir, focus)
        if second and G.beside then
            if dir == G.beside.home then backToList(); return end
        elseif second and acrossAuction(dir, from) then return end
    end
    if G.direct then
        local a = G.direct
        G.direct = nil
        local first = G.dialogFirstOption and G.dialogFirstOption()
        setFocus(first or a)
        return
    end
    local cur = focus and nodeOf(focus)
    if not cur and focus then
        -- the highlight was scrolled out of view: start from the button nearest where it was
        local r = G.lastRect or rectOf(focus)
        local n = r and G.nearest(nodes, r.cx, r.cy)
        if n then setFocus(n.frame); return end
    end
    if not cur then setFocus(startNode()); return end
    local nxt = G.pick(nodes, cur, dir, G.columnFor(cur, dir))
    if (dir == "UP" or dir == "DOWN") and moveInList(dir, cur, nxt) then return end
    if nxt then setFocus(nxt.frame); G.ranTo = nxt.frame; return end
    if G.beside and dir == G.beside.home and not popup and #openMenus() == 0 and wins[1] ~= _G.UbermocForeverItemMenu and not G.flyout() then     -- the edge of the bags: back to our list
        backToList()
        return
    end
    -- nothing further in view: a list that can still scroll that way scrolls half a page, then the move is tried again
    if (dir == "UP" or dir == "DOWN") and focus then
        local sc, kind = scrollerOf(focus)
        local r = sc and rectOf(sc)
        if sc and kind == "box" and r then
            local half = (r.t - r.b) * 0.5
            if scrollPixels(sc, dir == "DOWN" and half or -half) ~= nil then G.retry = { dir = dir, tries = 5 } end
        elseif sc and kind == "frame" then
            local cur, range = sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0
            local nv = math.max(0, math.min(range, cur + (dir == "DOWN" and 1 or -1) * (sc:GetHeight() or 200) * 0.5))
            if nv ~= cur then sc:SetVerticalScroll(nv); G.retry = { dir = dir, tries = 5 } end
        end
    end
end
G.testMove = move         -- for the offline test

----------------------------------------------------------------------
-- The legend bar: what each button does right now, in the footer the game hangs under its own windows for a controller. A button is
-- listed only when it is bound to something where the highlight is (Y only on a bag item, tabs only on a window with tabs).
----------------------------------------------------------------------
local bar, barLegend, barSig
local function getBar()
    if bar then return bar end
    bar = CreateFrame("Frame", "UbermocForeverGameLegend", UIParent)
    bar:SetFrameStrata("TOOLTIP")
    bar:SetSize(10, 30)
    bar:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 28)
    if bar.SetClampedToScreen then bar:SetClampedToScreen(true) end      -- it may be wider than a narrow window at the edge of the screen
    UF.footerArt(bar)
    barLegend = UF.CreateLegend(bar)
    G.barLegend = barLegend   -- for the offline test
    barLegend:SetPoint("CENTER", bar, "CENTER", 0, 0)
    bar:Hide()
    return bar
end

local function legendTexts()
    if G.edit.entry then return G.edit.texts() end
    local t = { PADDUP = "Move" }
    local inMenu = wins[1] and wins[1] == _G.UbermocForeverItemMenu
    if G.placing then
        t.PAD2 = "Cancel"
        return t
    end
    if popup then
        t.PAD1, t.PAD2 = "Accept", "Decline"
        local w, _, no = G.ready()
        if w == popup then
            t.PAD1 = "Select"
            local text = no and no.GetText and no:GetText()
            t.PAD2 = no and (type(text) == "string" and text ~= "" and text or "Decline") or nil
        end
        return t
    end
    if inMenu then
        t.PAD1, t.PAD2 = "Choose", "Close"
        return t
    end
    t.PAD1, t.PAD2 = "Select", "Close"
    if focus then
        local _, buy = G.auctionBuy(focus)
        t.PAD1 = buy or t.PAD1
        t.PAD3 = G.xLabel(focus)
        local w = G.windowOfFocus()
        local dc = dialogCloser(w)
        if dc then t.PAD2 = "Decline" end
        local kind = UF.ItemMenu and UF.ItemMenu.kind(focus)
        if kind then t.PAD4 = (kind == "spell" or kind == "macro") and "Bind" or "Options" elseif G.undoButton(focus) then t.PAD4 = G.canTakeOut(focus) and "Remove (hold: undo all)" or "Hold: undo all"
        elseif G.canTakeOut(focus) then t.PAD4 = "Remove" end
        local _, own = triggerTabs()
        if atAuctionTabs() or own then t.PADLTRIGGER, t.PADRTRIGGER = "", "Tab" elseif scrollable(focus) then t.PADLTRIGGER, t.PADRTRIGGER = "", "Scroll" end
    end
    if not t.PADRTRIGGER and triggerTabs() then t.PADLTRIGGER, t.PADRTRIGGER = "", "Tab" end
    local _, apart = bumperTabs()
    if apart then t.PADLSHOULDER, t.PADRSHOULDER = "", "Side tab" end
    return t
end
G.legendTexts = legendTexts   -- for the offline test

-- How far the tabs of a window hang below its bottom edge, in UIParent's units, so the legend goes under them and not over them.
function G.tabsBelow(w, groups)
    local wr = w and rectOf(w)
    if not wr then return 0 end
    local low
    for _, g in ipairs(groups or allTabs()) do
        for _, b in ipairs(g.buttons) do
            local r = rectOf(b)
            if r and r.cx > wr.l and r.cx < wr.r and r.b < wr.b and r.b > wr.b - 80 and r.t > wr.b - 20 then low = math.min(low or r.b, r.b) end
        end
    end
    return low and (wr.b - low) / (UIParent:GetEffectiveScale() or 1) or 0
end

-- The legend hangs from the window the highlight is in, under its tabs. A window that reaches down to the edge of the screen has it on top; inside
-- its bottom edge, over what the window shows, only when there is no room there either. While a spell is being placed: above the action bars.
-- wr: the window's rectangle, drop: its tabs, h: the legend's height, scale and top: the screen's.
function G.legendSide(wr, drop, h, scale, top)
    if wr.b / scale - drop >= h then return "under" end
    return wr.t and top - wr.t / scale >= h and "over" or "in"
end
local anchoredTo, hung, hangs
local function anchorBar(b)
    local w = (not G.placing) and (G.windowOfFocus() or wins[#wins]) or nil
    local wr = w and rectOf(w)
    local drop = w and math.floor(G.tabsBelow(w) + 0.5) or 0
    local side = wr and G.legendSide(wr, drop, b:GetHeight() or 46, UIParent:GetEffectiveScale() or 1, UIParent:GetHeight() or 0)
    if w == anchoredTo and drop == hung and side == hangs then return end
    anchoredTo, hung, hangs = w, drop, side
    b:ClearAllPoints()
    if side == "under" then
        b:SetPoint("TOP", w, "BOTTOM", 0, -drop)
    elseif side == "over" then
        b:SetPoint("BOTTOM", w, "TOP", 0, 0)
    elseif w then
        b:SetPoint("BOTTOM", w, "BOTTOM", 0, 14)
    else
        b:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 150)
    end
end

local lastCalc, lastFocus, lastTexts = 0, nil, nil
local function updateBar()
    local b = getBar()
    local now = GetTime and GetTime() or 0
    local again = false
    if focus ~= lastFocus or now - lastCalc > 0.5 or not barSig then
        lastFocus, lastCalc, again = focus, now, true
        local t = legendTexts()
        lastTexts = t
        local sig = {}
        for k, v in pairs(t) do sig[#sig + 1] = k .. "=" .. v end
        table.sort(sig)
        sig = table.concat(sig, ";")
        if sig ~= barSig then
            barSig = sig
            barLegend:Set(t)
        end
    end
    -- as wide as the window it hangs from, or a little more than a narrow one (a bag): past that the items wrap onto more rows
    local w = (not G.placing) and (G.windowOfFocus() or wins[#wins]) or nil
    -- a talk with an NPC: the prompts stand in the window's own button bar (DialogButtons.lua), nothing hangs below it
    local D = UF.DialogButtons
    local talk = not focus and G.direct and not G.placing and not popup and _G.QuestFrame or w
    if D and D.takes(talk) then
        D.hint(talk, lastTexts)
        if b:IsShown() then b:Hide() end
        return
    elseif D then D.hint(nil) end
    -- any other window of the game: in its own bottom bar or title bar when there is room (Hints.lua)
    local H = UF.Hints
    if w and not popup and not G.edit.entry and not w.ubfNavOk then
        if H.show(w, lastTexts, again) then
            if b:IsShown() then b:Hide() end
            return
        end
    else H.hide() end
    local maxW = 600
    if w and w.GetWidth and w.GetEffectiveScale and UIParent.GetEffectiveScale then
        local ww = (w:GetWidth() or 0) * ((w:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1))
        if ww > 0 then maxW = math.max(360, ww - 2 * UF.FOOTER_PAD) end
    end
    barLegend:SetMaxWidth(maxW)
    if H.on() and lastTexts and barLegend.texts == lastTexts and barLegend:GetHeight() > 30 then barLegend:Set(H.short(lastTexts)) end      -- one row covers less
    local sc = barLegend:GetScale() or 1   -- the legend may have shrunk to fit
    b:SetSize(barLegend:GetWidth() * sc + 2 * UF.FOOTER_PAD, barLegend:GetHeight() * sc + 2 * UF.FOOTER_PAD)
    if again or w ~= anchoredTo then anchorBar(b) end      -- after the size: whether it fits under the window depends on it
    if not b:IsShown() then b:Show() end
end

----------------------------------------------------------------------
-- Active or not
----------------------------------------------------------------------
function release()
    if entry and UF.diag then UF.diag("ours", "window buttons given back") end
    if entry then UF.Nav.Pop(entry); entry = nil end
    focus = nil
    G.direct, G.popupFrom, G.under, G.page = nil, nil, nil, nil
    drawAt(nil)
    if G.placing then G.endPlace(true) end
    UF.try("GameNav.tooltipHide", tooltipHide)
    if bar then bar:Hide() end
    if UF.DialogButtons then UF.DialogButtons.hint(nil) end
    UF.Hints.hide()
    barSig, anchoredTo, hung = nil, nil, nil
end

-- Placing a spell: no highlight. The next button you press, with whatever paddles you hold (the game turns a held paddle
-- into Shift or Ctrl), says which action slot it goes in: the slot that exact combination triggers, found from the player's
-- own key binds. A plain B cancels.
local PAD_KEYS = { "PAD1", "PAD2", "PAD3", "PAD4", "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER",
                   "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSTICK", "PADRSTICK" }
local MODS = { "", "SHIFT-", "CTRL-", "CTRL-SHIFT-" }
local BIND_FRAMES = { ACTIONBUTTON = "ActionButton", MULTIACTIONBAR1BUTTON = "MultiBarBottomLeftButton",
                      MULTIACTIONBAR2BUTTON = "MultiBarBottomRightButton", MULTIACTIONBAR3BUTTON = "MultiBarRightButton",
                      MULTIACTIONBAR4BUTTON = "MultiBarLeftButton", MULTIACTIONBAR5BUTTON = "MultiBar5Button",
                      MULTIACTIONBAR6BUTTON = "MultiBar6Button", MULTIACTIONBAR7BUTTON = "MultiBar7Button" }

-- The action slot a key combination triggers, and the bind it found: slot, action, or nil, action.
function G.slotForKey(key)
    local action = GetBindingAction and GetBindingAction(key)
    if not action or action == "" then return nil, nil end
    local base, n = action:match("^(.-BUTTON)(%d+)$")
    local frameName = base and BIND_FRAMES[base]
    local f = frameName and _G[frameName .. n]
    local slot = f and G.slotOf(f)
    return slot, action
end

-- Keys that do not come as pad buttons: a back button that Steam Input turns into a keyboard key (SPACE, F6 ...), and
-- any pad button the game also reports as a key. A frame takes the keyboard while a spell is being placed; the modifiers
-- held (a paddle the game uses as Ctrl or Shift counts too) make the combination, written the way the game stores binds.
local capFrame
local MODIFIER_KEYS = { LCTRL = 1, RCTRL = 1, LSHIFT = 1, RSHIFT = 1, LALT = 1, RALT = 1 }
local function comboFor(key)
    local m = ""
    if IsAltKeyDown and IsAltKeyDown() then m = "ALT-" end
    if IsControlKeyDown and IsControlKeyDown() then m = m .. "CTRL-" end
    if IsShiftKeyDown and IsShiftKeyDown() then m = m .. "SHIFT-" end
    return m .. key
end
local function onCapKey(_, key)
    if not G.placing or not key then return end
    if MODIFIER_KEYS[key] or (UF.isModifierButton and UF.isModifierButton(key)) then
        UF.say("Binding: modifier " .. key .. " held.")   -- the paddle that stands in for Ctrl / Shift
        return
    end
    local combo = comboFor(key)
    local now = GetTime and GetTime() or 0
    if G.capLast == combo and now - (G.capLastT or 0) < 0.25 then return end   -- the same press arriving twice
    G.capLast, G.capLastT = combo, now
    UF.say("Binding: the game sent " .. combo .. " (key " .. tostring(key) .. ").")
    if key == "ESCAPE" or combo == "PAD2" then G.endPlace(true); UF.say("Binding cancelled."); return end
    if G.placeKey then G.placeKey(combo) end
end
function G.setCapture(on)
    if not capFrame then
        if not on then return end
        capFrame = CreateFrame("Frame", "UbermocForeverKeyCapture", UIParent)
        capFrame:SetScript("OnKeyDown", onCapKey)
        capFrame:SetScript("OnGamePadButtonDown", onCapKey)
    end
    -- turning it off must work in combat too, so nothing here checks for combat; each call is protected
    if on then
        pcall(capFrame.SetPropagateKeyboardInput, capFrame, false)
        pcall(capFrame.EnableKeyboard, capFrame, true)
        pcall(capFrame.EnableGamePadButton, capFrame, true)
    else
        pcall(capFrame.SetPropagateKeyboardInput, capFrame, true)
        pcall(capFrame.EnableKeyboard, capFrame, false)
        pcall(capFrame.EnableGamePadButton, capFrame, false)
    end
end

local function captureMap()
    local map = {}
    for _, mod in ipairs(MODS) do
        for _, k in ipairs(PAD_KEYS) do
            local key = mod .. k
            map[key] = function()
                if key == "PAD2" then G.endPlace(true); UF.say("Binding cancelled."); return end
                local now = GetTime and GetTime() or 0
                if G.capLast == key and now - (G.capLastT or 0) < 0.25 then return end
                G.capLast, G.capLastT = key, now
                UF.say("Binding: the controller sent " .. key .. ".")
                if G.placeKey then G.placeKey(key) end
            end
        end
    end
    return map
end

local function entryMaps()
    if G.placing then return captureMap(), nil end
    local c, b, rc = buttons()
    local map = {
        PADDUP = function() move("UP") end,
        PADDDOWN = function() move("DOWN") end,
        PADDLEFT = function() move("LEFT") end,
        PADDRIGHT = function() move("RIGHT") end,
        PAD4 = function()
            if focus and G.talentY(focus) then return end
            if focus and UF.ItemMenu and not (wins[1] and wins[1] == _G.UbermocForeverItemMenu) then
                if UF.ItemMenu.open(focus) then pcall(tooltipHide) end
            end
        end,
        PADLSHOULDER = function() stepTab(-1, true) end,
        PADRSHOULDER = function() stepTab(1, true) end,
    }
    -- the tabs side by side, else scroll the list; with neither the triggers stay the player's own bind (see triggersUsable above)
    claimedTriggers = triggersUsable()
    if claimedTriggers then
        map.PADLTRIGGER = function() trigger(-1) end
        map.PADRTRIGGER = function() trigger(1) end
    end
    G.escBound = G.escB
    return map, {
        PAD1 = { c:GetName(), "LeftButton" },
        PAD3 = { rc:GetName(), "RightButton" },
        PAD2 = G.escB and { command = "TOGGLEGAMEMENU" } or { b:GetName(), "LeftButton" },
    }
end
G.entryMaps = entryMaps   -- for the offline test

local function engage()
    local m, s = entryMaps()
    if UF.diag then UF.diag("ours", "window buttons taken") end
    entry = UF.Nav.Push(m, s)
end

function G.applyMap()
    if not entry or InCombatLockdown() then return end
    local m, s = entryMaps()
    UF.Nav.Update(entry, m, s)
end

----------------------------------------------------------------------
-- The right stick scrolls the list or text under the highlight (a quest's text, a long list), smoothly: the further you push,
-- the faster. The sticks are only taken from the game while the highlight is in something that scrolls and we are not in
-- combat. The stick API is the one Ubermoc UI uses: C_GamePad.StickIndexToConfigName, GetDeviceMappedState().sticks[i] with
-- x, y and len, and EnableGamePadStick on a frame that has an OnGamePadStick script.
----------------------------------------------------------------------
local stickFrame, rightStick
local function findRightStick()
    rightStick = nil
    if not (C_GamePad and C_GamePad.StickIndexToConfigName) then return end
    for i = 0, 16 do
        local ok, name = pcall(C_GamePad.StickIndexToConfigName, i)
        if not ok or not name then break end
        if name == "Right" then rightStick = i + 1; return end
    end
end

local function stickScroll(sc, kind, dt)
    local ok, state = pcall(C_GamePad.GetDeviceMappedState)
    local pos = ok and state and state.sticks and rightStick and state.sticks[rightStick]
    if not pos or not pos.len or pos.len < 0.3 then return end
    local y = pos.y or 0
    if UF.DB().stickFlip then y = -y end
    local dir = (y > 0) and -1 or 1          -- stick up: back toward the top of the list
    local amount = math.min(1, math.abs(y)) * dt
    if kind == "box" and sc.GetScrollPercentage and sc.SetScrollPercentage then
        local okc, cur = pcall(sc.GetScrollPercentage, sc)
        local okv, vis = pcall(function() return sc.GetVisibleExtentPercentage and sc:GetVisibleExtentPercentage() end)
        if okc and cur then
            local per = (okv and vis and vis > 0 and vis <= 1) and vis * 1.2 or 0.25
            pcall(sc.SetScrollPercentage, sc, math.max(0, math.min(1, cur + dir * per * amount)))
        end
    elseif kind == "frame" then
        local cur, range = sc:GetVerticalScroll() or 0, sc:GetVerticalScrollRange() or 0
        sc:SetVerticalScroll(math.max(0, math.min(range, cur + dir * (sc:GetHeight() or 200) * 1.2 * amount)))
    end
    G.stickScrolled = true   -- only the view moves; the highlight stays on its button
    G.stickUntil = (GetTime and GetTime() or 0) + 1.0
end

local stickFocus, stickSc, stickKind              -- the scroller of the last highlighted button
local stickTicker = CreateFrame("Frame")
stickTicker:SetScript("OnUpdate", function(_, dt)
    -- the scroller is looked for once here and handed to the scroll, not walked twice per frame
    local sc, kind
    if entry ~= nil and focus ~= nil and not InCombatLockdown() then
        if focus ~= stickFocus then stickFocus, stickSc, stickKind = focus, scrollerOf(focus) end   -- walked once per highlighted button
        sc, kind = stickSc, stickKind
    end
    local want = sc ~= nil
    if want and not stickFrame then
        stickFrame = CreateFrame("Frame", "UbermocForeverStickBlocker", UIParent)
        stickFrame:SetScript("OnGamePadStick", function() end)
        findRightStick()
    end
    if stickFrame and stickFrame.stickOn ~= want then
        stickFrame.stickOn = want
        pcall(stickFrame.EnableGamePadStick, stickFrame, want)
    end
    if want then pcall(stickScroll, sc, kind, dt) end
end)

G.known = {}
function G.focusFrame() return focus end
function G.enabled() return UF.DB().gameNav ~= false end
function G.active() return entry ~= nil end

----------------------------------------------------------------------
-- The game's Edit Mode (1.4.89). Its pieces are moved with the mouse only: they are plain frames that listen for the button going down and for a
-- drag, and calling those functions from here would taint what Edit Mode saves (the action bars then break in a fight). So nothing of it is
-- called: the game's own controller pointer does the work. While Edit Mode is open the pointer stays on, A is its left mouse button (held: drag),
-- the LEFT stick moves it (1.4.92: the right thumb holds A, so it cannot be on the right stick as well; you do not walk meanwhile), and the D-pad puts
-- it on the next piece or button. An addon may place the pointer once for each press of a
-- controller button (InputDocumentation.lua, SetCursorPosition), so a held D-pad does not repeat here.
----------------------------------------------------------------------
local E = {}
G.edit = E
local EDIT_CVARS = { GamePadCursorLeftClick = "PAD1", GamePadCursorAutoDisableSticks = "0" }
local EDIT_DIALOGS = { "EditModeUnsavedChangesDialog", "EditModeLayoutDialog", "EditModeImportLayoutDialog" }
local EDIT_WINDOWS = { "EditModeManagerFrame", "EditModeSystemSettingsDialog" }
local NUDGE = 4
function E.enabled() return UF.DB().editPointer ~= false end
function E.toggle() UF.DB().editPointer = not E.enabled() end

function E.wanted()
    if not (G.enabled() and E.enabled()) or InCombatLockdown() or G.placing then return false end
    if not (_G.SetCursorPosition and _G.SetGamePadCursorControl) then return false end
    if not (C_GamePad and C_GamePad.IsEnabled and C_GamePad.IsEnabled()) then return false end
    if C_GamePad.GetActiveDeviceID and not C_GamePad.GetActiveDeviceID() then return false end
    return UF.Fade ~= nil and UF.Fade.editing() and UF.Nav.CountOthers(E.entry or entry) == 0
end

-- The game's two settings we change, kept in the saved settings until they are given back (a reload in Edit Mode must not lose them).
function E.take()
    local db = UF.DB()
    db.editCursor = db.editCursor or {}
    for name, value in pairs(EDIT_CVARS) do
        local ok, now = pcall(GetCVar, name)
        if ok and now ~= nil then
            if db.editCursor[name] == nil then db.editCursor[name] = now end
            UF.try("Edit Mode: " .. name, SetCVar, name, value)
        end
    end
end
function E.giveBack()
    local db = UF.DB()
    if InCombatLockdown() then return end
    for name, value in pairs(db.editCursor or {}) do UF.try("Edit Mode: " .. name, SetCVar, name, value) end
    db.editCursor = nil
    E.sticksBack()
end

-- Which stick moves the pointer is part of the game's controller setup (C_GamePad.SetConfig, and WTF/GamePadConfig_Default.json for the names). The game
-- keeps an addon's change to it, so what was there is kept in the saved settings until it is given back, like the two settings above.
-- Walking goes to the gyroscope's axes meanwhile, which are at rest.
local STICKS = { Cursor = { "LStickX", "LStickY" }, Movement = { "GStickX", "GStickY" } }
local function setSticks(axes)
    local c = C_GamePad.GetConfig({})
    if type(c) ~= "table" or type(c.stickConfigs) ~= "table" then return nil end
    local was, n = {}, 0
    for _, s in ipairs(c.stickConfigs) do
        local to = axes[s.stick]
        if to then
            was[s.stick], n = { s.axisX, s.axisY }, n + 1
            s.axisX, s.axisY = to[1], to[2]
        end
    end
    if n < 2 then return nil end
    C_GamePad.SetConfig(c)
    C_GamePad.ApplyConfigs()
    return was
end
function E.sticks()
    local db = UF.DB()
    if db.editSticks or not (C_GamePad.GetConfig and C_GamePad.SetConfig and C_GamePad.ApplyConfigs) then return end
    local ok, was = UF.try("Edit Mode: the left stick", setSticks, STICKS)
    if ok and was then db.editSticks = was end
end
function E.sticksBack()
    local db = UF.DB()
    if not db.editSticks or InCombatLockdown() then return end
    if UF.try("Edit Mode: the sticks as they were", setSticks, db.editSticks) then db.editSticks = nil end
end

function E.pointer(on)
    if IsGamePadCursorControlEnabled and IsGamePadCursorControlEnabled() == on then return end
    UF.try("Edit Mode: the pointer", SetGamePadCursorControl, on)
end

-- Is something held with A right now? (only read, never written)
function E.holding()
    if IsMouseButtonDown and IsMouseButtonDown("LeftButton") then return true end
    return false
end

-- Where to put the pointer on a piece: its middle, or another spot of it when one of Edit Mode's windows lies over the middle.
function E.spot(r, over, w, h)
    local dx, dy = math.min(10, (r.r - r.l) / 2), math.min(10, (r.t - r.b) / 2)
    local spots = { { r.cx, r.cy }, { r.l + dx, r.cy }, { r.r - dx, r.cy }, { r.cx, r.t - dy }, { r.cx, r.b + dy },
        { r.l + dx, r.t - dy }, { r.r - dx, r.t - dy }, { r.l + dx, r.b + dy }, { r.r - dx, r.b + dy } }
    for _, p in ipairs(spots) do
        local free = p[1] >= 0 and p[2] >= 0 and p[1] <= w and p[2] <= h
        for _, o in ipairs(over) do
            if p[1] >= o.l and p[1] <= o.r and p[2] >= o.b and p[2] <= o.t then free = false end
        end
        if free then return p[1], p[2] end
    end
end

-- Everything the D-pad can go to: a question or an open menu alone, else the buttons of the two windows and every piece.
function E.nodes()
    for _, n in ipairs(POPUPS) do if shown(_G[n]) then return G.scan({ _G[n] }) end end
    local drop = openMenus()
    if #drop > 0 then return G.scan(drop) end
    for _, n in ipairs(EDIT_DIALOGS) do if shown(_G[n]) then return G.scan({ _G[n] }) end end
    local windows, over = {}, {}
    for _, n in ipairs(EDIT_WINDOWS) do
        if shown(_G[n]) then
            windows[#windows + 1] = _G[n]
            over[#over + 1] = rectOf(_G[n])
        end
    end
    local out = G.scan(windows)
    local s = UIParent:GetEffectiveScale() or 1
    local w, h = (UIParent:GetWidth() or 0) * s, (UIParent:GetHeight() or 0) * s
    local pieces = _G.EditModeManagerFrame and _G.EditModeManagerFrame.registeredSystemFrames
    for _, piece in ipairs(type(pieces) == "table" and pieces or {}) do
        local sel = piece.Selection
        if type(sel) == "table" and sel.IsVisible and sel:IsVisible() then
            local r = rectOf(sel)
            local x, y
            if r then x, y = E.spot(r, over, w, h) end
            if x then
                r.cx, r.cy, r.frame = x, y, sel
                out[#out + 1] = r
            end
        end
    end
    return out
end

-- The place the pointer is on: the smallest piece or button under it, else just the spot.
function E.at(list, x, y)
    local best, area
    for _, n in ipairs(list) do
        if x >= n.l and x <= n.r and y >= n.b and y <= n.t then
            local a = (n.r - n.l) * (n.t - n.b)
            if not area or a < area then best, area = n, a end
        end
    end
    return best or { cx = x, cy = y, l = x, r = x, t = y, b = y }
end

-- The game does not say in which unit it wants the place: the one GetCursorPosition answers in, or that of UIParent. Looked at after the first
-- time: when the pointer stands the scale of the interface away from where it was sent, it is the other one, and that is remembered.
function E.unitFrom(k, askedX, askedY, gotX, gotY, scale)
    if askedX <= 0 or askedY <= 0 then return k end
    local rx, ry = gotX / askedX, gotY / askedY
    if math.abs(rx - ry) > 0.03 or math.abs(rx - 1) <= 0.03 or rx <= 0 then return k end
    local new = k / rx
    for _, known in ipairs({ 1, 1 / scale }) do if math.abs(new / known - 1) < 0.04 then return known end end
    return k
end
function E.put(x, y, look)
    local db = UF.DB()
    local k = db.editUnit or 1
    UF.try("Edit Mode: placing the pointer", SetCursorPosition, x * k, y * k)
    if look then
        C_Timer.After(0.03, function()
            local gx, gy = GetCursorPosition()
            local new = E.unitFrom(k, x, y, gx or 0, gy or 0, UIParent:GetEffectiveScale() or 1)
            if new ~= k then db.editUnit = new end
        end)
    end
end

local STEP = { UP = { 0, 1 }, DOWN = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }
-- The windows with buttons only (do you want to save?, naming a layout, one of the game's questions): the pointer goes on their first button by itself.
-- The game takes a move of it only as the answer to a press, so it is B's release that does it, the button the question was opened with; if that does not
-- arrive, A or the D-pad. A is the mouse button only while the pointer is on one of the buttons.
function E.dialog()
    for _, n in ipairs(POPUPS) do if shown(_G[n]) then return _G[n] end end
    for _, n in ipairs(EDIT_DIALOGS) do if shown(_G[n]) then return _G[n] end end
end
local function onto(list, x, y)
    for _, n in ipairs(list) do if x >= n.l and x <= n.r and y >= n.b and y <= n.t then return n end end
end
function E.first(list)          -- the first button: the highest, then the most left
    local best
    for _, n in ipairs(list) do
        if not best or n.cy > best.cy + 4 or math.abs(n.cy - best.cy) <= 4 and n.cx < best.cx then best = n end
    end
    return best
end
-- B in such a window: first to its first button, from then on to its last one, which is Cancel
function E.back()
    local d = E.dialog()
    if not d then return end
    local list = E.nodes()
    local x, y = GetCursorPosition()
    local at = onto(list, x, y) and d.CancelButton
    local to = at and rectOf(at) or E.first(list)
    E.pointer(true)
    if to then E.put(to.cx, to.cy, true) end
end
function E.press()
    E.pointer(true)
    if E.dialog() then
        local to = E.first(E.nodes())
        if to then E.put(to.cx, to.cy, true) end
    end
end

function E.move(dir)
    local press = UF.Nav.Held("PADD" .. dir)
    if press and press == E.pressed then return end      -- still the same press: the game takes only one move for it
    E.pressed = press
    E.pointer(true)
    local x, y = GetCursorPosition()
    if E.holding() then
        E.put(x + STEP[dir][1] * NUDGE, y + STEP[dir][2] * NUDGE)
        return
    end
    local list = E.nodes()
    local nxt
    if E.dialog() and not onto(list, x, y) then nxt = E.first(list) else nxt = G.pick(list, E.at(list, x, y), dir) end
    if nxt then E.put(nxt.cx, nxt.cy, true) end
end

function E.texts()
    local stick = UF.DB().editSticks and "PADLSTICK" or "PADRSTICK"
    if E.dialog() then return { PAD1 = "Select", PAD2 = E.dialog().CancelButton and "To Cancel" or nil, PADDUP = "Move" } end
    if E.holding() then return { PAD1 = "Let go to drop", PADDUP = "Small steps", [stick] = "Move" } end
    return { PAD1 = "Select (hold: move)", PAD2 = "Close", PADDUP = "Next piece", [stick] = "Pointer" }
end

local function nothing() end
function E.enter()
    if entry then release() end
    E.entry = UF.Nav.Push(E.maps())
    E.take()
    E.sticks()
    E.pointer(true)
    E.watcher:Show()
end
-- X, Y and the bumpers do nothing here, so that no spell goes off; A is ours only while the pointer is off, to bring it back
function E.maps()
    E.asking = E.dialog()
    return {
        PADDUP = function() E.move("UP") end, PADDDOWN = function() E.move("DOWN") end,
        PADDLEFT = function() E.move("LEFT") end, PADDRIGHT = function() E.move("RIGHT") end,
        PAD1 = E.press, PAD2 = E.asking and E.back or nil, PAD3 = nothing, PAD4 = nothing, PADLSHOULDER = nothing, PADRSHOULDER = nothing,
    }, not E.asking and { PAD2 = { command = "TOGGLEGAMEMENU" } } or nil, true      -- the game's own Esc: see G.escB
end
-- Looked at every frame, not with the ticker: the question has to have its buttons before B is let go.
function E.watch()
    if not E.entry or InCombatLockdown() then return end
    local d = E.dialog()
    if d ~= E.asking then
        local map, secure = E.maps()
        UF.Nav.Update(E.entry, map, secure)
    end
    local click, at = EDIT_CVARS.GamePadCursorLeftClick, nil
    if d and #openMenus() == 0 then
        at = onto(E.nodes(), GetCursorPosition())
        if not at then click = "NONE" end
    end
    if E.click ~= click then
        E.click = click
        UF.try("Edit Mode: A", SetCVar, "GamePadCursorLeftClick", click)
    end
    local frame = at and at.frame
    if frame ~= E.lit then
        E.lit = frame
        drawAt(frame)
        if cursor and cursor.pointer then cursor.pointer:SetShown(not frame and G.pointerOn()) end      -- the game's pointer is there itself
    end
end
E.watcher = CreateFrame("Frame")
E.watcher:Hide()
E.watcher:SetScript("OnUpdate", function() UF.try("Edit Mode: the question", E.watch) end)
function E.leave()
    if not E.entry then return end
    E.giveBack()                 -- first: what the windows switch off (Nav.manageClicks) is looked at again when the entry goes
    UF.Nav.Pop(E.entry)
    E.entry, E.pressed, E.asking, E.click = nil, nil, nil, nil
    E.watcher:Hide()
    if E.lit then
        E.lit = nil
        if cursor and cursor.pointer then cursor.pointer:SetShown(G.pointerOn()) end
    end
    if CanAutoSetGamePadCursorControl and CanAutoSetGamePadCursorControl(false) then E.pointer(false) end
    release()                    -- the legend
end

-- True while Edit Mode has the controller: nothing else of this file runs then.
function E.update()
    if not E.wanted() then
        E.leave()
        if UF.DB().editCursor or UF.DB().editSticks then E.giveBack() end        -- after a reload in Edit Mode, or a fight that began in it
        return false
    end
    if not E.entry then E.enter() end
    wins, popup = { E.dialog() or _G.EditModeManagerFrame }, nil
    UF.try("GameNav.updateBar", updateBar)
    return true
end

function G.update()
    if E.update() then return end
    local want = false
    if not (G.enabled() and not InCombatLockdown()) and bagBarHeld then
        -- the window list is not read now (combat, or navigation off): the bag bar's fading comes back once no bag is open
        local open = shown(_G.ContainerFrameCombinedBags)
        for i = 1, 13 do if shown(_G["ContainerFrame" .. i]) then open = true end end
        if not open then G.holdBagBar(false) end
    end
    if G.enabled() and not InCombatLockdown() then
        wins, popup = G.windows()
        local others = UF.Nav.CountOthers(entry)   -- a shared entry (B cancels a target wait) does not make GameNav step aside
        want = (#wins > 0 or G.placing ~= nil) and others == 0      -- placing a macro from the options: no window is open then
    end
    if want and not entry then
        engage()
        G.known = {}
        for _, w in ipairs(wins) do G.known[w] = true end
        if not G.placing then rescan(); if G.beside then setFocus(G.beside.first) else startFocus() end end
        G.settle, G.userMoved = (GetTime and GetTime() or 0) + 2.5, false
        UF.try("GameNav.updateBar", updateBar)
    elseif not want and entry then
        release()
    elseif want then
        -- keep the highlight honest: a popup appearing takes it, a vanished button is replaced, a scroll re-picks it
        -- counted once here: openMenus hands out its reused buffer, and when a menu is open that buffer is wins itself
        local n = #openMenus()
        if G.menuFrom and n == 0 and not G.menuWait then
            G.menuWait = (G.menuWait or 0) + 1
        elseif G.menuFrom and n == 0 then
            G.restore, G.menuFrom, G.menuWait = G.menuFrom, nil, nil
        elseif n > 0 then
            G.menuWait = nil
        end
        -- A question of the game (this item binds when you equip it: OK?) takes the highlight, and the windows below it are not looked at
        -- meanwhile. The spot the highlight was on is kept, for the Y menu the item it was opened on, and gets it back after the answer.
        local itemMenu = _G.UbermocForeverItemMenu
        if popup then
            if focus and not G.popupFrom and not G.inside(focus, popup) then
                G.popupFrom = G.restore or itemMenu and G.inside(focus, itemMenu) and UF.ItemMenu.from or focus
            end
        elseif G.popupFrom and wins[1] ~= itemMenu and not (G.popupFrom.IsVisible and G.popupFrom:IsVisible()) then
            G.popupFrom = nil
        end
        -- where the highlight was when a pop-out with items opened: looked at before the pop-out takes it
        local fly = wins[1] and wins[1] == G.flyout() and wins[1] or nil
        local from = G.flyoutFrom or (fly and focus and not G.inside(focus, fly) and focus) or nil
        -- a window that has just opened (the letter you opened in the mail) takes the highlight
        local now, fresh = {}, nil
        for _, w in ipairs(wins) do
            now[w] = true
            if not G.known[w] and not (G.popupFrom and G.under and G.under[w]) then fresh = w end
        end
        G.known = now
        if not popup and n == 0 and wins[1] ~= itemMenu and wins[1] ~= G.flyout() then
            G.under = now                                 -- the windows themselves, with nothing on top of them
            if G.popupFrom then
                if not fresh then G.restore = G.restore or G.popupFrom end
                G.popupFrom = nil
            end
        end
        if fresh and not G.placing and not popup and not (wins[1] == _G.UbermocForeverItemMenu) then
            rescan()
            local best
            for _, n in ipairs(nodes) do
                if G.inside(n.frame, fresh) and (not best or n.cy > best.cy + 4 or (math.abs(n.cy - best.cy) <= 4 and n.cx < best.cx)) then
                    best = n
                end
            end
            local d = G.dialogStart()
            if d and G.inside(d, fresh) then startFocus()
            elseif best then G.direct = nil; setFocus(best.frame) end
            G.settle, G.userMoved = (GetTime and GetTime() or 0) + 2.5, false
        end
        if G.placing then
            -- placing a spell: no highlight, the next button press picks the slot
            drawAt(nil)
            UF.try("GameNav.updateBar", updateBar)
            return
        end
        -- the flyout closed (an item was chosen, or it was closed): the highlight goes back to the gear slot it came from
        if fly then
            G.flyoutFrom = fly.button or from
        elseif G.flyoutFrom then
            G.restore = G.restore or G.flyoutFrom
            G.flyoutFrom = nil
        end
        if not popup and not G.placing and not G.beside and G.shortcutsOn() then
            local page, at = G.auctionStart()
            if not page then G.auctionAt = nil
            elseif page ~= G.auctionAt and at then G.auctionAt, G.restore = page, at end
        end
        if G.restore then
            local back = G.restore
            G.restore = nil
            if back.IsVisible and back:IsVisible() then rescan(); setFocus(back) end
        end
        local menu = _G.UbermocForeverItemMenu
        local needNew = (popup and focus and not G.inside(focus, popup))
            or (wins[1] and wins[1] == menu and focus and not G.inside(focus, menu))
            or (wins[1] and wins[1] == fly and focus and not G.inside(focus, wins[1]))
            or (#wins == 1 and focus and wins[1].ubfMenuLike == nil and #openMenus() > 0 and not G.inside(focus, wins[1]))
        if G.retry then
            -- a move that scrolled the list first: the new buttons are there a moment later
            rescan()
            local cur = focus and nodeOf(focus)
            if not cur and G.lastRect then cur = G.nearest(nodes, G.lastRect.cx, G.lastRect.cy) end
            local nxt = cur and G.pick(nodes, cur, G.retry.dir, G.ranAxis == "V" and G.ranAt or nil)
            if nxt then setFocus(nxt.frame); G.ranTo = nxt.frame; G.retry = nil
            else
                G.retry.tries = G.retry.tries - 1
                if G.retry.tries <= 0 then G.retry = nil end
            end
        end
        -- A quest or gossip window fills its list a moment after it opens, so the first pick can land on a fallback (its close
        -- or Goodbye button). For a second, until the player moves, the window's own first choice is looked for again.
        if G.settle and not G.userMoved and (GetTime and GetTime() or 0) < G.settle and not popup and not G.placing then
            rescan()
            local d = G.dialogStart and G.dialogStart()
            if d and d ~= focus and d ~= G.direct and not G.picked(focus) then startFocus() end
        end
        -- The next page of the same quest window (a quest picked from its list, then what it asks for): it starts over, on its own button. Without this
        -- the highlight went to whatever was nearest to where it had been: an item the quest asks for.
        local page = G.questPage()
        if page ~= G.page and (page or not shown(_G.QuestFrame)) then
            local was = G.page
            G.page = page
            if was and page and not fresh and not popup and n == 0 and wins[1] ~= itemMenu then
                rescan(); startFocus()
                G.settle, G.userMoved = (GetTime and GetTime() or 0) + 2.5, false
            end
        end
        if G.direct then
            -- the quest window's action can change (Accept, then Complete): follow it, or leave direct mode
            local a = G.dialogAccept and G.dialogAccept()
            if a ~= G.direct then
                if a then G.direct = a; setTargets() else G.direct = nil end
            end
        end
        if needNew then G.direct = nil end
        if G.direct and not focus then
            drawAt(nil)   -- direct mode: nothing is highlighted, A presses the quest's action
        elseif needNew or not focus then
            rescan(); startFocus()
        elseif not focus:IsVisible() then
            -- the button's row was recycled by a scroll. While the stick is scrolling, hold the highlight where it was;
            -- otherwise take the button nearest to where it was (never the window's first button, which is its exit).
            if (GetTime and GetTime() or 0) < (G.stickUntil or 0) then
                drawAt(nil)
            else
                rescan()
                local r = G.lastRect
                local n = r and G.nearest(nodes, r.cx, r.cy)
                setFocus(n and n.frame or startNode(), true)
            end
        elseif G.stickScrolled then
            G.stickScrolled = nil
            if G.inView(focus) then drawAt(focus) else drawAt(nil) end
        elseif G.scrolled then
            G.scrolled = nil
            rescan()
            if not nodeOf(focus) then
                local r = rectOf(focus)
                local n = r and G.nearest(nodes, r.cx, r.cy)
                -- the view was scrolled on purpose: keep it where it is
                setFocus(n and n.frame or startNode(), true)
            end
        else
            if G.inView(focus) then drawAt(focus) else drawAt(nil) end
        end
        G.syncApply()
        UF.try("GameNav.updateBar", updateBar)
    end
end

local acc = 0
local ticker = CreateFrame("Frame")
ticker:SetScript("OnUpdate", function(_, dt)
    acc = acc + dt
    if acc < 0.15 then return end
    acc = 0
    UF.try("GameNav.update", G.update)
end)
G._ticker = ticker   -- for the offline test
-- 1.3.120: scan on the very next frame instead of waiting out the rest of the 0.15 s. Used when our own marker menu opens,
-- so the highlight lands on its first entry at once. Nothing runs here: the scan itself happens in the ticker's OnUpdate.
function G.kick() acc = 0.15 end
ticker:RegisterEvent("PLAYER_REGEN_DISABLED")
ticker:RegisterEvent("PLAYER_LOGOUT")          -- a reload in Edit Mode: the stick is given back before the game keeps it
ticker:SetScript("OnEvent", function() G.edit.leave(); release() end)

-- /ubf tabs: what is open and which tab groups were found in it (for when a window's tabs do not answer).
function G.report()
    local w = G.windows()
    if #w == 0 then UF.say("No game window is open."); return end
    for _, f in ipairs(w) do
        local groups = G.groupsFor(f)
        local parts = {}
        for _, g in ipairs(groups) do parts[#parts + 1] = #g.buttons .. (isVertical(g) and " side" or " across") end
        UF.say((f.GetName and f:GetName() or "unnamed window") .. ": " .. (#parts > 0 and table.concat(parts, ", ") or "no tabs found"))
    end
end

----------------------------------------------------------------------
-- Ubermoc Forever: what is on the pages of the options window (Options.lua), as lists of lines (Rows.lua):
-- Bars and chat, Quests, Combat, Bags and gear, and Game. The controller binds are in Options.lua and Fading has a page of its own (FadePage.lua).
-- Each entry says where its value lives; nothing is stored here.
----------------------------------------------------------------------
local ADDON, UF = ...
local P = {}
UF.Pages = P

local function onOff(label, get, set, desc, enabled) return { label = label, kind = "toggle", get = get, set = set, desc = desc, enabled = enabled } end
local function step(label, text, fn, desc, more)
    local t = { label = label, kind = "step", text = text, step = fn, desc = desc }
    for k, v in pairs(more or {}) do t[k] = v end
    return t
end
local function act(label, text, run, desc, enabled) return { label = label, kind = "action", text = text, run = run, desc = desc, enabled = enabled } end

-- a number between two others gets a slider, as in the game's Settings
local function amount(get, range, enabled) return { enabled = enabled, share = function() return (get() - range[1]) / (range[2] - range[1]) end } end

----------------------------------------------------------------------
-- The opacity lines, the same on Bars, Chat and Fading: key() is the part they are about
----------------------------------------------------------------------
local WHEN = {
    combat = "while you are fighting",
    flight = "while you ride a flight path",
    idle = "while you are not fighting",
}
function P.opacityLines(key, name)
    local F = UF.Fade
    local out = {}
    for _, st in ipairs(F.STATES) do
        out[#out + 1] = step(st.label, function() return F.percentText(F.value(key(), st.key)) end, function(dir) F.turn(key(), st.key, dir) end,
            function() return "How visible the " .. name() .. " is " .. WHEN[st.key] .. ". 0% is invisible, 100% is solid, Normal leaves it to the game. Right or A goes up, left or X goes down." end,
            { share = function() return F.value(key(), st.key) end, enabled = function() return not F.hidden(key()) end })
    end
    return out
end
local function hideLine(key, name)
    local F = UF.Fade
    return onOff("Hide for good", function() return F.hidden(key()) end, function() F.toggleHide(key()) end,
        function() return "Keeps the " .. name() .. " invisible all the time, whatever happens and wherever the mouse is." end)
end
local function resetLine(key, name)
    local F = UF.Fade
    return act("Reset this part", "Reset", function() F.reset(key()) end,
        function() return "Removes every opacity setting of the " .. name() .. ", so it looks the way the game has it." end, function() return F.get(key()) ~= nil or F.mouseOwn(key()) ~= nil end)
end
local function undoLine()
    local F = UF.Fade
    return act("Undo last change", function() return F.canUndo() and "Undo" or "Nothing to undo" end, F.undo,
        "Takes back the last change to how visible things are, here or on the Fading page. Press it again to go back further, up to 20 changes.", F.canUndo)
end
P.undoLine = undoLine
-- a list of parts, one of them chosen: { key, short }
local function chooser(parts)
    local at = 1
    local C = {}
    function C.key() return parts[at].key end
    function C.name() return parts[at].word or parts[at].short:lower() end
    C.line = step("Part", function() return parts[at].short end, function(dir) at = UF.stepIndex(at, #parts, dir) end,
        function() return "Which part the lines below are about. Left and right go through them." end)
    function C.pick(key) for i, p in ipairs(parts) do if p.key == key then at = i end end end
    return C
end

----------------------------------------------------------------------
-- Each S function gives the headings and lines about one thing; which of them share a page is at the end of this file.
P.build = {}
local S = {}

function S.bars()
    local B = UF.GamepadBar
    local C = chooser({ { key = "gbar", short = "Gamepad bar" }, { key = "xpall", short = "Experience bar" }, { key = "micro", short = "Micro menu" }, { key = "bags", short = "Bags", word = "bag bar" } })
    local on = function() return B.cfg().on and true or false end
    local editModeLine = act("Move the bars", "Edit Mode", B.openEditMode, "Opens the game's Edit Mode, where you can move the experience bar, the micro menu and the bags. This window closes.")
    editModeLine.secure, editModeLine.watch = B.EDIT_BUTTON, B.watchEditMode
    local items = {
        { head = "Gamepad bar" },
        onOff("Gamepad bar", on, B.toggle, "One row of action buttons at the bottom of the screen. It shows action bar 1, and bars 2, 3 and 4 while you hold the modifier buttons. Each button shows the controller button it is bound to. Off puts the game's own bars back."),
        step("Button size", function() return B.cfg().size .. " px" end, B.nextSize, "How big the buttons in the row are.", amount(function() return B.cfg().size end, B.SIZE_RANGE, on)),
        step("Gap", function() return B.cfg().gap .. " px" end, B.nextGap, "The space between the buttons.", amount(function() return B.cfg().gap end, B.GAP_RANGE, on)),
        step("Height", function() return B.cfg().raise .. " px" end, B.nextRaise, "How far the row sits above the bottom edge of the screen.", amount(function() return B.cfg().raise end, B.RAISE_RANGE, on)),
        onOff("Hide empty buttons", function() return B.cfg().hideEmpty end, B.toggleEmpty, "Buttons with nothing on them are left out and the rest are spaced evenly in the middle. In a fight the change waits until the fight is over.", on),
        onOff("Stay on page 1", B.keepPage, B.toggleKeepPage, "The game can turn action bar 1 to another page, and then it looks as if your buttons were cleared. On turns it back to page 1 at once, or after a fight. Off lets you use the other pages.", on),
        onOff("Colored face buttons", function() return B.cfg().faceColor end, B.toggleColor, "On uses the game's colored A, B, X and Y pictures. Off draws them in black and white, to match the rest of the screen.", on),
        onOff("Other binds", function() return B.cfg().extras end, B.toggleExtras, "Shows the other things your controller buttons do for the modifiers you hold (jump, interact, map and so on) at the end of the row.", on),
        editModeLine,
        { head = "How visible: bars" },
        C.line,
    }
    for _, l in ipairs(P.opacityLines(C.key, C.name)) do items[#items + 1] = l end
    items[#items + 1] = hideLine(C.key, C.name)
    items[#items + 1] = resetLine(C.key, C.name)
    items[#items + 1] = undoLine()
    return items
end

function S.chat()
    local F, Ch = UF.Fade, UF.Chat
    local C = chooser({ { key = "chat", short = "Chat window" }, { key = "chattabs", short = "Tabs", word = "chat tabs" }, { key = "chatedit", short = "Edit box", word = "chat edit box" },
        { key = "chatbtns", short = "Buttons", word = "chat buttons" }, { key = "quickjoin", short = "Quick join button" } })
    local items = {
        { head = "Chat" },
        onOff("Lines fade out", function() return Ch.cfg().on end, Ch.toggle, "Each chat line fades away a few seconds after it arrives. Off gives the game's own timing back."),
        step("Seconds a line stays", Ch.visibleName, Ch.nextVisible, "How long a line stays before it fades. A chat window that hides itself stays open this long after a message, too.", amount(function() return Ch.get("visible") end, Ch.VISIBLE)),
        step("Seconds to fade", Ch.fadeName, Ch.nextFade, "How long the fading takes.", amount(function() return Ch.get("fade") end, Ch.FADE)),
        onOff("New message shows chat", function() return Ch.cfg().reveal end, Ch.toggleReveal, "A chat window you have made see-through comes back when a message arrives, then fades again. Combat log lines do not count."),
        onOff("Channel list", UF.ChatPick.on, UF.ChatPick.toggle, function() return "Hold " .. UF.label("PADBACK") .. " for half a second: a list shows the channels you can write in. Choose one with the D-pad, the right stick or the bumpers and let go. The next time you open the chat you write there. A tap still opens the map. Not in a fight." end),
        onOff("Edit box on top", UF.ChatEdit.on, UF.ChatEdit.toggle, "Puts the box you type in above the chat window. In a fight it moves when the fight is over."),
        { head = "How visible: chat" },
        C.line,
        onOff("Hide until used", function() return Ch.autoOn(C.key()) end, function() Ch.toggleAuto(C.key()) end,
            function() return "The " .. C.name() .. " stays hidden until you use the chat: it comes back while you type, and the chat window also comes back for a new message. A value in the lines below wins over this." end),
    }
    for _, l in ipairs(P.opacityLines(C.key, C.name)) do items[#items + 1] = l end
    items[#items + 1] = step("Mouse over", function()
            local own = F.mouseOwn(C.key())
            if own == nil then return "Same as Fading" elseif own == false then return "Off" end
            return F.percentText(own)
        end, function(dir) F.turnMouseOwn(C.key(), dir) end,
        function() return "How visible the " .. C.name() .. " gets while the mouse is over it. Same as Fading follows the Mouse over line on the Fading page." end)
    items[#items + 1] = hideLine(C.key, C.name)
    items[#items + 1] = resetLine(C.key, C.name)
    items[#items + 1] = undoLine()
    return items
end

----------------------------------------------------------------------
-- Quests: with a picture of the arrow at the size, place and opacity it has
----------------------------------------------------------------------
local function questPreview(f)
    local Q, L = UF.QuestArrow, UF.Look
    L.scene(f, f.w or 260, f.h or 160)
    local word = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")      -- as over the game's own preview of nameplates
    word:SetPoint("TOPLEFT", 10, -10); word:SetText(_G.PREVIEW or "Preview")
    for i = 1, 8 do                                  -- the action bar: empty slots of the game's
        for layer, atlas in pairs({ BORDER = "UI-HUD-ActionBar-IconFrame-Background", ARTWORK = "UI-HUD-ActionBar-IconFrame" }) do
            local b = L.art(f, layer, atlas, 0.09, 0.08, 0.07, 1)
            b:ClearAllPoints()
            b:SetSize(14, 14); b:SetPoint("BOTTOM", (i - 4.5) * 15, 6)
        end
    end
    local a = f:CreateTexture(nil, "ARTWORK")
    a:SetTexture(Q.ART)
    local lying = CreateFrame("Frame", nil, f)          -- the arrow in 3D, going up a little
    lying:SetPoint("CENTER", a, "CENTER")
    local yd = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    yd:SetPoint("TOP", a, "BOTTOM", 0, 2); yd:SetText("143 yd")
    function f.Refresh()
        local w, h = f.w or 260, f.h or 160
        local p, c = Q.place(), Q.cfg()
        local px = math.max(10, c.px * w / 420)       -- about three times too big for the picture, or the sizes could not be told apart
        a:SetSize(px, px)
        a:ClearAllPoints()
        a:SetPoint("CENTER", f, "BOTTOMLEFT", math.max(16, math.min(w - 16, p.fx * w)), math.max(56, math.min(h - 22, p.fy * h)))
        if a.SetRotation then a:SetRotation(-0.6) end
        a:SetAlpha(c.on and c.opacity / 100 or 0.15)
        a:SetShown(not c.solid)
        lying:SetShown(c.solid)
        lying:SetSize(px, px)
        lying:SetAlpha(c.on and c.opacity / 100 or 0.15)
        lying.atPx = px
        if c.solid then Q.drawSolid(lying, -0.6, 0.35) end
        yd:SetAlpha(c.on and c.opacity / 100 or 0.15)
    end
end

function S.quests()
    local Q, G, FP, T, X, V, W = UF.QuestArrow, UF.QuestGuide, UF.FlightPaths, UF.QuestTrail, UF.Crossing, UF.Leveling, UF.Ways
    local GR = UF.Grind
    local route, steps, nextUp
    local leveling = function() return Q.cfg().on and V.enabled() end
    local on = function() return Q.cfg().on end
    local zones
    local function zonesText()
        local z = G.zones()
        if not (G.data() and #z > 0) then return G.data() and "No quest in the data suits your level right now." or ("The " .. G.noData() .. ".") end
        local out = {}
        for i = 1, math.min(6, #z) do out[#out + 1] = ("%s: %d quests, levels %d to %d"):format(z[i].name, z[i].count, z[i].low, z[i].high) end
        return table.concat(out, "\n")
    end
    local items = {
        { head = "Quest arrow" },
        onOff("Quest arrow", on, Q.toggle, "A small arrow that points at the next thing to do: the nearest unfinished part of the quest you focused in the tracker, or where to turn it in. With no quest focused it takes the nearest from your whole log, and with an empty log the nearest quest you can pick up. The distance and the stop after it are written below."),
        step("Arrow goes to", G.onlyName, G.nextOnly, "Everything: the leveling guide or the nearest thing to do, turn-ins and new quests too. Quests to finish: only the closest quest you still have to complete. Ready to turn in: only quests you have completed. Both take the closest one, then the next closest. A quest you focus yourself comes first until you have handed it in. Finish lowest level and Turn in lowest level do the same with the lowest quest level first.", { enabled = on }),
        step("Size", Q.sizeName, Q.nextSize, "How wide the arrow is on the screen.", amount(Q.sizePx, { Q.SIZESTEPS[1], Q.SIZESTEPS[#Q.SIZESTEPS] }, on)),
        step("Place", Q.positionName, Q.nextPosition, "Where the arrow sits on the screen. You can also drag the arrow with a mouse or the trackpad; then it says Custom.", { enabled = on }),
        step("Opacity", Q.opacityName, function(dir) Q.nextOpacity(-dir) end, "How solid the arrow and its text are.", { enabled = on, share = function() return Q.cfg().opacity / 100 end }),
        onOff("Arrow in 3D", Q.solidOn, Q.toggleSolid, "The arrow lies flat like something on the ground and tilts up where your way climbs and down where it drops. Off: the flat arrow, which only turns. The tilt needs the way on foot.", on),
        onOff("Point down in the quest area", G.areaOn, G.toggleArea, "Once you are in the blue area of the quest on the map, the arrow points down at 0 yards and the words stay. Off: it leads you to each spot in there too.", on),
        onOff("Point at my map waypoint", G.waypointOn, G.toggleWaypoint, "When you put a waypoint on the map and no quest is focused, the arrow points at the waypoint.", on),
        { head = "The way there" },
        onOff("Follow the way on foot", T.enabled, T.toggle, "The arrow leads you along roads, through gates and up stairs instead of straight at the stop, and says when the stop is above or below you. Off: it points straight at it.", on),
        onOff("Keep to the roads", T.roadsOn, T.toggleRoads, "The way follows roads and paths where that is not much further. Off: the shortest way across country. Hills too steep to walk up are gone round either way.", function() return on() and T.enabled() end),
        onOff("Learn from my walking", W.enabled, W.toggle, "When you run against something the maps do not know, the arrow remembers the spot and leads you round it from then on. It also remembers steep slopes you did get up.", function() return on() and T.enabled() end),
        act("Learned places", W.text, function() StaticPopup_Show("UBERMOCFOREVER_FORGETWAYS") end, "How many places the arrow has learned from your walking, on all your characters. Press to forget them.", function() local a, b = W.count(); return a + b > 0 end),
        onOff("Dots on the maps", T.dotsOn, T.toggleDots, "Shows the way as a line of dots on the minimap and the world map.", function() return on() and T.enabled() end),
        onOff("Boats, zeppelins and the tram", X.enabled, X.toggle, "When the next stop is across the water, or a ride gets you there much sooner, the arrow leads you to the right dock and says what to take. The Darnassus portal counts too.", on),
        onOff("Flights when they are quicker", X.flyOn, X.toggleFly, "When flying gets you to the next stop sooner, the arrow leads you to the flight master and says where to fly. Only between flight paths this character has found: open the map of a flight master once, so the addon knows them.", on),
        onOff("Hearthstone when it is quicker", X.hearthOn, X.toggleHearth, function() return "Below the arrow it says when your Hearthstone gets you to the next stop at least 30 seconds sooner than walking, flying, a boat or the tram. Only while the stone is ready.\n\n" .. X.homeText() end, on),
        onOff("Hearthstone button", X.buttonOn, X.toggleButton, "While your Hearthstone is offered, it shows beside the arrow. Hold Start for half a second and let go to use it, or click it. A tap on Start does what it always does. Not in a fight.", function() return on() and X.hearthOn() end),
        onOff("Quest item button", G.itemOn, G.toggleItem, "Where a quest wants an item used, that item shows beside the arrow. Hold Start for half a second and let go to use it, or click it. In a fight it stays, but only a click uses it.", on),
        { head = "Leveling guide" },
        onOff("Leveling guide", V.enabled, function() route, steps = nil, nil; V.toggle() end, "Leads you from level 1 to 60: the arrow takes you to the quests worth doing in one zone, hands them in, and then goes on to the next zone. It is worked out for your level, race and class from the quests you have not done yet. A quest you focus in the tracker still comes first. Off: the arrow takes whatever quest is nearest.", on),
        act("Arrow back to the guide", function() return GR.away() and "Go back" or "It follows it" end, GR.goBack, function()
            local away = GR.away()
            return (away and "The arrow follows " .. away .. " right now. Press to take that away, so it follows the leveling guide again." or "Takes the arrow back to the leveling guide after a waypoint, a dungeon or a quest you focused.") ..
                (G.only() and " \"Arrow goes to\" is set to " .. G.onlyName() .. ": set it to Everything for the guide." or "")
        end, function() return leveling() and GR.away() ~= nil end),
        act("My next steps", "Show", function() steps = V.stepsText() end, function() return steps or "Lists the next things to do, here in this panel." end, leveling),
        act("My way to 60", "Show", function() route = V.routeText() end, function() return route or "Lists the zones from your level to 60, here in this panel. It is an estimate and changes with what you do." end, leveling),
        act("Skip this quest", function() nextUp = leveling() and V.next() or nil; return nextUp and nextUp.name or "None" end, function()
            if not nextUp then return end
            V.skipStep(nextUp.id)
            steps = steps and V.stepsText()
        end, function()
            if not nextUp then return "Leaves out the quest the guide has for you now and goes on with the next one. There is none to skip right now." end
            return "Now: " .. nextUp.label .. ".\n\nPress to skip " .. nextUp.name .. ". The next quest then stands here, so you can go on skipping." ..
                (nextUp.arrow and "" or " The arrow itself follows what you chose for it, the quest you focused or your waypoint.")
        end, leveling),
        act("Skip this zone", V.zoneText, function() route, steps = nil, nil; V.skipZone() end, "The guide leaves out the zone you are leveling in and picks another one.", function() return leveling() and V.mine().map ~= nil end),
        act("Skipped", function() local n = V.skipped(); return n > 0 and ("Bring back " .. n) or "None" end, V.unskip, function()
            return "Brings back the quests and zones you told the guide to skip." .. (V.skipped() > 0 and " Skipped: " .. table.concat(V.skippedNames(), ", ") .. "." or "")
        end, function() return V.skipped() > 0 end),
        { head = "Quest log and rewards" },
        step("Zone to clear", G.Drop.name, G.Drop.next, "The zone whose unfinished quests the next line drops. It starts on the zone you are in.", { enabled = function() return G.Drop.count() > 0 end }),
        act("Drop unfinished quests", function() local n = G.Drop.count(); return n > 0 and ("Drop " .. n) or "None" end, G.Drop.ask, "Takes the unfinished quests of that zone out of your quest log. It shows you which ones and asks first. Quests that are ready to turn in stay. You can take a dropped quest again from who gave it, but what you did for it is lost.", function() return G.Drop.count() > 0 end),
        onOff("Coin on the best seller", UF.BestReward.enabled, UF.BestReward.toggle, "When a quest lets you choose a reward, a gold coin sits on the one a vendor pays the most for."),
        { head = "Map" },
        onOff("Flight paths I have not found", function() return FP.cfg().on end, FP.togglePins, "Shows the flight masters of your faction that you have not found yet as pins on the world map. On a pin, A puts your waypoint there and X hides the pin. A pin goes away once you have found that flight path."),
        onOff("Class trainer button", function() return UF.Trainers.enabled("trainer") end, function() UF.Trainers.toggle("trainer") end, "A round button in the top right corner of the world map, with the picture of your class. Press it and the quest arrow leads you to the nearest trainer of your class, and looks again as you move. It ends at the trainer, or when you press it again."),
        onOff("Innkeeper button", function() return UF.Trainers.enabled("inn") end, function() UF.Trainers.toggle("inn") end, "A round button with a Hearthstone in the top right corner of the world map. Press it and the quest arrow leads you to the nearest innkeeper of your side, and looks again as you move. It ends when you talk to the innkeeper, or when you press it again."),
        onOff("Profession trainer button", function() return UF.Trainers.enabled("prof") end, function() UF.Trainers.toggle("prof") end, "A round button with an anvil in the top right corner of the world map. Press it for a list of the professions you have and pick one: the quest arrow leads you to the nearest trainer who still has something to teach you, and looks again as you move. It ends at the trainer, or when you pick it again."),
        onOff("Dungeon maps", UF.BossMap.enabled, UF.BossMap.toggle, "In a dungeon or raid the map key shows its map, with every boss numbered in order and the ones that are dead ticked off. B goes to the game's own map. Where you stand is not shown: the game does not tell addons in there."),
        act("Dungeon and raid maps", "Open", function() UF.BossMap.open() end, "Opens the maps of all dungeons and raids with their bosses: the one you are in, else one for your level. Up and down go through the bosses, the bumpers change the floor, left and right the dungeon, and outside A puts your waypoint on the entrance."),
        act("Hidden flight pins", function() local n = FP.hiddenCount(); return n > 0 and ("Bring back " .. n) or "None" end, FP.unhideAll, "Brings back the flight path pins you have hidden on the map.", function() return FP.hiddenCount() > 0 end),
        act("Best zones for my level", "Show list", function() zones = zonesText() end, function() return zones or "Lists the zones with the most quests that suit your level, race and class, here in this panel." end),
        act("Dungeons and grinding spots", "Open", GR.open, "Opens a window with the best dungeons and the best places to grind at your level: the quests you have left in each dungeon, the mobs and their levels at each spot, and where it is on the map. A puts your waypoint on one, and the bumpers show other levels."),
    }
    return items
end

function S.nameplates()
    local N, H, PQ, PK = UF.Nameplates, UF.NameHealth, UF.PlateQuest, UF.PlateKill
    local any = function() return N.enabled("enemy") or N.enabled("friendly") end
    return {
        { head = "Nameplates" },
        onOff("Enemies: name only", function() return N.enabled("enemy") end, function() N.toggle("enemy") end, "Enemy nameplates show the name and the level, without the health bar."),
        onOff("Friendly: name only", function() return N.enabled("friendly") end, function() N.toggle("friendly") end, "Friendly nameplates show only the name. For players this switches on the game's own setting, and Off gives your old value back."),
        onOff("Name shows health", function() return H.db().health end, function() H.toggle("health") end, "The name works as the health bar: the part for lost health turns white. Needs one of the two name-only switches.", any),
        onOff("Health percent", function() return H.db().percent end, function() H.toggle("percent") end, "Writes the health in percent beside the name. Needs one of the two name-only switches.", any),
        onOff("Enemy level before the name", UF.PlateLevel.enemyOn, UF.PlateLevel.toggleEnemy, "The level of an enemy stands to the left of the name, like the level of a friendly player. Off: where the game puts it, at the right end. Needs Enemies: name only.", function() return N.enabled("enemy") end),
        onOff("Friendly level before the name", UF.PlateLevel.enabled, UF.PlateLevel.toggle, "The level of friendly players and NPCs stands to the left of the name. Off: an NPC's is where the game puts it, at the right end, and a player has none, because the game leaves it out in its name-only mode. Needs Friendly: name only.", function() return N.enabled("friendly") end),
        onOff("Friendly level in dungeons", N.dungeonOn, N.toggleDungeon, "In dungeons and raids the game does not let addons change friendly players, so it shows them its own way there: the level, and a health bar with it. Off, as it comes: only the name, without the level. Needs Friendly: name only.", function() return N.enabled("friendly") end),
        onOff("See players from further away", UF.PlateRange.enabled, UF.PlateRange.toggle, "The game shows nameplates of NPCs from 45 yards and of players from 40. This sets both to 45, the furthest the game allows. Off gives your old values back."),
        { head = "Marks beside the name" },
        onOff("Mark quest mobs", PQ.enabled, function() PQ.toggle("quest") end, "A small quest mark beside the name of everything one of your quests still needs."),
        onOff("Quest progress", PQ.textEnabled, function() PQ.toggle("text") end, "Writes how far you are beside the mark, for example 3/8.", PQ.enabled),
        onOff("Rare marker", UF.PlateRare.enabled, UF.PlateRare.toggle, "A silver star beside the name of a rare enemy, and a silver dragon for a rare elite."),
        onOff("Kill marker", PK.enabled, PK.toggle, PK.description),
    }
end

function S.camera()
    local C = UF.Cinematic
    local cine = C.enabled
    return {
        { head = "Camera and screen" },
        onOff("Cinematic mode", C.enabled, function()
            local d = UF.DB()
            d.cinema = (d.cinema == false)
            if d.cinema == false then C.stopNow() end
            if UF.DialogButtons then UF.DialogButtons.refresh() end
        end, "While you talk to someone, the camera moves in and black bars and dark edges frame the screen. The game's own quest window stays as it is."),
        step("Black bars", C.barsName, C.nextBars, "How thick the black bars are. A short preview shows it.", { enabled = cine }),
        step("Dark edges", C.edgesName, C.nextEdges, "How far the dark edges come in. A short preview shows it.", { enabled = cine }),
        step("Zoom out", UF.Zoom.name, UF.Zoom.next, "How far you can zoom out. The game's own slider ends at 2 times as far. As far as it goes asks for the most the game allows. The camera stays where it is until you zoom out."),
        onOff("Hide the talent popup", UF.TalentTip.on, UF.TalentTip.toggle, "Hides the game's yellow \"You have unspent Talent points\" box at the bottom right. Off shows it again."),
    }
end

function S.dot()
    local A = UF.Aim
    local aim = function() return A.cfg().on end
    local dot = function() return A.cfg().on or A.pointerOn() end
    return {
        { head = "The dot in the middle" },
        onOff("Aim dot", aim, A.toggle, "A small white dot shows where a ground spell (Blizzard, Heroic Leap) will land while you aim it."),
        onOff("Pointer dot", A.pointerOn, A.togglePointer, "The dot stays in the middle while you play and takes the color of what is under it: red an enemy, yellow a neutral one, green a friend, grey a dead one, orange the enemy the game picks when nothing is under the dot. Macros with @mouseover reach what is under it."),
        step("Spells go to the dot", A.castName, A.nextCast, "Without a target: spells on your bars go to what is under the dot, unless you have a target of your own. Always: the dot comes before your target. Off: only macros with @mouseover use the dot.", { enabled = A.pointerOn }),
        step("Catches what is near", A.catchName, A.nextCatch, "How close the dot has to be to an enemy: it catches them from beside the name or the body, not only right on top. A little, Medium or A lot. Off: only what is right under the dot. Enemies need their nameplate on.", { enabled = A.pointerOn }),
        step("Where it starts", A.distanceName, A.nextDistance, "How high on the screen the dot sits, from Closest to Furthest. Ground spells land there.", { enabled = dot }),
        step("Dot size", A.sizeName, A.nextSize, "How big the dot is on the screen.", { enabled = dot }),
    }
end

function S.loot()
    local L, V, B = UF.Loot, UF.Vendor, UF.FullBags
    local showList
    local lines = {
        { head = "Loot and vendors" },
        onOff("Fast loot", L.enabled, L.toggle, "Takes everything the moment you open a corpse or chest. The window stays only for what is left. Not used while you are the master looter."),
        step("Loot speed", function() return L.loopShort and L.loopShort() or L.loopName() end, function() L.nextLoop() end, "All at once takes everything right away. One by one takes a slot every 0.033 seconds, newest first.", { enabled = L.enabled }),
        onOff("Sell grey items", function() return V.cfg().sell end, V.toggleSell, "Sells every grey item in your bags when you open a vendor, and says what it made."),
        onOff("Repair", function() return V.cfg().repair end, V.toggleRepair, "Repairs all your gear when you open a vendor that repairs, and says what it cost."),
        onOff("Guild bank pays first", function() return V.cfg().guild end, V.toggleGuild, "Uses the guild bank for repairs when your guild allows it and it covers the whole cost. Otherwise you pay.", function() return V.cfg().repair end),
        { head = "Auction house" },
        onOff("Save auction prices", UF.Prices.scanOn, UF.Prices.toggleScan, "When you open the auction house, the prices of everything for sale are read and saved, for each realm and faction. At most once in 15 minutes, as the game allows."),
        onOff("Auction price in tooltips", UF.Prices.tipOn, UF.Prices.toggleTip, "The tooltip of an item says what it goes for at the auction house: the lowest buyout for one, for all you have in that slot, how many were for sale, and when that was. Not on soulbound items in your bags."),
        act("Saved auction prices", UF.Prices.text, UF.Prices.press, UF.Prices.about),
        { head = "Your bags" },
        onOff("Full bags: make room", UF.FullBags.enabled, UF.FullBags.toggle, "When loot does not fit and is worth more than something in your bags, a window shows both and offers to destroy the cheapest. Nothing goes without your press. Never quest items or rare ones. The D-pad moves the window."),
        onOff("Keep crafting reagents", B.keepReagents, B.toggleReagents, "The full bags window never offers what professions use: cloth, leather, ore, herbs, enchanting dust and the like. To let one of them go anyway, press Y on it in your bags and choose May be destroyed again.", B.enabled),
        act("Never destroy", function() local n = B.neverCount(); return n > 0 and ("Show " .. n) or "None added" end, function() showList = true end, function()
            if showList and B.neverCount() > 0 then return "Added by you: " .. table.concat(B.neverNames(), ", ") .. "." end
            return "Items the full bags window never offers. On it from the start: profession tools such as skinning knives, mining picks and enchanting rods, fishing poles, spell reagents and keys, and crafting reagents while the line above is on. To add your own, press Y on an item in your bags and choose Never destroy, or press Y in the window itself. The same menu takes it off again."
        end, B.enabled),
        act("Clear that list", function() return B.changed() and "Clear" or "Nothing to clear" end, B.clearNever, "Takes off what you added. Tools you took off go back on.", B.changed),
        onOff("Professions in the Y menu", UF.Professions.enabled, UF.Professions.toggle, "Y on an item in your bags also offers what your professions can do with it: disenchant it, open a locked box, or open the profession whose recipes use it. Open each profession window once so its recipes are known."),
    }
    if UF.Healthstone.mine() then       -- nothing for the other classes to see here
        lines[#lines + 1] = onOff("Soul Shards when bags are full", B.shards, B.toggleShards, "The full bags window also offers to destroy a Soul Shard and says how many you have. It comes second: press X for it. Shards in a soul bag are counted but never offered.", B.enabled)
    end
    return lines
end

function S.macros()
    local HS, FE, DL, VW, SU = UF.Healthstone, UF.Fear, UF.DrainLife, UF.Demons.void, UF.Demons.succubus
    if not HS.mine() then return {} end
    return {
        { head = "Warlock macros" },
        onOff("Healthstone macro", HS.enabled, HS.toggle, "Keeps a macro called Healthstone in your character's macros. It uses the best Healthstone you can make if you carry one, and makes one if you do not. It follows your highest rank by itself. Off: the macro stays as it is."),
        act("Put Healthstone on a button", HS.buttonText, HS.place, "This window closes. Then press the button you want the macro on, together with the paddles you hold for it. B cancels.", HS.canPlace),
        onOff("Fear macro", FE.enabled, FE.toggle, "Keeps a macro called Fear in your character's macros. It fears the enemy under the mouse or the pointer dot, and your target when there is none. Off: the macro stays as it is."),
        act("Put Fear on a button", FE.buttonText, FE.place, "This window closes. Then press the button you want the macro on, together with the paddles you hold for it. B cancels.", FE.canPlace),
        onOff("Drain Life macro", DL.enabled, DL.toggle, "Keeps a macro called Drain Life in your character's macros. It sends your pet and drains your target, and pressing it again while it drains does not start it over. Off: the macro stays as it is."),
        act("Put Drain Life on a button", DL.buttonText, DL.place, "This window closes. Then press the button you want the macro on, together with the paddles you hold for it. B cancels.", DL.canPlace),
        onOff("Voidwalker macro", VW.enabled, VW.toggle, "Keeps a macro called Voidwalker in your character's macros. It summons your Voidwalker, and sacrifices it when it is out already. Your Voidwalker must know Sacrifice. Off: the macro stays as it is."),
        act("Put Voidwalker on a button", VW.buttonText, VW.place, "This window closes. Then press the button you want the macro on, together with the paddles you hold for it. B cancels.", VW.canPlace),
        onOff("Succubus macro", SU.enabled, SU.toggle, "Keeps a macro called Succubus in your character's macros. It summons your Succubus, and has it seduce your target when it is out already. Your Succubus must know Seduction. Off: the macro stays as it is."),
        act("Put Succubus on a button", SU.buttonText, SU.place, "This window closes. Then press the button you want the macro on, together with the paddles you hold for it. B cancels.", SU.canPlace),
    }
end

----------------------------------------------------------------------
-- Gear: the upgrade window, and what each stat is worth to you
----------------------------------------------------------------------
function S.gear()
    local U, S = UF.GearUp, UF.GearScore
    local looked
    local lines = {
        { head = "Better gear" },
        onOff("Suggest upgrades", U.enabled, U.toggle, "When you pick up something you can wear that is worth more to you than what you have on, a window shows both and what changes. A puts it on, B leaves it. In a fight it waits until the fight is over. The D-pad moves the window."),
        step("How much better", U.minText, U.nextMin, "How much more an item has to be worth before it is suggested. The worth is each stat times its weight below, added up.", { enabled = U.enabled }),
        act("Look through my bags", "Look now", function() looked = U.lookNow() and "Something was found." or "Nothing in your bags is better than what you wear." end,
            function() return (looked and looked .. "\n\n" or "") .. "Checks everything in your bags right now, also what you said no to. Handy after changing a weight. Not in a fight." end),
        { head = "What a stat is worth" },
    }
    if S.roleCount() > 1 then
        lines[#lines + 1] = step("What you do", S.roleName, S.nextRole, "Each has weights of its own. This is kept for each of your characters.")
    end
    for _, s in ipairs(S.STATS) do
        lines[#lines + 1] = step(s.name, function() return S.weightText(s.key) end, function(dir) S.nextWeight(s.key, dir) end,
            "What one point is worth to you. 1 is a point of your main stat, 0 does not count." .. (s.more and " " .. s.more or "") .. " The weights are kept per class, and we start you with ones for leveling.")
    end
    lines[#lines + 1] = act("Back to the suggested weights", function() return S.changed() and "Put back" or "Nothing changed" end, S.reset, "Puts all the weights above back to the ones you started with.", S.changed)
    return lines
end

local function confirm(text, run)
    return {
        text = text,
        button1 = YES,
        button2 = NO,
        OnAccept = function()
            if InCombatLockdown() then UF.say("Not in combat: wait until the fight is over."); return end
            run()
            UF.reload()
        end,
        OnShow = function(self) UF.Nav.TakePopup(self) end,
        OnHide = function(self) UF.Nav.ReleasePopup(self) end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
end
StaticPopupDialogs["UBERMOCFOREVER_FORGETWAYS"] = {
    text = "Forget all the places the arrow has learned from your walking?", button1 = YES, button2 = NO,
    OnAccept = function() UF.Ways.clear() end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
StaticPopupDialogs["UBERMOCFOREVER_DROPQUESTS"] = {
    text = "Drop %s?\n\n%s\n\nWhat you did for them and their quest items are lost.", button1 = YES, button2 = NO,
    OnAccept = function()
        UF.QuestGuide.Drop.drop()
        if C_Timer and UF.RefreshOptions then C_Timer.After(1, UF.RefreshOptions) end
    end,
    OnShow = function(self) UF.Nav.TakePopup(self) end,
    OnHide = function(self) UF.Nav.ReleasePopup(self) end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}
StaticPopupDialogs["UBERMOCFOREVER_RESETALL"] = confirm("Set every setting of Ubermoc Forever back to how a new install has it?\n\nYour controller binds stay. The UI reloads.", UF.resetSettings)
StaticPopupDialogs["UBERMOCFOREVER_UNDORESET"] = confirm("Bring back the settings you had before the reset?\n\nWhat you changed since then is lost. The UI reloads.", UF.undoReset)

function S.controller()
    local d = UF.DB
    return {
        { head = "Controller" },
        onOff("Move through game windows", function() return d().gameNav ~= false end, function() d().gameNav = (d().gameNav == false) end, "The D-pad moves a highlight through the game's own windows (bags, vendors, quests, map), A and X are left and right click and B closes. Off leaves the buttons to your binds."),
        onOff("Sounds", UF.Look.soundsOn, UF.Look.toggleSounds, "Our windows make the sounds the game makes for the same thing: opening, closing, a tab, a check box."),
        onOff("Pointer on what is selected", UF.GameNav.pointerOn, UF.GameNav.togglePointer, "The game's own controller pointer shows beside what the highlight is on, in every window, so you can find it at a glance.", function() return d().gameNav ~= false end),
        onOff("Move things in Edit Mode", UF.GameNav.edit.enabled, UF.GameNav.edit.toggle, "In the game's Edit Mode the D-pad puts the game's pointer on the next piece or button and the left stick moves it freely. A selects; hold A and move the left stick to drag a piece."),
        onOff("X and Y in the talent window", UF.GameNav.applyOn, UF.GameNav.toggleApply, "X applies your changes while there are any to apply. Y takes a point out of the talent you are on, and held for half a second it takes back everything you just placed. The same buttons as the game's own controller mode.", function() return d().gameNav ~= false end),
        onOff("X enchants", UF.GameNav.enchantOn, UF.GameNav.toggleEnchant, "In the enchanting window X shows the items you can put the enchant on. Pick one with A, and X presses Enchant from then on, as often as you like.", function() return d().gameNav ~= false end),
        onOff("X creates all", UF.GameNav.craftOn, UF.GameNav.toggleCraft, "In the crafting window X presses Create All for the recipe you picked with A, while you have what it needs. On a recipe you have not picked, X is the right click.", function() return d().gameNav ~= false end),
        onOff("Reverse right stick scrolling", function() return d().stickFlip and true or false end, function() d().stickFlip = not d().stickFlip end, "The right stick scrolls lists and text. On turns the direction round."),
        onOff("Interact opens the target's menu", UF.TargetMenu.enabled, function() UF.TargetMenu.set(not UF.TargetMenu.enabled()) end, "When your target is someone you cannot interact with, the interact button opens their menu (whisper, invite, inspect)."),
        onOff("Fish with the interact button", UF.Fishing.enabled, UF.Fishing.toggle, "With a fishing pole in your hand the interact button casts Fishing. Press it again at the splash to take the fish, and once more to cast again."),
        onOff("Make the splash easy to hear", UF.Fishing.soundOn, UF.Fishing.toggleSound, "Music and background sounds go down and sound effects up while you fish. Your own sound settings come back when you stop."),
    }
end

function S.tools()
    local shown = {}
    local function errors()
        local f, order = UF.failures()
        if #order == 0 then return "No errors since you logged in." end
        local out = {}
        for i = math.max(1, #order - 3), #order do out[#out + 1] = order[i] .. " (" .. f[order[i]].n .. "x): " .. f[order[i]].err end
        return table.concat(out, "\n")
    end
    return {
        { head = "Graphics" },
        step("Target frame rate", UF.Graphics.targetName, UF.Graphics.nextTarget, "The frames per second you want. The next line finds the best picture that still holds this. A lower number gives a nicer picture, a higher one a smoother game."),
        act("Find my best graphics", "Start", UF.Graphics.ask, function() return (UF.Graphics.result and UF.Graphics.result .. "\n\n" or "") .. "Measures what each graphics setting costs on your computer, and sets the best picture that holds the frame rate above. It takes a few minutes, standing still. Nothing changes by itself after that." end),
        act("Put my old graphics back", function() return UF.Graphics.canUndo() and "Put back" or "Nothing to put back" end, UF.Graphics.undo, "Brings back the graphics settings you had before the test.", UF.Graphics.canUndo),
        { head = "Reload and reset" },
        act("Reload UI", "Reload", UF.reload, "Does what typing /reload does: the game loads its windows and addons again. Use it after an update, or when something looks stuck. The Select button does it too while this window is open. Not in a fight."),
        act("Reset all settings", "Reset", function() StaticPopup_Show("UBERMOCFOREVER_RESETALL") end, "Puts every setting on these pages back to how a new install has it. Your controller binds and the flight paths you found stay. It asks you first, and you can undo it."),
        act("Undo the reset", function() return UF.canUndoReset() and "Undo" or "Nothing to undo" end, function() StaticPopup_Show("UBERMOCFOREVER_UNDORESET") end, "Brings back the settings you had before you pressed Reset.", UF.canUndoReset),
        { head = "When something is wrong" },
        act("Checks", "Run", function() shown.checks = (UF.runChecks() == 0) and "Every check passed." or (UF.checksFailed .. " check(s) failed. The list is in your chat window."); UF.reportChecks() end,
            function() return shown.checks or "Tests everything this addon needs from the game and writes a report in your chat window: the version, the controller the game sees and its settings. Copy it into a bug report." end),
        act("Errors", function() local _, order = UF.failures(); return #order == 0 and "None" or ("Show " .. #order) end, function() shown.errors = errors(); UF.reportErrors() end,
            function() return shown.errors or "Shows the errors this addon has caught since you logged in." end),
        act("Why is the arrow hidden?", "Tell me", function() shown.arrow = UF.QuestArrow.cfg().on and (UF.QuestArrow.why and ("The arrow is hidden: " .. UF.QuestArrow.why .. ".") or "The arrow is showing.") or "The quest arrow is switched off, on the Quests page." end,
            function() return shown.arrow or "Says why the quest arrow is not on the screen right now." end),
        onOff("Stealth and combat recorder", UF.Diag.enabled, UF.Diag.toggle, "Writes down what happens around fights and talks, and says in chat when the game refuses Stealth and why. For finding a problem; it is off unless you switch it on."),
        act("Combat report", "Write to chat", UF.Diag.report, "Writes what the recorder saw around your last fight or talk in the chat window.", UF.Diag.enabled),
    }
end

----------------------------------------------------------------------
-- The pages: which of the lists above share one
----------------------------------------------------------------------
local function pageOf(key, preview, ...)
    local names = { ... }
    P.build[key] = function(parent, area)
        local items = {}
        for _, n in ipairs(names) do for _, it in ipairs(S[n]()) do items[#items + 1] = it end end
        return UF.Rows.page(parent, area, items, { key = key, preview = preview })
    end
end
pageOf("screen", nil, "bars", "chat")
pageOf("quests", questPreview, "quests")
pageOf("combat", nil, "nameplates", "dot", "macros")
pageOf("bags", nil, "loot", "gear")
pageOf("game", nil, "controller", "camera", "tools")

# Offline test for the addon: compiles every file, loads them against a stub of the game, and exercises detection,
# the first-run prompt, the default binds, the options window and its D-pad buttons.
# Run: python3 tools/smoke_test.py   (needs: pip install lupa). It cannot test what only the real game does:
# where the cursor lands, how the windows look, and whether Forever has every function the addon uses.
import sys, os
# lupa must be installed: pip install lupa (tools/setup-research.sh does this in a private folder)
import lupa
from lupa import LuaRuntime

ADDON = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Ubermoc-Forever")
toc = [l.strip() for l in open(ADDON + "/Ubermoc-Forever.toc") if l.strip() and not l.startswith("##")]

lua = LuaRuntime(unpack_returned_tuples=True)

# 1. syntax: compile every file
bad = 0
for f in toc:
    src = open(os.path.join(ADDON, f)).read()
    fn, err = lua.eval("function(s, n) local f, e = load(s, n); return f, e end")(src, f)
    if fn is None:
        print("SYNTAX ERROR", f, err); bad += 1
    else:
        print("syntax ok  ", f)
if bad:
    sys.exit(1)

# 2. smoke: run the addon against a stub game
stub = r'''
-- The game runs Lua 5.1: math.atan takes ONE number (a second is ignored) and math.atan2 is the two-argument arc tangent. This test runs
-- Lua 5.5, where it is the other way round, so the stub makes the maths library behave like the game's (the quest arrow's bearing was wrong
-- in the game for exactly this reason while every offline test passed).
do
    local realAtan = math.atan
    math.atan2 = function(y, x) return realAtan(y, x) end
    math.atan = function(y) return realAtan(y) end
end
local calls = { binds = {}, cvars = {}, saved = 0, popups = {}, hooks = {}, overrides = {} }
_G.__calls = calls
-- Strict like the game: every method of a stub frame must be called WITH the frame (frame:Method(), not frame.Method()). The game
-- raises an error when the frame is missing; a stub that ignores it lets a dot-call pass every test (that hid the X bag-item bug of
-- 1.3.155). isProxy is weak so frames can still be collected.
local isProxy = setmetatable({}, { __mode = "k" })
local function strict(name, fn)
    return function(s, ...)
        if not isProxy[s] then error("method '" .. tostring(name) .. "' called without its frame (a dot where a colon belongs): got " .. type(s), 2) end
        return fn(s, ...)
    end
end
local function proxy(name)
    local t = {}
    local mt = {}
    mt.__index = function(self, k)
        local v = mt.__raw(self, k)
        if type(v) == "function" then return strict(k, v) end
        return v
    end
    mt.__raw = function(self, k)
        -- Lowercase names are plain data fields in the game (picker.built, row.pad): unset means nil, not a method.
        if type(k) == "string" and k:match("^%l") then return nil end
        if k == "GetName" then return function() return name end end
        if k == "GetRect" then return function() return 100, 100, 50, 20 end end
        if k == "GetCenter" then return function() return 125, 110 end end
        if k == "GetEffectiveScale" then return function() return 1 end end
        -- child frames a template provides (win.Inset, win.CloseButton) are tables, not methods
        if k == "Inset" or k == "CloseButton" then local c = proxy(k); rawset(self, k, c); return c end
        if k == "GetStringWidth" then return function() return 40 end end
        if k == "GetTextWidth" then return function() return 60 end end
        if k == "Click" then return function(s) local sc = rawget(s, "__scripts"); if sc and sc.OnClick then sc.OnClick(s, "LeftButton", false) end end end
        if k == "GetText" then return function(s) return rawget(s, "__text") end end
        if k == "SetText" then return function(s, v) rawset(s, "__text", v); local o = rawget(s, "__owner"); if o then rawset(o, "__fstext", v) end end end
        if k == "IsEnabled" then return function() return true end end
        -- a frame is shown until it is hidden, like in the game
        if k == "IsShown" or k == "IsVisible" then return function(s) return rawget(s, "__hidden") ~= true end end
        -- Hide and Show run the frame's OnHide / OnShow, but only when the state really changes, as in the game
        if k == "Hide" then return function(s)
            if rawget(s, "__hidden") ~= true then
                rawset(s, "__hidden", true)
                local sc = rawget(s, "__scripts"); if sc and sc.OnHide then sc.OnHide(s) end
            end
        end end
        if k == "Show" then return function(s)
            if rawget(s, "__hidden") == true then
                rawset(s, "__hidden", nil)
                local sc = rawget(s, "__scripts"); if sc and sc.OnShow then sc.OnShow(s) end
            end
        end end
        if k == "SetShown" then return function(s, on) if on then s:Show() else s:Hide() end end end
        if k == "GetFrameLevel" then return function() return 1 end end
        if k == "GetVerticalScroll" or k == "GetVerticalScrollRange" or k == "GetTop" or k == "GetBottom" then return function() return 0 end end
        if k == "SetScript" then return function(s, ev, fn) rawset(s, "__scripts", rawget(s, "__scripts") or {}); s.__scripts[ev] = fn end end
        if k == "HookScript" then return function(s, ev, fn)      -- kept, so a test can run them: nothing here fires them by itself
            local h = rawget(s, "__hooks") or {}; rawset(s, "__hooks", h); h[ev] = h[ev] or {}; table.insert(h[ev], fn)
        end end
        if k == "SetAttribute" then return function(s, n, v) rawset(s, "__attr", rawget(s, "__attr") or {}); s.__attr[n] = v end end
        if k == "GetAttribute" then return function(s, n) local at = rawget(s, "__attr"); if at and at[n] ~= nil then return at[n] end return proxy("ret") end end
        if k == "RegisterEvent" then return function(s, e) rawset(s, "__events", rawget(s, "__events") or {}); s.__events[e] = true end end
        if k == "CreateFontString" or k == "CreateTexture" then return function(owner) local sub = proxy("sub"); rawset(sub, "__owner", owner); return sub end end
        if k == "SetFontString" then return function() end end
        -- word wrap is off unless the font string asks for it (claim C166), so the stub records what was asked for
        if k == "SetWordWrap" then return function(s, v) rawset(s, "__wrap", v) end end
        -- like the game: a texture or text with no point is never drawn, so the stub counts the points a region was given;
        -- SetAtlas, SetTexture and SetPoint answer nothing (the 1.3.146 arrow took "answers nothing" for "failed" and never drew)
        if k == "SetPoint" or k == "SetAllPoints" then return function(s) rawset(s, "__points", (rawget(s, "__points") or 0) + 1) end end
        if k == "SetBlendMode" then return function(s, v) rawset(s, "__blend", v) end end
        if k == "SetAlpha" then return function(s, v) rawset(s, "__alpha", v) end end
        -- SetAtlas answers nothing; GetAtlas reads back what was set, and nothing when the atlas is not in the client (as the game does)
        if k == "SetAtlas" then return function(s, v) if not rawget(_G, "__noAtlas") then rawset(s, "__art", v); rawset(s, "__atlas", v) end end end
        if k == "GetAtlas" then return function(s) return rawget(s, "__atlas") end end
        if k == "SetTexture" then return function(s, v) rawset(s, "__art", v); rawset(s, "__atlas", nil) end end
        return function() return proxy("ret") end
    end
    setmetatable(t, mt)
    isProxy[t] = true
    return t
end
local frames = {}
function CreateFrame(kind, name, parent, tmpl)
    local f = proxy(name or "anon")
    rawset(f, "__kind", kind)
    if name then _G[name] = f end
    frames[#frames + 1] = f
    return f
end
_G.__frames = frames
UIParent = proxy("UIParent")
GameMenuFrame = proxy("GameMenuFrame")
GameMenuFrame.InitButtons = function() end
GameMenuFrame.buttonPool = { EnumerateActive = function() return function() return nil end end }
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) calls.chat = (calls.chat or "") .. m .. "\n" end }
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function hooksecurefunc(obj, name, fn) calls.hooks[#calls.hooks + 1] = name end
C_Timer = { After = function(_, fn) calls.timers = (calls.timers or {}); table.insert(calls.timers, fn) end }
C_Texture = { GetAtlasInfo = function(n) return {} end }
C_GamePad = {
    GetActiveDeviceID = function() return 1 end,
    GetAllDeviceIDs = function() return { 1 } end,
    GetDeviceRawState = function(id) return { name = _G.__padname or "DualSense Wireless Controller", vendorID = 1356, productID = 3302 } end,
    GetDeviceMappedState = function() return { buttons = {} } end,
    ButtonIndexToBinding = function() return "PAD1" end,
}
UnitGUID = function() return "Player-1-ABC" end
InCombatLockdown = function() return false end
GetTime = function() return 0 end
GetCVar = function(n) return calls.cvars[n] or "0" end
SetCVar = function(n, v) calls.cvars[n] = v end
SetBinding = function(k, a) calls.binds[k] = a end
GetBindingKey = function() return nil end
GetBindingAction = function(k) return calls.binds[k] or "" end
GetNumBindings = function() return 4 end
GetBinding = function(i)
    -- the last one has no category at all, as some of the game's bindings really do (they belong to "Other")
    local t = { { "ACTIONBUTTON1", "ACTIONBAR" }, { "JUMP", "MOVEMENT" }, { "TOGGLEWORLDMAP", "INTERFACE" }, { "SOMEOTHER", nil } }
    return t[i][1], t[i][2]
end
SaveBindings = function() calls.saved = calls.saved + 1 end
GetCurrentBindingSet = function() return 2 end
SlashCmdList = {}
UISpecialFrames = {}
StaticPopupDialogs = {}
function StaticPopup_Show(which, a) calls.popups[#calls.popups + 1] = which .. ":" .. tostring(a) end
YES, NO = "Yes", "No"
CanAutoSetGamePadCursorControl = function() return true end
SetGamePadCursorControl = function() end
GetCursorPosition = function() return 100, 100 end
SetCursorPosition = function() end
SetOverrideBindingClick = function(owner, prio, key) calls.overrides[key] = true end
RegisterStateDriver = function(f, state, cond) calls.driver = state .. ':' .. cond end
ClearOverrideBindings = function() calls.overrides = {} end
PlaySound = function() end
SOUNDKIT = { IG_MAINMENU_OPTION = 1 }
HideUIPanel = function() end
GAMEMENU_OPTIONS = "Options"
-- the game's own button strings
KEY_PAD1_LTR = "|A:Gamepad_Ltr_A_64:24:24|a"
KEY_PAD1_SHP = "|A:Gamepad_Shp_Cross_64:24:24|a"
KEY_PAD1_REV = "|A:Gamepad_Rev_B_64:24:24|a"
KEY_PAD1 = "|A:Gamepad_Gen_1_64:24:24|a"
BINDING_NAME_JUMP = "Jump"
BINDING_HEADER_ACTIONBAR = "Action Bar 1"
BINDING_HEADER_MOVEMENT = "Movement"
BINDING_HEADER_INTERFACE = "Interface"
BINDING_HEADER_OTHER = "Other"
'''
lua.execute(stub)
ns = lua.eval("{}")
for f in toc:
    src = open(os.path.join(ADDON, f)).read()
    fn = lua.eval("function(s, n) return load(s, n) end")(src, f)
    try:
        fn("Ubermoc-Forever", ns)
    except Exception as e:
        print("LOAD ERROR", f, e); sys.exit(1)
print("all files load")

L = lua.eval
UF = L("UbermocForever")
fire = L("""function(frameEvent)
    for _, f in ipairs(__frames) do
        local ev = rawget(f, "__events")
        local sc = rawget(f, "__scripts")
        if ev and ev[frameEvent] and sc and sc.OnEvent then sc.OnEvent(f, frameEvent) end
    end
end""")
fire("PLAYER_LOGIN")
print("login ok; detected =", UF.detected, "| device =", UF.deviceName)
assert UF.detected == "ps5", "PS5 pad should be classified ps5"
print("glyph PAD1 on ps5:", UF.glyph("PAD1", "ps5"))
print("glyph PAD1 on switch:", UF.glyph("PAD1", "switch"))
print("glyph PAD1 on xbox:", UF.glyph("PAD1", "xbox"))

# run queued timers (prompt, checks)
L("""function() local t = __calls.timers or {}; __calls.timers = {}; for _, f in ipairs(t) do f() end end""")()
print("popups shown:", list(L("__calls.popups").values()))
ok = UF.applyDefaults("ps5")
print("applyDefaults standard ->", ok)
b = L("__calls.binds")
for k in ["PAD3", "PAD1", "SHIFT-PAD1", "CTRL-SHIFT-PAD4", "PADRSHOULDER", "PADLSHOULDER", "PADFORWARD", "PADBACK", "SHIFT-PADLSTICK", "PADLSTICK", "PADRSTICK"]:
    print("  ", k, "->", b[k])
c = L("__calls.cvars")
print("  modifiers:", c["GamePadEmulateShift"], c["GamePadEmulateCtrl"])
SYSTEM_BINDS = {
    "PADFORWARD": "CLICK UbermocForeverStart:LeftButton", "SHIFT-PADFORWARD": "OPENALLBAGS",
    "CTRL-PADFORWARD": "TOGGLEPROFESSIONBOOK", "CTRL-SHIFT-PADFORWARD": "TOGGLEGROUPFINDER",
    "PADBACK": "TOGGLEWORLDMAP", "SHIFT-PADBACK": "TOGGLECHARACTER0", "CTRL-PADBACK": "TOGGLESPELLBOOK", "CTRL-SHIFT-PADBACK": "TOGGLETALENTS",
}
for key, cmd in SYSTEM_BINDS.items():
    assert b[key] == cmd, "%s should be %s, is %s" % (key, cmd, b[key])
assert c["GamePadEmulateEsc"] == "NONE", "the game's own Escape button should be off so it cannot take the press"
print("  default: Start = stepped exit / game menu, panels on Start and Select with the modifiers: OK")
ok = UF.applyDefaults("steam")
for key, cmd in SYSTEM_BINDS.items():
    assert b[key] == cmd, "steam: %s should be %s, is %s" % (key, cmd, b[key])
print("applyDefaults steam ->", ok, "| shift/ctrl:", c["GamePadEmulateShift"], c["GamePadEmulateCtrl"], "| PADLSTICK:", b["PADLSTICK"], "| F6:", b["F6"], "| PADRSTICK:", b["PADRSTICK"], "| bar5 spill:", b["MULTIACTIONBAR4BUTTON1"])

# checks + options window + nav
UF.runChecks()
print("checks failed:", UF.checksFailed)
for ch in list(UF.checks.values()):
    if not ch.ok: print("   FAIL", ch.name, ch.detail)
UF.ToggleOptions(True)
print("options built; nav overrides taken:", sorted(list(L("__calls.overrides").keys())))
print("chat:", (L("__calls.chat") or "").strip()[:300])

# show the window the way the game would, then press the D-pad and bumpers
L("""function()
    local w = UbermocForeverOptions
    w:Hide(); w:Show()
end""")()
print("nav overrides after show:", sorted(list(L("__calls.overrides").keys())))
res = L("""function()
    local out = {}
    for _, key in ipairs({ "PADDDOWN", "PADDUP", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD3", "PAD4", "PAD2" }) do
        local b = _G["UbermocForeverNav_" .. key]
        local ok, err = pcall(b.__scripts.OnClick, b, "LeftButton", true)
        out[#out + 1] = key .. "=" .. tostring(ok) .. (ok and "" or (" " .. tostring(err)))
    end
    return table.concat(out, "; ")
end""")()
print("nav presses:", res)
L("""function() local w = UbermocForeverOptions; w:Hide() end""")()
print("overrides after hide:", len(list(L("__calls.overrides").keys())))

print("combat driver registered:", L("__calls.driver"))
assert L("__calls.driver") == "combat:[combat] 1; 0", "the secure combat driver must be registered"
print("Nav owner frame exists:", L("UbermocForeverNavOwner") is not None)
print("device name shown on options header:", "yes" if L("UbermocForever").deviceName else "no")
print("ALL CHECKS PASSED")

# open the action picker the way a click on a Change button does, choose an action, and check the bind changed
res = L("""function()
    local clicked
    for _, f in ipairs(__frames) do
        local sc = rawget(f, "__scripts")
        if sc and sc.OnClick and rawget(f, "__text") == "Change" then clicked = f; break end
    end
    if not clicked then return "no Change button found" end
    clicked.__scripts.OnClick(clicked)
    -- the picker's action buttons are the ones that now exist with text from the binding list
    local chose
    for _, f in ipairs(__frames) do
        local sc = rawget(f, "__scripts")
        if sc and sc.OnClick and rawget(f, "__fstext") == "Jump" then chose = f; break end
    end
    if not chose then return "picker built no Jump button" end
    chose.__scripts.OnClick(chose)
    return "picked: PAD3 now " .. tostring(__calls.binds["PAD3"]) .. " / SHIFT-PAD3 now " .. tostring(__calls.binds["SHIFT-PAD3"])
end""")()
print("picker:", res)
assert "JUMP" in res, res
print("PICKER OK")

# ---- navigation: the D-pad moves a highlight, A presses it, B / X / Y do what the legend says ----
nav = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    w:Hide(); w:Show()
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    local function where()
        local f = UF.Nav.focus
        if not f then return "none" end
        if f.navRow then return f.navRow.pad end
        return "other"
    end
    for i = 1, 4 do if UF.optionsLayer() ~= 1 then press("PADLSHOULDER") end end   -- the bumpers: back to the first layer
    press("PADLSHOULDER"); local wrapL = UF.optionsLayer()          -- left on the first hold goes to the last
    press("PADRSHOULDER"); local wrapR = UF.optionsLayer()          -- right on the last hold goes to the first
    assert(wrapL == 4 and wrapR == 1, "bumpers should wrap: " .. wrapL .. "," .. wrapR)
    local out = { where() }
    for i = 1, 40 do press("PADDDOWN"); out[#out + 1] = where() end
    local walk = table.concat(out, ",")

    -- back up to the third row, then A on it, then B
    for i = 1, 60 do press("PADDUP") end
    local top = where()
    press("PADDDOWN"); press("PADDDOWN"); press("PADDDOWN"); press("PADDDOWN")      -- header, cinematic row, layers, first row ... settle on a list row
    local row = where()
    press("PAD1")                                                  -- A on a row opens the picker
    local inPicker = (UF.Nav.focus ~= nil) and (UF.Nav.focus.navRow == nil) and (UF.Nav.focus.navScroll ~= nil)
    press("PAD2")                                                  -- B closes it
    local back = where()
    local pad = back
    __calls.binds[pad] = "ACTIONBUTTON1"
    press("PAD3")                                                  -- X clears the highlighted row
    local cleared = tostring(__calls.binds[pad])
    __calls.popups = {}
    press("PAD4")                                                  -- Y asks to reset
    local asked = tostring(__calls.popups[1])
    return walk .. "|" .. top .. "|" .. row .. "|" .. tostring(inPicker) .. "|" .. back .. "|" .. cleared .. "|" .. asked
end""")()
walk, top, row, in_picker, back, cleared, asked = str(nav).split("|")
seq = walk.split(",")
order = list(L("UbermocForever.PAD_ORDER").values())
print("highlight walk:", ",".join(seq[:12]), "...", seq[-1])
first_other = seq.index("other")
assert all(x == "other" for x in seq[first_other:]), "highlight must stay on the bottom row once it is there, not jump back"
lst = seq[:first_other]
idx = [order.index(x) for x in lst]
assert idx == sorted(idx) and len(set(idx)) == len(idx), "rows must be visited in order, once each: %s" % lst
assert lst[0] == order[0], "highlight should start on the first row"
print("rows visited in order, no jump to the top: OK  (%d rows)" % len(lst))
assert in_picker == "true", "A on a row should open the picker and move the highlight into it"
assert back == row, "B should close the picker and return to the same row (%s vs %s)" % (back, row)
assert cleared == "nil", "X should clear the highlighted row's bind"
assert asked.startswith("UBERMOCFOREVER_RESET"), "Y should ask to reset"
print("A opens the picker, B returns to the row, X clears it, Y asks to reset: OK")

# the first-run question and the reset question take A and B too
pop = L("""function()
    local UF = UbermocForever
    local yes, no = { clicked = false }, { clicked = false }
    local dialog = {
        GetButton1 = function() return { IsEnabled = function() return true end, Click = function() yes.clicked = true end } end,
        GetButton2 = function() return { IsShown = function() return true end, Click = function() no.clicked = true end } end,
    }
    StaticPopupDialogs["UBERMOCFOREVER_DEFAULTS"].OnShow(dialog)
    local a = _G["UbermocForeverNav_PAD1"]; a.__scripts.OnClick(a, "LeftButton", true); a.__scripts.OnClick(a, "LeftButton", false)
    local b = _G["UbermocForeverNav_PAD2"]; b.__scripts.OnClick(b, "LeftButton", true); b.__scripts.OnClick(b, "LeftButton", false)
    StaticPopupDialogs["UBERMOCFOREVER_DEFAULTS"].OnHide(dialog)
    return tostring(yes.clicked) .. "," .. tostring(no.clicked)
end""")()
assert str(pop) == "true,true", pop
print("question window: A = Yes, B = No: OK")
L("""function() local w = UbermocForeverOptions; w:Hide() end""")()
print("overrides after the window closes:", len(list(L("__calls.overrides").keys())))
assert len(list(L("__calls.overrides").keys())) == 0
print("NAVIGATION OK")

# the controller button always shows a short name, so its label can never spill out of the button
L("""function() local UF = UbermocForever; UF.DB().layout = "steam"; UF.RefreshOptions() end""")()
label = L("UbermocForeverOptions.controllerBtn.__text")
assert label == "Steam Deck", label
width = L("UbermocForeverOptions.controllerBtn.__width") or 0
L("""function() local UF = UbermocForever; UF.DB().layout = "auto"; UF.RefreshOptions() end""")()
assert L("UbermocForeverOptions.controllerBtn.__text") == "Auto"
print("controller button label stays short ('%s'): OK" % label)


# ---- the category list: every category starts closed, one open at a time; Exit is the game's own Escape ----
acc = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    w:Hide(); w:Show()
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    local function flush() local t = __calls.timers or {}; __calls.timers = {}; for _, f in ipairs(t) do f() end end
    local names = { ACTIONBUTTON1 = true, Jump = true, TOGGLEWORLDMAP = true }
    local function shownItems()
        local n, which = 0, ""
        for _, f in ipairs(__frames) do
            local x = rawget(f, "__fstext")
            -- only the picker's own lines (they carry .label); the window's rows show the same names
            if x and names[x] and rawget(f, "label") and rawget(f, "__hidden") ~= true then n = n + 1; which = which .. x end
        end
        return n, which
    end
    for i = 1, 4 do if UF.optionsLayer() ~= 1 then press("PADLSHOULDER") end end   -- first layer
    press("PAD1")                                      -- A on the first row opens the picker (it is for PAD3)
    local closed = shownItems()
    press("PADDDOWN"); press("PAD1"); flush()          -- Exit -> first category, open it
    local open1 = shownItems()
    press("PADDDOWN"); press("PADDDOWN"); press("PAD1"); flush()   -- its item, the second category, open it
    local open2, which2 = shownItems()
    press("PAD1"); flush()                             -- again: closes
    local closedAgain = shownItems()

    -- Exit: pick it for the button the picker is open for (layer 1, button PAD3)
    press("PADDDOWN"); press("PADDDOWN")               -- ... down to the third category header, then
    for i = 1, 6 do press("PADDUP") end                -- back up to Exit (it stops at the top: Cancel)
    press("PADDDOWN")
    local onExit = UF.Nav.focus and UF.Nav.focus.label and rawget(UF.Nav.focus.label, "__text") or "?"
    press("PAD1")
    local esc = tostring(GetBindingAction("PAD3"))
    local function rowTextFor(pad)
        local t
        for _, f in ipairs(__frames) do
            if rawget(f, "pad") == pad and rawget(f, "glyph") and rawget(f, "__fstext") then t = rawget(f, "__fstext") end
        end
        return tostring(t)
    end
    local rowText = rowTextFor("PAD3")
    -- binding something to that layer takes Escape away on that layer only: the button stays the game's Escape button
    UF.setBind("PAD3", "JUMP")
    UF.RefreshOptions()
    local escAfter = tostring(__calls.cvars.GamePadEmulateEsc)
    local boundText = rowTextFor("PAD3")
    -- on a layer where it has no bind, the same button reads Exit
    UF.setBind("CTRL-PAD3", nil)
    press("PADRSHOULDER"); press("PADRSHOULDER")        -- third layer
    local otherLayer = rowTextFor("PAD3")
    -- X on an Exit row turns the game's Escape button off
    UF.Nav.ClearFocus()
    for _, r in ipairs(UF.__rows or {}) do end
    for _, f in ipairs(__frames) do
        if rawget(f, "pad") == "PAD3" and rawget(f, "glyph") then UF.Nav.SetFocus(f.btn) end
    end
    press("PAD3")
    local escOff = tostring(__calls.cvars.GamePadEmulateEsc)
    local offText = rowTextFor("PAD3")
    return table.concat({ closed, open1, open2, which2, closedAgain, onExit, esc, rowText, escAfter, boundText, otherLayer, escOff, offText }, "\t")
end""")()
closed, open1, open2, which2, closed_again, on_exit, esc, row_text, esc_after, bound_text, other_layer, esc_off, off_text = str(acc).split("\t")
assert (closed, open1, open2, closed_again) == ("0", "1", "1", "0"), "categories: closed, then one open, then the other (one at a time), then closed: %s" % acc
assert which2 == "Jump", "the second category's action should be showing, not the first's: %s" % which2
print("categories start closed and open one at a time: OK")
assert esc == "CLICK UbermocForeverStart:LeftButton", "choosing Exit should bind the stepped Start button: %s" % esc
assert row_text == "Exit / game menu (Start)", "the row should read Exit / game menu (Start): %s" % row_text
assert bound_text == "Jump", "a bind replaces it on that layer: %s" % bound_text
assert other_layer.startswith("|cffa0a0a0Not bound"), "another layer with no bind reads Not bound: %s" % other_layer
print("Exit: choosing it again after clearing binds the stepped Start button: OK")

# friendlier names for binds that would show as a code
names = L("""function() local UF = UbermocForever; return UF.actionName("CLICK UbermocMenu:LeftButton") .. "|" .. UF.actionName("CLICK SomeAddonButton:LeftButton") end""")()
assert str(names) == "Exit / game menu (Start)|Press: SomeAddonButton", names
print("code-like binds get plain names: OK")

# Default binds: Undo brings back what was there, and setting the defaults twice does not lose it
r = L("""function()
    local UF = UbermocForever
    local d = UF.DB()
    d.bindBackup = nil
    local realGuid = UnitGUID
    UnitGUID = function() return "Player-1" end
    UF.applyDefaults("standard"); d.bindBackup = nil
    SetBinding("PAD1", "JUMP"); SetBinding("CTRL-PAD4", nil)
    __calls.cvars.GamePadEmulateShift = "PADPADDLE1"
    local out = {}
    UF.applyDefaults("standard"); out[#out + 1] = tostring(GetBindingAction("PAD1"))
    UF.applyDefaults("standard"); out[#out + 1] = tostring(UF.canUndoDefaults())
    UF.undoDefaults(); out[#out + 1] = tostring(GetBindingAction("PAD1")) .. tostring(__calls.cvars.GamePadEmulateShift) .. tostring(UF.canUndoDefaults())
    local a = GetBindingAction("CTRL-PAD4"); out[#out + 1] = (a == nil or a == "") and "empty" or a
    UnitGUID = realGuid
    return table.concat(out, ",")
end""")()
assert str(r) == "ACTIONBUTTON2,true,JUMPPADPADDLE1false,empty", r
print("Default binds: Undo brings your own back, also after setting the defaults twice: OK")

# Steam Controller: the Xbox layout set by mistake is offered a repair once, lost modifiers come back, and no controller means no defaults
r = L("""function()
    local UF = UbermocForever
    local d, cv = UF.DB(), __calls.cvars
    local realGuid, realPad, realShow, realLock, layout = UnitGUID, C_GamePad, StaticPopup_Show, InCombatLockdown, d.layout
    UnitGUID = function() return "Player-steam" end
    InCombatLockdown = function() return false end
    local ids, asked, out = { 1 }, {}, {}
    StaticPopup_Show = function(n) asked[#asked + 1] = n end
    C_GamePad = { GetActiveDeviceID = function() return nil end, GetAllDeviceIDs = function() return ids end,
                  GetDeviceRawState = function() return { name = "Steam Controller", vendorID = 10462, productID = 4866 } end }
    d.layout = "auto"
    -- not listed yet: refused, nothing changes
    ids = {}; cv.GamePadEmulateShift = "PADLTRIGGER"; cv.GamePadEmulateCtrl = "PADLSHOULDER"
    out[#out + 1] = tostring(UF.applyDefaults()) .. cv.GamePadEmulateCtrl .. tostring(d.applied["Player-steam"])
    -- listed by the time Yes is pressed: the Steam layout
    ids = { 1 }
    out[#out + 1] = tostring(UF.applyDefaults()) .. cv.GamePadEmulateShift .. cv.GamePadEmulateCtrl .. d.applied["Player-steam"]
    -- right already: quiet
    UF.checkModifiers(); out[#out + 1] = "asked" .. #asked
    -- a new install: the binds are there, the modifiers are the game's own again
    cv.GamePadEmulateShift = "PADLTRIGGER"; cv.GamePadEmulateCtrl = "PADLSHOULDER"
    UF.checkModifiers(); out[#out + 1] = cv.GamePadEmulateShift .. cv.GamePadEmulateCtrl .. #asked
    -- the player's own choice of another button is left alone
    cv.GamePadEmulateShift = "PADPADDLE2"; cv.GamePadEmulateCtrl = "PADPADDLE4"
    UF.checkModifiers(); out[#out + 1] = cv.GamePadEmulateShift .. cv.GamePadEmulateCtrl
    -- the author's state: the Xbox layout on a Steam Controller. Asked once, not changed until Yes
    UF.applyDefaults("xbox"); UF.checkModifiers(); UF.checkModifiers()
    out[#out + 1] = table.concat(asked, "+") .. cv.GamePadEmulateShift
    StaticPopupDialogs.UBERMOCFOREVER_STEAMFIX.OnAccept()
    out[#out + 1] = cv.GamePadEmulateShift .. cv.GamePadEmulateCtrl .. GetBindingAction("SHIFT-PAD1")
    d.applied["Player-steam"] = nil; d.bindBackup = nil
    -- the settings are shared by the account: another character set the Xbox layout, this one never set any and said No to the defaults
    UnitGUID = function() return "Player-other" end
    UF.applyDefaults("xbox")
    UnitGUID = function() return "Player-steam" end
    d.declined["Player-steam"] = true
    out[#out + 1] = tostring(d.applied["Player-steam"]) .. tostring(UF.steamModifierState())
    StaticPopupDialogs.UBERMOCFOREVER_STEAMFIX.OnAccept()
    out[#out + 1] = cv.GamePadEmulateShift .. cv.GamePadEmulateCtrl .. d.applied["Player-steam"] .. tostring(UF.steamModifierState())
    -- the game's own modifiers on a character that never set defaults are not ours to call wrong
    d.applied["Player-steam"] = nil; cv.GamePadEmulateShift = "PADLTRIGGER"; cv.GamePadEmulateCtrl = "PADLSHOULDER"
    out[#out + 1] = tostring(UF.steamModifierState())
    d.applied["Player-steam"] = nil; d.applied["Player-other"] = nil; d.declined["Player-steam"] = nil; d.bindBackup = nil; d.layout = layout
    UnitGUID, C_GamePad, StaticPopup_Show, InCombatLockdown = realGuid, realPad, realShow, realLock
    UF.detect()
    return table.concat(out, ",")
end""")()
assert str(r) == ("falsePADLSHOULDERnil,truePADPADDLE1PADPADDLE3steam,asked0,PADPADDLE1PADPADDLE30,PADPADDLE2PADPADDLE4,"
                  "UBERMOCFOREVER_STEAMFIXPADLTRIGGER,PADPADDLE1PADPADDLE3MULTIACTIONBAR1BUTTON2,"
                  "nilwrong,PADPADDLE1PADPADDLE3steamnil,nil"), r
print("Steam Controller: wrong layout is offered a repair once, lost R4 / R5 come back, own choice kept, no controller sets nothing, another character's layout is seen: OK")

# ---- a binding with no category goes under "Other"; a failure building the list is reported, not silent ----
other = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    w:Hide(); w:Show()
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    press("PAD1")                                             -- open the picker
    local header
    for _, f in ipairs(__frames) do
        if rawget(f, "label") and rawget(f, "__fstext") == "Other" then header = f end
    end
    if not header then return "no Other category" end
    header:Click()                                            -- open it
    local shown = false
    for _, f in ipairs(__frames) do
        if rawget(f, "label") and rawget(f, "__fstext") == "SOMEOTHER" and rawget(f, "__hidden") ~= true then shown = true end
    end
    return "other:" .. tostring(shown)
end""")()
assert str(other) == "other:true", other
print("a binding with no category shows under Other: OK")

failed = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    w:Hide(); w:Show()
    __calls.chat = ""
    -- a fresh picker whose list cannot be read: it must still open, still offer Exit, and say why
    local realGet = GetBinding
    GetBinding = function() error("boom") end
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    for _, f in ipairs(__frames) do
        -- find the picker (it carries .navRows) and forget what it built
        if rawget(f, "navRows") then f.built = false; f.groups = nil end
    end
    press("PAD1")
    GetBinding = realGet
    local focus = UF.Nav.focus
    local onExit = focus and focus.label and rawget(focus.label, "__text") == "Exit / game menu (Start)"
    return tostring(onExit) .. "|" .. tostring(string.find(__calls.chat or "", "could not be read", 1, true) ~= nil)
end""")()
assert str(failed) == "true|true", failed
print("a list that cannot be read is reported and Exit still works: OK")

# Start: close what is open and clear the target first, then the game menu, then close the menu
r = L("""function()
    local out = {}
    local gm = GameMenuFrame
    gm.__shown = false
    gm.IsShown = function(self) return self.__shown end
    ShowUIPanel = function(f) f.__shown = true end
    HideUIPanel = function(f) f.__shown = false end
    UnitExists = function() return __target end
    UnitCastingInfo = function() return nil end
    UnitChannelInfo = function() return nil end
    local UF = UbermocForever
    __target = true
    out[#out + 1] = UF.startPressed()                 -- target set: clear
    __target = false
    out[#out + 1] = UF.startPressed()                 -- nothing left: open the game menu
    out[#out + 1] = tostring(gm.__shown)
    out[#out + 1] = UF.startPressed()                 -- menu up: close it
    out[#out + 1] = tostring(gm.__shown)
    return table.concat(out, ",")
end""")()
assert str(r) == "clear,menu,true,hide,false", r
print("Start: clears the target, then opens the game menu, then closes it: OK")
# Combat rule: the window will not open in combat, and the buttons are taken again when combat ends
r = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    w:Hide()
    local real = InCombatLockdown
    InCombatLockdown = function() return true end
    __calls.chat = ""
    UF.ToggleOptions(true)
    local openedInCombat = w:IsShown()
    local said = string.find(__calls.chat or "", "in combat", 1, true) ~= nil
    InCombatLockdown = real
    UF.ToggleOptions(true)
    local openedAfter = w:IsShown()
    w:Hide()
    return tostring(openedInCombat) .. "," .. tostring(said) .. "," .. tostring(openedAfter)
end""")()
assert str(r) == "false,true,true", r
print("Combat: the window refuses to open in combat and opens again after: OK")
# Moving around the game's own windows
r = L("""function()
    local G = UbermocForever.GameNav
    local function n(x, y) return { cx = x, cy = y } end
    local cur = n(100, 100)
    local right, below, farRight, up = n(160, 100), n(100, 60), n(300, 100), n(100, 140)
    local out = {}
    out[#out + 1] = tostring(G.pick({ right, below, farRight, up }, cur, "RIGHT") == right)
    out[#out + 1] = tostring(G.pick({ right, below, farRight, up }, cur, "DOWN") == below)
    out[#out + 1] = tostring(G.pick({ right, below, farRight, up }, cur, "UP") == up)
    out[#out + 1] = tostring(G.pick({ below }, cur, "UP") == nil)
    -- straight ahead beats a slightly nearer one off to the side
    local side, ahead = n(130, 140), n(100, 170)
    out[#out + 1] = tostring(G.pick({ side, ahead }, cur, "UP") == ahead)
    out[#out + 1] = tostring(G.stepTab(4, 4, 1)) .. tostring(G.stepTab(4, 1, -1)) .. tostring(G.stepTab(4, 2, 1))
    out[#out + 1] = tostring(G.nearest({ right, farRight }, 200, 100) == right)
    -- one update with nothing open does nothing, and with a window open it does not fail
    G.update()
    ContainerFrame1 = CreateFrame("Frame", "ContainerFrame1", UIParent)
    G.update()
    local active = tostring(G.active())
    ContainerFrame1:Hide()
    G.update()
    out[#out + 1] = active .. tostring(G.active())
    return table.concat(out, ",")
end""")()
assert str(r) == "true,true,true,true,true,143,true,truefalse".replace(" ", ""), r
print("Game windows: highlight picks the right neighbour, tabs wrap, a window turns it on and off: OK")
# The Y menu on a bag item
r = L("""function()
    local UF = UbermocForever
    local out = {}
    local btn = CreateFrame("Button", "FakeItem", UIParent)
    btn.GetBagID = function() return 0 end
    btn.GetID = function() return 3 end
    C_Container = nil
    out[#out + 1] = tostring(UF.ItemMenu.open(btn))            -- no item information: says so, does not open
    C_Container = { GetContainerItemInfo = function() return { hyperlink = "|cff|Hitem:1|h[Sword]|h|r" } end,
                    SortBags = function() end, PickupContainerItem = function() end }
    out[#out + 1] = tostring(UF.ItemMenu.open(btn))
    out[#out + 1] = tostring(UF.ItemMenu.isOpen())
    local wins = UF.GameNav.windows()
    out[#out + 1] = tostring(#wins) .. tostring(wins[1] == UbermocForeverItemMenu)
    UbermocForeverItemMenu:Hide()
    out[#out + 1] = tostring(UF.ItemMenu.isOpen())
    return table.concat(out, ",")
end""")()
assert str(r) == "false,true,true,1true,false", r
print("Y menu: opens on a bag item, becomes the top window, closes: OK")
# Placing a spell, and closing the window the highlight is in
r = L("""function()
    local G = UbermocForever.GameNav
    local out = {}
    local a = { GetParent = function() return nil end }
    local b = { GetParent = function() return a end }
    out[#out + 1] = tostring(G.inside(b, a)) .. tostring(G.inside(a, b))
    G.beginPlace(b)
    out[#out + 1] = tostring(G.placing ~= nil)
    G.endPlace(true)
    out[#out + 1] = tostring(G.placing == nil) .. tostring(G.restore == b)
    G.restore = nil
    G.update()
    return table.concat(out, ",")
end""")()
assert str(r) == "truefalse,true,truetrue", r
print("Placing a spell: begins and ends cleanly: OK")
# Side tabs are plain frames (no Click): found by their parts, selected one read from SelectedTexture
r = L("""function()
    local G = UbermocForever.GameNav
    local pressed = {}
    local function tab(i, selected)
        local t = { SelectedTexture = { IsShown = function() return selected end }, TabGlow = {},
                    IsShown = function() return true end, GetTop = function() return 500 - i * 40 end,
                    GetScript = function(_, n) if n == "OnMouseUp" then return function(self) pressed[#pressed + 1] = i end end end }
        return t
    end
    local tabs = { tab(1, false), tab(2, true), tab(3, false) }
    local win = { IsShown = function() return true end, GetChildren = function() return tabs[1], tabs[2], tabs[3] end }
    local groups = G.groupsFor(win)
    return #groups .. "," .. (groups[1] and #groups[1].buttons or 0) .. "," .. (groups[1] and groups[1].cur or 0)
end""")()
assert str(r) == "1,3,2", r
print("Side tabs that are plain frames are found, with the chosen one: OK")
# The triggers are only claimed where they have something to do (the legend must agree): stacked side tabs, or a list
# under the highlight. With neither they stay the player's own bind -- a spell on the right trigger (stealth, say)
# could not be cast while any window was open, because a key this mod claims never reaches the action bar.
# FAKE(C5): the stub scroll frame stands for the game's scroll list, which is a frame answering
# IsObjectType("ScrollFrame") with GetVerticalScrollRange (SmartNavigation.lua:1100-1102). The other stubs are plain
# frames and buttons with the methods our scan reads.
r = L("""function()
    local G, UF = UbermocForever.GameNav, UbermocForever
    local out = {}
    local savedWins = G.windows
    local stash = {}
    for i = #UF.Nav._stack, 1, -1 do stash[#stash + 1] = table.remove(UF.Nav._stack, i) end
    local savedUpdate = UF.Nav.Update
    local updates = 0
    UF.Nav.Update = function() updates = updates + 1 end
    local function node(name, kind, parent, cx, cy)
        return { GetName = function() return name end, IsShown = function() return true end,
                 IsObjectType = function(_, t) return t == kind end, IsMouseEnabled = function() return true end,
                 IsVisible = function() return true end,
                 GetCenter = function() return cx, cy end, GetWidth = function() return 32 end,
                 GetTop = function() return cy + 16 end, GetHeight = function() return 32 end, GetEffectiveScale = function() return 1 end,
                 GetChildren = function() return end, GetParent = function() return parent end,
                 Click = function() end, GetScript = function() return nil end }
    end
    local function claim()
        local m = G.entryMaps()          -- the map as Nav holds it now
        return tostring(G.triggersUsable()) .. ":" .. (m.PADRTRIGGER and "taken" or "free")
    end
    -- 1. a window with one plain button: nothing stacked and nothing to scroll, so nothing is taken
    local win = node("SomeFrame", "Frame", nil, 100, 100)
    local b = node("SomeFrameButton", "Button", win, 100, 100)
    win.GetChildren = function() return b end
    G.windows = function() return { win } end
    G.update()
    out[#out + 1] = tostring(G.active()) .. "," .. tostring(G.focusFrame() == b) .. "," .. claim()
    -- 2. the same kind of button inside a scroll frame: the triggers scroll it
    local win2 = node("OtherFrame", "Frame", nil, 200, 200)
    local sc = node("OtherFrameScroll", "ScrollFrame", win2, 200, 200)
    sc.GetVerticalScrollRange = function() return 300 end
    local b2 = node("OtherFrameRow", "Button", sc, 200, 200)
    win2.GetChildren = function() return sc end
    sc.GetChildren = function() return b2 end
    G.windows = function() return { win2 } end
    G.update()
    out[#out + 1] = claim()
    -- 3. stacked side tabs with nothing to scroll: the bumpers have them, the triggers stay the player's
    local win3 = node("ThirdFrame", "Frame", nil, 300, 300)
    local tabs = {}
    for i = 1, 3 do
        local t = node("ThirdTab" .. i, "Frame", win3, 300, 500 - i * 40)
        t.SelectedTexture = { IsShown = function() return i == 2 end }
        t.TabGlow = {}
        t.GetScript = function(_, n) if n == "OnMouseUp" then return function() end end end
        tabs[i] = t
    end
    win3.GetChildren = function() return tabs[1], tabs[2], tabs[3] end
    b2.IsVisible = function() return false end      -- its window is gone
    G.windows = function() return { win3 } end
    G.update()
    out[#out + 1] = claim()
    -- 3b. tabs across the top as well: now the triggers have the side ones
    local top = {}
    for i = 1, 2 do top[i] = node("ThirdTop" .. i, "Button", win3, 200 + i * 60, 520) end
    win3.Tabs = top
    UF.GameNav.forgetTabs(); G.update()
    out[#out + 1] = claim()
    -- the triggers press the row at the bottom, the bumpers the side ones; without side ones the bumpers have the upper row, and one row is on both
    local hit = {}
    local function press(key) UF.GameNav.forgetTabs(); G.entryMaps()[key]() end
    for i, x in ipairs(top) do x.Click = function() hit[#hit + 1] = "top" .. i end end
    for i, x in ipairs(tabs) do x.GetScript = function(_, n) if n == "OnMouseUp" then return function() hit[#hit + 1] = "side" .. i end end end end
    press("PADRTRIGGER"); press("PADRSHOULDER"); press("PADLSHOULDER")
    local low = {}
    for i = 1, 2 do low[i] = node("ThirdLow" .. i, "Button", win3, 200 + i * 60, 20); low[i].Click = function() hit[#hit + 1] = "low" .. i end end
    local inner = node("ThirdInner", "Frame", win3, 300, 300); inner.Tabs = top; win3.Tabs = low
    win3.GetChildren = function() return tabs[1], tabs[2], tabs[3], inner end
    press("PADRTRIGGER"); press("PADRSHOULDER")
    win3.GetChildren = function() return inner, tabs[1] end; press("PADRTRIGGER"); press("PADRSHOULDER")
    inner.Tabs = nil; press("PADRTRIGGER"); press("PADRSHOULDER")
    out[#out + 1] = table.concat(hit, ","); win3.Tabs = nil; UF.GameNav.forgetTabs()
    -- 4. back to a window with nothing to do: the triggers are given back, and the entry's map is rebuilt only when
    -- the claim changes (2 changes so far: taken at 2, given back here)
    G.windows = function() return { win } end
    G.update()
    out[#out + 1] = claim() .. "," .. tostring(updates)
    UF.Nav.Update = savedUpdate
    G.windows = savedWins
    G.update()                 -- nothing open: the entry is released
    for i = #stash, 1, -1 do UF.Nav._stack[#UF.Nav._stack + 1] = stash[i] end
    return table.concat(out, "|")
end""")()
assert str(r) == "true,true,false:free|true:taken|false:free|true:taken|top2,side3,side1,low2,side3,low2,top2,low2,low2|false:free,4", r
print("The triggers are only claimed when they have something to do, and given back when they have nothing: OK")
# A list longer than its window: the D-pad goes through it row by row and the list moves along, before the button below it (1.4.99)
r = L("""function()
    local G, UF = UbermocForever.GameNav, UbermocForever
    local out, savedWins, scroll = {}, G.windows, 0
    local function node(kind, parent, cx, cy, w, h)
        return { GetName = function() end, IsShown = function() return true end, IsVisible = function() return true end,
                 IsObjectType = function(_, t) return t == kind end, IsMouseEnabled = function() return true end,
                 GetCenter = function() return cx, type(cy) == "function" and cy() or cy end, GetWidth = function() return w end, GetHeight = function() return h end,
                 GetTop = function() return (type(cy) == "function" and cy() or cy) + h / 2 end, GetBottom = function() return (type(cy) == "function" and cy() or cy) - h / 2 end,
                 GetEffectiveScale = function() return 1 end, GetChildren = function() end, GetParent = function() return parent end, Click = function() end, GetScript = function() end }
    end
    local win = node("Frame", nil, 200, 200, 400, 400)
    local sc = node("ScrollFrame", win, 200, 250, 200, 100)              -- shows 5 of 12 rows of 20
    sc.GetVerticalScrollRange = function() return 140 end; sc.GetVerticalScroll = function() return scroll end; sc.SetVerticalScroll = function(_, v) scroll = v end
    local rows, below = {}, node("Button", win, 200, 150, 200, 20)
    for i = 1, 12 do rows[i] = node("Button", sc, 200, function() return 310 - i * 20 + scroll end, 200, 20) end
    sc.GetChildren = function() return table.unpack(rows) end
    win.GetChildren = function() return sc, below end
    G.windows = function() return { win } end
    G.update(); G.testFocus(rows[1]); out[1] = scroll .. ""
    local function at() local f = G.focusFrame(); if f == below then return "below" end for i, x in ipairs(rows) do if x == f then return i .. "" end end return "?" end
    local seen, first = {}, nil
    for _ = 1, 12 do G.testMove("DOWN"); seen[#seen + 1] = at(); if scroll > 0 and not first then first = at() end end
    out[#out + 1] = table.concat(seen, " ") .. "@" .. scroll
    seen = {}; for _ = 1, 12 do G.testMove("UP"); seen[#seen + 1] = at() end
    out[#out + 1] = table.concat(seen, " ") .. "@" .. scroll
    -- a text that scrolls, with nothing more to pick in it: straight on to the button, and the text stays where it was
    sc.GetChildren = function() return rows[1] end
    G.testFocus(rows[1]); scroll = 0; G.testMove("DOWN"); out[#out + 1] = at() .. "@" .. scroll
    G.windows = savedWins; G.update()
    return table.concat(out, "|")
end""")()
assert str(r).replace(".0", "") == "0|2 3 4 5 6 7 8 9 10 11 12 below@140|12 11 10 9 8 7 6 5 4 3 2 1@0|below@0", r
print("A long list: the D-pad goes row by row and the list moves along, then on to what is below it: OK")
# X on a bag item: the game's own right click is a protected action on the game's button, and a button stored by
# our code is refused by the secure click (C141), so X goes through the string actions instead. 1.3.152: X is the
# game's right click on EVERY item in a slot - the item's own use for a recipe, a hearthstone, a poison or an armor
# kit (C138, C140), and the equip of an equippable item such as a bag - and it still sells at a vendor through the
# button name (C145). The legend says what X does. 1.3.154: the use runs as the game's /use macro (C157, C158, C153),
# the route the user confirmed working in the game.
# FAKE(C146): the stub stands for C_Container.GetContainerItemInfo returning the ContainerItemInfo table with its
# itemID (ContainerDocumentation.lua:192-206 and 766-782). FAKE(C142): the class numbers are the game's
# (ItemConstantsDocumentation.lua:276-291). FAKE(C143): a poison is consumable subclass Other = 8 (same file:307-315).
# FAKE(C139): the stub tooltip line stands for a line read as lineData.leftText (TooltipDataHandler.lua:339-348).
# FAKE(C145): the vendor stands for MerchantFrame with selectedTab (ContainerFrame.lua:1543-1550).
r = L("""function()
    local G, M = UbermocForever.GameNav, UbermocForever.ItemMenu
    local classes = { [501] = { 9, 0 }, [502] = { 0, 1 }, [503] = { 8, 0 }, [504] = { 1, 11 }, [505] = { 0, 8 } }
    C_Item = {
        GetItemInfoInstant = function(id)
            local c = classes[id] or { 15, 0 }
            return id, "n", "l", (id == 504) and "INVTYPE_BAG" or "", 1, c[1], c[2]
        end,
        GetItemSpell = function(id) if id == 504 then return nil end return "Use: it" end,
    }
    local savedTip = C_TooltipInfo
    C_TooltipInfo = { GetItemByID = function(id)
        return { lines = { { leftText = "Name" }, { leftText = "Use: " .. ((id == 505) and "poisons the weapon" or "applies onto an item") } } }
    end }
    local at = { ["0 5"] = 501, ["0 6"] = 502, ["0 7"] = 503, ["0 8"] = 504, ["0 9"] = 505 }
    C_Container = { GetContainerItemInfo = function(bag, slot)
        local id = at[bag .. " " .. slot]
        return id and { itemID = id, hyperlink = "|cff|Hitem|h[x]|h|r", stackCount = 1 } or nil
    end }
    local g1, g2, g3 = {}, {}, {}
    local function act(a)
        if not a then return "none" end
        return a.type .. "|" .. tostring(a.item or a.macrotext)
    end
    local function slot(name, bag, id, slotName)
        local b = CreateFrame("Button", name, UIParent)
        -- strict like the game: GetName needs the button itself (called without it, it errors; that hid the 1.3.155 failure)
        b.GetName = function(self) assert(self == b, "GetName called without the button"); return name end
        b.GetBagID = function() return bag end
        b.GetID = function() return id end
        if slotName then b.slotName = slotName end
        return b
    end
    local recipe = slot("FakeRecipe", 0, 5)              -- a recipe (class 9): X uses it
    local gamepad = slot(nil, 0, 6, "BAG0SLOT")          -- a gamepad bag slot, no global name
    local kit = slot("FakeKit", 0, 7)                    -- an armor kit (class 8): X uses it like the game would
    local bagItem = slot("FakeBag", 0, 8)                -- a bag (class 1): the same action equips it
    local poison = slot("FakePoison", 0, 9)              -- a poison: consumable class 0, subclass Other 8
    local empty = slot("FakeEmpty", 0, 99)               -- an empty slot: no item to use
    g1[#g1 + 1] = act(M.rightClickAction(recipe))
    g1[#g1 + 1] = act(M.rightClickAction(gamepad))
    g1[#g1 + 1] = act(M.rightClickAction(kit))
    g1[#g1 + 1] = act(M.rightClickAction(bagItem))
    g1[#g1 + 1] = act(M.rightClickAction(poison))
    MerchantFrame = { IsShown = function() return true end, selectedTab = 1 }
    g2[#g2 + 1] = act(M.rightClickAction(recipe))         -- sells, through the button's name
    g2[#g2 + 1] = act(M.rightClickAction(gamepad))        -- no name to click: an empty macro, sold after the press (1.4.3)
    MerchantFrame.selectedTab = 2                         -- the buyback tab: the game sells nothing
    g2[#g2 + 1] = act(M.rightClickAction(recipe))
    MerchantFrame.selectedTab = 1                         -- back to the sell tab for the legend
    g2[#g2 + 1] = tostring(G.xLabel(recipe))               -- at a vendor the legend still says Right-click
    MerchantFrame = nil
    -- the rest of the highlight keeps the plain click and the mail as before
    local plain = CreateFrame("Button", "FakePlain", UIParent)
    local a = G.xAction(plain)
    g3[#g3 + 1] = tostring(a.type == "click" and a.clickbutton == plain)
    g3[#g3 + 1] = act(G.xAction(recipe))
    g3[#g3 + 1] = act(G.xAction(kit))                     -- an armor kit in a slot: the item action
    g3[#g3 + 1] = act(G.xAction(poison))                  -- a poison in a slot: the item action
    g3[#g3 + 1] = act(G.xAction(empty))                   -- an empty slot: nothing, and no click to fall back on
    local mail = CreateFrame("Button", "MailItem1", UIParent)
    g3[#g3 + 1] = act(G.xAction(mail))                    -- mail: no target, X takes it in the hook
    g3[#g3 + 1] = tostring(G.xLabel(recipe)) .. "," .. tostring(G.xLabel(kit)) .. "," .. tostring(G.xLabel(poison))
        .. "," .. tostring(G.xLabel(plain))
    C_TooltipInfo = savedTip
    return table.concat(g1, ";"), table.concat(g2, ";"), table.concat(g3, ";")
end""")()
g1, g2, g3 = r
assert str(g1) == "macro|/use 0 5;macro|/use 0 6;macro|/use 0 7;macro|/use 0 8;macro|/use 0 9", g1
print("X on a bag item: the game's use command as a macro (/use <bag> <slot>) for every type now, recipe, gamepad slot, armor kit, bag and poison: OK")
assert str(g2) == "macro|/click FakeRecipe RightButton;macro|;none;Right-click", g2
print("X at a vendor: sells through the button name, an unnamed slot is sold after the press, nothing on the buyback tab, legend still Right-click: OK")
assert str(g3) == "true;macro|/use 0 5;macro|/use 0 7;macro|/use 0 9;none;none;Use,Use,Use,Right-click", g3
print("X on the rest of the highlight: plain button still clicked, an empty slot gives nothing, mail still taken in the hook, legend says Use for the use command (kit, poison, recipe):", g3)
# Items used on other items, profession actions, and what the bag menu offers
r = L("""function()
    local UF = UbermocForever
    local M = UF.ItemMenu
    local classes = { [1] = { 0, 6 }, [2] = { 0, 1 }, [3] = { 8, 0 }, [4] = { 4, 1 }, [5] = { 2, 1 }, [6] = { 7, 7 }, [7] = { 7, 9 }, [100] = { 2, 7 } }
    C_Item = {
        GetItemInfoInstant = function(id) local c = classes[id] or { 15, 0 }; return id, "t", "s", "", 1, c[1], c[2] end,
        GetItemSpell = function(id) if id == 4 or id == 5 or id == 6 or id == 7 or id == 100 then return nil end return "Use it" end,
        GetItemInfo = function(id) return "n", "l", (id == 5) and 3 or 1 end,
    }
    classes[4] = { 4, 1 }
    local out = {}
    out[#out + 1] = tostring(M.usedOnItems(1))     -- consumable, item enhancement subclass
    out[#out + 1] = tostring(M.usedOnItems(2))     -- potion: no
    out[#out + 1] = tostring(M.usedOnItems(3))     -- item enhancement class
    out[#out + 1] = tostring(M.usedOnItems(4))     -- armour with no use: no
    out[#out + 1] = tostring((M.professionFor(13262, 5, 1))) .. tostring((M.professionFor(13262, 4, 1)))   -- rare weapon yes, armour of poor quality no
    out[#out + 1] = tostring(M.professionFor(31252, 6, 4)) .. tostring(M.professionFor(31252, 6, 5))   -- ore needs five
    out[#out + 1] = tostring(M.professionFor(51005, 7, 5))
    -- the menu on a sharpening stone in a bag, with a weapon in the main hand
    local btn = CreateFrame("Button", "FakeStone", UIParent)
    btn.GetBagID = function() return 0 end
    btn.GetID = function() return 2 end
    C_Container = { GetContainerItemInfo = function() return { itemID = 1, hyperlink = "|cff|Hitem:1|h[Rough Stone]|h|r", stackCount = 3 } end,
                    SortBags = function() end, PickupContainerItem = function() end }
    GetInventoryItemID = function(_, slot) if slot == 16 then return 100 end end
    GetInventoryItemLink = function(_, slot) if slot == 16 then return "|cff|Hitem:100|h[Big Sword]|h|r" end end
    IsPlayerSpell = function(id) return id == 13262 end
    C_Spell = { GetSpellName = function() return "Disenchant" end }
    M.open(btn)
    local texts = {}
    for i = 1, 8 do local e = _G["UbermocForeverItemMenuEntry" .. i]; if e and e:IsShown() then texts[#texts + 1] = e:GetText() end end
    UbermocForeverItemMenu:Hide()
    out[#out + 1] = table.concat(texts, "|")
    return table.concat(out, ",")
end""")()
assert str(r) == "true,false,true,false,truefalse,falsetrue,true,Use / equip|Use on Main hand: Big Sword|Pick up / move|Delete|Sort bags", r
print("Item menu: use-on-weapon entries and profession rules: OK")
# At a vendor: Sell first, then Use / equip. The use names the item, never its bag slot: by slot the game sells while a vendor is open (1.4.5).
r = L("""function()
    local M = UbermocForever.ItemMenu
    local out = {}
    local function slot(name)
        local b = CreateFrame("Button", name, UIParent)
        b.GetName = function() return name end
        b.GetBagID = function() return 0 end
        b.GetID = function() return 2 end
        return b
    end
    MerchantFrame = { IsShown = function() return true end, selectedTab = 1 }
    for _, name in ipairs({ "FakeVendorSlot", "" }) do
        M.open(slot(name ~= "" and name or nil))
        for i = 1, 8 do
            local e = _G["UbermocForeverItemMenuEntry" .. i]
            if i <= 2 or (e:IsShown() and e:GetText() == "Use / equip") then
                local at = e.__attr or {}
                out[#out + 1] = e:GetText() .. "=" .. tostring(at.macrotext)
            end
        end
        UbermocForeverItemMenu:Hide()
    end
    out[#out + 1] = tostring(M.rightClickAction(slot("FakeVendorSlot")).macrotext)
    MerchantFrame = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "Sell=/click FakeVendorSlot RightButton,Use / equip=/use item:1,Sell=nil,Use / equip=/use item:1,/click FakeVendorSlot RightButton", r
print("Item menu at a vendor: Sell, then Use / equip by item and not by slot; X still sells: OK")
# Applied (Applied.lua): what a worn piece already carries, for the item menu's use-on entries and the wait for a target.
# FAKE(C47): the stub GetTemporaryEnchantmentInfo returns the TemporaryItemEnchantInfo fields of the game's documentation
# (enchantID, remainingTimeMs, chargesRemaining, hasExpirationTime; PaperDollInfoDocumentation.lua:491-500) or nothing.
# FAKE(C49) FAKE(C53): the stub tooltip lines carry type and leftText, the type being
# Enum.TooltipDataLineType.ItemEnchantmentPermanent (TooltipInfoSharedDocumentation.lua:27-55), the text read as
# lineData.leftText (TooltipDataHandler.lua:339-348). FAKE(C52): a worn item link carries the enchant id after the item
# id (Blizzard_Reports.lua:391).
r = L("""function()
    local UF = UbermocForever
    local A, M = UF.Applied, UF.ItemMenu
    local out = {}
    local temp = { [16] = { enchantID = 7, remainingTimeMs = 725000, chargesRemaining = 0, hasExpirationTime = true },
                   [17] = { enchantID = 9, remainingTimeMs = 45000, chargesRemaining = 1, hasExpirationTime = true } }
    local links = { [5] = "|cff|Hitem:1234:2564:0:0|h[Chest]|h|r", [7] = "|cff|Hitem:1235:0:0:0|h[Legs]|h|r" }
    local saved = { C_PaperDollInfo, GetInventoryItemLink, C_TooltipInfo, Enum, issecretvalue }
    C_PaperDollInfo = { GetTemporaryEnchantmentInfo = function(slot) return temp[slot] end }
    GetInventoryItemLink = function(_, slot) return links[slot] end
    Enum = { TooltipDataLineType = { ItemEnchantmentPermanent = 15 } }
    C_TooltipInfo = { GetInventoryItem = function(_, slot)
        if slot == 5 then return { lines = { { type = 22, leftText = "Chest" }, { type = 15, leftText = "Mighty Strength" } } } end
        return { lines = {} }
    end }
    out[#out + 1] = tostring(A.text(16, "temporary"))                 -- 12 min left, no charges
    out[#out + 1] = tostring(A.text(17, "temporary"))                 -- 45 sec, one charge
    out[#out + 1] = tostring(A.text(18, "temporary"))                 -- nothing there
    out[#out + 1] = tostring(A.text(5, "permanent"))                  -- named permanent enchant
    out[#out + 1] = tostring(A.text(7, "permanent"))                  -- enchant id 0: nothing
    links[7] = "|cff|Hitem:1235:99:0:0|h[Legs]|h|r"
    out[#out + 1] = tostring(A.text(7, "permanent"))                  -- an enchant whose name is not in the tooltip
    out[#out + 1] = tostring(A.text(16, "permanent"))                 -- a weapon with no link: nothing
    out[#out + 1] = A.timeText(7500000) .. "/" .. A.timeText(59000) .. "/" .. tostring(A.timeText(0))
    out[#out + 1] = A.kindFor({ 16, 17 }) .. "," .. A.kindFor({ 5, 7 }) .. "," .. A.kindFor({ 16, 18 }) .. "," .. A.kindFor(nil)
    out[#out + 1] = A.hint(16, "temporary"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|" .. A.hint(18, "temporary") .. "|"
    -- a secret answer and a raising call count as nothing
    issecretvalue = function(v) return v == "secret" end
    temp[16] = "secret"
    out[#out + 1] = tostring(A.text(16, "temporary"))
    C_PaperDollInfo = { GetTemporaryEnchantmentInfo = function() error("restricted") end }
    out[#out + 1] = A.hint(16, "temporary") == "" and "raise survived" or "no"
    -- the menu asks first only for a temporary enchant; a permanent one (a kit) is asked by the game itself, with the old and new stats
    C_PaperDollInfo = { GetTemporaryEnchantmentInfo = function(slot) return temp[slot] end }
    temp[16] = { enchantID = 7, remainingTimeMs = 725000, chargesRemaining = 0, hasExpirationTime = true }
    links[5] = "|cff|Hitem:1234:2564:0:0|h[Chest]|h|r"
    out[#out + 1] = tostring(M.asksFirst(16, "temporary")) .. "/" .. tostring(M.asksFirst(5, "permanent")) .. "/" .. tostring(M.asksFirst(18, "temporary"))
    -- the item menu entry for a sharpening stone on the main hand says what is already on it
    local classes = { [1] = { 0, 6 }, [100] = { 2, 7 } }
    C_Item = {
        GetItemInfoInstant = function(id) local c = classes[id] or { 15, 0 }; return id, "t", "s", "", 1, c[1], c[2] end,
        GetItemSpell = function(id) if id == 100 then return nil end return "Use it" end,
        GetItemInfo = function(id) return "n", "l", 1 end,
    }
    local btn = CreateFrame("Button", "FakeStone2", UIParent)
    btn.GetBagID = function() return 0 end
    btn.GetID = function() return 2 end
    C_Container = { GetContainerItemInfo = function() return { itemID = 1, hyperlink = "|cff|Hitem:1|h[Rough Stone]|h|r", stackCount = 3 } end,
                    SortBags = function() end, PickupContainerItem = function() end }
    GetInventoryItemID = function(_, slot) if slot == 16 then return 100 end end
    GetInventoryItemLink = function(_, slot) if slot == 16 then return "|cff|Hitem:100|h[Big Sword]|h|r" end end
    M.open(btn)
    local texts = {}
    for i = 1, 8 do local e = _G["UbermocForeverItemMenuEntry" .. i]; if e and e:IsShown() then texts[#texts + 1] = e:GetText() end end
    UbermocForeverItemMenu:Hide()
    -- the entry is plain (no long hint to overflow the menu); it asks first, and A (a secure key) is yes, B is no
    out[#out + 1] = texts[2] or ""
    local AC, Nav = UF.ApplyConfirm, UF.Nav
    local e2 = _G["UbermocForeverItemMenuEntry2"]
    local base = Nav.Count()
    e2.__scripts.PreClick(e2)
    local info = AC.last
    out[#out + 1] = tostring(AC.isShown()) .. ":" .. tostring(info and info.macro:gsub("\\n", ";"))
    out[#out + 1] = tostring(info and info.text:find("Big Sword (Main hand) already has a poison or oil (12 min left).", 1, true) ~= nil)
    out[#out + 1] = tostring(info and info.text:find("Using Rough Stone on it", 1, true) ~= nil)
    local top = Nav._stack[#Nav._stack]
    out[#out + 1] = (Nav.Count() - base) .. ":" .. tostring(top.secure.PAD1[1]) .. ":" .. tostring(type(top.map.PAD2)) .. ":" .. tostring(type(top.map.PADDUP))
    top.map.PAD2()                                               -- B: no, nothing is applied and the keys are given back
    out[#out + 1] = tostring(AC.isShown()) .. ":" .. (Nav.Count() - base)
    -- nothing carried: the entry applies at once (no question), and in combat the question is not asked
    temp[16] = nil
    M.open(btn)
    local e2b = _G["UbermocForeverItemMenuEntry2"]
    out[#out + 1] = tostring(e2b.__scripts.PreClick == nil) .. ":" .. tostring(AC.isShown())
    UbermocForeverItemMenu:Hide()
    local realCombat = InCombatLockdown
    InCombatLockdown = function() return true end
    out[#out + 1] = tostring(AC.ask({ macro = "/use 0 1" }))
    InCombatLockdown = realCombat
    out[#out + 1] = tostring(AC.ask({ title = "x" }))             -- no macro: no question
    C_PaperDollInfo, GetInventoryItemLink, C_TooltipInfo, Enum, issecretvalue = saved[1], saved[2], saved[3], saved[4], saved[5]
    return table.concat(out, "|")
end""")()
assert str(r) == ("already has a poison or oil (12 min left)|already has a poison or oil (45 sec left, 1 charge)|nil|"
                  "already enchanted: Mighty Strength|nil|already enchanted|nil|2 h 5 min/59 sec/nil|"
                  "temporary,permanent,permanent,temporary|  already has a poison or oil (12 min left)|||nil|raise survived|"
                  "already has a poison or oil (12 min left)/nil/nil|"
                  "Use on Main hand: Big Sword|true:/use 0 2;/use 16|true|true|1:UbermocForeverApplyYes:function:function|false:0|true:false|false|false"), r
print("Applied: temporary and permanent enchants are named, replaced-by kind decides which counts, secrets and errors are survived, the menu asks first for a temporary one only: OK")
tc = open(ADDON + "/TargetCancel.lua", encoding="utf-8").read().split("local _, UF", 1)[1]
assert "Applied" not in tc and "UF.say" not in tc, "waiting for a target says nothing in chat: it cannot tell what is being applied"
# ApplyConfirm layout: the controller's A and B pictures sit inside the Yes and No buttons (asked for each time, so they follow the controller),
# there is no legend under the buttons, and "Continue?" is its own line apart from the body text
r = L("""function()
    local UF = UbermocForever
    local AC = UF.ApplyConfirm
    local asked = {}
    local realGlyph = UF.glyph
    UF.glyph = function(pad) asked[#asked + 1] = pad; return "[" .. pad .. "]" end
    local realCombat = InCombatLockdown
    InCombatLockdown = function() return false end
    AC.ask({ title = "t", text = "body without the question", macro = "/use 0 1" })
    local shown = AC.isShown()
    local top = UF.Nav._stack[#UF.Nav._stack]
    AC.close()
    InCombatLockdown = realCombat
    UF.glyph = realGlyph
    return table.concat(asked, ",") .. "|" .. tostring(shown) .. "|" .. tostring(AC.last.question == nil)
end""")()
assert str(r) == "PAD1,PAD2|true|true", r
src = open(ADDON + "/ApplyConfirm.lua", encoding="utf-8").read()
code = src.split("local _, UF", 1)[1]
assert "CreateLegend" not in code and "legend" not in code, "the legend under the buttons is gone"
assert "yesGlyph" not in code and "noGlyph" not in code, "the pictures are inside the buttons now"
assert 'yesBtn:SetWords("PAD1"' in code and 'noBtn:SetWords("PAD2"' in code
assert "b:SetNormalFontObject(" in code and 'continueFS:SetText(info.question or "Continue?")' in code
im = open(ADDON + "/ItemMenu.lua", encoding="utf-8").read()
assert "Continue?" not in im, "the question line belongs to the dialog, not to the body text"
print("ApplyConfirm: A and B pictures inside the Yes and No buttons, no legend, Continue? on its own line: OK")
# A poison (class 0, subclass 8) is told apart from other "Other" consumables by its use text
r = L("""function()
    local M = UbermocForever.ItemMenu
    C_Item = {
        GetItemInfoInstant = function(id) return id, "t", "s", "", 1, 0, 8 end,
        GetItemSpell = function(id) return "Use it", 173555 end,
    }
    local lines = { [3775] = "Use: Coats a weapon with poison that lasts for 30 minutes.", [9999] = "Use: Restores 10 health." }
    C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "Name" }, { leftText = lines[id] } } } end }
    return tostring(M.usedOnItems(3775)) .. tostring(M.usedOnItems(9999))
end""")()
assert str(r) == "truefalse", r
print("Poisons are recognised from their use text: OK")
# hasUse: the spell lookup is MayReturnNothing, so the tooltip's own Use: line counts too (C147, C149).
# FAKE(C150): Crippling Poison 3775 with spell 173555 is what the game's generated data says; the stub below
# answers it only when the lookup is asked, and answers nothing for the others, like MayReturnNothing can.
# FAKE(C147): the stub stands for C_Item.GetItemSpell (itemInfo, MayReturnNothing, spellName + spellID).
# FAKE(C149): the stub stands for C_TooltipInfo.GetItemByID (itemID as a number, lines carry leftText).
r = L("""function()
    local M = UbermocForever.ItemMenu
    local savedItem, savedTip = C_Item, C_TooltipInfo
    local classes = { [9101] = 8, [9102] = 1, [9103] = 5, [9104] = 8 }   -- FAKE(C142): the game's class numbers
    C_Item = {
        GetItemInfoInstant = function(id) return id, "t", "s", "", 1, 0, classes[id] or 8 end,
        -- FAKE(C147): C_Item.GetItemSpell is MayReturnNothing; here it answers for Crippling Poison only,
        -- and the ids are the game's data (C150).
        GetItemSpell = function(id)
            if id == 3775 then return "Crippling Poison", 173555 end
            return nil            -- MayReturnNothing (C147): nothing back for the others
        end,
    }
    local lines = { [3775] = "Use: To coat a weapon with this poison, you must have a weapon equipped.",
                    [9101] = "Use: Coats a melee weapon. Lasts until it is used.",
                    [9102] = "Use: Restores 10 health.",
                    [9103] = "Use: Restores 10 health over 10 seconds." }
    -- FAKE(C149): stands for C_TooltipInfo.GetItemByID(itemID), lines read as lineData.leftText
    C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "Name" }, { leftText = lines[id] } } } end }
    local spellFromGame = tostring(M.spellID(3775))               -- the game's own answer for Crippling Poison
    local missed = tostring(M.spellID(9101))                     -- the lookup answered nothing for this one
    local res = spellFromGame .. "|" .. missed .. "|" .. tostring(M.usedOnItems(9101)) .. "|"
        .. tostring(M.usedOnItems(3775)) .. "|" .. tostring(M.usedOnItems(9102)) .. "|" .. tostring(M.usedOnItems(9103))
        .. "|" .. tostring(M.usedOnItems(9104))
    local t = M.targets(9101) or {}
    res = res .. "|" .. table.concat(t, "-")
    C_Item, C_TooltipInfo = savedItem, savedTip
    return res
end""")()
assert str(r) == "173555|nil|true|true|false|false|false|16-17", r
print("hasUse: a weapon-buff item the spell lookup misses still counts, through its own Use: line; potions and food still do not: OK")
# Conversations start on the Accept button, and X trains in a trainer
r = L("""function()
    local G = UbermocForever.GameNav
    local function btn(parent) return { IsShown = function() return true end, IsVisible = function() return true end,
        IsEnabled = function() return true end, GetParent = function() return parent end } end
    local q = btn(nil)
    QuestFrame = q
    QuestFrameAcceptButton = btn(q)
    local a = G.dialogStart() == QuestFrameAcceptButton
    QuestFrame, QuestFrameAcceptButton = nil, nil
    local t = btn(nil)
    ClassTrainerFrame = t
    local skill, train = btn(t), btn(t)
    t.TrainButton = train
    local x = G.trainButton(skill) == train
    local y = G.trainButton(btn(nil)) == nil
    ClassTrainerFrame = nil
    return tostring(a) .. tostring(x) .. tostring(y)
end""")()
assert str(r) == "truetruetrue", r
print("Conversations: start on Accept, X trains in a trainer: OK")
# A quest with one action: the action button is found (so no highlight is needed), nothing in a gossip list
r = L("""function()
    local G = UbermocForever.GameNav
    local function btn(parent, en) return { IsShown = function() return true end, IsVisible = function() return true end,
        IsEnabled = function() return en ~= false end, GetParent = function() return parent end } end
    local q = btn(nil)
    QuestFrame = q
    QuestFrameCompleteButton = btn(q)
    local a = G.dialogAccept() == QuestFrameCompleteButton
    QuestFrameCompleteButton = btn(q, false)        -- disabled: not pressable
    local b = G.dialogAccept() == nil
    QuestFrame, QuestFrameCompleteButton = nil, nil
    GossipFrame = btn(nil)
    local c = G.dialogAccept() == nil               -- a gossip list has no single action
    GossipFrame = nil
    return tostring(a) .. tostring(b) .. tostring(c)
end""")()
assert str(r) == "truetruetrue", r
print("Quest with one action found for A, none for lists: OK")
# One quest and nothing else: it is opened by itself; lists and other options are left alone
r = L("""function()
    local D = UbermocForever.DialogButtons
    local function show(k, id) return tostring(k) .. tostring(id) end
    local a1, a2 = D.autoTarget({ { questID = 7 } }, {}, {})
    local b1, b2 = D.autoTarget({ { questID = 7 }, { questID = 8 } }, {}, {})
    local c1, c2 = D.autoTarget({ { questID = 7 } }, {}, { { name = "I want to browse" } })
    local d1, d2 = D.autoTarget({}, { { questID = 9, isComplete = true } }, {})
    local e1, e2 = D.autoTarget({}, { { questID = 9, isComplete = false } }, {})
    return show(a1, a2) .. "|" .. show(b1, b2) .. "|" .. show(c1, c2) .. "|" .. show(d1, d2) .. "|" .. show(e1, e2)
end""")()
assert str(r) == "available7|nilnil|nilnil|active9|nilnil", r
print("One quest and nothing else opens by itself, lists and other options do not: OK")
# Where an item goes, read from its use text (wording taken from the scan of the game's own items)
r = L("""function()
    local M = UbermocForever.ItemMenu
    C_Item = {
        GetItemInfoInstant = function(id) return id, "t", "s", "", 1, 0, 8 end,
        GetItemSpell = function(id) return "Use it", 173555 end,
    }
    local text = {
        [1] = "Use: Coats a weapon with poison that lasts for 30 minutes.",
        [2] = "Use: Permanently increase the Stamina value by 2 and the armor value by 16 of an item worn on the chest, legs, hands or feet.",
        [3] = "Use: Attaches a permanent scope to a bow or gun that increases its damage by 5.",
        [4] = "Use: Increases armor by 2,000 for 2 min.",
        [5] = "Use: Increase critical chance on a melee weapon by 2% for 30 minutes.",
    }
    C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "Name" }, { leftText = text[id] } } } end }
    local function join(t) if not t then return "nil" end return table.concat(t, "-") end
    return join(M.targets(1)) .. "|" .. join(M.targets(2)) .. "|" .. join(M.targets(3)) .. "|" .. join(M.targets(4)) .. "|" .. join(M.targets(5))
end""")()
assert str(r) == "16-17|5-7-8-10|18|nil|16-17", r
print("Where an item goes: weapons, armor slots, ranged only for scopes, potions nowhere: OK")
# Every armor kit and head / leg / shoulder enchant in the game's data (QuestieDB foreverItemDB.lua: id, class, subclass;
# use text from Wowhead Classic tooltips): each is offered in the Y menu, on the slots its text names
r = L("""function()
    local M = UbermocForever.ItemMenu
    local cases = {
    { 11622, 12, 0, "Use: Permanently adds 150 mana to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11642, 12, 0, "Use: Permanently adds 100 hit points to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11643, 12, 0, "Use: Permanently adds 125 armor to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11644, 12, 0, "Use: Permanently adds 20 fire resistance to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11645, 12, 0, "Use: Permanently adds 8 strength to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11646, 12, 0, "Use: Permanently adds 8 stamina to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11647, 12, 0, "Use: Permanently adds 8 agility to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11648, 12, 0, "Use: Permanently adds 8 intellect to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 11649, 12, 0, "Use: Permanently adds 8 spirit to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 15564, 0, 0, "Use: Permanently increase the armor value of an item worn on the chest, legs, hands or feet by 40.  Only usable on items level 35 and above." },
    { 18251, 0, 0, "Use: Permanently increase the defense value of an item worn on the chest, legs, hands or feet by 3.  Only usable on items level 45 and above." },
    { 18329, 12, 0, "Use: Permanently adds 1% haste to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 18330, 12, 0, "Use: Permanently adds +8 to your Healing and Damage from spells to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 18331, 12, 0, "Use: Permanently adds 1% dodge to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19782, 15, 0, "Use: Permanently adds 10 Stamina, 7 Defense, and 15 Shield Block value to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19787, 15, 0, "Use: Permanently adds 18 to all healing and damage spells and 1% chance to hit with spells to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19788, 15, 0, "Use: Permanently adds 10 Stamina and increases spell damage and healing by up to 18 to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19789, 15, 0, "Use: Permanently adds 10 Stamina, 4 mana per 5 sec., and increases healing by up to 24 to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 20076, 12, 0, "Use: Permanently adds to a shoulder slot item increased damage and healing done by magical spells and effects up to 18." },
    { 20077, 12, 0, "Use: Permanently adds 30 attack power to a shoulder slot item." },
    { 20078, 12, 0, "Use: Permanently adds to a shoulder slot item increased healing done by spells and effects up to 33." },
    { 2304, 0, 0, "Use: Permanently increase the armor value of an item worn on the chest, legs, hands or feet by 8." },
    { 2313, 0, 0, "Use: Permanently increase the armor value of an item worn on the chest, legs, hands or feet by 16." },
    { 23545, 12, 0, "Use: Permanently adds to a shoulder slot item increased damage and healing done by magical spells and effects up to 15 and also increases your chance to land a critical strike with spells by 1%." },
    { 23547, 12, 0, "Use: Permanently adds to a shoulder slot item increased healing done by magical spells and effects up to 31 and also increases your mana regen by 5 mana per 5 sec." },
    { 23548, 12, 0, "Use: Permanently adds to a shoulder slot item increased Attack Power by 26 and also increases your chance to land a critical strike by 1%." },
    { 23549, 12, 0, "Use: Permanently adds to a shoulder slot item increased Stamina by 16 and also grants 100 armor." },
    { 4265, 0, 0, "Use: Permanently increase the armor value of an item worn on the chest, legs, hands or feet by 24.  Only usable on items level 15 and above." },
    { 8173, 0, 0, "Use: Permanently increase the armor value of an item worn on the chest, legs, hands or feet by 32.  Only usable on items level 25 and above." },
    { 19783, 15, 0, "Use: Permanently adds 10 Stamina, 7 Defense, and increases healing by up to 24 to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19784, 15, 0, "Use: Permanently adds 28 Attack Power and 1% Dodge to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19785, 15, 0, "Use: Permanently adds 24 Ranged Attack Power, 10 Stamina, and 1% Chance to Hit to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19786, 15, 0, "Use: Permanently adds 15 Intellect and increases all healing and spell damage by up to 13 to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 19790, 15, 0, "Use: Permanently adds 10 Stamina, 10 Intellect, and increases healing by up to 24 to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 22635, 15, 0, "Use: Permanently adds 10 nature resistance to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 22636, 15, 0, "Use: Permanently adds 10 frost resistance to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    { 22638, 15, 0, "Use: Permanently adds 10 shadow resistance to a leg or head slot item. Does not stack with other enchantments for the selected equipment slot." },
    }
    local byId = {}
    for _, c in ipairs(cases) do byId[c[1]] = c end
    C_Item = {
        GetItemInfoInstant = function(id) local c = byId[id]; return id, "t", "s", "", 1, c[2], c[3] end,
        GetItemSpell = function(id) return "Use it", 173555 end,
    }
    C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "Name" }, { leftText = byId[id][4] } } } end }
    local count, bad = {}, {}
    for _, c in ipairs(cases) do
        local t = M.targets(c[1])
        local key = t and table.concat(t, "-") or "nil"
        count[key] = (count[key] or 0) + 1
        if not M.usedOnItems(c[1]) then bad[#bad + 1] = c[1] end
    end
    local keys = {}
    for k, n in pairs(count) do keys[#keys + 1] = k .. "=" .. n end
    table.sort(keys)
    return table.concat(keys, ",") .. "|not offered:" .. table.concat(bad, ",")
end""")()
assert str(r) == "1-7=24,3=7,5-7-8-10=6|not offered:", r
print("Armor kits, head / leg and shoulder enchants (37 items from the game's data): offered on the right slots: OK")
# Bags: a bag in your bags can go in a bag slot (a reagent bag only in the reagent slot); each slot shows the gain
r = L("""function()
    local M = UbermocForever.ItemMenu
    local oldItem, oldC, oldEnum, oldLink = C_Item, C_Container, Enum, GetInventoryItemLink
    C_Item = { GetItemInfoInstant = function(id)
        if id == 1 then return id, "t", "s", "INVTYPE_BAG", 1, 1, 0 end      -- a bag
        if id == 2 then return id, "t", "s", "INVTYPE_BAG", 1, 1, 11 end     -- a reagent bag
        if id == 4 then return id, "t", "s", "INVTYPE_BAG", 1, 1, 1 end      -- a soul bag
        if id == 5 then return id, "t", "s", "INVTYPE_QUIVER", 1, 11, 2 end  -- a quiver
        if id == 6 then return id, "t", "s", "INVTYPE_BAG", 1, 1, 2 end      -- a herb bag
        if id == 7 then return id, "t", "s", "INVTYPE_NON_EQUIP_IGNORE", 1, 1, 0 end      -- a box, not worn
        return id, "t", "s", "INVTYPE_CHEST", 1, 4, 2 end }                 -- armour
    Enum = { BagIndex = { ReagentBag = 5 } }
    local sizes = { [1] = 6, [2] = 10, [3] = 0, [4] = 14, [5] = 0 }
    local free = { [1] = 6, [2] = 3, [4] = 14 }
    C_Container = {
        ContainerIDToInventoryID = function(b) return 30 + b end,
        GetContainerNumSlots = function(b) return sizes[b] or 0 end,
        GetContainerNumFreeSlots = function(b) return free[b] or 0 end,
    }
    GetInventoryItemLink = function(_, inv) if sizes[inv - 30] and sizes[inv - 30] > 0 then return "|cff[Bag " .. (inv - 30) .. "]|r" end end
    local out = { tostring(M.isBag(1)) .. "/" .. tostring(select(2, M.isBag(1))) .. "/" .. tostring(select(2, M.isBag(2))) .. "/" .. tostring(M.isBag(3)) }
    local slots = M.bagSlotsFor(false)
    local gains = {}
    for _, s in ipairs(slots) do local _, d = M.bagGain(10, s); gains[#gains + 1] = s.inv .. ":" .. d .. ":" .. s.used end
    out[#out + 1] = table.concat(gains, ",")
    local r = M.bagSlotsFor(true)
    out[#out + 1] = #r .. ":" .. r[1].label
    out[#out + 1] = (M.bagGain(nil, slots[1]) == "") and "unknown" or "?"
    for id = 1, 7 do local is, _, kind = M.isBag(id); out[#out + 1] = is and kind .. #M.bagSlotsFor(kind) or "no" end
    -- putting it on: X takes a reagent bag into its slot, leaves a normal one to the game while a slot is free; a question of the game is waited for
    local old = { ClearCursor, CursorHasItem, GetCursorInfo, PutItemInBag, StaticPopup_Visible, C_Timer, InCombatLockdown, UF_say = UbermocForever.say, NUM = NUM_BAG_SLOTS }
    local held, later, put, question, said, item = nil, {}, {}, false, 0, 2
    local real = { MerchantFrame, BankFrame, MailFrame, TradeFrame, AuctionHouseFrame, GuildBankFrame }
    MerchantFrame, BankFrame, MailFrame, TradeFrame, AuctionHouseFrame, GuildBankFrame = nil, nil, nil, nil, nil, nil
    NUM_BAG_SLOTS = 4
    InCombatLockdown = function() return false end
    ClearCursor = function() held = nil end
    CursorHasItem = function() return held ~= nil end
    GetCursorInfo = function() if held then return "item", held end end
    C_Container.GetContainerItemInfo = function(b, s) if b == 0 and s == 1 then return { itemID = item, hyperlink = "|cff[It]|r" } end end
    C_Container.PickupContainerItem = function() held = item end
    PutItemInBag = function(inv) put[#put + 1] = inv; if question == nil then held = nil end end      -- nil: it goes in without a question
    StaticPopup_Visible = function(n) return question and n == "EQUIP_BIND" end
    C_Timer = { After = function(_, fn) later[#later + 1] = fn end }
    local function run() local l = later; later = {}; for _, fn in ipairs(l) do fn() end end
    local slot = { GetBagID = function() return 0 end, GetID = function() return 1 end, GetName = function() return "" end }
    out[#out + 1] = "x:" .. M.rightClickAction(slot).macrotext
    question = true; M.equipBag(slot); run(); run(); out[#out + 1] = put[1] .. tostring(held)      -- still held while it asks
    held, question = nil, nil; run(); out[#out + 1] = #later .. tostring(held)                     -- answered with yes
    question = true; M.equipBag(slot); run(); question = false; run(); out[#out + 1] = tostring(held)      -- answered with no
    item = 1; out[#out + 1] = M.rightClickAction(slot).macrotext                                   -- slot 3 is free
    sizes[3] = 8; local b, _, _, kind, empty = M.bagToPut(slot); out[#out + 1] = tostring(b) .. kind .. tostring(empty)
    item = 4; _, _, _, kind, empty = M.bagToPut(slot); out[#out + 1] = kind .. empty.inv
    MailFrame = { IsShown = function() return true end }; out[#out + 1] = tostring(M.bagToPut(slot))
    MerchantFrame, BankFrame, MailFrame, TradeFrame, AuctionHouseFrame, GuildBankFrame = table.unpack(real, 1, 6)
    ClearCursor, CursorHasItem, GetCursorInfo, PutItemInBag, StaticPopup_Visible, C_Timer, InCombatLockdown = table.unpack(old, 1, 7)
    NUM_BAG_SLOTS = old.NUM
    C_Item, C_Container, Enum, GetInventoryItemLink = oldItem, oldC, oldEnum, oldLink
    return table.concat(out, "|")
end""")()
assert str(r) == "true/false/true/false|31:4:0,32:0:7,33:10:0,34:-4:0|1:Reagent bag slot|unknown|bag4|reagent1|no|soul5|quiver4|bag4|no|x:|352|0nil|nil|/use 0 1|0bagnil|soul35|nil", r
print("Bags: which slots a bag fits, the gain over each, items still in a bag: OK")
# The bag bar can be moved to while bags are open (its fading is held then), and Y on one of its bag slots is a bag-slot menu
r = L("""function()
    local G, M, F = UbermocForever.GameNav, UbermocForever.ItemMenu, UbermocForever.Fade
    local function frame(name, isShown) return { GetName = function() return name end, IsShown = function() return isShown end } end
    local oldBar, oldCombined, oldHold = BagsBar, ContainerFrameCombinedBags, F.hold
    local holds = {}
    F.hold = function(k, on) holds[#holds + 1] = k .. "=" .. tostring(on) end
    BagsBar = frame("BagsBar", true)
    local function hasBar() for _, w in ipairs((G.windows())) do if w == BagsBar then return "bar" end end return "nobar" end
    local out = {}
    ContainerFrameCombinedBags = frame("ContainerFrameCombinedBags", false)
    out[#out + 1] = hasBar()
    ContainerFrameCombinedBags = frame("ContainerFrameCombinedBags", true)
    out[#out + 1] = hasBar()
    ContainerFrameCombinedBags = frame("ContainerFrameCombinedBags", false)
    out[#out + 1] = hasBar()
    out[#out + 1] = table.concat(holds, ";")
    local slot = { GetName = function() return "CharacterBag2Slot" end, GetBagID = function() return 3 end, GetID = function() return 33 end }
    local rslot = { GetName = function() return "CharacterReagentBag0Slot" end, GetBagID = function() return 5 end, GetID = function() return 35 end }
    local pack = { GetName = function() return "MainMenuBarBackpackButton" end, GetBagID = function() return 0 end, GetID = function() return 0 end }
    local b1, i1, re1 = M.bagBarSlot(slot)
    local b2, i2, re2 = M.bagBarSlot(rslot)
    -- the gamepad bag bar: no global name, a slotName key
    local g1 = { slotName = "BAG1SLOT", GetBagID = function() return 2 end, GetID = function() return 32 end }
    local g2 = { slotName = "REAGENTBAG0SLOT", GetBagID = function() return 5 end, GetID = function() return 35 end }
    local g3 = { slotName = "BAG0SLOT", GetBagID = function() return 0 end, GetID = function() return 30 end }
    local g4 = { slotName = "KEYRING", GetBagID = function() return -2 end, GetID = function() return 0 end }
    local gb1, gi1, gr1 = M.bagBarSlot(g1)
    local gb2, gi2, gr2 = M.bagBarSlot(g2)
    out[#out + 1] = "g:" .. gb1 .. "/" .. gi1 .. "/" .. tostring(gr1) .. "," .. gb2 .. "/" .. gi2 .. "/" .. tostring(gr2) .. "," .. tostring(M.bagBarSlot(g3)) .. "," .. tostring(M.bagBarSlot(g4)) .. "," .. tostring(M.kind(g1))
    out[#out + 1] = b1 .. "/" .. i1 .. "/" .. tostring(re1) .. "," .. b2 .. "/" .. i2 .. "/" .. tostring(re2) .. "," .. tostring(M.bagBarSlot(pack)) .. "," .. tostring(M.kind(slot))
    BagsBar, ContainerFrameCombinedBags, F.hold = oldBar, oldCombined, oldHold
    return table.concat(out, "|")
end""")()
assert str(r) == "nobar|bar|nobar|bags=true;bags=false|g:2/32/false,5/35/true,nil,nil,bagslot|3/33/false,5/35/true,nil,bagslot", r
print("Bag bar: reachable while bags are open, kept visible then, its bag slots get the bag menu: OK")
# Pick Lock: a locked box is told by its tooltip ("Locked", "Requires Lockpicking (N)"); an opened one is not offered
r = L("""function()
    local M = UbermocForever.ItemMenu
    local function lines(...) local t = {}; for _, v in ipairs({ ... }) do t[#t + 1] = { leftText = v } end; return t end
    local a1, a2 = M.lockInfo(lines("Battered Junkbox", "Item Level 20", "Locked", "Requires Lockpicking (1)"))
    local b1, b2 = M.lockInfo(lines("Ornate Bronze Lockbox", "Item Level 20", "Requires Lockpicking (75)"))   -- opened: no "Locked" line
    local c1, c2 = M.lockInfo(lines("Linen Cloth", "Max Stack: 20"))
    return tostring(a1) .. tostring(a2) .. "|" .. tostring(b1) .. tostring(b2) .. "|" .. tostring(c1) .. tostring(c2)
end""")()
assert str(r) == "true1|false75|falsenil", r
print("Pick Lock: locked boxes told apart from opened ones by their tooltip: OK")
# Binding a spell by pressing buttons: a combination with a slot, one with no bind, one used for something else
r = L("""function()
    local G = UbermocForever.GameNav
    local function btn(action) return { IsShown = function() return true end, action = action, GetParent = function() return nil end } end
    for i = 1, 12 do _G["MultiBarRightButton" .. i] = btn(24 + i) end
    for i = 1, 12 do _G["ActionButton" .. i] = btn(i) end
    local binds = { ["SHIFT-PAD1"] = "MULTIACTIONBAR3BUTTON2", ["PAD3"] = "ACTIONBUTTON3", ["CTRL-PAD2"] = "TOGGLEWORLDMAP" }
    GetBindingAction = function(k) return binds[k] or "" end
    local used = { [24 + 1] = true, [24 + 2] = true }
    GetActionInfo = function(slot) return used[slot] and "spell" or nil end
    local s1, a1 = G.slotForKey("SHIFT-PAD1")
    local s2 = G.slotForKey("PAD3")
    local s3, a3 = G.slotForKey("CTRL-PAD2")
    local s4, a4 = G.slotForKey("SHIFT-CTRL-PAD1")
    local free, bind = G.freeSlot()
    return table.concat({ tostring(s1), a1, tostring(s2), tostring(s3), tostring(a4 == nil), tostring(free), bind }, ",")
end""")()
assert str(r) == "26,MULTIACTIONBAR3BUTTON2,3,nil,true,27,MULTIACTIONBAR3BUTTON3", r
print("Binding by buttons: slot of a combination, free slot for a new one: OK")
# Cinematic camera: talking is told by the game's own windows, settings are saved first and put back
r = L("""function()
    local UF = UbermocForever
    local C = UF.Cinematic
    local out = {}
    out[#out + 1] = tostring(C.talking())
    GossipFrame = { IsShown = function() return true end }
    out[#out + 1] = tostring(C.talking())
    out[#out + 1] = tostring(C.enabled())
    UbermocForeverDB.cinema = false
    out[#out + 1] = tostring(C.enabled())
    UbermocForeverDB.cinema = nil
    local cv = { a = "1" }
    C_CVar = nil
    UbermocForeverDB.cinemaBackup = { a = "0", b = "5" }
    SetCVar = function(k, v) cv[k] = v end
    C.restoreCVars()
    out[#out + 1] = tostring(cv.a) .. tostring(cv.b) .. tostring(UbermocForeverDB.cinemaBackup)
    C.stopNow()
    return table.concat(out, ",")
end""")()
assert str(r) == "false,true,true,false,05nil", r
print("Cinematic camera: talking, on/off, settings put back: OK")
# Aim mark: settings cycle, CVars saved first and put back
r = L("""function()
    local UF = UbermocForever
    local A = UF.Aim
    local cv = { GamePadCursorForTargeting = "1", CursorCenteredYPos = "0.50" }
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) cv[k] = v end
    C_CVar = nil
    UbermocForeverDB.aim = { pointer = false }; UbermocForeverDB.aimBackup = nil      -- without the pointer dot, which keeps the height
    A.apply()
    local out = { cv.GamePadCursorForTargeting, cv.CursorCenteredYPos, A.distanceName() }
    A.nextDistance()
    out[#out + 1] = A.distanceName() .. cv.CursorCenteredYPos
    A.toggle()
    out[#out + 1] = cv.GamePadCursorForTargeting .. cv.CursorCenteredYPos
    return table.concat(out, ",")
end""")()
assert str(r) == "0,0.60,Middle,Far0.72,10.50", r
print("Aim dot: settings step, game settings saved and put back: OK")
# Pointer dot: what is under it, and the game's mouseover casting only while you have no target of your own
r = L("""function()
    local UF = UbermocForever
    local A = UF.Aim
    local saved = { UnitExists, UnitCanAttack, UnitReaction, UnitIsDeadOrGhost, GetCVar, SetCVar, C_CVar, InCombatLockdown, C_GamePad, IsCursorVisible, UF.Nav.Count }
    local cv = { GamePadCursorForTargeting = "1", CursorCenteredYPos = "0.50", enableMouseoverCast = "0" }
    local units, fight, locked, visible, windows = {}, false, false, false, 0
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) cv[k] = v end
    C_CVar = nil
    InCombatLockdown = function() return fight end
    UnitExists = function(u) return units[u] ~= nil end
    UnitCanAttack = function(_, u) return units[u] ~= "friend" end
    UnitReaction = function(u) return units[u] == "neutral" and 4 or 2 end
    UnitIsDeadOrGhost = function(u) return units[u] == "dead" end
    C_GamePad = { IsEnabled = function() return true end }
    IsCursorVisible = function() return visible end
    UF.Nav.Count = function() return windows end
    UF.DB().aim, UF.DB().aimBackup = nil, nil
    local out = { tostring(A.pointerOn()) }       -- on for whoever has never touched it
    A.togglePointer(); out[#out + 1] = cv.enableMouseoverCast
    A.togglePointer(); out[#out + 1] = A.castName() .. cv.enableMouseoverCast
    units.target = "enemy"; A.applyCast(); out[#out + 1] = "target" .. cv.enableMouseoverCast      -- a target of your own comes first
    A.nextCast(1); out[#out + 1] = A.castName() .. cv.enableMouseoverCast
    A.nextCast(-1); units.target = nil; A.applyCast(); out[#out + 1] = cv.enableMouseoverCast
    for _, u in ipairs({ "enemy", "neutral", "friend", "dead" }) do units.mouseover = u; out[#out + 1] = A.under() end
    units.mouseover = nil; units.softenemy = "enemy"; out[#out + 1] = A.under()
    units.target = "enemy"; out[#out + 1] = A.under(); units.target = nil
    out[#out + 1] = tostring(A.pointing()); visible = true; out[#out + 1] = tostring(A.pointing()); visible = false
    windows = 1; out[#out + 1] = tostring(A.pointing()); windows = 0
    C_CVar = { GetCVar = GetCVar, SetCVar = SetCVar, GetCVarInfo = function() return "1", "0", false, false, false, true end }
    fight, units.target = true, "enemy"; A.applyCast(); out[#out + 1] = "locked" .. cv.enableMouseoverCast; fight = false
    A.toggle(); out[#out + 1] = cv.GamePadCursorForTargeting .. cv.CursorCenteredYPos               -- the aim dot off, the pointer dot keeps its height
    A.togglePointer(); out[#out + 1] = cv.CursorCenteredYPos .. cv.enableMouseoverCast .. tostring(UF.DB().aimBackup)
    UF.DB().aim = nil
    UnitExists, UnitCanAttack, UnitReaction, UnitIsDeadOrGhost, GetCVar, SetCVar, C_CVar, InCombatLockdown, C_GamePad, IsCursorVisible, UF.Nav.Count =
        saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8], saved[9], saved[10], saved[11]
    return table.concat(out, ",")
end""")()
assert str(r) == ("true,0,Without a target1,target0,Always1,1,enemy,neutral,friend,dead,soft,none,true,false,false,locked1,10.60,0.500nil"), r
print("Pointer dot: its colour, a target of your own first, the game's setting saved and put back: OK")
# Chat lines fade by themselves: Ubermoc UI's starting values, the player's own put back when off
r = L("""function()
    local UF = UbermocForever
    local Ch = UF.Chat
    local f = { fading = false, vis = 120, dur = 3 }
    function f:GetName() return "ChatFrame1" end
    function f:SetTimeVisible(v) self.vis = v end
    function f:GetTimeVisible() return self.vis end
    function f:SetFadeDuration(v) self.dur = v end
    function f:GetFadeDuration() return self.dur end
    function f:SetFading(v) self.fading = v end
    function f:GetFading() return self.fading end
    ChatFrame1 = f
    UbermocForeverDB.chat = nil; UbermocForeverDB.chatBackup = nil
    Ch.apply()
    local out = { tostring(f.fading), f.vis, f.dur }
    Ch.nextVisible(); Ch.nextFade()
    out[#out + 1] = f.vis .. "/" .. f.dur
    Ch.nextVisible(-1); Ch.nextVisible(-1); Ch.nextFade(-1)
    out[#out + 1] = f.vis .. "/" .. f.dur
    Ch.toggle()
    out[#out + 1] = tostring(f.fading) .. f.vis .. "/" .. f.dur .. tostring(UbermocForeverDB.chatBackup)
    ChatFrame1 = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "true,5,3,6/4,4/3,false120/3nil", r
print("Chat fade: starting values, steps, own settings put back: OK")
# Chat: a new line reveals the chat for the "visible" time; the edit box in use holds it, then the same wait applies
r = L("""function()
    local UF = UbermocForever
    local F, Ch = UF.Fade, UF.Chat
    UbermocForeverDB.chat = nil
    local realTime = GetTime
    local now = 5000
    GetTime = function() return now end
    local out = {}
    out[#out + 1] = tostring(F._revealed("chat"))
    Ch.onLine()                                   -- a line arrives
    out[#out + 1] = tostring(F._revealed("chat")) .. tostring(F._revealed("chattabs"))   -- the tabs are not opened by a message
    now = now + 4.9; out[#out + 1] = tostring(F._revealed("chat"))
    now = now + 0.2; out[#out + 1] = tostring(F._revealed("chat"))           -- after 5 s it lets go
    ACTIVE_CHAT_EDIT_BOX = {}                     -- the edit box is opened
    Ch.pollTyping()
    now = now + 100
    out[#out + 1] = tostring(F._revealed("chatedit")) .. tostring(F._revealed("chat")) .. tostring(F._revealed("chattabs"))   -- every part held while typing, a long time later
    ACTIVE_CHAT_EDIT_BOX = nil                    -- message sent
    Ch.pollTyping()
    out[#out + 1] = tostring(F._revealed("chatedit"))
    now = now + 4.9; out[#out + 1] = tostring(F._revealed("chatedit"))
    now = now + 0.2; out[#out + 1] = tostring(F._revealed("chatedit"))
    UbermocForeverDB.chat.on = false
    Ch.onLine(); now = now + 1
    GetTime = realTime
    return table.concat(out, ",")
end""")()
assert str(r) == "false,truefalse,true,false,truetruetrue,true,true,false", r
# Chat page: the chat parts are not on the Fading page, they are on the third page
r = L("""function()
    local F = UbermocForever.Fade
    local out = {}
    for _, c in ipairs(F.CATEGORIES) do for _, e in ipairs(c.elements) do if e.key:find("^chat") or e.key == "quickjoin" then out[#out + 1] = e.key end end end
    out[#out + 1] = #F.CHAT .. tostring(F.byKey.chattabs ~= nil)
    F.set("chat", "idle", 0.3); F.set("minimap", "idle", 0.3)
    F.resetAll()
    out[#out + 1] = tostring(F.value("chat", "idle")) .. tostring(F.value("minimap", "idle"))
    F.resetChat()
    out[#out + 1] = tostring(F.value("chat", "idle"))
    return table.concat(out, ",")
end""")()
assert str(r) == "5true,0.3nil,nil", r
print("Chat page: chat parts left the Fading page, Reset all keeps them: OK")
r = L("""function()
    local UF = UbermocForever
    local F, Ch = UF.Fade, UF.Chat
    UbermocForeverDB.chat = nil; UbermocForeverDB.fade = nil
    Ch.registerAuto()
    local idle = { idle = true }
    local out = { tostring(F.goal("chatedit", idle)) }              -- on by default: hidden until used
    F.set("chatedit", "idle", 0.5)
    out[#out + 1] = tostring(F.goal("chatedit", idle))              -- its own setting wins
    F.reset("chatedit")
    Ch.toggleAuto("chatedit")
    out[#out + 1] = tostring(F.goal("chatedit", idle))              -- off: left alone
    out[#out + 1] = tostring(F.goal("chattabs", idle)) .. tostring(F.goal("quickjoin", idle))   -- every other part does the same
    Ch.toggleAuto("chatedit")
    return table.concat(out, ",")
end""")()
assert str(r) == "0,0.5,nil,00", r
print("Chat: the edit box fades by itself, its own setting wins, off leaves it alone: OK")
print("Chat: new lines reveal the chat, the edit box in use holds it, then wait and fade: OK")
# Chat: with Chat fade (the lines' own timer) off, a new message still brings back a window that hides itself; Reveal on message off does not
r = L("""function()
    local UF = UbermocForever
    local F, Ch = UF.Fade, UF.Chat
    local realTime, now = GetTime, 90000
    GetTime = function() return now end
    UbermocForeverDB.chat = nil; UbermocForeverDB.fade = nil
    Ch.registerAuto()
    local idle, out = { idle = true }, {}
    Ch.cfg().on = false
    out[#out + 1] = tostring(F.target("chat", idle, false))
    Ch.onLine(); out[#out + 1] = tostring(F.target("chat", idle, false))
    now = now + 6; out[#out + 1] = tostring(F.target("chat", idle, false))
    Ch.cfg().reveal = false
    Ch.onLine(); out[#out + 1] = tostring(F.target("chat", idle, false))
    GetTime = realTime; UbermocForeverDB.chat = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "0,1,0,0", r
print("Chat: a message brings the window back with Chat fade off, Reveal on message decides alone: OK")
# Menu entries that open a submenu: found by their description, and the submenu frame by the entry it is anchored to
r = L("""function()
    local G = UbermocForever.GameNav
    local function entry(can)
        local e = {}
        function e:GetElementDescription() return { CanOpenSubmenu = function() return can end } end
        return e
    end
    local out = { tostring(G.opensSubmenu(entry(true))), tostring(G.opensSubmenu(entry(false))), tostring(G.opensSubmenu({})) }
    local owner = { IsShown = function() return true end, GetNumPoints = function() return 0 end }
    local sub = { IsShown = function() return true end, GetNumPoints = function() return 1 end, GetPoint = function() return "TOPLEFT", owner, "TOPRIGHT" end }
    local other = { IsShown = function() return true end, GetNumPoints = function() return 1 end, GetPoint = function() return "CENTER", {}, "CENTER" end }
    local all = { other, owner, sub }
    local real = EnumerateFrames
    EnumerateFrames = function(prev)
        if prev == nil then return all[1] end
        for i = 1, #all do if all[i] == prev then return all[i + 1] end end
    end
    out[#out + 1] = tostring(G.findSubmenu(owner) == sub)
    EnumerateFrames = real
    return table.concat(out, ",")
end""")()
assert str(r) == "true,false,false,true", r
print("Menus: an entry with a submenu opens it on mouse-down and the submenu is found: OK")
# Target markers: an entry of the marker submenu is recognised by the game's own name
r = L("""function()
    local G = UbermocForever.GameNav
    RAID_TARGET_8 = "Skull"; RAID_TARGET_NONE = "None"
    local sub = {}
    local function entry(text)
        local fs = { GetText = function() return text end }
        return { fontString = fs, GetRegions = function() end }
    end
    G.submenu = sub
    local real = G.inside
    G.inside = function(f, w) return w == sub end
    local out = { tostring((G.markerOf(entry("Skull")))), tostring((G.markerOf(entry("None")))), tostring((G.markerOf(entry("Set Focus")))) }
    G.submenu = nil
    out[#out + 1] = tostring((G.markerOf(entry("Skull"))))   -- not in a submenu: left to the click
    G.inside = real
    return table.concat(out, ",")
end""")()
assert str(r) == "8,0,nil,nil", r
print("Markers: entries of the marker submenu are recognised by name: OK")
# MarkerMenu: the game's order (8 down to 1, then None), and every entry text maps back to its number
r = L("""function()
    local M = UbermocForever.MarkerMenu
    for i = 1, 8 do _G["RAID_TARGET_" .. i] = "M" .. i end
    _G.RAID_TARGET_NONE = "None"
    local out = { table.concat(M.order(), ",") }
    for _, text in ipairs(M.order()) do out[#out + 1] = tostring((M.markerNumber(text))) end
    out[#out + 1] = tostring((M.markerNumber("Set Focus")))
    for i = 1, 8 do _G["RAID_TARGET_" .. i] = nil end
    _G.RAID_TARGET_NONE = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "M8,M7,M6,M5,M4,M3,M2,M1,None,8,7,6,5,4,3,2,1,0,nil", r
print("MarkerMenu: order 8..1 then None, each text maps back to its number, an unknown text is nil: OK")
# G.markerOf takes entries inside OUR menu too, not only the game's old submenu
r = L("""function()
    local G = UbermocForever.GameNav
    local M = UbermocForever.MarkerMenu
    RAID_TARGET_3 = "M3"; RAID_TARGET_8 = "Skull"; RAID_TARGET_NONE = "None"
    local sub, our = {}, {}
    G.submenu = sub
    M.menu = our
    local real = G.inside
    G.inside = function(f, w) return (w == sub and f.inSub) or (w == our and f.inOur) end
    local function entry(text, inSub, inOur)
        return { fontString = { GetText = function() return text end }, GetRegions = function() end, inSub = inSub, inOur = inOur }
    end
    local out = {
        tostring((G.markerOf(entry("M3", false, true)))),          -- an entry of our menu
        tostring((G.markerOf(entry("Set Focus", false, false)))),  -- inside neither
        tostring((G.markerOf(entry("Skull", true, false)))),       -- the game's submenu, as before
        tostring((G.markerOf(entry("None", true, false))))
    }
    M.menu = nil
    G.submenu = nil
    RAID_TARGET_3 = nil; RAID_TARGET_8 = nil; RAID_TARGET_NONE = nil
    G.inside = real
    return table.concat(out, ",")
end""")()
assert str(r) == "3,nil,8,0", r
print("MarkerMenu: markerOf recognises entries of our menu, the game's submenu path still works: OK")
# Secret values from the game count as "no" instead of raising an error when tested
r = L("""function()
    local F = UbermocForever.Fade
    issecretvalue = function(v) return v == "secret" end
    local out = { tostring((F._plain("secret"))), tostring(F._plain(true)), tostring(F._plain(false)) }
    issecretvalue = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "nil,true,false", r
print("Secret values: treated as unknown, real booleans kept: OK")
# Gamepad layout: which layer is held, even centred rows, empty buttons removed, everything put back when it is turned off
r = L("""function()
    local UF = UbermocForever
    local B = UF.GamepadBar
    local out = { B.layerFor(false, false), B.layerFor(true, false), B.layerFor(false, true), B.layerFor(true, true), B.layerFor(true, true, true) }
    local xs = B.rowX(3, 44, 6, 594)
    out[#out + 1] = xs[1] .. "/" .. xs[2] .. "/" .. xs[3]                         -- centred, evenly spaced
    out[#out + 1] = #B.rowX(0, 44, 6, 594)
    -- layout with plain-table buttons: bar 1..4, 12 buttons each, the first three of every bar filled
    local function mk(bar, n)
        local b = { action = (bar - 1) * 100 + n, pts = { { "CENTER", "parent", "CENTER", 0, 0 } }, alpha = 1, scale = 1 }
        function b:GetNumPoints() return #self.pts end
        function b:GetPoint(i) local p = self.pts[i]; return p[1], p[2], p[3], p[4], p[5] end
        function b:GetScale() return self.scale end
        function b:SetScale(v) self.scale = v end
        function b:GetWidth() return 40 end
        function b:GetHeight() return 40 end
        function b:SetSize() end
        function b:GetParent() return { GetEffectiveScale = function() return 1 end } end
        function b:ClearAllPoints() self.pts = {} end
        function b:SetPoint(a, rel, c, x, y) self.pts[#self.pts + 1] = { a, rel, c, x, y } end
        function b:SetIgnoreParentAlpha(v) self.ignore = v end
        function b:SetAlpha(v) self.alpha = v end
        function b:GetAlpha() return self.alpha end
        function b:SetFrameLevel(v) self.level = v end
        function b:EnableMouse(v) self.mouse = v end
        b.cooldown = { SetDrawSwipe = function(c, v) c.swipe = v end, SetDrawEdge = function(c, v) c.edge = v end, SetHideCountdownNumbers = function() end }
        return b
    end
    local names = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton" }
    local btns = {}
    for bar = 1, 4 do for n = 1, 12 do local b = mk(bar, n); btns[#btns + 1] = b; _G[names[bar] .. n] = b end end
    HasAction = function(a) return ((a - 1) % 100) % 12 < 3 end   -- slots 1..3 are filled (the actions here run 1, 2, 3 ... within each hundred)
    local root = { }
    for _, m in ipairs({ "SetSize", "SetFrameStrata", "ClearAllPoints", "SetPoint", "Show", "Hide" }) do root[m] = function() end end
    function root:GetEffectiveScale() return 1 end
    function root:GetFrameLevel() return 5 end
    local realCF = CreateFrame
    CreateFrame = function(kind, name, ...) if name == "UbermocForeverGamepadBar" then return root end return realCF(kind, name, ...) end
    UbermocForeverDB.gbar = { on = true, extras = false }
    local function cap()
        local f = { calls = {}, ignore = false, alpha = 1 }
        function f:IsInDefaultPosition() return true end
        function f:GetNumPoints() return 1 end
        function f:GetPoint() return "CENTER", nil, "CENTER", 0, 0 end
        function f:GetEffectiveScale() return 1 end
        function f:ClearAllPointsBase() end
        function f:SetPointBase(p, rel, rp, x, y) self.calls[#self.calls + 1] = p .. ":" .. x end
        function f:SetPoint() end
        function f:SetIgnoreParentAlpha(v) self.ignore = v end
        function f:SetAlpha(v) self.alpha = v end
        return f
    end
    MainActionBar = { EndCaps = { LeftEndCap = cap(), RightEndCap = cap() }, GetFrameLevel = function() return 50 end }
    local realTalk = UF.Cinematic.talking
    UF.Cinematic.talking = function() return false end   -- the test stub's windows look open: not talking
    IsShiftKeyDown = function() return true end; IsControlKeyDown = function() return false end; IsAltKeyDown = function() return false end
    B.layout()
    local first = btns[1]
    out[#out + 1] = tostring(first.pts[1][4]) .. "," .. tostring(btns[3].pts[1][4]) .. "," .. tostring(btns[4].pts[1][4])   -- centred 3, the fourth out of sight
    out[#out + 1] = tostring(btns[1].alpha) .. tostring(btns[13].alpha) .. tostring(btns[14].alpha) .. tostring(btns[16].alpha)   -- layer 2 is held: bar 1 hidden, bar 2's first three shown, its fourth (empty) hidden
    out[#out + 1] = tostring(btns[1].ignore)
    -- only the held layer's shown buttons take the mouse, and they sit above the game's main bar frame (level 50)
    out[#out + 1] = tostring(btns[1].mouse) .. tostring(btns[13].mouse) .. tostring(btns[16].mouse) .. "/" .. tostring(btns[13].level > 50) .. tostring(btns[13].level > btns[1].level)
    out[#out + 1] = tostring(btns[1].cooldown.swipe) .. tostring(btns[1].cooldown.edge)     -- no dark swipe, the bright edge on
    -- bar 2 is off in the game: our own slot with the icon stands in for each filled button, and goes as soon as the game shows the bar
    local off = { shown = false, GetEffectiveScale = function() return 1 end }
    function off:IsShown() return self.shown end
    for n = 13, 24 do btns[n].GetParent = function() return off end end
    local icons = {}
    GetActionTexture = function(a) icons[#icons + 1] = a; return "tex" .. a end
    B.layout()
    local slots = {}
    for _, f in pairs(B._layers()[2].standIns) do slots[#slots + 1] = f; f.SetAlpha = function(self, v) self.seen = v end end
    B.refresh(); out[#out + 1] = #icons .. "/" .. #slots .. "/" .. tostring(slots[1].seen)
    off.shown = true; B.refresh(); out[#out + 1] = tostring(slots[1].seen)
    GetActionTexture = nil
    local L, R = MainActionBar.EndCaps.LeftEndCap, MainActionBar.EndCaps.RightEndCap
    out[#out + 1] = #L.calls .. "|" .. #R.calls .. "|" .. tostring(L.ignore) .. L.alpha           -- the end caps are never moved (they are hidden for good while the layout is on)
    UbermocForeverDB.gbar.on = false
    B.layout()
    out[#out + 1] = tostring(MainActionBar.EndCaps.LeftEndCap.ignore) .. MainActionBar.EndCaps.LeftEndCap.alpha   -- the caps back with the bar when it is off
    out[#out + 1] = tostring(btns[1].pts[1][1]) .. tostring(btns[1].ignore) .. tostring(btns[1].alpha)           -- put back
    out[#out + 1] = tostring(btns[1].cooldown.swipe) .. tostring(btns[1].cooldown.edge)
    CreateFrame = realCF
    MainActionBar = nil
    UF.Cinematic.talking = realTalk
    for bar = 1, 4 do for n = 1, 12 do _G[names[bar] .. n] = nil end end
    IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown, HasAction = nil, nil, nil, nil
    UbermocForeverDB.gbar = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "1,2,3,4,1,225.0/275.0/325.0,0,225.0,325.0,-5000,0110,true,falsetruefalse/truetrue,falsetrue,3/3/1,0,0|0|false1,false1,CENTERfalse1,truefalse", r
print("Gamepad layout: layers, even centring, empty buttons removed, put back when off: OK  (" + str(r) + ")")
# Gamepad layout, part two: forced hiding no mouse-over can lift, Edit Mode suspends fading, bound-button lookup, the Bars page
r = L("""function()
    local UF = UbermocForever
    local F, B = UF.Fade, UF.GamepadBar
    UbermocForeverDB.fade = nil; UbermocForeverDB.gbar = { on = true, extras = false }
    local idle = { idle = true }
    local out = {}
    F.setMouse(0.8)                                              -- the universal mouse-over opacity is on
    F.forced.mb_border = function() return true end              -- hidden for good (the layout registers these at login)
    out[#out + 1] = string.format("%.1f", F.target("mb_border", idle, true))     -- over it with the mouse: still 0
    F.implicit.micro = function() return 0 end                   -- an adjustable part: hidden to start with
    out[#out + 1] = string.format("%.1f", F.target("micro", idle, true))         -- the mouse-over opacity lifts this one
    out[#out + 1] = string.format("%.1f", F.target("micro", idle, false))
    F.setMouse(nil)
    EditModeManagerFrame = { IsShown = function() return true end }
    out[#out + 1] = tostring((F.target("mb_border", idle, false)))               -- Edit Mode open: nothing is faded
    EditModeManagerFrame = nil
    F.forced.mb_border = nil; F.implicit.micro = nil
    -- which controller button a game button is bound to
    GetBindingKey = function(cmd)
        if cmd == "ACTIONBUTTON1" then return "PAD3", "SHIFT-PAD3" end
        if cmd == "MULTIACTIONBAR1BUTTON1" then return "SHIFT-PADLSTICK", "F1" end
        return nil
    end
    out[#out + 1] = tostring(B.padKey(1, 1)) .. "," .. tostring(B.padKey(2, 1)) .. "," .. tostring((B.padKey(3, 1)))
    GetBindingKey = nil
    -- the Bars page: one setting per line, changed through the lines themselves
    local page = UF.Pages.build.screen(UIParent, UIParent)
    out[#out + 1] = #page.lines .. "," .. #page.starts
    local before = B.cfg().size
    page.lines[2].ufStep(1); page.lines[2].ufBack()
    out[#out + 1] = tostring(B.cfg().size == before) .. (page.lines[2].value.__text or "?")
    UbermocForeverDB.gbar = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "0.0,0.8,0.0,nil,PAD3,PADLSTICK,nil,31,4,true44 px", r
print("Gamepad layout 2: forced art no mouse-over, Edit Mode suspends, bound buttons, Bars page: OK")
# Gamepad layout: a button of bars 5 to 8 joins the row through Other binds and goes back to the game when it leaves (it stayed on every layer)
r = L("""function()
    local UF = UbermocForever
    local B = UF.GamepadBar
    local function mk(n)
        local b = { action = n, x = "game", alpha = 1, ignore = false }
        function b:GetNumPoints() return 1 end
        function b:GetPoint() return "CENTER", UIParent, "CENTER", "game", 0 end
        function b:SetPoint(p, rel, rp, x) self.x = x end
        function b:GetScale() return 1 end
        function b:GetWidth() return 45 end
        function b:GetHeight() return 45 end
        function b:GetParent() return UIParent end
        function b:GetAlpha() return self.alpha end
        function b:SetAlpha(v) self.alpha = v end
        function b:SetIgnoreParentAlpha(v) self.ignore = v end
        for _, m in ipairs({ "SetScale", "SetSize", "ClearAllPoints", "EnableMouse", "SetFrameLevel" }) do b[m] = function() end end
        return b
    end
    local names = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton" }
    for bar = 1, 4 do for n = 1, 12 do _G[names[bar] .. n] = mk((bar - 1) * 12 + n) end end
    MultiBarLeftButton1 = mk(99)
    local x = MultiBarLeftButton1
    local realTalk, realBind = UF.Cinematic.talking, GetBindingAction
    UF.Cinematic.talking = function() return false end
    GetBindingAction = function(k) return k == "PADRSTICK" and "MULTIACTIONBAR4BUTTON1" or "" end
    HasAction = function() return true end
    UbermocForeverDB.gbar = { on = true, extras = true }
    B.layout()
    local out = { type(x.x) .. x.alpha .. tostring(x.ignore) }
    UbermocForeverDB.gbar.extras = false
    B.layout()
    out[#out + 1] = tostring(x.x) .. x.alpha .. tostring(x.ignore)            -- the game's place, following its own bar again
    out[#out + 1] = type(ActionButton1.x) .. tostring(ActionButton1.ignore)   -- the row itself is still ours
    x.alpha = 0.5; B.refresh(); out[#out + 1] = tostring(x.alpha)             -- and nothing of ours touches it any more
    UbermocForeverDB.gbar.on = false; B.layout()
    for bar = 1, 4 do for n = 1, 12 do _G[names[bar] .. n] = nil end end
    MultiBarLeftButton1, HasAction, GetBindingAction, UF.Cinematic.talking = nil, nil, realBind, realTalk
    UbermocForeverDB.gbar = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "number1true,game1false,numbertrue,0.5", r
print("Gamepad layout: a button that leaves the row goes back to the game: OK")
# Gamepad layout, part three: cooldown look, range state, where the micro menu / bags / XP bar start
r = L("""function()
    local UF = UbermocForever
    local B = UF.GamepadBar
    local out = {}
    -- range
    B.setRange(7, false, true); out[#out + 1] = tostring(B.isOutOfRange(7))     -- out of range
    B.setRange(7, true, true); out[#out + 1] = tostring(B.isOutOfRange(7))      -- back in range
    B.setRange(7, false, false); out[#out + 1] = tostring(B.isOutOfRange(7))    -- the ability does not check range
    B.setRange("x", false, true)
    out[#out + 1] = tostring(B.glyphAtlas("|A:Gamepad_Ltr_X_64:24:24|a")) .. "," .. tostring((B.glyphAtlas("X"))) .. "," .. tostring((B.glyphAtlas(nil)))
    return table.concat(out, ",")
end""")()
assert str(r) == "true,false,false,Gamepad_Ltr_X_64,nil,nil", r
print("Gamepad layout 3: range state, the button pictures' names: OK")
# Interact on a target you cannot interact with opens its menu, but a soft interact target next to you (skinning) keeps the key
r = L("""function()
    local UF = UbermocForever
    local T = UF.TargetMenu
    local t = { exists = true, attack = false, dead = false, loot = false, interact = false, player = false, soft = false, softRange = true }
    UnitExists = function(u) if u == "softinteract" then return t.soft end return t.exists end
    UnitIsGameObject = function() return false end
    UnitIsInInteractRange = function() return t.softRange end
    UnitCanAttack = function() return t.attack end
    UnitIsDead = function() return t.dead end
    UnitIsPlayer = function() return t.player end
    UnitHasLootInteraction = function() return t.loot end
    UnitIsInteractable = function() return t.interact end
    local out = {}
    local function w() out[#out + 1] = tostring(T.wants()) end
    local slots = GetInventoryItemID; GetInventoryItemID = function() end      -- no fishing pole in hand
    w()                                  -- a friendly you cannot interact with: menu
    t.interact = true; w()               -- something you can talk to: the key does its normal job
    t.interact = false; t.loot = true; w()   -- lootable: left to the key
    t.loot = false; t.dead = true; w()   -- dead: left to the key
    t.dead = false; t.attack = true; w() -- an enemy: menu
    t.soft = true; w()                   -- but a corpse to skin next to you: the key skins it
    t.softRange = false; w()             -- out of reach: the menu again
    t.soft = false; t.attack = false; t.player = true; t.interact = true; w()   -- a player: menu
    t.player = false; t.interact = false; t.exists = false; w()  -- no target
    t.exists = true
    GetBindingKey = function() return "PADLSTICK", "SHIFT-PADLSTICK" end
    InCombatLockdown = function() return false end
    SetOverrideBindingClick = function(o, p, key) _G.__calls.overrides[key] = true end
    ClearOverrideBindings = function() _G.__calls.overrides = {} end
    _G.__calls.overrides = {}
    T.apply()
    out[#out + 1] = tostring(_G.__calls.overrides.PADLSTICK) .. tostring(_G.__calls.overrides["SHIFT-PADLSTICK"])
    T.set(false)
    out[#out + 1] = tostring(_G.__calls.overrides.PADLSTICK)
    T.set(true); GetInventoryItemID = slots
    return table.concat(out, ",")
end""")()
assert str(r) == "true,false,false,false,true,false,true,true,false,truetrue,nil", r
print("Target menu: follows the game's interact order, a skinnable soft target keeps the key: OK")
# One button fishing: the interact button casts with a pole in hand, is the game's own while the line is out, and the sound comes back
r = L("""function()
    local UF = UbermocForever
    local F, T, C = UF.Fishing, UF.TargetMenu, _G.__calls
    local names = { "UnitExists", "UnitIsGameObject", "UnitIsInInteractRange", "GetInventoryItemID", "C_Item", "C_Spell", "GetTime", "GetCVar", "SetCVar", "C_CVar", "IsMounted", "InCombatLockdown", "InputUtil" }
    local saved, out = {}, {}
    for _, n in ipairs(names) do saved[n] = _G[n] end
    local now, item, unit, object, target, fight, mount = 5000, 25, false, false, false, false, false
    local cv = { Sound_EnableSFX = "1", Sound_SFXVolume = "0.5", Sound_MusicVolume = "0.4", Sound_AmbienceVolume = "0.6", SoftTargetInteract = "1", SoftTargetInteractRange = "20" }
    GetTime = function() return now end
    GetInventoryItemID = function() return item end
    C_Item = { GetItemInfoInstant = function(id) return id, "", "", "", 1, 2, id == 6256 and 20 or 7 end }
    C_Spell = { GetSpellName = function(id) return (id == 7620 or id == 7731) and "Fishing" or "Drain Life" end }
    GetCVar = function(k) return cv[k] end; SetCVar = function(k, v) cv[k] = v end
    C_CVar = { SetTempCVar = function(k, v) cv[k] = tostring(v) end, RemoveTempCVar = function(k) cv[k] = "gone" end }
    InputUtil = { IsGamepadUIEnabled = function() return true end }
    IsMounted = function() return mount end; InCombatLockdown = function() return fight end
    UnitExists = function(u) if u == "softinteract" then return unit end return target end
    UnitIsGameObject = function(u) return u == "softinteract" and object end; UnitIsInInteractRange = function() return true end
    local function key() return C.overrides.PADLSTICK and "ours" or "game" end
    local function say(...) out[#out + 1] = table.concat({ ... }, " ") end
    local function sounds() return cv.Sound_SFXVolume .. "/" .. cv.Sound_MusicVolume .. "/" .. cv.Sound_AmbienceVolume .. "/" .. cv.SoftTargetInteractRange end
    F.apply(); say(key())                                             -- a sword in hand
    item = 6256; F.event("PLAYER_EQUIPMENT_CHANGED"); say(key(), _G.UbermocForeverFish.__attr.spell)
    unit = true; F.tick(1); say(key()); unit = false                  -- somebody to talk to
    object = true; F.tick(1); say(key()); object = false              -- a mailbox
    mount = true; F.tick(1); say(key()); mount = false; F.tick(1); say(key())
    F.event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 689); say(key(), sounds())      -- another spell
    F.event("UNIT_SPELLCAST_CHANNEL_START", "party1", "x", 7620); say(key())
    target = true; F.event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 7731); say(key(), tostring(T.wants()), sounds()); target = false
    F.event("UNIT_SPELLCAST_CHANNEL_STOP", "player"); object = true; F.tick(1); say(key(), sounds()); object = false     -- the bobber still floats there
    now = now + 6; F.tick(1); say(key(), sounds(), tostring(UF.DB().fishSoundOwn))
    F.event("PLAYER_REGEN_DISABLED"); say(key()); fight = true; F.tick(1); fight = false; F.event("PLAYER_REGEN_ENABLED"); say(key())
    item = 25; F.tick(1); say(key()); now = now + 40; F.tick(1); say(key())        -- the pole is put away: half a minute more
    F.event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 7620); F.event("UNIT_SPELLCAST_CHANNEL_STOP", "player"); say(key())
    cv.Sound_MusicVolume = "0.8"; F.event("PLAYER_STARTED_MOVING"); say(key(), sounds())      -- walked off; the music was changed by hand meanwhile
    item = 6256; F.toggle(); say(key()); F.toggle(); say(key())
    F.toggleSound(); F.event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 7620); say(sounds()); F.event("PLAYER_LOGOUT"); F.event("UNIT_SPELLCAST_CHANNEL_STOP", "player"); F.toggleSound()
    item = 25; now = now + 60; F.tick(1); say(key())
    for _, n in ipairs(names) do _G[n] = saved[n] end
    return table.concat(out, ",")
end""")()
assert str(r) == ("game,ours Fishing,game,game,game,ours,ours 0.5/0.4/0.6/20,ours,game false 1/0.05/0.1/30,ours 1/0.05/0.1/20,ours 0.5/0.4/0.6/20 nil,game,ours,ours,game,"
                  "ours,game 0.5/0.8/0.6/20,game,ours,0.5/0.8/0.6/30,game"), r
print("One button fishing: cast, take, cast again, given back for a fight, and the sound comes back: OK")
# Cinematic: nameplates are put back, but not during combat (the game does not allow it)
r = L("""function()
    local UF = UbermocForever
    local C = UF.Cinematic
    local cv = { nameplateShowAll = "0", a = "0" }
    SetCVar = function(k, v) cv[k] = v end
    C_CVar = nil
    UbermocForeverDB.cinemaBackup = { nameplateShowAll = "1", a = "1" }
    local real = InCombatLockdown
    InCombatLockdown = function() return true end
    C.restoreCVars()
    local inFight = cv.nameplateShowAll .. cv.a .. tostring(UbermocForeverDB.cinemaBackup.nameplateShowAll)
    InCombatLockdown = real
    C.restoreCVars()
    return inFight .. "," .. cv.nameplateShowAll .. tostring(UbermocForeverDB.cinemaBackup)
end""")()
assert str(r) == "011,1nil", r
print("Cinematic: nameplates wait for the end of combat: OK")
# The warlock's Healthstone macro: uses the best stone, makes one without it, and leaves changed and deleted macros alone
r = L("""function()
    local UF, out = UbermocForever, {}
    local H, G = UF.Healthstone, UF.GameNav
    local names = { "UnitClass", "C_SpellBook", "C_Item", "C_Spell", "GetNumMacros", "GetMacroInfo", "CreateMacro", "EditMacro", "MacroFrame", "InCombatLockdown",
                    "PickupMacro", "GetCursorInfo", "C_ActionBar", "GetActionInfo", "UnitGUID" }
    local saved = {}
    for _, n in ipairs(names) do saved[n] = _G[n] end
    local bags, spells, macros, fight = {}, {}, {}, false
    UnitClass = function() return "Warlock", "WARLOCK" end
    UnitGUID = function() return "Player-test" end
    InCombatLockdown = function() return fight end
    C_SpellBook = { IsSpellKnown = function(id) return spells[id] or false end }
    C_Spell = { GetSpellName = function() return "Create Healthstone" end }
    C_Item = { GetItemCount = function(id) return bags[id] or 0 end, GetItemInfo = function(id) return id == 5511 and "Lesser Healthstone" or nil end }
    GetNumMacros = function() return 1, #macros end
    GetMacroInfo = function(i) local m = macros[i - 120]; if m then return m.name, 1, m.body end end
    CreateMacro = function(n, _, b, own) macros[#macros + 1] = { name = n, body = b, own = own }; return 120 + #macros end
    EditMacro = function(i, _, _, b) macros[i - 120].body = b; return i end
    MacroFrame = nil
    local d = UF.DB()
    local function now() H.update(); return #macros == 0 and "none" or (macros[1].body:gsub("\\n", "|")) end
    UF.Macros._ready()
    out[#out + 1] = now() .. " " .. H.state                                  -- no rank yet
    spells[6201], spells[6202] = true, true
    out[#out + 1] = now() .. " " .. tostring(macros[1].own)                   -- nothing carried: it makes one
    bags[5512] = 1; out[#out + 1] = now()                                     -- only a lower one and no shard: that one
    bags[6265] = 1; out[#out + 1] = now() .. " " .. tostring(H.ours(macros[1].body))      -- with a shard: it in a fight, else the best is made
    bags[5511], bags[19007] = 1, 1; out[#out + 1] = now()                                    -- the talent's version of the best
    fight = true; bags[19007] = nil; out[#out + 1] = tostring(now():find("19007") ~= nil); fight = false      -- not in a fight
    bags[9421] = 1; out[#out + 1] = now()                                     -- a better one from somebody else
    macros[1].body = "/dance"; out[#out + 1] = now() .. " " .. H.state        -- yours now
    macros[1] = nil; H.touched(); out[#out + 1] = now() .. " " .. H.state      -- deleted: not made again
    H.toggle(); H.toggle(); out[#out + 1] = now() .. " " .. H.state           -- off and on: made again
    -- putting it on a button
    local cursor, slots = nil, {}
    PickupMacro = function(i) cursor = i end
    GetCursorInfo = function() if cursor then return "macro", cursor end end
    C_ActionBar = { PutActionInSlot = function(s) slots[s] = cursor; cursor = nil end }
    GetActionInfo = function(s) return slots[s] and "macro" end
    local slotFor = G.slotForKey
    G.slotForKey = function() return 27 end
    G.beginPlace(nil, { macro = H.index }); out[#out + 1] = tostring(G.placing ~= nil)
    G.placeKey("CTRL-PAD1"); out[#out + 1] = tostring(slots[27]) .. tostring(G.placing)
    G.slotForKey = slotFor
    -- Fear: the mouse-over first, else the target; its tooltip always; a changed one is left alone
    macros = {}
    UF.Fear.update(); out[#out + 1] = #macros .. UF.Fear.buttonText()
    spells[5782] = true
    C_Spell = { GetSpellName = function() return "Fear" end }
    UF.Fear.update(); out[#out + 1] = macros[1].name .. " " .. macros[1].body:gsub("\\n", "|") .. " " .. tostring(UF.Fear.ours(macros[1].body)) .. UF.Fear.buttonText()
    macros[1].body = "/cast Fear"; UF.Fear.update(); out[#out + 1] = macros[1].body .. " " .. UF.Fear.state
    -- gone without you deleting it (the game's older copy): made again after a wait, on the buttons it was on, not over something else
    local cbar, t0, clock, after = C_ActionBar, 500, GetTime, C_Timer
    macros, slots, cursor, bags = {}, {}, nil, {}
    d.fearMacroMade, d.fearMacroKept = nil, nil
    GetTime = function() return t0 end
    C_Timer = { After = function() end }
    local F, held = UF.Fear, 0
    local function at(s) return slots[s] end
    C_ActionBar = { PutActionInSlot = function(s) slots[s] = { "macro", cursor, macros[cursor - 120].name }; cursor = nil end,
                    GetActionText = function(s) return at(s) and at(s)[3] end }
    GetActionInfo = function(s) if at(s) then return at(s)[1], at(s)[2] end end
    local clear = ClearCursor; ClearCursor = function() cursor = nil end
    F.update()
    for _, s in ipairs({ 5, 30, 64 }) do slots[s] = { "macro", 121, "Fear" } end
    F.update(); out[#out + 1] = table.concat(d.fearMacroKept["Player-test"].slots, ",")
    macros, slots = {}, { [30] = { "macro", 0 }, [64] = { "spell", 686 } }
    F.update(); out[#out + 1] = #macros .. F.state                            -- it may only be late
    t0 = t0 + 11; fight = true; F.update(); out[#out + 1] = tostring(#macros); fight = false
    F.update(); F.update()
    out[#out + 1] = #macros .. at(5)[3] .. at(30)[3] .. at(64)[1] .. tostring(cursor) .. F.state
    macros[1].name = "Mine"; F.touched(); t0 = t0 + 60; F.update(); out[#out + 1] = #macros .. F.state      -- renamed: stays gone
    macros[1].name = "Fear"; macros[1].body = "/cast Fear"; F.update(); out[#out + 1] = F.state
    macros = {}; F.update(); t0 = t0 + 11; F.update(); out[#out + 1] = macros[1].body .. F.state            -- your own text comes back
    C_ActionBar, GetTime, C_Timer, ClearCursor = cbar, clock, after, clear
    d.healthstone, d.healthstoneMade, d.fearMacro, d.fearMacroMade, d.healthstoneKept, d.fearMacroKept = nil, nil, nil, nil, nil, nil
    for _, n in ipairs(names) do _G[n] = saved[n] end
    return table.concat(out, " ; ")
end""")()
make = "#showtooltip Create Healthstone|/use [combat] Lesser Healthstone|/cast Create Healthstone"
assert str(r) == ("none low ; " + make + " true ; #showtooltip|/use item:5512 ; #showtooltip|/use [combat] item:5512|/cast [nocombat] Create Healthstone true ; #showtooltip|/use item:19007 ; true ; #showtooltip|/use item:9421 ; /dance yours ; none deleted ; "
                  "#showtooltip|/use item:9421 ok ; true ; 121nil ; 0From level 8 ; "
                  "Fear #showtooltip Fear|/cast [@mouseover,harm,nodead][] Fear trueChoose button ; /cast Fear yours ; "
                  "5,30,64 ; 0wait ; 0 ; 1FearFearspellnilok ; 1deleted ; yours ; /cast Fearyours"), r
print("Warlock macros: Healthstone uses the best, else makes one; Fear on the mouse-over, else the target; put on a button; back by itself when the game lost it: OK")
# The demons' macros: summon, or the demon's ability while it is out; the demon's kind in the game's language once it was seen; yours are left alone
r = L("""function()
    local UF, out = UbermocForever, {}
    local V, S = UF.Demons.void, UF.Demons.succubus
    local names = { "UnitClass", "C_SpellBook", "C_Spell", "GetNumMacros", "GetMacroInfo", "CreateMacro", "EditMacro", "MacroFrame", "InCombatLockdown", "UnitGUID", "UnitCreatureFamily" }
    local saved, spells, macros, pet, kind = {}, {}, {}, nil, nil
    for _, n in ipairs(names) do saved[n] = _G[n] end
    UnitClass = function() return "Warlock", "WARLOCK" end
    UnitGUID = function(u) if u == "pet" then return pet end return "Player-test" end
    UnitCreatureFamily = function() return kind end
    InCombatLockdown = function() return false end
    C_SpellBook = { IsSpellKnown = function(id) return spells[id] or false end }
    C_Spell = { GetSpellName = function(id) return ({ [697] = "Summon Voidwalker", [712] = "Summon Succubus", [7812] = "Sacrifice", [6358] = "Seduction", [689] = "Drain Life" })[id] end }
    GetNumMacros = function() return 1, #macros end
    GetMacroInfo = function(i) local m = macros[i - 120]; if m then return m.name, 1, m.body end end
    CreateMacro = function(n, _, b) macros[#macros + 1] = { name = n, body = b }; return 120 + #macros end
    EditMacro = function(i, _, _, b) macros[i - 120].body = b; return i end
    MacroFrame = nil
    UF.Macros._ready()
    local function text(i) return macros[i] and macros[i].name .. ":" .. macros[i].body:gsub("\\n", "|") or "none" end
    V.update(); S.update(); out[#out + 1] = #macros .. V.buttonText() .. S.buttonText()
    spells[697] = true; V.update(); S.update(); out[#out + 1] = text(1) .. tostring(V.ours(macros[1].body)) .. #macros
    spells[712] = true; S.update(); out[#out + 1] = text(2) .. tostring(S.ours(macros[2].body)) .. tostring(V.ours(macros[2].body))
    pet, kind = "Pet-0-1-0-1-1860-0A", "Leerwandler"; V.update(); out[#out + 1] = text(1) .. V.state
    pet, kind = "Pet-0-1-0-1-416-0A", "Wichtel"; V.update(); S.update(); out[#out + 1] = tostring(macros[1].body:find("Leerwandler") ~= nil) .. tostring(macros[2].body:find("Wichtel"))
    macros[1].body = "/cast Summon Voidwalker"; V.update(); out[#out + 1] = macros[1].body .. V.state
    -- Drain Life: pressing it again does not start it over
    local L = UF.DrainLife
    macros = {}; L.update(); out[#out + 1] = #macros .. L.buttonText()
    spells[689] = true; L.update(); out[#out + 1] = text(1) .. tostring(L.ours(macros[1].body)) .. tostring(UF.Fear.ours(macros[1].body))
    macros[1].body = "#showtooltip Drain Life\\n/cast [nochanneling:Drain Life] Drain Life"; L.update(); out[#out + 1] = text(1)      -- the one of 1.4.103
    macros[1].body = "/cast Drain Life"; L.update(); out[#out + 1] = macros[1].body .. L.state
    local d = UF.DB()
    d.drainMacroMade, d.drainMacroKept, L.state = nil, nil, "wait"
    d.demonKinds, d.voidMacroMade, d.voidMacroKept, d.succubusMacroMade, d.succubusMacroKept = nil, nil, nil, nil, nil
    V.state, S.state = "wait", "wait"
    for _, n in ipairs(names) do _G[n] = saved[n] end
    return table.concat(out, " ; ")
end""")()
assert str(r) == ("0From level 10From level 20 ; Voidwalker:#showtooltip|/cast [pet:Voidwalker] Sacrifice; Summon Voidwalkertrue1 ; "
    "Succubus:#showtooltip|/cast [pet:Succubus][pet:Incubus] Seduction; Summon Succubustruefalse ; "
    "Voidwalker:#showtooltip|/cast [pet:Leerwandler] Sacrifice; Summon Voidwalkerok ; truenil ; /cast Summon Voidwalkeryours ; "
    "0From level 14 ; Drain Life:#showtooltip Drain Life|/petattack|/cast [nochanneling:Drain Life] Drain Lifetruefalse ; Drain Life:#showtooltip Drain Life|/petattack|/cast [nochanneling:Drain Life] Drain Life ; /cast Drain Lifeyours"), r
print("Demon macros: summon, or Sacrifice and Seduction while the demon is out: OK")
# Cinematic: the minimap is hidden for a talk (its marks do not fade), and parts with an opacity of their own go to 0 with the rest
r = L("""function()
    local UF, out = UbermocForever, {}
    local C, F, saved = UF.Cinematic, UF.Fade, Minimap
    local up = true
    Minimap = { IsShown = function() return up end, Hide = function() up = false end, Show = function() up = true end }
    C._mapAway(true); out[#out + 1] = tostring(up)
    C._mapAway(false); out[#out + 1] = tostring(up)
    up = false; C._mapAway(true); C._mapAway(false); out[#out + 1] = tostring(up)      -- hidden by the player: stays hidden
    Minimap = saved
    local d = UF.DB()
    local fade, hiding = d.fade, C.hiding
    d.fade = { tr_quest = { idle = 0.4, combat = 0.4, flight = 0.4 } }
    C.hiding = function() return false end; out[#out + 1] = tostring(F.target("tr_quest", { idle = true }))
    C.hiding = function() return true end; out[#out + 1] = tostring(F.target("tr_quest", { idle = true })) .. tostring(F.target("tr_ach", { idle = true }))
    d.fade, C.hiding = fade, hiding
    return table.concat(out, ",")
end""")()
assert str(r) == "false,true,false,0.4,0nil", r
print("Cinematic: the minimap and the quest tracker's parts are hidden for a talk: OK")
# Quest window: the prompts inside it, and the coin on the reward that sells for the most
r = L("""function()
    local UF, out = UbermocForever, {}
    local D, B = UF.DialogButtons, UF.BestReward
    local function show(t) local k = {}; for p, v in pairs(t) do k[#k + 1] = p .. "=" .. v end; table.sort(k); return table.concat(k, " ") end
    local t = { PAD1 = "Select", PAD2 = "Decline", PAD3 = "Right-click", PADLTRIGGER = "", PADRTRIGGER = "Scroll", PADDUP = "Move" }
    out[#out + 1] = show(D.rest(t, { PAD1 = true, PAD2 = true }))
    local function atMost(n) return function(x) local c = 0; for _ in pairs(x) do c = c + 1 end; return c <= n end end
    out[#out + 1] = show(D.fitting(D.rest(t, {}), atMost(4))) .. " | " .. show(D.fitting(D.rest(t, {}), atMost(2)))
    local function best(list) local b = B.best(list); return b and ((b[1] and "1" or "") .. (b[2] and "2" or "") .. (b[3] and "3" or "")) or "none" end
    out[#out + 1] = best({ { price = 10, count = 1 }, { price = 3, count = 5 }, { price = 12 } })     -- a stack counts whole
        .. best({ { price = 9 }, { price = 9 } }) .. best({ { price = 9 }, { count = 1 } }) .. best({ { price = 9 } }) .. best({ { price = 9 }, { price = 9 }, { price = 0 } })
    return table.concat(out, " ; ")
end""")()
assert str(r) == ("PADDUP=Move PADLTRIGGER= PADRTRIGGER=Scroll ; PAD1=Select PAD2=Decline PADLTRIGGER= PADRTRIGGER=Scroll | PAD1=Select PAD2=Decline ; "
                  "2nonenonenone12"), r
# the whole window, with stand-ins that keep their size: the accept page, a highlighted reward on the choosing page, and cinematic mode off
r = L("""function()
    local UF, out = UbermocForever, {}
    local D, G, make = UF.DialogButtons, UF.GameNav, CreateFrame
    local function sized(f, w)
        local sc = 1
        f.GetWidth = function() return w end; f.SetWidth = function(_, v) w = v end; f.SetSize = function(_, v) w = v end
        f.GetScale = function() return sc end; f.SetScale = function(_, v) sc = v end
        return f
    end
    CreateFrame = function(...) return sized(make(...), 0) end
    local names = { "QuestFrame", "QuestFrameAcceptButton", "QuestFrameCompleteQuestButton", "QuestFrameDeclineButton" }
    local saved, savedDirect, savedCloser, savedFocus = {}, G.direct, G.dialogCloser, G.focusFrame
    for _, n in ipairs(names) do saved[n] = _G[n] end
    local function button(name, w)
        local b = sized(make("Button"), w)
        b.GetName = function() return name end
        local fs = { ClearAllPoints = function() end, SetPoint = function() end, GetStringWidth = function() return 50 end }
        b.GetFontString = function() return fs end
        return b
    end
    QuestFrame = sized(make("Frame"), 338)
    QuestFrameAcceptButton, QuestFrameDeclineButton = button("QuestFrameAcceptButton", 77), button("QuestFrameDeclineButton", 78)
    QuestFrameCompleteQuestButton = button("QuestFrameCompleteQuestButton", 120); QuestFrameCompleteQuestButton:Hide()
    local accept, decline, complete = QuestFrameAcceptButton, QuestFrameDeclineButton, QuestFrameCompleteQuestButton
    G.direct, G.focusFrame = accept, function() return nil end
    G.dialogCloser = function() return decline:IsShown() and decline or nil end
    local function prompts()
        local lg, k = D._strip(QuestFrame), {}
        for p, v in pairs(lg.legend.texts) do k[#k + 1] = p .. "=" .. v end
        table.sort(k)
        return table.concat(k, " ")
    end
    out[#out + 1] = tostring(D.takes(QuestFrame)) .. tostring(D.takes(UIParent)) .. tostring(D.takes(nil))
    D.hint(QuestFrame, { PAD1 = "Select", PAD2 = "Decline", PADLTRIGGER = "", PADRTRIGGER = "Scroll" })
    D._update()
    out[#out + 1] = accept:GetWidth() .. "/" .. decline:GetWidth() .. " " .. prompts()
    accept:Hide(); decline:Hide(); complete:Show()
    G.direct, G.focusFrame = nil, function() return UIParent end       -- a reward is highlighted: A picks it, it does not press Complete
    D.hint(QuestFrame, { PAD1 = "Select", PAD2 = "Close", PADLTRIGGER = "", PADRTRIGGER = "Scroll", PADDUP = "Move" })
    D._update()
    out[#out + 1] = accept:GetWidth() .. "/" .. complete:GetWidth() .. " " .. prompts()
    UF.DB().cinema = false
    D._update()
    out[#out + 1] = tostring(D.takes(QuestFrame)) .. decline:GetWidth() .. tostring(D._strip(QuestFrame):IsShown())
    UF.DB().cinema = nil
    D.hint(nil)
    for _, n in ipairs(names) do _G[n] = saved[n] end
    CreateFrame, G.direct, G.dialogCloser, G.focusFrame = make, savedDirect, savedCloser, savedFocus
    return table.concat(out, " ; ")
end""")()
assert str(r) == ("truefalsefalse ; 94/94 PADLTRIGGER= PADRTRIGGER=Scroll ; 77/120 PAD1=Select PAD2=Close PADDUP=Move PADLTRIGGER= PADRTRIGGER=Scroll ; false78false"), r
print("Quest window: prompts on its own buttons and bar, a coin on the best seller: OK")
# Cinematic: frames that ignore the interface fade are hidden for the talk and put back
r = L("""function()
    local UF = UbermocForever
    local C = UF.Cinematic
    local function frame(name, ignores, parent)
        local f = { alpha = 1, name = name, ignores = ignores, parent = parent }
        function f:IsShown() return true end
        function f:GetName() return self.name end
        function f:GetParent() return self.parent end
        function f:IsIgnoringParentAlpha() return self.ignores end
        function f:GetAlpha() return self.alpha end
        function f:SetAlpha(a) self.alpha = a end
        return f
    end
    local a = frame("PartyFrame", true, UIParent)       -- ignores the fade: hidden
    local b = frame("PlayerFrame", false, UIParent)     -- fades with UIParent: left alone
    local c = frame("UbermocForeverGameLegend", true, UIParent)   -- ours: stays
    local d = frame(nil, false, nil)                    -- not under UIParent at all: hidden
    local all = { a, b, c, d }
    EnumerateFrames = function(prev)
        if prev == nil then return all[1] end
        for i = 1, #all do if all[i] == prev then return all[i + 1] end end
    end
    C._sweep()
    local hidden = a.alpha .. b.alpha .. c.alpha .. d.alpha
    C._undim()
    return hidden .. "," .. a.alpha .. d.alpha
end""")()
assert str(r) == "0110,11", r
print("Cinematic: frames that ignore the fade are hidden and put back: OK")
# Cinematic: bar and edge settings step and wrap, and default to what it was before
r = L("""function()
    local C = UbermocForever.Cinematic
    UbermocForeverDB.cinemaBars, UbermocForeverDB.cinemaEdges = nil, nil
    local out = { C.barsName(), C.edgesName() }
    C.nextBars(); out[#out + 1] = C.barsName()
    C.nextBars(); out[#out + 1] = C.barsName()      -- wraps to Off
    C.nextEdges(); out[#out + 1] = C.edgesName()
    C.nextEdges(); out[#out + 1] = C.edgesName()    -- wraps to Off
    return table.concat(out, ",")
end""")()
assert str(r) == "Medium,Medium,Thick,Off,Wide,Off", r
print("Cinematic: bars and edges settings step and wrap: OK")
# Fading: the first active situation that has a value wins; Normal leaves an element alone; hide wins over everything; steps of 10 %
r = L("""function()
    local F = UbermocForever.Fade
    UbermocForeverDB.fade = nil
    local out = {}
    local function goal(key, a) local g = F.goal(key, a); return g == nil and "n" or string.format("%.1f", g) end
    local idleOnly = { combat = false, flight = false, idle = true }
    local inCombat = { combat = true, flight = false, idle = false }
    local flying = { combat = false, flight = true, idle = true }
    out[#out + 1] = goal("player", idleOnly)                 -- nothing set: left alone
    F.set("player", "idle", 0.3); F.set("player", "combat", 1); F.set("player", "flight", 0.1)
    out[#out + 1] = goal("player", idleOnly) .. goal("player", inCombat) .. goal("player", flying)
    F.set("player", "flight", nil)                             -- Normal for flight: falls to idle
    out[#out + 1] = goal("player", flying)
    F.toggleHide("player")
    out[#out + 1] = goal("player", inCombat)                 -- hidden for good
    F.toggleHide("player"); F.reset("player")
    F.turn("target", "idle", -1)                              -- from Normal, a step down is 100 %, a step up goes round to 0 %
    out[#out + 1] = F.percentText(F.value("target", "idle"))
    F.turn("target", "idle", 1); F.turn("target", "idle", 1); out[#out + 1] = F.percentText(F.value("target", "idle"))
    F.set("target", "idle", nil)
    out[#out + 1] = tostring(F.get("target"))                -- nothing left: the element is forgotten
    out[#out + 1] = F.percentText(nil)
    out[#out + 1] = #F.STATES
    return table.concat(out, ",")
end""")()
assert str(r) == "n,0.31.00.1,0.3,0.0,100%,0%,nil,Normal,3", r
print("Fading: situation priority, Normal, hide, steps: OK")
# Fading page: builds: presets, the picture, 12 groups (all closed), the lines of the chosen part
r = L("""function()
    local UF = UbermocForever
    UbermocForeverDB.fade = nil
    local P = UF.FadePage
    local page = P.build(UIParent, UIParent)
    local rows, cards, boxes, lines = P.navRows(), 0, 0, 0
    for _, row in ipairs(rows) do for _, b in ipairs(row) do
        if b.preset then cards = cards + 1 elseif b.part then boxes = boxes + 1 elseif b.spec then lines = lines + 1 end
    end end
    return tostring(page ~= nil) .. "," .. cards .. "," .. boxes .. "," .. (#rows - 1 - boxes - lines) .. "," .. lines
end""")()
assert str(r) == "true,4,9,12,6", r
print("Fading page builds: presets, picture, groups and lines: OK")
# two helpers of the tests below
L("""function()
    function nextOnly(dir)
        local G, at = UbermocForever.QuestGuide, 1
        for i, v in ipairs(G.ONLY) do if v == UbermocForever.DB().arrowOnly then at = i end end
        G.setOnly(G.ONLY[(at - 1 + dir) % #G.ONLY + 1])
    end
    function neverNames(FB)
        local out = {}
        for i, it in ipairs(FB.neverList()) do out[i] = it.name end
        return table.concat(out, "+")
    end
    -- the game's menu as a table: a list's lines by their text without colours
    function menuOf(list, owner)
        local m = { text = {}, run = {}, is = {} }
        local function plain(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
        list(owner, { CreateTitle = function(_, s) m.text[#m.text + 1] = "[" .. s .. "]" end, CreateDivider = function() end,
            CreateButton = function(_, s, fn) s = plain(s); m.text[#m.text + 1] = s; m.run[s] = fn end,
            CreateRadio = function(_, s, is, fn) m.text[#m.text + 1] = s; m.run[s], m.is[s] = fn, is end,
            CreateCheckbox = function(_, s, is, fn) m.text[#m.text + 1] = s; m.run[s], m.is[s] = fn, is end })
        return m
    end
end""")()
# Every page of settings builds, has a value on every line, and every line can be used without an error
r = L("""function()
    local UF = UbermocForever
    local saved = UbermocForeverDB
    local out = {}
    local class, macros = UnitClass, GetNumMacros
    for n, key in ipairs({ "screen", "quests", "combat", "bags", "game", "combat", "bags" }) do
        if n == 6 then      -- once more as a warlock, who has the macros on it
            UnitClass, GetNumMacros = function() return "Warlock", "WARLOCK" end, function() return 0, 0 end
        end
        UbermocForeverDB = { seedChecked = true }
        local p = UF.Pages.build[key](UIParent, UIParent)
        p.refresh()
        for i, b in ipairs(p.lines) do
            local sp = b.spec
            assert(type(b.label.__text) == "string" and b.label.__text ~= "", key .. " line " .. i .. " has no name")
            assert(type(b.value.__text) == "string" and b.value.__text ~= "", key .. " line " .. i .. " has no value")
            if sp.kind == "toggle" then
                local v = sp.get() and true or false
                sp.set(); assert((sp.get() and true or false) ~= v, key .. ": " .. b.label.__text .. " did not switch")
                sp.set(); assert((sp.get() and true or false) == v, key .. ": " .. b.label.__text .. " did not switch back")
            elseif sp.kind == "step" and b.label.__text ~= "Part" then
                local t = sp.text()
                sp.step(1); local t2 = sp.text(); sp.step(-1)
                assert(t2 ~= t, key .. ": " .. b.label.__text .. " did not change")
                assert(sp.text() == t or t == "Custom", key .. ": " .. b.label.__text .. " did not step back: " .. t .. " / " .. sp.text())
            end
        end
        out[#out + 1] = key .. #p.lines .. "/" .. #p.starts
    end
    UbermocForeverDB, UnitClass, GetNumMacros = saved, class, macros
    return table.concat(out, ",")
end""")()
assert str(r) == "screen31/4,quests22/3,combat19/4,bags32/5,game26/5,combat26/5,bags33/5", r
print("Pages: every line has a name and a value, switches and steps, and steps back to where it was: OK (%s)" % r)
# Descriptions (Describe.lua): a title and text per button; the bottom panel follows the controller highlight, with a default
# when nothing is highlighted or the highlighted button has none; the mouse tooltip uses the same words.
r = L("""function()
    local UF = UbermocForever
    local D, Nav = UF.Describe, UF.Nav
    local out = {}
    local function fs() local t = { text = "" }; t.SetText = function(self, v) t.text = v end; return t end
    local ti, tx = fs(), fs()
    local function vis(b) b.IsVisible = function() return true end; return b end
    local a, b, c = vis({}), vis({}), vis({})
    a.SetScript = function() end; b.SetScript = function() end; c.SetScript = function() end
    D.set(a, "Alpha", "What alpha does.")
    D.fn(b, function() return "Beta now", "Worked out." end)
    D.fn(c, function() error("a raising description") end)
    D.bind(ti, tx)
    out[#out + 1] = ti.text == D.DEFAULT_TITLE and tx.text == D.DEFAULT_TEXT and "default" or "no default"
    Nav.focus = nil
    Nav.SetFocus(a); out[#out + 1] = ti.text .. "/" .. tx.text
    Nav.SetFocus(b); out[#out + 1] = ti.text .. "/" .. tx.text
    Nav.SetFocus(c); out[#out + 1] = ti.text == D.DEFAULT_TITLE and "survived" or ti.text
    Nav.SetFocus(a); Nav.ClearFocus(); out[#out + 1] = ti.text == D.DEFAULT_TITLE and "cleared" or ti.text
    -- a focused button that is not shown gives the default, not its own text
    a.IsVisible = function() return false end
    Nav.SetFocus(a); out[#out + 1] = ti.text == D.DEFAULT_TITLE and "hidden" or ti.text
    -- the mouse: the panel follows it, no tooltip comes up, and a button that slides under a mouse lying still does not count
    local tip, cursor = 0, GetCursorPosition
    local x = 10
    GetCursorPosition = function() return x, 10 end
    GameTooltip = { SetOwner = function() tip = tip + 1 end, SetText = function() end, AddLine = function() end, Show = function() tip = tip + 1 end, Hide = function() end }
    a.IsVisible = nil
    local m = { SetScript = function(self, ev, fn) self[ev] = fn end }
    D.set(m, "Mouse title", "Mouse text")
    Nav.SetFocus(b); Nav.SetFocus(a)
    m.OnEnter(m); out[#out + 1] = ti.text
    x = 20; m.OnEnter(m); out[#out + 1] = ti.text .. "+" .. tx.text
    m.OnLeave(m); out[#out + 1] = ti.text
    m.OnEnter(m); Nav.SetFocus(b); out[#out + 1] = ti.text .. tip
    GetCursorPosition = cursor
    return table.concat(out, "|")
end""")()
assert str(r) == "default|Alpha/What alpha does.|Beta now/Worked out.|survived|cleared|hidden|Alpha|Mouse title+Mouse text|Alpha|Beta now0", r
print("Descriptions: the panel follows the highlight, defaults and raising descriptions are survived, and the mouse, without a tooltip: OK")
# Every line of every page, and every button of the Fading page, has a title and a text of its own
r = L("""function()
    local UF = UbermocForever
    local missing, total = {}, 0
    local function check(name, page, nav)
        for ri, row in ipairs(nav) do
            for ci, b in ipairs(row) do
                total = total + 1
                local t, x = UF.Describe.of(b)
                if not (type(t) == "string" and #t > 0 and type(x) == "string" and #x > 20) then
                    missing[#missing + 1] = name .. " row " .. ri .. " button " .. ci
                end
            end
        end
    end
    for key, build in pairs(UF.Pages.build) do check(key, nil, build(UIParent, UIParent).navRows()) end
    UF.FadePage.build(UIParent, UIParent);  check("Fading", UF.FadePage, UF.FadePage.navRows())
    return total .. ":" .. table.concat(missing, ",")
end""")()
n, _, gaps = str(r).partition(":")
assert int(n) > 40 and gaps == "", r
print("Descriptions: every line and button of the pages has a title and a text (%s): OK" % n)
# Chat edit box on top (ChatEdit.lua): the game's anchors from the XML when Off, above the dock / the tab when On, never in combat
r = L("""function()
    local UF = UbermocForever
    local CE = UF.ChatEdit
    local out = {}
    local function box()
        local b = { pts = {}, calls = 0, fail = false }
        b.ClearAllPoints = function() b.pts = {}; b.calls = b.calls + 1 end
        b.SetPoint = function(_, p, rel, rp, x, y)
            if b.fail then error("refused") end
            b.pts[#b.pts + 1] = p .. ">" .. tostring(rel.__n) .. ":" .. tostring(rp) .. ":" .. tostring(x) .. ":" .. tostring(y)
        end
        return b
    end
    local function win(n, docked)
        local f = { __n = n, isDocked = docked, editBox = box(), ScrollBar = { __n = n .. "Scroll" }, Background = { __n = n .. "Bg" },
                    GetName = function() return n end }
        _G[n] = f
        _G[n .. "Tab"] = { __n = n .. "Tab", GetHeight = function() return 30 end }
        return f
    end
    local w1, w2 = win("ChatFrame1", 1), win("ChatFrame2", nil)
    for i = 3, 10 do _G["ChatFrame" .. i] = nil end
    GENERAL_CHAT_DOCK = { __n = "Dock" }
    UF.Chat.cfg().editTop = nil
    out[#out + 1] = tostring(CE.on())
    -- nothing happens for a player who never turned it on
    CE._frame.__scripts.OnEvent(CE._frame, "PLAYER_REGEN_ENABLED"); CE._frame.__scripts.OnEvent(CE._frame, "UPDATE_CHAT_WINDOWS")
    out[#out + 1] = w1.editBox.calls .. w2.editBox.calls
    -- On: the docked window sits above the dock, the floating one above its tab (30 high) on its background
    CE.toggle()
    out[#out + 1] = table.concat(w1.editBox.pts, ",")
    out[#out + 1] = table.concat(w2.editBox.pts, ",")
    -- Off gives the game's own anchors back
    CE.toggle()
    out[#out + 1] = table.concat(w1.editBox.pts, ",")
    -- in combat nothing is written; it is done when the fight ends
    local inCombat, realCombat = true, InCombatLockdown
    InCombatLockdown = function() return inCombat end
    local before = w1.editBox.calls
    CE.toggle()
    out[#out + 1] = tostring(w1.editBox.calls == before) .. tostring(CE.pending)
    inCombat = false
    CE._frame.__scripts.OnEvent(CE._frame, "PLAYER_REGEN_ENABLED")
    out[#out + 1] = tostring(CE.pending) .. (w1.editBox.pts[1] or "")
    -- one window refusing does not stop the next one
    w1.editBox.fail = true
    CE.apply()
    w1.editBox.fail = false
    out[#out + 1] = tostring(#w2.editBox.pts)
    CE.toggle()
    InCombatLockdown = realCombat
    for i = 1, 2 do _G["ChatFrame" .. i] = nil; _G["ChatFrame" .. i .. "Tab"] = nil end
    GENERAL_CHAT_DOCK = nil
    return table.concat(out, "|")
end""")()
assert str(r) == ("false|00|BOTTOMLEFT>Dock:TOPLEFT:-3:2,BOTTOMRIGHT>Dock:TOPRIGHT:1:2|"
                  "BOTTOMLEFT>ChatFrame2Bg:TOPLEFT:-3:32,BOTTOMRIGHT>ChatFrame2Bg:TOPRIGHT:1:32|"
                  "TOPLEFT>ChatFrame1:BOTTOMLEFT:-5:-2,RIGHT>ChatFrame1Scroll:RIGHT:8:0|truetrue|"
                  "falseBOTTOMLEFT>Dock:TOPLEFT:-3:2|2"), r
print("Chat edit box on top: the game's own anchors when Off, above the dock or the tab when On, not in combat, one failure contained: OK")
# Options window: the triggers go through the pages, the highlight and the words on the right go with them, left and right change a value
r = L("""function()
    local UF = UbermocForever
    local w = UbermocForeverOptions
    UF.DB().vendor = nil
    w.showPage(1); w:Hide(); w:Show()
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    local Nav, D = UF.Nav, UF.Describe
    local pages = UF.optionsPages()
    local out = { UF.optionsPage() .. "of" .. #pages }
    press("PADLTRIGGER"); out[#out + 1] = pages[UF.optionsPage()].name            -- left of the first is the last
    press("PADRTRIGGER"); out[#out + 1] = pages[UF.optionsPage()].name            -- and back
    for i = 1, #pages do
        press("PADRTRIGGER")
        local f = Nav.focus
        assert(f and f:IsVisible() and D.of(f), "page " .. pages[UF.optionsPage()].name .. " starts with no highlight or no words")
    end
    UF.DB().optPlace = nil
    w.showPage(6)                                                                  -- Bags and gear: a list of closed headings
    local function here() return Nav.focus.label.__text end
    local function count() return #pages[UF.optionsPage()].built.navRows() end
    out[#out + 1] = here() .. count()
    press("PADRSHOULDER"); out[#out + 1] = here() .. count()                       -- the bumpers open a section, on its first line
    press("PADRSHOULDER"); out[#out + 1] = here() .. count()                       -- the next one, and the one before closes
    press("PADLSHOULDER"); press("PADDDOWN"); press("PADDDOWN"); out[#out + 1] = here()
    local before = UF.Vendor.cfg().sell
    press("PAD1"); out[#out + 1] = tostring(UF.Vendor.cfg().sell ~= before)        -- A switches
    press("PADDLEFT"); out[#out + 1] = tostring(UF.Vendor.cfg().sell == before)    -- so do left and right
    w:Hide(); w:Show(); out[#out + 1] = here()                                     -- closed and opened: the same line
    w.showPage(7); w.showPage(6); out[#out + 1] = here()
    for _ = 1, 3 do press("PADDUP") end; out[#out + 1] = here(); press("PAD1"); out[#out + 1] = here() .. count(); press("PADDRIGHT"); out[#out + 1] = count(); press("PADDLEFT"); out[#out + 1] = count()
    UF.GamepadBar.cfg().on = false
    w.showPage(2); press("PAD1")                                                   -- Bars and chat: with the bar off its lines are left out
    press("PADDDOWN"); press("PADDDOWN"); out[#out + 1] = here()
    press("PADDUP"); press("PAD1"); press("PADDDOWN"); out[#out + 1] = here()      -- switched on: they are there
    local size = UF.GamepadBar.cfg().size
    press("PADDRIGHT"); press("PADDRIGHT"); press("PAD3"); out[#out + 1] = tostring(UF.GamepadBar.cfg().size - size)   -- up, up, X down
    press("PADDLEFT")
    -- the line under the highlight goes away: the one before it takes the highlight
    UF.GamepadBar.cfg().on = false; UF.RefreshOptions(); out[#out + 1] = here()
    UF.DB().gbar, UF.DB().optPlace = nil, nil
    w.showPage(1)
    return table.concat(out, ",")
end""")()
assert str(r) == "1of7,Game,Binds,Loot and vendors5,Fast loot10,Save auction prices9,Sell grey items,true,true,Sell grey items,Sell grey items,Loot and vendors,Loot and vendors5,10,5,Move the bars,Button size,1,Gamepad bar", r
print("Options: tabs, headings, left and right change values, the highlight follows the page: OK")
# Fading: the lines of a part, B back to the part, X undoes, Y hides; presets keep your own settings
r = L("""function()
    local UF = UbermocForever
    local F, P, Nav = UF.Fade, UF.FadePage, UF.Nav
    local w = UbermocForeverOptions
    local d = UF.DB()
    d.fade, d.fadePreset, d.fadeOwn = { player = { idle = 0.7 }, chat = { idle = 0.2 } }, nil, nil
    w:Hide(); w:Show(); w.showPage(3)
    local function press(key)
        local b = _G["UbermocForeverNav_" .. key]
        b.__scripts.OnClick(b, "LeftButton", true)
        b.__scripts.OnClick(b, "LeftButton", false)
    end
    local out = { Nav.focus.pick.key }
    press("PAD1"); out[#out + 1] = Nav.focus.label.__text                          -- A: to the part's lines
    press("PADDDOWN"); press("PADDDOWN"); out[#out + 1] = Nav.focus.label.__text
    press("PADDRIGHT"); press("PADDRIGHT"); out[#out + 1] = tostring(F.value("player", "idle"))
    press("PAD2"); out[#out + 1] = Nav.focus.pick.key .. tostring(w:IsShown())      -- B: back to the part, the window stays
    press("PAD3"); out[#out + 1] = tostring(F.value("player", "idle"))              -- X: both steps are one change
    press("PAD4"); out[#out + 1] = tostring(F.hidden("player")); press("PAD3"); out[#out + 1] = tostring(F.hidden("player"))
    F.applyPreset("quiet"); out[#out + 1] = F.preset() .. tostring(F.value("target", "idle")) .. tostring(F.value("chat", "idle"))
    F.set("target", "idle", 1)
    F.applyPreset("fight"); out[#out + 1] = tostring(F.value("target", "idle"))
    F.applyPreset("own"); out[#out + 1] = F.preset() .. tostring(F.value("player", "idle")) .. tostring(F.value("target", "idle")) .. tostring(d.fadeOwn)
    F.undo(); F.undo(); F.undo(); out[#out + 1] = F.preset() .. tostring(F.value("target", "idle"))
    F.undo(); out[#out + 1] = F.preset() .. tostring(F.value("player", "idle"))
    F.resetAll(); out[#out + 1] = tostring(F.value("player", "idle")) .. tostring(F.value("chat", "idle")); F.undo(); out[#out + 1] = tostring(F.value("player", "idle"))
    press("PAD2"); out[#out + 1] = tostring(w:IsShown())                            -- B on a part closes
    d.fade, d.fadePreset, d.fadeOwn = nil, nil, nil
    w:Show(); w.showPage(1)
    return table.concat(out, ",")
end""")()
assert str(r) == "player,In combat,Out of combat,0.9,playertrue,0.7,true,false,quiet0.40.2,0,own0.7nilnil,quiet0.4,own0.7,nil0.2,0.7,false", r
print("Fading: A to the lines, B back, X undo, Y hide, presets keep your own settings, undo goes back one by one: OK")
# Fading page: the D-pad moves by position, across the left list and the right pane
r = L("""function()
    local P = UbermocForever.FadePage
    -- left list buttons at x 100, right pane buttons at x 400; y grows upward
    local L1, L2, L3 = { n = "L1" }, { n = "L2" }, { n = "L3" }
    local R1, R2 = { n = "R1" }, { n = "R2" }
    local cands = { { b = L1, cx = 100, cy = 300 }, { b = L2, cx = 100, cy = 270 }, { b = L3, cx = 100, cy = 240 },
                    { b = R1, cx = 400, cy = 290 }, { b = R2, cx = 400, cy = 200 } }
    local function from(b, dir)
        local c; for _, x in ipairs(cands) do if x.b == b then c = x end end
        local others = {}; for _, x in ipairs(cands) do if x.b ~= b then others[#others + 1] = x end end
        local n = P.pick(others, c.cx, c.cy, dir)
        return n and n.n or "none"
    end
    return from(L2, "RIGHT") .. "," .. from(R1, "LEFT") .. "," .. from(L1, "DOWN") .. "," .. from(L3, "UP") .. "," .. from(R2, "UP") .. "," .. from(L1, "UP")
end""")()
assert str(r) == "R1,L1,L2,L2,R1,none", r
print("Fading page: moving by position across both columns: OK")
# Legends: shrink to fit the room they have, never below 75 %
r = L("""function()
    local f = UbermocForever.legendScale
    local function s(total, max) return string.format("%.2f", f(total, max)) end
    return s(300, 400) .. "," .. s(500, 400) .. "," .. s(500, nil) .. "," .. s(900, 400)
end""")()
assert str(r) == "1.00,0.80,1.00,0.75", r
print("Legends: shrink to fit, no further than 75 %: OK")
# Legends in the game's own look: pictures at one size, two buttons of one thing joined, the footer art, and the bar hangs under the window's tabs
r = L("""function()
    local UF = UbermocForever
    local G, out = UF.GameNav, {}
    local savedG, savedT, savedC = UF.glyph, C_Texture, CreateFrame
    UF.glyph = function(pad) return "|A:" .. pad .. "_64:24:24|a" end
    local t = { PAD1 = "Select", PADLSHOULDER = "", PADRSHOULDER = "Tab", PADLTRIGGER = "", PAD2 = "" }
    out[#out + 1] = UF.legendItem(t, "PAD1")
    out[#out + 1] = tostring(UF.legendItem(t, "PADLSHOULDER")) .. UF.legendItem(t, "PADRSHOULDER")
    out[#out + 1] = tostring(UF.legendItem(t, "PADLTRIGGER") ~= nil) .. tostring(UF.legendItem(t, "PAD3"))      -- a left one with no partner is not lost
    UF.glyph = savedG
    local function art()
        local set = {}
        local f = { CreateTexture = function() return { SetAllPoints = function() end, SetAtlas = function(_, a) set[#set + 1] = a end } end }
        return UF.footerArt(f) .. #set
    end
    C_Texture = { GetAtlasInfo = function() return {} end }; out[#out + 1] = art()
    C_Texture = { GetAtlasInfo = function() return nil end }; out[#out + 1] = art()
    C_Texture = savedT
    local function box(l, b, w, h) return { GetCenter = function() return l + w / 2, b + h / 2 end, GetWidth = function() return w end, GetHeight = function() return h end, GetEffectiveScale = function() return 1 end } end
    local w = box(20, 300, 340, 400)
    out[#out + 1] = G.tabsBelow(w, { { buttons = { box(30, 270, 70, 32), box(100, 272, 70, 30) } } })      -- tabs hanging under the window
        .. "," .. G.tabsBelow(w, { { buttons = { box(30, 660, 70, 32), box(100, 660, 70, 32) } } })        -- tabs along its top
        .. "," .. G.tabsBelow(w, { { buttons = { box(600, 270, 70, 32) } } }) .. "," .. G.tabsBelow(w, {})  -- another window's, none
    return table.concat(out, " ; ")
end""")()
assert str(r) == ("|A:PAD1_64:20:20|a Select ; nil|A:PADLSHOULDER_64:20:20|a / |A:PADRSHOULDER_64:20:20|a Tab ; truenil ; footer2 ; dialog0 ; 30.0,0,0,0"), r
print("Legends: the game's footer art, paired buttons joined, under the window's tabs: OK")
# Legends: one row when it fits, else a grid of equal cells filled evenly (3 + 3, never 4 + 2), left edges lined up
r = L("""function()
    local g = UbermocForever.legendGrid
    local function show(grid)
        local parts = {}
        for _, it in ipairs(grid.items) do parts[#parts + 1] = it.row .. "@" .. it.x end
        return grid.rows .. "r w" .. grid.width .. ":" .. table.concat(parts, " ")
    end
    local w6 = { 70, 60, 110, 100, 100, 60 }
    local out = {}
    out[#out + 1] = show(g(w6, nil, 14))        -- no limit: one row, following each other
    out[#out + 1] = show(g(w6, 700, 14))        -- the whole row fits in 700
    out[#out + 1] = show(g(w6, 400, 14))        -- cells of 110: 3 across, 2 rows
    out[#out + 1] = show(g(w6, 500, 14))        -- room for 4 across would be 4 + 2: it is 3 + 3
    out[#out + 1] = show(g({ 70, 60, 110, 100, 100 }, 260, 14))   -- 5 items, 2 across would be 3 rows
    out[#out + 1] = show(g({ 90 }, 10, 14))     -- one wide item: still shown, one row
    out[#out + 1] = show(g({}, 100, 14))        -- nothing
    return table.concat(out, "|")
end""")()
assert str(r) == ("1r w570:0@0 0@84 0@158 0@282 0@396 0@510|"
                  "1r w570:0@0 0@84 0@158 0@282 0@396 0@510|"
                  "2r w358:0@0 0@124 0@248 1@0 1@124 1@248|"
                  "2r w358:0@0 0@124 0@248 1@0 1@124 1@248|"
                  "3r w234:0@0 0@124 1@0 1@124 2@0|"
                  "1r w90:0@0|1r w1:"), r
print("Legends: a row when it fits, else an evenly filled grid of equal cells: OK")
# Character window: A on a gear slot clicks its popout button (opens the equipment flyout) when it has items to offer
r = L("""function()
    local G = UbermocForever.GameNav
    local items = {}
    local pop = { n = "pop" }
    local parent = { flyoutSettings = { getItemsFunc = function(id, t) for k, v in pairs(items) do t[k] = v end end } }
    local slot = { popoutButton = pop, GetParent = function() return parent end, GetID = function() return 1 end }
    local out = {}
    out[#out + 1] = tostring((G.flyoutOpener(slot)))                 -- nothing fits: nil
    items = { [100] = 5 }
    out[#out + 1] = G.flyoutOpener(slot) == pop and "pop" or "no"   -- something fits: the popout button
    InRepairMode = function() return true end
    out[#out + 1] = tostring((G.flyoutOpener(slot)))                 -- repair mode: left alone
    InRepairMode = nil
    out[#out + 1] = tostring((G.flyoutOpener({ GetParent = function() return parent end })))   -- a button with no popout: nil
    return table.concat(out, ",")
end""")()
assert str(r) == "nil,pop,nil,nil", r
print("Character window: A on a gear slot opens the equipment flyout: OK")
# Cinematic: the "experimental feature" popup is closed (accepted) only while our own settings change
r = L("""function()
    local C = UbermocForever.Cinematic
    local hidden = {}
    StaticPopup_Hide = function(w) hidden[#hidden + 1] = w end
    local realTime = GetTime
    GetTime = function() return 1000 end                    -- long after any earlier guard
    local a = C.onPopup("EXPERIMENTAL_CVAR_WARNING")        -- no guard: left alone
    C.guard(3)
    local b = C.onPopup("EXPERIMENTAL_CVAR_WARNING")        -- while we change settings: closed
    local c = C.onPopup("SOMETHING_ELSE")                   -- another popup: left alone
    GetTime = realTime
    return tostring(a) .. tostring(b) .. tostring(c) .. #hidden
end""")()
assert str(r) == "falsetruefalse1", r
print("Cinematic: the experimental camera popup is accepted by itself: OK")
# Fading: parts are found by dotted path, become independent of their parent while they have a setting, and copy / paste / apply work
r = L("""function()
    local F = UbermocForever.Fade
    UbermocForeverDB.fade = nil
    local out = {}
    local function frame()
        local f = { alpha = 1, ignore = false }
        function f:SetAlpha(a) self.alpha = a end
        function f:IsIgnoringParentAlpha() return self.ignore end
        function f:SetIgnoreParentAlpha(v) self.ignore = v end
        return f
    end
    local cap = frame()
    MainActionBar = { EndCaps = { LeftEndCap = cap } }
    out[#out + 1] = tostring(F._frameOf("MainActionBar.EndCaps.LeftEndCap") == cap)
    out[#out + 1] = tostring(F._frameOf("MainActionBar.EndCaps.Nope") == nil)
    F._apply("mb_leftcap", 0.4, true)                           -- a part with a setting: independent, own opacity
    out[#out + 1] = tostring(cap.ignore) .. cap.alpha
    F._apply("mb_leftcap", 1, false)                            -- setting cleared: back to following its parent
    out[#out + 1] = tostring(cap.ignore) .. cap.alpha
    local n, total = F.found(F.byKey.mb_leftcap)
    out[#out + 1] = n .. "/" .. total
    out[#out + 1] = F.found(F.byKey.mb_rightcap) .. ""           -- not defined in the test: 0
    -- copy, paste, apply to the whole list (the Main bar parts list has 5 elements)
    F.set("mb_leftcap", "idle", 0.2); F.set("mb_leftcap", "combat", 1)
    F.copy("mb_leftcap")
    F.paste("mb_rightcap")
    out[#out + 1] = F.percentText(F.value("mb_rightcap", "idle")) .. F.percentText(F.value("mb_rightcap", "combat"))
    local others = F.applyToList("mb_leftcap")
    out[#out + 1] = others .. F.percentText(F.value("mainbar", "idle"))
    F.resetAll()
    out[#out + 1] = tostring(F.get("mainbar"))
    return table.concat(out, ",")
end""")()
assert str(r) == "true,true,true0.4,false1,1/1,0,20%100%,420%,nil", r
print("Fading: parts by path, independent of their parent, copy / paste / apply to the list: OK")
# Fading: the universal mouse-over opacity only ever raises an element, and never one that is hidden for good
r = L("""function()
    local F = UbermocForever.Fade
    UbermocForeverDB.fade = nil; UbermocForeverDB.fadeMouse = nil
    local out = {}
    local idle = { combat = false, flight = false, idle = true }
    F.set("minimap", "idle", 0.2)
    out[#out + 1] = string.format("%.1f", F.wanted("minimap", idle, true))   -- no mouse setting: its own value
    F.setMouse(0.8)
    out[#out + 1] = string.format("%.1f", F.wanted("minimap", idle, true))   -- mouse over: raised to 80 %
    out[#out + 1] = string.format("%.1f", F.wanted("minimap", idle, false))  -- not over: its own value
    F.set("minimap", "idle", 0.9)
    out[#out + 1] = string.format("%.1f", F.wanted("minimap", idle, true))   -- already higher: kept
    F.set("minimap", "idle", 0.2); F.toggleHide("minimap")
    out[#out + 1] = string.format("%.1f", F.wanted("minimap", idle, true))   -- hidden for good: stays 0
    F.turnMouse(-1); out[#out + 1] = F.percentText(F.mouse())               -- 70 %
    F.setMouse(nil); out[#out + 1] = tostring(F.mouse())
    F.resetAll()
    return table.concat(out, ",")
end""")()
assert str(r) == "0.2,0.8,0.2,0.9,0.0,70%,nil", r
print("Fading: mouse-over opacity raises only, hidden stays hidden: OK")
# Fading: a part can have a mouse-over opacity of its own (the Chat page): own value, Off, or Same as the universal one
r = L("""function()
    local F = UbermocForever.Fade
    UbermocForeverDB.fade = nil; UbermocForeverDB.fadeMouse = nil; UbermocForeverDB.fadeMouseBy = nil
    local out = {}
    local idle = { combat = false, flight = false, idle = true }
    local function w(k) return string.format("%.1f", F.wanted(k, idle, true)) end
    F.set("chat", "idle", 0.2); F.set("minimap", "idle", 0.2)
    F.setMouse(0.8)
    out[#out + 1] = w("chat") .. "/" .. w("minimap")                 -- both follow the universal one
    F.setMouseOwn("chat", 0.5)
    out[#out + 1] = w("chat") .. "/" .. w("minimap")                 -- chat 0.5, minimap still 0.8
    F.turnMouseOwn("chat", 1); out[#out + 1] = F.percentText(F.mouse("chat"))   -- 60 %
    F.setMouseOwn("chat", false)
    out[#out + 1] = w("chat") .. "/" .. tostring(F.mouse("chat"))    -- Off for chat: its own 0.2, no mouse value
    F.setMouseOwn("chat", nil)
    out[#out + 1] = w("chat")                                        -- Same again: 0.8
    F.setMouseOwn("chat", 0.5); F.reset("chat")
    out[#out + 1] = tostring(F.mouseOwn("chat"))                     -- reset clears it
    F.setMouseOwn("chat", 0.5); F.toggleHide("chat")
    out[#out + 1] = w("chat")                                        -- hidden for good stays hidden
    F.resetAll(); UbermocForeverDB.fadeMouseBy = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "0.8/0.8,0.5/0.8,60%,0.2/nil,0.8,nil,0.0", r
print("Fading: a part's own mouse-over opacity, Off and Same, cleared by reset, hidden stays hidden: OK")
# PlateLevel (PlateLevel.lua): the level of a friendly player under the game's name-only setting, which the game itself hides.
# FAKE(C50): the stub UnitLevel returns a plain number (claim C50: no secret return) or a secret/odd value.
r = L("""function()
    local UF = UbermocForever
    local PL = UF.PlateLevel
    local out = {}
    local saved = { UnitLevel, issecretvalue, UnitIsPlayer, UnitCanAttack, UbermocForeverDB.plates }
    UbermocForeverDB.plates = nil
    local level = 37
    UnitLevel = function(u) if u == "boom" then error("restricted") end return level end
    out[#out + 1] = tostring(PL.levelText("x")) .. "/" .. tostring(PL.levelText("boom"))
    level = 0; out[#out + 1] = tostring(PL.levelText("x"))                  -- too high to tell
    level = -1; out[#out + 1] = tostring(PL.levelText("x"))
    level = "secret"; issecretvalue = function(v) return v == "secret" end
    out[#out + 1] = tostring(PL.levelText("x"))                              -- a secret is not read
    level = "text"; out[#out + 1] = tostring(PL.levelText("x"))              -- an odd answer is not shown
    issecretvalue = saved[2]
    level = 60
    -- showing: on for a wanted plate with the option on; cleared otherwise
    local made = {}
    local realMake = PL.make
    PL.make = function(uf)
        local fs = { shown = false }
        fs.Show = function() fs.shown = true end; fs.Hide = function() fs.shown = false end
        fs.SetText = function(_, t) fs.text = t end; fs.SetTextColor = function() end
        fs.IsShown = function() return fs.shown end
        fs.GetFont = function() return "Fonts/X.TTF", 9, "OUTLINE" end; fs.SetFont = function(_, f, h, fl) fs.font = f .. h .. fl end
        local o = { fs = fs }; made[#made + 1] = o; return o
    end
    local uf = {}
    PL.show(uf, "x", true)
    local fs = made[1].fs
    out[#out + 1] = tostring(fs.shown) .. ":" .. tostring(fs.text) .. ":" .. fs.font
    local setup = rawget(_G, "NamePlateSetupOptions")                       -- bigger nameplates: the level grows with the name
    rawset(_G, "NamePlateSetupOptions", { healthBarFontHeight = 20 }); PL.show(uf, "x", true); out[#out] = out[#out] .. ":" .. fs.font
    rawset(_G, "NamePlateSetupOptions", setup)
    PL.show(uf, "x", false); out[#out + 1] = tostring(fs.shown)             -- not a plate that needs it: cleared
    PL.show(uf, "x", true); PL.toggle(); PL.show(uf, "x", true)              -- option Off: cleared
    out[#out + 1] = tostring(fs.shown) .. ":" .. tostring(PL.enabled()) .. ":" .. #made
    PL.toggle()
    -- through Nameplates: a friendly player with Friendly name-only gets it; an enemy and a friendly NPC do not
    UbermocForeverDB.plates.friendly = true
    local isPlayer, attack = true, false
    UnitIsPlayer = function() return isPlayer end
    UnitCanAttack = function() return attack end
    local plate = { namePlateUnitToken = "nameplate1", UnitFrame = { unit = "nameplate1" } }
    local function shownOnPlate() local o = PL.piece(plate.UnitFrame); return tostring(o and o.fs.shown) end
    UF.Nameplates.style(plate)
    out[#out + 1] = shownOnPlate()
    isPlayer = false; UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate()   -- an NPC: ours, in the same place
    isPlayer = true; attack = true; UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate()   -- an enemy player
    attack = false; UbermocForeverDB.plates.friendly = false; UF.Nameplates.style(plate)
    out[#out + 1] = shownOnPlate()                                 -- Friendly name-only Off: the game shows it
    -- an enemy under Enemies: name only: ours, in the game's colour for it, the frame on the target, and the game's badge at alpha 0
    local badge = { a = 1, GetAlpha = function(s) return s.a end, SetAlpha = function(s, a) s.a = a end, GetDifficultyColor = function(_, d) return { r = d, g = 0, b = 0 } end }
    local cn, markup, border = C_NamePlate, rawget(_G, "CreateAtlasMarkup"), { SetVertexColor = function() end, Hide = function(s) s.on = false end }
    border.SetShown = function(s, on) s.on = on end
    local at = {}
    C_NamePlate = { GetNamePlateForUnit = function(u) return at[u] end }
    CreateAtlasMarkup = function() return "skull" end
    plate.UnitFrame.PlayerLevelDiffFrame = badge
    local o = PL.piece(plate.UnitFrame); o.border = border; o.fs.SetTextColor = function(_, c) o.red = c end
    UnitLevel = function(u) return u == "player" and 10 or level end
    attack, level = true, 13
    UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate() .. o.fs.text .. ":" .. o.red .. ":" .. badge.a .. tostring(border.on)
    at.target = plate; UF.Nameplates._frame.__scripts.OnEvent(nil, "PLAYER_TARGET_CHANGED"); out[#out + 1] = tostring(border.on)
    level = -1; UF.Nameplates.style(plate); out[#out + 1] = o.fs.text
    PL.toggleEnemy(); UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate() .. badge.a .. tostring(border.on); PL.toggleEnemy()
    UbermocForeverDB.plates.friendly = true; isPlayer = false
    UF.Nameplates.style(plate); attack = false; UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate() .. badge.a        -- the plate goes to an NPC
    PL.toggle(); UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate() .. badge.a; PL.toggle()       -- Off: the game's badge is back
    isPlayer = "secret"; issecretvalue = function(v) return v == "secret" end; UF.Nameplates.style(plate); out[#out + 1] = shownOnPlate() .. badge.a; issecretvalue = saved[2]
    C_NamePlate = cn; rawset(_G, "CreateAtlasMarkup", markup)
    PL.make = realMake
    UnitLevel, issecretvalue, UnitIsPlayer, UnitCanAttack = saved[1], saved[2], saved[3], saved[4]
    UbermocForeverDB.plates = saved[5]
    return table.concat(out, "|")
end""")()
assert str(r) == "37/nil|??|??|nil|nil|true:60:Fonts/X.TTF18THICKOUTLINE:Fonts/X.TTF23THICKOUTLINE|false|false:false:1|true|true|true|false|true13:3:0false|true|skull|false1false|true0|false1|false1", r
src = open(ADDON + "/PlateLevel.lua", encoding="utf-8").read()
for bad in ["hooksecurefunc", "OnUpdate", "SetAlpha", "UnitHealth", "UnitName", "GetText", "GetStringWidth"]:
    assert bad not in src, "PlateLevel.lua contains " + bad
assert '"SystemFont_NamePlate_Outlined"' in src, "the level has no outline"
print("PlateLevel: the level of a friendly player under name-only is drawn, secrets and errors are survived, an NPC's and an enemy's stand there too: OK")
# PlateQuest (PlateQuest.lua): a quest mark and the progress on nameplates. FAKE(C51): the stub UnitIsRelatedToActiveQuest returns a
# plain bool (claim C51: no secret return). FAKE(C53) FAKE(C55): the stub tooltip lines have the type and leftText
# of TooltipInfoSharedDocumentation.lua (QuestObjective 8, QuestTitle 17), and the objective text is the unit tooltip's "name: a/b".
r = L("""function()
    local UF = UbermocForever
    local PQ = UF.PlateQuest
    local out = {}
    local saved = { C_QuestLog, C_TooltipInfo, Enum, issecretvalue, C_NamePlate, UbermocForeverDB and UbermocForeverDB.plates }
    local related, lines = true, {}
    C_QuestLog = { UnitIsRelatedToActiveQuest = function(unit) if unit == "boom" then error("restricted") end return related end }
    C_TooltipInfo = { GetUnit = function() return { lines = lines } end }
    Enum = { TooltipDataLineType = { QuestObjective = 8, QuestTitle = 17 } }
    UbermocForeverDB.plates = nil
    local function line(t, text) return { type = t, leftText = text } end
    local function st(unit)
        local s = PQ.state(unit)
        if not s then return "none" end
        return (s.done and "done" or "open") .. ":" .. tostring(s.text)
    end
    lines = { line(17, "Kill them all"), line(8, "Defias Thug slain: 3/8") }
    out[#out + 1] = st("target")                                   -- open:3/8
    lines = { line(17, "Kill them all"), line(8, "Defias Thug slain: 8/8") }
    out[#out + 1] = st("target")                                   -- done
    lines = { line(8, "Boar Meat: 8/8"), line(8, "Boar Tusk: 2/4") }
    out[#out + 1] = st("target")                                   -- the first unfinished one
    lines = { line(8, "Escort progress: 45%") }
    out[#out + 1] = st("target")                                   -- a percent objective
    lines = { line(22, "Defias Thug"), line(8, "Defias Thug slain: 1/2"), line(18, "Friend") }
    out[#out + 1] = st("target")                                   -- other lines are ignored
    do      -- in a group: another one's progress does not count; a quest ready to hand in; an objective with no number
        local un = rawget(_G, "UnitName"); rawset(_G, "UnitName", function() return "Me" end)
        local ready = function(l) return l.ready end
        local function p(...) local s = PQ.parse({ ... }, ready); return tostring(s.any) .. tostring(s.done) .. tostring(s.text) end
        local t1, t2 = { type = 17, leftText = "A", ready = true }, { type = 17, leftText = "B", ready = false }
        assert(p(line(17, "x"), line(18, "Me"), line(8, "Thug: 8/8"), line(18, "Friend"), line(8, "Thug: 2/8")) == "truetruenil")
        assert(p(t1) == "truetruenil" and p(t1, line(8, "Speak to him")) == "truetruenil" and p(t2) == "truefalsenil")
        assert(p(t1, line(8, "Thug: 1/8"), t2, line(8, "Boar: 1/4")) == "truefalse1/4")
        assert(p({ type = 8, leftText = "Defeat him", completed = true }) == "truetruenil" and p({ type = 8, leftText = "Defeat him", completed = false }) == "truefalsenil")
        rawset(_G, "UnitName", un)
    end
    lines = {}
    out[#out + 1] = st("target")                                   -- related, but no objective line: marked, no text
    related = false
    out[#out + 1] = st("target")                                   -- not related: nothing
    related = true
    out[#out + 1] = st("boom")                                     -- a raising call: nothing
    issecretvalue = function(v) return v == "secret" end
    lines = { line(8, "secret") }
    out[#out + 1] = st("target")                                   -- a secret line is not read
    C_QuestLog = { UnitIsRelatedToActiveQuest = function() return "secret" end }
    out[#out + 1] = st("target")                                   -- a secret answer counts as no
    C_QuestLog = { UnitIsRelatedToActiveQuest = function() return related end }
    issecretvalue = saved[4]
    -- showing: the icon and the text follow the two settings; a finished unit is cleared
    local made = {}
    local realMake = PQ.make
    PQ.make = function(uf)
        local function piece(n) local p = { name = n, shown = false }; p.Show = function() p.shown = true end; p.Hide = function() p.shown = false end
            p.SetText = function(_, t) p.text = t end; p.ClearAllPoints = function() end; p.SetPoint = function() end; return p end
        local o = { icon = piece("icon"), text = piece("text") }
        made[#made + 1] = o
        return o
    end
    local uf = { unit = "target" }
    local shownPlate = { namePlateUnitToken = "target", UnitFrame = uf }
    C_NamePlate = { GetNamePlates = function() return { shownPlate } end, GetNamePlateForUnit = function() return nil end }
    lines = { line(8, "Defias Thug slain: 3/8") }
    PQ.show(uf, "target")
    local o = made[1]
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. tostring(o.text.shown) .. "/" .. tostring(o.text.text)
    PQ.toggle("text")
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. tostring(o.text.shown) .. "/" .. tostring(PQ.textEnabled())
    PQ.toggle("quest")                                              -- both off: nothing shown
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. tostring(o.text.shown) .. "/" .. tostring(PQ.enabled())
    PQ.toggle("quest"); PQ.toggle("text")                           -- back on
    PQ.show(uf, "target")
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. tostring(o.text.shown)
    lines = { line(8, "Defias Thug slain: 8/8") }
    PQ.show(uf, "target")
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. tostring(o.text.shown)    -- finished: cleared
    related = false; lines = { line(8, "x: 1/2") }
    PQ.show(uf, "target")
    out[#out + 1] = tostring(o.icon.shown) .. "/" .. #made           -- not related: still cleared, and the pieces were made once
    -- the events: a plate added is styled, a removed one cleared, a quest update asks again once
    related = true; lines = { line(8, "Defias Thug slain: 2/8") }
    local plate = { namePlateUnitToken = "nameplate1", UnitFrame = { unit = "nameplate1" } }
    C_NamePlate = { GetNamePlateForUnit = function(u) if u == "nameplate1" then return plate end end, GetNamePlates = function() return { plate } end }
    local ev = PQ._frame.__scripts.OnEvent
    ev(PQ._frame, "NAME_PLATE_UNIT_ADDED", "nameplate1")
    local q = __calls.timers or {}; __calls.timers = {}
    for _, fn in ipairs(q) do fn() end   -- the plate that appeared is styled in one deferred pass
    local o2 = made[2]
    out[#out + 1] = tostring(o2 and o2.icon.shown) .. "/" .. tostring(o2 and o2.text.text)
    ev(PQ._frame, "NAME_PLATE_UNIT_REMOVED", "nameplate1")
    out[#out + 1] = tostring(o2.icon.shown)
    PQ.make = realMake
    C_QuestLog, C_TooltipInfo, Enum, C_NamePlate = saved[1], saved[2], saved[3], saved[5]
    UbermocForeverDB.plates = saved[6]
    return table.concat(out, "|")
end""")()
assert str(r) == ("open:3/8|done:nil|open:2/4|open:45%|open:1/2|open:nil|none|none|open:nil|none|"
                  "true/true/3/8|true/false/false|false/false/false|true/true|false/false|false/1|true/2/8|false"), r
print("PlateQuest: related units are marked with their progress, finished and unrelated ones are not, secrets and errors are survived, the two options and the events work: OK")
src = open(ADDON + "/PlateQuest.lua", encoding="utf-8").read().replace('UnitName and plain(UnitName("player"))', "")      # your own name is never hidden
for bad in ["hooksecurefunc", "OnUpdate", "SetAlpha", "UnitHealth", "UnitName", "GetText", "GetStringWidth"]:
    assert bad not in src, "PlateQuest.lua contains " + bad
print("PlateQuest: no hook, no update loop, nothing read back, nothing written on a game frame: OK")
# PlateRare: the star beside a rare's name. FAKE: UnitClassification and the plate's frames.
r = L("""function()
    local UF, out = UbermocForever, {}
    local PR, N, PQ = UF.PlateRare, UF.Nameplates, UF.PlateQuest
    local saved = { UnitClassification, issecretvalue, UbermocForeverDB.plates, PR.make, PQ.make, PQ.state, C_NamePlate }
    issecretvalue = function(v) return v == "secret" end
    UbermocForeverDB.plates = nil
    local kind = "rare"
    UnitClassification = function(u) if kind == "raise" then error("no") end return kind end
    local function pic()
        local t = { points = 0 }
        function t:SetAtlas(a) self.atlas = a end
        function t:Show() self.shown = true end
        function t:Hide() self.shown = false end
        function t:IsShown() return self.shown end
        function t:ClearAllPoints() end
        function t:SetPoint(_, to) self.to = to end
        function t:SetText(s) self.text = s end
        return t
    end
    local made = 0
    PR.make = function() made = made + 1; return { icon = pic() } end
    local mark = { icon = pic(), text = pic() }
    PQ.make = function() return mark end
    PQ.state = function() return { text = "3/8" } end
    local game = { a = 0.7 }
    function game:GetAlpha() return self.a end
    function game:SetAlpha(v) self.a = v end
    local uf = { unit = "nameplate1", name = {}, ClassificationFrame = game }
    local plate = { namePlateUnitToken = "nameplate1", UnitFrame = uf }
    C_NamePlate = { GetNamePlateForUnit = function() return plate end, GetNamePlates = function() return { plate } end }
    N.style(plate)
    local star = PR.piece(uf)
    out[#out + 1] = tostring(star and star.shown) .. "/" .. tostring(star and star.atlas == PR.ART.rare) .. "/" .. game.a
    PQ.show(uf, "nameplate1")
    out[#out + 1] = tostring(mark.icon.to == star)                                   -- the quest mark goes left of the star
    kind = "rareelite"; N.style(plate); out[#out + 1] = tostring(star.atlas == PR.ART.rareelite) .. "/" .. made
    for _, k in ipairs({ "normal", "elite", "worldboss", "secret", "raise" }) do      -- the same plate, now something else
        kind = "rare"; N.style(plate); kind = k; N.style(plate)
        out[#out + 1] = tostring(PR.piece(uf)) .. "/" .. tostring(star.shown) .. "/" .. game.a
    end
    PQ.show(uf, "nameplate1"); out[#out + 1] = tostring(mark.icon.to == uf.name)
    kind = "rare"; N.style(plate); PR.toggle(); out[#out + 1] = tostring(star.shown) .. "/" .. game.a .. "/" .. tostring(PR.enabled())
    PR.toggle(); out[#out + 1] = tostring(star.shown) .. "/" .. game.a
    N._frame.__scripts.OnEvent(N._frame, "NAME_PLATE_UNIT_REMOVED", "nameplate1"); out[#out + 1] = tostring(star.shown) .. "/" .. game.a
    UnitClassification, issecretvalue, UbermocForeverDB.plates, PR.make, PQ.make, PQ.state, C_NamePlate = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7]
    return table.concat(out, "|")
end""")()
assert str(r) == "true/true/0|true|true/1|" + "nil/false/0.7|" * 5 + "true|false/0.7/false|true/0|false/0.7", r
print("PlateRare: rares and rare elites get their picture beside the name, the quest mark moves over, the game's own comes back, reused plates are cleared: OK")
# PlateKill: the option and its class-specific description. The fake UnitClass
# returns the same className/classFilename shape as UnitDocumentation.lua:911-927.
r = L("""function()
    local UF = UbermocForever
    local PK = UF.PlateKill
    local savedClass, savedSecret, savedDB, savedSpell = UnitClass, issecretvalue, UbermocForeverDB, C_Spell
    C_Spell = nil                       -- no localized name to be had: the English one stands in
    UbermocForeverDB = { seedChecked = true }
    issecretvalue = function() return false end
    local finishers = {
        WARRIOR = "Execute", PALADIN = "Hammer of Wrath", PRIEST = "Shadow Word: Death",
        WARLOCK = "Shadowburn", ROGUE = "Eviscerate", DRUID = "Ferocious Bite",
    }
    for token, name in pairs(finishers) do
        UnitClass = function() return token, token, 1 end
        local text = PK.description()
        assert(text:find(name, 1, true), token .. " description does not name " .. name)
        assert((text:find("DoTs", 1, true) ~= nil) == (token ~= "PALADIN") and text:find("casting", 1, true), token)
    end
    for _, token in ipairs({ "HUNTER", "MAGE", "SHAMAN" }) do
        UnitClass = function() return token, token, 1 end
        local text = PK.description()
        assert(text:find("DoTs", 1, true) and text:find("casting", 1, true), token)
        for name in pairs(finishers) do assert(not text:find(name, 1, true), token .. " mentions a finisher") end
    end
    -- A readable class name is a fallback when the filename is secret.
    issecretvalue = function(v) return v == "secret" end
    UnitClass = function() return "Warrior", "secret", 1 end
    assert(PK.description():find("Execute", 1, true), "class-name fallback")
    -- A secret class answer never reaches the class table as a key.
    UnitClass = function() return "secret", "secret", 1 end
    assert(PK.description():find("DoTs", 1, true), "secret class")
    UnitClass = function() error("restricted") end
    assert(PK.description():find("DoTs", 1, true), "raising UnitClass")
    -- The actual page row uses the dynamic description and the setting toggles both ways.
    issecretvalue = function() return false end
    UnitClass = function() return "Warrior", "WARRIOR", 1 end
    local page = UF.Pages.build.combat(UIParent, UIParent)
    local found = false
    for _, b in ipairs(page.lines) do
        if b.spec.label == "Kill marker" then
            found = true
            local _, text = UF.Describe.of(b)
            assert(text and text:find("Execute", 1, true), "page description")
        end
    end
    assert(found, "Kill marker row is missing")
    local before = PK.enabled()
    PK.toggle()
    assert(PK.enabled() ~= before, "Kill marker did not toggle")
    PK.toggle()
    assert(PK.enabled() == before, "Kill marker did not toggle back")
    UnitClass, issecretvalue, UbermocForeverDB, C_Spell = savedClass, savedSecret, savedDB, savedSpell
    return "ok"
end""")()
assert str(r) == "ok", r
print("PlateKill: class-specific descriptions, secret fallback, page row and on/off switch: OK")

# PlateKill, the tooltip texts. FAKE: the texts follow the client's classic wording; Forever's own wording of each spell is only
# known from the samples in ForeverPlusPlus' tests (Fireball, Shadow Word: Pain, Rip).
r = L("""function()
    local P = UbermocForever.PlateKill.parse
    local function s(t)
        local p = P(t)
        if not p then return "nil" end
        local pts = p.points and p.points[5]
        return tostring(p.direct) .. "/" .. tostring(p.dot) .. "/" .. tostring(p.dur) .. "/" .. tostring(p.extra)
            .. (pts and ("/" .. pts[1] .. "@" .. tostring(pts[2])) or "")
    end
    return table.concat({
        s("Hurls a fiery ball that causes 14 to 22 Fire damage and an additional 2 Fire damage over 4 sec."),
        s("Sends a shadowy bolt at the enemy, causing |cffffffff1,013|r to 1,100 Shadow damage."),
        s("A word of darkness that causes 30 Shadow damage over 18 sec."),
        s("Curses the target with doom, causing 3200 Shadow damage after 1 min."),
        s("Launches Arcane Missiles, causing 27 Arcane damage each second for 3 sec."),
        s("Transfers 15 health from the target to the caster every 3 sec.  Lasts 30 sec."),
        s("Attempt to finish off a wounded foe, causing 125 damage and converting each extra point of rage into 3 additional damage."),
        s("Finishing move that causes damage per combo point:\\n 1 point  : 6-10 damage\\n 2 points: 11-15 damage\\n 5 points: 26-30 damage"),
        s("Damage increases per combo point:\\n 1 point: 57 damage over 12 sec.\\n 5 points: 189 damage over 12 sec."),
        s("converts each extra point of energy into 0.7 additional damage. 1 point: 50-66 damage 5 points: 170-186 damage"),
        s("Causing 150% weapon damage. Stuns for 3 sec and increases damage taken."),
        s("Shields you, absorbing 300 damage."), s("Heals a friendly target for 100 to 120."), s(nil),
    }, "|")
end""")()
assert str(r) == ("14/2/4/nil|1013/nil/nil/nil|nil/30/18/nil|nil/3200/60/nil|nil/81.0/3/nil|nil/150.0/30/nil|125/nil/nil/3|"
    "nil/nil/nil/nil/26@nil|nil/nil/nil/nil/189@12|nil/nil/nil/0.7/170@nil|nil|nil|nil|nil"), r
print("PlateKill: the damage in a tooltip (low end of a range, over time, per combo point, per extra rage), other numbers left alone: OK")

# PlateKill, the marker, driven through its own event frame. FAKE: NPC GUIDs are secret in the first half (the plate token stands
# in), the health is only seen by the bars, and the spells' numbers are made up.
r = L("""function()
    local UF = UbermocForever
    local PK = UF.PlateKill
    local names = { "UbermocForeverDB", "issecretvalue", "C_Spell", "C_SpellBook", "UnitHealth", "UnitClass", "C_NamePlate", "GetTime",
        "CreateFrame", "UnitGUID", "UnitCanAttack", "UnitIsDead", "GetComboPoints", "UnitPower", "GetSpellBaseCooldown" }
    local saved = {}
    for _, n in ipairs(names) do saved[n] = _G[n] end
    local out, t, class, target, cp, rage = {}, 100, "WARLOCK", 1, 0, 40
    local function add(v) out[#out + 1] = tostring(v) end
    UbermocForeverDB = { seedChecked = true, plates = { kill = true } }
    issecretvalue = function(v) return v == "secret" end
    GetTime = function() return t end
    UnitClass = function() return class, class, 1 end
    local spell = { [172] = "Corruption", [6222] = "Corruption", [348] = "Immolate", [686] = "Shadow Bolt", [980] = "Bane of Agony",
        [603] = "Bane of Doom", [689] = "Drain Life", [17877] = "Shadowburn", [18867] = "Shadowburn", [2098] = "Eviscerate", [6760] = "Eviscerate", [1943] = "Rupture",
        [5308] = "Execute", [20658] = "Execute" }
    local text = { [172] = "causing 40 Shadow damage over 12 sec.", [6222] = "causing 60 Shadow damage over 15 sec.",
        [348] = "for 8 Fire damage and an additional 15 Fire damage over 15 sec.", [686] = "causing 20 to 26 Shadow damage.",
        [980] = "causing 84 Shadow damage over 24 sec.", [603] = "causing 3200 Shadow damage after 1 min.",
        [689] = "Transfers 10 health every second from the target to the caster.  Lasts 5 sec.",
        [17877] = "for 66 to 70 Shadow damage.", [18867] = "for 90 to 95 Shadow damage.",
        [2098] = "1 point: 6-10 damage\\n 3 points: 16-20 damage", [6760] = "1 point: 14-20 damage\\n 3 points: 36-44 damage",
        [1943] = "1 point: 40 damage over 8 sec\\n 3 points: 72 damage over 12 sec",
        [5308] = "causing 125 damage and converting each extra point of rage into 3 additional damage.",
        [20658] = "causing 200 damage and converting each extra point of rage into 6 additional damage." }
    local known, usable, poor = {}, true, false
    C_Spell = { GetSpellDescription = function(id) return text[id] end, GetSpellName = function(id) return spell[id] end,
        IsSpellUsable = function() return usable, poor end, GetSpellPowerCost = function() return { { type = 1, cost = 15 } } end }
    C_SpellBook = { IsSpellKnown = function(id) return known[id] == true end }
    GetSpellBaseCooldown = function() return 15000 end
    GetComboPoints = function() return cp end
    UnitPower = function(_, k) return k == 1 and rage or 0 end
    UnitCanAttack = function(_, u) return u ~= "nameplate3" end
    UnitIsDead = function() return false end
    UnitGUID = function() return "secret" end
    UnitHealth = function() return "secret" end
    local function obj()
        local o = { shown = true }
        return setmetatable(o, { __index = function(_, k)
            if k == "Show" then return function() o.shown = true end elseif k == "Hide" then return function() o.shown = false end
            elseif k == "SetMinMaxValues" then return function(_, lo, hi) o.lo, o.hi = lo, hi end
            elseif k == "SetValue" then return function(_, v) o.value = v end
            elseif k == "SetVertexColor" then return function(_, r) o.red = r end
            elseif k == "GetFrameLevel" then return function() return 1 end
            elseif k == "CreateTexture" or k == "GetStatusBarTexture" then return function() return obj() end end
            return function() end
        end })
    end
    CreateFrame = function() return obj() end
    local plates = {}
    for i = 1, 3 do plates[i] = { namePlateUnitToken = "nameplate" .. i, UnitFrame = { name = obj(), GetFrameLevel = function() return 1 end } } end
    C_NamePlate = { GetNamePlates = function() return plates end, GetNamePlateForUnit = function(u)
        if u == "target" then return plates[target] end
        return plates[tonumber(u:match("%d"))] end }
    local made, realMake = {}, PK.make
    PK.make = function(uf) local o = realMake(uf); made[uf] = o; return o end
    -- "plain skull's damage/red skull's damage" on a plate, - for a skull that is off
    local function on(i)
        local o = made[plates[i].UnitFrame]
        local function one(p) return p and p.on and p.bar.shown and p.clip.shown and p.bar.value == "secret" and p.bar.hi == p.bar.lo + 1 and tostring(p.bar.lo) or "-" end
        return one(o and o.dots) .. "/" .. one(o and o.press)
    end
    local ev = PK._frame.__scripts.OnEvent
    local function go(e, ...) ev(PK._frame, e, ...) end
    local function sentIt(id) go("UNIT_SPELLCAST_SENT", "player", "x", "g", id) end
    local function done(id) go("UNIT_SPELLCAST_SUCCEEDED", "player", "g", id) end
    local function look() PK.refresh(); return on(1) .. " " .. on(2) .. " " .. on(3) end
    PK.reset()
    add(look())                                          -- nothing cast, nothing known: no skull anywhere
    sentIt(172); done(172); add(look())                  -- Corruption on 1: 40 there, nothing on 2 and 3
    t = 106.1; add(look())                               -- two of four ticks gone: 20
    go("UNIT_TARGET", "nameplate2"); add(look())         -- somebody else changing target loses nothing
    sentIt(6222); done(6222); add(look())                -- the next rank replaces it: 60, not 80
    target = 2; add(look())                              -- another target: the DoT stays with enemy 1
    sentIt(686); go("UNIT_SPELLCAST_START", "player", "g", 686); add(look())      -- Shadow Bolt at 2: red, 20
    target = 1; add(look())                              -- turning away in mid cast: the bolt still goes to 2
    target = 2; go("UNIT_SPELLCAST_STOP", "player", "g", 686); done(686); add(look())    -- in the air: still red
    go("UNIT_COMBAT", "target", "WOUND", "", 22, 32); add(look())                 -- arrived: off
    sentIt(348); go("UNIT_SPELLCAST_START", "player", "g", 348); add(look())      -- Immolate: 8 + 15
    go("UNIT_SPELLCAST_INTERRUPTED", "player", "g", 348); add(look())
    sentIt(980); done(980); sentIt(603); done(603); add(look())                    -- one bane at a time: 3200, not 3284
    go("UNIT_COMBAT", "target", "RESIST", "", 0, 32); add(look())                  -- resisted: the old bane is still there
    go("UNIT_COMBAT", "target", "MISS", "", 0, 1); add(look())                     -- a missed swing says nothing about a bane
    go("UNIT_SPELLCAST_CHANNEL_START", "player", "g", 689); add(look())            -- Drain Life: 50 more while it lasts
    go("UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 689); add(look())
    known[17877], known[18867] = true, true; add(look())                           -- Shadowburn, the best known rank: 84 + 90
    usable = false; add(look()); poor = true; add(look()); usable, poor = true, false    -- cannot be used: off; only too little power: on
    done(18867); add(look()); t = t + 15.1; add(look())                            -- on cooldown, then back
    go("NAME_PLATE_UNIT_REMOVED", "nameplate2"); add(look())                       -- the token goes to another enemy: its DoTs are forgotten
    out[#out + 1] = "R"
    PK.reset(); class = "ROGUE"; target = 1; known[2098], known[6760] = true, true
    add(look()); cp = 3; add(look())                     -- no combo points: off; three: rank 2's 36
    sentIt(1943); cp = 0; done(1943); add(look())        -- Rupture with the three points it was sent with
    t = t + 13; add(look())                              -- run out
    out[#out + 1] = "W"
    PK.reset(); class = "WARRIOR"; known[5308], known[20658] = true, true; add(look())     -- 200 + 6 x (40 - 15)
    rage = "secret"; t = t + 2; add(look())              -- rage unreadable: the plain 200
    target = 3; add(look())                              -- a friendly target: never
    target = 1
    out[#out + 1] = "G"                                  -- readable GUIDs: the DoT comes back with the enemy's plate
    PK.reset(); class = "HUNTER"; UnitGUID = function(u) if u == "target" then u = "nameplate" .. target end return "guid-" .. u end
    sentIt(172); done(172); go("NAME_PLATE_UNIT_REMOVED", "nameplate1"); add(look())
    PK.toggle(); add(look()); PK.toggle(); add(look())   -- the switch
    add(rawget(made[plates[1].UnitFrame].press.skull, "red") == 1 and rawget(made[plates[1].UnitFrame].dots.skull, "red") == nil)
    PK.reset(); PK.make = realMake
    for _, n in ipairs(names) do _G[n] = saved[n] end
    return table.concat(out, "|")
end""")()
want = """-/- -/- -/-|40/- -/- -/-|20/- -/- -/-|20/- -/- -/-|60/- -/- -/-|60/- -/- -/-|60/- -/20 -/-|60/- -/- -/-|60/- -/20 -/-|60/- -/- -/-
60/- -/23 -/-|60/- -/- -/-|60/- 3200/- -/-|60/- 84/- -/-|60/- 84/- -/-|60/- 134/- -/-|60/- 84/- -/-|60/- 84/174 -/-|60/- 84/- -/-|60/- 84/174 -/-
60/- 84/- -/-|-/- 35/125 -/-|-/- -/90 -/-|R|-/- -/- -/-|-/36 -/- -/-|72/- -/- -/-|-/- -/- -/-|W|-/350 -/- -/-|-/200 -/- -/-|-/- -/- -/-
G|40/- -/- -/-|-/- -/- -/-|40/- -/- -/-|true""".replace("\n", "|")
assert str(r) == want, "\n" + str(r) + "\n" + want
# PlateKill, the place of the skull: the next free one in the row of debuff icons. FAKE: the row and its icons.
r = L("""function()
    local PK, out = UbermocForever.PlateKill, {}
    local realCreate = CreateFrame
    local visible, shown, scale = true, 0, 0.8
    local list = { stride = 3, IsVisible = function() return visible end }
    local kids = {}
    for i = 1, 5 do kids[i] = { IsShown = function() return i <= shown end } end
    list.GetChildren = function() return (table.unpack or unpack)(kids) end
    local name = {}
    local uf = { name = name, AurasFrame = { DebuffListFrame = list, auraItemScale = scale }, GetFrameLevel = function() return 1 end }
    local bars, moves = {}, 0
    local function obj()
        local o = {}
        return setmetatable(o, { __index = function(_, k)
            if k == "SetPoint" then return function(_, p, to, _, x, y) moves = moves + 1; o.at = p .. (to == list and " row " or to == name and " name " or " ? ") .. string.format("%.1f %.1f", x, y) end
            elseif k == "SetSize" then return function(_, w) o.w = w end
            elseif k == "CreateTexture" or k == "GetStatusBarTexture" then return function() return obj() end end
            return function() end
        end })
    end
    CreateFrame = function(kind) local o = obj(); if kind == "StatusBar" then bars[#bars + 1] = o end; return o end
    local function look() PK.show(uf, "nameplate1", 10, 0); out[#out + 1] = bars[1].at .. " " .. string.format("%.1f", bars[1].w) .. (bars[2].at == bars[1].at and "" or " APART") end
    look()                          -- no debuff icon: the first place
    shown = 2; look()               -- after two icons
    local before = moves; look(); out[#out + 1] = moves - before     -- nothing changed: not moved again
    shown = 3; look()               -- the line is full: the start of the next one up
    visible = false; look()         -- no row on this plate: above the name, as before
    CreateFrame = realCreate
    return table.concat(out, "|")
end""")()
want = "BOTTOMLEFT row -4.8 -4.0 29.6|BOTTOMLEFT row 35.2 -4.0 29.6|BOTTOMLEFT row 35.2 -4.0 29.6|0|BOTTOMLEFT row -4.8 16.0 29.6|BOTTOM name 0.0 -3.0 37.0"
assert str(r) == want, "\n" + str(r) + "\n" + want
print("PlateKill: the skull takes the next free place in the row of debuffs, above the name when there is no row: OK")
src = open(ADDON + "/PlateKill.lua", encoding="utf-8").read()
for bad in ["hooksecurefunc", "GetText", "GetStringWidth", "GetWidth", "UnitHealthMax"]:
    assert bad not in src, "PlateKill.lua contains " + bad
print("PlateKill: DoTs stay with their own enemy and tick down, a recast replaces, casts, flights, misses, channels, the known finisher rank, combo points, rage, both kinds of enemy key: OK")
# Nameplates.later: every plate that appears in one frame is styled, not only the first
r = L("""function()
    local N = UbermocForever.Nameplates
    local savedC, savedT, savedS = C_NamePlate, C_Timer, N.style
    local got, run = {}, {}
    C_NamePlate = { GetNamePlateForUnit = function(u) return { u = u } end }
    C_Timer = { After = function(_, fn) run[#run + 1] = fn end }
    N.style = function(p) got[#got + 1] = p.u end
    for i = 1, 3 do N._frame.__scripts.OnEvent(N._frame, "NAME_PLATE_UNIT_ADDED", "nameplate" .. i) end
    local before = #got
    for _, fn in ipairs(run) do fn() end
    table.sort(got)
    C_NamePlate, C_Timer, N.style = savedC, savedT, savedS
    return before .. ":" .. #run .. ":" .. table.concat(got, ",")
end""")()
assert str(r) == "0:1:nameplate1,nameplate2,nameplate3", r
print("Nameplates: plates that appear together are all styled, after the game's event: OK")
# TargetCancel (TargetCancel.lua): while the game waits for a target (SpellIsTargeting), B goes to a secure button that runs
# /stopspelltarget; it is given back as soon as the wait ends, never taken in combat, retaken when a window took it, and the
# game's cursor clicks (R1, R2) are left alone. FAKE(C48): the stub SpellIsTargeting stands for the game's call of that name
# (SecureTemplates.lua:183 and Blizzard_UIPanels_Game PaperDollFrame.lua use it as a plain boolean test).
r = L("""function()
    local UF = UbermocForever
    local T, Nav = UF.TargetCancel, UF.Nav
    local out = {}
    local savedTarget, savedCombat, savedBind, savedCVar, savedGet = SpellIsTargeting, InCombatLockdown, SetOverrideBindingClick, SetCVar, GetCVar
    -- the game's cursor clicks are at their defaults, so a window taking the buttons WOULD switch them off
    GetCVar = function(n) if n == "GamePadCursorLeftClick" then return "PADRTRIGGER" elseif n == "GamePadCursorRightClick" then return "PADRSHOULDER" end return "0" end
    local waiting, combat, boundTo, cvarWrites = false, false, {}, 0
    SpellIsTargeting = function() return waiting end
    InCombatLockdown = function() return combat end
    SetOverrideBindingClick = function(_, _, key, name) boundTo[key] = name end
    SetCVar = function() cvarWrites = cvarWrites + 1 end
    -- start from an empty stack (earlier tests leave windows on it that would take the click cvars themselves)
    local stash = {}
    for i = #Nav._stack, 1, -1 do stash[#stash + 1] = table.remove(Nav._stack, i) end
    local ticker = T._frame.__scripts.OnUpdate
    local function tick() ticker(T._frame, 0.2) end
    local base = Nav.Count()
    tick(); out[#out + 1] = Nav.Count() - base .. tostring(boundTo.PAD2)       -- not waiting: nothing taken
    waiting = true
    combat = true
    tick(); out[#out + 1] = Nav.Count() - base                                 -- waiting in combat: nothing taken
    combat = false
    tick(); out[#out + 1] = (Nav.Count() - base) .. ":" .. tostring(boundTo.PAD2)   -- waiting: B goes to our button
    local writesAtTake = cvarWrites
    tick(); out[#out + 1] = Nav.Count() - base                                 -- and only once
    -- a window opens after us and takes B: we take it back
    local other = Nav.Push({}, { PAD2 = { "SomeWindowBack", "LeftButton" } })
    tick(); out[#out + 1] = boundTo.PAD2
    Nav.Pop(other)
    waiting = false
    tick(); out[#out + 1] = (Nav.Count() - base) .. ":" .. writesAtTake          -- the wait is over: B is given back; taking B touched no click cvar (a window that takes them does, below)
    SpellIsTargeting = function() error("restricted") end
    tick(); out[#out + 1] = Nav.Count() - base                                 -- a raising call is survived
    SpellIsTargeting = function() return waiting end
    -- the entry is shared: GameNav keeps working beside it, but a real window of ours still counts
    waiting = true; tick()
    local sharedOthers = Nav.CountOthers(nil)
    local win = Nav.Push({}, {})
    local withWindow = Nav.CountOthers(nil)
    Nav.Pop(win)
    out[#out + 1] = sharedOthers .. ":" .. withWindow
    -- the game's own question is up (the replace-this-enchant question): A and B are GameNav's, B is not taken
    StaticPopup1 = { IsShown = function() return true end }
    tick(); out[#out + 1] = Nav.Count() - base
    StaticPopup1 = { IsShown = function() return false end }
    tick(); out[#out + 1] = Nav.Count() - base                                 -- the question is gone: B is taken again
    StaticPopup1 = nil
    waiting = false; tick()
    for i = #stash, 1, -1 do Nav._stack[#Nav._stack + 1] = stash[i] end
    SpellIsTargeting, InCombatLockdown, SetOverrideBindingClick, SetCVar, GetCVar = savedTarget, savedCombat, savedBind, savedCVar, savedGet
    return table.concat(out, "|")
end""")()
assert str(r) == "0nil|0|1:UbermocForeverCancelTarget|1|UbermocForeverCancelTarget|0:0|0|0:1|0|1", r
src = open(ADDON + "/TargetCancel.lua", encoding="utf-8").read()
code = src.split("local _, UF", 1)[1]
assert '"/stopspelltarget"' in code and "SpellStopTargeting" not in code, "the macro, not a direct call"
print("TargetCancel: B cancels the pick-a-target wait through the game's own /stopspelltarget, only while it waits, never in combat, clicks untouched: OK")
gn = open(ADDON + "/GameNav.lua", encoding="utf-8").read()
assert "local others = UF.Nav.CountOthers(entry)" in gn, "GameNav must not step aside for a shared entry (the B-cancels-the-wait one)"
# GameNav: opening our marker menu asks for a scan on the next frame instead of waiting for the 0.15 s tick
r = L("""function()
    local G = UbermocForever.GameNav
    local runs, real = 0, G.update
    G.update = function() runs = runs + 1 end
    local t = G._ticker
    local out = {}
    local f = t.__scripts.OnUpdate
    f(t, 0.016); out[#out + 1] = runs          -- a normal frame: still waiting
    G.kick()
    f(t, 0.016); out[#out + 1] = runs          -- after the kick: the very next frame scans
    f(t, 0.016); out[#out + 1] = runs          -- and the wait starts over
    G.update = real
    return table.concat(out, ",")
end""")()
assert str(r) == "0,1,1", r
print("GameNav: kick makes the next frame scan, then the normal wait resumes: OK")

# Y menu: the auction house's Create Auction button is found only when an item waits in a shown sell frame
r = L("""function()
    local M = UbermocForever.ItemMenu
    local out = {}
    out[#out + 1] = tostring(M.auctionPost())
    local post = { IsEnabled = function() return true end }
    local sf = { PostButton = post, IsShown = function() return true end, GetItem = function() return nil end }
    AuctionHouseFrame = { IsShown = function() return true end, ItemSellFrame = sf }
    out[#out + 1] = tostring(M.auctionPost())
    sf.GetItem = function() return {} end
    out[#out + 1] = tostring(M.auctionPost() == post)
    AuctionHouseFrame = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "nil,nil,true", r
print("Y menu: Post auction button found only with an item in the sell slot: OK")

# X at the auction house: the item goes into the sell slot through AuctionHouseFrame:SetPostItem (ContainerFrame.lua:1554-1562),
# for a named slot and for an unnamed one (the combined bags); the secure click itself does nothing there; the label says Auction
r = L("""function()
    local M, G = UbermocForever.ItemMenu, UbermocForever.GameNav
    local out, posted = {}, {}
    local saved = { C_Container, ItemLocation, AuctionHouseFrame }
    C_Container = { GetContainerItemInfo = function(bag, slot) if bag == 1 and slot == 4 then return { itemID = 7 } end end }
    ItemLocation = { CreateFromBagAndSlot = function(_, bag, slot) return { bag = bag, slot = slot } end }
    AuctionHouseFrame = { IsShown = function() return true end, SetPostItem = function(_, loc) posted[#posted + 1] = loc.bag .. ":" .. loc.slot end }
    local unnamed = { GetBagID = function() return 1 end, GetID = function() return 4 end, GetName = function() return nil end }
    local named = { GetBagID = function() return 1 end, GetID = function() return 4 end, GetName = function() return "ContainerFrame2Item4" end }
    local empty = { GetBagID = function() return 1 end, GetID = function() return 5 end, GetName = function() return nil end }
    out[#out + 1] = M.rightClickAction(unnamed).macrotext == "" and "nosecure" or "secure"
    out[#out + 1] = tostring(M.postToAuction(unnamed))
    out[#out + 1] = tostring(M.postToAuction(named))
    out[#out + 1] = tostring(M.postToAuction(empty))
    out[#out + 1] = table.concat(posted, "|")
    out[#out + 1] = tostring(G.xLabel(unnamed))
    AuctionHouseFrame.IsShown = function() return false end
    out[#out + 1] = tostring(M.postToAuction(unnamed))
    C_Container, ItemLocation, AuctionHouseFrame = saved[1], saved[2], saved[3]
    return table.concat(out, ",")
end""")()
assert str(r) == "nosecure,true,true,false,1:4|1:4,Auction,false", r
print("X at the auction house: bag item goes into the sell slot (named and unnamed), label Auction: OK")

# X again on that item posts it (1.4.128): a click on the game's own button, once the auction house has said what others ask; the price stands on X.
# FAKE: the sell frames, the game's answers, the clock
r = L("""function()
    local UF = UbermocForever
    local M, G, d = UF.ItemMenu, UF.GameNav, UF.DB()
    local out, puts, said, timers, now = {}, 0, {}, {}, 100
    local names = { "C_Container", "ItemLocation", "AuctionHouseFrame", "C_AuctionHouse", "C_Item", "C_Timer", "GetTime", "C_CurrencyInfo" }
    local old = {}
    for _, n in ipairs(names) do old[n] = rawget(_G, n) end
    local say, of = UF.say, UF.Prices.of
    UF.say = function(s) said[#said + 1] = s end
    UF.Prices.of = function(id) if id == 8 then return 4000, 0, 1 end end
    C_CurrencyInfo = nil
    GetTime = function() return now end
    C_Timer = { After = function(_, f) timers[#timers + 1] = f end }
    local function tick() local l = timers; timers = {}; for _, f in ipairs(l) do f() end end
    C_Container = { GetContainerItemInfo = function(bag, slot) if bag == 1 and slot <= 2 then return { itemID = 6 + slot } end end }
    C_Item = { GetItemID = function(loc) return 6 + loc.slot end }
    ItemLocation = { CreateFromBagAndSlot = function(_, bag, slot) return { bag = bag, slot = slot, GetBagAndSlot = function(l) return l.bag, l.slot end } end }
    -- a sell frame as the game's: a price of its own making first, and the button off without a price
    local offers, auto = { [7] = 2500 }, true
    local function sell()
        local f = { shown = false, amount = 0, on = true }
        f.IsShown = function() return f.shown end
        f.GetItem = function() return f.item end
        f.GetDefaultPrice = function() return auto and 150 or 0 end
        f.PriceInput = { GetAmount = function() return f.amount end, SetAmount = function(_, v) f.amount = v end }
        f.GetTotalPrice = function() return f.amount end
        f.GetBestEntry = function() local o = offers[C_Item.GetItemID(f.item)]; return o and { buyoutAmount = o } end
        f.PostButton = { IsEnabled = function() return f.on and f.amount > 0 end, tooltip = "Set a price." }
        return f
    end
    local items, goods = sell(), sell()
    AuctionHouseFrame = { IsShown = function() return true end, ItemSellFrame = items, CommoditiesSellFrame = goods, SetPostItem = function(_, loc)
        puts = puts + 1
        local f = loc.slot == 1 and items or goods
        items.shown, goods.shown = f == items, f == goods
        f.item, f.amount = loc, f.GetDefaultPrice()
    end }
    C_AuctionHouse = { GetCommoditySearchResultInfo = function(id) return offers[id] and { unitPrice = offers[id] } end, SupportsCopperValues = function() return false end }
    local function btn(slot) return { GetBagID = function() return 1 end, GetID = function() return slot end, GetName = function() return nil end } end
    local a, b = btn(1), btn(2)
    local function x(f)       -- what X is, and what pressing it does
        local act = M.rightClickAction(f)
        if act.type == "click" then return act.clickbutton == items.PostButton and "posts gear" or act.clickbutton == goods.PostButton and "posts goods" or "?" end
        M.postToAuction(f); return "in" .. puts
    end
    local function answer(what) M._answers.__scripts.OnEvent(M._answers, "ITEM_SEARCH_RESULTS_UPDATED", what) end
    out[#out + 1] = G.xLabel(a) .. "," .. x(a) .. "," .. G.xLabel(a) .. "," .. x(a) .. "," .. #said        -- too soon: neither posted nor put in again
    answer({ itemID = 9 }); tick(); out[#out + 1] = G.xLabel(a)                                      -- an answer about something else
    items.amount = 2500; answer({ itemID = 7 }); tick(); out[#out + 1] = G.xLabel(a) .. "," .. x(a) .. "," .. tostring(G.postOf(a) == items.PostButton)
    items.on = false; out[#out + 1] = G.xLabel(a) .. "," .. x(a) .. "," .. said[#said]; items.on = true                     -- the game's reason
    out[#out + 1] = G.xLabel(b) .. "," .. x(b)                                                     -- another item takes the slot
    answer(8); tick(); out[#out + 1] = goods.amount .. "," .. x(b)                                 -- nobody sells it: the last price seen, not the vendor's
    -- just posted: the item is still in the bag for a moment and is not put in again
    M.wasPosted(b); goods.item = nil; out[#out + 1] = x(b); now = now + 2; out[#out + 1] = x(b)
    -- the game fills nothing in: the lowest offer in whole silver; a price you set stays; no answer at all: it can be posted after a while
    auto = false; offers[8] = 3310; x(a); x(b); answer(8); tick(); out[#out + 1] = goods.amount .. ""
    x(a); items.amount = 777; answer({ itemID = 7 }); tick(); out[#out + 1] = items.amount .. ""
    x(b); goods.amount = 5; out[#out + 1] = G.xLabel(b); now = now + 11; out[#out + 1] = x(b)
    -- switched off: X only puts it in, as before
    d.navPost = false; out[#out + 1] = G.xLabel(b) .. "," .. (x(b):gsub("%d", "")); d.navPost = nil
    UF.say, UF.Prices.of = say, of
    for _, n in ipairs(names) do rawset(_G, n, old[n]) end
    return table.concat(out, " | ")
end""")()
assert str(r) == ("Auction,in1,Looking up the price,in1,0 | Looking up the price | Post for 0g 25s 0c,posts gear,true | Not ready to post,in1,Set a price. | Auction,in2 | 4000,posts goods | "
                  "in2 | in3 | 3400 | 777 | Looking up the price | posts goods | Auction,in"), r
print("X at the auction house: X again posts the item, only once the price is known, for the price on the button; never put in twice: OK")

# X follows the game's right click in the three places it did not (1.4.3): worn gear, a bag slot with no name at a vendor, and a button that only has
# mouse scripts. The press itself is run through the real right-click button's PostClick hook.
r = L("""function()
    local UF = UbermocForever
    local M, G = UF.ItemMenu, UF.GameNav
    local out = {}
    local saved = { C_Container, MerchantFrame, C_Item, C_TooltipInfo, GetInventoryItemID, GetInventoryItemLink, CursorHasItem, ClearCursor, PickupMerchantItem }
    local function act(a, slot) return a and (a.type .. ":" .. tostring(a.macrotext)) or (slot and "nothing" or "plain") end
    -- worn gear: 9001 has a use, 9002 has none (its tooltip says so)
    C_Item = { GetItemSpell = function(id) if id == 9001 then return "Use", 5 end end }
    C_TooltipInfo = { GetItemByID = function() return { lines = { { leftText = "Just a hat" } } } end }
    local worn = { [13] = 9001, [1] = 9002 }
    GetInventoryItemID = function(_, id) return worn[id] end
    GetInventoryItemLink = function(_, id) return worn[id] and "link" or nil end
    local function gear(name, id) return { GetName = function() return name end, GetID = function() return id end } end
    out[#out + 1] = act(M.rightClickAction(gear("CharacterTrinket0Slot", 13)))
    out[#out + 1] = act(M.rightClickAction(gear("CharacterHeadSlot", 1)))
    out[#out + 1] = act(M.rightClickAction(gear("CharacterNeckSlot", 2)))
    out[#out + 1] = tostring(G.xLabel(gear("CharacterTrinket0Slot", 13))) .. "/" .. tostring(G.xLabel(gear("CharacterHeadSlot", 1)))
    out[#out + 1] = act(M.rightClickAction(gear("SomeOtherButton", 13)))
    -- a vendor and a slot with no name: slot 1 sells, 2 is not wanted, 3 can still be refunded
    local cursor, sold, cleared = nil, {}, 0
    C_Container = { GetContainerItemInfo = function(bag, slot) if slot <= 3 then return { itemID = 9000 + slot } end end,
        GetContainerItemPurchaseInfo = function(_, slot) if slot == 3 then return { refundSeconds = 60, money = 100, itemCount = 0, currencyCount = 0 } end end,
        PickupContainerItem = function(_, slot) cursor = slot end }
    CursorHasItem = function() return cursor ~= nil end
    ClearCursor = function() cursor = nil; cleared = cleared + 1 end
    PickupMerchantItem = function() if cursor == 1 then sold[#sold + 1] = cursor; cursor = nil end end
    MerchantFrame = { IsShown = function() return true end, selectedTab = 1 }
    local function slot(id, name) return { GetBagID = function() return 1 end, GetID = function() return id end, GetName = function() return name end } end
    out[#out + 1] = tostring((M.vendorSlot(slot(1)))) .. tostring((M.vendorSlot(slot(1, "Named")))) .. tostring((M.vendorSlot(slot(9))))
    out[#out + 1] = tostring(M.sellSlot(1, 1)) .. tostring(M.sellSlot(1, 2)) .. tostring(M.sellSlot(1, 3)) .. " sold " .. table.concat(sold, "+") .. " back " .. cleared
    MerchantFrame.selectedTab = 2
    out[#out + 1] = tostring((M.vendorSlot(slot(1))))
    MerchantFrame = saved[2]
    -- a button with mouse scripts only gets both with the right button; one with an OnClick, a drop-down and a placing highlight get none
    local got = {}
    local function mouse(scripts, extra)
        local f = { GetName = function() return nil end, GetScript = function(_, k) return scripts[k] end, Click = function() end }
        for k, v in pairs(extra or {}) do f[k] = v end
        return f
    end
    local s = { OnMouseDown = function(_, b) got[#got + 1] = "down " .. b end, OnMouseUp = function(_, b, inside) got[#got + 1] = "up " .. b .. " " .. tostring(inside) end }
    out[#out + 1] = tostring(G.rightMouse(mouse(s)))
    out[#out + 1] = tostring(G.rightMouse(mouse({ OnClick = function() end, OnMouseUp = s.OnMouseUp })))
    out[#out + 1] = tostring(G.rightMouse(mouse(s, { SetMenuOpen = function() end })))
    local was = G.placing
    G.placing = {}
    out[#out + 1] = tostring(G.rightMouse(mouse(s)))
    G.placing = was
    out[#out + 1] = table.concat(got, "+")
    C_Container, MerchantFrame, C_Item, C_TooltipInfo, GetInventoryItemID, GetInventoryItemLink, CursorHasItem, ClearCursor, PickupMerchantItem = table.unpack(saved, 1, 9)
    return table.concat(out, ",")
end""")()
assert str(r) == "macro:/use 13,nothing,nothing,Use/nil,plain,1nilnil,truefalsefalse sold 1 back 1,nil,true,false,false,false,down RightButton+up RightButton true", r
print("X on worn gear, an unnamed bag slot at a vendor and a button with mouse scripts only: OK")

# Gamepad layout: other binds of the held combination get a slot
r = L("""function()
    local B = UbermocForever.GamepadBar
    local binds = { PADDUP = "TARGETNEARESTENEMY", ["SHIFT-PADLSTICK"] = "JUMP", PAD3 = "ACTIONBUTTON1", PAD1 = "MULTIACTIONBAR1BUTTON2",
                    PADRSTICK = "CLICK Foo:LeftButton", PADBACK = "TOGGLEWORLDMAP" }
    local function act(k) return binds[k] or "" end
    local function nm(c) return c == "JUMP" and "Jump" or nil end
    local a = B.extras(1, act, nm)
    local b = B.extras(2, act, nm)
    local out = {}
    for _, e in ipairs(a) do out[#out + 1] = e.pad .. "=" .. e.name end
    out[#out + 1] = "|"
    for _, e in ipairs(b) do out[#out + 1] = e.pad .. "=" .. e.name end
    return table.concat(out, ",")
end""")()
assert str(r) == "PAD1=MULTIACTIONBAR1BUTTON2,PADDUP=TARGETNEARESTENEMY,PADBACK=TOGGLEWORLDMAP,|,PADLSTICK=Jump", r
print("Gamepad layout: other binds of the held combination: OK")

# Gamepad layout: a used bar the game does not show is found
r = L("""function()
    local B = UbermocForever.GamepadBar
    local out = {}
    out[#out + 1] = #B.hiddenBars()
    MultiBarRight = { IsShown = function() return false end }
    MultiBarRightButton1 = { action = 3, GetNumPoints = function() return 0 end }
    local oldHas = HasAction
    HasAction = function(a) return a == 3 end
    out[#out + 1] = table.concat(B.hiddenBars(), "/")
    HasAction = function(a) return false end
    out[#out + 1] = #B.hiddenBars()
    HasAction = oldHas
    MultiBarRight, MultiBarRightButton1 = nil, nil
    return table.concat(out, ",")
end""")()
assert str(r) == "0,4,0", r
print("Gamepad layout: switched-off bar with actions found: OK")

# Gamepad layout: buttons of the action bars 5 to 8 bound on the held combination
r = L("""function()
    local B = UbermocForever.GamepadBar
    local binds = { PADDUP = "MULTIACTIONBAR5BUTTON3", ["SHIFT-PADDDOWN"] = "MULTIACTIONBAR4BUTTON1", PAD3 = "MULTIACTIONBAR1BUTTON2", PAD1 = "MULTIACTIONBAR9BUTTON1" }
    local function act(k) return binds[k] or "" end
    local out = {}
    for _, e in ipairs(B.moreButtons(1, act)) do out[#out + 1] = e.pad .. "=" .. e.name end
    out[#out + 1] = "|"
    for _, e in ipairs(B.moreButtons(2, act)) do out[#out + 1] = e.pad .. "=" .. e.name end
    return table.concat(out, ",")
end""")()
assert str(r) == "PADDUP=MultiBar5Button3,|,PADDDOWN=MultiBarLeftButton1", r
print("Gamepad layout: buttons of bars 5 to 8: OK")

# Stepping settings: one at a time, A forward and X back, both wrap; a stepping button carries ufBack for X
r = L("""function()
    local B, C, A = UbermocForever.GamepadBar, UbermocForever.Cinematic, UbermocForever.Aim
    local out = {}
    out[#out + 1] = UbermocForever.stepRange(40, 30, 64, 1) .. "/" .. UbermocForever.stepRange(40, 30, 64, -1)
    out[#out + 1] = UbermocForever.stepRange(64, 30, 64, 1) .. "/" .. UbermocForever.stepRange(30, 30, 64, -1)
    out[#out + 1] = UbermocForever.stepIndex(1, 4, -1) .. "/" .. UbermocForever.stepIndex(4, 4, 1)
    local db = UbermocForeverDB
    local d0 = db.cinemaBars
    db.cinemaBars = 1; C.nextBars(-1); out[#out + 1] = C.barsName(); C.nextBars(1); out[#out + 1] = C.barsName()
    db.cinemaBars = d0
    local b = CreateFrame("Button")
    local got = {}
    UbermocForever.cycleButton(b, function(d) got[#got + 1] = d end)
    b.ufBack()
    out[#out + 1] = table.concat(got, ";")
    return table.concat(out, ",")
end""")()
assert str(r) == "41/39,30/64,4/1,Thick,Off,-1", r
print("Stepping settings: one at a time, forward and back, wrapping: OK")

# The game's cursor clicks (R2 / R1) are switched off while one of our windows has the buttons, and given back after
r = L("""function()
    local Nav = UbermocForever.Nav
    local oldG, oldS = GetCVar, SetCVar
    local cv = { GamePadCursorLeftClick = "PADRTRIGGER", GamePadCursorRightClick = "PAD4" }
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) cv[k] = v end
    local out = {}
    local e = Nav.Push({ PADRTRIGGER = function() end })   -- another window may already be open: still taken
    out[#out + 1] = cv.GamePadCursorLeftClick .. "/" .. cv.GamePadCursorRightClick
    Nav.Pop(e)
    Nav.manageClicks(false)   -- what happens when the last window closes
    out[#out + 1] = cv.GamePadCursorLeftClick .. "/" .. cv.GamePadCursorRightClick .. "/" .. tostring(UbermocForeverDB.clickBackup)
    GetCVar, SetCVar = oldG, oldS
    return table.concat(out, ",")
end""")()
assert str(r) == "NONE/PAD4,PADRTRIGGER/PAD4/nil", r
print("Cursor clicks: R2 taken from the game's cursor while a window is open, given back: OK")

# Stuck cursor clicks (switched off by something else, nothing saved to give back) are reset at login
r = L("""function()
    local Nav = UbermocForever.Nav
    local oldG, oldS = GetCVar, SetCVar
    local cv = { GamePadCursorLeftClick = "NONE", GamePadCursorRightClick = "NONE" }
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) cv[k] = v end
    local out = {}
    UbermocForeverDB.clickBackup = nil
    Nav.healClicks()
    out[#out + 1] = cv.GamePadCursorLeftClick .. "/" .. cv.GamePadCursorRightClick
    cv.GamePadCursorLeftClick, cv.GamePadCursorRightClick = "NONE", "PAD4"
    UbermocForeverDB.clickBackup = { left = "PADRTRIGGER" }   -- ours is holding them: leave alone
    Nav.healClicks()
    out[#out + 1] = cv.GamePadCursorLeftClick .. "/" .. cv.GamePadCursorRightClick
    UbermocForeverDB.clickBackup = nil
    GetCVar, SetCVar = oldG, oldS
    return table.concat(out, ",")
end""")()
assert str(r) == "PADRTRIGGER/PADRSHOULDER,NONE/PAD4", r
print("Stuck cursor clicks: reset to the defaults at login, left alone while ours holds them: OK")

# Fast loot: every slot at once with Auto Loot on, nothing as the master looter or with it switched off
r = L("""function()
    local Lt = UbermocForever.Loot
    local oldG, oldN, oldS, oldP, oldM = GetCVar, GetNumLootItems, LootSlot, C_PartyInfo, IsModifiedClick
    local cv = { autoLootDefault = "1" }
    local taken = {}
    GetCVar = function(k) return cv[k] end
    GetNumLootItems = function() return 3 end
    LootSlot = function(i) taken[#taken + 1] = i end
    IsModifiedClick = function() return false end
    local method, pid = 3, nil
    C_PartyInfo = { GetLootMethod = function() return method, pid end }
    local out = {}
    UbermocForeverDB = { fastLootLoop = "one" }   -- the instant-take way for this test
    Lt.onReady(true); out[#out + 1] = table.concat(taken, ""); taken = {}
    method, pid = 2, 0
    Lt.onReady(true); out[#out + 1] = "[" .. table.concat(taken, "") .. "]"; taken = {}     -- we are the master looter
    method, pid = 2, 3
    Lt.onReady(true); out[#out + 1] = table.concat(taken, ""); taken = {}                   -- someone else is
    cv.autoLootDefault = "0"
    Lt.onReady(false); out[#out + 1] = "[" .. table.concat(taken, "") .. "]"; taken = {}    -- the game's Auto Loot off
    cv.autoLootDefault = "1"
    Lt.toggle(); out[#out + 1] = tostring(Lt.enabled())
    Lt.onReady(true); out[#out + 1] = "[" .. table.concat(taken, "") .. "]"
    Lt.toggle()
    UbermocForeverDB = {}
    GetCVar, GetNumLootItems, LootSlot, C_PartyInfo, IsModifiedClick = oldG, oldN, oldS, oldP, oldM
    return table.concat(out, ",")
end""")()
assert str(r) == "321,[],321,[],false,[]", r
print("Fast loot: all slots at once, not as master looter, follows Auto Loot and the option: OK")

# Fast loot loops: Staggered (the default) one slot at a time, newest first; Instant every slot at once
r = L("""function()
    local Lt = UbermocForever.Loot
    local oldDB, oldG, oldN, oldS, oldM = UbermocForeverDB, GetCVar, GetNumLootItems, LootSlot, IsModifiedClick
    local out = {}
    local cv = { autoLootDefault = "1" }
    local taken = {}
    local remaining = 3
    GetCVar = function(k) return cv[k] end
    IsModifiedClick = function() return false end
    C_PartyInfo = { GetLootMethod = function() return 3, nil end }
    GetNumLootItems = function() return remaining end
    LootSlot = function(i) taken[#taken + 1] = i; remaining = remaining - 1 end
    local function flush()
        local t = __calls.timers or {}
        __calls.timers = {}
        for _, f in ipairs(t) do f() end
    end
    -- Staggered (the default): one slot per tick, still newest first
    UbermocForeverDB = {}
    remaining = 3; taken = {}; __calls.timers = {}
    Lt.onReady(true)
    out[#out + 1] = "staggered:" .. table.concat(taken, "") .. ":timers:" .. tostring(#(__calls.timers or {}))
    -- Instant: every slot at once, nothing staged
    UbermocForeverDB = { fastLootLoop = "one" }
    taken = {}; remaining = 3; __calls.timers = {}
    Lt.onReady(true)
    out[#out + 1] = "one:" .. table.concat(taken, "") .. ":timers:" .. tostring(#(__calls.timers or {}))
    -- Staggered: the timers take the rest one slot at a time
    UbermocForeverDB = { fastLootLoop = "two" }
    taken = {}; remaining = 3; __calls.timers = {}
    Lt.onReady(true)
    out[#out + 1] = "two:" .. table.concat(taken, "") .. ":timers:" .. tostring(#(__calls.timers or {}))
    flush()
    out[#out + 1] = "+" .. table.concat(taken, "")
    flush()
    out[#out + 1] = "+" .. table.concat(taken, "")
    flush()
    out[#out + 1] = "+" .. table.concat(taken, "") .. ":timers:" .. tostring(#(__calls.timers or {}))
    -- the loop button toggles and reports its name
    UbermocForeverDB = {}
    Lt.nextLoop(); out[#out + 1] = "next:" .. Lt.loop() .. ":" .. Lt.loopName()
    Lt.nextLoop()
    out[#out + 1] = Lt.loop() .. ":" .. Lt.loopName()
    -- restore the settings and the game
    UbermocForeverDB = oldDB
    GetCVar, GetNumLootItems, LootSlot, IsModifiedClick = oldG, oldN, oldS, oldM
    __calls.timers = {}
    return table.concat(out, ",")
end""")()
assert str(r) == "staggered:3:timers:1,one:321:timers:1,two:3:timers:1,+32,+321,+321:timers:0,next:one:Instant loop,two:Staggered loop", r
print("Fast loot loops: Staggered one per tick, Instant all at once, newest first, loop button switches and is labelled: OK")

# Recipe sellers (1.4.129): every recipe a vendor sells names sellers we have a spot for; A on its line leads the arrow to the nearest of your side,
# the line then stops it, and it ends when that seller's window opens. FAKE: the sellers in the second half, places in yards
r = L("""function()
    local UF = UbermocForever
    local C, T, G, Q = UF.Crafting, UF.Trainers, UF.QuestGuide, UF.QuestArrow
    C._reset()
    local n, without, known = 0, 0, {}
    for id in UF.SELLERS:gmatch("\\n?(%d+)|") do known[id] = true end
    for line in pairs(UF.RECIPES) do
        for _, rec in ipairs(C.recipes(line)) do
            if rec.kind == "v" then
                n = n + 1
                if rec.where == "" then without = without + 1 end
                for id in rec.where:gmatch("%d+") do assert(known[id], id) end
            end
        end
    end
    assert(n > 100 and without * 10 < n, n .. " " .. without)
    local kept, out = {}, {}
    local names = { "here", "world", "data", "waypoint", "focused", "picked", "logQuests", "player" }
    for _, k in ipairs(names) do kept[k] = G[k] end
    local sellers, say, lv, db = UF.SELLERS, UF.say, UF.Leveling.nameOf, UbermocForeverDB
    local me = { map = 0, cont = 0, wx = 0, wy = 0 }
    UbermocForeverDB = { seedChecked = true }
    UF.say = function() end
    UF.Leveling.nameOf = function(m) return "map" .. m end
    local quests = UF.QuestData
    UF.QuestData = { Q = {}, N = {}, O = {}, I = {} }
    G.data = function() return UF.QuestData end
    G.here, G.world = function() return me end, function(m, x, y) return m, x, y end
    G.waypoint, G.focused, G.picked, G.logQuests = function() end, function() end, function() return false end, function() return {} end
    G.player = function() return { level = 10, race = 1, class = 9, faction = "A" } end
    UF.SELLERS = "7|Far|A|0|9000|0\\n8|Near|AH|0|20000|0\\n9|Orc|H|0|100|0"
    C._reset()
    out[#out + 1] = C.how({ where = "7,8,9" }, 400, "vendor"):gsub("%(.-%)", "(x)")
    local function look() G.invalidate(); G.again(); local a = G.search(); out[#out + 1] = a and a.mode == "sell" and a.point.label or "none" end
    me.wx = 190; T.start("sell", "7,8,9"); look(); out[#out + 1] = tostring(G.STAY.sell) .. tostring(T.running())
    me.wx = 0; T.met("sell"); out[#out + 1] = tostring(T.running()); me.wx = 195; T.met("sell"); out[#out + 1] = tostring(T.running())
    out[#out + 1] = #C.sellers("9") .. ""
    -- its line in the guide: A leads there, and again stops
    UF.RECIPES[9197] = "4|Robe|6|1|1|300|300|v|400|77|7,8|1:9|"
    local prof = { line = 9197, name = "Sewing", rank = 1, max = 75, mine = true }
    local function row() for _, x in ipairs(C.levelRows(prof)) do if x.head and x.name:find("Robe") then return x end end end
    local x = row(); out[#out + 1] = x.does; x.act(); out[#out + 1] = tostring(T.running())
    x = row(); out[#out + 1] = x.does; x.act(); out[#out + 1] = tostring(T.running())
    UF.RECIPES[9197] = nil
    UF.SELLERS, UF.say, UF.Leveling.nameOf, UbermocForeverDB, UF.QuestData = sellers, say, lv, db, quests
    G.again()
    for _, k in ipairs(names) do G[k] = kept[k] end
    C._reset()
    return table.concat(out, "|")
end""")()
assert str(r) == "Recipe from Far, map0 (x), or 1 other.|Recipe seller: Near, map0|truesell|sell|nil|0|Take me there|sell|Stop leading me there|nil", r
print("Recipe sellers: all of them have a spot; the arrow goes to the nearest of your side and ends at their window: OK")

# What gear disenchants into (Disenchant.lua) against what was recorded in Forever (tools/build_disenchant.py says where): for each kind of gear and level
# the material that comes most, and the chance of it. Weapons of level 26-30 said Greater Astral Essence until 1.4.128, which cost the author gold.
STRANGE, SOUL, VISION, DREAM, ILLUSION = 10940, 11083, 11137, 11176, 16204
RECORDED = {      # (item class, quality): { lowest level: (most, its chance, second, the shard) }
    (2, 2): {5: (10938, 80, STRANGE, None), 16: (10939, 75, STRANGE, 10978), 21: (10939, 75, STRANGE, 10978), 26: (10939, 75, SOUL, 11084), 31: (11134, 75, SOUL, 11138), 36: (11135, 75, VISION, 11139),
             41: (11174, 75, VISION, 11177), 46: (11175, 75, DREAM, 11178), 51: (16202, 75, DREAM, 14343), 56: (16203, 75, ILLUSION, 14344), 61: (16203, 75, ILLUSION, 14344)},
    (4, 2): {5: (STRANGE, 80, 10938, None), 16: (STRANGE, 75, 10939, 10978), 21: (STRANGE, 75, 10998, 10978), 26: (SOUL, 75, 11082, 11084), 31: (SOUL, 75, 11134, 11138), 36: (VISION, 75, 11135, 11139),
             41: (VISION, 75, 11174, 11177), 46: (DREAM, 75, 11175, 11178), 51: (DREAM, 77, 16202, 14343), 56: (ILLUSION, 77, 16203, 14344), 61: (ILLUSION, 77, 16203, 14344)},
}
BLUE = {21: 10978, 26: 11084, 31: 11138, 36: 11139, 41: 11177, 46: 11178, 51: 14343, 56: 14344, 61: 14344}
rows_ = {}
for line in open(ADDON + "/Disenchant.lua", encoding="utf-8").read().split("[==[")[1].split("]==]")[0].strip().split("\n"):
    c_, q_, lo_, hi_, _, gives, _ = line.split("|")
    v = [float(x) for x in gives.split(",")]
    rows_[int(c_), int(q_), int(lo_)] = (int(hi_), [(int(v[k]), v[k + 1], v[k + 2], v[k + 3]) for k in range(0, len(v), 4)])
for (c_, q_), want in RECORDED.items():
    for lo_, (most, chance, second, shard) in want.items():
        got = sorted(rows_[c_, q_, lo_][1], key=lambda x: -x[1])
        assert (got[0][0], got[0][1], got[1][0], got[2][0] if len(got) > 2 else None) == (most, chance, second, shard), (c_, q_, lo_, got)
        assert abs(sum(x[1] for x in got) - 100) < 0.01, got
for c_ in (2, 4):
    for lo_, shard in BLUE.items(): assert rows_[c_, 3, lo_][1][0][0] == shard and rows_[c_, 3, lo_][1][0][1] >= 99, (c_, lo_)
    for lo_ in (5, 16): assert rows_[c_, 3, lo_] == rows_[c_, 2, lo_], (c_, lo_)          # blue gear up to level 20 gives what green gear does
    for q_ in (2, 3):          # no level between them is missing
        at = sorted(k[2] for k in rows_ if k[:2] == (c_, q_))
        assert at[0] == 5 and all(rows_[c_, q_, a][0] + 1 == b for a, b in zip(at, at[1:])), at
print("Disenchanting: what each kind of gear gives is what was recorded in Forever, every chance adds up, no level is missing: OK")

# Auction prices (Vendor.lua, UF.Prices). FAKE: the game's list of auctions, the clock, a tooltip
r = L("""function()
    local UF = UbermocForever
    local P, d, out = UF.Prices, UF.DB(), {}
    local names = { "C_AuctionHouse", "GetServerTime", "GetNormalizedRealmName", "UnitFactionGroup", "C_Map", "C_Container", "GameTooltip", "InCombatLockdown", "debugprofilestop", "C_Timer", "issecretvalue" }
    local old = {}
    for _, n in ipairs(names) do old[n] = rawget(_G, n) end
    local say, said = UF.say, nil
    UF.say = function(s) said = s end
    local prices, at = d.prices, d.pricesAt
    d.prices, d.pricesAt = nil, nil
    local clock, map, fight, asks, ms = 86400 * 100, 1453, false, 0, 0
    rawset(_G, "GetServerTime", function() return clock end); rawset(_G, "GetNormalizedRealmName", function() return "Realm" end)
    rawset(_G, "UnitFactionGroup", function() return "Alliance" end); rawset(_G, "C_Map", { GetBestMapForUnit = function() return map end })
    rawset(_G, "InCombatLockdown", function() return fight end); rawset(_G, "C_Timer", { After = function(_, fn) fn() end })
    rawset(_G, "issecretvalue", nil)
    rawset(_G, "debugprofilestop", function() ms = ms + 3; return ms end)
    local list = {}
    local function put(id, count, buyout) list[#list + 1] = { id, count, buyout } end
    for i = 1, 300 do put(1000 + i, 1, 50) end
    put(7, 5, 500); put(7, 2, 150); put(7, 1, 0); put(8, 1, 0)       -- 75 for one is the lowest; a bid alone is no price
    rawset(_G, "C_AuctionHouse", { ReplicateItems = function() asks = asks + 1 end, GetNumReplicateItems = function() return #list end,
        GetReplicateItemInfo = function(i) local a = list[i + 1]; if not a then return end return nil, nil, a[2], 1, nil, 1, nil, 0, 0, a[3], 0, nil, nil, nil, nil, 0, a[1], false end })
    local ev = function(e) P._frame.__scripts.OnEvent(P._frame, e) end
    local function run() local n = 0; while P.job do P.work(); n = n + 1 end return n end
    out[#out + 1] = P.text()
    ev("AUCTION_HOUSE_SHOW"); ev("REPLICATE_ITEM_LIST_UPDATE"); ev("REPLICATE_ITEM_LIST_UPDATE")
    local frames = run()
    out[#out + 1] = asks .. tostring(frames > 1) .. said .. table.concat({ P.of(7) }, "/") .. tostring((P.of(8)))
    ev("REPLICATE_ITEM_LIST_UPDATE"); out[#out + 1] = tostring(P.job)                     -- the same list again, and a visit too soon: nothing
    ev("AUCTION_HOUSE_CLOSED"); ev("AUCTION_HOUSE_SHOW"); out[#out + 1] = asks .. ""
    -- two days later: a new price, what is not up keeps its old one and counts as none for sale; the goblins' prices stay apart, and count while their window is open
    clock = clock + 2 * 86400; list = {}; put(9, 1, 40)
    ev("AUCTION_HOUSE_SHOW"); ev("REPLICATE_ITEM_LIST_UPDATE"); run(); out[#out + 1] = asks .. ":" .. table.concat({ P.of(7) }, "/") .. ":" .. table.concat({ P.of(9) }, "/")
    out[#out + 1] = tostring(P.isUp(7)) .. tostring(P.isUp(9)) .. P.age(); P.found(7, 60, 2); out[#out + 1] = tostring(P.isUp(7)) .. P.of(7); P.found(7); out[#out + 1] = tostring(P.isUp(7)) .. P.of(7); P.found(7, 75, 7); d.prices["Realm-Alliance"].n[7] = d.prices["Realm-Alliance"].n[7] - 2 * 100000
    clock, map, list = clock + 1000, 1434, {}; put(9, 1, 9999); ev("AUCTION_HOUSE_SHOW"); ev("REPLICATE_ITEM_LIST_UPDATE"); run()
    out[#out + 1] = tostring((P.of(9))) .. tostring(P.atGoblins()) .. UF.Crafting.cut(); ev("AUCTION_HOUSE_CLOSED"); out[#out + 1] = tostring((P.of(9))) .. tostring(P.atGoblins()) .. UF.Crafting.cut() .. "/" .. d.prices["Realm-Goblin"].p[9]
    -- the list goes away while it is read: nothing is written
    clock = clock + 1000; map = 1453; for i = 1, 400 do put(9, 1, 5) end; ev("AUCTION_HOUSE_SHOW"); ev("REPLICATE_ITEM_LIST_UPDATE"); P.work(); list = {}; run(); out[#out + 1] = tostring((P.of(9)))
    -- what a number of them costs: the cheapest 20, without what is far too dear; one of a kind cheap alone does not make them all cheap
    do
        local o = { p = {}, n = {}, l = {} }
        local real, rows = C_AuctionHouse.GetReplicateItemInfo, { { 21, 5, 500 }, { 21, 1, 10 }, { 21, 30, 3300 }, { 21, 10, 1200 }, { 22, 1, 100 }, { 22, 1, 90000 }, { 23, 40, 4000 }, { 24, 2, 200 }, { 24, 2, 220 } }
        C_AuctionHouse.GetReplicateItemInfo = function(i) local a = rows[i]; return nil, nil, a[2], 1, nil, 1, nil, 0, 0, a[3], 0, nil, nil, nil, nil, 0, a[1], false end
        for i = 1, #rows do P.read(i, o) end
        C_AuctionHouse.GetReplicateItemInfo = real
        P.keep(o, "Realm-Alliance", false)
        local l = {}
        for id = 21, 24 do l[#l + 1] = P.of(id) .. ">" .. P.buy(id) end
        P.found(21, 100, 3); l[#l + 1] = P.of(21) .. ">" .. P.buy(21); l[#l + 1] = tostring(P.buy(25))
        out[#out + 1] = table.concat(l, " ")
    end
    -- with Auctioneer: its scan makes the one request and both read it; while the game makes it wait, nobody asks
    local kept, scans, on, cool = rawget(_G, "AucAdvanced"), {}, false, 0
    d.pricesAt, list = nil, {}; put(9, 1, 40); asks = 0
    rawset(_G, "AucAdvanced", { Scan = { IsScanning = function() return on end, GetAllCooldown = function() return cool end,
        StartScan = function(...) scans[#scans + 1] = tostring(select(6, ...)); on = true; C_AuctionHouse.ReplicateItems() end } })
    ev("AUCTION_HOUSE_SHOW"); local told = said:find("Auctioneer", 1, true) ~= nil; ev("REPLICATE_ITEM_LIST_UPDATE"); run()
    local a = #scans .. scans[1] .. asks .. tostring(told) .. tostring((P.of(9)))
    d.pricesAt, on, cool = nil, false, 301; ev("AUCTION_HOUSE_SHOW"); P.press()
    out[#out + 1] = a .. " " .. #scans .. asks .. said
    cool = 0; _G.AucAdvanced.Scan.StartScan = function() error("changed") end; P.press(); out[#out + 1] = asks .. ""      -- it fails: we ask ourselves
    -- more of the list comes while it is read
    d.pricesAt = nil; ev("REPLICATE_ITEM_LIST_UPDATE"); put(11, 1, 77); run(); out[#out + 1] = tostring((P.of(11)))
    rawset(_G, "AucAdvanced", kept)
    -- Profession Planner asks for prices the way it asks TradeSkillMaster; not when it is not there, nor over a real one
    local addons, tsm, atr, there = rawget(_G, "C_AddOns"), rawget(_G, "TSM_API"), rawget(_G, "Auctionator"), false
    rawset(_G, "C_AddOns", { IsAddOnLoaded = function(n) return there and n == "ProfPlanner" end }); rawset(_G, "TSM_API", nil); rawset(_G, "Auctionator", nil)
    local l = { tostring(P.share()) }
    there = true; rawset(_G, "Auctionator", {}); l[#l + 1] = tostring(P.share()); rawset(_G, "Auctionator", nil)
    l[#l + 1] = tostring(P.share()) .. tostring(P.share())
    local ask = rawget(_G, "TSM_API").GetCustomPriceValue
    l[#l + 1] = tostring(ask("DBMinBuyout", "i:11")) .. tostring((ask("DBMinBuyout", "i:8"))) .. tostring((ask("Other", "i:11")))
    P.toggleShare(); l[#l + 1] = tostring((ask("DBMinBuyout", "i:11"))); P.toggleShare(); d.priceShare = nil
    out[#out + 1] = table.concat(l, ",")
    rawset(_G, "C_AddOns", addons); rawset(_G, "TSM_API", tsm); rawset(_G, "Auctionator", atr)
    -- the tooltip
    local lines, stack, bound = {}, 4, false
    local tip = { AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. "=" .. b end, AddLine = function(_, a) lines[#lines + 1] = a end,
        GetOwner = function() return { GetBagID = function() return 0 end, GetID = function() return 3 end } end }
    rawset(_G, "GameTooltip", tip); rawset(_G, "C_Container", { GetContainerItemInfo = function() return { stackCount = stack, isBound = bound } end })
    local coin = C_CurrencyInfo; C_CurrencyInfo = nil
    local function show(id) lines = {}; P.tip(tip, { id = id }); return "[" .. table.concat(lines, ";") .. "]" end
    out[#out + 1] = show(7); stack = 1; out[#out + 1] = show(9) .. show(8); bound = true; out[#out + 1] = show(7); bound = false
    fight = true; out[#out + 1] = show(7); fight = false; P.toggleTip(); out[#out + 1] = show(7); P.toggleTip()
    C_CurrencyInfo = coin
    P.open = nil; UF.say = say; d.prices, d.pricesAt, d.ahTip = prices, at, nil
    for _, n in ipairs(names) do rawset(_G, n, old[n]) end
    return table.concat(out, " | ")
end""")()
assert str(r) == ("None yet | 1trueAuction prices saved for 301 items.75/7/0nil | nil | 1 | 2:75/0/2:40/1/0 | falsetrue0 | true60 | false60 | 9999true0.15 | 40false0.05/9999 | 40 | 10>103 100>100 100>100 100>105 100>100 nil | 1true1true40 11The game gives the prices again in 6 minutes. | 2 | 77 | false,false,truefalse,77nilnil,nil | "
    "[Auction house=0g 0s 75c;All 4=0g 3s 0c;None for sale now, seen 2 days ago] | [Auction house=0g 0s 40c;1 for sale, seen today][] | [] | [] | []"), r
print("Auction prices: read in slices when the auction house opens, kept by realm and faction, shown in the tooltip: OK")

# Vendor: the guild bank pays a repair only when allowed and both the allowance and the bank cover it, else your own money
r = L("""function()
    local V = UbermocForever.Vendor
    local p = V.payer
    local out = {
        tostring(p(500, true, true, true, -1, 1000, 0)),     -- no allowance limit, the bank has enough
        tostring(p(500, true, true, true, 400, 1000, 900)),   -- allowance too small: own money
        tostring(p(500, true, true, true, 600, 300, 900)),    -- bank too poor: own money
        tostring(p(500, true, true, false, -1, 1000, 900)),   -- not allowed to repair from the bank
        tostring(p(500, false, true, true, -1, 1000, 900)),   -- Guild bank first is off
        tostring(p(500, true, false, true, -1, 1000, 100)),   -- no guild, not enough money
    }
    local paid
    local old = { CanMerchantRepair, GetRepairAllCost, IsInGuild, CanGuildBankRepair, GetGuildBankWithdrawMoney, GetGuildBankMoney, GetMoney, RepairAllItems }
    CanMerchantRepair = function() return true end
    GetRepairAllCost = function() return 500, true end
    IsInGuild = function() return true end
    CanGuildBankRepair = function() return true end
    GetGuildBankWithdrawMoney = function() return -1 end
    GetGuildBankMoney = function() return 5000 end
    GetMoney = function() return 900 end
    RepairAllItems = function(g) paid = g end
    V.repair(); out[#out + 1] = tostring(paid)
    V.toggleGuild(); V.repair(); out[#out + 1] = tostring(paid); V.toggleGuild()
    CanMerchantRepair, GetRepairAllCost, IsInGuild, CanGuildBankRepair, GetGuildBankWithdrawMoney, GetGuildBankMoney, GetMoney, RepairAllItems = table.unpack(old)
    return table.concat(out, ",")
end""")()
assert str(r) == "guild,self,self,self,self,nil,true,false", r
print("Vendor: repairs paid by the guild bank first when it can, else your own money: OK")

# Name-only nameplates: only the five listed pieces get alpha 0 (never the name or the cast bar), a reused plate gets
# each piece back to its OWN original alpha, and a forbidden, missing or nil plate makes no call at all
r = L("""function()
    local N = UbermocForever.Nameplates
    local savedDB, savedCan, savedSec, savedCN = UbermocForeverDB, UnitCanAttack, issecretvalue, C_NamePlate
    UbermocForeverDB = { plates = { enemy = true, friendly = false, prevOnlyName = nil } }
    issecretvalue = function(v) return v == "secret" end
    local attack = true
    UnitCanAttack = function(_, u) return u == "boss" or attack end
    local function piece(nm, a)
        local t = { name = nm, alpha = a, calls = 0 }
        t.SetAlpha = function(self, v) t.alpha = v; t.calls = t.calls + 1 end
        t.GetAlpha = function(self) return t.alpha end
        return t
    end
    local START = { HealthBarsContainer = 1, selectionHighlight = 0.25, aggroHighlight = 0.5, LevelFrame = 0.75,
                    name = 0.8, CastBarsContainer = 0.6, WidgetContainer = 0.4,
                    RaidTargetFrame = 0.3, ClassificationFrame = 0.2, AurasFrame = 0.1 }
    local HIDDEN = { "HealthBarsContainer", "selectionHighlight", "aggroHighlight", "ring" }
    local LEFT = { "LevelFrame", "PlayerLevelDiffFrame", "name", "CastBarsContainer", "WidgetContainer", "RaidTargetFrame", "ClassificationFrame", "AurasFrame" }
    local function plateFor(unit, forbidden, token)
        local uf = { unit = unit }
        for k, v in pairs(START) do uf[k] = piece(k, v) end
        -- the badge frame itself must never be touched; only its ring texture is hidden
        uf.PlayerLevelDiffFrame = piece("PlayerLevelDiffFrame", 0.9)
        uf.PlayerLevelDiffFrame.playerLevelDiffIcon = piece("ring", 0.9)
        uf.ring = uf.PlayerLevelDiffFrame.playerLevelDiffIcon   -- test-only alias so alphas() can read it
        if forbidden then uf.IsForbidden = function() return true end end
        return { namePlateUnitToken = token or unit, UnitFrame = uf }
    end
    local function alphas(pl, list)
        local s = {}
        for _, nm in ipairs(list) do s[#s + 1] = tostring(pl.UnitFrame[nm].alpha) end
        return table.concat(s, "-")
    end
    local out = {}
    -- a piece that is not there, or is there without a SetAlpha, is skipped
    local u = { HealthBarsContainer = piece("HealthBarsContainer", 1), LevelFrame = piece("LevelFrame", 0.75),
                PlayerLevelDiffFrame = { playerLevelDiffIcon = piece("ring", 0.9) },
                selectionHighlight = { name = "selectionHighlight" }, CastBarsContainer = { name = "CastBarsContainer" } }
    local names = {}
    for _, p in ipairs(N.parts(u)) do names[#names + 1] = p.name end
    out[#out + 1] = table.concat(names, "-")
    -- Enemies on: exactly the five pieces hidden, the name and the other containers never touched
    local p = plateFor("target")
    N.style(p)
    out[#out + 1] = alphas(p, HIDDEN) .. "/" .. alphas(p, LEFT)
    -- the same unit frame reused for a friendly unit with Friendly off: its own original alpha, not 1
    attack = false
    N.style(p)
    out[#out + 1] = alphas(p, HIDDEN)
    -- hidden twice in a row: the remembered alpha is still the one from before the first hide
    UbermocForeverDB.plates.enemy = true
    local pr = plateFor("target")
    attack = true
    N.style(pr); N.style(pr)
    UbermocForeverDB.plates.enemy = false
    N.style(pr)
    out[#out + 1] = alphas(pr, HIDDEN)
    -- a piece we never hid: no call
    local p2 = plateFor("target")
    UbermocForeverDB.plates.enemy = false
    N.style(p2)
    out[#out + 1] = tostring(p2.UnitFrame.HealthBarsContainer.calls)
    -- a plate the game will not show us, a plate with no unit frame, a nil plate: no call
    UbermocForeverDB.plates.enemy = true
    attack = true
    local p3 = plateFor("target", true)
    N.style(p3)
    out[#out + 1] = tostring(p3.UnitFrame.HealthBarsContainer.calls)
    N.style({ UnitFrame = nil })
    N.style(nil)
    -- a secret answer for the kind counts as unknown: everything put back
    UbermocForeverDB.plates.enemy = true
    local p4 = plateFor("target")
    N.style(p4)
    attack = "secret"
    N.style(p4)
    out[#out + 1] = alphas(p4, HIDDEN)
    -- switching the option off brings the bars back on a plate already shown
    local p5 = plateFor("target")
    attack = true
    N.style(p5)
    UbermocForeverDB.plates.enemy = false
    N.style(p5)
    out[#out + 1] = alphas(p5, HIDDEN)
    -- the game refuses one piece: that piece keeps its own alpha, the rest still hides
    UbermocForeverDB.plates.enemy = true
    local p6 = plateFor("target")
    p6.UnitFrame.LevelFrame.SetAlpha = function() error("the game refuses") end
    N.style(p6)
    out[#out + 1] = alphas(p6, HIDDEN)
    -- GetAlpha can answer a secret value: it cannot be remembered, so that piece goes back to 1, the others to their own
    local p7 = plateFor("target")
    p7.UnitFrame.aggroHighlight.GetAlpha = function(self) return "secret" end
    N.style(p7)
    attack = false
    N.style(p7)
    out[#out + 1] = alphas(p7, HIDDEN)
    -- the events: NAME_PLATE_UNIT_ADDED for a unit, UNIT_FACTION restyles the plate that unit has
    local pe = plateFor("target", false, "boss")   -- its own unit is a boss, the event talks about target
    C_NamePlate = {
        GetNamePlates = function() return { p2, pe } end,
        GetNamePlateForUnit = function(unit) return (unit == "target") and pe or nil end,
    }
    local evs = rawget(N._frame, "__events")
    out[#out + 1] = tostring(evs["NAME_PLATE_UNIT_ADDED"]) .. "," .. tostring(evs["UNIT_FACTION"]) .. "," ..
                    tostring(evs["PLAYER_REGEN_ENABLED"])
    local sc = rawget(N._frame, "__scripts")
    -- the kind comes from the plate's own unit, not from the unit in the event: boss = enemy, so it is hidden
    UbermocForeverDB.plates.enemy = true
    attack = false
    sc.OnEvent(f, "NAME_PLATE_UNIT_ADDED", "target")
    local q = __calls.timers or {}; __calls.timers = {}
    for _, fn in ipairs(q) do fn() end   -- the plate is styled in one deferred pass
    out[#out + 1] = alphas(pe, HIDDEN)
    -- flipping the option through the page re-styles the plates already on screen
    UbermocForeverDB.plates.enemy = false
    N.toggle("enemy")
    out[#out + 1] = alphas(pe, HIDDEN)
    N.toggle("enemy")
    out[#out + 1] = alphas(pe, HIDDEN)
    -- GetNamePlates answers nil: nothing is set and nothing fails
    C_NamePlate = { GetNamePlates = function() return nil end, GetNamePlateForUnit = function() return nil end }
    N.applyAll()
    out[#out + 1] = "ok"
    UbermocForeverDB, UnitCanAttack, issecretvalue, C_NamePlate = savedDB, savedCan, savedSec, savedCN
    return table.concat(out, "|")
end""")()
assert str(r) == ("HealthBarsContainer-ring|0-0-0-0/0.75-0.9-0.8-0.6-0.4-0.3-0.2-0.1|1-0.25-0.5-0.9|"
                  "1-0.25-0.5-0.9|0|0|1-0.25-0.5-0.9|1-0.25-0.5-0.9|0-0-0-0|"
                  "1-0.25-1-0.9|true,true,true|0-0-0-0|0-0-0-0|1-0.25-0.5-0.9|ok"), r
print("Nameplates: only the bar, highlights and level ring hidden (level and badge number kept), each piece gets its own original alpha back, forbidden and missing plates make no call: OK")

# Nameplates CVar: on keeps the value the player had and gives it back on Off, nothing is written in combat, a nil
# GetCVar answer is survived (nothing remembered, so nothing written)
r = L("""function()
    local N = UbermocForever.Nameplates
    local savedDB, oldGet, oldSet, oldLock, oldCN = UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown, C_NamePlate
    UbermocForeverDB = { plates = { enemy = false, friendly = false, prevOnlyName = nil } }
    C_NamePlate = { GetNamePlates = function() return {} end, GetNamePlateForUnit = function() return nil end }
    local cv = { value = "0" }
    local wrote = {}
    GetCVar = function() return cv.value end
    SetCVar = function(k, v) wrote[#wrote + 1] = tostring(v); cv.value = v end
    local lock = false
    InCombatLockdown = function() return lock end
    N.pending = false
    local out = {}
    UbermocForeverDB.plates.friendly = true
    N.syncCVar()
    out[#out + 1] = table.concat(wrote, ",") .. "=" .. tostring(UbermocForeverDB.plates.prevOnlyName)
    UbermocForeverDB.plates.friendly = false
    N.syncCVar()
    out[#out + 1] = table.concat(wrote, ",") .. "=" .. tostring(UbermocForeverDB.plates.prevOnlyName)
    lock = true
    UbermocForeverDB.plates.friendly = true
    N.syncCVar()
    out[#out + 1] = tostring(N.pending) .. "=" .. table.concat(wrote, ",")
    lock = false
    rawget(N._frame, "__scripts").OnEvent(N._frame, "PLAYER_REGEN_ENABLED", nil)
    out[#out + 1] = tostring(N.pending) .. "=" .. table.concat(wrote, ",")
    N.toggle("friendly")                                   -- Off: the player's value is given back
    out[#out + 1] = table.concat(wrote, ",")
    cv.value = nil
    UbermocForeverDB.plates = { enemy = false, friendly = true, prevOnlyName = nil }
    N.syncCVar()
    out[#out + 1] = table.concat(wrote, ",") .. "=" .. tostring(UbermocForeverDB.plates.prevOnlyName)
    GetCVar = function() error("restricted") end       -- a raising GetCVar is survived, nothing written
    N.syncCVar()
    out[#out + 1] = table.concat(wrote, ",")
    UbermocForeverDB.plates = { enemy = false, friendly = false, prevOnlyName = nil }
    N.toggle("enemy"); out[#out + 1] = tostring(N.enabled("enemy"))
    N.toggle("enemy"); out[#out + 1] = tostring(N.enabled("enemy"))
    UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown, C_NamePlate = savedDB, oldGet, oldSet, oldLock, oldCN
    return table.concat(out, "|")
end""")()
assert str(r) == "1=0|1,0=nil|true=1,0|false=1,0,1|1,0,1,0|1,0,1,0=nil|1,0,1,0|true|false", r
print("Nameplates CVar: the player's value is kept and given back, nothing written in combat, nil GetCVar survived: OK")

# Nameplates: nothing of the game's is called beyond SetAlpha and the one CVar
src = open(ADDON + "/Nameplates.lua", encoding="utf-8").read()
for bad in ["hooksecurefunc", "OnUpdate", "SetPoint", "UnitHealth", "UnitName", "UnitClass", "GetText", ":Show(", ":Hide("]:
    assert bad not in src, "Nameplates.lua contains " + bad
assert src.count("SetCVar") == 1, "SetCVar must be written in one place"
print("Nameplates: no hook, no OnUpdate, no anchoring, no unit data, no Show/Hide, one SetCVar: OK")

# Plate range: On writes 45 to the game's two distance CVars, keeps what the player had and gives it back on Off, nothing
# is written during combat and what waits is applied when the fight ends, a nil or raising GetCVar writes nothing, and a
# setting that is On is applied again at login. FAKE(C44): the stub SetCVar stands for C_CVar.SetCVar, which takes the cvar
# name and value as cstrings and only works on cvars that are not read only and not secure. FAKE(C2): the stub values are
# the strings the game keeps, as Ketho's Forever rows show ("45.000000" and "40.000000").
r = L("""function()
    local PR = UbermocForever.PlateRange
    local savedDB, oldGet, oldSet, oldLock = UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown
    local cv = { nameplateMaxDistance = "45.000000", nameplatePlayerMaxDistance = "40.000000" }
    local wrote = {}
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) wrote[#wrote + 1] = k .. "=" .. tostring(v); cv[k] = v end
    local lock = false
    InCombatLockdown = function() return lock end
    local out = {}
    UbermocForeverDB = { platerange = { on = false } }   -- default is On (the author's setting); pin Off for this run
    PR.pending = false
    PR.sync()                                  -- Off and never written: nothing is written
    out[#out + 1] = table.concat(wrote, ",")
    PR.toggle()                                -- On: the player's values are remembered, 45 written to both
    out[#out + 1] = table.concat(wrote, ",")
    wrote = {}
    PR.toggle()                                -- Off: the player's values are given back
    out[#out + 1] = table.concat(wrote, ",")
    wrote = {}
    lock = true
    PR.toggle()                                -- On during combat: nothing is written, it waits
    out[#out + 1] = tostring(PR.pending) .. "=" .. table.concat(wrote, ",")
    lock = false
    rawget(PR._frame, "__scripts").OnEvent(PR._frame, "PLAYER_REGEN_ENABLED", nil)
    out[#out + 1] = tostring(PR.pending) .. "=" .. table.concat(wrote, ",")
    wrote = {}
    UbermocForeverDB = { platerange = { on = false } }   -- a fresh Off at login applies nothing
    rawget(PR._frame, "__scripts").OnEvent(PR._frame, "PLAYER_ENTERING_WORLD", nil)
    out[#out + 1] = table.concat(wrote, ",")
    UbermocForeverDB = {}                      -- an On setting is applied again at login
    PR.db().on = true
    rawget(PR._frame, "__scripts").OnEvent(PR._frame, "PLAYER_ENTERING_WORLD", nil)
    out[#out + 1] = table.concat(wrote, ",")
    wrote = {}
    UbermocForeverDB = { platerange = { on = false } }   -- pin Off so the toggle goes On and reads the player's values
    cv.nameplateMaxDistance = nil
    PR.toggle()                                -- nil GetCVar answer: nothing remembered, nothing written for it
    out[#out + 1] = table.concat(wrote, ",") .. "=" .. tostring(PR.db().backup.nameplateMaxDistance)
    wrote = {}
    UbermocForeverDB = { platerange = { on = false } }   -- pin Off for the On toggle
    GetCVar = function() error("restricted") end
    PR.toggle()                                -- a raising GetCVar is survived, nothing written
    out[#out + 1] = table.concat(wrote, ",")
    -- a distance saved by 1.3.123 / 1.3.124 is dropped and never written
    cv.nameplateMaxDistance = "45.000000"
    GetCVar = function(k) return cv[k] end
    wrote = {}
    UbermocForeverDB = { platerange = { on = true, yards = 100, step = 5 } }
    PR.sync()
    out[#out + 1] = table.concat(wrote, ",") .. "=" .. tostring(PR.db().yards) .. tostring(PR.db().step)
    UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown = savedDB, oldGet, oldSet, oldLock
    return table.concat(out, "|")
end""")()
want = ("|nameplateMaxDistance=45,nameplatePlayerMaxDistance=45"
        "|nameplateMaxDistance=45.000000,nameplatePlayerMaxDistance=40.000000"
        "|true="
        "|false=nameplateMaxDistance=45,nameplatePlayerMaxDistance=45"
        "||nameplateMaxDistance=45,nameplatePlayerMaxDistance=45"
        "|nameplatePlayerMaxDistance=45=nil"
        "|"
        "|nameplateMaxDistance=45,nameplatePlayerMaxDistance=45=nilnil")
assert str(r) == want, (r, want)
print("Plate range: On writes 45 to both distance CVars, keeps and gives back the player's values, defers in combat, "
      "survives a nil or raising GetCVar, applies an On setting at login, drops an old saved distance: OK")

# While you are dead: what makes a noise is counted, with who asked; nothing while you live; the last three deaths are kept
r = L("""function()
    local UF = UbermocForever
    local D = UF.Diag
    local savedDB, savedDead, savedTime, savedHook, savedSound, savedShow, savedHide, savedStack = UbermocForeverDB, UnitIsDeadOrGhost, GetTime, hooksecurefunc, PlaySound, StaticPopup_Show, StaticPopup_Hide, debugstack
    local dead, t = false, 100
    UbermocForeverDB = {}
    UnitIsDeadOrGhost = function() return dead end
    GetTime = function() return t end
    debugstack = function() return "GameDialog.lua:758" end
    PlaySound, StaticPopup_Show, StaticPopup_Hide = function() end, function() end, function() end
    hooksecurefunc = function(name, fn) local was = _G[name]; _G[name] = function(...) was(...); fn(...) end end
    local function life(e) rawget(D._life, "__scripts").OnEvent(D._life, e) end
    local function hear(e, a, b) rawget(D._listen, "__scripts").OnEvent(D._listen, e, a, b) end
    local out = {}
    life("PLAYER_ENTERING_WORLD"); PlaySound(850)
    out[#out + 1] = tostring(UbermocForeverDB.deathLog)                       -- alive: nothing
    dead = true; life("PLAYER_DEAD"); life("PLAYER_ALIVE")                    -- released: still the same death
    for i = 1, 5 do t = t + 0.25; PlaySound(850); StaticPopup_Show("RECOVER_CORPSE") end
    t = t + 1; PlaySound(850); hear("CVAR_UPDATE", "cvarX", "1"); hear("UI_ERROR_MESSAGE", 50, "You are dead"); hear("CORPSE_IN_RANGE")
    local L = UbermocForeverDB.deathLog
    local s = L[1].seen["sound 850"]
    out[#out + 1] = #L .. "," .. s.n .. "," .. s.first .. "," .. s.last .. "," .. s.gap .. "," .. s.stack
    out[#out + 1] = tostring(L[1].seen["question RECOVER_CORPSE"].n) .. tostring(L[1].seen["CVAR_UPDATE cvarX"].n) .. tostring(L[1].seen["UI_ERROR_MESSAGE You are dead"].n) .. tostring(L[1].seen["CORPSE_IN_RANGE"].n)
    dead = false; life("PLAYER_UNGHOST"); PlaySound(850)
    out[#out + 1] = tostring(L[1].seen["sound 850"].n)                       -- alive again: no more
    for i = 1, 4 do dead = true; life("PLAYER_DEAD"); for k = 1, 100 do PlaySound(k) end; dead = false; life("PLAYER_UNGHOST") end
    local kinds = 0; for _ in pairs(L[3].seen) do kinds = kinds + 1 end
    out[#out + 1] = #L .. "," .. kinds
    UbermocForeverDB, UnitIsDeadOrGhost, GetTime, hooksecurefunc, PlaySound, StaticPopup_Show, StaticPopup_Hide, debugstack = savedDB, savedDead, savedTime, savedHook, savedSound, savedShow, savedHide, savedStack
    return table.concat(out, "|")
end""")()
assert str(r) == "nil|1,6,0.25,2.25,0.25,GameDialog.lua:758|5111|6|3,60", r
print("While dead: sounds, questions and events are counted with who asked, not while alive, three deaths kept: OK")

# The camera's zoom limit: on from the start at the furthest, the player's own is kept and given back, a game that takes less gets less
r = L("""function()
    local Z = UbermocForever.Zoom
    local savedDB, oldGet, oldSet = UbermocForeverDB, GetCVar, SetCVar
    local cv, most, wrote, mode = "1", 99, {}, "refuse"
    GetCVar = function(k) if k == Z.CVAR then return cv end end
    SetCVar = function(k, v)                         -- FAKE: a game that refuses, or cuts down, what is over its most
        wrote[#wrote + 1] = v
        if tonumber(v) <= most then cv = v elseif mode == "cut" then cv = tostring(most) end
    end
    local out = {}
    local function login() rawget(Z._frame, "__scripts").OnEvent(Z._frame, "PLAYER_ENTERING_WORLD") end
    local function note(s) out[#out + 1] = s .. ":" .. tostring(cv) .. ":" .. table.concat(wrote, ","); wrote = {} end
    UbermocForeverDB = {}
    login(); note(Z.name())                          -- the first login
    login(); note("again")                           -- nothing to write the second time
    Z.next(1); note(Z.name())                        -- round to the game's own: the 1 is back
    login(); note("off")                             -- and stays
    Z.next(1); note(Z.name())
    Z.next(1); note(Z.name())
    most, cv, UbermocForeverDB = 2.6, "1.5", {}; login(); note("refuses")
    Z.next(1); note("own")
    mode, UbermocForeverDB = "cut", {}; login(); note("cuts")
    cv, most, UbermocForeverDB = "4", 99, {}         -- the addon's settings were reset: our own 4 is not the player's
    login(); Z.next(1); note("reset")
    cv, UbermocForeverDB = nil, {}; login(); note("none")
    UbermocForeverDB, GetCVar, SetCVar = savedDB, oldGet, oldSet
    return table.concat(out, "|")
end""")()
assert str(r).split("|") == ["As far as it goes:4:4", "again:4:", "The game's own:1:1", "off:1:", "2 times as far:2:2", "3 times as far:3:3",
    "refuses:2.6:4,3.4,3,2.6", "own:1.5:1.5", "cuts:2.6:4,3.4,3", "reset:1:1", "none:nil:"], r
print("Zoom: the furthest from the start, the player's own given back, less when the game takes less, nothing written twice: OK")

# 1.3.144: a brand-new install defaults to On (the author's setting, UF.SEED), so login applies it.
r = L("""function()
    local PR = UbermocForever.PlateRange
    local savedDB, oldGet, oldSet, oldLock = UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown
    local cv = { nameplateMaxDistance = "45.000000", nameplatePlayerMaxDistance = "40.000000" }
    local wrote = {}
    GetCVar = function(k) return cv[k] end
    SetCVar = function(k, v) wrote[#wrote + 1] = k .. "=" .. tostring(v); cv[k] = v end
    InCombatLockdown = function() return false end
    UbermocForeverDB = {}
    PR.pending = false
    local on = tostring(PR.db().on)
    rawget(PR._frame, "__scripts").OnEvent(PR._frame, "PLAYER_ENTERING_WORLD", nil)
    UbermocForeverDB, GetCVar, SetCVar, InCombatLockdown = savedDB, oldGet, oldSet, oldLock
    return on .. "|" .. table.concat(wrote, ",")
end""")()
assert str(r) == ("true|nameplateMaxDistance=45,nameplatePlayerMaxDistance=45"), (r)
print("Plate range: a brand-new install defaults to On and applies it at login: OK")

# NameHealth: nothing is read back from our strings or the bar, no health numbers, no hook, no game method
src = open(ADDON + "/NameHealth.lua", encoding="utf-8").read()
for bad in ["hooksecurefunc", "GetText", "GetStringWidth", "GetWidth", "GetHeight", "GetLeft",
            "GetRight", "GetTop", "GetBottom", "GetCenter", "UnitHealth(", "UnitHealthMax", "UnitHealthMin",
            "SetShowOnlyName", "RegisterEvent", "UpdateShownState", "UpdateAnchors", "UpdateName",
            "SetAlpha", "GetAlpha", "SetCVar"]:
    assert bad not in src, "NameHealth.lua contains " + bad
assert src.count("pcall(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)") == 2, src.count("pcall(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)")
assert src.count("UnitHealthPercent(unit, ") == 0, "UnitHealthPercent must only be called inside pcall"
assert src.count('"OnUpdate"') == 1, "one shared ticker for every plate, never one for each"
assert src.count("RegisterUnitEvent") == 2, src.count("RegisterUnitEvent")
print("NameHealth: no hook, one shared OnUpdate, nothing read of our strings or the bar, no health numbers, the secret "
      "values go straight to SetText and SetValue, Show/Hide only through Nameplates: OK")

# NameHealth (the name as the health bar): the secret name and the secret percent must reach the calls that accept
# them unchanged - the test compares the identity of what a call received - the game's name is hidden only after our
# text is in place, and any failure leaves the game's name visible. Our objects are plain tables that record calls.
r = L("""function()
    local NH = UbermocForever.NameHealth
    local N = UbermocForever.Nameplates
    local saved = { UbermocForeverDB, CreateFrame, issecretvalue, UnitName, UnitHealthPercent, CurveConstants,
                    UnitIsPlayer, UnitClass, UnitReaction, UnitIsTapDenied, RAID_CLASS_COLORS, C_NamePlate, UnitCanAttack }
    UbermocForeverDB = { plates = { enemy = true, friendly = false, health = true, percent = true } }
    issecretvalue = function(v) return (type(v) == "table" and v.secret == true) or v == "secret" end
    local NAME = { secret = true }
    local PCT = { secret = true }
    UnitName = function() return NAME end
    UnitHealthPercent = function() return PCT end
    CurveConstants = { ScaleTo100 = { curve = true } }
    UnitCanAttack = function(a, u) return u == "target" end      -- two args: UnitCanAttack("player", unit)
    local R = { target = 1, p2 = 4, p4 = 4, p5 = 6, p6 = 3 }
    UnitReaction = function(a, u) return R[u] end                -- two args: UnitReaction("player", unit)
    UnitIsPlayer = function(u) return u == "p1" or u == "p2" end  -- one arg
    UnitClass = function(u)
        if u == "p1" then return "Warrior", "WARRIOR" end
        if u == "p2" then return "SecretName", { secret = true } end
        return nil, nil
    end
    UnitIsTapDenied = function(u) return u == "p3" end            -- one arg
    RAID_CLASS_COLORS = { WARRIOR = { r = 0.8, g = 0.6, b = 0.4 } }

    local reg = {}
    local function obj(kind, role, m)
        local t = { kind = kind, role = role, mark = m, points = {}, events = {}, scripts = {},
                    unreg = 0, sets = 0, values = 0, shows = 0, hides = 0, acalls = 0,
                    raise = (m and reg[m] and reg[m].raise) or nil }
        t.Show = function() t.shows = t.shows + 1 end
        t.Hide = function() t.hides = t.hides + 1 end
        t.SetPoint = function(_, p, ref, rp) t.points[#t.points + 1] = p .. "/" .. ref.role .. "/" .. rp end
        t.ClearAllPoints = function() t.points = {} end
        t.SetTextColor = function(_, cr, cg, cb) t.color = cr .. "," .. cg .. "," .. cb end
        t.SetJustifyH = function(_, j) t.justify = j end
        t.SetFont = function(_, fnt, size, flags) t.font = fnt .. "," .. size .. "," .. flags end
        t.SetVertexColor = function(_, cr, cg, cb, a) t.vertex = cr .. "," .. cg .. "," .. cb .. "," .. a end
        t.SetMinMaxValues = function(_, lo, hi) t.minmax = lo .. "-" .. hi end
        t.SetValue = function(_, v) t.values = t.values + 1; t.value = v end
        t.SetClipsChildren = function(_, v) t.clips = v and true or false end
        t.SetFrameLevel = function(_, lvl) t.level = lvl end
        t.GetFrameLevel = function() return 1 end
        t.IsVisible = function() return true end
        t.SetStatusBarTexture = function(_, path) t.texture = path; t.tex = obj("texture", "tex", t.mark) end
        t.GetStatusBarTexture = function() return t.tex end
        t.RegisterUnitEvent = function(_, ev, u) t.events[ev] = u end
        t.RegisterEvent = function(_, ev) t.events[ev] = "global" end   -- a global event would show here
        t.UnregisterAllEvents = function() t.unreg = t.unreg + 1; t.events = {} end
        t.SetScript = function(_, ev, fn) t.scripts[ev] = fn end
        t.CreateFontString = function(self)
            local n = reg[self.mark].fscount + 1
            reg[self.mark].fscount = n
            reg[self.mark].fs[n] = obj("fontstring", "fs" .. n, self.mark)
            return reg[self.mark].fs[n]
        end
        t.SetText = function(_, v)
            t.text = v
            if t.raise then error("the game refuses SetText") end
            t.sets = t.sets + 1
            reg[t.mark].order[#reg[t.mark].order + 1] = t.role
        end
        t.SetFormattedText = function(_, fmt, v) t.sets = t.sets + 1; t.fmt = fmt; t.text = v end
        t.SetAlpha = function(_, v)
            t.acalls = t.acalls + 1; t.alpha = v
            reg[t.mark].order[#reg[t.mark].order + 1] = t.role
        end
        t.GetAlpha = function() return t.alpha end
        -- nothing of ours takes the mouse: the game's name is hidden by alpha only
        t.EnableMouse = function(_, v) t.mouse = v end
        t.SetMouseEnabled = function(_, v) t.mouse = v end
        t.GetAlpha = function() return t.alpha end
        return t
    end
    CreateFrame = function(kind, name, parent)
        local r = parent and reg[parent.mark]
        if not r then return nil end
        local t = obj(kind, "f" .. (#r.frames + 1), parent.mark)
        t.parent = parent                                  -- ours is a child of the plate's unit frame
        r.frames[#r.frames + 1] = t
        return t
    end
    local function mark(m) reg[m] = { m = m, frames = {}, fs = {}, fscount = 0, order = {} }; return reg[m] end
    local function plate(m, unit)
        local rr = mark(m)
        local uf = { unit = unit, mark = m }
        uf.name = obj("gamename", "name", m)
        uf.name.alpha = 0.8
        uf.name.GetJustifyH = function() return "CENTER" end
        uf.name.GetFont = function() return "Arial", 12, "OUTLINE" end   -- the flags are text, as the game returns them
        rr.name = uf.name; rr.uf = uf
        return { namePlateUnitToken = unit, UnitFrame = uf }
    end
    local function col(u) local a, b, c = NH.baseColor(u); return a .. "," .. b .. "," .. c end
    local out = {}
    out[#out + 1] = "colors=" .. col("p1") .. ";" .. col("p2") .. ";" .. col("p3") .. ";" .. col("p4") .. ";" ..
                    col("p5") .. ";" .. col("p6") .. ";" .. col("p7")
    -- a full plate: our text and the bar value get the secret values unchanged, the game's name is hidden last
    local p = plate("m1", "target")
    local okshow = NH.show(p.UnitFrame, "target", { health = true, percent = true })
    local rr = reg.m1
    out[#out + 1] = "m1=" .. tostring(okshow) .. "," .. tostring(rr.fs[1].text == NAME) .. "," ..
                    tostring(rr.fs[2].text == NAME) .. "," .. tostring(rr.fs[3].text == PCT) .. "," ..
                    tostring(rr.fs[3].fmt == "%.0f%%") .. "," .. tostring(rr.frames[3].value == PCT) .. "," ..
                    table.concat(rr.order, "+") .. "," .. tostring(rr.name.alpha)
    out[#out + 1] = "anchors=" .. rr.fs[1].points[1] .. "|" .. rr.fs[2].points[1] .. "|" .. rr.fs[3].points[1] ..
                    "|" .. rr.frames[3].points[1] .. "," .. rr.frames[3].points[2] .. "|" ..
                    rr.frames[2].points[1] .. "," .. rr.frames[2].points[2]
    out[#out + 1] = "look=" .. rr.fs[1].font .. "," .. rr.fs[2].font .. "," .. rr.fs[3].font .. "," ..
                    rr.fs[1].justify .. "," .. rr.fs[2].justify .. "," .. rr.fs[3].justify .. "," ..
                    rr.fs[1].color .. "," .. rr.fs[2].color .. "," .. rr.fs[3].color .. "," ..
                    tostring(rr.frames[2].clips) .. "," .. tostring(rr.frames[2].level) .. "," ..
                    tostring(rr.frames[3].value == PCT) .. "," .. rr.frames[3].texture .. "," ..
                    rr.frames[3].tex.vertex .. "," .. rr.frames[3].minmax
    out[#out + 1] = "ours=" .. tostring(rr.frames[1].parent == rr.uf) .. "," .. tostring(rr.frames[1].mouse) ..
                    "," .. tostring(rr.frames[2].mouse) .. "," .. tostring(rr.frames[3].mouse) .. "," ..
                    tostring(rr.fs[1].mouse) .. "," .. tostring(rr.fs[2].mouse) .. "," .. tostring(rr.fs[3].mouse) ..
                    "," .. tostring(rr.frames[2].parent == rr.uf) .. "," ..
                    tostring(rr.frames[3].parent == rr.uf) .. "," ..
                    tostring(rr.frames[4].parent == rr.uf)
    out[#out + 1] = "events=" .. tostring(rr.frames[4].events["UNIT_HEALTH"]) .. "," ..
                    tostring(rr.frames[4].events["UNIT_MAXHEALTH"]) .. "," .. tostring(rr.frames[4].unreg)
    -- the handler: another unit does nothing, this unit updates the value and the percent text
    local sc = rr.frames[4].scripts.OnEvent
    sc(rr.frames[4], "UNIT_HEALTH", "other")
    out[#out + 1] = "otherunit=" .. tostring(rr.frames[3].values) .. "," .. tostring(rr.fs[3].sets)
    sc(rr.frames[4], "UNIT_HEALTH", "target")
    out[#out + 1] = "ownunit=" .. tostring(rr.frames[3].values) .. "," .. tostring(rr.fs[3].sets)
    -- clear gives the game's name its own alpha back, and the handler does nothing after it
    NH.clear(p.UnitFrame)
    out[#out + 1] = "clear=" .. tostring(rr.name.alpha) .. "," .. tostring(rr.frames[4].unreg)
    sc(rr.frames[4], "UNIT_HEALTH", "target")
    out[#out + 1] = "afterclear=" .. tostring(rr.frames[3].values)
    -- a plate reused for another unit: the old unit's events go before the new ones
    local p2 = plate("m2", "focus")
    NH.show(p2.UnitFrame, "target", { health = true, percent = true })     -- the plate is first the target's
    NH.show(p2.UnitFrame, "focus", { health = true, percent = true })      -- then the same plate for another unit
    out[#out + 1] = "reuse=" .. tostring(reg.m2.frames[4].events["UNIT_HEALTH"]) .. "," ..
                    tostring(reg.m2.frames[4].unreg)
    -- UnitHealthPercent is not there: nothing of ours is put on the plate, the game's name is left alone
    UnitHealthPercent = nil
    local p3 = plate("m3", "target")
    out[#out + 1] = "nopercent=" .. tostring(NH.show(p3.UnitFrame, "target", { health = true, percent = true })) ..
                    "," .. tostring(reg.m3.name.alpha) .. "," .. tostring(#reg.m3.frames)
    UnitHealthPercent = function() return PCT end
    -- our text is refused: the game's name was never hidden
    local p4 = plate("m4", "target")
    reg.m4.raise = true
    out[#out + 1] = "refused=" .. tostring(NH.show(p4.UnitFrame, "target", { health = true, percent = true })) ..
                    "," .. tostring(reg.m4.name.alpha) .. "," .. table.concat(reg.m4.order, "+")
    -- health off: the bar and the clip stay hidden, the percent is still written
    local p5 = plate("m5", "target")
    NH.show(p5.UnitFrame, "target", { health = false, percent = true })
    out[#out + 1] = "healthoff=" .. tostring(reg.m5.frames[3].values) .. "," .. tostring(reg.m5.frames[3].hides) ..
                    "," .. tostring(reg.m5.frames[2].hides) .. "," .. tostring(reg.m5.fs[3].sets) .. "," ..
                    tostring(reg.m5.name.alpha)
    -- percent off: the percent string is not written and stays hidden
    local p6 = plate("m6", "target")
    NH.show(p6.UnitFrame, "target", { health = true, percent = false })
    out[#out + 1] = "percentoff=" .. tostring(reg.m6.fs[3].sets) .. "," .. tostring(reg.m6.fs[3].hides)
    -- both off: the game's name is the only name, nothing of ours is put on the plate
    local p7 = plate("m7", "target")
    out[#out + 1] = "bothoff=" .. tostring(NH.show(p7.UnitFrame, "target", { health = false, percent = false })) ..
                    "," .. tostring(reg.m7.name.alpha) .. "," .. tostring(reg.m7.name.acalls)
    -- the settings route through Nameplates, and a toggle re-styles the plates already on screen
    local p8 = plate("m8", "target")
    C_NamePlate = { GetNamePlates = function() return { p8 } end,
                    GetNamePlateForUnit = function(u) return (u == "target") and p8 or nil end }
    N.style(p8)
    out[#out + 1] = "style=" .. tostring(reg.m8.fs[1].sets) .. "," .. tostring(reg.m8.name.alpha)
    NH.toggle("health")
    out[#out + 1] = "toggle=" .. tostring(UbermocForeverDB.plates.health) .. "," ..
                    tostring(reg.m8.frames[3].hides) .. "," .. tostring(reg.m8.name.alpha)
    NH.toggle("percent")   -- both off again: the plate goes back to the game's own name
    out[#out + 1] = "offs=" .. tostring(UbermocForeverDB.plates.health) .. "," ..
                    tostring(UbermocForeverDB.plates.percent) .. "," .. tostring(reg.m8.name.alpha)
    UbermocForeverDB, CreateFrame, issecretvalue, UnitName, UnitHealthPercent, CurveConstants, UnitIsPlayer,
    UnitClass, UnitReaction, UnitIsTapDenied, RAID_CLASS_COLORS, C_NamePlate, UnitCanAttack = table.unpack(saved)
    return table.concat(out, " | ")
end""")()
expected = ("colors=0.8,0.6,0.4;1,0.85,0.1;0.55,0.55,0.55;1,0.85,0.1;0.15,0.8,0.15;1,0.5,0.1;1,1,1 | "
            "m1=true,true,true,true,true,true,fs1+fs2+name,0 | "
            "anchors=CENTER/name/CENTER|CENTER/fs1/CENTER|LEFT/fs1/RIGHT|TOPLEFT/fs1/TOPLEFT,"
            "BOTTOMRIGHT/fs1/BOTTOMRIGHT|TOPLEFT/tex/TOPRIGHT,BOTTOMRIGHT/f3/BOTTOMRIGHT | "
            "look=Arial,12,OUTLINE,Arial,12,OUTLINE,Arial,12,OUTLINE,CENTER,CENTER,LEFT,0.85,0.15,0.15,1,1,1,0.85,0.15,0.15,"
            "true,2,true,Interface\\Buttons\\WHITE8x8,1,1,1,0,0-100 | "
            "ours=true,nil,nil,nil,nil,nil,nil,true,true,true | events=target,target,1 | otherunit=1,1 | "
            "ownunit=2,2 | clear=0.8,2 | afterclear=2 | reuse=focus,2 | nopercent=false,0.8,0 | "
            "refused=false,0.8, | healthoff=0,1,1,1,0 | percentoff=0,1 | bothoff=false,0.8,0 | "
            "style=1,0 | toggle=false,1,0 | offs=false,false,0.8")
assert str(r) == expected, r
print("NameHealth: the name is the bar (white ghost under a clip), the secret name and percent only pass "
      "through, the game's name is hidden only after ours is in place, a refused call leaves it visible: OK")

# NameHealth, found in review (1.3.119): the game's font flags are TEXT (a number made ours never get a font, and a text without
# a font raises "Font not set", so the new name never showed); UnitHealthPercent can raise for a restricted unit and must not
# escape; one failing plate must not stop the others; the unit in a health event can be a secret and must not be compared.
r = L("""function()
    local NH, N = UbermocForever.NameHealth, UbermocForever.Nameplates
    local saved = { UbermocForeverDB, CreateFrame, issecretvalue, UnitName, UnitHealthPercent, CurveConstants, UnitReaction,
                    UnitCanAttack, C_NamePlate, STANDARD_TEXT_FONT, N.style }
    UbermocForeverDB = { plates = { enemy = true, friendly = false, health = true, percent = true } }
    issecretvalue = function(v) return (type(v) == "table" and v.secret == true) or v == "secret-unit" end
    local PCT, PCT2 = { secret = true }, { secret = true }
    local pctNow, pctRaises = PCT, false
    UnitName = function() return { secret = true } end
    UnitHealthPercent = function() if pctRaises then error("restricted unit") end return pctNow end
    CurveConstants = { ScaleTo100 = {} }
    UnitReaction = function() return 1 end
    UnitCanAttack = function() return true end
    STANDARD_TEXT_FONT = "Fonts/FRIZQT__.TTF"
    local created = {}
    local noop = function() end
    local function new(kind)
        local t = { kind = kind, scripts = {} }
        return setmetatable(t, { __index = function(self, k)
            if k == "CreateFontString" then return function() return new("fs") end end
            if k == "GetStatusBarTexture" then return function() return new("tex") end end
            if k == "GetFrameLevel" then return function() return 5 end end
            if k == "IsVisible" then return function() return true end end
            if k == "SetScript" then return function(s, n, f) s.scripts[n] = f end end
            if k == "SetFont" then return function(s, f) s.font = f end end
            if k == "SetText" then return function(s, x) if not s.font then error("Font not set") end s.text = x end end
            if k == "SetFormattedText" then return function(s, f, x) if not s.font then error("Font not set") end s.fmt = x end end
            if k == "SetValue" then return function(s, v) s.value = v end end
            if k == "SetAlpha" then return function(s, a) s.alpha = a end end
            if k == "GetAlpha" then return function(s) return s.alpha or 1 end end
            if type(k) == "string" and k:match("^%u") then return noop end   -- a method; lowercase names are plain data
            return nil
        end })
    end
    CreateFrame = function(kind) local t = new(kind); created[#created + 1] = t; return t end
    local function plate(fontCall)
        local uf = { unit = "target", name = new("name") }
        uf.name.GetJustifyH = function() return "CENTER" end
        uf.name.GetFont = fontCall
        return { namePlateUnitToken = "target", UnitFrame = uf }
    end
    local out = {}
    -- 1: the font exactly as the game returns it (flags are text): ours gets a font, shows, and the game's name goes
    local p1 = plate(function() return "Fonts/ARIALN.TTF", 14, "OUTLINE" end)
    local ok1, shown1 = pcall(NH.show, p1.UnitFrame, "target", { health = true, percent = true })
    out[#out + 1] = "realfont=" .. tostring(ok1) .. "," .. tostring(shown1) .. "," .. tostring(p1.UnitFrame.name.alpha)
    -- 2: flags "" (none) are text too
    local p2 = plate(function() return "Fonts/ARIALN.TTF", 14, "" end)
    out[#out + 1] = "noflags=" .. tostring(NH.show(p2.UnitFrame, "target", { health = true, percent = true }))
    -- 3: the name's font cannot be read: the game's standard font; and with no standard font at all the game's name stays
    local p3 = plate(function() return nil end)
    out[#out + 1] = "unreadable=" .. tostring(NH.show(p3.UnitFrame, "target", { health = true, percent = true }))
    STANDARD_TEXT_FONT = nil
    local p4 = plate(function() return nil end)
    out[#out + 1] = "nofont=" .. tostring(NH.show(p4.UnitFrame, "target", { health = true, percent = true })) .. "," .. tostring(p4.UnitFrame.name.alpha)
    STANDARD_TEXT_FONT = "Fonts/FRIZQT__.TTF"
    -- 4: UnitHealthPercent raises: nothing escapes, ours is not shown, the game's name is untouched
    pctRaises = true
    local p5 = plate(function() return "Fonts/ARIALN.TTF", 14, "OUTLINE" end)
    local ok5, shown5 = pcall(NH.show, p5.UnitFrame, "target", { health = true, percent = true })
    out[#out + 1] = "raises=" .. tostring(ok5) .. "," .. tostring(shown5) .. "," .. tostring(p5.UnitFrame.name.alpha)
    pctRaises = false
    -- 5: one plate failing does not stop the others
    local calls = 0
    N.style = function(pl) calls = calls + 1; if calls == 1 then error("boom") end end
    C_NamePlate = { GetNamePlates = function() return { {}, {}, {} } end }
    N.applyAll()
    N.style = saved[11]
    out[#out + 1] = "applyall=" .. calls
    -- 6: the health event hands a secret unit: no error, and the value still updates
    local p6 = plate(function() return "Fonts/ARIALN.TTF", 14, "OUTLINE" end)
    NH.show(p6.UnitFrame, "target", { health = true, percent = true })
    local n = #created
    local sb, ev
    for i = n, 1, -1 do local f = created[i]; if f.kind == "StatusBar" and not sb then sb = f end; if f.scripts.OnEvent and not ev then ev = f end end
    pctNow = PCT2
    local ok6 = pcall(ev.scripts.OnEvent, ev, "UNIT_HEALTH", "secret-unit")   -- a secret string: type() says "string"
    out[#out + 1] = "secretunit=" .. tostring(ok6) .. "," .. tostring(sb.value == PCT2)
    -- 7: the value lands only after the event: the next frame picks it up. 8: no event at all: a fight re-reads it, peace does not.
    -- 9: the unit is gone (nil): the last value stays and ours is not let go
    local late, missed, gone = { secret = true }, { secret = true }, nil
    local lock = InCombatLockdown
    InCombatLockdown = function() return false end
    pctNow = late; NH.tick(0.01)
    out[#out + 1] = "nextframe=" .. tostring(sb.value == late)
    pctNow = missed; NH.tick(0.3); local peace = sb.value == late
    InCombatLockdown = function() return true end
    NH.tick(0.3)
    out[#out + 1] = "reread=" .. tostring(peace) .. "," .. tostring(sb.value == missed)
    pctNow = gone; NH.tick(0.3)
    out[#out + 1] = "gone=" .. tostring(sb.value == missed) .. "," .. tostring(p6.UnitFrame.name.alpha)
    InCombatLockdown = lock
    UbermocForeverDB, CreateFrame, issecretvalue, UnitName, UnitHealthPercent, CurveConstants, UnitReaction, UnitCanAttack,
        C_NamePlate, STANDARD_TEXT_FONT = table.unpack(saved, 1, 10)
    return table.concat(out, "|")
end""")()
assert str(r) == "realfont=true,true,0|noflags=true|unreadable=true|nofont=false,nil|raises=true,false,nil|applyall=3|secretunit=true,true|nextframe=true|reread=true,true|gone=true,0", r
src = open(ADDON + "/Nameplates.lua", encoding="utf-8").read()
assert 'RegisterEvent("NAME_PLATE_UNIT_REMOVED")' in src, "Nameplates.lua must register NAME_PLATE_UNIT_REMOVED, its handler is dead without it"
print("NameHealth (review fixes): the font flags are text, an unreadable font falls back, a raising UnitHealthPercent is contained, "
      "one failing plate does not stop the rest, a secret unit in a health event is not compared, REMOVED is registered: OK")

# Fading page: elements the gamepad layout hides for good are not listed
r = L("""function()
    local UF = UbermocForever
    local P = UF.FadePage
    P.build(UIParent, UIParent)
    local function count() local n = 0; for _, row in ipairs(P.navRows()) do n = n + 1 end; return n end
    UF.Fade.forced.bar2 = nil
    P.refresh()
    local before = count()
    -- the lines used least are under More
    local more
    for _, row in ipairs(P.navRows()) do if row[1].spec and row[1].spec.label == "More" then more = row[1] end end
    more:Click(); local open = count(); more:Click()
    assert(open >= before + 4 and count() == before, "More: " .. before .. " " .. open .. " " .. count())
    UF.Fade.forced.bar2 = function() return true end
    P.refresh()
    local after = count()
    UF.Fade.forced.bar2 = nil
    return before .. "," .. after
end""")()
b, a = str(r).split(",")
assert int(a) <= int(b), r
print("Fading page: hidden-for-good elements not listed: OK")

# Gamepad layout: a bind to another layer's action button (Ctrl + left stick click on a button of bar 2) gets a slot with its icon
r = L("""function()
    local B = UbermocForever.GamepadBar
    local binds = { ["CTRL-PADLSTICK"] = "MULTIACTIONBAR1BUTTON11", ["SHIFT-PADLSTICK"] = "MULTIACTIONBAR1BUTTON9", PADRSTICK = "MULTIACTIONBAR4BUTTON1" }
    local function act(k) return binds[k] or "" end
    local function icon(c) return 99 end
    local out = {}
    for _, e in ipairs(B.extras(3, act, nil, icon)) do out[#out + 1] = e.pad .. "=" .. tostring(e.icon) end
    out[#out + 1] = "|"
    for _, e in ipairs(B.extras(2, act, nil, icon)) do out[#out + 1] = e.pad end
    out[#out + 1] = "|"
    for _, e in ipairs(B.extras(1, act, nil, icon)) do out[#out + 1] = e.pad end
    return table.concat(out, ",")
end""")()
assert str(r) == "PADLSTICK=99,|,|", r
print("Gamepad layout: binds to another layer's button get an icon slot, own and bar 5 to 8 buttons do not: OK")

# A brand-new saved-variables table starts with the author's settings; one that already has settings is left alone
r = L("""function()
    local UF = UbermocForever
    local saved = UbermocForeverDB
    UbermocForeverDB = nil
    local d = UF.DB()
    local a = tostring(d.gbar.on) .. tostring(d.gbar.size) .. tostring(d.fade.xpall.hide) .. tostring(d.menuSide)
    UbermocForeverDB = { menuSide = "right" }
    local e = UF.DB()
    local b = tostring(e.gbar) .. tostring(e.fade) .. tostring(e.menuSide)
    UbermocForeverDB = saved
    return a .. "|" .. b
end""")()
assert str(r) == "true40nilleft|nilnilright", r
print("Fresh install: the author's settings are the defaults, existing settings untouched: OK")

# The line under the distance wraps (claim C166) and is put away when there is nothing to say
r = L("""function()
    local Q = UbermocForever.QuestArrow
    local out = {}
    local f = Q.frame()
    out[#out + 1] = "wrap " .. tostring(rawget(f.note, "__wrap"))            -- the line wraps so a long objective fits
    Q.setNote(f, "Take the zeppelin to Menethil Harbor and speak with the harbourmaster about the wreck")
    out[#out + 1] = "shown " .. tostring(f.note:IsShown()) .. " " .. f.note:GetText()
    Q.setNote(f, "")                                                         -- nothing to say: the line is put away
    out[#out + 1] = "shown " .. tostring(f.note:IsShown())
    return table.concat(out, "|")
end""")()
assert str(r) == "wrap true|shown true Take the zeppelin to Menethil Harbor and speak with the harbourmaster about the wreck|shown false", r
print("Quest arrow line: it wraps and is put away when empty: OK")
# The reused buffers of GameNav (openMenus, the window list): each call clears its buffer at entry, so a window or menu
# that closed between two calls is gone. The result must be read at once, as every caller does.
# FAKE(C5): the stub window answers `GetName` with a plain string; FAKE(C6): the stub frame answers `IsShown` with a plain
# bool, as the game does. Both are read at once, which is the contract the reused buffer relies on.
r = L("""function()
    local G = UbermocForever.GameNav
    local open = true
    local w = { GetName = function() return "UBFTestWin" end, IsShown = function() return open end }
    local savedU = UISpecialFrames
    UISpecialFrames = { "UBFTestWin" }
    _G.UBFTestWin = w
    local function has(t) for _, x in ipairs(t) do if x == w then return "in" end end return "out" end
    local first = G.windows()
    local a = has(first)
    open = false
    local b = has(G.windows())
    -- the same for the menus: one open, then closed
    local menuOpen = true
    local d = { GetName = function() return "DropDownList1" end, IsShown = function() return menuOpen end }
    _G.DropDownList1 = d
    local c = #G.openMenus()
    menuOpen = false
    local e = #G.openMenus()
    _G.DropDownList1 = nil
    _G.UBFTestWin = nil
    UISpecialFrames = savedU
    return a .. "," .. b .. "," .. c .. "," .. e
end""")()
assert str(r) == "in,out,1,0", r
print("GameNav buffers: a window or menu that closed between two calls is not left in the reused buffer: OK")

# F.target takes the mouse-over answer as a boolean or as a function; the function is now given the key, so the fading
# tick can pass its own check without building a closure per key. Booleans must still work.
r = L("""function()
    local F = UbermocForever.Fade
    UbermocForeverDB.fade = nil; UbermocForeverDB.fadeMouse = nil
    F.set("minimap", "idle", 0.2); F.setMouse(0.8)
    local idle = { combat = false, flight = false, idle = true }
    local out = {}
    out[#out + 1] = string.format("%.1f", F.target("minimap", idle, function(k) return k == "minimap" end))    -- asked with the key: lifts
    out[#out + 1] = string.format("%.1f", F.target("minimap", idle, function(k) return k == "other" end))      -- not over it: its own value
    out[#out + 1] = string.format("%.1f", F.target("minimap", idle, true))                                     -- a plain boolean still works
    F.resetAll(); UbermocForeverDB.fadeMouse = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "0.8,0.2,0.8", r
print("Fading: the mouse-over answer is asked with the key, plain booleans still work: OK")
# X's secure right-click button: every attribute is written in both spellings, so nothing in the code depends on the
# order the game tries them in (C151 builds the name from prefix, name and suffix; that order is not in Blizzard's Lua).
# FAKE(C151): the fake restricted handle records what SetAttribute was given - SecureTemplates.lua:119-126.
r = L("""function()
    local G = UbermocForever.GameNav
    local got = {}
    local handle = { SetAttribute = function(self, name, value) got[name] = value end }
    G.setAttrBoth(handle, "type", "macro")
    G.setAttrBoth(handle, "macrotext", "/use 0 5")
    local keys = {}
    for k, v in pairs(got) do keys[#keys + 1] = k .. "=" .. tostring(v) end
    table.sort(keys)
    return table.concat(keys, ",")
end""")()
assert str(r) == "macrotext2=/use 0 5,macrotext=/use 0 5,type2=macro,type=macro", r
print("GameNav: X writes both spellings of each attribute, so the action does not depend on the lookup order:", r)
# /ubf x: the report prints the state X is in and what X resolves to, so the missing legend can be read in the game.
# The same gate the legend uses: place mode, a popup, an open menu. FAKE(C146): the stub stands for
# C_Container.GetContainerItemInfo returning the ContainerItemInfo table with its itemID (ContainerDocumentation.lua
# 192-206, 766-782); FAKE(C143): the item stands for a poison, consumable subclass Other = 8 (ItemConstantsDocumentation.lua:307-315).
r = L("""function()
    local G = UbermocForever.GameNav
    C_Item = { GetItemInfoInstant = function(id) return id, "n", "l", "", 1, 0, 8 end,
               GetItemSpell = function(id) return "Use: it", 173555 end }
    C_Container = { GetContainerItemInfo = function(bag, slot)
        if bag == 0 and slot == 9 then return { itemID = 3775, hyperlink = "|cff|Hitem|h[x]|h|r", stackCount = 1 } end
        return nil
    end }
    local btn = CreateFrame("Button", "FakeXSlot", UIParent)
    btn.GetBagID = function() return 0 end
    btn.GetID = function() return 9 end
    local out = {}
    local function say(m) out[#out + 1] = m end
    G.xReport(btn, say)
    local open = table.concat(out, " | ")
    out = {}
    _G.DropDownList1 = { GetName = function() return "DropDownList1" end, IsShown = function() return true end }
    G.xReport(btn, say)
    local gated = table.concat(out, " | ")
    _G.DropDownList1 = nil
    return open .. ";;" .. gated
end""")()
assert "X on this node: macro /use 0 9" in r and "X sees bag 0 slot 9: /use 0 9" in r, r
assert "menu open yes" in r.split(";;")[1] and "X on this node: nothing" in r.split(";;")[1], r
print("GameNav /ubf x, nothing open:", r.split(";;")[0])
print("GameNav /ubf x, a menu open (this is why the legend has no X):", r.split(";;")[1])
r = L("""function()
    local f = CreateFrame("Frame", "StrictSelfProbe", UIParent)
    local colon = pcall(function() return f:GetName() end)
    local dot = pcall(function() return f.GetName() end)       -- the game raises here; the stub has to as well
    local dotSet = pcall(function() return f.SetAlpha(0.5) end)
    return tostring(colon) .. "," .. tostring(dot) .. "," .. tostring(dotSet)
end""")()
assert str(r) == "true,false,false", r
print("Stub frames are strict: a method called without its frame (dot for colon) raises, like the game: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local ok1 = UF.try("probe", function() error("boom") end)
    local ok2, v = UF.try("fine", function(a) return a * 2 end, 21)
    local f = UF.failures()
    return tostring(ok1) .. "," .. tostring(ok2) .. "," .. tostring(v) .. "," .. tostring(f.probe and f.probe.n) .. "," .. tostring(f.fine)
end""")()
assert str(r) == "false,true,42,1,nil", r
print("UF.try keeps the error of a failing call for /ubf errors and passes a good call through: OK")
r = L("""function()
    local UF = _G.UbermocForever
    UF.DB().loadLog = nil
    local handlers = {}
    for _, f in ipairs(__frames) do
        local e = rawget(f, "__events")
        local sc = rawget(f, "__scripts")
        if e and e.PLAYER_ENTERING_WORLD and sc and sc.OnEvent then handlers[#handlers + 1] = { f, sc.OnEvent } end
    end
    -- the world is entered by a /reload, then by a zone change (only the first is a load)
    for _, h in ipairs(handlers) do pcall(h[2], h[1], "PLAYER_ENTERING_WORLD", false, true) end
    for _, h in ipairs(handlers) do pcall(h[2], h[1], "PLAYER_ENTERING_WORLD", false, false) end
    for _, t in ipairs(__calls.timers) do pcall(t) end     -- the 10 s timer among the others
    local log = UF.DB().loadLog
    return (log and #log or 0) .. "," .. (log and log[1].kind or "-")
end""")()
assert str(r) == "1,reload", r
print("Load record: a /reload is noted in the saved settings, a zone change is not: OK")

# QuestArrow (QuestArrow.lua): the place and the size.
# FAKE(C31): the cursor position is two numbers, as claim C31 states, divided by the scale as claim C32 states.
# FAKE(C42): the atlas record answers width and height, as claim C42 states.
r = L("""function()
    local Q = UbermocForever.QuestArrow
    local saved = { GetCursorPosition, UbermocForever.DB().qarrow }
    local out = {}
    -- the size is a width in pixels, one step per press (claim C36)
    local sizes = {}
    for i = 1, 4 do
        sizes[#sizes + 1] = Q.sizeName() .. " " .. tostring(Q.sizePx())
        Q.nextSize(1)
    end
    out[#out + 1] = table.concat(sizes, ", ")

    -- the place is saved for this character as a fraction of the screen (claims C31, C32, C33, C35)
    GetCursorPosition = function() return 125, 120 end   -- FAKE(C31): with the test rect 100,100,50,20 and scale 1
    local fx, fy = Q.moveFromCursor()
    out[#out + 1] = string.format("cursor %.2f %.2f", fx, fy)
    out[#out + 1] = string.format("point %.2f %.2f", Q.pointFor(fx, fy))   -- the place put back on the screen is where the cursor was: 10 above the centre
    -- a drag with the games handler names (claims C22, C37): held, then the place is kept
    local f = Q.frame()
    f.__scripts.OnDragStart(f)
    out[#out + 1] = "moving " .. tostring(f.moving)
    GetCursorPosition = function() return 110, 110 end   -- FAKE(C31): moved
    f.__scripts.OnDragStop(f)
    out[#out + 1] = "after " .. tostring(f.moving)
    local p = Q.place()
    out[#out + 1] = string.format("saved %.2f %.2f for %s", p.fx, p.fy, tostring(UnitGUID("player")))

    GetCursorPosition, UbermocForeverDB.qarrow = saved[1], saved[2]
    return table.concat(out, " | ")
end""")()
# 56 px is the size a fresh install starts at (claim C159)
assert str(r) == ("56 px 56, 64 px 64, 72 px 72, 80 px 80 | cursor 0.50 1.00 | point 0.00 10.00 | "
                  "moving true | after nil | saved 0.20 0.50 for Player-1-ABC"), r
print("Quest arrow: the size and the saved place: OK")

# QuestArrow (QuestArrow.lua): the distance line, as the game writes it (claims C39, C40, C41).
r = L("""function()
    local Q = UbermocForever.QuestArrow
    local f = Q.frame()
    local out = {}
    local yards = 416.293166
    Q.showDistance(f, yards, true)
    out[#out + 1] = tostring(f.text:GetText())          -- approximate across maps (claim C41)
    Q.showDistance(f, yards, false)
    out[#out + 1] = tostring(f.text:GetText())
    Q.showDistance(f, nil, false)
    out[#out + 1] = tostring(f.text:GetText())          -- nothing to write (claim C40)
    return table.concat(out, " | ")
end""")()
assert str(r) == "~416 yd | 416 yd | ", r
print("Quest arrow: the distance line: OK")
print("distance:", r)
# GameNav (GameNav.lua): the bar legend under a window shows the Y row only while the highlighted button is an item
# in the bag (claim R9). FAKE(C11): the stub stands for C_Container.GetContainerItemInfo (claim C11).
r = L("""function()
    local G = UbermocForever.GameNav
    local Nav = UbermocForever.Nav
    local savedC, savedTime = C_Container, GetTime
    for i = #Nav._stack, 1, -1 do Nav.Pop(Nav._stack[i]) end   -- clean the stack left by earlier cases
    local slot = { ["0 5"] = { itemID = 501, hyperlink = "|cff|Hitem|h[x]|h|r", stackCount = 1 } }
    C_Container = { GetContainerItemInfo = function(bag, which) return slot[bag .. " " .. which] end }
    local function node(name, kind)
        return { GetName = function() return name end, IsShown = function() return true end,
                 IsVisible = function() return true end, IsMouseEnabled = function() return true end,
                 IsForbidden = function() return false end,
                 IsObjectType = function(_, k) return k == kind end,
                 GetCenter = function() return 125, 110 end, GetWidth = function() return 40 end,
                 GetHeight = function() return 20 end, GetEffectiveScale = function() return 1 end }
    end
    local button = node("UBFTestBagButton", "Button")
    button.GetBagID = function() return 0 end; button.GetID = function() return 5 end
    local w = node("UBFTestWin", "Frame"); w.GetWidth = function() return 300 end
    w.GetHeight = function() return 200 end; w.GetChildren = function() return { button } end
    local savedWins, savedAccept, savedStart = G.windows, G.dialogAccept, G.dialogStart
    G.windows = function() return { w } end       -- only this window is open (plain tables, no stub proxies)
    G.dialogAccept, G.dialogStart = function() return nil end, function() return nil end
    -- earlier cases left state in the module: clear it so this case sees only the test window
    for _, k in ipairs({"direct", "restore", "menuFrom", "menuWait", "scrolled", "stickScrolled", "placing",
                        "lastFocus", "lastRect", "lastShown", "barSig", "settle", "userMoved"}) do G[k] = nil end
    G.known = {}
    local db = UbermocForever.DB(); db.gameNav = true    -- the game's own bars: GameNav answers the highlight
    G.update()                                    -- window found, GameNav engages, the bar is built
    local engaged = tostring(G.active())
    G.testFocus(button); G.settle, G.userMoved = nil, true
    GetTime = function() return 5 end             -- past the legend's re-read throttle
    G.update()
    local with = tostring(G.legendTexts().PAD4) .. "/" .. tostring(G.barLegend.texts.PAD4) .. "/" .. tostring(G.barLegend.items[4]:IsShown())
    slot["0 5"] = nil                             -- the same button, the slot is empty now
    GetTime = function() return 10 end
    G.update()
    local without = tostring(G.legendTexts().PAD4) .. "/" .. tostring(G.barLegend.texts.PAD4) .. "/" .. tostring(G.barLegend.items[4]:IsShown())
    G.windows = savedWins
    G.dialogAccept, G.dialogStart = savedAccept, savedStart
    GetTime = savedTime
    return engaged .. "|" .. with .. "|" .. without
end""")()
assert str(r) == "true|Options/Options/true|nil/nil/false", r
print("bar legend: the Y row shows for a bag item and goes when the slot is empty: OK")

# GameNav: a question of the game (this item binds when you equip it) gives the highlight back to the bag item the Y menu was opened on
r = L("""function()
    local UF = UbermocForever
    local G, M, Nav = UF.GameNav, UF.ItemMenu, UF.Nav
    local saved = { G.windows, G.dialogAccept, G.dialogStart, GetTime, UbermocForeverItemMenu, M.from, C_Container }
    for i = #Nav._stack, 1, -1 do Nav.Pop(Nav._stack[i]) end
    G.update()
    local t = 100
    GetTime = function() return t end
    C_Container = nil
    local unpack = table.unpack or unpack
    local function node(name, kind, x, y, w, h, kids)
        local f = { on = true }
        f.GetName = function() return name end
        f.IsShown = function() return f.on end
        f.IsVisible = function() local p = f; while p do if not p.on then return false end; p = p.up end; return true end
        f.IsMouseEnabled = function() return true end
        f.IsForbidden = function() return false end
        f.IsObjectType = function(_, k) return k == kind end
        f.GetCenter = function() return x, y end
        f.GetWidth = function() return w end
        f.GetHeight = function() return h end
        f.GetEffectiveScale = function() return 1 end
        f.GetParent = function() return f.up end
        f.GetChildren = function() return unpack(kids or {}) end
        for _, k in ipairs(kids or {}) do k.up = f end
        return f
    end
    local item, other, key = node("T_Item", "Button", 900, 200, 30, 30), node("T_Other", "Button", 860, 200, 30, 30), node("T_Key", "Button", 700, 400, 30, 30)
    local bagW, ring = node("T_Bag", "Frame", 880, 200, 200, 200, { other, item }), node("T_Ring", "Frame", 700, 400, 100, 60, { key })
    local entryB = node("T_Entry", "Button", 1000, 200, 100, 20)
    local menu = node("T_Menu", "Frame", 1000, 200, 120, 60, { entryB })
    local yes = node("T_Yes", "Button", 640, 500, 80, 20)
    local ask = node("T_Ask", "Frame", 640, 500, 300, 100, { yes })
    local letterB = node("T_LetterB", "Button", 200, 300, 40, 20)
    local letter = node("T_Letter", "Frame", 200, 300, 200, 200, { letterB })
    menu.on, ask.on, letter.on = false, false, false
    local entry1, quest, gossip = UbermocForeverItemMenuEntry1, rawget(_G, "QuestFrame"), rawget(_G, "GossipFrame")
    local closed = { IsShown = function() return false end }
    QuestFrame, GossipFrame = closed, closed
    UbermocForeverItemMenu, UbermocForeverItemMenuEntry1 = menu, entryB
    G.windows = function()
        if ask.on then return { ask }, ask end
        if menu.on then return { menu } end
        local l = { bagW, ring }; if letter.on then l[3] = letter end
        return l
    end
    G.dialogAccept, G.dialogStart = function() end, function() end
    for _, k in ipairs({"direct", "restore", "menuFrom", "menuWait", "scrolled", "stickScrolled", "placing", "lastRect", "settle", "userMoved", "retry", "popupFrom", "under"}) do G[k] = nil end
    local out = {}
    local function tick() t = t + 5; G.update(); local f = G.focusFrame(); out[#out + 1] = f and f:GetName():sub(3) or "none" end
    local function openMenu() menu.on, M.from = true, item; tick() end
    local function closeMenu() menu.on, M.from, G.restore = false, nil, item end
    tick(); G.testFocus(item); tick()
    -- the question comes while the menu is still up; then the menu goes; then the answer
    openMenu(); ask.on = true; tick(); closeMenu(); tick(); ask.on = false; tick(); tick()
    -- both within one look; and no question at all
    openMenu(); ask.on = true; closeMenu(); tick(); ask.on = false; tick()
    openMenu(); closeMenu(); tick()
    -- a question without the menu; one whose answer opens a window; and one after which the item's button is gone
    ask.on = true; tick(); ask.on = false; tick()
    ask.on = true; tick(); ask.on, letter.on = false, true; tick(); letter.on = false; tick(); G.testFocus(item)
    ask.on = true; tick(); ask.on, item.on = false, false; tick()
    G.windows = function() return {} end; G.update()
    out[#out + 1] = tostring(G.popupFrom) .. tostring(G.under)
    G.windows, G.dialogAccept, G.dialogStart, GetTime, UbermocForeverItemMenu, M.from, C_Container = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7]
    G.restore, G.lastRect, UbermocForeverItemMenuEntry1, QuestFrame, GossipFrame = nil, nil, entry1, quest, gossip
    return table.concat(out, " ")
end""")()
assert str(r) == "Key Item Entry Yes Yes Item Item Entry Yes Item Entry Item Yes Item Yes LetterB Key Yes Key nilnil", r
r2 = L("""function()
    local UF = UbermocForever
    local G, out = UF.GameNav, {}
    local names = { "ContainerFrameCombinedBags", "GameTooltip", "GetTime" }
    local saved = {}
    for _, n in ipairs(names) do saved[n] = rawget(_G, n) end
    for i = 1, 13 do saved["ContainerFrame" .. i] = rawget(_G, "ContainerFrame" .. i); _G["ContainerFrame" .. i] = false end
    local db = UF.DB().navPointer
    local function win(l, b, w, h)
        return { on = true, IsShown = function(s) return s.on end, IsVisible = function(s) return s.on end, GetCenter = function() return l + w / 2, b + h / 2 end, GetWidth = function() return w end,
            GetHeight = function() return h end, GetEffectiveScale = function() return 1 end, GetParent = function() end, GetName = function() end }
    end
    -- the shape: an item, a line of a list, a big square panel
    out[#out + 1] = tostring(G.isSquare(37, 37)) .. tostring(G.isSquare(300, 24)) .. tostring(G.isSquare(400, 400))
    rawset(UIParent, "GetWidth", function() return 1600 end); rawset(UIParent, "GetEffectiveScale", function() return 1 end)
    local at, tip, kind, owner, to = nil, nil, nil, nil, nil
    tip = { SetAnchorType = function(_, k) kind = k end, GetOwner = function() return owner end, GetPoint = function() return "X", to end, IsShown = function() return true end, Hide = function() end, ClearAllPoints = function() at = nil end, SetClampedToScreen = function() end,
        SetPoint = function(_, p, rel, rp, x, y) to = rel; at = p .. ":" .. (rel == UIParent and "screen" or "item") .. ":" .. math.floor(x) .. ":" .. math.floor(y) end,
        GetEffectiveScale = function() return 0.5 end, GetWidth = function() return 200 end }
    GameTooltip = tip
    local bag = win(1200, 100, 300, 400)
    ContainerFrameCombinedBags = bag
    local enters, item = 0, win(1400, 200, 37, 37)
    item.GetParent = function() return bag end
    local function game(f)      -- the game places it, then our hook; then its content is set, and one still tied to its owner goes back there
        owner = f; tip:SetAnchorType("ANCHOR_LEFT"); tip:ClearAllPoints(); at, to = "at the item", f
        G.bagTooltip(f, tip)
        if kind ~= "ANCHOR_NONE" then at, to = "at the item", f end
    end
    item.GetScript = function(_, s) if s == "OnEnter" then return function() enters = enters + 1; game(item) end end end
    local wins, retry = G.windows, G.retry
    G.windows = function() return { bag } end; G.update()
    G.testFocus(item); out[#out + 1] = at
    game(item); out[#out + 1] = at                                       -- the bag's own refresh: it stays beside the bags
    at, to = "moved", item; G.keepBagTooltip(tip); out[#out + 1] = at    -- moved by anything else: back again
    game(win(1300, 200, 37, 37)); G.keepBagTooltip(tip); out[#out + 1] = at                     -- the mouse on another item: left to the game
    bag.GetCenter = function() return 200, 300 end; game(item); out[#out + 1] = at      -- bags at the left: to their right
    local c = UbermocForeverGameCursor
    out[#out + 1] = tostring(c.ring:IsShown()) .. tostring(c.pointer:IsShown())
    G.togglePointer(); out[#out + 1] = tostring(c.pointer:IsShown()) .. tostring(G.pointerOn()); G.togglePointer(); out[#out + 1] = tostring(c.pointer:IsShown())
    local line = win(500, 500, 300, 24); line.GetScript = function() end
    G.testFocus(line); out[#out + 1] = tostring(c.ring:IsShown()) .. tostring(c.pointer:IsShown())
    G.windows = function() return {} end; G.update(); G.windows, G.retry, G.lastRect = wins, retry, nil
    for _, n in ipairs(names) do _G[n] = saved[n] end
    for i = 1, 13 do _G["ContainerFrame" .. i] = saved["ContainerFrame" .. i] end
    UF.DB().navPointer = db
    rawset(UIParent, "GetWidth", nil); rawset(UIParent, "GetEffectiveScale", nil)
    return table.concat(out, " | ")
end""")()
assert str(r2) == ("truefalsefalse | TOPRIGHT:screen:2392:1000 | TOPRIGHT:screen:2392:1000 | TOPRIGHT:screen:2392:1000 | at the item | TOPLEFT:screen:708:1000 | truetrue | falsefalse | true | falsetrue"), r2
print("Highlight: the pointer beside it, a ring round an item, and a bag item's tooltip beside the bags: OK")
r2 = L("""function()
    local UF = UbermocForever
    local G, out = UF.GameNav, {}
    local wins, frame, db = G.windows, rawget(_G, "PlayerSpellsFrame"), UF.DB().navApply
    local function box(parent, w, h)
        return { IsShown = function() return true end, IsVisible = function() return true end, GetCenter = function() return 100, 100 end, GetWidth = function() return w end, GetHeight = function() return h end,
            GetEffectiveScale = function() return 1 end, GetParent = function() return parent end, GetName = function() end, GetScript = function() end }
    end
    local w = box(nil, 800, 600)
    w.TalentsFrame = box(w, 800, 600)
    local apply, on = box(w.TalentsFrame, 164, 22), false
    apply.IsEnabled = function() return on end
    w.TalentsFrame.ApplyButton = apply
    local talent, elsewhere = box(w.TalentsFrame, 40, 40), box(nil, 40, 40)
    PlayerSpellsFrame = w
    G.windows = function() return { w } end; G.update()
    G.testFocus(talent)
    local x, a = UbermocForeverGameRClick, UbermocForeverGameClick
    local function after(b) for _, h in ipairs(rawget(b, "__hooks").PostClick) do h(b, "LeftButton") end end
    local function now()
        local c = x:GetAttribute("clickbutton")
        return (c == apply and "apply" or c == talent and "talent" or tostring(c)) .. ":" .. tostring(G.xLabel(talent))
    end
    out[#out + 1] = now()                                                          -- nothing to apply: the right click
    on = true; G.syncApply(); out[#out + 1] = now()                                -- a point was put in, the highlight did not move
    out[#out + 1] = tostring(G.xLabel(elsewhere))                                  -- another window's button: not from there
    G.toggleShortcuts(); out[#out + 1] = now(); G.toggleShortcuts(); out[#out + 1] = now()
    on = false; after(x); out[#out + 1] = now()          -- applied: the right click again
    on = true; after(a); out[#out + 1] = now()           -- A alone brings it back
    -- Y: a point goes out, also while X applies; nothing on a talent with none, and nothing when switched off
    local points, how = 1, nil
    talent.CanRefundRank = function() return points > 0 end
    talent.Click = function(_, b) how = b; points = points - 1; on = points > 0 end
    local y = (G.entryMaps()).PAD4
    G.toggleShortcuts(); y(); out[#out + 1] = points .. tostring(G.legendTexts().PAD4); G.toggleShortcuts()
    out[#out + 1] = tostring(G.legendTexts().PAD4) .. "/" .. tostring(G.legendTexts().PAD3)
    y(); out[#out + 1] = points .. how .. tostring(G.legendTexts().PAD4) .. ":" .. now()
    y(); out[#out + 1] = points
    -- Y held: the window's Undo; let go in time, or with nothing to undo, it is not pressed
    local undone, later, timer, staged = 0, {}, C_Timer, true
    C_Timer = { After = function(s, f) later[#later + 1] = f end }
    local undo = box(w.TalentsFrame, 20, 20)
    undo.IsVisible = function() return staged end
    undo.Click = function() undone = undone + 1; staged, on, points = false, false, 0 end
    w.TalentsFrame.UndoButton = undo
    local key = rawget(UbermocForeverNav_PAD4, "__scripts").OnClick
    local function wait() local l = later; later = {}; for _, f in ipairs(l) do f() end end
    points = 3; key(nil, nil, true); out[#out + 1] = tostring(G.legendTexts().PAD4); key(nil, nil, false); wait(); out[#out + 1] = points .. "/" .. undone
    key(nil, nil, true); key(nil, nil, false); key(nil, nil, true); local l = later; later = { l[1] }; wait(); out[#out + 1] = undone; key(nil, nil, false)
    points = 0; out[#out + 1] = tostring(G.legendTexts().PAD4); key(nil, nil, true); wait(); out[#out + 1] = undone .. tostring(G.legendTexts().PAD4); key(nil, nil, false)
    key(nil, nil, true); out[#out + 1] = #later; key(nil, nil, false)
    C_Timer = timer
    G.windows = function() return {} end; G.update(); G.windows, G.lastRect, G.applyAt = wins, nil, nil
    PlayerSpellsFrame, UF.DB().navApply = frame, db
    return table.concat(out, " ")
end""")()
assert str(r2) == "talent:Right-click apply:Apply Right-click talent:Right-click apply:Apply talent:Right-click apply:Apply 1nil Remove/Apply 0RightButtonnil:talent:Right-click 0 Remove (hold: undo all) 2/0 0 Hold: undo all 1nil 0", r2
r3 = L("""function()
    local UF = UbermocForever
    local G, out = UF.GameNav, {}
    local names = { "QuestFrame", "QuestFrameGreetingPanel", "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel", "QuestInfoFrame",
        "QuestFrameAcceptButton", "QuestFrameCompleteQuestButton", "QuestFrameCompleteButton" }
    local saved, wins = {}, G.windows
    for _, n in ipairs(names) do saved[n] = rawget(_G, n); rawset(_G, n, nil) end
    local function box(name, parent, y)
        local b = { on = true, able = true, GetCenter = function() return 100, y or 100 end, GetWidth = function() return 100 end, GetHeight = function() return 20 end,
            GetEffectiveScale = function() return 1 end, GetParent = function() return parent end, GetName = function() return name end, GetScript = function() end }
        b.IsShown = function() return b.on end; b.IsVisible = b.IsShown; b.IsEnabled = function() return b.able end
        return b
    end
    local q = box("QuestFrame"); QuestFrame = q
    QuestFrameGreetingPanel, QuestFrameProgressPanel, QuestFrameRewardPanel = box("a", q), box("b", q), box("c", q)
    QuestFrameProgressPanel.on, QuestFrameRewardPanel.on = false, false
    local go, done = box("QuestFrameCompleteButton", q), box("QuestFrameCompleteQuestButton", q)
    go.on, done.on = false, false
    QuestFrameCompleteButton, QuestFrameCompleteQuestButton = go, done
    local title, item, choice = box("QuestTitleButton1", q), box("QuestProgressItem1", q), box("QuestInfoRewardsFrameQuestInfoItem1", q)
    local a = UbermocForeverGameClick
    local function target() local c = a:GetAttribute("clickbutton"); return c == go and "Continue" or c == done and "Complete" or type(c) == "table" and c.GetName and c:GetName() or tostring(c) end
    G.windows = function() return { q } end; G.update()
    G.testFocus(title); G.settle = 0; G.update(); out[#out + 1] = target()
    -- the quest picked from the list: the same window, its next page
    QuestFrameGreetingPanel.on, title.on, QuestFrameProgressPanel.on, go.on = false, false, true, true
    G.update(); out[#out + 1] = target() .. tostring(G.direct == go)
    -- the highlight brought to the item: A still continues, and follows the button
    G.direct = nil; G.testFocus(item); out[#out + 1] = target()
    go.able = false; G.update(); out[#out + 1] = target(); go.able = true; G.update(); out[#out + 1] = target()
    -- a reward to choose is chosen, one to look at is not
    go.on, done.on, QuestFrameProgressPanel.on, QuestFrameRewardPanel.on = false, true, false, true
    QuestInfoFrame = { chooseItems = true }; G.update(); G.direct = nil; G.testFocus(choice); out[#out + 1] = target()
    QuestInfoFrame = {}; G.testFocus(choice); out[#out + 1] = target()
    -- several to choose from: Complete is not offered before one is picked; A picks, and on the picked one A completes; another one is picked first
    local choices, other = GetNumQuestChoices, box("QuestInfoRewardsFrameQuestInfoItem2", q)
    GetNumQuestChoices = function() return 4 end
    choice.type, other.type = "choice", "choice"
    choice.GetID = function() return 1 end; other.GetID = function() return 2 end
    QuestInfoFrame = { chooseItems = true, itemChoice = 0 }
    out[#out + 1] = tostring((G.dialogAccept())); G.testFocus(choice); out[#out + 1] = target()
    QuestInfoFrame.itemChoice = 1; for _, h in ipairs(rawget(a, "__hooks").PostClick) do h(a, "LeftButton") end
    out[#out + 1] = target(); G.testFocus(other); out[#out + 1] = target()
    GetNumQuestChoices = choices
    G.windows = function() return {} end; G.update(); G.windows, G.lastRect, G.applyAt, G.pressAt, G.settle = wins, nil, nil, nil, nil
    for _, n in ipairs(names) do rawset(_G, n, saved[n]) end
    return table.concat(out, " ")
end""")()
assert str(r3) == "QuestTitleButton1 Continuetrue Continue QuestProgressItem1 Continue QuestInfoRewardsFrameQuestInfoItem1 Complete nil QuestInfoRewardsFrameQuestInfoItem1 Complete QuestInfoRewardsFrameQuestInfoItem2", r3
print("Quest window: each page starts on its own button, A on an item to look at presses it, and on a picked reward completes the quest: OK")
print("Talents: X applies the changes while there are any, and is the right click the rest of the time; Y takes a point out, held it undoes all: OK")
print("Highlight: back on the bag item after the Y menu and the game's question, a new window still takes it: OK")

# Look (Look.lua): the title plate follows its words, long ones are cut; bars and highlights use the game's art, and plain ones without it
r = L("""function()
    local UF = UbermocForever
    local K = UF.Look
    local make, atlas = CreateFrame, C_Texture.GetAtlasInfo
    local out, templates = {}, {}
    local real = true
    CreateFrame = function(kind, name, parent, template)
        if template and not real and (template:find("^Dialog") or template:find("^Inset")) then error("no template " .. template) end
        local f = make(kind, name, parent, template)
        if template then templates[#templates + 1] = template end
        if template == "DialogHeaderTemplate" then
            local fs = { w = 0 }
            function fs:SetText(t) self.t = t end
            function fs:SetWidth(w) self.w = w end
            function fs:SetWordWrap() end
            function fs:GetStringWidth() return #self.t * 7 end
            rawset(f, "Text", fs)
            rawset(f, "SetWidth", function(_, w) f.wide = w end)
        end
        return f
    end
    local f = make("Frame")
    K.dialog(f)
    local t = K.header(f, 230)
    t:SetText("Linen Cloth"); out[#out + 1] = t.width .. "/" .. t.plate.wide .. "/" .. t.text.w
    t:SetText(("x"):rep(60)); out[#out + 1] = t.width .. "/" .. t.plate.wide .. "/" .. t.text.w
    t:SetText("Bag"); out[#out + 1] = t.width .. "/" .. t.plate.wide .. "/" .. t.text.w       -- short again after a long one
    out[#out + 1] = table.concat(templates, "+")
    local b = make("Button"); out[#out + 1] = tostring(K.bar(b)); b:SetOpen(true); b:SetOpen(false)
    real = false                                                  -- a game without any of it
    C_Texture.GetAtlasInfo = function() return nil end
    local g, colours = make("Frame"), 0
    out[#out + 1] = tostring(K.dialog(g)) .. tostring(K.well(make("Frame")))
    t = K.header(g, 230); t:SetText("Plain"); out[#out + 1] = tostring(t.plate) .. " " .. t.text.__text
    b = make("Button"); out[#out + 1] = tostring(K.bar(b)); b:SetOpen(true); b:SetOpen(false)
    UF.Rows.focusBox(b); b.ufFocus(b, true); b.ufFocus(b, false)
    CreateFrame, C_Texture.GetAtlasInfo = make, atlas
    return table.concat(out, " ")
end""")()
assert str(r) == "141/141/0 294/294/230 85/85/0 DialogBorderTemplate+DialogHeaderTemplate true nilnil nil Plain false", r
print("Look: title plates, group bars and highlights, with the game's art and without it: OK")
# The lines of the options, the sounds, and the pictures on our buttons and on the game's question windows (Look.lua, Rows.lua, Nav.lua)
r = L("""function()
    local UF = UbermocForever
    local K, R, Nav = UF.Look, UF.Rows, UF.Nav
    local keepKit, keepPlay, db, atlas = SOUNDKIT, PlaySound, UbermocForeverDB, C_Texture.GetAtlasInfo
    UbermocForeverDB = { seedChecked = true }
    local heard, out = {}, {}
    SOUNDKIT = setmetatable({}, { __index = function(_, k) return (k:gsub("IG_CHARACTER_INFO_", "WIN_"):gsub("IG_MAINMENU_", ""):gsub("OPTION_CHECKBOX_", "")) end })
    PlaySound = function(k) heard[#heard + 1] = k end
    local function sounds() local s = table.concat(heard, "+"); heard = {}; return s end
    local function say(...) local t = { ... }; for i = 1, #t do t[i] = tostring(t[i]) end; out[#out + 1] = table.concat(t, " ") end
    for _, real in ipairs({ true, false }) do                    -- with the art of the game's Settings, and without it
        C_Texture.GetAtlasInfo = function() return real and { width = 20, height = 20 } or nil end
        for _, width in ipairs({ 588, 316 }) do
            local on, n, share, ran, lit = false, 1, 0.5, 0, nil
            local a = R.line(UIParent, width, { label = "Switch", kind = "toggle", get = function() return on end, set = function() on = not on end })
            a:Refresh(); a:Click(); a:Refresh()
            local was = a.value.__text .. tostring(a.tick:IsShown()); a:Click(); a:Refresh()
            say(was, a.value.__text .. tostring(a.tick:IsShown()), sounds())
            local c = R.line(UIParent, width, { label = "Choice", kind = "step", text = function() return "n" .. n end, step = function(d) n = n + d end })
            c.fwd:Click(); c.fwd:Click(); c.back:Click(); c.__scripts.OnClick(c, "RightButton"); c:Click(); c:Refresh()
            say(c.value.__text, c.slider == nil, sounds())
            local s = R.line(UIParent, width, { label = "Amount", kind = "step", text = function() return "x" end, share = function() return share end, step = function(d) share = share + d / 2 end })
            local at; rawset(s.slider.knob, "SetPoint", function(_, _, _, _, x) at = x end)
            s:Refresh(); local mid = at; s.fwd:Click(); s:Refresh(); local top = at; share = 9; s:Refresh(); local over = at; share = 0; s:Refresh(); local low = at
            share = nil; s:Refresh(); say(low, mid, top, over, s.slider.knob:IsShown(), s.slider.__alpha); sounds()
            local free = true
            local d = R.line(UIParent, width, { label = "Do it", kind = "action", text = "Go", run = function() ran = ran + 1 end, enabled = function() return free end })
            rawset(d.value, "LockHighlight", function() lit = true end); rawset(d.value, "UnlockHighlight", function() lit = false end)
            d:Refresh(); d:Click(); free = false; d:Click(); d.ufFocus(d, true); local l = lit; d.ufFocus(d, false)
            say(d.value.__text, ran, l, lit, sounds())
        end
    end
    -- off in the options: silent
    K.toggleSounds(); K.sound("on"); say(K.soundsOn(), sounds()); K.toggleSounds(); K.sound("on"); say(K.soundsOn(), sounds())
    -- the window itself
    local w = UbermocForeverOptions
    local function press(key) local b = _G["UbermocForeverNav_" .. key]; b.__scripts.OnClick(b, "LeftButton", true); b.__scripts.OnClick(b, "LeftButton", false) end
    w:Hide(); sounds(); w:Show(); say(sounds()); press("PADRTRIGGER"); say(sounds()); press("PADLTRIGGER"); press("PADRSHOULDER"); say(sounds()); press("PAD2"); say(sounds())
    w:Show(); w.showPage(1); sounds()
    -- a red button: the picture goes while it cannot be pressed
    C_Texture.GetAtlasInfo = atlas
    local b, able = K.button(UIParent, 100, 30), true
    rawset(b, "IsEnabled", function() return able end)
    b:SetWords("PAD1", "Go"); local one = b.__text; able = false; b:SetWords("PAD1", "Go")
    say(one == UF.legendGlyph("PAD1", 24) .. " Go", b.__text)
    -- an item: the border of its quality, and how many
    local item = C_Item
    C_Item = { GetItemQualityByID = function(l) return l end, GetItemQualityColor = function(q) return q / 10, 0, 0 end }
    local icon = K.itemIcon(UIParent, 37)
    icon:SetItem(5, 3, 4); local x = tostring(icon.rim:IsShown()) .. icon.many.__text; icon:SetItem(5, 1, 1); say(x, tostring(icon.rim:IsShown()) .. "[" .. icon.many.__text .. "]")
    C_Item = item
    -- a question of the game's: the pictures stand on its buttons while it is ours, and everything is put back after it
    local function popupButton(shown)
        local p, fs = CreateFrame("Button"), CreateFrame("Frame")
        rawset(fs, "SetPoint", function(_, _, _, _, dx, dy) p.at = dx .. "/" .. dy end)
        rawset(p, "GetFontString", function() return fs end)
        p:SetShown(shown)
        return p
    end
    local yes, no, third = popupButton(true), popupButton(true), popupButton(false)
    local words = CreateFrame("Frame"); words:SetText("Sure?")
    local q = { GetButton1 = function() return yes end, GetButton2 = function() return no end, GetButton3 = function() return third end, GetTextFontString = function() return words end }
    Nav.TakePopup(q)
    local m = Nav._marks
    say(yes.at, no.at, tostring(third.at), m[yes].text.__text == UF.legendGlyph("PAD1", 16), m[no].text.__text == UF.legendGlyph("PAD2", 16), m[third] == nil, words.__text)
    Nav.ReleasePopup(q)
    say(yes.at, no.at, m[yes]:IsShown(), m[no]:IsShown(), q.ubfNav == nil)
    local util = InputUtil
    InputUtil = { IsGamepadUIEnabled = function() return true end }          -- the game's own controller mode draws them itself
    Nav.TakePopup(q); say(yes.at, m[yes]:IsShown()); Nav.ReleasePopup(q); say(yes.at)
    InputUtil = util
    SOUNDKIT, PlaySound, UbermocForeverDB = keepKit, keepPlay, db
    return table.concat(out, " | ")
end""")()
want = ["Ontrue Offfalse ON+OFF | n2 true ON+ON+ON+ON+ON | %s false 0.5 | Go 1 true false OPTION" % knob
        for knob in ("10.0 100.0 190.0 190.0", "10.0 38.0 66.0 66.0", "3 100.0 197 197", "3 38.0 73 73")]
want += ["false ", "true ON", "WIN_OPEN", "WIN_TAB", "WIN_TAB+WIN_TAB", "WIN_CLOSE", "true Go", "true4 false[]",
         "9.5/1 9.5/1 nil true true true Sure?", "0/1 0/1 false false true", "0/1 false", "0/1"]
assert str(r) == " | ".join(want), r
print("Look: switches, choices, sliders and red buttons, their sounds, item borders, and the pictures on the game's question windows: OK")
lua_files = {f: open(ADDON + "/" + f, encoding="utf-8").read() for f in os.listdir(ADDON) if f.endswith(".lua")}
plain = [f for f, s in lua_files.items() if "UI-DialogBox-Border" in s and f != "Look.lua"]
assert not plain, "a window with a frame of its own instead of Look.lua's: %s" % plain
s = lua_files["ItemMenu.lua"]
assert s.index("local function fit()") < s.index("fit()\n"), "fit() is used before it is there"

# Nav (Nav.lua): nothing is taken in combat, and when combat ends an entry still on the stack gets its buttons
# back on its own, with no key press (claim R13). FAKE(C54): the stub stands for InCombatLockdown (claim C54).
r = L("""function()
    local Nav = UbermocForever.Nav
    local savedCombat = InCombatLockdown
    _G.__calls.overrides = {}
    local entry = Nav.Push({ PAD1 = function() end, PADDUP = function() end }, nil, nil, true)
    local taken = tostring(_G.__calls.overrides.PAD1)
    _G.__calls.overrides = {}                     -- the game's secure driver took them back at combat start
    InCombatLockdown = function() return true end
    Nav._after.__scripts.OnEvent(Nav._after, "PLAYER_REGEN_DISABLED")
    Nav._after.__scripts.OnEvent(Nav._after, "PLAYER_REGEN_ENABLED")   -- in combat: nothing is taken
    local during = tostring(_G.__calls.overrides.PAD1)
    InCombatLockdown = function() return false end
    Nav._after.__scripts.OnEvent(Nav._after, "PLAYER_REGEN_ENABLED")   -- combat ends: taken again
    local retaken = tostring(_G.__calls.overrides.PAD1)
    InCombatLockdown = savedCombat
    Nav.Pop(entry)
    return taken .. "|" .. during .. "|" .. retaken .. "|" .. tostring(Nav._after.__events.PLAYER_REGEN_ENABLED)
end""")()
assert str(r) == "true|nil|true|true", r
print("post-combat: nothing taken in combat, the buttons come back when it ends: OK")

r = L("""function()
    local Q = _G.UbermocForever.QuestArrow
    local out = {}
    local f = Q.frame()
    out[#out + 1] = "art " .. tostring(f.art ~= nil)
    out[#out + 1] = "art points " .. tostring(rawget(f.art, "__points"))
    out[#out + 1] = "text points " .. tostring(rawget(f.text, "__points"))
    out[#out + 1] = "drawn " .. tostring(rawget(f.art, "__art"))
    -- the aim, size and place buttons step and wrap, and the place names itself
    local UF = _G.UbermocForever
    Q.setPlace(0.88, 0.90); out[#out + 1] = Q.positionName()
    out[#out + 1] = Q.nextPosition(1)
    out[#out + 1] = Q.nextPosition(1)
    Q.setPlace(0.31, 0.62); out[#out + 1] = Q.positionName()
    out[#out + 1] = Q.nextPosition(1)
    Q.setPlace(0.88, 0.90)
    return table.concat(out, " | ")
end""")()
assert str(r) == ("art true | art points 1 | text points 1 | drawn Interface\\Minimap\\MiniMap-QuestArrow | "
                  "Top right | Top centre | Top left | Custom | Top right"), r
print("Quest arrow: the picture is the game's tracked-quest arrow and is anchored, the distance text is anchored, aim and place buttons step: OK")
r = L("""function()
    local Q = _G.UbermocForever.QuestArrow
    local pi = math.pi
    -- the on-screen turn as a compass word: SetRotation turns a picture counter-clockwise, so + is left and - is right
    local function where(facing, angle)
        local t = Q.rotation(angle, facing) % (2 * pi)
        if t > pi then t = t - 2 * pi end
        if math.abs(t) < 0.01 then return "ahead" end
        if math.abs(math.abs(t) - pi) < 0.01 then return "behind" end
        return t > 0 and "left" or "right"
    end
    local N, W, S, E = 0, pi / 2, pi, 3 * pi / 2           -- bearings and facings are counter-clockwise from north (claims C6, C7)
    local G = _G.UbermocForever.QuestGuide
    local east = G.bearing(0, -40)                           -- an objective due east (world y grows to the west) must come out as E
    local north = G.bearing(40, 0)                           -- and due north as N
    return table.concat({
        string.format("%.4f %.4f", east, math.abs(north)),
        "face N, objective E: " .. where(N, E), "face N, objective W: " .. where(N, W),
        "face E, objective N: " .. where(E, N), "face E, objective S: " .. where(E, S),
        "face W, objective N: " .. where(W, N), "face S, objective N: " .. where(S, N),
        "face N, objective N: " .. where(N, N), "face E, objective E: " .. where(E, E),
    }, " | ")
end""")()
assert str(r) == ("4.7124 0.0000 | face N, objective E: right | face N, objective W: left | face E, objective N: left | "
                  "face E, objective S: right | face W, objective N: right | face S, objective N: behind | "
                  "face N, objective N: ahead | face E, objective E: ahead"), r
print("Quest arrow: the arrow turns the way the objective lies (right of you is right on screen), all four facings: OK")
r = L("""function()
    local Q = _G.UbermocForever.QuestArrow
    -- the real case from the game (1.3.162, quest 1459 on map 1443, a 4500 x 3000 yard map): the objective is 442 yd south and 99 yd west,
    -- so the bearing is 167 degrees, not 89, and the picture is turned 167 - 298 = -131 degrees, which the first screenshot of it showed as wrong
    local angle = _G.UbermocForever.QuestGuide.bearing(-(0.2208 - 0.0734) * 3000, (0.6546 - 0.6327) * 4500)
    return string.format("%.1f %.1f %.2f", angle * 180 / math.pi, Q.rotation(angle, 298 * math.pi / 180) * 180 / math.pi, math.atan(1, 0))
end""")()
assert str(r) == "167.4 -130.6 0.79", r     # 0.79 = atan(1): the second argument is ignored, as in the game (a two-argument atan would give 1.57)
print("Quest arrow: the bearing uses the two-argument arc tangent of the game's Lua 5.1 (math.atan2), checked on the real numbers from the game: OK")
r = L("""function()
    local Q = _G.UbermocForever.QuestArrow
    local a = Q.cfg()
    a.px = 40
    local out = { Q.sizeName() }
    for i = 1, 3 do Q.nextSize(1); out[#out + 1] = tostring(Q.sizePx()) end        -- up one step at a time
    for i = 1, 5 do Q.nextSize(-1); out[#out + 1] = tostring(Q.sizePx()) end       -- and down
    a.px = 16; Q.nextSize(-1); out[#out + 1] = "wrap " .. Q.sizePx()              -- the smallest steps down to the largest
    Q.nextSize(1); out[#out + 1] = tostring(Q.sizePx())                            -- and back to the smallest
    a.px = 50; Q.nextSize(1); out[#out + 1] = "near " .. Q.sizePx()               -- a size that is on no step goes from the nearest (48): 56
    a.px = 40
    return table.concat(out, " ")
end""")()
assert str(r) == "40 px 44 48 56 48 44 40 36 32 wrap 128 16 near 56", r
print("Quest arrow: the size steps one press at a time in pixels, both ways, wrapping: OK")
r = L("""function()
    local Q = _G.UbermocForever.QuestArrow
    local f = Q.frame()
    local a = Q.cfg()
    a.opacity = 100
    local out = { Q.opacityName() }
    for i = 1, 3 do Q.nextOpacity(1); out[#out + 1] = Q.opacityName() end        -- fainter, one step at a time
    for i = 1, 2 do Q.nextOpacity(-1); out[#out + 1] = Q.opacityName() end       -- and back
    a.opacity = 10; Q.nextOpacity(1); out[#out + 1] = "wrap " .. Q.opacityName() -- the faintest wraps to the most solid
    Q.nextOpacity(-1); out[#out + 1] = Q.opacityName()
    a.opacity = 70; f.opacity = nil; Q.applyOpacity(f)
    out[#out + 1] = "alpha " .. tostring(rawget(f, "__alpha"))
    a.opacity = 100; Q.applyOpacity(f)
    return table.concat(out, " | ")
end""")()
assert str(r) == "100% | 90% | 80% | 70% | 80% | 90% | wrap 100% | 10% | alpha 0.7", r
print("Quest arrow: opacity steps from 100 to 10 percent by tens, wraps, and sets the frame's alpha: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local N = UF.NavScan
    local saved = { C_Map, C_AreaPoiInfo, C_TaxiMap, C_EncounterJournal, N.maxMap }
    N.maxMap = 130
    C_Map = {
        GetMapInfo = function(id)
            if id == 100 then return { mapID = 100, name = "Zone A", mapType = 3, parentMapID = 101, flags = 0 } end
            if id == 101 then return { mapID = 101, name = "Continent", mapType = 2, parentMapID = 0, flags = 0 } end
        end,
        GetMapWorldSize = function(id) return 4000, 3000 end,
        GetMapRectOnMap = function(id, top) return 0.1, 0.3, 0.2, 0.5 end,
        GetWorldPosFromMapPos = function(id, pos) return 1, { x = pos.x * 1000, y = pos.y * 2000 } end,
    }
    C_AreaPoiInfo = {
        GetAreaPOIForMap = function(id) if id == 100 then return { 11, 12 } end return {} end,
        GetAreaPOIInfo = function(id, poi)
            if poi == 11 then return { position = { x = 0.25, y = 0.5 }, name = "Booty Bay Dock", description = "Boat to Ratchet", atlasName = "poi-boat", factionID = 0 } end
            return { position = { x = 0.5, y = 0.5 }, name = "Inn", atlasName = "poi-inn" }
        end,
    }
    C_TaxiMap = { GetTaxiNodesForMap = function(id)
        if id == 100 then return { { nodeID = 7, position = { x = 0.4, y = 0.6 }, name = "Flight A", atlasName = "taxi", faction = 1, isUndiscovered = true } } end
        return {}
    end }
    C_EncounterJournal = { GetDungeonEntrancesForMap = function(id)
        if id == 101 then return { { areaPoiID = 5, position = { x = 0.6, y = 0.4 }, name = "The Hole", description = "d", atlasName = "dungeon", journalInstanceID = 9 } } end
        return {}
    end }
    local function runScan(name)
        UF.DB().navData = nil
        assert(N.start(name))
        local second = N.start("maps")               -- one at a time: the second is refused while the first runs
        local frames = 0
        while N.step() do frames = frames + 1 end
        return UF.DB().navData[name], second, frames
    end
    local out = {}
    local d, second = runScan("docks")
    out[#out + 1] = #d.data.all .. "/" .. #d.data.rows .. "/" .. tostring(d.data.rows[1].name) .. "/" .. d.data.rows[1].cont .. "," .. d.data.rows[1].wx .. "/" .. tostring(d.data.atlases["poi-inn"].n) .. "/" .. tostring(second)
    local t = runScan("taxi")
    out[#out + 1] = #t.data.rows .. "/" .. t.data.rows[1].node .. "/" .. tostring(t.data.rows[1].undiscovered) .. "/" .. t.maps
    local m = runScan("maps")
    out[#out + 1] = #m.data.rows .. "/" .. m.data.rows[1].w .. "/" .. tostring(m.data.rows[1].minX) .. "/" .. m.data.rows[1].cx
    local e = runScan("entrances")
    out[#out + 1] = #e.data.rows .. "/" .. e.data.rows[1].instance .. "/" .. e.data.rows[1].wx
    out[#out + 1] = tostring(N.transportLike("poi-boat", nil, nil)) .. tostring(N.transportLike(nil, "Zeppelin Tower", nil)) .. tostring(N.transportLike("poi-inn", "Inn", "Rest here"))
    assert(N.start("docks")); N.status(true); out[#out + 1] = tostring(N.running)     -- stop ends it
    C_Map, C_AreaPoiInfo, C_TaxiMap, C_EncounterJournal, N.maxMap = saved[1], saved[2], saved[3], saved[4], saved[5]
    UF.DB().navData = nil
    return table.concat(out, " | ")
end""")()
assert str(r) == ("2/1/Booty Bay Dock/1,250.0/1/false | 1/7/true/2 | 2/4000.0/0.1/500.0 | 1/9/600.0 | truetruefalse | nil"), r
print("Navigation scans: docks, taxi, maps and entrances read the game's own calls, one at a time, and stop on request: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local T = UF.Trail
    local out = {}
    local function reset()
        UF.DB().learned = nil
        local st = T.state
        st.prev, st.lastWalk, st.ride, st.still, st.crossed = nil, nil, nil, 0, false
        T.breakWalk()
    end
    local clock = 0
    local function sample(cont, x, y, speed, extra)
        clock = clock + 0.5
        local s = { t = clock, cont = cont, wx = x, wy = y, m = 1, mx = 0.5, my = 0.5, speed = speed, onTaxi = false, dead = false, swimming = false, flying = false, inInstance = false }
        for k, v in pairs(extra or {}) do s[k] = v end
        T.feed(s)
    end
    -- the walked trail: an L round something in the way, from (0,0) east to (300,0), then north to (300,300), 3.5 yards a sample
    reset()
    for x = 0, 300, 3.5 do sample(1, x, 0, 7) end
    for y = 0, 300, 3.5 do sample(1, 300, y, 7) end
    local nodes1, edges1 = T.counts()
    for x = 0, 300, 3.5 do sample(1, x, 0, 7) end                       -- walking it again adds nothing
    T.breakWalk()
    for x = 0, 300, 3.5 do sample(1, x + 4, 5, 7) end                   -- nor does a path beside it
    local nodes2 = T.counts()
    out[#out + 1] = (nodes1 > 20 and nodes1 < 60 and "n ok" or "n " .. nodes1) .. " " .. (nodes2 == nodes1 and "same" or ("grew " .. nodes2))
    local path, len, straight = T.path(1, 0, 0, 300, 300)
    out[#out + 1] = string.format("path %s len %.0f straight %.0f points %s", tostring(path ~= nil), len or 0, straight or 0, path and (#path > 10 and "many" or #path) or "-")
    out[#out + 1] = tostring(T.path(1, 900, 900, 300, 300))                -- never walked near (900, 900): no path
    out[#out + 1] = tostring(T.path(2, 0, 0, 300, 300))                    -- another continent: nothing known
    -- a taxi, a swim, a mount in the air and a ghost add nothing
    reset()
    for x = 0, 200, 3.5 do sample(1, x, 0, 7, { onTaxi = true }) end
    for x = 0, 200, 3.5 do sample(1, x, 50, 7, { swimming = true }) end
    for x = 0, 200, 3.5 do sample(1, x, 90, 7, { flying = true }) end
    for x = 0, 200, 3.5 do sample(1, x, 130, 7, { dead = true }) end
    out[#out + 1] = "skipped " .. T.counts()
    -- a ride: walk to the dock, stand still while the platform carries you 400 yards in 40 seconds, then the world loads on another continent
    reset()
    UnitFactionGroup = function() return "Alliance" end
    for x = -50, 0, 3.5 do sample(0, x, 0, 7) end
    for i = 1, 80 do sample(0, i * 5, 0, 0) end                           -- 5 yards a sample while standing still
    T.loaded()
    sample(1, -3800, 4700, 0)
    local L1 = UF.DB().learned
    out[#out + 1] = #L1.rides .. "/" .. L1.rides[1].f .. "/" .. L1.rides[1].a.cont .. ">" .. L1.rides[1].b.cont .. "/n" .. L1.rides[1].n
    -- the same ride again is the same route, seen twice
    for x = -50, 0, 3.5 do sample(0, x, 0, 7) end
    for i = 1, 80 do sample(0, i * 5, 0, 0) end
    T.loaded()
    sample(1, -3790, 4705, 0)
    out[#out + 1] = #L1.rides .. "/n" .. L1.rides[1].n
    -- a Horde ride is its own
    UnitFactionGroup = function() return "Horde" end
    for x = -50, 0, 3.5 do sample(0, x, 0, 7) end
    for i = 1, 80 do sample(0, i * 5, 0, 0) end
    T.loaded(); sample(1, -3800, 4700, 0)
    out[#out + 1] = #L1.rides
    -- the best ride for a player and a target on other continents, for the right faction only
    local leg = T.bestRide({ cont = 0, wx = 100, wy = 0 }, { cont = 1, wx = -3700, wy = 4600 }, "Alliance")
    local none = T.bestRide({ cont = 0, wx = 100, wy = 0 }, { cont = 1, wx = -3700, wy = 4600 }, "Neutral")
    out[#out + 1] = tostring(leg and leg.f) .. "/" .. tostring(none)
    -- the drift seen in the first real play data (1 to 3 yards a sample while standing still) starts no ride at all
    reset()
    local xd = 0
    sample(0, xd, 0, 0)
    for _, m in ipairs({ 2, 1, 3, 1, 1, 2, 1, 2, 1, 2, 1, 3, 1, 1 }) do xd = xd + m; sample(0, xd, 0, 0) end
    local drift = 0
    for _, e in ipairs((UF.DB().learned and UF.DB().learned.log) or {}) do if e[1] == "ride-start" then drift = drift + 1 end end
    out[#out + 1] = "drift " .. drift
    -- a short wobble on a platform is no route, and standing at a dock is none either
    reset()
    for i = 1, 6 do sample(0, i * 2, 0, 0) end
    for i = 1, 12 do sample(0, 12, 0, 0) end
    out[#out + 1] = "wobble " .. #(UF.DB().learned and UF.DB().learned.rides or {})
    -- entrances
    reset()
    T.instance(nil, { m = 1, mx = 0.4, my = 0.6, cont = 1, wx = 100, wy = 200 })
    T.instance({ id = 33, name = "Shadowfang Keep", kind = "party" }, nil)
    T.instance({ id = 33, name = "Shadowfang Keep", kind = "party" }, nil)
    T.instance(nil, { m = 1, mx = 0.41, my = 0.61, cont = 1, wx = 110, wy = 210 })
    local e = T.entranceFor(33)
    out[#out + 1] = e.name .. "/" .. e.a.wx .. "/" .. e.b.wx .. "/n" .. e.n .. "/" .. tostring(T.entranceFor("Shadowfang Keep") == e)
    UnitFactionGroup = nil
    reset()
    return table.concat(out, " | ")
end""")()
assert str(r) == ("n ok same | path true len 595 straight 424 points many | nil | nil | skipped 0 | 1/Alliance/0>1/n1 | 1/n2 | 2 | Alliance/nil | "
                  "drift 0 | wobble 0 | Shadowfang Keep/100/110/n1/true"), r
print("Learning: the walked trail routes round what you walked round, rides are learned per faction and merge, entrances learn both sides, taxis and swims add nothing: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local FP = UF.FlightPaths
    local saved = { C_Map, C_TaxiMap, UnitFactionGroup, GetTaxiMapID }
    local out = {}
    UF.DB().learned = nil
    local flags = {}
    local function nodes(map)
        if map ~= 1414 then return {} end
        return {
            { nodeID = 1, name = "Near Post", position = { x = 0.50, y = 0.50 }, faction = 2, isUndiscovered = flags[1] },
            { nodeID = 2, name = "Horde Camp", position = { x = 0.52, y = 0.50 }, faction = 1, isUndiscovered = flags[2] },
            { nodeID = 3, name = "Free Port", position = { x = 0.60, y = 0.50 }, faction = 0, isUndiscovered = flags[3] },
            { nodeID = 4, name = "Far Tower", position = { x = 0.90, y = 0.90 }, faction = 2, isUndiscovered = flags[4] },
            { nodeID = 5, name = "zzOLDGone", position = { x = 0.10, y = 0.10 }, faction = 0 },
            { nodeID = 1, name = "Near Post", position = { x = 0.50, y = 0.50 }, faction = 2 },
        }
    end
    C_TaxiMap = { GetTaxiNodesForMap = nodes }
    C_Map = {
        GetWorldPosFromMapPos = function(map, pos) return 1, { x = pos.x * 10000, y = pos.y * 10000 } end,
        GetBestMapForUnit = function() return 1414 end,
        GetPlayerMapPosition = function() return { x = 0.5001, y = 0.5 } end,
    }
    UnitFactionGroup = function() return "Alliance" end
    local list = FP.nodes()
    out[#out + 1] = #list .. " nodes"                                          -- the old one and the repeat are left out
    -- no flag says anything: nothing is marked known, and every node of the faction is still to find
    out[#out + 1] = tostring(FP.flagsTrusted(list)) .. "/" .. FP.learnFromWorldMap(list) .. "/" .. #FP.undiscovered(list, "Alliance")   -- Near, Free, Far
    -- the game really says (a true among them): the false ones are known
    flags[4] = true; flags[1] = false
    list = FP.nodes()
    out[#out + 1] = tostring(FP.flagsTrusted(list)) .. "/" .. FP.learnFromWorldMap(list) .. "/" .. #FP.undiscovered(list, "Alliance")
    -- the flight map: what it calls current or reachable is yours, a distant one is not, and is forgotten when a flight goes straight there
    UF.DB().flights = nil
    local kinds, getType, paths, guid = { "REACHABLE", "CURRENT", "DISTANT" }, TaxiNodeGetType, UF.Paths, UF.guid
    TaxiNodeGetType = function(slot) return kinds[slot] end
    local listed = { { nodeID = 3, slotIndex = 1 }, { nodeID = 4, slotIndex = 2 }, { nodeID = 1, slotIndex = 3 } }
    out[#out + 1] = FP.learnFromFlightMap(listed) .. "/" .. #FP.undiscovered(FP.nodes(), "Alliance")
    FP.known()[1], FP.known()[9] = true, true
    UF.Paths = { TaxiPaths = { { from = 4, to = 1 } } }
    local v = FP.version; FP.learnFromFlightMap(listed)
    assert(FP.known()[1] == nil and FP.known()[9] and FP.version == v + 1)
    UF.guid = function() return "another" end; assert(next(FP.known()) == nil); UF.guid = guid      -- each character has its own
    TaxiNodeGetType, UF.Paths = getType, paths
    -- the nearest one to find, for the faction only (Horde Camp is next to Near Post but is not ours)
    UF.DB().flights = nil
    local n, d = FP.nearestUndiscovered(FP.nodes(), "Alliance", 1, 5000, 5000)
    out[#out + 1] = n.name .. "/" .. math.floor(d)
    local nh = FP.nearestUndiscovered(FP.nodes(), "Horde", 1, 5000, 5000)
    out[#out + 1] = nh.name
    -- the moment of finding it: standing at Near Post marks it
    FP.onStatusChanged()
    out[#out + 1] = tostring(FP.known()[1]) .. "/" .. FP.nearestUndiscovered(FP.nodes(), "Alliance", 1, 5000, 5000).name
    -- where a node shows on the map being shown: the continent itself, a zone inside it (its rectangle on the continent), a map above it
    C_Map.GetMapRectOnMap = function(map, top)
        if map == 1500 and top == 1414 then return 0.4, 0.6, 0.4, 0.6 end         -- a zone: the middle fifth of the continent
        if map == 1414 and top == 947 then return 0.1, 0.5, 0.2, 0.6 end           -- the continent on the map above it
        return nil
    end
    local node = { map = 1414, x = 0.5, y = 0.5 }
    local ax, ay = FP.placeOn(1414, node)
    local bx, by = FP.placeOn(1500, node)
    local cx, cy = FP.placeOn(947, node)
    local dx = FP.placeOn(1500, { map = 1414, x = 0.9, y = 0.9 })                    -- outside that zone: not drawn there
    out[#out + 1] = ax .. "," .. ay .. " " .. string.format("%.2f,%.2f", bx, by) .. " " .. string.format("%.2f,%.2f", cx, cy) .. " " .. tostring(dx)
    -- the pins for a map: not found, not hidden, the faction's, on the map; the button and a right click take them away, show brings them back
    UF.DB().flights = nil
    UF.DB().flightPins = nil
    local function names(map) local t = {} for _, p in ipairs(FP.pinsFor(map, "Alliance")) do t[#t + 1] = p.node.name end table.sort(t) return table.concat(t, "+") end
    out[#out + 1] = names(1414)
    FP.hide(3); out[#out + 1] = names(1414)
    FP.togglePins(); out[#out + 1] = FP.pinsName() .. ":" .. names(1414)
    FP.togglePins(); FP.unhideAll(); out[#out + 1] = FP.pinsName() .. ":" .. names(1414)
    FP.known()[4] = true; out[#out + 1] = names(1414)                              -- found: it goes
    C_Map.HasUserWaypoint, C_Map.GetUserWaypoint, C_Map.GetMapRectOnMap = nil, nil, nil
    UF.DB().learned, UF.DB().flights = nil, nil
    UF.DB().flightPins = nil
    C_Map, C_TaxiMap, UnitFactionGroup, GetTaxiMapID = saved[1], saved[2], saved[3], saved[4]
    return table.concat(out, " | ")
end""")()
assert str(r) == ("4 nodes | false/0/3 | true/1/2 | 2/1 | Near Post/0 | Horde Camp | true/Free Port | 0.5,0.5 0.50,0.50 0.30,0.40 nil | "
                  "Far Tower+Free Port | Far Tower | Off: | On:Far Tower+Free Port | Free Port"), r
print("Flight paths: the game's flags are used only when they say something, the flight map marks what it lists, the map pins show only what you have not found, of your faction, and go when hidden, switched off or found: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local D = UF.Diag
    local saved = { GetTime, IsStealthed, UnitAffectingCombat }
    UF.DB().combatLog = nil
    UF.DB().diag = true                                   -- the recorder is off unless it is switched on
    local now = 100
    GetTime = function() return now end
    local stealthed = false
    IsStealthed = function() return stealthed end
    local out = {}
    -- a conversation ends: the log notes it, and the work of ours after it
    D.on("GOSSIP_SHOW"); now = 103
    UF.diag("ours", "window buttons given back")
    now = 103.4; D.on("GOSSIP_CLOSED")
    now = 104.1; D.on("UNIT_SPELLCAST_FAILED", "player", "guid", 1784)
    now = 104.2; D.on("UI_ERROR_MESSAGE", 50, "Not yet.")
    now = 104.3; D.on("UNIT_SPELLCAST_FAILED", "party1", "guid", 1784)            -- somebody else: ignored
    now = 105; stealthed = true; D.on("UPDATE_STEALTH")
    local log = UF.DB().combatLog
    local kinds = {}
    for _, e in ipairs(log) do kinds[#kinds + 1] = e.k end
    out[#out + 1] = table.concat(kinds, ",")
    out[#out + 1] = log[#log - 2].a .. "/" .. tostring(log[#log - 1].a) .. "/" .. tostring(log[#log].a)
    -- the ring keeps the last 80
    for i = 1, 100 do D.log("x" .. i) end
    out[#out + 1] = #UF.DB().combatLog .. "/" .. UF.DB().combatLog[1].k
    -- the report runs and is relative to the end of the talk
    UF.DB().combatLog = nil
    now = 10; D.on("PLAYER_REGEN_ENABLED"); now = 12.5; D.on("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 1784)
    local said = {}
    local realSay = UF.say
    UF.say = function(m) said[#said + 1] = m end
    D.report()
    UF.say = realSay
    out[#out + 1] = (said[2]:find("%+0.00") and "base" or "?") .. "/" .. (said[3]:find("%+2.50") and "+2.5" or said[3])
    GetTime, IsStealthed, UnitAffectingCombat = saved[1], saved[2], saved[3]
    UF.DB().combatLog = nil
    return table.concat(out, " | ")
end""")()
assert str(r) == "gossip_show,ours,talk-ended,SPELLCAST_FAILED,error-text,stealth | 1784/Not yet./on | 80/x21 | base/+2.5", r
print("Combat timeline: conversations, fights, casts and the game's error text are recorded, other players' casts are not, the log keeps 80, the report is relative to the end: OK")
r = L("""function()
    local UF = _G.UbermocForever
    local D = UF.Diag
    local saved = { GetTime, UnitAffectingCombat, C_Timer, C_Spell }
    UF.DB().combatLog, UF.DB().stealthIncidents = nil, nil
    local now = 50
    GetTime = function() return now end
    UnitAffectingCombat = function() return true end
    C_Timer = { After = function(sec, fn) D._after = fn end }
    C_Spell = { GetSpellName = function(id) if id == 1784 then return "Stealth" elseif id == 5215 then return "Prowl" elseif id == 100 then return "Charge" end end }
    local said = {}
    local realSay = UF.say
    UF.say = function(m) said[#said + 1] = m end
    D.finishIncident()                                                      -- one left waiting by the timeline test above
    UF.DB().stealthIncidents = nil
    said = {}
    local out = {}
    D.on("PLAYER_REGEN_ENABLED"); now = 52.5
    D.on("UNIT_SPELLCAST_FAILED", "player", "g", 1784)
    now = 52.6; D.on("UI_ERROR_MESSAGE", 50, "You can't do that while in combat.")
    D._after()                                                              -- a second later the incident is saved and told
    local inc = UF.DB().stealthIncidents
    out[#out + 1] = #inc .. "/" .. tostring(inc[1].inCombat) .. "/" .. string.format("%.1f", inc[1].sinceFight) .. "/" .. inc[1].text
    out[#out + 1] = (said[1]:find("Stealth refused 2.5 s after the fight ended. In combat: yes") and "said" or said[1] or "nothing said")
    -- a failed Charge is not stealth; a failed Prowl is
    D.on("UNIT_SPELLCAST_FAILED", "player", "g", 100); D.on("UNIT_SPELLCAST_FAILED", "player", "g", 5215)
    D._after()
    out[#out + 1] = #UF.DB().stealthIncidents
    UF.say = realSay
    GetTime, UnitAffectingCombat, C_Timer, C_Spell = saved[1], saved[2], saved[3], saved[4]
    UF.DB().combatLog, UF.DB().stealthIncidents = nil, nil
    return table.concat(out, " | ")
end""")()
assert str(r) == "1/true/2.5/You can't do that while in combat. | said | 2", r
print("Stealth incidents: a refused Stealth, Prowl or Shadowmeld cast is saved with its timeline and the game's error text, and told in one line: OK")
# The recorder is off by default: nothing is written down, and the switch starts and stops it
r = L("""function()
    local UF = _G.UbermocForever
    local D, d = UF.Diag, UF.DB()
    d.diag, d.combatLog = nil, nil
    UF.diag("ours", "x")
    local out = { tostring(D.enabled()) .. tostring(d.combatLog) }
    D.toggle(); UF.diag("ours", "x"); out[#out + 1] = tostring(D.enabled()) .. #d.combatLog
    D.toggle(); UF.diag("ours", "y"); out[#out + 1] = tostring(D.enabled()) .. #d.combatLog
    d.combatLog = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "falsenil,true1,false1", r
print("Stealth and combat recorder: off by default, its switch starts and stops it: OK")

# Quest data: an addon folder of its own that loads only when something asks; missing, the arrow says so and nothing breaks
QDATA = ADDON + "-QuestData"
qtoc = open(QDATA + "/Ubermoc-Forever-QuestData.toc").read()
mtoc = open(ADDON + "/Ubermoc-Forever.toc").read()
import re as _re
ver = lambda t: _re.search(r"## Version: (\S+)", t).group(1)
assert ver(qtoc) == ver(mtoc), "the two .toc versions differ"
assert "## LoadOnDemand: 1" in qtoc and "## Dependencies: Ubermoc-Forever" in qtoc and "QuestData" not in mtoc
lua.globals()["__qsrc"] = open(QDATA + "/QuestData.lua").read()
r = L("""function()
    local G = UbermocForever.QuestGuide
    local n = 0
    C_AddOns = C_AddOns or {}
    C_AddOns.LoadAddOn = function(name) n = n + 1; assert((load or loadstring)(__qsrc, name))(name, {}); return true end
    local before = UbermocForever.QuestData == nil
    local d = G.data(); G.data()
    __qsrc = nil
    return tostring(before) .. "," .. tostring(d ~= nil) .. "," .. n .. "," .. (G.noData():find("Ubermoc%-Forever%-QuestData") and "named" or "no")
end""")()
assert str(r) == "true,true,1,named", r
print("Quest data: loaded on the first question and once only: OK")
ptoc = open(ADDON + "-Paths/Ubermoc-Forever-Paths.toc").read()
assert ver(ptoc) == ver(mtoc), "the paths .toc has another version"
assert "## LoadOnDemand: 1" in ptoc and "## Dependencies: Ubermoc-Forever" in ptoc and "-Paths" not in mtoc
# What the way learns from your walking (Ways.lua): held while you run where the arrow points, and nothing else
r = L("""function()
    local UF, out = UbermocForever, {}
    local W, d = UF.Ways, UF.DB()
    local saved = { GetUnitSpeed, IsFalling, UF.QuestArrow.facing, UnitInVehicle }
    local speed, falling, face, t = 7, false, 0, 1000
    GetUnitSpeed = function() return speed end
    IsFalling = function() return falling end
    UnitInVehicle = nil
    UF.QuestArrow.facing = function() return face end
    d.ways = nil
    -- three seconds of looks, moving `by` yards a second to the north; how often it was blocked
    local x = 0
    local function run(by, route)
        t = t + 100
        local n = 0
        for i = 1, 30 do t = t + 0.1; x = x + by / 10; if W.feed(0, x, 0, 0, route, t) then n = n + 1 end end
        return n .. ":" .. W.count()
    end
    out[#out + 1] = run(7)                          -- running
    speed = 0; out[#out + 1] = run(0); speed = 7    -- standing
    falling = true; out[#out + 1] = run(0); falling = false
    face = 2; out[#out + 1] = run(0); face = 0      -- against something else than where the arrow points
    face = nil; out[#out + 1] = run(0); face = 0    -- the game hides it
    UF.QuestArrow.cfg().learn = false; out[#out + 1] = run(0); UF.QuestArrow.cfg().learn = nil
    x = 100; out[#out + 1] = run(0)                 -- held
    local s = d.ways.blocked[0][1]; out[#out + 1] = s[1] .. "," .. s[2] .. "," .. s[3]
    out[#out + 1] = run(0) .. " x" .. d.ways.blocked[0][1][3]      -- again: the same place, wider
    local a, b = { x = 0, y = 0 }, { x = 300, y = 0 }
    out[#out + 1] = #W.round(0, a, b) .. W.round(0, a, b)[1].r .. #W.round(1, a, b) .. #W.round(0, { x = 2000, y = 0 }, { x = 3000, y = 0 })
    x = 98; out[#out + 1] = run(7)                  -- walked through it: forgotten
    x = 0; run(7, { climbs = { { x = 10, y = 0, face = true }, { x = 14, y = 0 } } })
    out[#out + 1] = tostring(W.climbed(0, 10, 0)) .. tostring(W.climbed(0, 40, 0)) .. select(2, W.count()) .. W.text()
    local way = { { x = 0, y = 0, z = 0 }, { x = 20, y = 0, z = 22 } }
    out[#out + 1] = select(2, UF.QuestTrail.climbs(way)) .. "/" .. select(2, UF.QuestTrail.climbs(way, 0))      -- got up there: a hill, not a face
    W.clear(); out[#out + 1] = W.text()
    GetUnitSpeed, IsFalling, UF.QuestArrow.facing, UnitInVehicle = saved[1], saved[2], saved[3], saved[4]
    return table.concat(out, " ; ")
end""")()
assert str(r) == ("0:0 ; 0:0 ; 0:0 ; 0:0 ; 0:0 ; 0:0 ; 1:1 ; 104,0,1 ; 1:1 x2 ; 11200 ; 0:0 ; truefalse11 place ; 880/176 ; Nothing yet"), r
print("Ways: learns where you are held, forgets it when you get through, remembers slopes you got up: OK")
# Quest trail: a way up a face is searched again round it, and the best one found is kept
r = L("""function()
    local UF = UbermocForever
    local T, out = UF.QuestTrail, {}
    local saved = { UF.Paths, GetTime, UF.DB().qarrow }
    UF.DB().qarrow = nil
    local t = 100
    GetTime = function() return t end
    local over = { { x = 0, y = 0, z = 0 }, { x = 50, y = 0, z = 0 }, { x = 58, y = 0, z = 16 }, { x = 90, y = 0, z = 0 }, { x = 200, y = 0, z = 0 } }
    local round = { { x = 0, y = 0, z = 0 }, { x = 100, y = 80, z = 8 }, { x = 200, y = 0, z = 0 } }
    local function up(way) local n = 0; for _, c in ipairs(T.climbs(way)) do n = n + c.up end return n .. ":" .. select(2, T.climbs(way)) end
    local back = {}; for i = #over, 1, -1 do back[#back + 1] = over[i] end
    out[#out + 1] = up(over) .. "/" .. up(back) .. "/" .. up(round)          -- up the face, down it and up the easy side, round it
    over[3].jump = true; out[#out + 1] = tostring(up(over)); over[3].jump = nil
    local asked = {}
    local answers
    UF.Paths = { charDB = {}, NavVersion = function() return "test" end, SpawnHeight = function() return nil end,
        WorldPoint = function(m, x, y) return { map = 0, x = x, y = y } end,
        Path = { HasData = function() return true end, Cancel = function() end, Find = function(_, _, _, done, _, h) asked[#asked + 1] = { done = done, h = h }; return #asked end },
        Floor = { Forget = function() end, Height = function() return 0 end, Split = function() return false end, Sample = function() end } }
    local stop = { map = 1, x = 200, y = 0 }
    local function go(ways)
        asked = {}; T.forget(); t = t + 100
        T.guide(stop, { cont = 0, wx = 0, wy = 0 })
        for i, w in ipairs(ways) do if asked[i] then asked[i].done(w, 1) end end
        local r = T.current()
        return #asked .. (r and (r.points == round and "round" or r.points == over and "over" or "other") or "none")
    end
    stop.y = 1; out[#out + 1] = go({ over, round })
    local h1, h2 = asked[1].h, asked[2].h
    out[#out + 1] = tostring(h1.roads) .. h1.Point(0, 54, 0) .. h2.Point(0, 54, 0) .. h2.Point(0, 150, 0) .. h2.Chord(0, 0, 0, 100, 0) .. h2.Chord(0, 0, 60, 100, 60)
        .. tostring(h2.Charged(0, 0, -50, 100, 50)) .. tostring(h2.Charged(0, 100, 0, 200, 50)) .. tostring(h1.key ~= h2.key)
    stop.y = 2; out[#out + 1] = go({ over, over, over, over, over, over })      -- nothing new comes of it: that one
    stop.y = 3; out[#out + 1] = go({ round })
    stop.y = 4; out[#out + 1] = go({ over, nil })                               -- the second search has no answer yet: that one meanwhile
    asked[2].done(nil, "unreachable"); out[#out + 1] = tostring(T.current() and T.current().points == over)
    -- while there is no way yet the arrow says so, after a moment; in a fight it says that it comes later
    local realCombat = InCombatLockdown
    local function look(y) stop.y = y; return T.guide(stop, { cont = 0, wx = 0, wy = 0 }) end
    asked = {}; T.forget(); t = t + 100
    out[#out + 1] = tostring(look(6).finding); t = t + 1
    out[#out + 1] = tostring(look(6).finding) .. tostring(T.waiting())
    InCombatLockdown = function() return true end; out[#out + 1] = tostring(look(6).finding); InCombatLockdown = realCombat
    asked[1].done(round, 1); local r = look(6)
    out[#out + 1] = tostring(r.finding) .. tostring(r.bearing ~= nil) .. tostring(T.waiting())
    look(7); t = t + 2; look(7); asked[#asked].done(nil, "unreachable"); t = t + 1
    out[#out + 1] = tostring(look(7).finding) .. tostring(T.waiting())              -- none to be had: no ring for ever
    local f = UF.QuestArrow.frame()
    out[#out + 1] = tostring(UF.QuestArrow.showFinding(f, "search")) .. tostring(f.ringOn) .. tostring(UF.QuestArrow.showFinding(f, "fight")) .. tostring(f.ringOn)
        .. tostring(UF.QuestArrow.showFinding(f, nil)) .. tostring(f.ringOn)
    T.toggleRoads(); stop.y = 5; go({ round }); out[#out + 1] = tostring(asked[1].h.roads); T.toggleRoads()
    T.forget()
    UF.Paths, GetTime, UF.DB().qarrow = saved[1], saved[2], saved[3]
    return table.concat(out, " ; ")
end""")()
assert str(r) == "16:640/0:0/0:0 ; 0:0 ; 2round ; true18181truefalsetrue ; 2over ; 1round ; 2over ; true ; nil ; searchtrue ; fight ; niltruefalse ; nilfalse ; Finding the way...trueThe way comes after the fightfalsenilfalse ; nil", r
print("Quest trail: round what is too steep to walk up, along the roads: OK")
# Quest trail (QuestTrail.lua) on a made-up trail; tools/test_paths.py walks it on the real maps
r = L("""function()
    local UF = UbermocForever
    local T, Q = UF.QuestTrail, UF.QuestArrow
    local saved = { UF.Paths, GetTime, InCombatLockdown, UF.DB().qarrow }
    local t, floor, found, searches = 100, 0, nil, 0
    GetTime = function() return t end
    -- 100 yards north on the ground, 100 west, then 20 more up a stair to a stop 12 yards up
    local way = { { x = 0, y = 0, z = 0 }, { x = 100, y = 0, z = 0 }, { x = 100, y = 100, z = 0 }, { x = 100, y = 120, z = 12 } }
    UF.Paths = { charDB = {}, NavVersion = function() return "test" end, SpawnHeight = function() return nil end,
        WorldPoint = function(m, x, y) return { map = 0, x = x, y = y } end,
        Path = { HasData = function(c) return c == 0 end, Cancel = function() end, Find = function(_, _, _, done) searches = searches + 1; found = done; return searches end },
        Floor = { Forget = function() end, Height = function() return floor end, Split = function() return false end, Sample = function() local f = UF.Paths.charDB.floor; if f then floor = f.z end end } }
    T.forget()
    local out, stop = {}, { map = 1, x = 100, y = 120 }
    local function at(x, y) t = t + 1; return T.guide(stop, { cont = 0, wx = x, wy = y }) end
    local function say(r) out[#out + 1] = r and r.bearing and ("%.0f:%.0f%s"):format(math.deg(r.bearing) % 360, r.yards, r.level and (r.level > 0 and "up" or "down") or "") or "straight" end
    say(at(0, 0)); found(way, 220)
    say(at(0, 0))                              -- along the first leg, not at the stop
    say(at(96, 0))                             -- not through the corner
    say(at(100, 3))                            -- round it; the stop is not near enough to speak of its floor
    say(at(100, 92))                           -- 28 yards off and 12 up
    at(100, 112); t = t + 2; at(100, 112); at(100, 112)      -- on the stair the floor worked out stays behind: the trail puts it right
    out[#out + 1] = ("%.1f"):format(floor)
    local n = searches; at(300, 300); t = t + 10; at(300, 300)
    out[#out + 1] = "again " .. (searches - n)
    say(T.guide(stop, { cont = 1, wx = 0, wy = 0 }))      -- another continent
    out[#out + 1] = tostring(T.levelOf(20, 0, 10)) .. tostring(T.levelOf(3, 0, 10)) .. tostring(T.levelOf(20, 0, 200)) .. tostring(T.levelOf(20, nil, 10))
    T.toggle(); say(at(0, 0)); T.toggle()
    local f = Q.frame()
    Q.showDistance(f, 28, false, 12); out[#out + 1] = f.text.__text
    Q.showDistance(f, 28, false, -12); out[#out + 1] = f.text.__text
    Q.showDistance(f, 28, false); out[#out + 1] = f.text.__text
    -- the big map: the dots are drawn over the pictures of the areas you have explored (a frame at level 2005 here), under the icons
    do
        local realFrame, realMap, realC, realV = CreateFrame, WorldMapFrame, C_Map, CreateVector2D
        local dots, level, shown = {}, 1, true
        local function tex() local d = {}; setmetatable(d, { __index = function(_, k)
            if k == "Show" then return function() d.on = true end elseif k == "Hide" then return function() d.on = false end
            elseif k == "SetPoint" then return function(_, _, _, _, x, y) d.x, d.y = x, y end end
            return function() end end }); return d end
        CreateFrame = function() return { SetAllPoints = function() end, EnableMouse = function() end, SetFrameLevel = function(_, l) level = l end, GetFrameLevel = function() return level end,
            CreateMaskTexture = tex, CreateTexture = function() local d = tex(); dots[#dots + 1] = d; return d end } end
        local canvas = { GetFrameLevel = function() return 3 end, GetSize = function() return 1000, 500 end }
        local layers = { PIN_FRAME_LEVEL_MAP_EXPLORATION = 2005, PIN_FRAME_LEVEL_MAP_HIGHLIGHT = 2012, PIN_FRAME_LEVEL_AREA_POI = 2030 }
        WorldMapFrame = { IsShown = function() return shown end, GetCanvas = function() return canvas end, GetMapID = function() return 7 end, GetCanvasScale = function() return 1 end,
            GetPinFrameLevelsManager = function() return { GetValidFrameLevel = function(_, k) return layers[k] or 2000 end } end }
        CreateVector2D = function(x, y) return { x = x, y = y } end
        C_Map = { GetMapPosFromWorldPos = function(_, p, map) return map, { x = 0.5 - p.y / 1000, y = 0.5 - p.x / 1000 } end }
        local here = { cont = 0, wx = 0, wy = 0 }
        at(0, 0); if found then found(way, 220) end; at(0, 0)
        T.draw(stop, here)
        local n = 0; for _, d in ipairs(dots) do if d.on then n = n + 1 end end
        local bare = 0; for _, d in ipairs(dots) do if d.on and rawget(d, "edge") and not d.edge.on then bare = bare + 1 end end
        assert(bare == 0 and rawget(dots[1], "edge"), "a dot without its black edge")
        out[#out + 1] = ("map %s %s %.0f,%.0f"):format(tostring(n > 5), tostring(level > layers.PIN_FRAME_LEVEL_MAP_EXPLORATION and level < layers.PIN_FRAME_LEVEL_AREA_POI), dots[1] and dots[1].x or -1, dots[1] and dots[1].y or -1)
        T.draw(); n = 0; for _, d in ipairs(dots) do if d.on then n = n + 1 end end; out[#out + 1] = "gone " .. n
        out[#out + 1] = tostring(T.mapLevel({}, canvas) > 2050)
        -- the minimap: the dots are placed when you moved, not again while you stand still (1.4.84)
        do
            local realMini, realC2, realCVar, sets, on = Minimap, C_Minimap, GetCVar, 0, 0
            WorldMapFrame = nil
            GetCVar = function() return "0" end
            Minimap = { GetWidth = function() return 200 end }
            C_Minimap = { GetViewRadius = function() return 200 end }
            local function piece() local d = {}; return setmetatable(d, { __index = function(_, k) return function()
                if k == "SetPoint" then sets = sets + 1 elseif k == "Show" and not rawget(d, "on") then d.on = true; on = on + 1 elseif k == "Hide" and rawget(d, "on") then d.on = false; on = on - 1 end end end }) end
            CreateFrame = function() return { SetAllPoints = function() end, EnableMouse = function() end, CreateTexture = piece, CreateMaskTexture = piece } end
            local function drawn(x) here.wx = x; at(x, 0); sets = 0; T.draw(stop, here); return sets > 0 and "placed" or "left" end
            local row = { drawn(0), drawn(0), drawn(10), drawn(10), tostring(on > 4) }
            T.draw(); row[#row + 1] = on; row[#row + 1] = drawn(10)
            out[#out + 1] = table.concat(row, " ")
            T.draw(); Minimap, C_Minimap, GetCVar = realMini, realC2, realCVar
        end
        CreateFrame, WorldMapFrame, C_Map, CreateVector2D = realFrame, realMap, realC, realV
    end
    local u, v = T.onMinimap(10, 0, 10, 0); out[#out + 1] = ("%.0f,%.0f"):format(u, v)      -- north is up
    u, v = T.onMinimap(0, 10, 10, 0); out[#out + 1] = ("%.0f,%.0f"):format(u, v)            -- west is left
    T.forget()
    UF.Paths, GetTime, InCombatLockdown, UF.DB().qarrow = saved[1], saved[2], saved[3], saved[4]
    return table.concat(out, " | ")
end""")()
assert str(r) == ("straight | 0:220 | 0:124 | 90:117 | 90:28up | 7.2 | again 1 | straight | 20nilnilnil | straight | "
                  "28 yd, above you | 28 yd, below you | 28 yd | map true true 500,-250 | gone 0 | true | placed left placed left true 0 placed | 0,1 | -1,0"), r
print("Quest trail: follows the way, stops at corners, says above and below, puts the floor right, searches again when you leave it, its dots lie over the explored map: OK")

# The leveling guide in a made-up land of two zones; tools/test_leveling.py plays it from 1 to 60 on the real data
r = L("""function()
    local UF = UbermocForever
    local V, G, D = UF.Leveling, UF.QuestGuide, UF.QuestData
    local out, log, done = {}, {}, {}
    local saved = { C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, D.Q, D.N, D.Z, D.E, UnitLevel, UnitRace, UnitClass, UnitFactionGroup, UF.DB().leveling, UF.DB().levelingChars }
    UF.DB().leveling, UF.DB().levelingChars = nil, nil
    local level = 5
    UnitLevel = function() return level end
    UnitRace = function() return "Human", "Human", 1 end
    UnitClass = function() return "Mage", "MAGE", 8 end
    UnitFactionGroup = function() return "Alliance" end
    CreateVector2D = function(x, y) return { x = x, y = y } end
    -- zone 1 (map 100) and zone 2 (map 200), 5000 yards south of it; 1000 yards wide
    local me = { map = 100, x = 0.5, y = 0.5 }
    C_Map = { GetWorldPosFromMapPos = function(m, v) return 1, { x = (1 - v.y) * 1000 - (m == 200 and 5000 or 0), y = (1 - v.x) * 1000 } end,
        GetBestMapForUnit = function() return me.map end, GetPlayerMapPosition = function() return { x = me.x, y = me.y } end, GetMapInfo = function(m) return { name = m == 100 and "Meadow" or "Hills" } end }
    C_SuperTrack = { GetSuperTrackedQuestID = function() return 0 end }
    C_QuestLog = { GetNumQuestLogEntries = function() return #log end, GetInfo = function(i) return log[i] end, ReadyForTurnIn = function(id) for _, q in ipairs(log) do if q.questID == id then return q.ready end end end,
        IsComplete = function() return false end, IsQuestFlaggedCompleted = function(id) return done[id] end, IsOnQuest = function(id) for _, q in ipairs(log) do if q.questID == id then return true end end end }
    D.Z, D.E = { [1] = 100, [2] = 200, [3] = 300 }, { [3] = { 1, 50, 50 } }
    D.N = { [1] = { n = "Giver", s = "1:500,480" }, [2] = { n = "Wolf", s = "1:500,900" }, [3] = { n = "Hill giver", s = "2:500,500" }, [4] = { n = "Bear", s = "1:500,300" }, [5] = { n = "Ghost" } }
    D.Q = { [11] = { n = "Wolves", l = 5, r = 1, s = { { 1 } }, f = { { 1 } }, c = { 2 }, z = 1 }, [12] = { n = "Bears", l = 6, r = 1, s = { { 1 } }, f = { { 1 } }, c = { 4 }, z = 1 },
        [13] = { n = "Lost ghost", l = 5, r = 1, s = { { 1 } }, f = { { 5 } }, c = { 2 }, z = 1 },            -- nobody knows where to hand it in
        [14] = { n = "Dark cave", l = 5, r = 1, s = { { 1 } }, f = { { 1 } }, c = { 2 }, z = 3 },             -- a dungeon's
        [15] = { n = "Too hard", l = 9, r = 1, s = { { 1 } }, f = { { 1 } }, c = { 2 }, z = 1 } }
    for i = 21, 30 do D.Q[i] = { n = "Hill " .. i, l = 12, r = 10, s = { { 3 } }, f = { { 3 } }, c = { 4 }, z = 2 } end
    local function look() G.invalidate(); G.invalidateAvailable(); G.again(); V.forget(); local a = G.aim(); return a and (a.mode .. " " .. a.point.label .. " / " .. tostring(a.title)) or "nothing" end
    out[#out + 1] = look()
    log[1] = { questID = 11, suggestedGroup = 0 }; out[#out + 1] = look()                                -- the other quest of the same man first
    log[2] = { questID = 12, suggestedGroup = 0 }; out[#out + 1] = look()                                -- then the nearer of the two
    log[2].ready = true; me.y = 0.3; out[#out + 1] = look()                                               -- the bears are done: the wolves are 600 yards the other way, past the man
    me.y = 0.48; out[#out + 1] = look()
    local a = G.aim(); out[#out + 1] = tostring(G.showing(a) == a.point)                                    -- you stand at him: he stays the stop
    done[12] = true; table.remove(log, 2); log[1].suggestedGroup = 3; out[#out + 1] = (look():gsub(" .*", ""))    -- a group quest is not the guide's
    log = {}; done[11] = true; level = 12; out[#out + 1] = look()                                         -- nothing left here: the hills
    out[#out + 1] = (V.routeText():gsub("\\n.*", ""))
    V.skipZone(); out[#out + 1] = (look():gsub(" .*", "")) .. V.skipped() .. V.zoneText(); V.unskip()
    look(); local before = G.aim().point.quest; V.skipStep(); local after = G.aim(); out[#out + 1] = tostring(after.point.quest ~= before) .. V.skipped(); V.unskip()
    level = 60; out[#out + 1] = (look():gsub(" .*", "")); level = 12
    -- the line in the list on the world map names the quest, and the next one after each press; also while the arrow follows a focused quest
    look()
    do
        local cfg = UF.DB().qarrow; UF.DB().qarrow = nil
        local function skip()
            local m = menuOf(UF.MapMenu.entries)
            for _, s in ipairs(m.text) do if s:find("^Skip quest: ") then return s:sub(13), m.run[s] end end
            return "None"
        end
        local names = {}
        for _ = 1, 3 do local n, run = skip(); names[#names + 1] = n; run() end
        local m = menuOf(UF.MapMenu.entries)
        out[#out + 1] = table.concat(names, ">") .. ">" .. (skip()) .. " " .. tostring(m.run["Bring back what I skipped (3)"] ~= nil) .. #menuOf(UF.MapMenu.steps).text .. #menuOf(UF.MapMenu.route).text .. #menuOf(UF.MapMenu.zones).text
        local aim = G.aim
        G.aim = function() return { mode = "focused", point = { quest = 99, label = "Mine" } } end
        out[#out + 1] = V.next().name .. tostring(V.next().arrow); G.aim = aim
        for i = 21, 30 do V.skipStep(i) end          -- nothing left: the arrow does not go back to a skipped one
        look(); out[#out + 1] = (skip()) .. V.skipped()
        log = { { questID = 30, suggestedGroup = 0 } }; out[#out + 1] = look(); log = {}
        V.unskip(); UF.DB().qarrow = cfg
    end
    V.toggle(); out[#out + 1] = (look():gsub(" .*", "")) .. V.stepsText(); V.toggle()
    C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, D.Q, D.N, D.Z, D.E = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8]
    UnitLevel, UnitRace, UnitClass, UnitFactionGroup = saved[9], saved[10], saved[11], saved[12]
    UF.DB().leveling, UF.DB().levelingChars = saved[13], saved[14]
    G.invalidate(); G.invalidateAvailable(); G.again(); V.forget()
    return table.concat(out, " | ")
end""")()
assert str(r) == ("guide Pick up: Wolves (Giver, level 5) / Meadow, level 5 | guide Pick up: Bears (Giver, level 6) / Meadow, level 5 | guide Bears: Bear / Meadow, level 5 | guide Turn in: Bears (Giver) / Meadow, level 5 | guide Turn in: Bears (Giver) / Meadow, level 5 | true | nearest | guide Pick up: Too hard (Giver, level 9) / Hills, level 12 | 12 to 13: Hills | guide1Meadow | true1 | nothing | Too hard>Hill 21>Hill 22>Hill 23 true723 | Hill 23false | None11 | nothing | pickupThe leveling guide is off."), r
print("Leveling guide: picks up what is there, does the nearest, hands in, leaves out what is too hard, for a group, a dungeon or nowhere, goes to the next zone, skips: OK")

# Grinding spots (Grind.lua, GrindSpots.lua): every level of both sides gets a full list of spots it can use, near ones first
r = L("""function()
    local UF = UbermocForever
    local V, G = UF.Grind, UF.QuestGuide
    local saved = { UnitLevel, UnitRace, UnitFactionGroup, C_Map, CreateVector2D, G.here, G.world, UF.FlightPaths.goTo }
    local level, side, race, out = 24, "Horde", 5, {}
    UnitLevel = function() return level end
    UnitRace = function() return "Undead", "Scourge", race end
    UnitFactionGroup = function() return side end
    C_Map = { GetMapInfo = function(m) return { name = "Zone " .. m } end }
    G.here = function() return nil end
    local thin, wrong = 0, 0
    for _, f in ipairs({ "Horde", "Alliance" }) do
        side = f
        for l = 1, 60 do
            level = l
            local list = V.list()
            if #list < 4 then thin = thin + 1 end
            for _, s in ipairs(list) do if (s[8] and s[8] ~= f:sub(1, 1)) or s[1] == V.ISLE or (l >= 5 and s[4] > l + 1) then wrong = wrong + 1 end end
        end
    end
    out[#out + 1] = thin .. "/" .. wrong
    race, level = 95, 6; local isle = 0; for _, s in ipairs(V.list()) do if s[1] == V.ISLE then isle = isle + 1 end end; out[#out + 1] = tostring(isle > 0)
    race, level, side = 5, 24, "Horde"
    -- standing in Hillsbrad: its own spots come first, those across the sea last
    G.here = function() return { map = 1424, cont = 0, wx = 0, wy = 0 } end
    G.world = function(m) if m == 1424 then return 0, 100, 100 elseif m >= 1415 and m <= 1437 then return 0, 5000, 0 end return 1, 0, 0 end
    local list = V.list(); out[#out + 1] = tostring(list[1][1] == 1424) .. #list
    -- every spot names its area and one to six mobs, each with its own levels inside the spot's
    local bad = 0
    for _, s in ipairs(UF.GRIND) do
        if 64 + #s[7] * 17 + select(2, V.remarks(s):gsub("\\n", "")) * 13 + 13 > 216 - 3 then bad = bad + 1 end      -- it fits under the map
        if type(s[6]) ~= "string" or s[6] == "" or #s[7] < 1 or #s[7] > 6 then bad = bad + 1 end
        for _, m in ipairs(s[7]) do if m[2] > m[3] or m[2] < s[4] or m[3] > s[5] then bad = bad + 1 end end
    end
    out[#out + 1] = bad
    -- the window, with the controller: the first card is highlighted, down shows the next spot's mobs, A sets the waypoint, the bumper changes the level, B closes it
    local tiles = 0
    C_Map.GetMapArtLayers = function() return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end
    C_Map.GetMapArtLayerTextures = function() local t = {} for i = 1, 12 do t[i] = i end return t end
    local went = {}
    UF.FlightPaths.goTo = function(n) went[#went + 1] = n; return true end
    local before = UF.Nav.Count()
    V.open()
    local win, cards, detail = V._parts()
    local top = UF.Nav._stack[#UF.Nav._stack].map
    -- first the two best dungeons with your quests there, then the spots
    out[#out + 1] = tostring(UF.Nav.focus == cards[1]) .. #detail.map.tiles .. tostring(detail.title:GetText() == cards[1].spot[6])
    out[#out + 1] = cards[1].area:GetText() .. ", " .. cards[1].mobs:GetText() .. ", " .. detail.zone:GetText() .. ", " .. detail.mobs[1].name:GetText() .. ", " .. (detail.note:GetText():gsub("\\n", "/"))
    top.PADDDOWN(); out[#out + 1] = cards[2].area:GetText()
    top.PADDDOWN(); cards[2], cards[1] = cards[3], cards[2]
    out[#out + 1] = tostring(UF.Nav.focus == cards[2]) .. tostring(detail.mobs[1].name:GetText() == cards[2].spot[7][1][1]) .. tostring(cards[2].zone:GetText():find("^Zone ") ~= nil)
    top.PAD1()
    out[#out + 1] = #went .. tostring(went[1].map == cards[2].spot[1] and went[1].x < 1) .. tostring(cards[2].here:IsShown()) .. tostring(cards[1].here:IsShown())
    top.PADRSHOULDER(); out[#out + 1] = win.head:GetText()
    -- the dungeons: every level from 13 has one that is for that level, none in the other side's city, a quest you did no longer counts, and the words fit under the map
    local questLog = C_QuestLog
    local finished, none, off, long = {}, 0, 0, 0
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return finished[id] or false end }
    for _, f in ipairs({ "Horde", "Alliance" }) do
        side, race = f, f == "Horde" and 2 or 1
        for l = 1, 60 do
            level = l
            local best = V.dungeons()
            if (#best == 0) ~= (l < 13) then none = none + 1 end
            for _, e in ipairs(best) do
                if l < e.d[4] or l > e.d[5] or e.d.home ~= "N" and e.d.home ~= f:sub(1, 1) and (e.d[1] >= 1453 and e.d[1] <= 1458) then off = off + 1 end
                local lines = 0
                for line in (V.dungeonRemarks(e) .. "\\n"):gmatch("(.-)\\n") do lines = lines + math.max(1, math.ceil(#line / 58)) end
                if 64 + math.min(6, #e.quests) * 17 + lines * 12 > 556 - 100 - 200 - 6 then long = long + 1 end
            end
        end
    end
    out[#out + 1] = none .. "/" .. off .. "/" .. long
    level = 20; local e = V.dungeons()[1]; local was = #e.quests; for _, q in ipairs(UF.DUNGEON_QUESTS[e.d[7]]) do finished[q[1]] = true end
    out[#out + 1] = e.d[6] .. was .. ">" .. #V.quests(e.d, { level = 20, race = 1, class = 1 })
    C_QuestLog = questLog; race, level, side = 5, 24, "Horde"
    level = 60; for _ = 1, 50 do top.PADRSHOULDER() end; out[#out + 1] = win.head:GetText()
    local shot = V.remarks({ xp = 31100, fast = true })
    top.PAD2(); out[#out + 1] = tostring(win:IsShown()) .. (UF.Nav.Count() - before)
    UnitLevel, UnitRace, UnitFactionGroup, C_Map, CreateVector2D, G.here, G.world, UF.FlightPaths.goTo = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8]
    return table.concat(out, " | ") .. "@@" .. shot
end""")()
assert str(r).split("@@")[0] == ("0/0 | true | true7 | 0 | true12true | Shadowfang Keep, 3 quests for you, Zone 1421, for level 22 to 30, Deathstalkers in Shadowfang, "
    "3 quests for you. Take them before you go in: they are most of the experience./A popular pick for this level in Classic. | Excavation Site: Wetlands | "
    "truetruetrue | 1truetruefalse | Level 25 | 0/0/0 | The Deadmines6>0 | Level 60 | false0"), r
print("Best dungeons: one or two for every level from 13, with the quests left there, none in the other side's city: OK")
print("Grinding spots: a full list at every level for both sides, near ones first, the area and every mob's level, the window with the controller: map, waypoint, level, back: OK")

# The arrow in 3D: flat on level ground, its tip up where the way climbs and down where it drops
r = L("""function()
    local UF = UbermocForever
    local T, Q = UF.QuestTrail, UF.QuestArrow
    local out = {}
    local saved = UF.DB().qarrow
    UF.DB().qarrow = { on = true, px = 80, opacity = 50, place = {} }
    local function deg(v) return ("%d"):format(math.floor(math.deg(v) + 0.5)) end
    -- the slope of a trail: level, a stair 20 yards long and 12 up, a drop, no heights
    local p = { { x = 0, y = 0, z = 0 }, { x = 50, y = 0, z = 1 }, { x = 70, y = 0, z = 13 }, { x = 120, y = 0, z = 13 }, { x = 121, y = 0, z = 3 }, { x = 160, y = 0, z = 3 } }
    out[#out + 1] = deg(T.slope(p, 1, 0)) .. "," .. deg(T.slope(p, 1, 0.9)) .. "," .. deg(T.slope(p, 2, 0)) .. "," .. deg(T.slope(p, 3, 0.2)) .. "," .. deg(T.slope(p, 3, 0.9)) .. "," .. deg(T.slope(p, 5, 0.99))
    out[#out + 1] = tostring(T.slope({ { x = 0, y = 0 }, { x = 9, y = 0 } }, 1, 0))
    -- a gradual climb and its way down, one yard up in eight: hardly anything over the next yards, and still clearly tilted
    local g = { { x = 0, y = 0, z = 0 }, { x = 200, y = 0, z = 25 }, { x = 400, y = 0, z = 0 } }
    out[#out + 1] = tostring(math.deg(T.slope(g, 1, 0.3)) > 10) .. tostring(math.deg(T.slope(g, 2, 0.3)) < -10)
    -- on the screen: where the tip is, straight ahead and to the left, for level, up and down
    local function tip(turn, pitch) local x, y = Q.project(0, 1, 0, turn, pitch); return ("%d/%d"):format(math.floor(x * 100 + 0.5), math.floor(y * 100 + 0.5)) end
    for _, turn in ipairs({ 0, math.pi / 2 }) do out[#out + 1] = tip(turn, 0) .. " " .. tip(turn, Q.UP) .. " " .. tip(turn, Q.DOWN) end
    -- level and up cannot be mistaken for each other straight ahead: up is at least half as tall again
    local function tall(pitch) local _, y1 = Q.project(0, 1, 0, 0, pitch); local _, y2 = Q.project(0, -1, 0, 0, pitch); return y1 - y2 end
    out[#out + 1] = tostring(tall(Q.UP) > 1.5 * tall(0) and tall(Q.DOWN) < 0.7 * tall(0))
    -- never seen from its edge or from below: the corners of the picture keep their order round, whatever the turn, when it goes ahead
    local least = 9
    for _, pitch in ipairs({ Q.UP, 0, Q.DOWN }) do
        local x1, y1 = Q.project(-1, -1, 0, 0, pitch); local x2, y2 = Q.project(1, -1, 0, 0, pitch); local x3, y3 = Q.project(0, 1, 0, 0, pitch)
        least = math.min(least, (x2 - x1) * (y3 - y1) - (x3 - x1) * (y2 - y1))
    end
    out[#out + 1] = tostring(least > 0.3)
    -- drawn: every piece's four corners are set, only when something changed; off gives the flat picture back
    local f, sets = Q.frame(), 0
    f.solid, f.pitch, f.atPx = nil, nil, 80
    Q.showPicture(f, 0.5, 0.6)
    for _, c in ipairs(f.solid.cells) do rawset(c.art, "SetVertexOffset", function(_, i, x, y) assert(i >= 1 and i <= 4 and x == x and y == y); sets = sets + 1 end) end
    for i = 1, 40 do Q.showPicture(f, 0.5, 0.6) end
    out[#out + 1] = #f.solid.cells .. " " .. deg(f.pitch) .. " " .. tostring(f.solid:IsShown()) .. tostring(f.art:IsShown())
    sets = 0; Q.showPicture(f, 0.5, 0.6); local still = sets; Q.showPicture(f, 0.7, 0.6)
    out[#out + 1] = still .. " " .. sets
    Q.showPicture(f, nil); out[#out + 1] = tostring(f.solid:IsShown()) .. tostring(f.art:IsShown())
    Q.toggleSolid(); Q.showPicture(f, 0.5, 0.6); out[#out + 1] = tostring(f.solid:IsShown()) .. tostring(f.art:IsShown())
    UF.DB().qarrow = saved
    return table.concat(out, " | ")
end""")()
assert str(r) == ("0,26,40,0,-44,0 | nil | truetrue | 0/40 0/90 0/15 | -100/0 -83/70 -88/-27 | true | true | 64 34 truefalse | 0 256 | falsefalse | falsetrue"), r
print("Quest arrow in 3D: flat on level ground, up where the way climbs and down where it drops, redrawn only when it changes, and off is the flat arrow: OK")

# Quest guide: the addon's own data (QuestData.lua, built from QuestieDB's Forever data) is loaded and readable
r = L("""function()
    local D = UbermocForever.QuestData
    local q = D.Q[783]
    return tostring(q and q.n) .. "|" .. tostring(q and q.s[1][1]) .. "|" .. tostring(D.Z[12]) .. "|" .. tostring(D.N[823] and D.N[823].n)
end""")()
assert str(r) == "A Threat Within|823|1429|Deputy Willem", r
print("Quest guide: the generated quest data loads (quest 783, its giver, Elwynn Forest's map): OK")

# Quest guide: race masks (QuestieDB encoding, Skyborne bits 32/33), what suits your level, what a quest needs, nearest, bearing, the trail, the aim
r = L("""function()
    local G = UbermocForever.QuestGuide
    local out = {}
    -- race bits
    out[#out + 1] = tostring(G.hasBit(1, G.raceBit(1))) .. tostring(G.hasBit(2^32, G.raceBit(95))) .. tostring(G.hasBit(2^32, G.raceBit(1))) .. tostring(G.hasBit(nil, 5))
    -- a small world: one continent, world x north = (1 - y) * 1000, world y west = (1 - x) * 1000 on map 100 (zone 10)
    local saved = { UbermocForever.QuestData, C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, UnitLevel, UnitRace, UnitClass, UnitFactionGroup, UnitQuestTrivialLevelRange }
    CreateVector2D = function(x, y) return { x = x, y = y } end
    local px, py = 0.5, 0.5
    C_Map = {
        GetWorldPosFromMapPos = function(map, v) if map ~= 100 then return nil end return 1, { x = (1 - v.y) * 1000, y = (1 - v.x) * 1000 } end,
        GetBestMapForUnit = function() return 100 end,
        GetPlayerMapPosition = function() return { x = px, y = py } end,
        GetMapInfo = function(m) return { name = "Testland" } end,
    }
    UnitLevel = function() return 10 end
    UnitRace = function() return "Human", "Human", 1 end
    UnitClass = function() return "Warrior", "WARRIOR", 1 end
    UnitFactionGroup = function() return "Alliance" end
    UnitQuestTrivialLevelRange = nil
    UbermocForever.QuestData = {
        Z = { [10] = 100 }, E = {},
        Q = {
            [1] = { n = "Wolves", l = 10, r = 8, s = { { 50 } }, f = { { 50 } }, c = { 60 }, o = {}, i = { 70 }, k = {}, z = 10 },
            [2] = { n = "Far errand", l = 10, r = 8, s = { { 50 } }, f = { { 51 } }, c = {}, o = {}, i = {}, k = {}, z = 10 },
            [3] = { n = "Too high", l = 20, r = 18, s = { { 50 } }, f = { { 50 } }, c = {}, o = {}, i = {}, k = {}, z = 10 },
            [4] = { n = "Needs 1 done", l = 10, r = 8, s = { { 50 } }, f = { { 50 } }, c = {}, o = {}, i = {}, k = {}, ps = { 1 }, z = 10 },
            [5] = { n = "Horde only", l = 10, r = 8, ra = 2, s = { { 52 } }, f = { { 52 } }, c = {}, o = {}, i = {}, k = {}, z = 10 },
            [6] = { n = "From an item", l = 10, r = 8, s = { nil, nil, { 9 } }, f = { { 50 } }, c = {}, o = {}, i = {}, k = {}, z = 10 },
        },
        N = {
            [50] = { n = "Giver", s = { [10] = { { 50, 40 } } }, fr = "A" },        -- 100 yd north of the player
            [51] = { n = "Far giver", s = { [10] = { { 50, 10 } } }, fr = "A" },    -- 400 yd north
            [52] = { n = "Horde giver", s = { [10] = { { 60, 50 } } }, fr = "H" },
            [60] = { n = "Wolf", s = { [10] = { { 40, 50 }, { 90, 90 } } } },       -- the near one is 100 yd west
            [61] = { n = "Rat", s = { [10] = { { 50, 52 } } } },
        },
        O = {}, I = { [70] = { n = "Pelt", d = { 61 } } },
    }
    local me = G.player()
    local isDone = function(id) return false end
    local isOn = function(id) return false end
    local names = {}
    for id = 1, 6 do if G.suits(UbermocForever.QuestData.Q[id], id, me, isDone, isOn) then names[#names + 1] = id end end
    out[#out + 1] = table.concat(names, " ")
    -- what quest 1 needs: wolves only once the pelts are done; the turn-in once complete
    local t = G.targetsFor(1, false, { monster = 1 }, me)
    out[#out + 1] = #t .. ":" .. t[1].label
    t = G.targetsFor(1, false, { item = 1 }, me)
    out[#out + 1] = #t .. ":" .. t[1].label
    t = G.targetsFor(1, true, nil, me)
    out[#out + 1] = #t .. ":" .. t[1].label
    -- nearest and bearing: the near wolf is 100 yd west of the player, so the bearing is a quarter turn counter-clockwise
    local here = G.here()
    local pt, yards, bearing = G.nearest(here, G.targetsFor(1, false, { monster = 1 }, me))
    out[#out + 1] = string.format("%.0f,%.2f", yards, bearing)
    -- the aim: with quests 1 and 2 in the log, the nearest stop first; the focused quest wins over nearer ones
    C_QuestLog = {
        GetNumQuestLogEntries = function() return 2 end,
        GetInfo = function(i) return { questID = i } end,
        GetQuestObjectives = function(id) if id == 1 then return { { type = "monster", finished = false } } end return {} end,
        ReadyForTurnIn = function(id) return id == 2 end,
        IsQuestFlaggedCompleted = function() return false end, IsOnQuest = function(id) return id == 1 or id == 2 end,
    }
    G.invalidate(); G.invalidateAvailable()
    local a = G.aim()
    out[#out + 1] = a.mode .. ":" .. a.point.label .. ":" .. #a.trail
    C_SuperTrack = { GetSuperTrackedQuestID = function() return 2 end }
    G.invalidate()
    a = G.aim()
    out[#out + 1] = a.mode .. ":" .. a.point.label
    -- an empty log: the nearest quest you can pick up
    C_SuperTrack = nil
    C_QuestLog.GetNumQuestLogEntries = function() return 0 end
    C_QuestLog.IsOnQuest = function() return false end
    G.invalidate(); G.invalidateAvailable()
    a = G.aim()
    out[#out + 1] = a.mode .. ":" .. a.point.label
    out[#out + 1] = tostring(G.zones(me)[1].count)
    UbermocForever.QuestData, C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, UnitLevel, UnitRace, UnitClass, UnitFactionGroup, UnitQuestTrivialLevelRange =
        saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8], saved[9], saved[10]
    G.invalidate(); G.invalidateAvailable()
    return table.concat(out, "|")
end""")()
parts = str(r).split("|")
assert parts[0] == "truetruefalsetrue", parts
assert parts[1] == "1 2", parts                                  # too high, needs a prerequisite, Horde only, item-started: left out
assert parts[2] == "2:Wolves: Wolf", parts                      # both wolf spawns
assert parts[3] == "1:Wolves: Pelt from Rat", parts             # the pelt comes from rats
assert parts[4] == "1:Turn in: Wolves (Giver)", parts
assert parts[5] == "100,1.57", parts                            # 100 yd, pi/2 (west)
assert parts[6].startswith("nearest:") and parts[6].endswith(":2"), parts  # nearest first, two stops on the trail
assert parts[7] == "focused:Turn in: Far errand (Far giver)", parts
assert parts[8].startswith("pickup:Pick up: "), parts
assert parts[9] == "2", parts                                   # two suitable quests start in Testland
print("Quest guide: race masks, what suits your level, what each quest needs, nearest and bearing, the trail, focused first, pick-ups for an empty log: OK")

# Quest guide: spawns are kept packed in the data and unpacked once, on first use (memory: 24 MB -> 11 MB in Lua 5.1)
r = L("""function()
    local G = UbermocForever.QuestGuide
    local e = { s = "12:482,429 500,-10|40:-10,-10" }
    local s = G.spawns(e)
    local again = G.spawns(e)
    local real = UbermocForever.QuestData.N[823]
    return string.format("%s,%s|%s,%s|%s|%s|%s", s[12][1][1], s[12][1][2], s[12][2][1], s[12][2][2], tostring(s[40][1][1]), tostring(again == s), type(real.s) .. ":" .. #G.spawns(real)[12])
end""")()
assert str(r) == "48.2,42.9|50.0,-1.0|-1.0|true|string:1", r
print("Quest guide: packed spawns unpack to zone, x, y (and -1,-1 for instances), once per creature: OK")

# Controller kinds: the makers are told apart before the words "wireless controller" (an Xbox pad over Bluetooth is "Xbox Wireless Controller")
c = lambda name, vendor=None, product=None: UF.classify(name, vendor, product)
assert c("Xbox Wireless Controller", 1118) == "xbox" and c("Xbox Wireless Controller") == "xbox", "an Xbox pad must not be read as a PlayStation"
assert c("Wireless Controller", 1118) == "xbox" and c("Wireless Controller", 1406) == "switch", "the maker's number wins over the words"
assert c("Wireless Controller", 1356, 1476) == "ps5" and c("Wireless Controller") == "ps5" and c("DualSense Wireless Controller", 1356) == "ps5"
assert c("PLAYSTATION(R)3 Controller", 1356, 616) == "ps3" and c("Pro Controller", 1406) == "switch"
assert c("evdev Controller (XBOX 360 For Windows)", 10462) == "steam" and c("Steam Virtual Gamepad") == "steam" and c("Something else") is None
print("Controller kinds: Xbox, PlayStation, Nintendo and Steam pads told apart by maker first: OK")

# Quest guide: a finished kill is no target any more, and what the arrow shows is one place (words, yards and direction)
r = L("""function()
    local G = UbermocForever.QuestGuide
    local out = {}
    local saved = { UbermocForever.QuestData, C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, UnitFactionGroup }
    CreateVector2D = function(x, y) return { x = x, y = y } end
    UnitFactionGroup = function() return "Alliance" end
    local px, py = 0.5, 0.5
    C_Map = {
        GetWorldPosFromMapPos = function(map, v) return 1, { x = (1 - v.y) * 1000, y = (1 - v.x) * 1000 } end,
        GetBestMapForUnit = function() return 100 end,
        GetPlayerMapPosition = function() return { x = px, y = py } end,
    }
    local function at(x, y) return { [10] = { { x, y } } } end
    UbermocForever.QuestData = { Z = { [10] = 100 }, E = {}, O = {},
        Q = { [1] = { n = "Militia", c = { 60, 61 }, i = { 70, 71 } }, [2] = { n = "Errand", c = { 62 } }, [3] = { n = "Near", c = { 63 } } },
        N = { [60] = { n = "Trapper", s = at(50, 49) }, [61] = { n = "Smuggler", s = at(50, 30) }, [62] = { n = "Rat", s = at(80, 49) }, [63] = { n = "Bat", s = at(50, 52) } },
        I = { [70] = { n = "Pelt", d = { 62 } }, [71] = { n = "Fang", d = { 63 } } } }
    local objs = { [1] = { { type = "monster", finished = true, text = "Trapper slain: 10/10" }, { type = "monster", finished = false, text = "Smuggler slain: 2/10" } },
                   [2] = { { type = "monster", finished = false, text = "Rat slain: 0/5" } }, [3] = { { type = "monster", finished = false, text = "Bat slain: 0/5" } } }
    local log = { 1 }
    C_QuestLog = { GetNumQuestLogEntries = function() return #log end, GetInfo = function(i) return { questID = log[i] } end,
                   GetQuestObjectives = function(id) return objs[id] end, IsComplete = function() return false end }
    local function labels(id) local s = {}; for _, p in ipairs(G.targetsFor(id, false, G.unfinishedTypes(id), {})) do s[#s + 1] = p.label end return table.concat(s, "+") end
    out[#out + 1] = labels(1)                                                         -- the finished kind is left out
    objs[1][1].text, objs[1][2].text = "Fallen tot: 10/10", "Schmuggler tot: 2/10"     -- texts that name nothing in the data: both kept
    out[#out + 1] = labels(1)
    objs[1] = { { type = "item", finished = true, text = "Pelt: 5/5" }, { type = "item", finished = false, text = "Fang: 0/5" } }
    out[#out + 1] = labels(1)
    out[#out + 1] = tostring(G.finished({ texts = { monster = { done = { "kobold worker slain: 5/5" }, open = { "kobold slain: 1/5" } } } }, "monster", "Kobold"))
        .. tostring(G.finished({ texts = { monster = { done = { "kobold worker slain: 5/5" }, open = { "kobold slain: 1/5" } } } }, "monster", "Kobold Worker"))
    -- the arrow: 10 yards from the Trapper, so the next stop is shown with its own yards and bearing
    objs[1] = { { type = "monster", finished = false, text = "Trapper slain: 1/10" } }
    UbermocForever.QuestData.Q[1].c = { 60 }
    log = { 1, 2 }
    G.invalidate()
    local a = G.search()
    local stop, yards, bearing = G.showing(a)
    out[#out + 1] = string.format("%s,%.0f,%.0f", stop.label, yards, bearing * 180 / math.pi)
    py = 0.7
    a = G.search()
    stop, yards = G.showing(a)
    out[#out + 1] = string.format("%s,%.0f", stop.label, yards)                        -- far from it: the first stop itself
    -- a focused quest starts the trail, and the nearest other stop (nearer than the focus) comes next instead of being skipped
    py = 0.5; log = { 1, 2, 3 }
    C_SuperTrack = { GetSuperTrackedQuestID = function() return 2 end }
    G.invalidate()
    a = G.search()
    out[#out + 1] = a.mode .. ":" .. #a.trail .. a.trail[1].label .. "," .. a.trail[2].label .. "," .. a.trail[3].label
    -- a focused quest 10 yards away stays the stop, for a kill and for its turn-in; and so does a turn-in that is only the nearest thing
    do
        local complete, q1 = C_QuestLog.IsComplete, UbermocForever.QuestData.Q[1]
        local first = q1.f
        C_SuperTrack = { GetSuperTrackedQuestID = function() return 1 end }
        local function near() G.invalidate(); local a = G.search(); local s, y = G.showing(a); return ("%s:%s:%.0f:%d"):format(a.mode, s.label, y, #a.trail) end
        local stay = { near() }
        UbermocForever.QuestData.N[67] = { n = "Smith", s = at(50, 49) }; q1.f = { { 67 } }
        C_QuestLog.IsComplete = function(id) return id == 1 end
        stay[2] = near(); C_SuperTrack = nil; stay[3] = near()
        q1.f, C_QuestLog.IsComplete = first, complete
        out.stay = table.concat(stay, "/")
    end
    -- something to pick up or to use, 10 yards away: it stays the stop until its objective is finished, then the next quest comes
    C_SuperTrack = nil
    log = { 1, 2 }
    UbermocForever.QuestData.N[64] = { n = "Cow", s = at(50, 49) }
    UbermocForever.QuestData.I[72] = { n = "Milk", d = { 64 } }
    UbermocForever.QuestData.O[80] = { n = "Lever", s = at(50, 49) }
    UbermocForever.QuestData.Q[1] = { n = "Treats", i = { 72 }, o = { 80 } }
    local function shown() G.invalidate(); local s, y = G.showing(G.search()); return string.format("%s,%.0f", s.label, y) end
    objs[1] = { { type = "item", finished = false, text = "Milk: 0/1" }, { type = "object", finished = true, text = "Lever: 1/1" } }
    out[#out + 1] = shown()
    objs[1] = { { type = "item", finished = true, text = "Milk: 1/1" }, { type = "object", finished = false, text = "Lever: 0/1" } }
    out[#out + 1] = shown()
    objs[1][2].finished = true
    out[#out + 1] = shown()
    -- only what is ready to turn in, or only what is still to finish: also past a focused quest of the other kind, and nothing else when there is none
    do
        local db, complete = UbermocForever.DB(), C_QuestLog.IsComplete
        local was, finished = db.arrowOnly, { [1] = true }
        db.arrowOnly = nil
        UbermocForever.QuestData.N[65] = { n = "Mayor", s = at(50, 90) }
        UbermocForever.QuestData.Q[1].f = { { 65 } }
        C_QuestLog.IsComplete = function(id) return finished[id] end
        local function look() G.invalidate(); G.again(); local a, why = G.search(); return a and (a.mode .. ":" .. (G.showing(a)).label .. #a.trail) or why end
        out[#out + 1] = G.onlyName() .. "=" .. look()
        nextOnly(1); out[#out + 1] = G.onlyName() .. "=" .. look()
        nextOnly(1); out[#out + 1] = G.onlyName() .. "=" .. look()
        C_SuperTrack = { GetSuperTrackedQuestID = function() return 2 end }; out[#out + 1] = look()
        C_SuperTrack = { GetSuperTrackedQuestID = function() return 1 end }; out[#out + 1] = look()
        -- the focused quest's turn-in is further away than another one: the closest first, and the focused one after that is handed in
        finished[2] = true; UbermocForever.QuestData.N[66] = { n = "Clerk", s = at(50, 52) }; UbermocForever.QuestData.Q[2].f = { { 66 } }
        out[#out + 1] = look()
        -- focused by you, it comes first, then the closest; not when the game did it on accepting a quest, and not after another focus or none
        do
            local UF, clock, now = UbermocForever, GetTime, 50
            local picks = UF.DB().arrowPick
            GetTime = function() return now end
            UF.DB().arrowPick = nil
            G.onFocus(1); assert(look() == "focused:Turn in: Treats (Mayor)2", look())
            assert(G.search().trail[2].label == "Turn in: Errand (Clerk)")
            now = 60; G.onAutoFocus(1); assert(G.picked() and look():find("^focused"))          -- it was yours before
            G.onFocus(1); G.onAutoFocus(1); assert(not G.picked() and look() == "turnins:Turn in: Errand (Clerk)2")
            G.onFocus(2); assert(not G.picked())                                                 -- the game has another one focused by now
            G.onFocus(1); G.onFocus(0); assert(not G.picked() and look() == "turnins:Turn in: Errand (Clerk)2")
            G.onFocus(1); finished[1], objs[1][2].finished = false, false; assert(look():find("^focused:Treats"), look())      -- also one that is not ready yet
            finished[1], objs[1][2].finished = true, true; UF.DB().arrowPick, GetTime = picks, clock
        end
        log = { 1 }; out[#out + 1] = look(); log = { 1, 2 }; finished[2] = nil; C_SuperTrack = nil
        finished[1] = false; objs[1][2].finished = false; out[#out + 1] = look()
        finished[1], finished[2] = true, true; UbermocForever.QuestData.Q[2].f = { { 65 } }; nextOnly(-1); out[#out + 1] = look()
        nextOnly(-1); out[#out + 1] = G.onlyName()
        -- the lowest level first, though it is further away; by the quest log's level where it gives one
        UbermocForever.QuestData.Q[1].l, UbermocForever.QuestData.Q[2].l = 5, 9
        nextOnly(-1); out[#out + 1] = G.onlyName() .. "=" .. look()
        nextOnly(-1); finished[1], finished[2] = nil, nil; UbermocForever.QuestData.N[64].s = at(50, 90); out[#out + 1] = G.onlyName() .. "=" .. look()
        local info = C_QuestLog.GetInfo
        C_QuestLog.GetLogIndexForQuestID = function(id) return id end
        C_QuestLog.GetInfo = function(i) return { questID = log[i], level = i == 1 and 12 or 9 } end
        out[#out + 1] = look(); C_QuestLog.GetInfo = info
        db.arrowOnly, C_QuestLog.IsComplete = was, complete
    end
    UbermocForever.QuestData, C_Map, CreateVector2D, C_QuestLog, C_SuperTrack, UnitFactionGroup = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6]
    G.invalidate(); G.invalidateAvailable()
    return table.concat(out, "|") .. "|" .. out.stay
end""")()
parts = str(r).split("|")
stay = parts.pop()
assert stay == "focused:Militia: Trapper:10:3/focused:Turn in: Militia (Smith):10:3/guide:Turn in: Militia (Smith):10:3", stay
assert parts[0] == "Militia: Smuggler", parts
assert parts[1] == "Militia: Trapper+Militia: Smuggler", parts
assert parts[2] == "Militia: Fang from Bat", parts
assert parts[3] == "falsetrue", parts
assert parts[4] == "Errand: Rat,300,272", parts                  # 300 yd east (270), a touch north
assert parts[5] == "Militia: Trapper,210", parts
assert parts[6] in ("focused:3Errand: Rat,Militia: Trapper,Near: Bat", "focused:3Errand: Rat,Near: Bat,Militia: Trapper"), parts
assert parts[7] == "Treats: Milk from Cow,10" and parts[8] == "Treats: Lever,10", parts       # not the next quest 300 yards away
assert parts[9] == "Errand: Rat,300", parts
assert parts[10:] == ["Everything=guide:Errand: Rat2", "Quests to finish=nearest:Errand: Rat1", "Ready to turn in=turnins:Turn in: Treats (Mayor)1", "turnins:Turn in: Treats (Mayor)1",
    "turnins:Turn in: Treats (Mayor)1", "turnins:Turn in: Errand (Clerk)2", "turnins:Turn in: Treats (Mayor)1", "No quest is ready to turn in", "No quest left to finish", "Everything", "Turn in lowest level=turnins:Turn in: Treats (Mayor)2",
    "Finish lowest level=nearest:Treats: Lever2", "nearest:Errand: Rat2"], parts[10:]
print("Quest guide: only what is ready to turn in, or only what is still to finish, when you choose that: OK")
print("Quest guide: an item or a thing to use stays the stop until you have it: OK")
print("Quest guide: a finished kill or item is no target, the arrow's words, yards and direction are one stop, a focused quest starts the trail: OK")

# The rest of the 2026-12-22 audit
# 1. a game button bound on two layers shows on both, at its place in each
r = L("""function()
    local UF = UbermocForever
    local B = UF.GamepadBar
    local function mk(n)
        local b = { action = n, alpha = 1 }
        function b:GetNumPoints() return 1 end
        function b:GetPoint() return "CENTER", UIParent, "CENTER", 0, 0 end
        function b:SetPoint(p, rel, rp, x) self.x = x end
        function b:GetScale() return 1 end
        function b:GetWidth() return 45 end
        function b:GetHeight() return 45 end
        function b:GetParent() return UIParent end
        function b:GetAlpha() return self.alpha end
        function b:SetAlpha(v) self.alpha = v end
        function b:EnableMouse(v) self.mouse = v end
        for _, m in ipairs({ "SetScale", "SetSize", "ClearAllPoints", "SetFrameLevel", "SetIgnoreParentAlpha" }) do b[m] = function() end end
        return b
    end
    local names = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton" }
    for bar = 1, 4 do for n = 1, 12 do _G[names[bar] .. n] = mk((bar - 1) * 12 + n) end end
    MultiBarLeftButton1 = mk(99)
    local x = MultiBarLeftButton1
    local realTalk, realBind = UF.Cinematic.talking, GetBindingAction
    UF.Cinematic.talking = function() return false end
    -- on the plain layer and with both modifiers; on the plain layer three more buttons are left out, so its place differs
    GetBindingAction = function(k) return (k == "PADRSTICK" or k == "CTRL-SHIFT-PADRSTICK") and "MULTIACTIONBAR4BUTTON1" or "" end
    HasAction = function(a) return a ~= 1 end
    local shift, ctrl = false, false
    IsShiftKeyDown = function() return shift end; IsControlKeyDown = function() return ctrl end; IsAltKeyDown = function() return false end
    UbermocForeverDB.fade = nil
    UbermocForeverDB.gbar = { on = true, extras = true, hideEmpty = true }
    B.layout()
    local out = { x.alpha .. tostring(x.mouse) }
    local x1 = x.x
    shift = true; B.refresh(); out[#out + 1] = x.alpha .. tostring(x.mouse)
    ctrl = true; B.refresh(); out[#out + 1] = x.alpha .. tostring(x.mouse) .. tostring(x.x ~= x1)
    shift, ctrl = false, false; B.refresh(); out[#out + 1] = x.alpha .. tostring(x.x == x1)
    -- range: many changes, one redraw
    local n, real = 0, B.refresh
    for i = 1, 48 do B.setRange(i, false, true) end
    out[#out + 1] = tostring(B.rangeDirty); B.rangeDirty = nil
    for i = 1, 48 do B.setRange(i, false, true) end
    out[#out + 1] = tostring(B.rangeDirty)
    for i = 1, 48 do B.setRange(i, true, true) end
    B.rangeDirty = nil
    UbermocForeverDB.gbar.on = false; B.layout()
    for bar = 1, 4 do for i = 1, 12 do _G[names[bar] .. i] = nil end end
    MultiBarLeftButton1, HasAction, GetBindingAction, UF.Cinematic.talking = nil, nil, realBind, realTalk
    IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown = nil, nil, nil
    UbermocForeverDB.gbar = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "1true,0false,1truetrue,1true,true,nil", r
print("Gamepad layout: a button on two layers shows on both at its own place, range changes are drawn once: OK")
# 2. moving: a column is kept, and the bumpers count the tabs that show
r = L("""function()
    local G = UbermocForever.GameNav
    local function n(x, y, w, h) w, h = w or 36, h or 36; return { cx = x, cy = y, l = x - w / 2, r = x + w / 2, t = y + h / 2, b = y - h / 2 } end
    local out = {}
    local cur, steep, below = n(100, 200), n(142, 184), n(100, 75)
    out[#out + 1] = tostring(G.pick({ steep, below }, cur, "DOWN") == below)
    -- a wide row between, then back to the column the run started in
    local wide, left, right = n(160, 150, 200, 24), n(100, 100), n(220, 100)
    out[#out + 1] = tostring(G.pick({ wide, left, right }, cur, "DOWN", 100) == wide) .. tostring(G.pick({ cur, left, right }, wide, "DOWN", 100) == left)
        .. tostring(G.pick({ cur, left, right }, wide, "DOWN", 220) == right)
    -- something straight that way but far off does not beat what is right there; and a button off to the side can still be reached
    local far, close = n(100, -400), n(130, 130, 20, 20)
    out[#out + 1] = tostring(G.pick({ far, close }, cur, "DOWN") == close) .. tostring(G.pick({ steep }, n(60, 200), "DOWN") == steep)
    -- a row of tabs whose first is hidden: the open one is the first of those that show
    local function tab(shown) return { IsShown = function() return shown end, Click = function() end, GetTop = function() return 0 end } end
    _G.UbfTestWinTab1, _G.UbfTestWinTab2, _G.UbfTestWinTab3 = tab(false), tab(true), tab(true)
    local win = { numTabs = 3, selectedTab = 2, GetName = function() return "UbfTestWin" end, IsShown = function() return true end, GetChildren = function() end }
    local g = G.groupsFor(win)[1]
    out[#out + 1] = #g.buttons .. ":" .. g.cur
    return table.concat(out, ",")
end""")()
assert str(r) == "true,truetruetrue,truetrue,2:1", r
print("Navigation: up and down keep the column, far things do not win, hidden tabs are not counted: OK")
# 3. the waypoint, late names, vendor, combat log, pins, start-up errors, letting go of a part
r = L("""function()
    local UF = UbermocForever
    local G, F = UF.QuestGuide, UF.Fade
    local out = {}
    local saved = { C_Map, CreateVector2D, C_QuestLog, C_SuperTrack }
    CreateVector2D = function(x, y) return { x = x, y = y } end
    local way = { uiMapID = 100, position = { x = 0.5, y = 0.3 } }
    C_Map = {
        GetWorldPosFromMapPos = function(map, v) return 1, { x = (1 - v.y) * 1000, y = (1 - v.x) * 1000 } end,
        GetBestMapForUnit = function() return 100 end, GetPlayerMapPosition = function() return { x = 0.5, y = 0.5 } end,
        GetUserWaypoint = function() return way end,
    }
    C_QuestLog = { GetNumQuestLogEntries = function() return 0 end, GetInfo = function() end }
    C_SuperTrack = { GetSuperTrackedQuestID = function() return 0 end }
    G.invalidate()
    local a = G.aim(); out[#out + 1] = a.mode .. string.format("%.0f", a.yards)
    G.toggleWaypoint(); a = G.aim(); out[#out + 1] = a and a.mode or "nothing"
    G.toggleWaypoint(); way = nil; G.invalidate(); a = G.aim(); out[#out + 1] = a and a.mode or "nothing"
    C_Map, CreateVector2D, C_QuestLog, C_SuperTrack = saved[1], saved[2], saved[3], saved[4]
    G.invalidate(); G.invalidateAvailable()
    -- a part that was already at 100 % when its setting went is given back to its frame, whatever the clock says
    local stuck = 0
    for try = 1, 6 do
        local p = { ign = false, a = 1 }
        function p:SetAlpha(v) self.a = v end
        function p:IsIgnoringParentAlpha() return self.ign end
        function p:SetIgnoreParentAlpha(v) self.ign = v end
        UbfPart = p
        F.byKey.ubftest = { key = "ubftest", label = "t", frames = { "UbfPart" }, part = true }
        F.set("ubftest", "idle", 1)
        for i = 1, 10 do F._tick(0.1) end
        for i = 1, try do F._tick(0.1) end
        F.reset("ubftest")
        F._tick(0.1); F._tick(0.1)
        if p.ign then stuck = stuck + 1 end
        F.byKey.ubftest = nil
    end
    out[#out + 1] = "stuck" .. stuck
    -- a vendor closed again before the sale: no line in the chat
    local sold = 0
    MerchantFrame = { IsShown = function() return false end }
    C_MerchantFrame = { SellAllJunkItems = function() sold = sold + 1 end }
    __calls.chat = ""
    UF.Vendor.sell()
    out[#out + 1] = sold .. (__calls.chat == "" and "quiet" or "said")
    MerchantFrame, C_MerchantFrame = nil, nil
    out[#out + 1] = tostring(UF.Nameplates._frame.__events.UNIT_NAME_UPDATE)
    return table.concat(out, ",")
end""")()
assert str(r) == "waypoint200,guide,guide,stuck0,0quiet,true" or str(r) == "waypoint200,nothing,nothing,stuck0,0quiet,true", r
gn, fp, ch = (open(ADDON + "/" + f, encoding="utf-8").read() for f in ("GameNav.lua", "FlightPaths.lua", "Chat.lua"))
assert 'CreateFrame("Button", nil, canvas)' in fp and '"OnClick", onClick' in fp and "RegisterForClicks" in fp, "the map pins must be buttons"
assert "f ~= _G.ChatFrame2" in ch, "the combat log must not count as a message"
print("Waypoint first when no quest is focused, parts let go, a closed vendor says nothing, late names, map pins are buttons: OK")

# Edit Mode is never opened or closed by our own code (1.4.4: the game's raid frames then compare a secret color in tainted execution, CompactUnitFrame.lua:698).
r = L("""function()
    local UF = UbermocForever
    local Nav, B, G = UF.Nav, UF.GamepadBar, UF.GameNav
    local out, bound, shown = {}, {}, 0
    local saved = { SetOverrideBindingClick, SetOverrideBinding, ShowUIPanel, EditModeManagerFrame, InCombatLockdown, StaticPopup_Hide }
    SetOverrideBindingClick = function(_, _, key, name) bound[key] = name end
    SetOverrideBinding = function(_, _, key, command) bound[key] = "cmd " .. command end
    ShowUIPanel = function() shown = shown + 1 end
    StaticPopup_Hide = function() end
    InCombatLockdown = function() return false end
    local eb = _G[B.EDIT_BUTTON]
    out[#out + 1] = eb:GetAttribute("type") .. eb:GetAttribute("macrotext")
    -- A goes to the secure button only while its line has the highlight, in a window that asks for it, and not while a question is on top
    local function line(sec) local b = CreateFrame("Button", nil, UIParent); b.navSecure = sec; return b end
    local plain, edit = line(nil), line(B.EDIT_BUTTON)
    local e = Nav.Push({ PAD1 = function() end })
    e.focusPress = true
    Nav.SetFocus(plain); out[#out + 1] = bound.PAD1
    Nav.SetFocus(edit); out[#out + 1] = bound.PAD1
    local q = Nav.Push({ PAD1 = function() end }); out[#out + 1] = bound.PAD1
    Nav.Pop(q); out[#out + 1] = bound.PAD1
    Nav.SetFocus(plain); out[#out + 1] = bound.PAD1
    Nav.ClearFocus(); Nav.Pop(e)
    -- the question at the first login: Yes is the same button
    local dialog = {}
    StaticPopupDialogs.UBERMOCFOREVER_MOVEPARTS.OnShow(dialog); out[#out + 1] = bound.PAD1
    StaticPopupDialogs.UBERMOCFOREVER_MOVEPARTS.OnHide(dialog)
    out[#out + 1] = tostring(B.openEditMode()) .. shown
    -- the press closes our own window first, but only when the game would open Edit Mode
    local win, can, closed = UbermocForeverOptions, false, 0
    UbermocForeverOptions = { Hide = function() closed = closed + 1 end }
    EditModeManagerFrame = { CanEnterEditMode = function() return can end }
    eb.__scripts.PreClick(eb); can = true; eb.__scripts.PreClick(eb)
    UbermocForeverOptions = win
    out[#out + 1] = "closed" .. closed
    -- the mouse: the button lies over the line while the mouse is on it, and goes when the line moves or combat starts
    local at, placed, y = true, false, 10
    local row = { IsVisible = function() return true end, IsMouseMotionFocus = function() return at end, GetRect = function() return 5, y, 100, 20 end,
        GetEffectiveScale = function() return 1 end, GetFrameStrata = function() return "DIALOG" end, GetFrameLevel = function() return 3 end }
    local keep = { eb.SetPoint, eb.ClearAllPoints, eb.IsMouseOver, eb.GetEffectiveScale }
    eb.SetPoint = function() placed = true end; eb.ClearAllPoints = function() placed = false end
    eb.IsMouseOver = function() return at end; eb.GetEffectiveScale = function() return 1 end
    for f in pairs(B._watched) do B.watchEditMode(f, false) end      -- lines of the options window built by earlier cases
    B.watchEditMode(row, true)
    B._watchTick(); local a = placed
    y = 40; B._watchTick(); local b = placed
    B._watchTick(); at = false; B._watchTick()
    out[#out + 1] = tostring(a) .. tostring(b) .. tostring(placed)
    B.watchEditMode(row, false)
    eb.SetPoint, eb.ClearAllPoints, eb.IsMouseOver, eb.GetEffectiveScale = keep[1], keep[2], keep[3], keep[4]
    -- B in Edit Mode is the game's Esc
    G.escB = true; local _, s = G.entryMaps(); out[#out + 1] = tostring(s.PAD2.command)
    G.escB = false; _, s = G.entryMaps(); out[#out + 1] = tostring(s.PAD2.command) .. s.PAD2[1]
    SetOverrideBindingClick, SetOverrideBinding, ShowUIPanel, EditModeManagerFrame, InCombatLockdown, StaticPopup_Hide = table.unpack(saved, 1, 6)
    return table.concat(out, ",")
end""")()
C, E = "UbermocForeverNav_PAD1", "UbermocForeverEditMode"
assert str(r) == f"macro/editmode,{C},{E},{C},{E},{C},{E},false0,closed1,truefalsefalse,TOGGLEGAMEMENU,nilUbermocForeverGameBack", r
src = "".join(open(ADDON + "/" + f, encoding="utf-8").read() for f in ("GamepadBar.lua", "Pages.lua", "Prompt.lua", "Options.lua"))
assert "ShowUIPanel" not in src, "our code must not open Edit Mode"
print("Edit Mode: opened by a secure button (A, the mouse, the question) and closed with the game's Esc: OK")

# 1.4.7: the audit of 2026-12-24
r = L("""function()
    local UF = UbermocForever
    local F, d, out = UF.Fade, UF.DB(), {}
    local keep = { d.fade, d.fadePreset, d.fadeOwn }
    -- Reset all on a preset: everything visible, your own settings still there, also after the next preset
    d.fade, d.fadePreset, d.fadeOwn = { player = { idle = 0.3 } }, nil, nil
    F.applyPreset("quiet"); F.resetAll()
    out[#out + 1] = F.preset() .. tostring(F.value("player", "idle"))
    F.set("target", "idle", 0.5); F.resetAll(); out[#out + 1] = F.preset() .. tostring(F.value("target", "idle"))
    F.applyPreset("fight"); F.applyPreset("own"); out[#out + 1] = tostring(F.value("player", "idle"))
    F.resetAll(); out[#out + 1] = F.preset() .. tostring(F.value("player", "idle"))
    -- what is set on the Chat and Bars pages while a preset is on stays when going back to My own; the gamepad bar is the preset's
    d.fade, d.fadePreset, d.fadeOwn = { chat = { idle = 0.8 }, micro = { idle = 0.7 }, gbar = { idle = 0.6 } }, nil, nil
    F.applyPreset("quiet")
    d.fade.chat, d.fade.micro, d.fade.bags = { idle = 0.2 }, nil, { idle = 0.1 }
    F.applyPreset("own")
    out[#out + 1] = tostring(F.value("chat", "idle")) .. tostring(F.value("micro", "idle")) .. tostring(F.value("bags", "idle")) .. tostring(F.value("gbar", "idle"))
    d.fade, d.fadePreset, d.fadeOwn = keep[1], keep[2], keep[3]
    F.evaluate()
    return table.concat(out, ",")
end""")()
assert str(r) == "allnil,allnil,0.3,ownnil,0.2nil0.10.6", r
print("Fading: Reset all on a preset keeps My own, and My own leaves the Chat and Bars pages' settings alone: OK")

r = L("""function()
    local UF = UbermocForever
    local d, cv, out = UF.DB(), __calls.cvars, {}
    local real = { UnitGUID, GetTime, InCombatLockdown, d.layout, cv.GamePadEmulateShift, cv.GamePadEmulateCtrl, d.applied, d.declined, d.steamFixNo, d.bindBackup, StaticPopup_Show, C_GamePad, GetCVar, SetCVar, GetBindingAction }
    GetCVar = function(n) return cv[n] end
    SetCVar = function(n, v) cv[n] = v end
    local now = 1000
    GetTime = function() return now end
    UnitGUID = function() return "Player-undo" end
    InCombatLockdown = function() return false end
    StaticPopup_Show = function() end
    d.applied, d.declined, d.steamFixNo, d.bindBackup, d.padModsOwn, d.layout = {}, {}, nil, nil, nil, "steam"
    local g = "Player-undo"
    -- Undo right after the first Set defaults: not asked again at the next login
    d.bindBackup = { [g] = { keys = {}, cvars = {} } }; d.applied[g] = "steam"
    UF.undoDefaults(); out[#out + 1] = tostring(d.applied[g]) .. tostring(d.declined[g])
    -- R4 and R5: put back when they were wrong from the start of the session, left alone when changed while playing
    local fire = function(name) UF._promptFrame.__scripts.OnEvent(UF._promptFrame, "CVAR_UPDATE", name, "x") end
    d.declined[g] = nil
    UF.applyDefaults("steam")      -- a clean start: nothing seen yet
    cv.GamePadEmulateShift, cv.GamePadEmulateCtrl = "PADLTRIGGER", "PADRTRIGGER"
    fire("GamePadEmulateShift"); UF.checkModifiers(); out[#out + 1] = cv.GamePadEmulateShift .. tostring(d.padModsOwn)
    UF.checkModifiers(); now = now + 5; cv.GamePadEmulateShift = "PADLTRIGGER"; fire("GamePadEmulateShift")
    UF.checkModifiers(); out[#out + 1] = cv.GamePadEmulateShift .. tostring(d.padModsOwn)      -- five seconds in: still the login
    now = now + 60; cv.GamePadEmulateShift = "PADLTRIGGER"; fire("GamePadEmulateShift")
    UF.checkModifiers(); out[#out + 1] = cv.GamePadEmulateShift .. tostring(d.padModsOwn)
    UF.applyDefaults("steam"); out[#out + 1] = cv.GamePadEmulateShift .. tostring(d.padModsOwn)
    local seen = {}
    for _, p in ipairs(UF.PAD_ORDER) do seen[p] = true end
    out[#out + 1] = tostring(seen.PADPADDLE1 and seen.PADPADDLE3)
    UnitGUID, GetTime, InCombatLockdown, d.layout, cv.GamePadEmulateShift, cv.GamePadEmulateCtrl, d.applied, d.declined, d.steamFixNo, d.bindBackup, StaticPopup_Show, C_GamePad, GetCVar, SetCVar, GetBindingAction = table.unpack(real, 1, 15)
    d.padModsOwn = nil
    return table.concat(out, ",")
end""")()
assert str(r) == "niltrue,PADPADDLE1nil,PADPADDLE1nil,PADLTRIGGERtrue,PADPADDLE1nil,true", r
print("Binds: Undo is not asked about again, a Shift or Ctrl moved while playing stays, R4 and R5 have rows: OK")

r = L("""function()
    local UF = UbermocForever
    local out = {}
    local real = { InCombatLockdown, GetTime, C_Timer, C_NamePlate, LootSlot, GetNumLootItems }
    InCombatLockdown = function() return false end
    -- the question and the Y menu go when a fight starts
    UF.ApplyConfirm.ask({ title = "t", text = "x", macro = "/use 1 1" })
    local q = _G.UbermocForeverApplyConfirm
    out[#out + 1] = tostring(UF.ApplyConfirm.isShown()); q.__scripts.OnEvent(q, "PLAYER_REGEN_DISABLED"); out[#out + 1] = tostring(UF.ApplyConfirm.isShown())
    local m = _G.UbermocForeverItemMenu
    m:Show(); m.__scripts.OnEvent(m, "PLAYER_REGEN_DISABLED"); out[#out + 1] = tostring(m:IsShown())
    -- a tab clicked while the list of actions is up closes the list
    local w = _G.UbermocForeverOptions
    w:Hide(); w:Show(); w.showPage(1)
    local function press(key) local b = _G["UbermocForeverNav_" .. key]; b.__scripts.OnClick(b, "LeftButton", true); b.__scripts.OnClick(b, "LeftButton", false) end
    for i = 1, 60 do press("PADDUP") end
    for i = 1, 12 do if not (UF.Nav.focus and UF.Nav.focus.navRow) then press("PADDDOWN") end end      -- onto a row of the list
    press("PAD1"); local open = not w.scroll:IsShown()
    w.showPage(3); out[#out + 1] = tostring(open) .. tostring(w.scroll:IsShown()) .. tostring(w.controllerBtn:IsShown())
    w.showPage(1); w:Hide()
    -- a failing button is kept for /ubf errors
    local e = UF.Nav.Push({ PADDUP = function() error("oops") end }); press("PADDUP"); UF.Nav.Pop(e)
    out[#out + 1] = tostring(UF.failures()["Nav: PADDUP"] ~= nil)
    -- a plate that appears is marked by itself on the next frame, not with the shared pass 0.2 s later
    local later, shown, all = {}, {}, 0
    C_Timer = { After = function(t, fn) later[#later + 1] = { t, fn } end }
    C_NamePlate = { GetNamePlateForUnit = function(u) return { UnitFrame = { u = u } } end, GetNamePlates = function() all = all + 1; return {} end }
    local PQ = UF.PlateQuest
    local show = PQ.show
    PQ.show = function(uf, u) shown[#shown + 1] = u end
    PQ._frame.__scripts.OnEvent(PQ._frame, "NAME_PLATE_UNIT_ADDED", "nameplate1"); PQ._frame.__scripts.OnEvent(PQ._frame, "NAME_PLATE_UNIT_ADDED", "nameplate2")
    out[#out + 1] = #later .. "at" .. later[1][1]; later[1][2](); table.sort(shown); out[#out + 1] = table.concat(shown, "+") .. all
    PQ.show = show
    -- loot: a second LOOT_READY ends the loop before it
    local took = {}
    LootSlot = function(i) took[#took + 1] = i end
    GetNumLootItems = function() return 3 end
    UF.DB().fastLootLoop = "two"
    local wanted = UF.Loot.wanted
    UF.Loot.wanted = function() return true end
    later = {}
    UF.Loot.onReady(true); UF.Loot.onReady(true)
    while #later > 0 do table.remove(later, 1)[2]() end
    out[#out + 1] = table.concat(took)
    UF.Loot.wanted = wanted
    UF.DB().fastLootLoop = nil
    -- kill marker: what ran out on enemies that are gone is forgotten when a new DoT starts
    local PK = UF.PlateKill
    local now = 5000
    GetTime = function() return now end
    PK.reset(); local entry = { 1, 3 }
    PK.addDot("gone", entry, 90, 9); now = now + 20; PK.addDot("new", entry, 90, 9)
    out[#out + 1] = tostring(PK.marks.gone) .. tostring(PK.marks.new ~= nil); PK.reset()
    -- the arrow: with nothing to point at the whole search runs twice a second, not twenty times
    local G = UF.QuestGuide
    local search, hereWas, n, why = G.search, G.here, 0, nil
    G.here = function() return { map = 1, x = 0.5, y = 0.5, cont = 99, wx = 0, wy = 0 } end      -- a continent no quest is on
    G.search = function() n = n + 1; return search() end
    G.invalidate(); now = now + 10
    for i = 1, 20 do now = now + 0.05; _, why = G.aim() end
    out[#out + 1] = (n <= 3 and "few" or tostring(n)) .. tostring(why):sub(1, 13)
    G.search, G.here = search, hereWas; G.invalidate()
    InCombatLockdown, GetTime, C_Timer, C_NamePlate, LootSlot, GetNumLootItems = table.unpack(real, 1, 6)
    return table.concat(out, ",")
end""")()
print("1.4.7 rest:", r)
assert str(r) == "true,false,false,truefalsefalse,true,1at0,nameplate1+nameplate20,3321,niltrue,fewnothing to do", r

r = L("""function()
    local UF = UbermocForever
    local B, out = UF.GamepadBar, {}
    local c = B.cfg()
    local real = { c.on, B.refresh, GetTime, IsShiftKeyDown, InCombatLockdown }
    local talking = UF.Cinematic.talking
    UF.Cinematic.talking = function() return false end      -- the row rests during a conversation
    local now, shift, n = 9000, false, 0
    GetTime = function() return now end
    IsShiftKeyDown = function() return shift end
    InCombatLockdown = function() return false end
    c.on = true; B.layout()
    B.refresh = function(...) n = n + 1; return real[2](...) end
    for i = 1, 10 do now = now + 0.1; B.refreshChanged() end
    out[#out + 1] = (n >= 1 and n <= 3) and "few" or tostring(n)
    n = 0; shift = true; B.refreshChanged(); out[#out + 1] = tostring(n)      -- the held layer changed: at once
    shift = false; B.refreshChanged()
    c.on, B.refresh, GetTime, IsShiftKeyDown, InCombatLockdown = table.unpack(real, 1, 5)
    UF.Cinematic.talking = talking
    B.layout()
    return table.concat(out, ",")
end""")()
assert str(r) == "few,1", r
print("Gamepad layout: the buttons are gone over when something changed, and twice a second: OK")

r = L("""function()
    local UF = UbermocForever
    local keep, d, out = UbermocForeverDB, nil, {}
    local real = { ReloadUI, InCombatLockdown }
    local reloads, fight = 0, false
    ReloadUI = function() reloads = reloads + 1 end
    InCombatLockdown = function() return fight end
    UbermocForeverDB = { seedChecked = true, layout = "steam", applied = { g = "steam" }, bindBackup = { g = 1 }, learned = { taxi = { [3] = true } },
        aimBackup = { x = "1" }, gameNav = false, cinemaBars = 1, fade = { player = { idle = 0.1 } }, fadePreset = "quiet", fadeOwn = { fade = {} },
        plates = { enemy = false, prevOnlyName = "0" }, platerange = { on = false, backup = { nameplateMaxDistance = "41" } } }
    local function yes(which) StaticPopupDialogs[which].OnAccept() end
    fight = true; yes("UBERMOCFOREVER_RESETALL"); out[#out + 1] = tostring(UbermocForeverDB.gameNav) .. reloads      -- not in a fight
    fight = false; yes("UBERMOCFOREVER_RESETALL"); d = UbermocForeverDB
    out[#out + 1] = tostring(d.gameNav) .. d.cinemaBars .. d.fade.player.idle .. tostring(d.fadePreset) .. tostring(d.fadeOwn) .. tostring(d.plates.enemy) .. reloads
    out[#out + 1] = d.layout .. d.applied.g .. d.bindBackup.g .. tostring(d.learned.taxi[3]) .. d.aimBackup.x .. d.plates.prevOnlyName .. d.platerange.backup.nameplateMaxDistance
    d.fade.player.idle = 0.9; out[#out + 1] = tostring(UF.SEED.fade.player.idle) .. tostring(UF.SEED.plates.prevOnlyName)      -- the starting settings are not touched
    d.plates.prevOnlyName = "1"
    yes("UBERMOCFOREVER_UNDORESET")
    out[#out + 1] = tostring(d.gameNav) .. d.cinemaBars .. d.fade.player.idle .. d.fadePreset .. tostring(d.plates.enemy) .. d.plates.prevOnlyName .. d.platerange.backup.nameplateMaxDistance .. tostring(UF.canUndoReset()) .. reloads
    UbermocForeverDB, ReloadUI, InCombatLockdown = keep, real[1], real[2]
    return table.concat(out, ",")
end""")()
assert str(r) == "false0,nil30.4nilniltrue1,steamsteam1true1041,0.4nil,false10.1quietfalse141false2", r
print("Reset all settings: back to a new install, the binds and the game's own values stay, it can be undone, not in a fight: OK")

r = L("""function()
    local UF, real = UbermocForever, C_AddOns
    local none = UF.windowTitle()
    C_AddOns = { GetAddOnMetadata = function(name, field) return name == "Ubermoc-Forever" and field == "Version" and "9.8.7" or nil end }
    local with = UF.windowTitle()
    C_AddOns = real
    return none .. "," .. with
end""")()
assert str(r) == "Ubermoc Forever,Ubermoc Forever 9.8.7", r
print("Options window: the version is in the title: OK")

r = L("""function()
    local UF, w = UbermocForever, UbermocForeverOptions
    local out, bound = {}, {}
    local saved = { SetOverrideBindingClick, ClearOverrideBindings, InCombatLockdown }
    SetOverrideBindingClick = function(_, _, key, name) bound[key] = name end
    ClearOverrideBindings = function() for k in pairs(bound) do bound[k] = nil end end
    InCombatLockdown = function() return false end
    local b = _G[UF.RELOAD_BUTTON]
    out[#out + 1] = b:GetAttribute("type") .. b:GetAttribute("macrotext")
    local other = UF.Nav.Push({}, nil, true, true)
    w:Hide(); UF.Nav.Update(other, {}); out[#out + 1] = tostring(bound.PADBACK)
    w:Show(); out[#out + 1] = tostring(bound.PADBACK)
    w:Hide(); out[#out + 1] = tostring(bound.PADBACK)
    UF.Nav.Pop(other)
    SetOverrideBindingClick, ClearOverrideBindings, InCombatLockdown = saved[1], saved[2], saved[3]
    return table.concat(out, ",")
end""")()
assert str(r) == "macro/reload,nil,UbermocForeverReload,nil", r
print("Options window: Select reloads the UI while it is open, and is given back when it closes: OK")

# The highlight of a tab is as high as the tab's picture, not as its button
r = L("""function()
    local R, out, pts = UbermocForever.Rows, {}, 0
    local b = { focusFrame = { ClearAllPoints = function() pts = 0 end, SetPoint = function(_, p, _, q) assert(p == q and p:find("^BOTTOM")); pts = pts + 1 end,
        SetHeight = function(_, h) out[#out + 1] = pts .. ":" .. h end } }
    R.fitTab(b, true); R.fitTab(b, false)
    return table.concat(out, ",")
end""")()
assert str(r) == "2:24,2:19", r
print("Options window: the highlight of a tab fits its picture: OK")

# Boats and the like (Crossing.lua): a quest across the water leads to the dock; tools/test_paths.py makes whole journeys with the real lines
r = L("""function()
    local UF = UbermocForever
    local X, G, Q, T = UF.Crossing, UF.QuestGuide, UF.QuestArrow, UF.QuestTrail
    local names = { "world", "here", "logQuests", "targetsFor", "focused", "waypoint", "available", "pickupPoints", "data" }
    local kept, saved = {}, { UF.Paths, GetTime, UF.DB().qarrow, UnitFactionGroup, GetPlayerFacing, C_Map }
    for _, n in ipairs(names) do kept[n] = G[n] end
    local t, me, side = 1000, { map = 10, x = 0.5, y = 0.5, cont = 0, wx = 0, wy = 0 }, "Alliance"
    GetTime = function() return t end
    UnitFactionGroup = function() return side end
    GetPlayerFacing = function() return 0 end
    C_Map = { GetBestMapForUnit = function() return 10 end, GetPlayerMapPosition = function() return { x = 0.5, y = 0.5 } end }
    UF.DB().leveling = false
    UF.DB().qarrow = { on = true, road = false, px = 56, opacity = 50, place = {} }
    UF.Paths = { Docks = { { map = 0, x = 100, y = 0, z = 0 }, { map = 1, x = 0, y = 0, z = 0 } }, Portals = {},
        Routes = { { kind = "boat", faction = "Alliance", period = 200000, stops = { { dock = 1, arrive = 0, depart = 60000 }, { dock = 2, arrive = 100000, depart = 160000 } } } } }
    G.here = function() return me end
    G.world = function(m, x, y) return m, x, y end                      -- FAKE: the map is the continent, the place is in yards
    G.focused, G.waypoint = function() end, function() end
    G.logQuests = function() return { 7 } end
    G.targetsFor = function() return { { map = 1, x = 0, y = 500, label = "Far one", quest = 7 }, { map = 1, x = 0, y = 70, label = "Quest over there", quest = 7 } } end
    G.available = function() return {} end
    local function look() t = t + 5; G.invalidate(); X.forget(); return G.aim() end
    local out = {}
    local a = look()
    out[#out + 1] = a.point.label .. ":" .. tostring(a.yards) .. ":" .. a.mode
    out[#out + 1] = tostring(select(2, G.showing(a)))
    local leg = X.guide(a.point, me)
    out[#out + 1] = ("%s:%d:%d"):format(leg.label, leg.yards, leg.bearing)
    -- the arrow itself: to the dock, then on board only the words, then a stop it cannot get you to
    local f = Q.frame()
    X.forget(); Q.update(); out[#out + 1] = f.text.__text .. "/" .. f.noteText:gsub("\\n", "/")
    X.on.link, X.on.aboard, X.on.at = leg and X.first(a.point, me), true, t
    Q.update(); out[#out + 1] = f.text.__text .. "/" .. f.noteText:gsub("\\n", "/")
    X.forget()
    -- in the tram's tunnel: no position, but the words stay and name the right end; elsewhere without a position the arrow goes
    local map, inst, boats = C_Map, GetInstanceInfo, UF.Paths
    local id = 369
    GetInstanceInfo = function() return "Deeprun Tram", "none", 0, "", 0, 0, false, id end
    UF.Paths = { Docks = { [1101] = { map = 0, x = 0, y = 0, z = 0 }, [1102] = { map = 0, x = 4000, y = 0, z = 0 } }, Portals = {},
        Routes = { { kind = "tram", period = 120000, stops = { { dock = 1101, arrive = 0, depart = 20000 }, { dock = 1102, arrive = 60000, depart = 80000 } } } } }
    local function tunnel(x)
        UF.DB().qarrow.last = { map = 0, x = x, y = 100, label = "Turn in", who = UF.guid() }
        Q.update()
        return f:IsShown() and (f.text.__text .. "/" .. f.noteText:gsub("\\n", "/")) or "hidden"
    end
    C_Map = { GetBestMapForUnit = function() return nil end, GetPlayerMapPosition = function() return nil end }
    out[#out + 1] = tunnel(500) .. "," .. tunnel(3800)
    C_Map.GetBestMapForUnit = function() return 10 end; out[#out + 1] = tunnel(500)
    X.toggle(); out[#out + 1] = tunnel(500); X.toggle(); id = 36; out[#out + 1] = tunnel(500)
    C_Map, GetInstanceInfo, UF.Paths = map, inst, boats; X.forget(); G.invalidate()
    side = "Horde"; out[#out + 1] = tostring((look()))                    -- not their boat
    side = "Alliance"; X.toggle(); out[#out + 1] = tostring(X.enabled()) .. tostring((look())); X.toggle()
    G.targetsFor = function() return { { map = 0, x = 0, y = 900, label = "Here", quest = 7 } } end
    a = look(); out[#out + 1] = ("%s:%d:%s"):format(a.point.label, a.yards, tostring(X.guide(a.point, me)))      -- nothing to cross
    -- one quest in two places: the one a ride gets you to sooner, only of the same kind
    local sooner, asked = X.sooner, 0
    X.sooner = function(_, pts) asked = #pts; return pts[2] end
    G.targetsFor = function() return { { map = 0, x = 0, y = 900, label = "Here", quest = 7, kind = "kill" }, { map = 0, x = 0, y = 1700, label = "By the master", quest = 7, kind = "kill" }, { map = 0, x = 0, y = 1000, label = "Turn in", quest = 7, kind = "turnin" } } end
    a = look(); assert(a.point.label == "By the master" and a.yards == 1700 and a.trail[1] == a.point and asked == 2, a.point.label .. asked)
    X.sooner = function() end; a = look(); assert(a.point.label == "Here")
    X.sooner = sooner
    -- in the quest's blue area: down, 0 yards, the words stay, no way to follow; not for another area of it, a person, another floor, or switched off
    local mini, blob, floor, drawn, guided = C_Minimap, true, T.apart, "", 0
    local draw, guide, pics = T.draw, T.guide, Q.showPicture
    C_Minimap = { IsInsideQuestBlob = function(id) return id == 7 and blob end }
    T.draw = function(s) drawn = s and "dots" or "none" end
    T.guide = function() guided = guided + 1 end
    local down; Q.showPicture = function(fr, turn, slope, d) down = d; return pics(fr, turn, slope, d) end
    local far, kind = 90, "kill"
    G.targetsFor = function() return { { map = 0, x = 0, y = far, label = "Wolves", quest = 7, kind = kind } } end
    local function area() guided = 0; look(); Q.update(); return f.text.__text .. "/" .. f.noteText .. "/" .. tostring(down) .. "/" .. drawn .. "/" .. guided end
    out[#out + 1] = area()
    local low, high = 9, -9
    for _, v in ipairs({ -1, 1 }) do local _, y = Q.project(0, v, 0, math.pi, -math.pi / 2); if v == 1 then low = y else high = y end end
    out[#out + 1] = tostring(low < -0.6 and high > 0.6)                    -- its tip is at the bottom
    local shadow, face = 0, 0
    for _, c in ipairs(f.solid and f.solid.cells or {}) do if c.art:IsShown() then if c.layer.ground then shadow = shadow + 1 else face = face + 1 end end end
    out[#out + 1] = shadow .. "/" .. face
    far = 10; out[#out + 1] = area(); far = 90
    blob = false; out[#out + 1] = area(); blob = true
    far = 400; out[#out + 1] = area(); far = 90
    kind = "turnin"; out[#out + 1] = area(); kind = "kill"
    T.apart = function() return true end; out[#out + 1] = area(); T.apart = floor
    G.toggleArea(); out[#out + 1] = area(); G.toggleArea(); UF.DB().arrowArea = nil
    UF.DB().arrowOnly = "ready"; G.again(); look(); Q.update(); assert(f:IsShown() and f.noteText == "No quest is ready to turn in" and f.text.__text == "", tostring(f.noteText))
    UF.DB().arrowOnly = nil; G.again()
    C_Minimap, T.draw, T.guide, Q.showPicture = mini, draw, guide, pics
    for _, n in ipairs(names) do G[n] = kept[n] end
    UF.DB().leveling = nil
    UF.Paths, GetTime, UF.DB().qarrow, UnitFactionGroup, GetPlayerFacing, C_Map = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6]
    X.forget(); G.invalidate()
    return table.concat(out, " | ")
end""")()
assert str(r) == "Quest over there:nil:nearest | nil | Boat to Booty Bay:100:0 | 100 yd/Boat to Booty Bay/Then: Quest over there | /On the boat to Booty Bay/Then: Quest over there | /Take the tram to Ironforge/Then: Turn in,/Take the tram to Stormwind/Then: Turn in | /Take the tram to Ironforge/Then: Turn in | hidden | hidden | nil | falsenil | Here:900:nil | 0 yd/Wolves/true/none/0 | true | 0/48 | 0 yd/Wolves/true/none/0 | 90 yd/Wolves/nil/dots/1 | 400 yd/Wolves/nil/dots/1 | 90 yd/Wolves/nil/dots/1 | 90 yd/Wolves/nil/dots/1 | 90 yd/Wolves/nil/dots/1", r
print("Boats: a quest across the water leads to the dock, only for your side, and only while it is switched on: OK")
print("Quest arrow: in the quest's blue area it points down at 0 yards and the words stay: OK")

# The main bar stays on page 1 (GamepadBar.lua): turned back at once, after a fight, not when switched off or without the gamepad bar
r = L("""function()
    local UF = UbermocForever
    local B, out, d = UF.GamepadBar, {}, UF.DB()
    local bar, lock, flips, on, page, fight = C_ActionBar, InCombatLockdown, d.pageFlips, B.cfg().on, 2, false
    d.pageFlips = nil
    C_ActionBar = { GetActionBarPage = function() return page end, SetActionBarPage = function(p) page = p end }
    InCombatLockdown = function() return fight end
    B.cfg().on = true
    local function go(e) B._checkPage(e); out[#out + 1] = page .. "/" .. (d.pageFlips and #d.pageFlips or 0) end
    go("ACTIONBAR_PAGE_CHANGED"); go("ACTIONBAR_PAGE_CHANGED")
    page, fight = 3, true; go("ACTIONBAR_PAGE_CHANGED"); fight = false; go("PLAYER_REGEN_ENABLED")
    out[#out + 1] = tostring(d.pageFlips[1].fight) .. d.pageFlips[1].page .. tostring(B.keepPage())
    B.toggleKeepPage(); page = 2; go("ACTIONBAR_PAGE_CHANGED"); B.toggleKeepPage(); out[#out + 1] = tostring(page)
    B.cfg().on = false; page = 2; go("ACTIONBAR_PAGE_CHANGED")
    C_ActionBar, InCombatLockdown, d.pageFlips, B.cfg().on = bar, lock, flips, on
    return table.concat(out, ",")
end""")()
assert str(r) == "1/1,1/1,3/2,1/2,true3true,2/2,1,2/3", r
print("Gamepad bar: the main bar stays on page 1: OK")

# The game's "unspent Talent points" tip is made invisible (Prompt.lua), other tips are not, and a frame used again for another tip comes back
r = L("""function()
    local UF = UbermocForever
    local T, out, d = UF.TalentTip, {}, UF.DB()
    local tips, text, was = HelpTip, TALENT_MICRO_BUTTON_UNSPENT_TALENTS, d.hideTalentTip
    d.hideTalentTip = nil
    TALENT_MICRO_BUTTON_UNSPENT_TALENTS = "You have unspent Talent points."
    local function tip(words)
        local f = { alpha = 1, mouse = true, info = { text = words } }
        f.SetAlpha = function(_, a) f.alpha = a end
        f.EnableMouse = function(_, m) f.mouse = m end
        return f
    end
    local a, b = tip(TALENT_MICRO_BUTTON_UNSPENT_TALENTS), tip("Something else")
    HelpTip = { framePool = { EnumerateActive = function() return pairs({ [a] = true, [b] = true }) end } }
    local function go() out[#out + 1] = a.alpha .. tostring(a.mouse) .. b.alpha .. tostring(b.mouse) end
    T.check(); go()
    a.info.text = "Another tip"; T.check(); go()
    a.info.text = TALENT_MICRO_BUTTON_UNSPENT_TALENTS; T.check(); T.toggle(); go()
    T.toggle(); go()
    HelpTip, TALENT_MICRO_BUTTON_UNSPENT_TALENTS, d.hideTalentTip = tips, text, was
    return table.concat(out, ",")
end""")()
assert str(r) == "0false1true,1true1true,1true1true,0false1true", r
print("Popups: the talent popup is hidden, other tips are not: OK")

# Dropping the unfinished quests of one zone (QuestGuide.lua G.Drop): asks first, keeps turn-ins and other zones, only what was asked about
r = L("""function()
    local UF = UbermocForever
    local D, V, out = UF.QuestGuide.Drop, UF.Leveling, {}
    local log0, zone0, show0, mine0, say0 = C_QuestLog, GetRealZoneText, StaticPopup_Show, V.mine, UF.say
    local log = { { isHeader = true, title = "Elwynn Forest" }, { questID = 1, title = "Wolves", some = true }, { questID = 2, title = "Ready", ready = true }, { questID = 3, title = "Candles" }, { questID = 4, title = "Stuck", stuck = true },
        { isHeader = true, title = "Duskwood" }, { questID = 8, title = "All done", ready = true }, { isHeader = true, title = "Westfall" }, { questID = 5, title = "Stew" } }
    local function find(id) for i, q in ipairs(log) do if q.questID == id then return q, i end end end
    local picked, marked = 5, nil
    C_QuestLog = { GetNumQuestLogEntries = function() return #log end, GetInfo = function(i) return log[i] end,
        ReadyForTurnIn = function(id) return find(id).ready end, IsComplete = function() return false end, CanAbandonQuest = function(id) return not find(id).stuck end,
        GetQuestObjectives = function(id) return { { numFulfilled = find(id).some and 3 or 0 } } end, IsOnQuest = function(id) return find(id) ~= nil end,
        GetSelectedQuest = function() return picked end, SetSelectedQuest = function(id) picked = id end, SetAbandonQuest = function() marked = picked end,
        GetAbandonQuest = function() return marked end, AbandonQuest = function() local _, i = find(marked); table.remove(log, i) end }
    local guide = { quests = {}, zones = {} }
    V.mine = function() return guide end
    UF.say = function(s) out[#out + 1] = s end
    GetRealZoneText = function() return "Westfall" end
    StaticPopup_Show = function(_, a, b) out[#out + 1] = a .. ":" .. b:gsub("\\n", "+") end
    D.chosen = nil
    out[#out + 1] = #D.zones() .. D.name() .. D.count()                      -- the zone you are in; a zone with only turn-ins is not offered
    D.next(1); out[#out + 1] = D.name() .. D.count()
    out[#out + 1] = tostring(D.drop())                                       -- nothing without the question
    D.ask()
    find(3).ready = true                                                     -- finished while the question was up: it stays
    D.drop()
    local left = {}
    for _, q in ipairs(log) do left[#left + 1] = q.questID end
    out[#out + 1] = table.concat(left, "") .. "/" .. picked .. "/" .. tostring(guide.quests[1])
    D.taken(1); out[#out + 1] = tostring(guide.quests[1])
    out[#out + 1] = D.name()
    D.chosen, D.asked = nil, nil
    C_QuestLog, GetRealZoneText, StaticPopup_Show, V.mine, UF.say = log0, zone0, show0, mine0, say0
    UF.QuestGuide.invalidate(); UF.QuestGuide.invalidateAvailable()
    return table.concat(out, ",")
end""")()
assert str(r) == "2Westfall1,Elwynn Forest2,0,2 unfinished quests in Elwynn Forest:Wolves (started)+Candles,Dropped 1 quest in Elwynn Forest.,23485/5/dropped,nil,Westfall", r
print("Quest log: the unfinished quests of one zone are dropped after a question, the rest stays: OK")

# The chat channel list on View (ChatEdit.lua UF.ChatPick): a tap is the map, holding opens the list, letting go sets the channel without opening the chat box
r = L("""function()
    local UF = UbermocForever
    local P, out = UF.ChatPick, {}
    local names = { "ChatFrameUtil", "GetChannelList", "IsInGroup", "IsInRaid", "IsInGuild", "GetTime", "InCombatLockdown", "GetBindingAction", "MinimapCluster", "securecallfunction", "C_GamePad", "ChatTypeInfo", "LE_PARTY_CATEGORY_HOME", "LE_PARTY_CATEGORY_INSTANCE" }
    local old = {}
    for _, n in ipairs(names) do old[n] = _G[n] end
    local say, on = UF.say, UF.DB().chatPick
    UF.DB().chatPick = nil
    UF.say = function(s) out[#out + 1] = s end
    local now, fight, action = 100, false, "TOGGLEWORLDMAP"
    GetTime = function() return now end
    InCombatLockdown = function() return fight end
    GetBindingAction = function() return action end
    LE_PARTY_CATEGORY_HOME, LE_PARTY_CATEGORY_INSTANCE = 1, 2
    ChatTypeInfo = {}
    local box = { sticky = "SAY", opened = 0 }
    function box:GetStickyType() return self.sticky end
    function box:GetChannelTarget() return self.channel end
    function box:SetChannelTarget(v) self.channel = v end
    function box:SetTellTarget(v) self.tell = v end
    function box:SetChatType(v) self.kind = v end
    function box:SetStickyType(v) self.sticky = v end
    function box:UpdateHeader() self.header = (self.header or 0) + 1 end
    ChatFrameUtil = { ChooseBoxForSend = function() return box end, GetLastTellTarget = function() return "Anna-Realm", "WHISPER" end, OpenChat = function() box.opened = box.opened + 1 end }
    GetChannelList = function() return 1, "General - Westfall", false, 2, "Trade - City", true, 4, "LookingForGroup", false end
    IsInGroup = function(c) return c == 1 end
    IsInRaid, IsInGuild = function() return false end, function() return true end
    MinimapCluster = { ZoneTextButton = {} }
    securecallfunction = function(f, ...) return f(...) end
    C_GamePad = nil
    local texts = {}
    for _, e in ipairs(P.list()) do texts[#texts + 1] = e.text end
    out[#out + 1] = table.concat(texts, "+")
    local b = UbermocForeverView
    local press = b.__scripts.PreClick
    local watch
    local function tick() P._tick() end
    -- a tap
    press(b, "LeftButton", true); now = now + 0.2; tick(); press(b, "LeftButton", false)
    out[#out + 1] = tostring(b.__attr.type) .. tostring(P.isOpen())
    -- a hold: nothing at 0.4, the list at 0.5, two down, let go
    press(b, "LeftButton", true); now = now + 0.4; tick(); out[#out + 1] = tostring(P.isOpen())
    now = now + 0.1; tick(); out[#out + 1] = tostring(P.isOpen()) .. P.chosen().text
    P.move(1); P.move(1); P.move(1)
    press(b, "LeftButton", false)
    out[#out + 1] = box.sticky .. box.channel .. box.kind .. box.opened .. tostring(b.__attr.type) .. tostring(P.isOpen())
    -- it starts on the one in use; B changes nothing, and neither does letting go after it
    press(b, "LeftButton", true); now = now + 0.6; tick(); out[#out + 1] = P.chosen().text
    P.move(-1); P.close(false); press(b, "LeftButton", false)
    out[#out + 1] = box.sticky .. box.channel .. tostring(b.__attr.type)
    -- round the end: up from the first is the last; the one before it is the reply
    box.sticky = "SAY"
    press(b, "LeftButton", true); now = now + 0.6; tick(); P.move(-1); P.move(-1); press(b, "LeftButton", false)
    out[#out + 1] = box.sticky .. box.tell
    -- the release is seen on the controller itself when it does not arrive as a press
    box.sticky = "SAY"
    local st = { buttons = { false, true }, sticks = { { y = 0 }, { y = 0 } } }
    C_GamePad = { ButtonIndexToBinding = function(i) return i == 1 and "PADBACK" or "X" end, StickIndexToConfigName = function(i) return i == 1 and "Right" or "Left" end, GetDeviceMappedState = function() return st end }
    press(b, "LeftButton", true); now = now + 0.6; tick(); tick()
    st.sticks[2].y = -0.9; tick(); tick(); now = now + 0.3; tick(); st.sticks[2].y = 0
    st.buttons[2] = false; tick()
    out[#out + 1] = box.sticky .. tostring(P.isOpen())
    press(b, "LeftButton", false); out[#out + 1] = tostring(b.__attr.type)
    -- View is only taken while it is the map, and given back when switched off
    P.bind(); out[#out + 1] = tostring(P.taken())
    action = "JUMP"; P.bind(); out[#out + 1] = tostring(P.taken())
    action = "TOGGLEWORLDMAP"; P.bind(); P.toggle(); out[#out + 1] = tostring(P.taken()); P.toggle()
    fight = true; out[#out + 1] = tostring(P.open()); fight = false
    for _, n in ipairs(names) do _G[n] = old[n] end
    UF.say, UF.DB().chatPick = say, on
    return table.concat(out, ",")
end""")()
assert str(r) == "Say+Party+Guild+1. General+4. LookingForGroup+Reply to Anna+Yell,clickfalse,false,trueSay,You now write in: 1. General.,CHANNEL1CHANNEL0nilfalse,1. General,CHANNEL1nil,You now write in: Reply to Anna.,WHISPERAnna-Realm,You now write in: Guild.,GUILDfalse,nil,true,false,false,false", r
print("Chat channels: hold View, choose, let go; a tap is the map: OK")

# The enchanting window: X opens the choice of items, A picks, X enchants again and again (GameNav.lua G.enchantMode)
r2 = L("""function()
    local UF = UbermocForever
    local G, out = UF.GameNav, {}
    local names = { "ProfessionsFrame", "IsProfessionsItemFlyoutOpen", "CloseProfessionsItemFlyout", "EquipmentFlyoutFrame" }
    local old, db, getp = {}, UF.DB().navEnchant, rawget(_G, "GetUIPanel")
    for _, n in ipairs(names) do old[n] = rawget(_G, n) end
    UF.DB().navEnchant = nil
    EquipmentFlyoutFrame = nil
    local function box(parent, x, y, w, h)
        local b = { on = true, kids = {}, scripts = {} }
        b.IsShown = function() return b.on end
        b.IsVisible = function() return b.on and (not parent or parent:IsVisible()) end
        b.IsEnabled = function() return b.enabled ~= false end
        b.GetCenter = function() return x, y end; b.GetWidth = function() return w end; b.GetHeight = function() return h end
        b.GetEffectiveScale = function() return 1 end; b.GetParent = function() return parent end; b.GetName = function() end
        b.GetScript = function(_, s) return b.scripts[s] end
        b.GetChildren = function() return table.unpack(b.kids) end
        if parent then parent.kids[#parent.kids + 1] = b end
        return b
    end
    local w = box(nil, 400, 300, 800, 600)
    local page = box(w, 400, 300, 800, 600); w.CraftingPage = page
    local form = box(page, 400, 300, 400, 500); page.SchematicForm = form
    page.CreateButton = box(page, 700, 20, 80, 22)
    local recipe = box(page, 100, 300, 200, 20)
    local slot = box(form, 400, 100, 60, 60); form.enchantSlot = slot
    slot.Button = box(slot, 400, 100, 40, 40)
    local item
    form.GetTransaction = function() return { GetEnchantAllocation = function() return item end } end
    local fly = box(form, 500, 100, 200, 150); fly.on = false
    fly.UndoItem, fly.HideUnownedCheckbox, fly.ScrollBox = {}, {}, {}
    slot.Button.scripts.OnMouseDown = function(_, b) if b == "LeftButton" then fly.on = true else item = nil end end
    ProfessionsFrame = w
    IsProfessionsItemFlyoutOpen = function() return fly.on end
    CloseProfessionsItemFlyout = function() fly.on = false end
    GetUIPanel = function(side) return side == "left" and w or nil end
    local x = UbermocForeverGameRClick
    local function press() for _, h in ipairs(rawget(x, "__hooks").PostClick) do h(x, "LeftButton") end end
    local function now()
        local c = x.__attr.clickbutton
        return (c == page.CreateButton and "create" or c == recipe and "recipe" or c == slot.Button and "slot" or tostring(c)) .. ":" .. tostring(G.xLabel(G.focusFrame()))
    end
    G.update(); G.testFocus(recipe); G.syncApply()
    out[#out + 1] = now()                                                       -- no item yet, from a recipe in the list
    press(); out[#out + 1] = tostring(fly.on) .. tostring((G.windows())[1] == fly) .. tostring(G.enchantMode(recipe))
    G.update(); out[#out + 1] = tostring(G.closer) .. tostring(G.focusFrame() == recipe)
    G.fallbackClose(); out[#out + 1] = tostring(fly.on) .. tostring(w.on)       -- B closes only the choice
    G.update(); out[#out + 1] = tostring(G.focusFrame() == recipe)              -- and the highlight is back where it was
    press(); item = {}; fly.on = false; G.testFocus(recipe); G.syncApply(); out[#out + 1] = now()       -- an item was picked: X enchants
    press(); press(); out[#out + 1] = tostring(fly.on) .. tostring(item ~= nil) .. now()     -- again and again, the item stays
    page.CreateButton.enabled = false; G.testFocus(slot.Button); G.syncApply(); press(); out[#out + 1] = now() .. tostring(item ~= nil)    -- something is missing: nothing, and the item is not taken out
    page.CreateButton.enabled = true; slot.on = false; G.testFocus(recipe); G.syncApply(); out[#out + 1] = now(); slot.on = true      -- not an enchant: the right click as always
    G.toggleShortcuts(); out[#out + 1] = now(); G.toggleShortcuts(); out[#out + 1] = now()
    -- crafting: X is Create All on the recipe that is shown, not on another one of the list, and not without the reagents
    slot.on = false
    local list, all = box(page, 100, 300, 200, 500), box(page, 600, 20, 80, 22)
    page.RecipeList, page.CreateAllButton = list, all
    all.GetText = function() return "Create All [5]" end
    form.GetRecipeInfo = function() return { recipeID = 7 } end
    local function row(id, y) local r = box(list, 100, y, 200, 20); r.GetElementData = function() return { GetData = function() return { recipeInfo = { recipeID = id } } end } end return r end
    local mine, other, icon = row(7, 200), row(8, 170), box(form, 400, 400, 40, 40)
    local function craft(f) G.testFocus(f); G.syncApply(); return (x.__attr.clickbutton == all and "all" or "other") .. ":" .. tostring(G.xLabel(f)) end
    out[#out + 1] = "| " .. craft(mine) .. " " .. craft(other) .. " " .. craft(icon)
    all.enabled = false; G.syncApply(); out[#out + 1] = craft(icon); all.enabled = true
    G.toggleShortcuts(); out[#out + 1] = craft(icon); G.toggleShortcuts(); out[#out + 1] = craft(icon)
    slot.on = true; out[#out + 1] = craft(mine); UF.DB().navCraft = nil
    w.on = false; GetUIPanel = function() end; G.update()
    for _, n in ipairs(names) do rawset(_G, n, old[n]) end
    rawset(_G, "GetUIPanel", getp); UF.DB().navEnchant = db; G.craftAt = nil; G.lastRect, G.enchantAt, G.flyoutFrom = nil, nil, nil
    return table.concat(out, " ")
end""")()
assert str(r2) == "nil:Choose item truetruenil nilfalse falsetrue true create:Enchant falsetruecreate:Enchant nil:niltrue recipe:Right-click recipe:Right-click create:Enchant | all:Create All [5] other:Right-click all:Create All [5] other:Right-click other:Right-click all:Create All [5] other:Enchant", r2
print("Enchanting: X opens the items, then enchants as often as it is pressed; crafting: X creates all: OK")

# Find my best graphics (Zoom.lua, UF.Graphics) on a pretend computer: each level costs what the table says
r2 = L("""function()
    local UF = UbermocForever
    local X, out = UF.Graphics, {}
    local names = { "GetCVar", "SetCVar", "InCombatLockdown", "GetUnitSpeed", "IsInInstance", "StaticPopup_Show", "StaticPopup_Hide", "C_Timer", "IsGraphicsSettingValueSupported" }
    local old = {}
    for _, n in ipairs(names) do old[n] = rawget(_G, n) end
    local cv, first, shown, fight, speed = {}, {}, nil, false, 0
    for _, s in ipairs(X.LIST) do cv[s.cvar] = "2" end
    cv.graphicsViewDistance, cv.useMaxFPS, cv.useTargetFPS, cv.graphicsPBRLiquidDetail = "9", "1", "0", nil
    for k, v in pairs(cv) do first[k] = v end
    GetCVar = function(n) return cv[n] end
    SetCVar = function(n, v) assert(cv[n], n); cv[n] = tostring(v) end
    InCombatLockdown = function() return fight end
    GetUnitSpeed = function() return speed end
    IsInInstance = function() return false, "none" end
    IsGraphicsSettingValueSupported = function(n, v) return (n == "graphicsSSAO" and v == 3) and 2 or 0 end
    C_Timer = nil
    StaticPopup_Show = function(n, text) shown = { n, text } end
    StaticPopup_Hide = function() end
    UF.DB().graphics = { target = 90 }
    -- milliseconds each step up costs; shadows get dear at the top, light is dear at the end, the rest is nearly free
    local cost = { graphicsShadowQuality = { 0, 0.1, 0.2, 0.3, 2.5 }, graphicsLightMode = { 0, 0.1, 0.2, 3 } }
    local base = 10
    local function frame()
        local ms = base
        for n, c in pairs(cost) do ms = ms + (c[tonumber(cv[n]) + 1] or 9) end
        if cv.useMaxFPS == "1" then ms = math.max(ms, 33) end
        return ms / 1000
    end
    local function isFirst() for k, v in pairs(first) do if cv[k] ~= v then return k end end return "same" end
    local function run() local n = 0; while X.run and n < 200000 do n = n + 1; X.tick(frame()) end return n < 200000 end
    X.start(); out[#out + 1] = shown[1]:sub(16) .. tostring(cv.useMaxFPS) .. tostring(UF.DB().graphics.testing ~= nil)
    out[#out + 1] = tostring(run()) .. shown[1]:sub(16)
    out[#out + 1] = "S" .. cv.graphicsShadowQuality .. "L" .. cv.graphicsLightMode .. "A" .. cv.graphicsSSAO .. "V" .. cv.graphicsViewDistance .. "C" .. cv.useMaxFPS .. tostring(UF.DB().graphics.testing)
    out[#out + 1] = tostring(shown[2]:find("Shadows: High, was Medium", 1, true) ~= nil) .. tostring(shown[2]:find("View distance", 1, true)) .. UF.DB().graphics.fps[2]
    -- a second run: the undo still knows the first
    X.start(); run(); out[#out + 1] = tostring(X.canUndo()) .. tostring(X.undo()) .. isFirst() .. tostring(X.canUndo())
    -- 60 is enough: everything at its best fits
    X.nextTarget(-1); X.nextTarget(-1); out[#out + 1] = X.target(); X.start(); run(); out[#out + 1] = "S" .. cv.graphicsShadowQuality .. "L" .. cv.graphicsLightMode; X.undo()
    -- something else holds the frame rate at 50: the picture is not given up for nothing, and it says so
    base = 0; local real = cost; cost = {}; base = 20; X.start(); run(); out[#out + 1] = "S" .. cv.graphicsShadowQuality .. tostring(shown[2]:find("holds it at about 50", 1, true) ~= nil); X.undo(); cost = real
    -- a slow computer: more of the picture goes, and a fight, walking on, or stopping puts everything back
    base = 20; cost.graphicsShadowQuality = { 0, 0.6, 1.2, 1.8, 2.5 }; X.start(); run(); out[#out + 1] = "S" .. cv.graphicsShadowQuality .. "W" .. cv.graphicsLiquidDetail .. tostring(shown[2]:find("60 is not possible", 1, true) ~= nil); X.undo()
    X.start(); for _ = 1, 900 do X.tick(frame()) end; fight = true; X.tick(0.01); out[#out + 1] = tostring(X.run) .. isFirst(); out[#out + 1] = tostring(X.start()); fight = false
    X.start(); for _ = 1, 900 do X.tick(frame()) end; speed = 7; for _ = 1, 100 do X.tick(0.1) end; out[#out + 1] = tostring(X.run ~= nil); for _ = 1, 110 do X.tick(0.1) end; out[#out + 1] = tostring(X.run) .. isFirst(); speed = 0
    X.start(); for _ = 1, 900 do X.tick(frame()) end; StaticPopupDialogs.UBERMOCFOREVER_GRAPHICSRUN.OnAccept(); out[#out + 1] = isFirst() .. tostring(X.canUndo())
    IsInInstance = function() return true, "pvp" end; out[#out + 1] = tostring(X.start())
    -- the game ended in the middle of it: put back at the next login
    IsInInstance = nil; UF.DB().graphics.testing = { own = { graphicsShadowQuality = "2" }, caps = { useMaxFPS = "1" } }; cv.graphicsShadowQuality, cv.useMaxFPS = "0", "0"
    rawget(X.frame, "__scripts").OnEvent(X.frame, "PLAYER_ENTERING_WORLD"); out[#out + 1] = isFirst() .. tostring(UF.DB().graphics.testing)
    UF.DB().graphics, X.result = nil, nil
    for _, n in ipairs(names) do rawset(_G, n, old[n]) end
    return table.concat(out, " ")
end""")()
assert str(r2) == "GRAPHICSRUN0true trueGRAPHICSDONE S3L2A2V9C1nil truenil95 truetruesamefalse 60 S4L3 S4true S0W3true nilsame false true nilsame samefalse false samenil", r2
print("Graphics: measured, chosen, put back after a fight, walking off, a stop or a crash: OK")

# A creature that only drops something for a quest: the game does not call it related, our quest data does (PlateQuest.fromData, QuestGuide.questMobs)
r2 = L("""function()
    local UF = UbermocForever
    local PQ, G, out = UF.PlateQuest, UF.QuestGuide, {}
    local data, log, guid, secret, quests = UF.QuestData, C_QuestLog, rawget(_G, "UnitGUID"), rawget(_G, "issecretvalue"), G.logQuests
    UF.QuestData = { Q = { [22] = { n = "Goretusk Liver Pie", i = { 723 } }, [38] = { n = "Westfall Stew", i = { 731, 729 } }, [9] = { n = "The Killing Fields", c = { 114 } } },
        I = { [723] = { n = "Goretusk Liver", d = { 157, 454 } }, [731] = { n = "Goretusk Snout", d = { 157, 454 } }, [729] = { n = "Stringy Vulture Meat", d = { 199 } } }, N = { [114] = { n = "Harvest Watcher" } }, O = {} }
    local liver, meat = 2, 3
    G.logQuests = function() return { 22, 38, 9 } end
    local related = false
    C_QuestLog = { UnitIsRelatedToActiveQuest = function() return related end, IsComplete = function() return false end,
        GetQuestObjectives = function(q)
            local function o(name, kind, a, b) return { text = a .. "/" .. b .. " " .. name, type = kind, finished = a >= b, numFulfilled = a, numRequired = b } end
            if q == 22 then return { o("Goretusk Liver", "item", liver, 8) } end
            if q == 38 then return { o("Goretusk Snout", "item", 1, 3), o("Stringy Vulture Meat", "item", meat, 3) } end
            return { o("Harvest Watcher slain", "monster", 5, 20) }
        end }
    local id = 454
    UnitGUID = function() return "Creature-0-3726-0-12-" .. id .. "-0000ABCDEF" end
    G.invalidate()
    local function now() local s = PQ.state("nameplate7"); return s and ((s.done and "done" or "open") .. tostring(s.text)) or "nil" end
    out[#out + 1] = now()                                     -- the liver
    liver = 8; G.invalidate(); out[#out + 1] = now()          -- enough livers: the snout
    id = 199; out[#out + 1] = now()                           -- its meat is all there already: no mark
    meat = 0; G.invalidate(); out[#out + 1] = now()
    id = 114; out[#out + 1] = now(); id = 620; out[#out + 1] = now()
    -- the game still calls it related: no mark when our data knows every open quest and none needs it; marked when there is a quest it does not know
    related = true; out[#out + 1] = now()
    local lq = G.logQuests; G.logQuests = function() return { 22, 777 } end; out[#out + 1] = now(); G.logQuests = lq; related = false
    -- the game hides who it is in a fight: what is known of this plate stays, until the plate is another creature's
    id = 454; now(); local hidden = {}; UnitGUID = function() return hidden end; issecretvalue = function(v) return v == hidden end
    out[#out + 1] = now(); PQ._frame.__scripts.OnEvent(PQ._frame, "NAME_PLATE_UNIT_REMOVED", "nameplate7"); out[#out + 1] = now()
    UnitGUID = function() return "Player-91-0000ABCD" end; out[#out + 1] = now()
    UF.QuestData = nil; G.invalidate(); UnitGUID = function() return "Creature-0-3726-0-12-454-0000ABCDEF" end; out[#out + 1] = now()      -- no data: the game's answer alone
    UF.QuestData, C_QuestLog, G.logQuests = data, log, quests
    rawset(_G, "UnitGUID", guid); rawset(_G, "issecretvalue", secret); G.invalidate()
    return table.concat(out, " ")
end""")()
assert str(r2) == "open2/8 open1/3 nil open0/3 open5/20 nil donenil opennil open1/3 nil nil nil", r2
print("PlateQuest: creatures that only drop something for a quest are marked too: OK")

# 1.4.84, after the audit: a reset takes the five settings it missed and keeps the player's own values; the arrow does not search again while you stand
# still; only the quest that changed is looked up anew; the list of new quests is made in pieces; the fading rests
r = L("""function()
    local UF, out = UbermocForever, {}
    local d = UF.DB()
    -- the reset
    local was = { d.bestReward, d.leveling, d.arrowArea, d.zoom, d.graphics, d.beforeReset }
    d.bestReward, d.leveling, d.arrowArea, d.zoom, d.graphics = false, false, false, { to = 2, own = 1.5 }, { target = 90, own = { a = "1" } }
    UF.resetSettings()
    out[#out + 1] = tostring(d.bestReward) .. tostring(d.leveling) .. tostring(d.arrowArea) .. tostring(d.zoom.to) .. d.zoom.own .. tostring(d.graphics.target) .. d.graphics.own.a
    assert(UF.SEED.qarrow.on == true and d.qarrow.on == true, "the quest arrow is on for a new install and after a reset")
    UF.undoReset()
    out[#out + 1] = tostring(d.bestReward) .. tostring(d.leveling) .. tostring(d.arrowArea) .. d.zoom.to .. d.zoom.own .. d.graphics.target .. d.graphics.own.a
    d.bestReward, d.leveling, d.arrowArea, d.zoom, d.graphics, d.beforeReset = was[1], was[2], was[3], was[4], was[5], was[6]

    -- the arrow's search
    local G, V = UF.QuestGuide, UF.Leveling
    local saved = { UF.QuestData, G.logQuests, G.here, G.search, G.targetsFor, C_QuestLog, C_Timer, GetTime, UnitLevel }
    local now, me, timers, level = 90000, { map = 1, x = 0.5, y = 0.5, cont = 1, wx = 0, wy = 0 }, {}, 5
    GetTime = function() return now end
    UnitLevel = function() return level end
    C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
    G.here = function() return { map = me.map, x = me.x, y = me.y, cont = me.cont, wx = me.wx, wy = me.wy } end
    local n = 0
    local nearest, pt = G.nearest, { map = 1, x = 0.1, y = 0.1, label = "x", kind = "kill" }
    G.nearest = function() return pt, 50, 1 end
    G.search = function() n = n + 1; return { point = pt, yards = 50, bearing = 1, mode = "nearest", trail = { pt } } end
    G.logQuests = function() return {} end
    G.invalidate(); G.targets(); G.again(); G.aim()
    for i = 1, 80 do now = now + 0.05; G.aim() end; out[#out + 1] = "still " .. n            -- 4 seconds on one spot
    n = 0; for i = 1, 80 do now, me.wx = now + 0.05, me.wx + 0.35; G.aim() end; out[#out + 1] = "walking " .. tostring(n >= 7 and n <= 9)
    now = now + 0.1; G.aim(); n = 0; now = now + 0.1; G.invalidate(); G.aim(); out[#out + 1] = "log " .. n
    G.targets(); G.aim(); n = 0; now = now + 0.1; G.searchNow(); G.aim(); out[#out + 1] = "asked " .. n
    G.nearest, G.search = nearest, saved[4]

    -- only what changed is looked up
    local objs = { [1] = { { type = "monster", text = "Wolf slain: 1/8" } }, [2] = { { type = "monster", text = "Bear slain: 0/3" }, { type = "item", text = "Ham: 0/1" } } }
    UF.QuestData = { Q = {}, N = {}, O = {}, I = {}, Z = {} }
    G.logQuests = function() return { 1, 2 } end
    C_QuestLog = { GetQuestObjectives = function(q) return objs[q] end, IsComplete = function(q) return q == 2 and objs[2].all or false end, IsOnQuest = function() return false end, IsQuestFlaggedCompleted = function() return false end }
    local asked = {}
    G.targetsFor = function(id) asked[#asked + 1] = id; return { id } end
    local function look() asked = {}; G.logChanged(); G.targets(); return #asked == 0 and "-" or table.concat(asked, "+") end
    local row = { look(), look() }
    objs[1][1].text = "Wolf slain: 2/8"; row[#row + 1] = look()                                  -- one more wolf: the places are the same
    objs[2][1].finished = true; row[#row + 1] = look()
    objs[2].all = true; row[#row + 1] = look()
    UF.QuestData = { Q = {}, N = {}, O = {}, I = {}, Z = {} }; row[#row + 1] = look()              -- other data
    out[#out + 1] = table.concat(row, " ")
    G.targetsFor = saved[5]

    -- the list of new quests: the old one stays while the new one is made
    local Qs = {}
    for i = 1, 600 do Qs[i] = { n = "q" .. i, l = 5, r = i <= 599 and 1 or 6, s = { { 1 } } } end
    UF.QuestData = { Q = Qs, N = {}, O = {}, I = {}, Z = {} }
    local took
    C_QuestLog.IsOnQuest = function(id) return id == took end
    G.invalidateAvailable()
    local first = G.available(); took = 7; timers = {}
    G.renewAvailable()
    local same, taken, frames = G.available() == first, tostring(G.taken(7)) .. tostring(G.taken(8)), 0
    while #timers > 0 do frames = frames + 1; table.remove(timers, 1)() end
    out[#out + 1] = ("%d %s %s %d %d %s"):format(#first, tostring(same), taken, frames, #G.available(), tostring(G.taken(7)))
    level = 6; local old = G.available(); while #timers > 0 do table.remove(timers, 1)() end            -- a level more: the same way
    out[#out + 1] = #old .. " " .. #G.available()
    UF.QuestData, G.logQuests, G.here, G.search, G.targetsFor, C_QuestLog, C_Timer, GetTime, UnitLevel = table.unpack(saved, 1, 9)
    G.invalidate(); G.invalidateAvailable(); G.again(); V.forget()
    return table.concat(out, " | ")
end""")()
assert str(r) == "nilnilnilnil1.5nil1 | falsefalsefalse21.5901 | still 1 | walking true | log 1 | asked 1 | 1+2 - - 2 2 1+2 | 599 true truefalse 3 598 false | 598 599", r
print("After the audit: reset, one search while you stand still, only the changed quest, new quests in pieces: OK")
r = L("""function()
    local UF, out = UbermocForever, {}
    local F, d = UF.Fade, UF.DB()
    local real = { GetTime, GetCursorPosition, InCombatLockdown, d.fade, F.editing }
    local now, x, fight = 50000, 5, false
    GetTime = function() return now end
    GetCursorPosition = function() return x, 5 end
    InCombatLockdown = function() return fight end
    F.editing = function() return false end
    d.fade = { player = { idle = 0.4 } }
    local looks = 0
    local target, unit = F.target, rawget(_G, "PlayerFrame")
    PlayerFrame = CreateFrame("Frame")
    rawset(PlayerFrame, "IsMouseOver", function() return false end); rawset(PlayerFrame, "IsForbidden", function() return false end)
    F.target = function(k, a, o) if k == "player" then looks = looks + 1 end return target(k, a, o) end
    local drv = F._driver
    local function run(secs) looks = 0; for _ = 1, math.floor(secs * 60 + 0.5) do now = now + 1 / 60; drv.__scripts.OnUpdate(drv, 1 / 60) end return looks end
    F.evaluate(); run(3)
    local quiet = run(4); out[#out + 1] = "resting " .. (quiet >= 7 and quiet <= 9 and "yes" or quiet)
    x = 6; out[#out + 1] = "mouse " .. tostring(run(0.2) >= 1)
    run(1); fight = true; run(0.2); fight = false; out[#out + 1] = "fight " .. tostring(run(0.3) >= 1)
    run(2); F.reveal("player", 1); run(0.8); local up = PlayerFrame and PlayerFrame.__alpha; run(1.5); out[#out + 1] = "reveal " .. tostring(up) .. ">" .. tostring(PlayerFrame and PlayerFrame.__alpha)
    GetTime, GetCursorPosition, InCombatLockdown, d.fade, F.editing, F.target, PlayerFrame = real[1], real[2], real[3], real[4], real[5], target, unit
    F.evaluate()
    local PQ, applied = UF.PlateQuest, 0
    local later = PQ.later
    PQ.later = function() applied = applied + 1 end
    for _, e in ipairs({ "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_ENABLED" }) do assert(PQ._frame.__events[e], e); PQ._frame.__scripts.OnEvent(PQ._frame, e) end
    PQ.later = later
    out[#out + 1] = "plates " .. applied
    return table.concat(out, " | ")
end""")()
assert str(r) == "resting yes | mouse true | fight true | reveal 1>0.4 | plates 2", r
print("After the audit: the fading rests and wakes, quest marks are looked at again on a new target and after a fight: OK")

# Touch-ups of 1.4.87: the painting behind the small pictures, lines cut in two, the number over a macro's name, where the legend goes
r = L("""function()
    local UF = UbermocForever
    local out, LK, Q, B, G = {}, UF.Look, UF.QuestArrow, UF.GamepadBar, UF.GameNav
    -- the painting of your class, cut to the picture's shape; the panel of the game's previews without it
    local bars = rawget(_G, "C_ActionBar")
    rawset(_G, "C_ActionBar", bars or {})
    local saved = { C_Texture.GetAtlasInfo, UnitClassBase, C_ActionBar.UsesActionText }
    UnitClassBase = function() return "WARLOCK", 9 end
    local set
    local canvas = { CreateTexture = function()
        local t = {}
        t.SetAllPoints = function() end; t.SetColorTexture = function() set = "plain" end
        t.SetAtlas = function(_, a) set = a end
        t.SetTexCoord = function(_, l, r, top, b) set = set .. (" %.3f %.3f %.3f %.3f"):format(l, r, top, b) end
        return t
    end }
    C_Texture.GetAtlasInfo = function(a) if a == "talent-background-warlock" then return { width = 1600, height = 600, leftTexCoord = 0, rightTexCoord = 0.8, topTexCoord = 0.5, bottomTexCoord = 1 } end end
    LK.scene(canvas, 200, 150); out[#out + 1] = set                       -- half its width, from the middle
    LK.scene(canvas, 800, 150); out[#out + 1] = set                       -- a wide picture: half its height
    C_Texture.GetAtlasInfo = function(a) if a == "options_frame_child" then return {} end end
    LK.scene(canvas, 200, 150); out[#out + 1] = set
    C_Texture.GetAtlasInfo = function() end
    LK.scene(canvas, 200, 150); out[#out + 1] = set
    C_Texture.GetAtlasInfo, UnitClassBase = saved[1], saved[2]
    -- a line too long for the words under the arrow is cut near its middle, a short one and an endless one are left alone
    local function six(s) return 6 * #s end
    out[#out + 1] = (Q.twoLines("Then: Murloc Gills: Longshore Murloc Gill from Murloc Raider", six):gsub(string.char(10), "/"))
    out[#out + 1] = Q.twoLines("Westfall, level 13", six) .. "," .. tostring(Q.twoLines(("word "):rep(40), six):find(string.char(10)))
    -- the number on a button with a macro's name stands above the name
    C_ActionBar.UsesActionText = function(slot) return slot == 5 end
    out[#out + 1] = B.numberUp({ action = 5 }, true) .. "," .. B.numberUp({ action = 6 }, true) .. "," .. B.numberUp({ action = 5 }, false)
    C_ActionBar.UsesActionText = saved[3]
    rawset(_G, "C_ActionBar", bars)
    -- the legend: under the window, on top of one that reaches down to the edge, inside only one that fills the screen
    out[#out + 1] = G.legendSide({ b = 200, t = 900 }, 30, 46, 1, 1000) .. "," .. G.legendSide({ b = 60, t = 700 }, 30, 46, 1, 1000) .. "," .. G.legendSide({ b = 0, t = 1000 }, 0, 46, 1, 1000)
    return table.concat(out, "|")
end""")()
assert str(r) == ("talent-background-warlock 0.200 0.600 0.500 1.000|talent-background-warlock 0.000 0.800 0.625 0.875|options_frame_child|plain|"
    "Then: Murloc Gills: Longshore/Murloc Gill from Murloc Raider|Westfall, level 13,nil|13,5,5|under,over,in"), r
print("Touch-ups: the class painting behind the previews, long lines cut in two, the number over a macro's name, the legend beside a low window: OK")

r = L("""function()
    local W = UbermocForever.ItemMenu.widthFor
    return W({}) .. "," .. W({ 100, 194 }) .. "," .. W({ 100, 260.2 }) .. "," .. W({ 900 })
end""")()
assert str(r) == "230,230,297,400", r
print("Y menu: as wide as its longest entry, up to a limit: OK")

r = L("""function()
    local UF = UbermocForever
    local G, Nav, d = UF.GameNav, UF.Nav, UF.DB()
    local E = G.edit
    local names = { "SetCursorPosition", "GetCursorPosition", "SetGamePadCursorControl", "IsGamePadCursorControlEnabled", "CanAutoSetGamePadCursorControl",
        "IsMouseButtonDown", "EditModeManagerFrame", "EditModeSystemSettingsDialog", "GetCVar", "SetCVar", "C_GamePad", "InCombatLockdown", "C_Timer", "SetOverrideBinding" }
    local saved, out = {}, {}
    for _, n in ipairs(names) do saved[n] = rawget(_G, n) end
    local editing, others, scan, scale, wide, high = UF.Fade.editing, Nav.CountOthers, G.scan, UIParent.GetEffectiveScale, UIParent.GetWidth, UIParent.GetHeight
    local cv = { GamePadCursorLeftClick = "PADRTRIGGER", GamePadCursorRightClick = "PADRSHOULDER", GamePadCursorAutoDisableSticks = "1" }
    local x, y, factor, on, down, fight, b, later = 100, 100, 1, false, false, false, nil, nil
    local function sel(l, bt, w, h, hidden)
        return { Selection = { IsVisible = function() return not hidden end, GetCenter = function() return l + w / 2, bt + h / 2 end,
            GetWidth = function() return w end, GetHeight = function() return h end, GetEffectiveScale = function() return 1 end } }
    end
    rawset(_G, "GetCVar", function(k) return cv[k] end)
    rawset(_G, "SetCVar", function(k, v) cv[k] = v end)
    rawset(_G, "SetCursorPosition", function(a, c) x, y = a * factor, c * factor end)
    rawset(_G, "GetCursorPosition", function() return x, y end)
    rawset(_G, "SetGamePadCursorControl", function(v) on = v end)
    rawset(_G, "IsGamePadCursorControlEnabled", function() return on end)
    rawset(_G, "CanAutoSetGamePadCursorControl", function() return true end)
    rawset(_G, "IsMouseButtonDown", function() return down end)
    local pad = { stickConfigs = { { stick = "Movement", axisX = "LStickX", axisY = "LStickY", deadzone = 0.25 }, { stick = "Camera", axisX = "RStickX", axisY = "RStickY" }, { stick = "Cursor", axisX = "RStickX", axisY = "RStickY" } } }
    local function sticks() local l = {}; for i, s in ipairs(pad.stickConfigs) do l[i] = s.axisX:sub(1, 1) .. s.axisY:sub(1, 1) end return table.concat(l, "") end
    rawset(_G, "C_GamePad", { IsEnabled = function() return true end, GetActiveDeviceID = function() return 1 end, ApplyConfigs = function() end,
        GetConfig = function() local c = { stickConfigs = {} }; for i, s in ipairs(pad.stickConfigs) do c.stickConfigs[i] = {}; for k, v in pairs(s) do c.stickConfigs[i][k] = v end end return c end,
        SetConfig = function(c) pad = c end })
    rawset(_G, "InCombatLockdown", function() return fight end)
    rawset(_G, "C_Timer", { After = function(_, fn) later = fn end })
    rawset(_G, "SetOverrideBinding", function(_, _, key, command) if key == "PAD2" then b = command end end)
    rawset(_G, "EditModeSystemSettingsDialog", nil)
    -- the window covers 400 to 600 across, 300 to 500 up; one piece is hidden, one has its middle under the window
    rawset(_G, "EditModeManagerFrame", { IsShown = function() return true end, GetCenter = function() return 500, 400 end, GetWidth = function() return 200 end,
        GetHeight = function() return 200 end, GetEffectiveScale = function() return 1 end,
        registeredSystemFrames = { sel(80, 80, 40, 40), sel(280, 80, 40, 40), sel(180, 80, 40, 40, true), sel(80, 380, 800, 40) } })
    UF.Fade.editing = function() return true end
    Nav.CountOthers = function() return 0 end
    G.scan = function() return {} end
    UIParent.GetEffectiveScale = function() return 1 end
    UIParent.GetWidth = function() return 1000 end
    UIParent.GetHeight = function() return 700 end
    d.editUnit = nil
    G.update()
    out[#out + 1] = tostring(E.entry ~= nil) .. tostring(on) .. cv.GamePadCursorLeftClick .. cv.GamePadCursorAutoDisableSticks .. tostring(b)
    E.move("RIGHT"); out[#out + 1] = x .. ":" .. y             -- over the hidden piece to the next
    E.move("UP"); out[#out + 1] = x .. ":" .. y                -- the wide one, on the spot beside the window
    x, y = 300, 100
    down = true
    E.move("LEFT"); out[#out + 1] = x .. ":" .. y .. E.texts().PAD1
    down = false
    local held = Nav.Held
    Nav.Held = function() return 7 end                          -- a held D-pad: one move for one press
    x, y, E.pressed = 100, 100, nil
    E.move("RIGHT"); x = 100; E.move("RIGHT"); out[#out + 1] = x .. ""
    Nav.Held = held
    -- the game wants the other unit: seen once, right from then on
    UIParent.GetEffectiveScale = function() return 0.5 end
    UIParent.GetWidth = function() return 2000 end
    UIParent.GetHeight = function() return 1400 end
    x, y, factor = 100, 100, 0.5
    E.move("RIGHT"); later(); out[#out + 1] = x .. "/" .. tostring(d.editUnit)
    x, y = 100, 100
    E.move("RIGHT"); later(); out[#out + 1] = x .. "/" .. tostring(d.editUnit)
    -- a fight: the settings go back when it is over; then the switch, and leaving
    fight = true
    G.update(); out[#out + 1] = tostring(E.entry ~= nil) .. cv.GamePadCursorLeftClick
    fight = false
    UF.Fade.editing = function() return false end
    G.update(); out[#out + 1] = cv.GamePadCursorLeftClick .. cv.GamePadCursorAutoDisableSticks .. tostring(d.editCursor) .. tostring(on)
    UF.Fade.editing = function() return true end
    E.toggle(); out[#out + 1] = tostring(E.wanted()); E.toggle(); out[#out + 1] = tostring(E.wanted())
    G.update()
    -- the left stick has the pointer; the question on leaving: B's release puts the pointer on its first button, then A is the mouse button there
    out[#out + 1] = sticks()
    UIParent.GetEffectiveScale, factor, d.editUnit = function() return 1 end, 1, nil
    local function button(l) return { l = l, r = l + 40, b = 300, t = 320, cx = l + 20, cy = 310, frame = { l } } end
    local three, cancel = { button(500), button(400), button(600) }, sel(600, 300, 40, 20).Selection
    local old, draw = rawget(_G, "EditModeUnsavedChangesDialog"), E.watch
    rawset(_G, "EditModeUnsavedChangesDialog", { IsShown = function() return true end, CancelButton = cancel })
    G.scan = function(w) return w[1] == EditModeUnsavedChangesDialog and three or {} end
    local bound = UF.Nav.Update
    local map
    UF.Nav.Update = function(e, m, s) map = m; bound(e, m, s); out[#out + 1] = tostring(m.PAD2 ~= nil) .. tostring(s and s.PAD2.command) end
    x, y = 10, 10
    E.watch(); out[#out + 1] = cv.GamePadCursorLeftClick
    map.PAD2(); out[#out + 1] = x .. ":" .. y; three[1].frame, three[2].frame, three[3].frame = nil, nil, nil
    E.watch(); out[#out + 1] = cv.GamePadCursorLeftClick
    E.move("RIGHT"); out[#out + 1] = x .. ""
    map.PAD2(); out[#out + 1] = x .. "" .. tostring(E.texts().PAD2)
    x = 10; E.watch(); map.PAD1(); out[#out + 1] = x .. ""
    rawset(_G, "EditModeUnsavedChangesDialog", old); E.watch(); out[#out + 1] = cv.GamePadCursorLeftClick
    UF.Nav.Update = bound
    UF.Fade.editing = function() return false end; E.leave()
    out[#out + 1] = cv.GamePadCursorLeftClick .. tostring(E.entry) .. sticks() .. tostring(d.editSticks)
    d.editUnit, d.editPointer = nil, nil
    UF.Fade.editing, Nav.CountOthers, G.scan, UIParent.GetEffectiveScale, UIParent.GetWidth, UIParent.GetHeight = editing, others, scan, scale, wide, high
    for _, n in ipairs(names) do rawset(_G, n, saved[n]) end
    return table.concat(out, ",")
end""")()
print("Edit Mode raw:", r)
assert str(r).replace(".0", "") == "truetruePAD10TOGGLEGAMEMENU,300:100,90:400,296:100Let go to drop,100,150/2,300/2,falsePAD1,PADRTRIGGER1nilfalse,false,true,GGRRLL,truenil,NONE,420:310,PAD1,520,620To Cancel,420,falseTOGGLEGAMEMENU,PAD1,PADRTRIGGERnilLLRRRRnil", r
print("Edit Mode: the D-pad moves the game's pointer from piece to piece, A is its mouse button, the left stick moves it, the question on leaving, all given back after: OK")

r = L("""function()
    local UF = UbermocForever
    local V, G, out = UF.Grind, UF.QuestGuide, {}
    local names = { "here", "world", "data", "waypoint", "focused", "picked", "logQuests", "targetsFor", "player" }
    local kept, dungeons, quests = {}, UF.DUNGEONS, UF.DUNGEON_QUESTS
    for _, n in ipairs(names) do kept[n] = G[n] end
    local log0, inst, say, cont, way = C_QuestLog, IsInInstance, UF.say, 0, nil
    local done, have, focus, mine = {}, {}, nil, false
    UF.say = function() end
    local me = { map = 0, cont = 0, wx = 0, wy = 0 }
    UF.DUNGEONS = { { 0, 90000, 0, 10, 20, "The Deadmines", 1, home = "N" } }                -- FAKE: the place is in yards, the entrance at 900
    UF.DUNGEON_QUESTS = { [1] = { { 1, "Bandanas", 15, 10, 0, 0 }, { 2, "Brotherhood", 15, 10, 0, 0 }, { 3, "Too high", 15, 19, 0, 0 } } }
    local function npc(x) return { n = "N" .. x, s = {} } end
    G.data = function() return { Q = { [1] = { n = "Bandanas", r = 10, s = { { 1 } } }, [2] = { n = "Brotherhood", r = 10, ps = { 20 }, s = { { 2 } } }, [20] = { n = "Before it", r = 5, s = { { 3 } } } }, N = {}, O = {}, I = {} } end
    local at = { [1] = 500, [2] = 700, [20] = 100 }
    local points = G.pickupPoints
    G.pickupPoints = function(ids) return { { map = 0, x = at[ids[1]], y = 0, quest = ids[1], kind = "pickup", label = "Pick up " .. ids[1] } } end
    G.here = function() return me end
    G.world = function(m, x, y) return m, x, y end
    G.waypoint = function() return way end
    G.focused = function() return focus end
    G.picked = function() return mine end
    G.player = function() return { level = 15, race = 1, class = 1, faction = "A" } end
    G.logQuests = function() local l = {}; for id in pairs(have) do l[#l + 1] = id end return l end
    G.targetsFor = function(id) return { { map = 0, x = at[id] + 50, y = 0, quest = id, kind = "kill", label = "Do " .. id } } end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return done[id] or false end, IsOnQuest = function(id) return have[id] or false end, IsComplete = function() return false end }
    local function look()
        G.invalidate(); G.again()
        local a = G.search()
        local l = {}
        for i, p in ipairs(a and a.trail or {}) do l[i] = p.label end
        out[#out + 1] = (a and a.mode or "none") .. "=" .. table.concat(l, ">")
    end
    V.start(UF.DUNGEONS[1])
    look()                                              -- the quest before the second one first, then the other, then the entrance
    have[20] = true; look()                             -- you have it: do it
    have[20], done[20], have[1] = nil, true, true; look()  -- done; one of the dungeon's own you have is done in there
    have[2] = true; look()                              -- all fetched: the entrance
    way = { map = 0, x = 5, y = 5, label = "Your map waypoint", kind = "waypoint" }; look(); way = nil
    focus, mine = 1, true; look(); focus, mine = nil, false
    IsInInstance = function() return true, "party" end
    V.entered(); out[#out + 1] = tostring((V.run()))
    -- back to the guide: the waypoint and the focus go too; in a dungeon the waypoint on its entrance goes by itself, another one stays
    local map, track = C_Map, C_SuperTrack
    C_Map = { ClearUserWaypoint = function() way = nil end }
    C_SuperTrack = { SetSuperTrackedQuestID = function() focus, mine = nil, false end }
    way = { map = 0, x = 5, y = 5 }; out[#out + 1] = tostring(V.away()) .. tostring(V.goBack()) .. tostring(way) .. tostring(V.away()) .. tostring(V.goBack())
    V.start(UF.DUNGEONS[1]); out[#out + 1] = V.away(); focus, mine = 1, true; out[#out + 1] = V.away(); V.goBack(); out[#out + 1] = tostring(focus) .. tostring((V.run()))
    way = { map = 0, x = 5, y = 5 }; V.entered(); out[#out + 1] = tostring(way ~= nil)
    way = { map = 0, x = 900, y = 0 }; V.entered(); out[#out + 1] = tostring(way)
    C_Map, C_SuperTrack = map, track
    for _, n in ipairs(names) do G[n] = kept[n] end
    G.pickupPoints, UF.DUNGEONS, UF.DUNGEON_QUESTS, C_QuestLog, IsInInstance, UF.say = points, dungeons, quests, log0, inst, say
    G.invalidate(); G.again()
    return table.concat(out, " | ")
end""")()
print("dungeon way:", r)
assert str(r) == "dungeon=Pick up 20>Pick up 1>The Deadmines: the entrance | dungeon=Do 20>Pick up 1>The Deadmines: the entrance | dungeon=Pick up 2>The Deadmines: the entrance | dungeon=The Deadmines: the entrance | waypoint=Your map waypoint | focused=Do 1>Do 2 | nil | your map waypointtruenilnilfalse | the way to The Deadmines | a quest you focused | nilnil | true | nil", r
print("Dungeons: the arrow fetches a dungeon's quests, through those before them, then leads to the entrance: OK")

# The buttons on the world map to the nearest class trainer and innkeeper
r = L("""function()
    local UF = UbermocForever
    local T, G, Q, out = UF.Trainers, UF.QuestGuide, UF.QuestArrow, {}
    local names, kept = { "here", "world", "data", "point", "waypoint", "focused", "picked", "logQuests", "player" }, {}
    for _, n in ipairs(names) do kept[n] = G[n] end
    local say, sooner, craft, realMap, realDB = UF.say, UF.Crossing.sooner, IsTradeskillTrainer, WorldMapFrame, UbermocForeverDB
    local me, focus, way, race, level, class, quick = { map = 0, cont = 0, wx = 0, wy = 0 }, nil, nil, 1, 13, 9, nil
    UbermocForeverDB = { seedChecked = true }
    UF.say = function() end
    G.data = function() return { Q = {}, N = {}, O = {}, I = {}, T = { [9] = {        -- FAKE: the places are in yards
        { "Starter", 0, 50, 0, "A", true }, { "Goldshire", 0, 200, 0, "A" }, { "Horde", 0, 10, 0, "H" }, { "Stormwind", 0, 1000, 0, "A" }, { "Beside", 0, 1010, 0, "AH" },
        { "Isle", 2521, 5, 0, "AH" } } },
        H = { { "Farley", 0, 230, 0, "A" }, { "Grosk", 0, 90, 0, "H" }, { "Wiley", 0, 700, 0, "AH" } } } end
    G.point = function(z, x, y, label, quest, kind) return { map = z, x = x, y = y, label = label, kind = kind } end
    G.here = function() return me end
    G.world = function(m, x, y) return m, x, y end
    G.waypoint = function() return way end
    G.focused = function() return focus end
    G.picked = function() return focus ~= nil end
    G.logQuests = function() return {} end
    G.player = function() return { level = level, race = race, class = class, faction = "A" } end
    UF.Crossing.sooner = function(_, pts) for _, p in ipairs(pts) do if p.name == quick then return p end end end
    local function look(x)
        me.wx = x or me.wx
        G.invalidate(); G.again()
        local a = G.search()
        out[#out + 1] = a and (a.mode == "trainer" or a.mode == "inn") and (a.point.name .. " " .. math.floor(a.yards)) or a and a.mode or "none"
    end
    look(0)                                       -- not asked for
    T.press("trainer"); look(); look(590); look(620); look(1006); look(1030)        -- the nearest one, again as you move, not back and forth between two side by side
    out[#out + 1] = tostring(G.STAY.trainer) .. tostring(UF.Grind.away())
    level = 5; look(60); level = 13; look()       -- a beginner is sent to the one where characters start
    quick = "Stormwind"; look(); quick = nil      -- a flight gets you there sooner
    IsTradeskillTrainer = function() return true end; me.wx = 200; T.met("trainer"); out[#out + 1] = tostring(T.running() ~= nil)
    IsTradeskillTrainer = function() return false end; me.wx = 500; T.met("trainer"); out[#out + 1] = tostring(T.running() ~= nil)
    me.wx = 210; T.met("trainer"); out[#out + 1] = tostring(T.running() ~= nil)
    -- a quest focused before stays for later; one focused afterwards takes the arrow
    focus = 7; T.press("trainer"); look(0); focus = 8; look(); out[#out + 1] = tostring(T.running() ~= nil); focus = nil
    way = { map = 0, x = 5, y = 5 }; T.press("trainer"); look(); way = { map = 0, x = 6, y = 6 }; look(); way = nil
    T.press("trainer"); T.press("trainer"); out[#out + 1] = tostring(T.running() ~= nil)
    Q.cfg().on = false; T.press("trainer"); out[#out + 1] = tostring(Q.cfg().on); T.stop()
    class = 1; T.press("trainer"); out[#out + 1] = tostring(T.running() ~= nil); class = 9
    race, level = 95, 14; me.cont = 2521; T.press("trainer"); look(0); T.stop(); race, me.cont = 1, 0
    -- the innkeeper: one of the two at a time; it ends when that one talks to you, not somebody else in the inn
    T.press("trainer"); T.press("inn"); look(0); look(600); out[#out + 1] = T.running() .. " " .. UF.Grind.away()
    me.wx = 215; T.met("inn"); T.met("trainer"); out[#out + 1] = tostring(T.running()); me.wx = 226; T.met("inn"); out[#out + 1] = tostring(T.running())
    -- the button: under the game's own two, and gone with its switch
    local at = {}
    WorldMapFrame = { GetCanvasContainer = function() return "canvas" end, HookScript = function() end, IsShown = function() return true end,
        WorldMapTrackingOptionsButton = { IsShown = function() return true end }, WorldMapTrackingPinButton = { IsShown = function() return true end } }
    T.attach()
    local b = T._buttons().trainer
    for kind, one in pairs(T._buttons()) do one.SetPoint = function(_, p, rel, _, x, y) at[kind] = p .. rel .. x .. "," .. y end end
    T.place(); out[#out + 1] = at.trainer .. " " .. at.inn
    b.__scripts.OnClick(b); out[#out + 1] = tostring(T.running() ~= nil)
    out[#out + 1] = at.prof
    -- professions: only yours are in the list; the trainers are those of your side who can still teach you something; it ends when that one talks to you
    local gp, gi, mu, rank, made, spots = GetProfessions, GetProfessionInfo, MenuUtil, 40, nil, G.data
    local old = G.data()
    old.P = { [197] = { { "Jo", 0, 300, 0, "A", 150 }, { "Ex", 0, 400, 0, "A", 225 }, { "Orc", 0, 210, 0, "H" }, { "Art", 0, 900, 0, "AH" } }, [186] = { { "Digger", 0, 100, 0, "A" } } }
    G.data = function() return old end
    GetProfessions = function() return 4, nil, nil, 9 end
    GetProfessionInfo = function(i) if i == 4 then return "Tailoring", 136249, rank, 150, 1, 0, 197 end return "Archaeology", 1, 1, 75, 1, 0, 794 end
    MenuUtil = { CreateContextMenu = function(_, gen) made = {}; gen(nil, { CreateTitle = function(_, s) made.title = s end, CreateButton = function(_, s, fn) made[#made + 1] = { s, fn } end }) end }
    T.stop(); me.wx = 0
    local p = T._buttons().prof
    p.__scripts.OnClick(p); out[#out + 1] = #made .. made[1][1]; made[1][2]()
    local function prof() G.invalidate(); G.again(); local a = G.search(); out[#out + 1] = a and a.mode == "prof" and a.point.label:match("^[^,]+") .. " " .. math.floor(a.yards) or "none" end
    prof(); rank = 150; prof(); rank = 225; prof(); rank = 40
    me.wx = 100; T.met("prof"); out[#out + 1] = tostring(T.running())
    T.press("prof", 186); prof(); me.wx = 300; T.met("prof"); out[#out + 1] = tostring(select(2, T.running()))      -- another profession takes over; somebody else's window
    p.__scripts.OnClick(p); out[#out + 1] = tostring(made[1][1]:find("on the way") ~= nil)
    me.wx = 104; T.met("prof"); out[#out + 1] = tostring(T.running())
    GetProfessions = function() end; p.__scripts.OnClick(p); out[#out + 1] = tostring(#made)
    GetProfessions, GetProfessionInfo, MenuUtil, G.data, me.wx = gp, gi, mu, spots, 0
    T.press("trainer")
    T.toggle("trainer"); out[#out + 1] = tostring(T.running() ~= nil) .. tostring(T.enabled("trainer")) .. at.inn; T.toggle("trainer"); out[#out + 1] = tostring(T.enabled("trainer"))
    WorldMapFrame, UF.say, UF.Crossing.sooner, IsTradeskillTrainer = realMap, say, sooner, craft
    for _, n in ipairs(names) do G[n] = kept[n] end
    UbermocForeverDB = realDB
    G.invalidate(); G.again()
    return table.concat(out, " | ")
end""")()
print("class trainer:", r)
assert str(r) == ("none | Goldshire 200 | Goldshire 390 | Stormwind 380 | Stormwind 6 | Stormwind 30 | truethe way to your class trainer | Starter 10 | Goldshire 140 | Stormwind 940 | "
                  "true | true | false | Goldshire 200 | none | false | Goldshire 200 | waypoint | false | true | false | Isle 5 | Farley 230 | Wiley 100 | inn the way to an innkeeper | inn | nil | TOPRIGHTcanvas-4,-98 TOPRIGHTcanvas-4,-130 | true | TOPRIGHTcanvas-4,-162 | 1|T136249:18|t Tailoring 40/150 | Tailoring trainer: Jo 300 | Tailoring trainer: Ex 400 | Tailoring trainer: Art 900 | prof | Mining trainer: Digger 0 | 186 | false | nil | 12 | falsefalseTOPRIGHTcanvas-4,-98 | true"), r
print("Class trainers and innkeepers: the buttons on the world map lead to the nearest one, again as you move, and end there: OK")

# In a dungeon the game's own look for friendly players, with its level; name only again outside
r = lua.eval("""function()
    local N, real, out = UbermocForever.Nameplates, UbermocForeverDB, {}
    local get, set, inst, lock, kind = GetCVar, SetCVar, IsInInstance, InCombatLockdown, "none"
    local fight, wrote = false, {}
    UbermocForeverDB = { plates = { friendly = true, enemy = true } }
    GetCVar, SetCVar = function() return "0" end, function(_, v) wrote[#wrote + 1] = v end
    IsInInstance, InCombatLockdown = function() return kind ~= "none", kind end, function() return fight end
    local function go(k, ev) kind = k; N._frame.__scripts.OnEvent(N._frame, ev or "PLAYER_ENTERING_WORLD") end
    go("party"); wrote[#wrote + 1] = "on"; go("none"); N.toggleDungeon()      -- as it comes: name only in there too
    go("none"); go("party"); go("raid"); go("pvp"); go("none")
    fight = true; go("party"); wrote[#wrote + 1] = tostring(N.pending); fight = false; go("party", "PLAYER_REGEN_ENABLED")      -- waits for the end of a fight
    N.toggleDungeon(); N.toggleDungeon()
    wrote[#wrote + 1] = UbermocForeverDB.plates.prevOnlyName
    N.toggle("friendly"); wrote[#wrote + 1] = tostring(UbermocForeverDB.plates.prevOnlyName)      -- off: your own value, in a dungeon too
    IsInInstance = function() error("no") end; wrote[#wrote + 1] = tostring(N.inDungeon())
    GetCVar, SetCVar, IsInInstance, InCombatLockdown, UbermocForeverDB = get, set, inst, lock, real
    return table.concat(wrote, ",")
end""")()
print("dungeon levels:", r)
assert str(r) == "1,on,1,1,1,0,0,1,1,true,0,1,0,0,0,nil,false", r
print("Friendly level in dungeons: name only as it comes; switched on, the game's own there and name only outside, never in a fight: OK")

# Why a friendly player's level is missing: written down for the first few, no names
r = lua.eval("""function()
    local PL, W, db, out = UbermocForever.PlateLevel, UbermocForever.PlateLook, UbermocForever.DB(), {}
    local after, lvl, isp, inst, piece, wait = C_Timer.After, UnitLevel, UnitIsPlayer, IsInInstance, PL.piece, {}
    C_Timer.After = function(_, fn) wait[#wait + 1] = fn end
    UnitLevel, UnitIsPlayer, IsInInstance = function() return 14 end, function() return true end, function() return true, "party" end
    local fs = { IsShown = function() return true end, IsVisible = function() return false end, GetStringWidth = function() return 12.345 end,
        GetStringHeight = function() return 18 end, GetLeft = function() error("no") end }
    local uf = { GetLeft = function() return 100 end, GetEffectiveAlpha = function() return 0.4 end }
    PL.piece = function(f) return f == uf and { fs = fs } or nil end
    W.again(); W.closed(); W.closed()
    for i = 1, 9 do W.look(i == 2 and {} or uf, "nameplate1") end
    for _, fn in ipairs(wait) do fn() end
    local k = db.plateLook
    local a, b = k[1], k[2]
    out[1] = k.closed .. k.where .. #k
    out[2] = a.player .. a.level .. a.made .. a.shown .. a.visible .. a.wide .. "x" .. a.high .. a.left .. a.plateLeft .. " " .. a.alpha
    out[3] = b.made .. tostring(b.shown)
    W.again(); db.plateLook = nil
    PL.piece, C_Timer.After, UnitLevel, UnitIsPlayer, IsInInstance = piece, after, lvl, isp, inst
    return table.concat(out, " | ")
end""")()
print("plate look:", r)
assert str(r).startswith("2party6 | true14") and "truefalse12.35x18" in str(r) and "error100" in str(r) and str(r).endswith("| falsenil"), r

# The group finder: listed with A, the game's own search is held back (it would be refused and leave the list spinning), and the refresh button gets the highlight
r = lua.eval("""function()
    local UF, G, out = UbermocForever, UbermocForever.GameNav, {}
    local after, timers, restore = C_Timer.After, {}, G.restore
    C_Timer.After = function(s, fn) timers[#timers + 1] = { s = s, fn = fn } end
    local function run(s) local now = timers; timers = {}; for _, x in ipairs(now) do if x.s <= s then x.fn() else timers[#timers + 1] = x end end end
    local visible, drawn = true, 0
    local br = { searching = false, RefreshButton = "refresh", IsVisible = function() return visible end }
    br.UpdateResults = function(self) drawn = drawn + 1; self.seen = self.searching end
    LFGBrowseFrame = br
    local function say() out[#out + 1] = tostring(br.searching) .. tostring(G.restore) .. drawn end
    G.restore = nil
    G.holdSearch(); say()
    G._finder.__scripts.OnEvent(G._finder, "LFG_LIST_ACTIVE_ENTRY_UPDATE"); say(); run(0); say()      -- only after the game's own handlers
    G.restore = nil; run(10); say()                                                                  -- the late timer does nothing any more
    visible = false; G.holdSearch(); run(5); say(); run(10); say()                                    -- no answer: let go
    br.searching = true; G.holdSearch(); out[#out + 1] = tostring(G.held); br.searching = false       -- a search of the game's own is left alone
    G._finder.__scripts.OnEvent(G._finder, "LFG_LIST_ACTIVE_ENTRY_UPDATE"); out[#out + 1] = tostring(#timers)
    LFGBrowseFrame = nil; G.holdSearch(); out[#out + 1] = tostring(G.held)
    C_Timer.After, G.restore = after, restore
    return table.concat(out, " | ")
end""")()
print("group finder:", r)
assert str(r) == "truenil0 | truenil0 | falserefresh1 | falsenil1 | truenil1 | falsenil2 | nil | 0 | nil", r
assert 'if f == _G.LFGListingFramePostButton then UF.try("Group finder, list yourself", G.holdSearch) end' in open("Ubermoc-Forever/GameNav.lua").read()
print("Group finder: listing yourself with A no longer leaves the list searching for ever: OK")

# Dungeon maps (BossMap.lua, DungeonMaps.lua): every dungeon of the list has one, every boss lies on a floor of it, the window with the controller
r = L("""function()
    local UF = UbermocForever
    local M, out = UF.BossMap, {}
    local saved = { IsInInstance, GetInstanceInfo, GetSubZoneText, WorldMapFrame, UF.Grind.go, UF.QuestGuide.player, time, InCombatLockdown, C_Texture, INSTANCE_RESET_SUCCESS }
    local missing, bad, parts = 0, 0, 0
    for _, d in ipairs(UF.DUNGEONS) do if not M.named(d[6]) then missing = missing + 1 end end
    for _, d in ipairs(UF.DUNGEON_MAPS) do
        if #d.bosses < 1 or #d.bosses > M.ROWS then bad = bad + 1 end
        for _, b in ipairs(d.bosses) do if not d.floors[b[1]] or b[2] < 0 or b[2] > 10000 or b[3] < 0 or b[3] > 10000 or b[4] == "" then bad = bad + 1 end end
        for _, f in ipairs(d.floors) do
            if f.art and #f.art ~= 12 then bad = bad + 1 end
            if not f.art and not f.parts then parts = parts + 1 end
            for p in (f.parts or ""):gmatch("[^;]+") do
                local n = select(2, p:gsub(",", "")) + 1
                if n ~= 6 and n ~= 14 or not p:match("^[%d%.,%-]+$") then bad = bad + 1 end
            end
        end
    end
    out[#out + 1] = #UF.DUNGEON_MAPS .. "/" .. missing .. "/" .. bad .. "/" .. parts
    -- in the Deadmines the world map brings ours; B leaves the game's map open, and closing that one closes ours
    local inside, clock, went = 36, 1000, nil
    IsInInstance = function() return inside ~= nil, inside and "party" or "none" end
    GetInstanceInfo = function() return "x", "party", 1, "", 5, 0, false, inside end
    GetSubZoneText = function() return "" end
    time = function() return clock end
    InCombatLockdown = function() return false end
    UF.QuestGuide.player = function() return { level = 20 } end
    UF.Grind.go = function(d) went = d[6] end
    UF.DB().bossKills = nil
    local hooks = {}
    WorldMapFrame = { HookScript = function(_, e, fn) hooks[e] = fn end }
    M.attached = nil; M.attach()
    local before = UF.Nav.Count()
    hooks.OnShow()
    local win, rows, pins, map = M._parts()
    local top = UF.Nav._stack[#UF.Nav._stack].map
    local function now() local d, f, p = M._now(); return UF.DUNGEON_MAPS[d].key .. f .. ":" .. tostring(p) end
    out[#out + 1] = now() .. tostring(win:IsShown()) .. rows[1].name:GetText() .. "," .. rows[2].sort:GetText() .. #map.tiles .. tostring(pins[1]:IsShown()) .. tostring(pins[5]:IsShown())
    for _ = 1, 4 do top.PADDDOWN() end; out[#out + 1] = now() .. tostring(pins[5]:IsShown()) .. tostring(win.note:GetText():find("Mr. Smite", 1, true) ~= nil)
    top.PADRSHOULDER(); out[#out + 1] = now()
    -- the first boss dies: a tick, and the next time the one after it is up; after half an hour away it counts as back
    M.event("ENCOUNTER_END", 2741, "", 1, 5, 1); M.event("ENCOUNTER_END", 2742, "", 1, 5, 0)
    out[#out + 1] = win.count:GetText() .. tostring(pins[1].tick:IsShown()) .. tostring(pins[3].tick:IsShown())
    top.PAD2(); out[#out + 1] = tostring(win:IsShown()) .. (UF.Nav.Count() - before)
    hooks.OnShow(); out[#out + 1] = now(); hooks.OnHide(); out[#out + 1] = tostring(win:IsShown())
    clock = 1500; M.event("PLAYER_ENTERING_WORLD"); out[#out + 1] = M.dead(UF.DUNGEON_MAPS[M.named("The Deadmines")])
    clock = 4000; M.event("PLAYER_ENTERING_WORLD"); out[#out + 1] = M.dead(UF.DUNGEON_MAPS[M.named("The Deadmines")])
    -- a reset seen from outside forgets them too
    M.event("ENCOUNTER_END", 2741, "", 1, 5, 1); inside = nil; INSTANCE_RESET_SUCCESS = "%s has been reset."
    M.event("CHAT_MSG_SYSTEM", "You are rested."); out[#out + 1] = M.dead(UF.DUNGEON_MAPS[M.named("The Deadmines")])
    M.event("CHAT_MSG_SYSTEM", "The Deadmines has been reset."); out[#out + 1] = M.dead(UF.DUNGEON_MAPS[M.named("The Deadmines")])
    -- the wing by the name of the place; outside the map key is the game's own, and the window opens on one for your level, with the way to its entrance
    inside = 189; GetSubZoneText = function() return "Armory" end; hooks.OnShow(); out[#out + 1] = now(); hooks.OnHide()
    inside = nil; hooks.OnShow(); out[#out + 1] = tostring(win:IsShown())
    M.open(); out[#out + 1] = now(); top.PADDRIGHT(); out[#out + 1] = now(); top.PADDLEFT(); top.PAD1(); out[#out + 1] = tostring(went)
    M.open(M.named("City of Dalaran"), 2); out[#out + 1] = now() .. tostring(win.none:IsShown())
    M.open(M.named("Ragefire Chasm")); out[#out + 1] = tostring(win.none:IsShown()) .. tostring(win.wrong[1]:IsShown())
    -- every map can be drawn
    local before2 = select(2, UF.failures()); local fails = #before2
    for _ = 1, #UF.DUNGEON_MAPS do top.PADDRIGHT(); for _ = 1, 7 do top.PADRSHOULDER() end end
    out[#out + 1] = #select(2, UF.failures()) - fails .. now():match("^%a+"); top.PAD2()
    -- switched off, the map key is the game's own in there too
    inside = 36; M.toggle(); hooks.OnShow(); out[#out + 1] = tostring(win:IsShown()); M.toggle()
    UF.DB().bossKills = nil; M.attached = nil
    IsInInstance, GetInstanceInfo, GetSubZoneText, WorldMapFrame, UF.Grind.go, UF.QuestGuide.player, time, InCombatLockdown, C_Texture, INSTANCE_RESET_SUCCESS = table.unpack(saved, 1, 10)
    return table.concat(out, " | ")
end""")()
assert str(r) == ("43/0/0/4 | deadmines1:1trueRhahk'Zor,rare12truefalse | deadmines2:5truetrue | deadmines1:1 | 1 of 8 downtruefalse | false0 | deadmines1:3 | false | 1 | 0 | 1 | 0 | sm_armory1:1 | false | wailingcaverns1:1 | shadowfang1:1 | Wailing Caverns | dalaran2:1true | falsetrue | 0ragefire | false"), r
print("Dungeon maps: every dungeon, every boss on a floor, the window with the controller, bosses ticked off and forgotten: OK")

# The game's ready windows (a battleground, a dungeon group): A and B are theirs a moment after they come up, B leaves the queue
r = L("""function()
    local G, out, time, clock = UbermocForever.GameNav, {}, GetTime, 100
    local up, leave = false, true
    GetTime = function() return clock end
    local function button(name, is) return { IsVisible = function() return up and is() end, IsShown = function() return up and is() end, GetText = function() return name end } end
    PVPReadyDialog = { IsShown = function() return up end }
    PVPReadyDialogEnterBattleButton = button("Enter Battle", function() return true end)
    PVPReadyDialogLeaveQueueButton = button("Leave Queue", function() return leave end)
    local function now()
        local w, yes, no = G.ready()
        local list, pop = G.windows()
        out[#out + 1] = w and yes:GetText() .. "/" .. (no and no:GetText() or "-") .. tostring(pop == PVPReadyDialog and list[1] == pop and #list == 1) or "-" .. tostring(pop == PVPReadyDialog)
    end
    now(); up = true; now(); clock = 100.5; now(); clock = 100.7; now()
    leave = false; now(); up = false; now(); up = true; now()                 -- a rated match has no way out; the next one waits again
    PVPReadyDialog, PVPReadyDialogEnterBattleButton, PVPReadyDialogLeaveQueueButton = nil, nil, nil
    -- after the yes of a dungeon the same window shows who is ready: nothing to press, so it takes no buttons
    LFGDungeonReadyPopup = { IsShown = function() return true end }; clock = 200; now(); clock = 201; now(); LFGDungeonReadyPopup = nil
    GetTime = time; G.ready()
    return table.concat(out, " | ")
end""")()
assert str(r) == "-false | -false | -false | Enter Battle/Leave Queuetrue | Enter Battle/-true | -false | -false | -true | -true", r
print("Battleground and dungeon ready windows: A accepts, B leaves the queue, neither in the first moment: OK")

# The lists on the world map, the bags window's menu, and Y on a macro
r = L("""function()
    local UF, out = UbermocForever, {}
    local G, T, FB, MM, real = UF.QuestGuide, UF.Trainers, UF.FullBags, UF.MapMenu, UbermocForeverDB
    UbermocForeverDB = { seedChecked = true }
    local after, menu, zones, wm, ran = C_Timer.After, T.menu, G.zones, WorldMapFrame, nil
    C_Timer.After = function(_, fn) fn() end
    local data = G.data
    G.data = function() return { Q = {} } end
    G.zones = function() return { { map = 1, name = "Hills", count = 9, low = 10, high = 14 } } end
    T.menu = function(_, list) ran = menuOf(list) end
    WorldMapFrame = { GetCanvasContainer = function() return "canvas" end, IsShown = function() return true end, SetMapID = function(_, id) out[#out + 1] = "map" .. id end }
    local kept = UF.Leveling.enabled; UF.Leveling.enabled = function() return false end
    local m = menuOf(MM.entries); out[#out + 1] = table.concat(m.text, ",")
    m.run["Best zones for my level"](); out[#out + 1] = table.concat(ran.text, ","); ran.run[ran.text[2]]()
    m.run["Goes to: Everything"](); out[#out + 1] = tostring(ran.is["Everything"]()) .. tostring(ran.is["Ready to turn in"]()); ran.run["Ready to turn in"](); out[#out + 1] = G.onlyName() .. tostring(ran.is["Everything"]())
    G.setOnly("all"); out[#out + 1] = G.onlyName()
    m.run["Choose the buttons here"](); out[#out + 1] = #ran.text .. tostring(ran.is["Nearest innkeeper"]()); ran.run["Nearest innkeeper"](); out[#out + 1] = tostring(ran.is["Nearest innkeeper"]())
    T.toggleAll(); out[#out + 1] = tostring(T.on()); T.toggleAll(); out[#out + 1] = tostring(T.on())
    -- the zone whose quests go: that one is asked about
    local ask, all, asked = G.Drop.ask, G.Drop.zones, nil
    G.Drop.zones = function() return { { name = "Westfall", quests = { 1, 2 } }, { name = "Elwynn", quests = { 3 } } } end
    G.Drop.ask = function() asked = G.Drop.zone().name end
    m.run["Drop unfinished quests of a zone"](); ran.run[ran.text[3]](); out[#out + 1] = tostring(ran.text[3]) .. ":" .. tostring(asked)
    G.Drop.ask, G.Drop.zones, G.Drop.chosen = ask, all, nil
    UF.Leveling.enabled = kept
    -- the bags window
    FB.setNever(5001, "Old Boot", true)
    local b = menuOf(FB.bagMenu, "owner"); out[#out + 1] = table.concat(b.text, ",")
    b.run["Never destroy list (1)"](); out[#out + 1] = table.concat(ran.text, ","); ran.run["Old Boot"](); out[#out + 1] = tostring(FB.neverCount())
    -- a macro of the macro window, and an empty place in it
    local gm, sel = GetMacroInfo, {}
    GetMacroInfo = function(i) if i == 122 then return "Fear" end end
    MacroFrame = { MacroSelector = sel, IsShown = function() return true end, GetMacroDataIndex = function(_, i) return 120 + i end }
    local function at(i) return { selectorFrame = sel, GetElementData = function() return i end } end
    out[#out + 1] = tostring(UF.ItemMenu.kind(at(2))) .. tostring((UF.ItemMenu.macroOf(at(2)))) .. tostring((UF.ItemMenu.kind(at(3))))
    MacroFrame, GetMacroInfo = nil, gm
    C_Timer.After, T.menu, G.zones, G.data, WorldMapFrame, UbermocForeverDB = after, menu, zones, data, wm, real
    G.again()
    return table.concat(out, " | ")
end""")()
print("map list:", r)
assert str(r) == ("[Where to go],Best zones for my level,Dungeons and grinding spots,Dungeon quests and their chains,Dungeon and raid maps,Professions: level up, shop, make money,[Quest arrow],Goes to: Everything,[Quests and map],Drop unfinished quests of a zone,"
                  "Flight paths I have not found,Choose the buttons here | [Best zones for my level],Hills  9 quests, level 10 to 14 | map1 | truefalse | Ready to turn infalse | Everything | 9true | false | false | true | "
                  "Elwynn  1:Elwynn | [Ubermoc Forever],Look for upgrades in my bags,Never destroy list (1) | [Never destroy: press one to take it off],Old Boot,Back to how it came | 0 | macro122nil"), r
print("The list on the world map, the menu of the bags window, Y on a macro: OK")

# The quests of a dungeon with their chains (DungeonQuests.lua)
r = L("""function()
    local UF = UbermocForever
    local M, V, G, out = UF.DungeonQuests, UF.Grind, UF.QuestGuide, {}
    local names = { "here", "world", "data", "waypoint", "focused", "picked", "logQuests", "targetsFor", "player", "pickupPoints" }
    local kept, dungeons, quests, log0, say, lock, after = {}, UF.DUNGEONS, UF.DUNGEON_QUESTS, C_QuestLog, UF.say, InCombatLockdown, C_Timer.After
    for _, n in ipairs(names) do kept[n] = G[n] end
    local done, have, ready, said, level = {}, {}, {}, nil, 15
    UF.say = function(s) said = s end
    InCombatLockdown = function() return false end
    local me = { map = 0, cont = 0, wx = 0, wy = 0 }
    UF.DUNGEONS = { { 0, 90000, 0, 10, 20, "Mine", 1, home = "N" }, { 0, 90000, 0, 10, 20, "Empty", 2, home = "N" } }
    UF.DUNGEON_QUESTS = { [1] = { { 1, "Alone", 15, 10, 0, 0 }, { 5, "Five", 15, 10, 0, 0 }, { 8, "Eight", 18, 17, 0, 0 }, { 9, "Found", 15, 10, 0, 0 } } }
    local function q(n, more) more = more or {}; more.n, more.r, more.s = n, more.r or 1, more.s or { { 1 } }; return more end
    -- Five comes after Four and (Three or Other); Three after Two; Other is for the other side; Loop and Two name each other
    local Q = { [1] = q("Alone"), [2] = q("Two", { ps = { 7 } }), [3] = q("Three", { ps = { 2 } }), [4] = q("Four"), [5] = q("Five", { pg = { 4 }, ps = { 6, 3 } }), [6] = q("Other", { ra = 2 }),
        [7] = q("Loop", { ps = { 2 } }), [8] = q("Eight", { r = 17 }), [9] = q("Found", { s = { nil, nil, { 5 } } }) }
    G.data = function() return { Q = Q, N = { [1] = { n = "Ann" } }, O = {}, I = { [5] = { n = "Old Map" } } } end
    local at = { [1] = 100, [2] = 200, [3] = 300, [4] = 400, [5] = 500, [7] = 700, [8] = 800 }
    G.pickupPoints = function(ids) return { { map = 0, x = at[ids[1]], y = 0, quest = ids[1], kind = "pickup", label = "Pick up " .. ids[1] } } end
    G.here, G.world = function() return me end, function(m, x, y) return m, x, y end
    G.waypoint, G.focused, G.picked = function() end, function() end, function() return false end
    G.player = function() return { level = level, race = 1, class = 1, faction = "A" } end
    G.logQuests = function() local l = {}; for id in pairs(have) do l[#l + 1] = id end return l end
    G.targetsFor = function(id) return { { map = 0, x = at[id] + 50, y = 0, quest = id, kind = "kill", label = "Do " .. id } } end
    C_QuestLog = { IsQuestFlaggedCompleted = function(id) return done[id] or false end, IsOnQuest = function(id) return have[id] or false end, IsComplete = function() return false end,
        ReadyForTurnIn = function(id) return ready[id] or false end }
    Q[2].ps = nil; Q[7].ps = { 2 }
    local function chain(id) local l = {}; for i, s in ipairs(M.chain(id, G.player())) do l[i] = s.q.n .. ":" .. s.state end return table.concat(l, ">") end
    out[#out + 1] = chain(5)
    Q[2].ps = { 7 }; out[#out + 1] = tostring(#M.chain(5, G.player()) < 7); Q[2].ps = nil           -- a circle in the data does not hang
    M.open(UF.DUNGEONS[1])
    local win, rows, steps = M._parts()
    local top = UF.Nav._stack[#UF.Nav._stack].map
    local function left() local l = {}; for i, r in ipairs(rows) do if r:IsShown() then l[#l + 1] = r.name:GetText() .. "=" .. r.info:GetText() end end return table.concat(l, ",") end
    out[#out + 1] = left()
    top.PADDDOWN(); out[#out + 1] = steps[4].name:GetText() .. steps[4].info:GetText() .. " " .. win.words:GetText()
    -- A: the nearest open step, then the next, until you have the quest
    local function look() G.invalidate(); G.again(); local a = G.search(); out[#out + 1] = a and a.mode == "dungeon" and a.point.label or "-" end
    top.PAD1(); look(); out[#out + 1] = V.away()
    have[2] = true; look(); have[2], done[2] = nil, true; look(); done[3] = true; look(); done[4] = true; look()
    M.refresh(); out[#out + 1] = left()
    have[5] = true; look(); out[#out + 1] = tostring(said) .. tostring((V.run())); M.refresh()
    top.PAD1(); out[#out + 1] = said                                      -- you have it: nothing to lead to
    top.PADDDOWN(); top.PAD1(); out[#out + 1] = said .. tostring((V.run()))      -- too high yet
    top.PADDDOWN(); top.PAD1(); out[#out + 1] = said .. tostring((V.run()))      -- starts from an item
    top.PADDUP(); top.PADDUP(); top.PADDUP(); top.PAD1(); look(); top.PAD1(); out[#out + 1] = tostring((V.run()))      -- and stop
    top.PAD3(); look(); top.PAD3(); out[#out + 1] = tostring((V.run()))
    top.PADDRIGHT(); out[#out + 1] = tostring(win.none:IsShown()) .. left(); top.PAD1(); top.PAD3(); top.PAD2(); out[#out + 1] = tostring(win:IsShown())
    out[#out + 1] = table.concat({ M.part(10, 5, 15) }, "-") .. " " .. table.concat({ M.part(40, 20, 15) }, "-") .. " " .. table.concat({ M.part(40, 39, 15) }, "-")
    for _, n in ipairs(names) do G[n] = kept[n] end
    UF.DUNGEONS, UF.DUNGEON_QUESTS = dungeons, quests
    -- every quest of every dungeon for both sides: each has a chain that ends with it, and no error
    local bad, longest, hidden = 0, 0, 0
    local saw = {}
    for _, who in ipairs({ { 1, 1, "A" }, { 2, 1, "H" }, { 5, 9, "H" }, { 4, 11, "A" } }) do
        local p = { level = 60, race = who[1], class = who[2], faction = who[3], side = who[3] }
        done, have = {}, {}
        for _, d in ipairs(UF.DUNGEONS) do for _, e in ipairs(M.list(d, p)) do
            longest = math.max(longest, #e.chain)
            local todo = M.now(e.chain)
            if e.chain[#e.chain].id ~= e.id or #todo == 0 and not M.why(e.chain) then bad = bad + 1; saw[#saw + 1] = who[3] .. e.name end
        end end
    end
    out[#out + 1] = bad .. "/" .. longest .. " " .. table.concat(saw, ";")
    C_QuestLog, UF.say, InCombatLockdown = log0, say, lock
    G.invalidate(); G.again()
    return table.concat(out, " | ")
end""")()
print("dungeon quests:", r)
assert str(r) == "Four:open>Two:open>Three:locked>Five:locked | true | Alone=Pick it up,Five=Step 1 of 4,Eight=From level 17,Found=From an item | Five Next: pick up Four from Ann, map 0. | Pick up 2 | the way to Five | Do 2 | Pick up 3 | Pick up 4 | Pick up 5 | Alone=Pick it up,Five=Step 4 of 4,Eight=From level 17,Found=From an item | - | You have Five now. The quest arrow goes on as before.nil | You have it. It is done in the dungeon. | Eight can be taken from level 17.nil | Found starts from an item you find (Old Map), so there is nobody to lead you to.nil | Pick up 1 | nil | Pick up 1 | nil | true | false | 1-10 17-31 26-40 | 0/26 ", r
print("Dungeon quests: the chain of each, where you are in it, and the arrow from pickup to pickup: OK")

# The button hints inside a window (Hints.lua): stand-ins with real sizes, the text 6 wide a letter
r = L("""function()
    local UF, out = UbermocForever, {}
    local H, make = UF.Hints, CreateFrame
    local function show(p)
        if not p then return "outside" end
        local l = {}
        for _, x in ipairs(p) do local k = {}; for pad, t in pairs(x.texts) do k[#k + 1] = pad:gsub("PAD", "") .. "=" .. t end; table.sort(k); l[#l + 1] = math.floor(x.gap.l) .. "-" .. math.floor(x.gap.r) .. ":" .. table.concat(k, ",") end
        return table.concat(l, " ")
    end
    local function box(l, b, w, h, more)
        local f = { IsShown = function() return true end, GetCenter = function() return l + w / 2, b + h / 2 end, GetWidth = function() return w end, GetHeight = function() return h end,
            GetEffectiveScale = function() return 1 end, IsForbidden = function() return false end, IsMouseEnabled = function() return false end,
            GetRegions = function() end, GetChildren = function() end, GetFrameStrata = function() return "MEDIUM" end, GetFrameLevel = function() return 5 end }
        for k, v in pairs(more or {}) do f[k] = v end
        return f
    end
    local mouse = { IsMouseEnabled = function() return true end }
    -- a window like the game's: a title in the middle, a button at the bottom right, content above the bar
    local function window(w, bar, title)
        local words = box(100 + 58, 485, w - 82, 12, { GetStringWidth = function() return title end })
        local kids = { box(100 + w - 90, 104, 80, 22, mouse), box(100, 200, w, 300, mouse) }
        local f = box(100, 100, w, 400, { TitleContainer = box(158, 479, w - 82, 20, { GetRegions = function() return words end }) })
        f.Inset = box(104, bar and 126 or 104, w - 10, 300)
        kids[#kids + 1] = f.TitleContainer; kids[#kids + 1] = f.Inset
        f.GetChildren = function() return table.unpack(kids) end
        return f
    end
    local function width(t) local n = 0; for _, x in pairs(t) do n = n + 20 + 6 * #x end return n end
    local bag = { PAD1 = "Select", PAD2 = "Close", PAD3 = "Use", PAD4 = "Options", PADLTRIGGER = "", PADRTRIGGER = "Scroll", PADDUP = "Move" }
    local function try(w, t) return show(H.pack(H.units(t, width), H.lanes(w))) end
    out[#out + 1] = try(window(700, true, 80), bag)                  -- all in the bottom bar, left of the button
    out[#out + 1] = try(window(1000, false, 80), bag)                -- no bar: beside the title
    out[#out + 1] = try(window(338, true, 60), bag)                  -- narrow: what matters first
    out[#out + 1] = try(window(178, false, 60), bag)                 -- a bag: no room for Use and Options
    local s = H.short(bag); out[#out + 1] = tostring(s.PADDUP) .. tostring(s.PAD1) .. s.PAD3 .. s.PADRTRIGGER .. tostring(H.short({ PADDUP = "Move" }).PADDUP)
    -- drawn, hidden, and the switch
    local w = window(700, true, 80)
    out[#out + 1] = tostring(H.show(w, bag, true)) .. tostring((H._parts()):IsShown()) .. tostring(H.show(w, bag, false))
    H.hide(); out[#out + 1] = tostring((H._parts()):IsShown())
    H.toggle(); out[#out + 1] = tostring(H.show(w, bag, true)); H.toggle()
    UF.DB().hintsInside = nil
    return table.concat(out, " | ")
end""")()
assert str(r) == "10-604:1=Select,2=Close,3=Use,4=Options,DUP=Move,LTRIGGER=,RTRIGGER=Scroll | 64-471:1=Select,2=Close,3=Use,4=Options,DUP=Move,LTRIGGER=,RTRIGGER=Scroll | 10-242:3=Use,4=Options,LTRIGGER=,RTRIGGER=Scroll | outside | nilnilUseScrollMove | truetruetrue | false | false", r
print("Button hints inside the window: in the free room of the bottom bar or the title bar, outside only when there is none: OK")

# The profession guide (Crafting.lua): small made-up professions with prices of our own, then every real one from 1 to 300
r = L("""function()
    local UF = UbermocForever
    local C, T, out = UF.Crafting, UF.Trainers, {}
    local d, after, say, lock = UF.DB(), C_Timer.After, UF.say, InCombatLockdown
    local K = { C_Item = rawget(_G, "C_Item"), C_AuctionHouse = rawget(_G, "C_AuctionHouse"), C_TradeSkillUI = rawget(_G, "C_TradeSkillUI"), C_MerchantFrame = rawget(_G, "C_MerchantFrame"), C_CurrencyInfo = rawget(_G, "C_CurrencyInfo"),
        securecallfunction = rawget(_G, "securecallfunction"),
        MerchantFrame = rawget(_G, "MerchantFrame"), AuctionHouseFrame = rawget(_G, "AuctionHouseFrame"), AuctionHouseFrameMixin = rawget(_G, "AuctionHouseFrameMixin"), ProfessionsFrame = rawget(_G, "ProfessionsFrame"),
        GetMerchantNumItems = rawget(_G, "GetMerchantNumItems"), GetMerchantItemID = rawget(_G, "GetMerchantItemID"), GetMerchantItemMaxStack = rawget(_G, "GetMerchantItemMaxStack"), BuyMerchantItem = rawget(_G, "BuyMerchantItem"), GetMoney = rawget(_G, "GetMoney"), StaticPopup_Show = rawget(_G, "StaticPopup_Show") }
    local of, count, profs, start, recipes, items = UF.Prices.of, UF.Prices.count, T.professions, T.start, UF.RECIPES[197], UF.RECIPE_ITEMS
    local price, bag, mine, said, later, popup, bought, asked = {}, {}, {}, nil, {}, nil, {}, {}
    InCombatLockdown = function() return false end
    C_Timer.After = function(_, f) later[#later + 1] = f end
    local function run() while #later > 0 do table.remove(later, 1)() end end
    UF.say = function(s) said = s end
    UF.Prices.of = function(id) if price[id] then return price[id][1], price[id][2], 0 end end
    UF.Prices.count = function() return 1, 1 end
    T.professions = function() return mine end
    T.start = function(kind, line) asked[#asked + 1] = kind .. line; return true end
    securecallfunction = function(f, ...) return f(...) end
    C_CurrencyInfo = nil
    C_Item = setmetatable({ GetItemCount = function(id) return bag[id] or 0 end, GetItemNameByID = function() end }, { __index = K.C_Item })
    -- with the real recipes: from 1 to 300 without a hole in all of them but mining
    price = setmetatable({}, { __index = function(_, id) return { 100 + id % 50, 9 } end })
    local holes, steps = 0, 0
    for line in pairs(UF.RECIPES) do
        if line ~= 186 then
            local at = 1
            for _, s in ipairs((C.route(line, 1))) do if s.from ~= at or s.crafts < s.to - s.from then holes = holes + 1 end at = s.to; steps = steps + 1 end
            if at ~= 300 then holes = holes + 1 end
            C.money(line, 1, true)
        end
    end
    out[#out + 1] = holes .. tostring(steps > 40)
    -- line 9197: cloth 1 (auction 10), thread 2 (vendor 5), bolt 3 = 2 cloth, shirt 4 = bolt + thread, cape 5 = 3 bolts from a trainer at 20, robe 6 from a vendor's recipe
    UF.RECIPES[9197] = "1|Bolt|3|1|1|10|20|a|0|0||1:2|Loom\\n2|Shirt|4|1|1|20|40|a|0|0||3:1,2:1|\\n3|Cape|5|1|20|60|80|t|50|0||3:3|\\n4|Robe|6|1|30|300|300|v|400|77|7,8|1:9|\\n5|Transmute: Air|1|1|1|300|300|a|0|0||2:1|"
    UF.RECIPE_ITEMS = "1|Cloth|1|\\n2|Thread|1|5\\n3|Bolt|4|\\n4|Shirt|20|\\n5|Cape|30|\\n6|Robe|40|"
    C._reset()
    price = { [1] = { 10, 500 }, [5] = { 200, 30 }, [6] = { 9999, 1 } }
    mine = { { line = 9197, name = "Sewing", rank = 1, max = 75 } }
    local route, M = C.route(9197, 1, 100)
    local l = {}; for _, s in ipairs(route) do l[#l + 1] = s.r.name .. s.from .. "-" .. s.to .. "x" .. s.crafts .. s.how end
    out[#out + 1] = table.concat(l, ",")
    out[#out + 1] = table.concat({ M.cost(3) }, "/", 1, 2) .. " " .. table.concat({ M.cost(2) }, "/") .. " " .. select(2, M.cost(99))
    -- the list: a bolt you have is used, bolts are made from cloth, what is in the mail counts
    bag[3] = 2; C.mail()[1] = 3
    local function list(steps_) local s, l = C.shopping(steps_, M), {}; for _, e in ipairs(s) do l[#l + 1] = e.n .. "x" .. C.itemName(e.id) .. e.from end return table.concat(l, ",") end
    out[#out + 1] = list({ { r = C.recipes(9197)[2], from = 1, to = 11, crafts = 10 } })
    bag[3] = nil; wipe(C.mail())
    l = {}; for _, s in ipairs(C.withRanks(route, 75)) do l[#l + 1] = s.rank or s.r.name end out[#out + 1] = table.concat(l, ",")
    -- money: after the cut, against a vendor; one for sale is no price; what you could learn only when asked
    local function money(all) local l = {}; for _, e in ipairs(C.money(9197, 40, all)) do l[#l + 1] = e.r.name .. e.where .. e.best .. (e.doubt and "?" or "") end return table.concat(l, ",") end
    out[#out + 1] = money() .. " " .. money(true)
    -- the deposit: about, then as the game says it, then by the share seen at the auction house; a better auction that a lost deposit eats is no better
    local function dep(id, n) local v, about = C.deposit(id, n); return v .. (about and "~" or "") end
    local cvar, long, answers = rawget(_G, "GetCVar"), 3, true; GetCVar = function() return tostring(long) end
    C_AuctionHouse = nil; l = { dep(5, 1), dep(1, 1) }
    C_AuctionHouse = { CalculateCommodityDeposit = function(id, i, n) if answers then return 7 * i * n end end }; l[#l + 1] = dep(5, 2)
    UF.RECIPE_ITEMS = UF.RECIPE_ITEMS .. "\\n4306|Silk|100|"; C._reset(); C.learnDeposit(); answers = false; l[#l + 1] = dep(4306, 10); long = 1; l[#l + 1] = dep(4306, 10); long = 9; l[#l + 1] = C.long()
    answers, long = true, 3; price[4] = { 24, 50 }; l[#l + 1] = money(); price[4] = nil
    out[#out + 1] = table.concat(l, " "); C_AuctionHouse, GetCVar, d.depositShare = nil, cvar, nil
    -- the window
    local g = UF.guid()
    C.open(1)
    local win, rows, lines, legend = C._parts()
    local top = UF.Nav._stack[#UF.Nav._stack].map
    local function left() local l = {}; for i, r in ipairs(rows) do if r:IsShown() then l[#l + 1] = r.name:GetText() .. "=" .. r.info:GetText() end end return table.concat(l, ",") end
    out[#out + 1] = left():sub(1, 60) .. " " .. lines[1].name:GetText() .. lines[1].info:GetText() .. " " .. win.words:GetText()
    local opened = {}
    C_TradeSkillUI = { OpenTradeSkill = function(l) opened[#opened + 1] = l end, OpenRecipe = function(s) opened[#opened + 1] = s end }
    top.PAD1(); run(); out[#out + 1] = table.concat(opened, "/") .. tostring(win:IsShown())
    C.open(2); top = UF.Nav._stack[#UF.Nav._stack].map
    local was = left(); top.PADRTRIGGER(); local gone = left(); top.PADLTRIGGER(); assert(gone ~= was and left() == was, "the triggers turn its pages")
    out[#out + 1] = left() .. " " .. d.shopList[g].line .. d.shopList[g].scope; top.PAD3(); top.PAD3(); out[#out + 1] = win.head:GetText() .. " " .. left()
    -- at the auction house: the item, the amount once the offers are there, and the next one after buying
    local did = {}
    AuctionHouseFrameMixin = { Event = { CommoditiesQuantitySelectionChanged = "Amount" } }
    AuctionHouseFrame = CreateFrame("Frame", nil, UIParent); AuctionHouseFrame:Show()
    AuctionHouseFrame.SetDisplayMode = function() end; AuctionHouseFrame.AuctionsTab = false
    AuctionHouseFrame.SelectBrowseResult = function(_, r) did[#did + 1] = "show" .. r.itemKey.itemID end
    AuctionHouseFrame.TriggerEvent = function(_, e, n) did[#did + 1] = e .. n end
    local known = false
    C_AuctionHouse = { MakeItemKey = function(id) return { itemID = id } end, GetItemKeyInfo = function() if not known then known = true; return nil end return { isCommodity = true } end, StartCommoditiesPurchase = function() end }
    UF.Prices.open = true
    local ev = function(...) C._event.__scripts.OnEvent(C._event, ...) end
    ev("AUCTION_HOUSE_SHOW"); run(); C.refresh()
    top.PAD1(); run(); ev("COMMODITY_SEARCH_RESULTS_UPDATED", 1); run(); ev("COMMODITY_SEARCH_RESULTS_UPDATED", 1); run()
    out[#out + 1] = table.concat(did, ",") .. " " .. said
    local want = (C.list())[1].n
    C.bought(1, want); run(); out[#out + 1] = tostring(C.mail()[1] == want) .. said
    -- the tab at the bottom, and ours among the tabs
    out[#out + 1] = tostring(C.tab(AuctionHouseFrame) ~= nil) .. tostring(C.tab(UIParent)); UF.Prices.open = nil
    -- a vendor: asks once, buys in stacks, not more than the money
    MerchantFrame = CreateFrame("Frame", nil, UIParent); MerchantFrame:Show()
    GetMerchantNumItems = function() return 2 end; GetMerchantItemID = function(i) return i == 1 and 2 or 8 end; GetMerchantItemMaxStack = function() return 20 end
    C_MerchantFrame = { GetItemInfo = function(i) return { price = i == 1 and 6 or 3, stackCount = 1, numAvailable = -1 } end }
    BuyMerchantItem = function(i, n) bought[#bought + 1] = i .. "x" .. n end
    local purse = 100000; GetMoney = function() return purse end
    StaticPopup_Show = function(w, a, b) popup = w .. ":" .. a .. ":" .. b end
    ev("MERCHANT_SHOW"); run(); out[#out + 1] = tostring(popup) .. " " .. C.asks(2); popup = nil
    ev("MERCHANT_SHOW"); run(); out[#out + 1] = tostring(popup)
    C.buyHere(); out[#out + 1] = table.concat(bought, ",") .. said; purse, bought = 1, {}; C.buyHere(); out[#out + 1] = #bought .. said
    C.toggle(); C.setList(9197, "rank"); popup = nil; ev("MERCHANT_SHOW"); run(); out[#out + 1] = tostring(popup) .. tostring(C.enabled()); C.toggle(); d.crafting = nil
    -- the money page, a profession you do not have, and one that gathers
    C.open(4, 9197); top = UF.Nav._stack[#UF.Nav._stack].map; out[#out + 1] = left(); top.PAD3(); out[#out + 1] = left()
    do      -- a bolt can be bought (25) or made (20): both stand there, the cheaper is used, A takes the other, and again goes back to the prices
        price[3] = { 25, 9 }; C.changed()
        local t_ = {}
        local function other() for i, r in ipairs(rows) do if r:IsShown() and r.name:GetText():find("^or ") then return i, r.name:GetText() .. "=" .. r.info:GetText() end end end
        local function at(i) top = UF.Nav._stack[#UF.Nav._stack].map; for _ = 1, 40 do top.PADDUP() end; for _ = 2, i do top.PADDDOWN() end end
        for page_ = 1, 2 do
            C.open(page_, 9197); C.refresh(); local i, x = other(); at(i); t_[#t_ + 1] = x .. " " .. win.side:GetText() .. ". " .. win.words:GetText()
            top.PAD1(); t_[#t_ + 1] = left():sub(1, 130) .. tostring(C.way(3)); i, x = other(); at(i); top.PAD1(); t_[#t_ + 1] = tostring(C.way(3))
        end
        C.hide(); price[3] = nil; d.matWay = nil; C.changed(); out[#out + 1] = table.concat(t_, " / ")
    end
    do      -- how many to make, what that takes, what vendors and the auction house are asked for, and one made is one less
        local b4, was = d.knownRecipes, d.shopList[g]; C.setList(9197, "rank")
        local all = {}; for _, r in ipairs(C.recipes(9197)) do all[r.spell] = true end; C.learned(9197, all); d.knownRecipes[g][9197] = all
        C.open(3, 9197); top = UF.Nav._stack[#UF.Nav._stack].map; local t_ = { left(), d.shopList[g].scope }
        top.PAD1(); top.PAD1(); t_[#t_ + 1] = left(); t_[#t_ + 1] = d.shopList[g].scope
        local e = C.nextBuy(); t_[#t_ + 1] = tostring(e and e.id .. "x" .. e.n)
        C.hide(); C.open(2); t_[#t_ + 1] = win.head:GetText()
        ev("UNIT_SPELLCAST_SUCCEEDED", "player", "x", next(C.wanted(9197))); t_[#t_ + 1] = left(); top = UF.Nav._stack[#UF.Nav._stack].map; top.PAD3(); t_[#t_ + 1] = tostring(next(C.wanted(9197)))
        d.moneyList, d.shopList[g] = nil, was; d.knownRecipes[g][9197] = nil; d.knownRecipes = b4; C.changed(); out[#out + 1] = table.concat(t_, " / ")
    end
    C.open(1, 171); out[#out + 1] = rows[1].name:GetText() .. rows[1].info:GetText(); top = UF.Nav._stack[#UF.Nav._stack].map; top.PAD1(); out[#out + 1] = table.concat(asked, ",")
    price = {}; C.open(1, 182); out[#out + 1] = rows[2].name:GetText() .. rows[2].info:GetText(); C.open(2, 356); C.open(3, 356); C.open(4, 356); C.open(1, 356); out[#out + 1] = left(); C.hide()
    out[#out + 1] = tostring(win:IsShown())
    -- gear to disenchant: worth more than it costs, by your skill, a material hardly for sale last, and gear the table does not know by what the game says of it
    local D, ids = UF.DisenchantList, UF.Prices.ids
    UF.Prices.ids = function() local l = {} for id in pairs(price) do l[#l + 1] = id end table.sort(l) return l end
    price = { [10940] = { 100, 50 }, [10938] = { 200, 50 }, [10978] = { 5000, 2 }, [11084] = { 900, 40 }, [1009] = { 56, 3 }, [1913] = { 257, 1 }, [890001] = { 40, 1 }, [890002] = { 40, 1 }, [890003] = { 1, 1 } }
    local seen_ = false
    C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, (id == 890003 or id < 890000) and 7 or 2 end
    C_Item.GetItemInfo = function(id) if id == 890002 and not seen_ then return nil end return "Axe", "", id == 890001 and 3 or 2, 28 end
    local function deals(skill, all) local d_, u = C.deals(skill, all); local l = {}; for _, e in ipairs(d_) do l[#l + 1] = e.id .. "+" .. math.floor(e.gain) .. (e.doubt and "?" or "") end return table.concat(l, ",") .. "/" .. #u end
    out[#out + 1] = deals(1) .. " " .. deals(50) .. " " .. deals(0) .. " " .. deals(0, true)
    price[890001] = nil; price[890004] = { 10, 1 }; price[11083] = { 100, 1 }; price[10939] = { 100, 30 }; seen_ = true; out[#out + 1] = deals(50)
    -- the game's own word on an item goes first: a skill it asks for in red, or that it cannot be disenchanted; gone from the auction house: no deal to count on
    do
        local tip_, min_, never_ = rawget(_G, "C_TooltipInfo"), rawget(_G, "ITEM_DISENCHANT_MIN_SKILL"), rawget(_G, "ITEM_DISENCHANT_NOT_DISENCHANTABLE")
        ITEM_DISENCHANT_MIN_SKILL, ITEM_DISENCHANT_NOT_DISENCHANTABLE = "Disenchanting requires %s (%d)", "Cannot be disenchanted"
        local say_ = { leftText = "Disenchanting requires Enchanting (80)", leftColor = { r = 1, g = 0.1, b = 0.1 } }
        C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "Axe" }, id == 1009 and say_ or { leftText = "Two-Hand" } } } end }
        local l = { deals(51), deals(51, true), tostring(C.deals(51, true)[1].need) }
        say_ = { leftText = "Cannot be disenchanted" }; l[#l + 1] = deals(52, true); C_TooltipInfo = nil; l[#l + 1] = deals(53)
        -- cloth nobody sells: the bolt is still made from it, about; a bolt nobody sells is made and not bought; the goblins keep 15%
        local keep_, goblins = price, UF.Prices.atGoblins
        price = { [2592] = { 50, 0 }, [2996] = { 1, 0 }, [10940] = { 100, 50 }, [10938] = { 200, 50 } }
        local ids2 = {}; for id in pairs(price) do ids2[#ids2 + 1] = id end
        l[#l + 1] = select(2, C.market(197, 1).cost(2592)) .. ""
        UF.Prices.atGoblins = function() return true end; price = keep_; l[#l + 1] = deals(1); UF.Prices.atGoblins = goblins
        out[#out + 1] = table.concat(l, " ")
        C_TooltipInfo, ITEM_DISENCHANT_MIN_SKILL, ITEM_DISENCHANT_NOT_DISENCHANTABLE = tip_, min_, never_
    end
    -- its window and its tab: only with Enchanting; A has the auction house search by name
    mine = {}; C.buttons(); out[#out + 1] = tostring(D.tab(AuctionHouseFrame))
    mine = { { line = 333, name = "Enchanting", rank = 1, max = 75 } }; UF.Prices.open = true; C.buttons(); out[#out + 1] = tostring(D.tab(AuctionHouseFrame) ~= nil) .. tostring(D.tab(UIParent))
    local typed, age_, found_, gt = {}, UF.Prices.age, UF.Prices.found, rawget(_G, "GetTime")
    UF.Prices.age = function() return 360 end; UF.Prices.scanOn_, UF.Prices.scanOn = UF.Prices.scanOn, function() return false end; GetTime = function() return 100 end
    AuctionHouseFrame.SearchBar = { SetSearchText = function(_, s) typed[#typed + 1] = s end, StartSearch = function() typed[#typed + 1] = "go" end }; AuctionHouseFrame.GetCategoriesList = false
    local look, PD, PS, PU, hk = {}, rawget(_G, "PanelTemplates_DeselectTab"), rawget(_G, "PanelTemplates_SelectTab"), rawget(_G, "PanelTemplates_UpdateTabs"), rawget(_G, "hooksecurefunc")
    local names = { [D.tab(AuctionHouseFrame)] = "D", [C.tab(AuctionHouseFrame)] = "S" }
    PanelTemplates_DeselectTab = function(x) look[#look + 1] = "-" .. (names[x] or x) end
    PanelTemplates_SelectTab = function(x) look[#look + 1] = "+" .. (names[x] or x) end
    PanelTemplates_UpdateTabs = function() look[#look + 1] = "game" end
    hooksecurefunc = function(f_, n, fn) local was = f_[n]; f_[n] = function(...) was(...); fn(...) end end
    AuctionHouseFrame.Tabs = { "Buy", "Sell" }; AuctionHouseFrame.SetDisplayMode = function() end
    D.open(AuctionHouseFrame); local dw_, dr_ = D._parts(); C.open(2, nil, AuctionHouseFrame); out[#out + 1] = tostring(dw_:IsShown()) .. tostring(win:IsShown())
    AuctionHouseFrame:SetDisplayMode(1); out[#out + 1] = tostring(win:IsShown()) .. table.concat(look, ",") .. dr_[1].over.__blend .. dr_[1].chosen.__blend
    -- the triggers: Buy, Sell, the shopping list, Disenchant and around, from our windows and from the game's
    local went = {}
    local function gameTab(n, i) return { IsShown = function() return true end, Click = function() went[#went + 1] = n; AuctionHouseFrame.selectedTab = i; AuctionHouseFrame:SetDisplayMode(i) end } end
    AuctionHouseFrame.Tabs = { gameTab("Buy", 1), gameTab("Sell", 2), C.tab(AuctionHouseFrame), D.tab(AuctionHouseFrame) }; AuctionHouseFrame.selectedTab = 1      -- ours are in the game's list too
    for i, b_ in ipairs({ C.tab(AuctionHouseFrame), D.tab(AuctionHouseFrame) }) do b_.Click = function(s) went[#went + 1] = i == 1 and "Shop" or "Dis"; s.__scripts.OnClick(s) end end
    for _ = 1, 5 do C.stepAuction(1) end
    local m_ = UF.Nav._stack[#UF.Nav._stack]; went[#went + 1] = tostring(dw_:IsShown()) .. tostring(win:IsShown())
    C.stepAuction(1); C.stepAuction(1); m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADLSHOULDER(); m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADRTRIGGER(); m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADRTRIGGER(); D.open(); m_ = UF.Nav._stack[#UF.Nav._stack].map; went[#went + 1] = tostring(rawget(m_, "PADRTRIGGER")); dw_:Hide()
    -- to the left all the way round, and the bumpers through the pages of the shopping list and on
    went[#went + 1] = "left"; for _ = 1, 5 do C.stepAuction(-1) end
    went[#went + 1] = "bumpers"; C.stepAuction(-1); m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADRSHOULDER(); m_.PADRSHOULDER(); m_.PADRSHOULDER()
    m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADLSHOULDER(); m_ = UF.Nav._stack[#UF.Nav._stack].map; m_.PADLSHOULDER(); m_.PADLSHOULDER(); went[#went + 1] = tostring(win:IsShown())
    out[#out + 1] = table.concat(went, ","); AuctionHouseFrame.Tabs = {}
    PanelTemplates_DeselectTab, PanelTemplates_SelectTab, PanelTemplates_UpdateTabs, hooksecurefunc = PD, PS, PU, hk
    D.open(AuctionHouseFrame); local dw, dr, dl = D._parts(); out[#out + 1] = dw.head:GetText(); top = UF.Nav._stack[#UF.Nav._stack].map
    local function deal() local l = {}; for _, r in ipairs(dr) do if r:IsShown() then l[#l + 1] = r.cells[2]:GetText() .. ">" .. r.cells[3]:GetText() .. "=" .. r.cells[4]:GetText() end end return table.concat(l, ",") end
    out[#out + 1] = deal() .. " " .. dl[1].name:GetText() .. dl[1].info:GetText() .. " " .. dw.words:GetText()
    do      -- right goes to the bags beside the list and left from their edge back to it; without bags nothing happens; closed bags give the list its buttons
        local G, names = UF.GameNav, { "ContainerFrameCombinedBags", "GetUIPanel", "UIPanelWindows", "UISpecialFrames", "UIChildWindows", "BagsBar", "AuctionHouseFrame" }
        local was_, say_ = {}, {}; for _, n in ipairs(names) do was_[n] = rawget(_G, n) end
        GetUIPanel, UIPanelWindows, UIChildWindows, BagsBar = false, {}, {}, false; UISpecialFrames = { "UbermocForeverDisenchant" }; AuctionHouseFrame = false      -- the fake one answers every field with a function
        local function put(f, x, y, w, h) f.GetCenter = function() return x, y end; f.GetWidth = function() return w end; f.GetHeight = function() return h end; f.GetEffectiveScale = function() return 1 end; f.GetParent = function() return nil end; f.GetScrollPercentage = false; f.GetVerticalScrollRange = false; f.GetVerticalScroll = false; f.SetVerticalScroll = false; f.IsForbidden = false; f.GetScrollTarget = false; f.ScrollTarget = false; f.IsObjectType = f.IsObjectType or false; f.GetName = false; return f end
        local function where() local s_ = UF.Nav._stack; return #s_ > 0 and s_[#s_].map == top and "list" or G.active() and "bags" or "none" end
        put(dw, 300, 500, 600, 400); for i, r in ipairs(dr) do put(r, 200, 600 - i * 20, 300, 20) end
        ContainerFrameCombinedBags = false; top.PADDRIGHT(); say_[1] = where()
        local bag = put(CreateFrame("Frame", nil, UIParent), 1000, 400, 200, 200); bag:Show(); local slot_ = {}
        for i = 1, 2 do local b = put(CreateFrame("Button", nil, bag), 900 + i * 40, 420, 36, 36); b:Show(); b.IsVisible = function() return bag:IsShown() end; b.IsObjectType = function(_, k) return k == "Button" end; b.IsMouseEnabled = function() return true end; slot_[i] = b end
        bag.GetChildren = function() return slot_[1], slot_[2] end
        ContainerFrameCombinedBags = bag; local n_ = dw.count:GetText()
        top.PADDLEFT(); say_[#say_ + 1] = where()
        top.PADDRIGHT(); G.update(); say_[#say_ + 1] = where() .. tostring(dw:IsShown()) .. tostring(G.focusFrame() == slot_[1])
        G.testMove("RIGHT"); say_[#say_ + 1] = tostring(G.focusFrame() == slot_[2]); G.testMove("LEFT"); say_[#say_ + 1] = where(); G.testMove("LEFT"); say_[#say_ + 1] = where() .. tostring(G.active())
        G.update(); say_[#say_ + 1] = where() .. tostring(n_ == dw.count:GetText())
        top.PADDRIGHT(); G.update(); say_[#say_ + 1] = where(); bag:Hide(); G.update(); G.update(); say_[#say_ + 1] = where() .. tostring(G.beside)
        _G.besideSaid = table.concat(say_, ",")
        do      -- twice quickly in the game's own auction window: to the bags and back to where it was; slowly, held or to the side without bags: one step at a time
            local tw, clock, gt_ = {}, 1000, GetTime; GetTime = function() return clock end
            dw:Hide(); bag:Show()
            local house = put(CreateFrame("Frame", "UbfTestHouse", UIParent), 300, 500, 600, 400); house:Show(); for _, k in ipairs({ "BuyDialog", "CommoditiesBuyFrame", "ItemBuyFrame", "BrowseResultsFrame", "ItemSellFrame", "CommoditiesSellFrame", "AuctionsFrame", "Tabs", "SearchBar" }) do house[k] = false end
            local hb = {}
            for i = 1, 4 do local b = put(CreateFrame("Button", nil, house), 60 + i * 100, 420, 60, 30); b:Show(); b.IsVisible = function() return true end; b.IsObjectType = function(_, k) return k == "Button" end; b.IsMouseEnabled = function() return true end; hb[i] = b end
            for _, b in ipairs(hb) do b.GetParent = function() return house end end; for _, b in ipairs(slot_) do b.GetParent = function() return bag end end
            house.GetChildren = function() return table.unpack(hb) end
            AuctionHouseFrame = house; UISpecialFrames = { "UbfTestHouse" }; G.tap = nil
            G.update(); G.testMove("LEFT"); clock = clock + 1
            local function at() local f = G.focusFrame(); for i, b in ipairs(hb) do if b == f then return "h" .. i end end for i, b in ipairs(slot_) do if b == f then return "b" .. i end end return "?" end
            local function go(dir, wait) clock = clock + (wait or 1); G.testMove(dir); tw[#tw + 1] = at() end
            for _ = 1, 4 do go("LEFT") end; tw = { at() }
            go("RIGHT"); go("RIGHT"); go("LEFT"); go("LEFT", 0.2)                       -- slowly to the third, back twice quickly: no bags on the left
            go("RIGHT"); go("RIGHT", 0.2)                                               -- twice: the bags
            go("RIGHT"); go("LEFT"); go("LEFT", 0.2)                                    -- in the bags, and twice back to the first
            UF.Nav.repeating = true; go("RIGHT"); go("RIGHT", 0.1); UF.Nav.repeating = nil     -- held
            go("RIGHT"); go("UP", 0.1); go("RIGHT", 0.1)
            _G.twiceSaid = table.concat(tw, ",")
            -- the shopping list: the same, and the profession stays
            house:Hide(); AuctionHouseFrame = { IsShown = function() return true end }; UISpecialFrames = { "UbermocForeverCrafting" }; G.update()
            mine = { { line = 333, name = "Enchanting", rank = 1, max = 75 }, { line = 197, name = "Tailoring", rank = 1, max = 75 } }
            C.open(2, 333); put(win, 300, 500, 600, 400); local m_ = UF.Nav._stack[#UF.Nav._stack].map; local head_ = win.title:GetText()
            local function where_() local s_ = UF.Nav._stack; return #s_ > 0 and s_[#s_].map == m_ and "list" or G.active() and "bags" or "none" end
            clock = clock + 1; m_.PADDRIGHT(); clock = clock + 1; m_.PADDLEFT(); clock = clock + 1; tw = { where_() }
            local line_ = UF.DB().craftLine
            m_.PADDRIGHT(); clock = clock + 0.1; m_.PADDRIGHT(); G.update(); tw[2] = where_() .. tostring(win:IsShown()) .. tostring(win.title:GetText() == head_)
            clock = clock + 1; G.testMove("RIGHT"); tw[3] = where_(); clock = clock + 1; G.testMove("LEFT"); clock = clock + 0.1; G.testMove("LEFT"); tw[4] = where_(); win:Hide()
            _G.twiceSaid = _G.twiceSaid .. " | " .. table.concat(tw, ","); mine = { { line = 333, name = "Enchanting", rank = 1, max = 75 } }
            GetTime = gt_; G.tap = nil; UF.DB().shopList = nil
        end
        for _, n in ipairs(names) do _G[n] = was_[n] end
        D.open(AuctionHouseFrame); top = UF.Nav._stack[#UF.Nav._stack].map
    end
    top.PAD3(); out[#out + 1] = dw.count:GetText() .. dw.head:GetText() .. dw.words:GetText(); top.PADDDOWN(); out[#out + 1] = dw.count:GetText(); top.PAD3()
    top.PAD1(); out[#out + 1] = table.concat(typed, ",") .. tostring(dw:IsShown()) .. said
    -- the answer of the search: the price of now, too dear, sold, and another search meanwhile; the filter that hid it; old prices
    local res, got, full = {}, {}, true
    UF.Prices.found = function(id, p_, n_) got[#got + 1] = id .. ":" .. tostring(p_) .. "x" .. tostring(n_) end
    C_AuctionHouse.GetBrowseResults = function() return res end; C_AuctionHouse.HasFullBrowseResults = function() return full end
    local function answer(r_) res = r_; said = ""; D.find(1009, 257); said = ""; D.answer(); got[#got + 1] = said; D.answer() end
    answer({ { itemKey = { itemID = 1009 }, minPrice = 90, totalQuantity = 2 }, { itemKey = { itemID = 1009 }, minPrice = 60, totalQuantity = 1 }, { itemKey = { itemID = 5 }, minPrice = 1, totalQuantity = 9 } })
    answer({ { itemKey = { itemID = 1009 }, minPrice = 900, totalQuantity = 1 } }); answer({ { itemKey = { itemID = 5 }, minPrice = 1, totalQuantity = 1 } }); full = false; answer({}); full = true
    out[#out + 1] = table.concat(got, ",")
    local resets, gf, df = 0, rawget(_G, "g_auctionHouseFilters"), rawget(_G, "AUCTION_HOUSE_DEFAULT_FILTERS")
    AuctionHouseFrame.SearchBar.FilterButton = { Reset = function() resets = resets + 1 end }
    AUCTION_HOUSE_DEFAULT_FILTERS = { [1] = false, [2] = true }
    g_auctionHouseFilters = { minLevel = 0, maxLevel = 0, filters = { [1] = false, [2] = true } }; said = ""; D.find(1009); out[#out + 1] = resets .. said
    g_auctionHouseFilters.maxLevel = 16; D.find(1009); out[#out + 1] = resets .. said; g_auctionHouseFilters.maxLevel = 0; g_auctionHouseFilters.filters[2] = nil; D.find(1009); out[#out + 1] = resets .. ""
    g_auctionHouseFilters, AUCTION_HOUSE_DEFAULT_FILTERS = gf, df
    UF.Prices.age = function() return 7200 end; D.open(AuctionHouseFrame); out[#out + 1] = dw.words:GetText()
    price = {}; D.open(); out[#out + 1] = dw.none:GetText(); dw:Hide(); UF.Prices.open = nil
    UF.Prices.scanOn, UF.Prices.scanOn_ = UF.Prices.scanOn_, nil
    UF.Prices.age, UF.Prices.found, GetTime = age_, found_, gt
    UF.Prices.ids = ids
    -- on the profession window: exactly on it, our tab chosen, the triggers through our pages and the bumpers on through its tabs
    do
        local hit, pf = {}, CreateFrame("Frame", nil, UIParent)
        pf.GetWidth = function() return 673 end; pf.GetHeight = function() return 594 end; pf.GetEffectiveScale = function() return 1 end
        local function tab(n, on)
            local x = CreateFrame("Frame", nil, pf); x:Show()
            local lit = on; x.SelectedTexture = { IsShown = function() return lit end, Show = function() lit = true end, Hide = function() lit = false end }
            x.GetScript = function(_, w) return w == "OnMouseUp" and function() hit[#hit + 1] = n end or nil end; return x
        end
        pf.ProfessionsOverviewTab = tab("over"); pf.rightProfessionTabs = { tab("tailor", true), tab("cook") }; pf.HookScript = function() end; pf.RefreshRightTabs = false; pf.RightTabSelected = false
        for _, x in ipairs({ pf.ProfessionsOverviewTab, pf.rightProfessionTabs[1], pf.rightProfessionTabs[2] }) do x.HookScript = function() end end
        pf:Show(); ProfessionsFrame, C._made.ProfessionsFrame = pf, tab("ours")
        mine = { { line = 197, name = "Tailoring", rank = 1, max = 75 } }
        local lit = pf.rightProfessionTabs[1].SelectedTexture
        local function press(k) UF.Nav._stack[#UF.Nav._stack].map[k]() end
        C.open(1, 197, pf); hit[#hit + 1] = tostring(lit.IsShown()) .. tostring(C.tab(pf).SelectedTexture.IsShown()) .. tostring(C.besideTabs(win)); local was = left()
        press("PADRTRIGGER"); hit[#hit + 1] = tostring(left() ~= was) .. tostring(win:IsShown())
        press("PADLSHOULDER"); hit[#hit + 1] = tostring(win:IsShown()) .. tostring(lit.IsShown())
        C.open(1, 197, pf); press("PADRSHOULDER"); pf.rightProfessionTabs[2]:Hide(); C.open(1, 197, pf); press("PADLSHOULDER"); hit[#hit + 1] = tostring(win:IsShown())
        C.open(1, 197); hit[#hit + 1] = tostring(C.besideTabs(win)); C.hide(); C._made.ProfessionsFrame = nil
        out[#out + 1] = table.concat(hit, ",")
    end
    -- put everything back
    UF.Prices.of, UF.Prices.count, T.professions, T.start, UF.RECIPES[9197], UF.RECIPE_ITEMS = of, count, profs, start, nil, items
    for _, n in ipairs({ "securecallfunction", "C_Item", "C_AuctionHouse", "C_TradeSkillUI", "C_MerchantFrame", "C_CurrencyInfo", "MerchantFrame", "AuctionHouseFrame", "AuctionHouseFrameMixin", "ProfessionsFrame", "GetMerchantNumItems", "GetMerchantItemID",
        "GetMerchantItemMaxStack", "BuyMerchantItem", "GetMoney", "StaticPopup_Show" }) do rawset(_G, n, K[n]) end
    C_Timer.After, UF.say, InCombatLockdown = after, say, lock
    C._made.AuctionHouseFrame = nil
    d.shopList, d.boughtMail, d.vendorPrices, d.knownRecipes = nil, nil, nil, nil
    C._reset()
    return table.concat(out, " | ")
end""")()
beside = L("besideSaid")
print("beside:", beside)
assert beside == "list,list,bagstruetrue,true,bags,listfalse,listtrue,bags,listnil", beside
print("Disenchant list: left and right go to the bags and back: OK")
print("profession guide:", r)
assert str(r) == "0true | Shirt1-30x33known,Cape30-70x44trainer,Robe70-100x30vendor | 20.0/craft 5/vendor guess | 13xClothauction,10xThreadvendor | Shirt,Cape,Journeyman,Robe | Transmute: Airauction4,Shirtvendor-5.0,Boltvendor-16 Capeauction130.0,Transmute: Airauction4,Shirtvendor-5.0,Boltvendor-16,Robeauction9409? | 18~ 1~ 42 210 70 2 Transmute: Airvendor-4,Shirtvendor-5.0,Boltvendor-16 | 33 x Shirt=Skill 1 to 30,33 x Bolt=make it,66 x Cloth=you ha Bolt0 of 33 Make about 33. | 9197/2false | 375 x Cloth=0g 37s 50c,33 x Thread=0g 1s 65c, vendor,First make 165 x Bolt= 9197rank | Open your Sewing window once: your recipes are not known yet 66 x Cloth=0g 6s 60c,33 x Thread=0g 1s 65c, vendor,First make 33 x Bolt= | show1,Amount66 66 Cloth to buy, about 0g 6s 60c. | trueYou have bought everything on your shopping list that the auction house has. It is in your mail. | truenil | UBERMOCFOREVER_SHOP:33 Thread:0g 1s 98c 6.0 | nil | 1x20,1x13Bought from your shopping list for 0g 1s 98c. | 0You do not have the money for that. | nilfalse | Transmute: Air=AH |cff40d040+0g 0s 3c|r,Shirt=Vendor |cffff5040-0g 0s 6c|r,Bolt=Vendor |cffff5040-0g 0s 16c|r | Cape=AH |cff40d040+0g 1s 30c|r,Transmute: Air=AH |cff40d040+0g 0s 3c|r,Shirt=Vendor |cffff5040-0g 0s 6c|r,Bolt=Vendor |cffff5040-0g 0s 16c|r,Robe=AH |cff40d040+0g 94s 9c|r | or buy 33=0g 1s 65c more auction house. Making it is cheaper, by 0g 1s 65c. Only 9 for sale. The cheaper way is used unless you choose the other. / 33 x Shirt=Skill 1 to 30,33 x Bolt=you have 0,or make: 66 x Cloth=0g 1s 65c less,33 x Thread=you have 0,30 x Cape=Skill 30 to 60,9buy / nil / or buy 33=0g 1s 65c more auction house. Making it is cheaper, by 0g 1s 65c. Only 9 for sale. The cheaper way is used unless you choose the other. / 33 x Bolt=0g 8s 25c,or make: 66 x Cloth=0g 1s 65c less,33 x Thread=0g 1s 98c, vendorbuy / nil | Cape=|cff40d040+0g 1s 30c|r each,First make 3 x Bolt=,Transmute: Air=|cff40d040+0g 0s 3c|r each,1 x Thread=0g 0s 6c, vendor / rank / 2 x Cape=|cff40d040+0g 2s 60c|r,First make 6 x Bolt=,Transmute: Air=|cff40d040+0g 0s 3c|r each,1 x Thread=0g 0s 6c, vendor / money / nil / What you make to sell, and what to buy for it / 1 x Cape=|cff40d040+0g 1s 30c|r,First make 3 x Bolt=,Transmute: Air=|cff40d040+0g 0s 3c|r each,1 x Thread=0g 0s 6c, vendor / nil | Train Apprentice AlchemyTrainer | prof171 | Item 2447no price yet | Learn Fishing=Trainer,Fish anywhere= | false | 1009+134/1 890001+815,1009+134/1 /1 890001+815,1009+134/1 | 1009+134,890004+85?,890002+55?/0 | 890004+85?,890002+55?/0 1009+134,890004+85?,890002+55?/0 80 890004+85?,890002+55?/0 1009+134,890004+85?,890002+55?/0 gone 1009+114/0 | nil | truenil | falsetrue | false-Buy,-Sell,+D,-D,game,-Buy,-Sell,+S,-S,gameADDADD | Sell,Shop,Dis,Buy,Sell,falsefalse,Shop,Dis,Shop,Dis,Buy,nil,left,Dis,Shop,Sell,Buy,Dis,bumpers,Shop,Dis,Shop,Sell,false | Your Enchanting: 1. Showing what you can disenchant | 0g 0s 56c>0g 1s 90c=|cff40d040+0g 1s 34c|r 1-2 x Item 1094020% Needs Enchanting 1, you have 1. 3 for sale, seen today. | 1 of 3Your Enchanting: 1. Showing gear for any skillNeeds Enchanting 1, you have 1. 3 for sale, seen today. | 2 of 3 | Item 1009,gofalseItem 1009: worth buying for up to 0g 1s 90c. | 1009:60x3,,1009:900x1,Item 1009 now costs 0g 9s 0c, more than its materials bring. Leave it.,1009:nilxnil,Item 1009 is sold: nobody has it up any more. It is off the list., | 0 | 1The auction house's own filter was on and could hide it, so it is cleared. | 2 | Needs Enchanting 1, you have 1. 3 for sale, seen today. |cffff8040The prices are 2 hours old: it may be sold.|r | Nothing you can disenchant is for sale for less than its materials bring. X also shows what needs more skill. | falsetruetrue,truetrue,cook,falsetrue,over,false,false", r
print("Profession guide: the cheapest way to 300, the shopping list, buying at the auction house and at vendors, and what your crafts earn: OK")

# Buying at the auction house with A (GameNav.lua). FAKE: the game's buy pages
r = L("""function()
    local UF = UbermocForever
    local G, out, old, lock = UF.GameNav, {}, rawget(_G, "AuctionHouseFrame"), InCombatLockdown
    InCombatLockdown = function() return false end
    local ah = CreateFrame("Frame", nil, UIParent); ah:Show()
    local function vis(f_, on) f_.IsVisible = function() return on ~= false end; f_.IsShown = f_.IsVisible; return f_ end
    local function node(parent) return vis({ GetParent = function() return parent end }) end
    local function button(parent, name) local b = node(parent); b.name = name; b.on = true; b.IsEnabled = function() return b.on end; return b end
    local item = node(ah); item.ItemList = node(item); item.BuyoutFrame = { BuyoutButton = button(item, "buyout") }; item.BidFrame = { BidButton = button(item, "bid") }
    local sel, picks = nil, 0
    item.ItemList.GetSelectedEntry = function() return sel end
    item.ItemList.SetSelectedEntry = function(_, r_) picks = picks + 1; sel = r_; item.auctionID = r_.auctionID end
    local function row(id, buyout, top) local r_ = node(item.ItemList); r_.rowData = { auctionID = id, buyoutAmount = buyout }; r_.GetTop = function() return top end; return r_ end
    local a, b, c = row(1, 50, 10), row(2, 0, 30), row(3, 70, 20)
    item.ItemList.ScrollBox = { GetFrames = function() return { a, b, c } end }
    ah.ItemBuyFrame = item; ah.CommoditiesBuyFrame = false; ah.BuyDialog = false; AuctionHouseFrame = ah
    local function buy(f_) local x, w = G.auctionBuy(f_); return x and x.name .. "/" .. w or "nil" end
    out[#out + 1] = buy(a); G.auctionPick(a); out[#out + 1] = buy(a) .. buy(b) .. tostring(G.pressFor(a) == item.BuyoutFrame.BuyoutButton); G.auctionPick(a); out[#out + 1] = picks .. ""
    G.auctionPick(b); out[#out + 1] = buy(b) .. buy(a)
    G.auctionPick(c); item.BuyoutFrame.BuyoutButton.on = false; out[#out + 1] = buy(c); item.BuyoutFrame.BuyoutButton.on = true      -- too dear: no bid behind your back
    a.rowData = { auctionID = 9, buyoutAmount = 5 }; out[#out + 1] = buy(a)                                                          -- the line shows another auction now
    G.toggleShortcuts(); out[#out + 1] = buy(c) .. tostring(G.shortcutsOn()); G.toggleShortcuts()
    local page, at = G.auctionStart(); out[#out + 1] = tostring(page == item) .. tostring(at == b)
    local goods = node(ah); goods.BuyDisplay = { BuyButton = button(goods, "buy") }; ah.CommoditiesBuyFrame = goods; vis(item, false); page, at = G.auctionStart(); out[#out + 1] = tostring(page == goods) .. at.name .. buy(c)
    local dlg = node(ah); dlg.BuyNowButton = button(dlg, "now"); dlg.BuyNowButton.on = false; dlg.OkayButton = vis(button(dlg, "ok"), false); ah.BuyDialog = dlg
    page, at = G.auctionStart(); out[#out + 1] = tostring(page) .. tostring(at); dlg.BuyNowButton.on = true; page, at = G.auctionStart(); out[#out + 1] = at.name
    AuctionHouseFrame, InCombatLockdown = old, lock
    local d = UF.DB(); d.navApply, d.navEnchant, d.navCraft = nil, nil, nil
    return table.concat(out, " | ")
end""")()
assert str(r) == "nil | buyout/Buyniltrue | 1 | bid/Bidnil | nil | nil | nilfalse | truetrue | truebuynil | dialognil | now", r
print("Auction house: A buys the auction under the highlight, the pages open on the right button: OK")

# The item of a quest (QuestGuide.questItem): at the stop or in the area, only when carried and usable; on the button, used by a long press on Start
r = L("""function()
    local UF = UbermocForever
    local G, X = UF.QuestGuide, UF.Crossing
    local saved = { UF.QuestData, G.data, G.logQuests, C_Item, C_Minimap, C_QuestLog, GetQuestLogSpecialItemInfo, GetTime, InCombatLockdown }
    local t, have, inside, special, done, fight = 5000, { [5068] = 1, [77] = 1, [99] = 1 }, {}, nil, {}, false
    GetTime = function() return t end
    InCombatLockdown = function() return fight end
    UF.QuestData = { Q = {}, N = {}, O = {}, I = {}, Z = {}, U = { [877] = { 5068 }, [2] = { 66, 77 }, [3] = { 99 } } }
    G.data = function() return UF.QuestData end
    G.logQuests = function() return { 877, 2, 3 } end
    C_Item = { GetItemCount = function(i) return have[i] or 0 end, GetItemSpell = function(i) if i ~= 99 then return "Use", 1 end end, IsEquippableItem = function(i) return i == 55 end,
        GetItemCooldown = function() return 0, 0, true end, GetItemIconByID = function(i) return i end }
    C_Minimap = { IsInsideQuestBlob = function(id) return inside[id] or false end }
    C_QuestLog = { IsComplete = function(id) return done[id] or false end, GetLogIndexForQuestID = function(id) return id end }
    GetQuestLogSpecialItemInfo = function(at) if special and at == special[1] then return special[2] end end
    local stop, out = { quest = 877, kind = "go" }, {}
    local function look(yards, there) t = t + 1; out[#out + 1] = tostring((G.questItem(stop, yards, there))) end
    look(300); look(40); look(120, true)                       -- too far; near; in the area
    stop.kind = "turnin"; look(5); stop.kind = "go"            -- not at the one who takes the quest
    have[5068] = 0; look(5); have[5068] = 1                     -- not carried
    inside[2] = true; look(300); done[2] = true; look(300); inside[2], done[2] = nil, nil      -- in the area of another quest; that one is finished
    inside[3] = true; look(300); inside[3] = nil                -- does nothing when used
    UF.QuestData.U[877] = { 55 }; have[55] = 1; look(5)         -- something to wear
    special = { 877, "|cffffffff|Hitem:1234::::|h[Net]|h|r" }; have[1234] = 1; look(5)       -- the game names it
    G.toggleItem(); look(5); G.toggleItem()
    -- on the button: another item than the stone; it stays in a fight, the stone goes; Start uses it
    local b = {}
    X.showStone(10, 20, false, 1234); b[#b + 1] = tostring(X.stoneShown()) .. _G[X.STONE_BUTTON]:GetAttribute("item")
    local s = UbermocForeverStart
    s.__scripts.PreClick(s, "LeftButton", true); t = t + 1; s.__scripts.PreClick(s, "LeftButton", false)
    b[#b + 1] = s:GetAttribute("type") .. s:GetAttribute("item"); s.__scripts.PostClick(s)
    X.stoneFight(); fight = true; X.showStone(nil); b[#b + 1] = tostring(X.stoneShown()); fight = false
    X.showStone(10, 20, false); b[#b + 1] = _G[X.STONE_BUTTON]:GetAttribute("item"); X.stoneFight(); b[#b + 1] = tostring(X.stoneShown())
    UF.QuestData, G.data, G.logQuests, C_Item, C_Minimap, C_QuestLog, GetQuestLogSpecialItemInfo, GetTime, InCombatLockdown = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8], saved[9]
    return table.concat(out, ",") .. " | " .. table.concat(b, ",")
end""")()
assert str(r) == "nil,5068,5068,nil,nil,77,nil,nil,nil,1234,nil | trueitem:1234,itemitem:1234,true,item:6948,false", r
print("Quest item: at the stop or in the area, carried and usable; on the button and by holding Start: OK")

# The Hearthstone (Crossing.lua): offered when it is ready, its inn is known and it is much quicker; the inn is learned from binding and landing
r = L("""function()
    local UF = UbermocForever
    local X, G, Q = UF.Crossing, UF.QuestGuide, UF.QuestArrow
    local names = { "world", "here", "logQuests", "targetsFor", "focused", "waypoint", "available", "pickupPoints", "data" }
    local kept = {}
    local saved = { UF.Paths, GetTime, UF.DB().qarrow, UnitFactionGroup, GetPlayerFacing, C_Map, C_Item, GetBindLocation, C_Timer, UF.DB().hearthPlaces, UF.DB().leveling, UF.DB().arrowOnly }
    for _, n in ipairs(names) do kept[n] = G[n] end
    local t, me, bind = 1000, { map = 10, x = 0.5, y = 0.5, cont = 0, wx = 0, wy = 0 }, "Goldshire"
    local count, from, long, later = 1, 0, 0, {}
    GetTime = function() return t end
    UnitFactionGroup = function() return "Alliance" end
    GetPlayerFacing = function() return 0 end
    GetBindLocation = function() return bind end
    C_Timer = { After = function(_, fn) later[#later + 1] = fn end }
    C_Map = { GetBestMapForUnit = function() return 10 end, GetPlayerMapPosition = function() return { x = 0.5, y = 0.5 } end }
    C_Item = { GetItemCount = function(id) return id == 6948 and count or 0 end, GetItemCooldown = function() return from, long, true end }
    UF.DB().leveling, UF.DB().arrowOnly, UF.DB().hearthPlaces = false, nil, nil
    UF.DB().qarrow = { on = true, road = false, px = 56, opacity = 50, place = {} }
    UF.Paths = { Docks = { { map = 0, x = 100, y = 0, z = 0 }, { map = 1, x = 0, y = 0, z = 0 } }, Portals = {},
        Routes = { { kind = "boat", faction = "Alliance", period = 200000, stops = { { dock = 1, arrive = 0, depart = 60000 }, { dock = 2, arrive = 100000, depart = 160000 } } } } }
    G.here = function() return me end
    G.world = function(m, x, y) if m == 12 then return 0, x * 100, y * 100 end return m, x, y end      -- FAKE: the map is the continent, the place is in yards
    local quests = UF.QuestData
    UF.QuestData = { Q = {}, Z = { [12] = 12 }, N = { [295] = { n = "Innkeeper Farley", s = "12:30000,0" } } }
    G.data = function() return UF.QuestData end      -- the inn: 3000 yards north
    G.focused, G.waypoint, G.available = function() end, function() end, function() return {} end
    G.logQuests = function() return { 7 } end
    local stop = { map = 0, x = 3000, y = 100, label = "Turn in", quest = 7, kind = "turnin" }
    G.targetsFor = function() return { stop } end
    local out = {}
    local function look() t = t + 5; X.forget(); G.invalidate(); G.again(); return tostring(X.offer(stop, me)) end
    out[#out + 1] = look()                                                 -- 557 seconds on foot, 39 with the stone
    Q.update(); out[#out + 1] = Q.frame().text.__text .. "/" .. (Q.frame().noteText:gsub("\\n", "/"))
    -- its button: beside the arrow, away in a fight and when switched off; a long press on Start uses it, a tap does not
    do
        local lock, bound, fight = InCombatLockdown, GetBindingAction, false
        InCombatLockdown = function() return fight end
        GetBindingAction = function(k) return k == "PADFORWARD" and UF.START_BIND or "" end
        local start, b = UbermocForeverStart, {}
        local function press(sec)
            local pre, post = start.__scripts.PreClick, start.__scripts.PostClick
            pre(start, "LeftButton", true); local mid = tostring(UF.startHeld()); t = t + sec; pre(start, "LeftButton", false)
            local kind = tostring(start:GetAttribute("type")); post(start, "LeftButton", false)
            assert(mid == "false" and start:GetAttribute("type") == "macro" and not UF.startHeld())
            return kind
        end
        Q.updateStone(); b[#b + 1] = tostring(X.stoneShown())
        local s = _G[X.STONE_BUTTON]
        b[#b + 1] = s:GetAttribute("type") .. " " .. s:GetAttribute("item")
        do      -- as see-through as the arrow
            local f, seen, real = Q.frame(), nil, rawget(Q.frame(), "GetAlpha")
            rawset(s, "SetAlpha", function(_, a) seen = a end)
            rawset(f, "GetAlpha", function() return 0.35 end); Q.updateStone()
            assert(seen == 0.35, tostring(seen))
            rawset(f, "GetAlpha", real); rawset(s, "SetAlpha", nil)
            assert(X.bothTimes(127, 206) == "2 min instead of 3" and X.bothTimes(95, 131) == "1:40 min instead of 2:10" and X.HEARTH_SAVES == 30)
        end
        b[#b + 1] = tostring(s.words:find("^Hold ") ~= nil)
        b[#b + 1] = press(0.6) == "item" and start:GetAttribute("item") or "no"
        b[#b + 1] = tostring(press(0.1) ~= "item")
        fight = true; b[#b + 1] = tostring(press(0.6) ~= "item"); fight = false
        X.toggleButton(); Q.updateStone(); b[#b + 1] = tostring(X.stoneShown()) .. tostring(press(0.6) ~= "item"); X.toggleButton()
        Q.updateStone(); X.showStone(nil); b[#b + 1] = tostring(X.stoneShown())
        InCombatLockdown, GetBindingAction = lock, bound
        b = table.concat(b, ",")
        assert(b == "true,item item:6948,true,item:6948,true,true,falsetrue,false", b)
    end
    from, long = t, 3600; out[#out + 1] = look()                           -- cooling down
    from, long = t + 5, 1.5; out[#out + 1] = look()                        -- only the pause after a spell
    from, long = 0, 0; count = 0; out[#out + 1] = look(); count = 1        -- not carried
    X.toggleHearth(); out[#out + 1] = tostring(X.hearthOn()) .. look(); X.toggleHearth()
    stop.x = 900; out[#out + 1] = look(); stop.x = 3000                    -- not worth it
    assert(X.homeText() == "Your inn: Goldshire."); bind = "Nowhere Inn"; assert(X.homeText():find("does not know where that is yet")); out[#out + 1] = look()                           -- not known: nothing is said
    -- learned by binding; and by landing: the first jump, not the steps before it
    me = { map = 10, cont = 0, wx = 3000, wy = 50 }; X.onEvent("HEARTHSTONE_BOUND")
    me = { map = 10, cont = 0, wx = 0, wy = 0 }; out[#out + 1] = look()
    bind = "Far Inn"; X.onEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 133); out[#out + 1] = tostring(#later)
    X.onEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 8690)
    local function tick() t = t + 1; table.remove(later, 1)() end
    me = { map = 10, cont = 0, wx = 7, wy = 0 }; tick(); out[#out + 1] = tostring((X.home()))
    me = { map = 11, cont = 1, wx = 40, wy = 0 }; tick(); local h = X.home(); out[#out + 1] = h.name .. h.cont .. ":" .. h.x .. ":" .. #later
    -- a stop across the water: the boat or the stone; without the boats only the stone, and only words
    me = { map = 10, cont = 0, wx = 0, wy = 0 }; stop.map, stop.x, stop.y = 1, 50, 0
    out[#out + 1] = look()                                                 -- the boat takes 2 minutes more
    X.toggle(); out[#out + 1] = look(); G.invalidate(); G.again(); Q.update(); out[#out + 1] = Q.frame().text.__text .. "/" .. (Q.frame().noteText:gsub("\\n", "/")); X.toggle()
    -- flights: only between points this character has found; two in a row are one ride; the master, the air, the switch; the stone against the flight
    do
        local FP, onTaxi, slotName = UF.FlightPaths, UnitOnTaxi, TaxiNodeName
        local flights = UF.DB().flights
        UF.DB().flights = nil
        UF.Paths.TaxiNodes = { [1] = { map = 0, x = 100, y = 50, z = 0, name = "Stormwind, Elwynn", faction = "Alliance" }, [2] = { map = 0, x = 1500, y = 0, z = 0, name = "Middle, Land" },
            [3] = { map = 0, x = 2950, y = 0, z = 0, name = "Darkshire, Duskwood", faction = "Alliance" } }
        UF.Paths.TaxiPaths = { { from = 1, to = 2, seconds = 40 }, { from = 2, to = 3, seconds = 50 } }
        stop = { map = 0, x = 3000, y = 100, label = "Turn in", quest = 7, kind = "turnin" }
        local function go() t = t + 5; X.forget(); G.invalidate(); G.again(); local l = X.guide(stop, me); return l and l.label or "walk" end
        FP.known()[1], FP.known()[3] = true, true; FP.version = FP.version + 1; out[#out + 1] = go()       -- the middle is not found
        FP.known()[2] = true; FP.version = FP.version + 1; out[#out + 1] = go()
        bind = "Goldshire"; out[#out + 1] = tostring(X.offer(stop, me))                                     -- the stone saves less against the flight
        me = { map = 10, cont = 0, wx = 95, wy = 50 }; out[#out + 1] = go()
        TaxiNodeName = function() return "Darkshire, Duskwood" end
        X.takeOff(4); UnitOnTaxi = function() return true end; out[#out + 1] = go() .. tostring(X.offer(stop, me)); UnitOnTaxi = function() return false end
        X.toggleFly(); out[#out + 1] = go(); X.toggleFly()
        UnitFactionGroup = function() return "Horde" end; out[#out + 1] = go(); UnitFactionGroup = function() return "Alliance" end
        UF.DB().flights, UnitOnTaxi, TaxiNodeName = flights, onTaxi, slotName; FP.version = FP.version + 1
    end
    for _, n in ipairs(names) do G[n] = kept[n] end
    UF.Paths, GetTime, UF.DB().qarrow, UnitFactionGroup, GetPlayerFacing, C_Map, C_Item, GetBindLocation, C_Timer = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8], saved[9]
    UF.QuestData = quests
    UF.DB().hearthPlaces, UF.DB().leveling, UF.DB().arrowOnly = saved[10], saved[11], saved[12]
    X.forget(); G.invalidate(); G.again()
    return table.concat(out, " | ")
end""")()
near = "Or use your Hearthstone to Goldshire: about 1 min instead of 9"
assert str(r).split(" | ") == [near, "3002 yd/Turn in/|cffffd100" + near + "|r", "nil", near, "nil", "falsenil", "nil", "nil", near.replace("Goldshire", "Nowhere Inn"), "0", "nil", "Far Inn1:40:0",
    "Or use your Hearthstone to Far Inn: about 1 min instead of 3", "Use your Hearthstone to Far Inn", "/Use your Hearthstone to Far Inn/Then: Turn in",
    "walk", "Fly to Darkshire", near.replace("of 9", "of 2"), "Talk to the flight master: fly to Darkshire", "Flying to Darkshirenil", "walk", "walk"], r
print("Flights: only between the points found, several in a row are one ride, the words at the master and in the air: OK")
print("Hearthstone: offered when it is much quicker, ready and its inn is known; learned from binding and landing: OK")

# The dot catches what is near: the wider area on enemies only, given back, and only when the game allows it
r = L("""function()
    local UF = UbermocForever
    local A = UF.Aim
    local saved = { C_NamePlate, C_GamePad, UnitCanAttack, UF.DB().aim }
    local pad, can, enemy = true, true, { nameplate1 = true, nameplate3 = true }
    local plates = {}
    local function plate(unit)
        local p = { UnitFrame = { unit = unit, name = {}, HealthBarsContainer = { healthBar = {} } }, sets = 0 }
        function p:Game() self.points = { { offsetX = -14 } } end                         -- the game gives a nameplate its own area with every unit
        function p:CanChangeHitTestPoints() return can end
        function p:GetHitTestPoints() error("Can't measure restricted regions") end       -- as the game answers an addon
        function p:SetHitTestPoints(t) assert(can and #t == 2 and t[1].relativeTo and t[2].relativeTo); self.points = t; self.sets = self.sets + 1 end
        p:Game()
        plates[#plates + 1] = p
        return p
    end
    local p1, p2, p3 = plate("nameplate1"), plate("nameplate2"), plate("nameplate3")
    C_NamePlate = { GetNamePlates = function() return plates end, GetNamePlateForUnit = function(u) for _, p in ipairs(plates) do if p.UnitFrame.unit == u then return p end end end }
    C_GamePad = { IsEnabled = function() return pad end }
    UnitCanAttack = function(_, u) return enemy[u] end
    UF.DB().aim = { pointer = true, on = true, v2 = true }
    local bad = UF.failures()["Dot catches"]
    bad = bad and bad.n or 0
    local function x(p) return p.points[1].offsetX end
    local out = { A.catchName() }
    local fire = rawget(A._watch, "__scripts").OnEvent
    fire(A._watch, "NAME_PLATE_UNIT_ADDED", "nameplate1"); out[#out + 1] = x(p1) .. "/" .. x(p3)
    A.catchAll(); A.catchAll(); out[#out + 1] = x(p1) .. "/" .. x(p2) .. "/" .. x(p3) .. "/" .. p1.sets .. p2.sets .. p3.sets
    p1:Game(); fire(A._watch, "NAME_PLATE_UNIT_ADDED", "nameplate1"); out[#out + 1] = x(p1)      -- the same nameplate for the next enemy
    p1:Game(); fire(A._watch, "PLAYER_REGEN_ENABLED"); out[#out + 1] = x(p1)                    -- the game set its own in the fight
    can = false; A.nextCatch(1); out[#out + 1] = A.catchName() .. x(p1)                         -- a fight: as it was
    can = true; A.catchAll(); out[#out + 1] = x(p1)
    enemy.nameplate1 = nil; p1:Game(); fire(A._watch, "NAME_PLATE_UNIT_ADDED", "nameplate1"); out[#out + 1] = x(p1)      -- the nameplate goes to a friend
    enemy.nameplate1 = true; A.catchAll(); pad = false; A.catchAll(); out[#out + 1] = x(p1) .. "/" .. x(p3); pad = true
    A.catchAll(); A.togglePointer(); out[#out + 1] = x(p1) .. "/" .. x(p3)
    local f = UF.failures()["Dot catches"]
    out[#out + 1] = (f and f.n or 0) - bad                                                        -- and nothing was refused
    C_NamePlate, C_GamePad, UnitCanAttack, UF.DB().aim = saved[1], saved[2], saved[3], saved[4]
    return table.concat(out, ",")
end""")()
assert str(r) == "Medium,-50/-14,-50/-14/-50/101,-50,-50,A lot-50,-90,-14,-14/-14,-14/-14,0", r
print("The dot catches what is near: enemies only, without asking what the game refuses, and it is given back: OK")

# Full bags: the cheapest thing in the bags against the best thing left in the loot, and nothing goes without a press on what is shown
r = L("""function()
    local UF = UbermocForever
    local FB = UF.FullBags
    UF.DB().fullBagsReagents = false      -- on its own at the end
    local G = {}
    for _, k in ipairs({ "C_Container", "C_Item", "C_Timer", "GetNumLootItems", "GetLootSlotLink", "GetLootSlotInfo", "GetCursorInfo", "CursorHasItem", "ClearCursor", "DeleteCursorItem", "LootSlot", "InCombatLockdown", "ERR_INV_FULL" }) do G[k] = _G[k] end
    local out, later, said, fight = {}, {}, {}, false
    local say = UF.say
    UF.say = function(m) said[#said + 1] = m end
    ERR_INV_FULL = "Inventory is full."
    InCombatLockdown = function() return fight end
    C_Timer = { After = function(_, f) later[#later + 1] = f end }
    local function run() local l = later; later = {}; for _, f in ipairs(l) do f() end end
    -- link = price, class
    local price = { cloth = { 10, 7 }, junk = { 7, 15 }, note = { 1, 12 }, shard = { 0, 15 }, blue = { 2, 4 }, unknown = {}, arrow = { 1, 6 }, sword = { 500, 2 }, ring = { 3, 4 }, rat = { 2, 15 }, tag = { 0, 12 } }
    C_Item = { GetItemInfo = function(l) local p = price[l]; return l, l, 1, 1, 1, "", "", 1, "", 1, p[1], p[2] end }
    local function it(id, link, n, q, extra) local i = { itemID = id, hyperlink = link, itemName = link, stackCount = n, quality = q, iconFileID = 1 }; for k, v in pairs(extra or {}) do i[k] = v end; return i end
    local bags = { [0] = { it(1, "cloth", 5, 1), it(2, "junk", 3, 0), it(3, "note", 1, 1), it(4, "shard", 1, 1, { hasNoValue = true }), it(5, "blue", 1, 3), it(6, "unknown", 1, 0), it(7, "junk", 1, 0, { isLocked = true }) }, [1] = { it(8, "arrow", 1, 1) } }
    local cursor, deletes, obey = nil, 0, true
    C_Container = {
        GetContainerNumSlots = function(b) return bags[b] and #bags[b] or 0 end,
        GetContainerNumFreeSlots = function(b) return 0, b == 1 and 1 or 0 end,
        GetContainerItemInfo = function(b, s) return bags[b] and bags[b][s] or nil end,
        GetContainerItemQuestInfo = function(b, s) return { isQuestItem = false } end,
        PickupContainerItem = function(b, s) cursor = { b, s } end,
    }
    GetCursorInfo = function() if cursor then return "item", bags[cursor[1]][cursor[2]].itemID end end
    CursorHasItem = function() return cursor ~= nil end
    ClearCursor = function() cursor = nil end
    DeleteCursorItem = function() deletes = deletes + 1; if obey then bags[cursor[1]][cursor[2]] = false; cursor = nil end end
    local corpse, took = { { "rat", 1, 0 }, { "sword", 1, 2 } }, {}
    GetNumLootItems = function() return #corpse end
    GetLootSlotLink = function(i) return corpse[i] and corpse[i][1] end
    GetLootSlotInfo = function(i) local c = corpse[i]; return 1, c[1], c[2], nil, c[3], false, c[4] end
    LootSlot = function(i) took[#took + 1] = i end
    local fire = rawget(FB._event, "__scripts").OnEvent
    rawset(UIParent, "GetWidth", function() return 1000 end); rawset(UIParent, "GetHeight", function() return 600 end)
    local function full() fire(FB._event, "UI_ERROR_MESSAGE", 1, ERR_INV_FULL); fire(FB._event, "UI_ERROR_MESSAGE", 1, ERR_INV_FULL) end
    -- only the cloth (50) and the junk (21) may go: not the quest item, the shard, the blue, the unknown, the locked, the quiver
    local l = {}
    for _, e in ipairs(FB.cheapest()) do l[#l + 1] = e.link .. e.value end
    out[#out + 1] = table.concat(l, "/")
    local stack = #UF.Nav._stack
    fire(FB._event, "LOOT_OPENED")
    fire(FB._event, "UI_ERROR_MESSAGE", 1, "Something else"); out[#out + 1] = #later
    full(); out[#out + 1] = #later; run()
    local win, items, at, loot = FB._state()
    out[#out + 1] = tostring(win:IsShown()) .. loot.link .. items[at].link .. (#UF.Nav._stack - stack) .. deletes
    FB.next(); win, items, at = FB._state(); out[#out + 1] = items[at].link; FB.next()
    -- A: the junk goes, then the sword is taken
    FB.destroy(); run()
    out[#out + 1] = tostring(win:IsShown()) .. deletes .. tostring(bags[0][2]) .. table.concat(took, "/") .. (#UF.Nav._stack - stack)
    -- the slot holds something else by now: nothing is destroyed
    full(); run(); bags[0][1] = it(9, "sword", 1, 2); FB.destroy(); run(); out[#out + 1] = deletes .. tostring(cursor)
    -- the game refuses: the cursor is emptied and nothing is taken
    bags[0][1] = it(1, "cloth", 5, 1); obey = false; full(); run(); FB.destroy(); run()
    out[#out + 1] = deletes .. tostring(cursor) .. #took .. tostring(said[#said]:find("did not destroy") ~= nil); obey = true
    -- B: no second question for this corpse, but for the next one
    full(); run(); FB.keep(); full(); run(); out[#out + 1] = tostring(win:IsShown())
    fire(FB._event, "LOOT_OPENED"); full(); run(); out[#out + 1] = tostring(win:IsShown())
    fire(FB._event, "LOOT_CLOSED"); out[#out + 1] = tostring(win:IsShown())
    -- loot worth less: nothing; a quest item always; in a fight and switched off: nothing
    corpse = { { "rat", 1, 0 } }; full(); run(); out[#out + 1] = tostring(win:IsShown())
    corpse = { { "sword", 1, 2 }, { "tag", 1, 1, true } }; full(); run(); win, items, at, loot = FB._state(); out[#out + 1] = tostring(win:IsShown()) .. loot.link; FB.close()
    corpse = { { "ring", 1, 2 } }; full(); run(); out[#out + 1] = tostring(win:IsShown()); FB.close()      -- cheaper, but green against white
    fight = true; full(); run(); out[#out + 1] = tostring(win:IsShown()); fight = false
    FB.toggle(); full(); out[#out + 1] = #later .. tostring(win:IsShown()); FB.toggle()
    out[#out + 1] = deletes .. "/" .. (#UF.Nav._stack - stack)
    -- the list: Y in the window takes the item off the offers for good and shows the next; with nothing left the window closes
    bags[0][2] = it(2, "junk", 3, 0); corpse = { { "sword", 1, 2 } }
    fire(FB._event, "LOOT_OPENED"); full(); run(); FB.neverThis(); win, items, at = FB._state()
    out[#out + 1] = items[at].link .. #items .. tostring(FB.never(2)) .. tostring(FB.couldGo(0, 2)) .. tostring(FB.couldGo(0, 3))
    FB.neverThis(); out[#out + 1] = tostring(win:IsShown()) .. #FB.cheapest() .. neverNames(FB)
    full(); run(); out[#out + 1] = tostring(win:IsShown())
    -- the Y menu of a bag item: on the list, and off again
    local btn = CreateFrame("Button", "FakeKeep", UIParent)
    btn.GetBagID = function() return 0 end; btn.GetID = function() return 2 end
    local instant = C_Item.GetItemInfoInstant
    C_Item.GetItemInfoInstant = function(id) return id, "t", "s", "", 1, 15, 0 end
    local function entry(press)
        UF.ItemMenu.open(btn)
        local text = "-"
        for i = 1, 8 do local e = _G["UbermocForeverItemMenuEntry" .. i]
            if e:IsShown() and (e:GetText() == "Never destroy" or e:GetText() == "May be destroyed again") then text = e:GetText(); if press then rawget(e, "__scripts").PreClick(e) end end end
        UbermocForeverItemMenu:Hide()
        return text
    end
    out[#out + 1] = entry(true) .. ">" .. entry(true) .. ">" .. entry() .. tostring(FB.never(2))
    btn.GetID = function() return 5 end; out[#out + 1] = entry()                       -- a rare item is never offered: nothing to choose
    FB.clearNever(); out[#out + 1] = FB.neverCount()
    -- tools, reagents, poles and keys are on it from the start, can be taken off, and come back with Clear; what a quest asks for is never offered
    local kinds = { [50] = { 5, 0 }, [51] = { 2, 20 }, [52] = { 13, 0 }, [53] = { 15, 1 }, [54] = { 2, 15 }, [55] = { 7, 5 } }
    C_Item.GetItemInfoInstant = function(id) local c = kinds[id] or { 15, 0 }; return id, "", "", "", 1, c[1], c[2] end
    local l = {}
    for _, id in ipairs({ 7005, 6218, 285279, 50, 51, 52, 53, 54, 55 }) do l[#l + 1] = FB.never(id) and 1 or 0 end
    out[#out + 1] = table.concat(l)
    bags[0] = { it(7005, "cloth", 1, 1), it(55, "junk", 1, 0) }; out[#out + 1] = #FB.cheapest()
    btn.GetID = function() return 1 end; out[#out + 1] = entry(true) .. #FB.cheapest() .. FB.neverCount() .. tostring(FB.changed())
    FB.clearNever(); out[#out + 1] = #FB.cheapest()
    local data, log = UF.QuestData, UF.QuestGuide.logQuests
    UF.QuestData = { Q = { [9] = { i = { 55 } } } }; UF.QuestGuide.logQuests = function() return { 9 } end
    out[#out + 1] = #FB.cheapest()
    UF.QuestData, UF.QuestGuide.logQuests = data, log
    -- crafting reagents: on by default, by the kind or the game's mark; one can be let go, and switched off they are like anything else
    UF.DB().fullBagsReagents = nil
    local info = C_Item.GetItemInfo
    C_Item.GetItemInfo = function(l) if l == 56 then return 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, true end return info(l) end
    price[55], price[57] = { 7, 7 }, { 7, 15 }; price[7005] = price.cloth
    local function kept() return (FB.never(55) and 1 or 0) .. (FB.never(56) and 1 or 0) .. (FB.never(57) and 1 or 0) .. #FB.cheapest() end
    out[#out + 1] = tostring(FB.keepReagents()) .. kept()
    FB.setNever(55, "junk", false); out[#out + 1] = kept(); FB.clearNever()
    FB.toggleReagents(); out[#out + 1] = tostring(FB.keepReagents()) .. kept(); FB.toggleReagents()
    out[#out + 1] = kept(); UF.DB().fullBagsReagents = nil
    -- Soul Shards: a warlock's only, once, after the cheapest, with how many there are; a soul bag's are counted and not offered
    do
        local mine, lock = UF.Healthstone.mine, false
        UF.Healthstone.mine = function() return lock end
        local function shard() return it(6265, "shard", 1, 1, { hasNoValue = true }) end
        C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, 15, id == 6265 and 1 or 0 end
        bags = { [0] = { shard(), it(57, "junk", 1, 0), shard(), it(57, "junk", 2, 0) }, [1] = { shard(), shard() } }
        local function l() local s = {}; for _, e in ipairs(FB.cheapest()) do s[#s + 1] = e.link .. e.bag .. e.slot end return table.concat(s, "/") end
        out[#out + 1] = l(); lock = true; out[#out + 1] = l()
        FB.toggleShards(); out[#out + 1] = l(); FB.toggleShards()
        corpse = { { "sword", 1, 2 } }; fire(FB._event, "LOOT_OPENED"); full(); run(); FB.next(); win, items, at = FB._state()
        out[#out + 1] = items[at].link .. ":" .. win.mine.value:GetText()
        local before = deletes; FB.destroy(); run(); out[#out + 1] = (deletes - before) .. tostring(bags[0][1]) .. ":" .. said[#said]
        full(); run(); FB.next(); FB.neverThis(); FB.close(); out[#out + 1] = l() .. ":" .. neverNames(FB); FB.clearNever()
        bags = { [0] = { shard() } }; full(); run(); win, items, at = FB._state(); out[#out + 1] = tostring(win:IsShown()) .. win.mine.value:GetText(); FB.close()
        UF.Healthstone.mine = mine; UF.DB().fullBagsShards = nil
    end
    C_Item.GetItemInfoInstant = instant
    for k, v in pairs({ C_Container = 1, C_Item = 1, C_Timer = 1, GetNumLootItems = 1, GetLootSlotLink = 1, GetLootSlotInfo = 1, GetCursorInfo = 1, CursorHasItem = 1, ClearCursor = 1, DeleteCursorItem = 1, LootSlot = 1, InCombatLockdown = 1, ERR_INV_FULL = 1 }) do _G[k] = G[k] end
    UF.say = say
    UF.DB().fullBags, UF.DB().fullBagsPlace = nil, nil
    rawset(UIParent, "GetWidth", nil); rawset(UIParent, "GetHeight", nil)
    return table.concat(out, ",")
end""")()
assert str(r) == "junk21/cloth50,0,1,truesword" + "junk10,cloth,false1false20,1nil,2nil1true,false,true,false,false,truetag,true,false,0false,2/0,cloth1truetruefalse,false0cloth+junk,false,May be destroyed again>Never destroy>May be destroyed againtrue,-,0,111111100,1,May be destroyed again20true,1,0,true1100,0101,false0001,1100,junk02/junk04,junk02/shard01/junk04,junk02/junk04,shard:You have 4 Soul Shards,1false:Destroyed shard. Soul Shards left: 3.,junk02/junk04:shard,trueYou have 1 Soul Shard", r
print("Full bags: what may go, what is worth it, and nothing without a press on what is shown: OK")

# Better gear: what counts as an upgrade, the weights, and the window (asked once, waits for a fight, nothing goes on without a press)
r = L("""function()
    local UF = UbermocForever
    local U, S = UF.GearUp, UF.GearScore
    local out, later, said, fight, now, keep = {}, {}, {}, false, 100, {}
    local names = { "C_Container", "C_Item", "C_PlayerInfo", "C_PaperDollInfo", "C_Timer", "InCombatLockdown", "GetTime", "CursorHasItem", "ClearCursor", "PickupInventoryItem", "IsInventoryItemLocked",
        "GetInventoryItemLink", "GetInventoryItemTexture", "UnitClass", "CanDualWield", "UnitIsDeadOrGhost", "LootFrame", "QuestFrame", "GossipFrame", "TradeFrame", "StaticPopup1" }
    for _, k in ipairs(names) do keep[k] = rawget(_G, k) end
    local talking = false
    for i = 12, #names do if names[i]:find("Frame") or names[i] == "StaticPopup1" then rawset(_G, names[i], { IsShown = function() return talking and names[i] == "QuestFrame" end }) end end
    local others = UF.Nav.CountOthers; UF.Nav.CountOthers = function() return 0 end        -- the options window is open in this test
    local say, guid, db = UF.say, UF.guid, UbermocForeverDB
    UbermocForeverDB = { seedChecked = true }
    UF.say = function(m) said[#said + 1] = m end
    UF.guid = function() return "geared" end
    local class, dual, level = "WARLOCK", false, 10
    UnitClass = function() return class, class, 9 end
    CanDualWield = function() return dual end
    UnitIsDeadOrGhost = function() return false end
    InCombatLockdown = function() return fight end
    GetTime = function() return now end
    C_Timer = { After = function(_, f) later[#later + 1] = f end }
    local function run() now = now + 5; local l = later; later = {}; for _, f in ipairs(l) do f() end end
    -- id = slot, class, subclass, level needed, stats
    local STA, INT, SP, DPS, ARM, STR, HIT = "ITEM_MOD_STAMINA_SHORT", "ITEM_MOD_INTELLECT_SHORT", "ITEM_MOD_SPELL_POWER_SHORT", "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "RESISTANCE0_NAME", "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_HIT_RATING_SHORT"
    local db2 = { [1] = { "INVTYPE_CHEST", 4, 1, 1, { [ARM] = 20, [STA] = 2 } }, [2] = { "INVTYPE_ROBE", 4, 1, 1, { [ARM] = 25, [STA] = 3, [INT] = 2 } }, [3] = { "INVTYPE_ROBE", 4, 1, 1, { [ARM] = 30 } },
        [4] = { "INVTYPE_FINGER", 4, 0, 1, { [STA] = 1 } }, [5] = { "INVTYPE_FINGER", 4, 0, 1, { [SP] = 4 } }, [6] = { "INVTYPE_FINGER", 4, 0, 1, { [INT] = 6 } },
        [7] = { "INVTYPE_2HWEAPON", 2, 10, 1, { [DPS] = 10, [SP] = 6 } }, [8] = { "INVTYPE_WEAPON", 2, 15, 1, { [DPS] = 8, [SP] = 4 } }, [9] = { "INVTYPE_HOLDABLE", 4, 0, 1, { [SP] = 3 } },
        [10] = { "INVTYPE_CHEST", 4, 1, 20, { [SP] = 30 } }, [11] = { "INVTYPE_WEAPON", 2, 20, 1, { [DPS] = 90 } }, [12] = { "INVTYPE_TRINKET", 4, 0, 1, {} }, [13] = { "", 7, 0, 1, {} },
        [14] = { "INVTYPE_WEAPON", 2, 7, 1, { [DPS] = 12 } }, [15] = { "INVTYPE_FINGER", 4, 0, 1, { ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT = 5, ITEM_MOD_FROST_DAMAGE_DONE_SHORT = 50 } } }
    local unknown = {}
    local function L(id, more) return "|Hitem:" .. id .. "::::::" .. (more or "") .. ":10|h[I" .. id .. "]|h" end
    local function idOf(l) return tonumber(tostring(l):match("item:(%d+)")) end
    C_Item = { GetItemInfoInstant = function(l) local i = db2[idOf(l)]; return idOf(l), "", "", i[1], 1, i[2], i[3] end,
        GetItemInfo = function(l) if unknown[idOf(l)] then return nil end return "I", l end, GetItemStats = function(l) return db2[idOf(l)][5] end }
    C_PlayerInfo = { CanUseItem = function(id) return level >= db2[id][4] end }
    C_PaperDollInfo = { CursorCanGoInSlot = function() return true end }
    IsInventoryItemLocked = function() return false end
    GetInventoryItemTexture = function() return 1 end
    local worn, bag, cursor, binds = { [5] = L(1), [11] = L(4), [16] = L(8), [17] = L(9) }, {}, nil, false
    GetInventoryItemLink = function(_, s) return worn[s] end
    C_Container = { GetContainerNumSlots = function(b) return b == 0 and 8 or 0 end, GetContainerItemInfo = function(b, s) return b == 0 and bag[s] and { hyperlink = bag[s], itemID = idOf(bag[s]), iconFileID = 1, isBound = not binds } or nil end,
        PickupContainerItem = function(b, s) cursor = s end }
    CursorHasItem = function() return cursor ~= nil end
    ClearCursor = function() cursor = nil end
    PickupInventoryItem = function(s) if binds then return end worn[s], bag[cursor], cursor = bag[cursor], worn[s], nil end
    local function c(id) local r = U.compare(L(id)); return r and (r.slot .. ":" .. math.floor(r.gain * 10 + 0.5) / 10) or "no" end
    -- robe better, plain cloth not; rings: the empty slot; the staff loses against both hands together; a wand slot item none; nothing for a trinket without stats but in an empty slot
    out[#out + 1] = c(2) .. " " .. c(3) .. " " .. c(5) .. " " .. c(7) .. " " .. c(14) .. " " .. c(12) .. " " .. c(13) .. " " .. c(11) .. " " .. c(15)
    worn[12] = L(5); out[#out + 1] = c(6) .. " " .. c(5)                                     -- the weaker ring goes; not the same ring twice
    worn[13], worn[14] = L(12), L(12); out[#out + 1] = c(12)
    worn[16], worn[17] = L(7), nil; out[#out + 1] = c(9) .. " " .. c(8)                      -- with a staff nothing goes in the off hand
    class, dual = "ROGUE", true; worn[16], worn[17] = L(14), nil; out[#out + 1] = c(8)        -- the empty off hand, at half
    worn[16] = L(11); worn[17] = nil; out[#out + 1] = c(14); class, dual = "WARLOCK", false      -- a fishing pole in hand
    worn[16], worn[17], worn[13], worn[14], worn[12] = L(8), L(9), nil, nil, nil
    -- the weights: ours, changed, back
    out[#out + 1] = S.weightText("STA") .. "/" .. S.roleCount(); S.nextWeight("STA", 1); out[#out + 1] = S.weightText("STA") .. tostring(S.changed()); S.nextWeight("STA", -1); out[#out + 1] = tostring(S.changed())
    S.nextWeight("ARMOR", -1); S.nextWeight("ARMOR", -1); out[#out + 1] = ("%g"):format(S.weight("ARMOR")); S.reset(); out[#out + 1] = S.weightText("ARMOR")
    class = "PRIEST"; S.nextRole(1); out[#out + 1] = S.roleName() .. S.weight("HEAL"); class = "WARLOCK"; out[#out + 1] = S.roleName()
    -- every weight goes by 0.1, all the way from 0 to 10 and back, and is the suggested one again on the way
    for _, stat in ipairs({ "STA", "RDPS", "SP" }) do
        for i = 1, 110 do S.nextWeight(stat, -1) end
        assert(S.weight(stat) == 0, stat)
        for i = 1, 110 do
            S.nextWeight(stat, 1); assert(math.abs(S.weight(stat) - math.min(10, i / 10)) < 1e-9, stat .. S.weightText(stat))
            if S.weight(stat) == S.default(stat) then assert(not S.changed(), stat); S._hit = (S._hit or 0) + 1 end
        end
        S.reset()
    end
    assert(S._hit == 3, S._hit); S._hit = nil
    S.nextWeight("ARMOR", 1); assert(S.weight("ARMOR") == 0.12); S.nextWeight("ARMOR", -1); assert(not S.changed())
    -- health every 5 seconds counts, under either of the game's names for it, and is named in what changes
    db2[16] = { "INVTYPE_FINGER", 4, 0, 1, { ITEM_MOD_HEALTH_REGEN_SHORT = 4 } }; db2[17] = { "INVTYPE_FINGER", 4, 0, 1, { ITEM_MOD_HEALTH_REGENERATION_SHORT = 6 } }
    assert(S.weight("HP5") == 0.5 and S.worth(S.stats(L(16)), 11) == 2 and S.worth(S.stats(L(17)), 11) == 3, "HP5")
    assert(S.difference(S.stats(L(17)), S.stats(L(16))) == "|cff40ff40+2 Health per 5 sec|r")
    -- the bags: at login nothing is asked, what comes later is
    U._fresh(); later = {}
    rawset(UIParent, "GetWidth", function() return 1600 end); rawset(UIParent, "GetHeight", function() return 900 end)
    local function fire(e) rawget(U._event, "__scripts").OnEvent(U._event, e) end
    local function bags() fire("BAG_UPDATE_DELAYED"); run() end
    local function shown() local w, i = U._state(); return w and w:IsShown() and idOf(i.link) or 0 end
    bag[1], bag[2] = L(6), L(10)                                                              -- a better ring, and a robe for level 20
    fire("PLAYER_ENTERING_WORLD"); run(); out[#out + 1] = "login " .. shown()
    local stack = #UF.Nav._stack
    bag[3] = L(2); unknown[2] = true; bags(); out[#out + 1] = shown(); unknown[2] = nil; run(); out[#out + 1] = shown() .. "+" .. (#UF.Nav._stack - stack)
    local w = U._state(); out[#out + 1] = w.title.text.__text .. " " .. w.what.__text
    now = now - 5; local a = U.accept(); out[#out + 1] = tostring(a) .. shown()                  -- pressed the moment it opened: not meant for it
    now = now + 10; U.accept(); out[#out + 1] = idOf(worn[5]) .. "/" .. idOf(bag[3]) .. "/" .. shown() .. "+" .. (#UF.Nav._stack - stack); run(); bags(); out[#out + 1] = shown()       -- on, and the old robe is no news
    bag[4] = L(5); fight = true; bags(); out[#out + 1] = shown(); fight = false; fire("PLAYER_REGEN_ENABLED"); run(); out[#out + 1] = shown()
    fight = true; fire("PLAYER_REGEN_DISABLED"); out[#out + 1] = shown(); fight = false; talking = true; fire("PLAYER_REGEN_ENABLED"); run(); out[#out + 1] = shown(); talking = false; fire("PLAYER_REGEN_ENABLED"); run(); out[#out + 1] = shown()
    now = now + 5; U.decline(); run(); bags(); out[#out + 1] = "no " .. shown()                   -- B: not asked again
    bag[5] = L(5); bags(); out[#out + 1] = shown(); bag[5] = nil
    binds = true; level = 20; fire("PLAYER_LEVEL_UP"); run(); out[#out + 1] = "level " .. shown()             -- now you can wear it
    now = now + 5; U.accept(); out[#out + 1] = tostring(cursor) .. #said; binds = false; cursor = nil; run()  -- the game asks itself: the item stays on the cursor
    out[#out + 1] = tostring(U.lookNow()) .. shown(); now = now + 5; U.decline(); run(); out[#out + 1] = shown(); now = now + 5; U.decline(); run()
    out[#out + 1] = shown(); now = now + 5; U.decline(); run(); out[#out + 1] = shown()
    U.toggle(); bag[6] = L(7); worn[16], worn[17] = nil, nil; bags(); out[#out + 1] = "off " .. shown(); U.toggle(); run(); out[#out + 1] = shown()
    out[#out + 1] = #UF.Nav._stack - stack
    for _, k in ipairs(names) do rawset(_G, k, keep[k]) end
    UF.say, UF.guid, UbermocForeverDB, UF.Nav.CountOthers = say, guid, db, others
    rawset(UIParent, "GetWidth", nil); rawset(UIParent, "GetHeight", nil)
    return table.concat(out, " | ")
end""")()
assert str(r) == ("5:1.5 no 12:4.0 no no 13:0.0 no no 12:4.0 | 11:1.8 no | no | no no | 17:20.0 | no | 0.6/1 | 0.7 (was 0.6)true | false | 0 | 0.02 | Healing1 | Damage | login 0 | 0 | 2+1 | "
    "Upgrade: 94% better |cff40ff40+5 Armor|r, |cff40ff40+1 Stamina|r, |cff40ff40+2 Intellect|r | false2 | 2/1/0+0 | 0 | 0 | 5 | 0 | 0 | 5 | no 0 | 0 | level 10 | 20 | true10 | 5 | 6 | 0 | off 0 | 0 | 0"), r
print("Better gear: compared by your weights, asked once, not in a fight or a conversation, put on only by a press: OK")

# Disenchant or sell (1.4.131), and the auction house, flight master and repair buttons. FAKE: one group of gear, prices, an enchanter of skill 100
r = L("""function()
    local UF = UbermocForever
    local C, T, Pr, out = UF.Crafting, UF.Trainers, UF.Prices, {}
    local kept = { UF.DISENCHANT, UF.DISENCHANT_NEVER, T.professions, Pr.of, rawget(_G, "C_Item"), C.cut, C.itemName, rawget(_G, "GameTooltip"), rawget(_G, "InCombatLockdown") }
    UF.DISENCHANT, UF.DISENCHANT_NEVER = "4|2|1|99|50|11,80,1,2;12,20,1,1|900", ""
    C._reset()
    local rank, price = 100, { [11] = { 100, 50 }, [12] = { 1000, 9 } }
    T.professions = function() return rank and { { line = 333, rank = rank } } or {} end
    Pr.of = function(id) if price[id] then return price[id][1], price[id][2], 0 end end
    C.cut = function() return 0.05 end
    C.itemName = function(id) return "Mat" .. id end
    C_Item = { GetItemInfoInstant = function() return 900, "", "", "", 1, 4, 1 end, GetItemInfo = function() return "Vest", "l", 2, 20, nil, nil, nil, nil, nil, nil, 200 end }
    InCombatLockdown = function() return false end
    local function best(bound) local a = C.advise(900, nil, bound); return a and tostring(a.best) .. math.floor(a.disenchant or -1) or "nil" end
    out[#out + 1] = best(true)                                                  -- 80% of 1.5 x 100 and 20% of 1000, after the cut: 304 with luck, 142 without; a vendor 200
    do      -- the author's lottery (1.4.133): 90% of something for 2, two chances of 5% for 100000. Bought for 15 it loses nearly always, so it is worth 2
        local g = { gives = { { 11, 0.9, 1, 1 }, { 12, 0.05, 1, 1 }, { 13, 0.05, 1, 1 } } }
        local cut_ = C.cut; C.cut = function() return 0 end
        price = { [11] = { 2, 50 }, [12] = { 100000, 50 }, [13] = { 100000, 50 } }
        local v, _, avg, pay = C.dust(g); local said_ = { math.floor(v + 0.5), math.floor(avg), pay, C.odds(g, 15) }
        g.gives = { { 11, 0.75, 1, 2 }, { 12, 0.2, 1, 1 }, { 13, 0.05, 1, 1 } }      -- one chance in five does not carry it either; 1 or 2 pieces: half the time it is 2
        v, _, avg, pay = C.dust(g); said_[#said_ + 1] = v; said_[#said_ + 1] = pay; said_[#said_ + 1] = C.odds(g, 3)
        _G.lottery = table.concat(said_, " ")
        C.cut = cut_; price = { [11] = { 100, 50 }, [12] = { 1000, 9 } }
    end
    price[900] = { 900, 3 }; out[#out + 1] = best(false) .. " " .. best(true)    -- tradable and dear at the auction house; bound: not
    price[11] = { 1, 50 }; out[#out + 1] = best(true)
    price[12] = nil; out[#out + 1] = best(true); price[11], price[12] = { 100, 50 }, { 1000, 9 }
    rank = 40; out[#out + 1] = best(true) .. " " .. C.advise(900, nil, true).need
    rank = nil; out[#out + 1] = best(true); rank = 100
    local lines = {}
    GameTooltip = { AddLine = function(_, a) lines[#lines + 1] = a end, AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. "=" .. b end }
    C.adviceTip(GameTooltip, { id = 900, lines = { { leftText = "Vest" } } })
    out[#out + 1] = lines[1] .. lines[2] .. ";" .. lines[#lines]
    C.toggleAdvice(); out[#out + 1] = best(true); C.toggleAdvice(); UF.DB().deTip = nil
    UF.DISENCHANT, UF.DISENCHANT_NEVER, T.professions, Pr.of, C_Item, C.cut, C.itemName, GameTooltip, InCombatLockdown = table.unpack(kept, 1, 9)
    C._reset()
    -- the three new buttons: people of the data, your side only
    local G = UF.QuestGuide
    local d = G.data()
    local n = {}
    for _, k in ipairs({ "auction", "flight", "repair" }) do
        local list = T.points(k, { faction = "A", level = 30, class = 9, race = 1 })
        assert(#list >= (k == "auction" and 3 or 20), k .. #list)
        n[#n + 1] = tostring(G.STAY[k]) .. T.KINDS[k].label
    end
    out[#out + 1] = table.concat(n)
    return table.concat(out, "|")
end""")()
assert str(r) == ("vendor142|auction142 vendor142|vendor1|nil-1|vendor142 50|nil|Disenchants into:  Mat11 x1-2=80%;Best: sell it at the auction house|nil|"
    "trueAuctioneer: trueFlight master: trueRepairs: ") or print("GOT", r), r
lot = L("lottery")
assert str(L("twiceSaid")) == "h1,h2,h3,h2,h1,h2,b1,b2,b1,h1,h2,h3,h4,h4,b1 | list,bagstruetrue,bags,list", L("twiceSaid")
assert str(lot) == "2 10001 2.0 10 3.0 2 63", lot
print("Disenchant or sell, and the auction house, flight master and repair buttons: OK")

# The wheels (Wheel.lua): the pet's (PetWheel.lua) and the ground markers (GroundMarkers.lua). The secure snippets themselves run in a small copy of the game's restricted environment
r = L("""function()
    local UF = UbermocForever
    local Wh, W, M, out = UF.Wheel, UF.PetWheel, UF.GroundMarkers, {}
    local names = { "GetPetActionInfo", "UnitExists", "UnitClass", "C_GamePad", "InCombatLockdown", "GetBindingAction", "GetCVar", "SetCVar", "PetFrame", "GetPetActionCooldown", "ClearOverrideBindings", "IsRaidMarkerActive" }
    local was = {}; for _, n in ipairs(names) do was[n] = rawget(_G, n) end
    local d = UF.DB()
    PETICON = "claws"
    local function pet(more)
        local b = { { "PET_ACTION_ATTACK", "PETICON", true }, { "PET_ACTION_FOLLOW", "PETICON", true, true }, { "PET_ACTION_MOVE_TO", "PETICON", true }, { "Torment", 11, false, false, true, true }, { "Sacrifice", 12, false, false, false, false },
            [8] = { "PET_MODE_ASSIST", "PETICON", true }, [9] = { "PET_MODE_DEFENSIVEASSIST", "PETICON", true, true }, [10] = { "PET_MODE_PASSIVE", "PETICON", true } }
        for k, v in pairs(more or {}) do b[k] = v end
        return b
    end
    local bar = pet()
    GetPetActionInfo = function(i) local b = bar[i]; if b then return table.unpack(b, 1, 6) end end
    UnitExists = function() return true end; UnitClass = function() return "Warlock", "WARLOCK" end; GetPetActionCooldown = function() return 0, 0, 1 end; PetFrame = CreateFrame("Frame", nil, UIParent)
    local uw, uh = rawget(UIParent, "GetWidth"), rawget(UIParent, "GetHeight"); UIParent.GetWidth = function() return 1920 end; UIParent.GetHeight = function() return 1080 end
    local fight, cvars = false, { GamePadEmulateShift = "PADPADDLE1", GamePadEmulateCtrl = "PADPADDLE3", GamePadStickAxisButtons = "0" }
    InCombatLockdown = function() return fight end; GetCVar = function(n) return cvars[n] or "0" end; SetCVar = function(n, v) cvars[n] = v end
    local acts = { PADPADDLE2 = "INTERACTTARGET", ["SHIFT-PADPADDLE2"] = "INTERACTTARGET", PADPADDLE4 = "JUMP", ["SHIFT-PADPADDLE4"] = "TOGGLEMAP", ["CTRL-PADPADDLE4"] = "JUMP" }
    GetBindingAction = function(k) return acts[k] or "" end
    local pads, sticks, down = { "PAD1", "PADPADDLE2" }, { "Movement", "Right" }, true
    local x, y = 0, 0
    C_GamePad = { StickIndexToConfigName = function(i) return sticks[i + 1] end, ButtonIndexToBinding = function(i) return pads[i + 1] end,
        GetDeviceMappedState = function() return { buttons = { false, down }, sticks = { { x = 0, y = 0 }, { x = x, y = y } } } end }
    local ways = { "Up", "Right", "Down", "Left" }
    local function rig(w)          -- one wheel with its snippets
        local R = { bound = {} }
        local header = w._parts()
        header.__attr = header.__attr or {}
        local at = header.__attr
        local owner = { GetAttribute = function(_, k) return at[k] end, SetAttribute = function(_, k, v) at[k] = v end, ClearBindings = function() R.bound = {} end,
            SetBindingClick = function(_, _, k, to) R.bound[k] = to end, CallMethod = function(_, n, ...) R.said = n; header[n](header, ...) end, GetFrameRef = function() return { EnableGamePadStick = function(_, v) R.on = v end } end }
        header.GetAttribute = function(_, k) return at[k] end
        function R.run(which, isDown, way)
            local me = { way = way }
            local self_ = { SetAttribute = function(_, k, v) me[k] = v end, GetAttribute = function(_, k) return me[k] end }
            local text = Wh.SNIPPET[which]; assert(not text:find("[{}]") and not text:find("function"), which)
            local fn = assert(load("local self, button, down, owner = ... " .. text, which, "t", { math = math, GetGamePadState = C_GamePad.GetDeviceMappedState, tostring = tostring }))
            if fn(self_, "LeftButton", isDown, owner) == false then return "nothing" end
            return tostring(me.type) .. ":" .. tostring(me.action) .. ":" .. tostring(me.macrotext)
        end
        R.at = at
        -- the stick goes to a spot over one or two directions, the way the game would send them, and comes back
        local press_ = { false, false, false, false }
        function R.to(nx, ny)
            local got = {}
            x, y = nx, ny
            local want = { ny > 0.5, nx > 0.5, ny < -0.5, nx < -0.5 }
            for i = 1, 4 do if want[i] and not press_[i] then press_[i] = true; got[#got + 1] = R.run("flick", true, i) end end
            for i = 1, 4 do if not want[i] and press_[i] then press_[i] = false; got[#got + 1] = R.run("flick", false, i) end end
            for _, g_ in ipairs(got) do if g_ ~= "nothing" then return g_ end end
            return "nothing"
        end
        return R
    end
    out[#out + 1] = table.concat(W.free(), ",") .. ";" .. W.keyWords() .. ";" .. M.keyWords() .. ";" .. tostring(W.sync()) .. tostring(M.sync()) .. cvars.GamePadStickAxisButtons .. d.stickButtons
    out[#out + 1] = tostring(W.passes("Left")) .. tostring(W.passes("Movement")) .. tostring(W.passes("Right")) .. tostring(W.passes("Camera"))
    local _, items = W._parts()
    local l = {}; for i, e in ipairs(items) do l[i] = e.spot .. e.name .. "=" .. (e.pad or "-") end; table.sort(l); out[#out + 1] = table.concat(l, ",")
    local R = rig(W)
    local function n_() local n = 0; for _ in pairs(R.bound) do n = n + 1 end return n end
    -- before a direction was ever heard: letting go chooses
    x, y = 0, 0; out[#out + 1] = R.run("hold", true) .. R.said .. tostring(R.on) .. n_() .. tostring(R.bound["SHIFT-PAD1"]) .. tostring(R.bound["PADRSTICKUP"]) .. tostring(W.isOpen())
    out[#out + 1] = R.run("hold", false) .. R.said .. tostring(R.on) .. n_() .. tostring(W.isOpen())
    R.run("hold", true); x, y = 0, 1; W.look(); out[#out + 1] = "old way " .. R.run("hold", false)
    R.run("hold", true); out[#out + 1] = "looking round " .. R.run("hold", false); x, y = 0, 0
    -- flicks: out, held there, back; every place, straight and over the corners, on the way back one direction first
    local r7 = math.sqrt(0.5)
    local dirs = { { 0, 1 }, { r7, r7 }, { 1, 0 }, { r7, -r7 }, { 0, -1 }, { -r7, -r7 }, { -1, 0 }, { -r7, r7 } }
    local by = {}; for _, e in ipairs(items) do by[e.spot] = e end
    for i, v in ipairs(dirs) do
        R.run("hold", true)
        assert(R.to(v[1], v[2]) == "nothing", "chosen too early " .. i)
        assert(R.at.spot == i and W.isOpen(), i .. " picked " .. tostring(R.at.spot))
        local half = R.to(v[1] * 0.75, v[2] * 0.6); local got = half ~= "nothing" and half or R.to(0, 0)
        assert(got:find(":" .. tostring(by[i].slot) .. ":", 1, true), i .. " gave " .. got)
        assert(not W.isOpen() and n_() == 0 and R.on == false, "still open")
        assert(R.run("hold", false) == "nothing")
    end
    -- round the edge from the top to the right, then let go of the held button there: that one is chosen, once
    R.run("hold", true); R.to(0, 1); R.to(r7, r7); out[#out + 1] = "edge " .. R.at.spot; R.to(1, 0); out[#out + 1] = R.at.spot .. " let go " .. R.run("hold", false) .. tostring(W.isOpen()) .. R.to(0, 0)
    -- a button, and nothing by the stick after it
    R.run("hold", true); R.run("direct", true); R.to(0, 1); out[#out + 1] = "pressed " .. R.to(0, 0) .. R.run("hold", false)
    R.run("hold", true); R.to(-1, 0); local _, _, wheel = W._parts()
    out[#out + 1] = wheel.name:GetText() .. "/" .. wheel.hint:GetText():gsub("|A.-|a", "Y") .. " " .. R.run("second", true) .. tostring(W.isOpen()); R.to(0, 0); R.run("hold", false)
    R.run("hold", true); down = false; out[#out + 1] = "lost " .. R.run("direct", true) .. n_() .. tostring(R.on); down = true
    -- four abilities: ten things, eight places, the others by button
    bar = pet({ [6] = { "Third", 13, false, false, true, false }, [7] = { "Fourth", 14, false, false, true, false } }); W.sync(); _, items = W._parts()
    l = {}; for i, e in ipairs(items) do if not e.token then l[#l + 1] = e.name .. (e.spot or "-") .. tostring(e.pad) end end; out[#out + 1] = table.concat(l, ","); W.paint()
    bar = {}; W.sync(); out[#out + 1] = "empty " .. R.run("hold", true)
    fight = true; out[#out + 1] = tostring(W.sync()) .. #(select(2, W._parts())) .. tostring(W.late()); fight = false
    bar = { [4] = { "Torment", 11, false, false, true, false }, [9] = { "PET_MODE_PASSIVE", "PETICON", true, true } }; W.refresh()
    local badge, row, word = W._frame(); out[#out + 1] = tostring(badge:IsShown()) .. word:GetText() .. tostring(row[1]:IsShown()) .. tostring(row[2]:IsShown()) .. tostring(UF.Fade.forced.petbar())
    -- the markers: skull on top, the numbers of the ground, one that is down moves or goes, all go with none pointed at
    IsRaidMarkerActive = function(n) return n == 8 end; M.sync(); local G = rig(M); G.at.flick = 1
    G.run("hold", true); G.to(0, 1); local _, _, mw = M._parts(); out[#out + 1] = mw.hint:GetText():gsub("|A.-|a", "Y"); out[#out + 1] = G.to(0, 0); G.run("hold", false)
    G.run("hold", true); G.to(-r7, r7); out[#out + 1] = G.to(0, 0); G.run("hold", false)
    G.run("hold", true); G.to(1, 0); out[#out + 1] = G.run("second", true); G.to(0, 0); G.run("hold", false); G.run("hold", true); out[#out + 1] = G.run("second", true); G.run("hold", false)
    -- the buttons: the marker's makes way for the pet's
    W.nextKey(); out[#out + 1] = W.key() .. " " .. M.key(); d.petWheelKey = nil
    W.toggle(); out[#out + 1] = tostring(UF.Fade.forced.petbar()) .. tostring(badge:IsShown()) .. #(select(2, W._parts())) .. cvars.GamePadStickAxisButtons; M.toggle(); out[#out + 1] = cvars.GamePadStickAxisButtons .. tostring(d.stickButtons); M.toggle(); W.toggle()
    acts = {}; out[#out + 1] = tostring(W.on()) .. W.keyWords()                                           -- no free button: the game's bar stays
    local function pl(...) local a_, b_ = Wh.place(...); return math.floor(a_) .. "," .. math.floor(b_) end
    out[#out + 1] = pl(200, 1000, 600, { 100, 400, 300, 500 }, {}) .. " " .. pl(200, 1000, 600, { 100, 100, 300, 200 }, {}) .. " " .. pl(200, 1000, 600, { 100, 400, 300, 500 }, { { 0, 0, 250, 300 } }) .. " " .. pl(200, 300, 220, { 0, 0, 300, 220 }, {})
    W.refresh(); M.refresh()
    for _, name_ in ipairs(select(2, UF.failures())) do assert(not name_:find("Wheel"), name_ .. UF.failures()[name_].err) end
    d.petWheel, d.petWheelKey, d.groundMarkers, d.groundMarkersKey, d.stickButtons = nil, nil, nil, nil, nil; rawset(UIParent, "GetWidth", uw); rawset(UIParent, "GetHeight", uh)
    for _, n__ in ipairs(names) do _G[n__] = was[n__] end
    return table.concat(out, " | ")
end""")()
assert str(r).replace("\n", "/") == ('SHIFT-PADPADDLE2,CTRL-PADPADDLE2,CTRL-PADPADDLE4;PADPADDLE1 + PADPADDLE2;PADPADDLE3 + PADPADDLE2;truetrue10 | truetruefalsefalse | 1Attack=PAD1,2Move to=PAD3,3Passive=PADDRIGHT,4Defensive=PADDUP,5Assist=PADDLEFT,6Sacrifice=PADRSHOULDER,7Torment=PADLSHOULDER,8Follow=PAD2 | nothingOpenedtrue52UbermocForeverPetWheelDo1UbermocForeverPetWheelWay1true | nothingClosedfalse0false | old way pet:1:nil | looking round nothing | edge 2 | 3 let go pet:10:nilfalsenothing | pressed nothingnothing | Torment/Turn off/Triangle Use pet:4:nilfalse | lost nothing0false | Torment7PADLSHOULDER,Sacrifice6PADRSHOULDER,Third-PADLTRIGGER,Fourth-PADRTRIGGER | empty nothing | false0true | truePassivetruefalsetrue | Move it here/Triangle Remove | macro:nil:/clearworldmarker 8//worldmarker [@cursor] 8 | macro:nil:/clearworldmarker 5//worldmarker [@cursor] 5 | macro:nil:/clearworldmarker 1 | macro:nil:/clearworldmarker all | CTRL-PADPADDLE2 SHIFT-PADPADDLE2 | falsefalse01 | 0nil | falsenone free | 100,190 310,50 310,350 50,10'), r
print("Wheels: a flick chooses, letting go closes, walking goes on, the buttons on it, the pet and the ground markers: OK")

# Professions in the Y menu: disenchanting by the tooltip, locked boxes, and the professions whose recipes use the item
r = L("""function()
    local UF = UbermocForever
    local P, M = UF.Professions, UF.ItemMenu
    local out, later = {}, {}
    local saved = {}
    local names = { "C_Item", "C_Container", "C_SpellBook", "C_Spell", "C_TradeSkillUI", "C_TooltipInfo", "C_Timer", "GetProfessions", "GetProfessionInfo", "MerchantFrame", "Enum",
        "ITEM_DISENCHANT_NOT_DISENCHANTABLE", "ITEM_DISENCHANT_MIN_SKILL", "IsPlayerSpell", "IsSpellKnown" }
    for _, k in ipairs(names) do saved[k] = rawget(_G, k) end
    local guid = UF.guid
    UF.guid = function() return "crafter" end
    IsPlayerSpell, IsSpellKnown, MerchantFrame = nil, nil, nil
    Enum = { SpellBookSpellBank = { Player = 0 } }
    ITEM_DISENCHANT_NOT_DISENCHANTABLE, ITEM_DISENCHANT_MIN_SKILL = "Cannot be disenchanted", "Disenchanting requires %s (%d)"
    local red, white = { r = 1, g = 0.125, b = 0.125 }, { r = 1, g = 1, b = 1 }
    local function tip(...) local t = { { leftText = "Name" } }; for _, v in ipairs({ ... }) do t[#t + 1] = type(v) == "table" and v or { leftText = v, leftColor = white } end; return t end
    local function de(...) local a, b = P.canDisenchant(...); return (a and "y" or "n") .. (b or "") end
    out[#out + 1] = de(4, 2, tip("Soulbound")) .. de(4, 1, tip("Soulbound")) .. de(4, 5) .. de(2, 3) .. de(4, 2, tip("Cannot be disenchanted"))
        .. de(4, 3, tip({ leftText = "Disenchanting requires Enchanting (225)", leftColor = red })) .. de(4, 3, tip({ leftText = "Disenchanting requires Enchanting (25)", leftColor = white }))
        .. de(15, 1, tip("Can be disenchanted.")) .. de(12, 1, tip("An enchanter could disenchant this.")) .. de(9, 1, tip("Teaches you to disenchant.")) .. de(15, 1, tip("Junk"))
        .. de(7, 2, tip("Cannot be disenchanted"), nil, 247883) .. de(7, 2, nil, nil, 247883) .. de(7, 2, tip("The faint magic within can be extracted with the Disenchanting skill.", "Cannot be disenchanted"))
        .. de(7, 2, tip("Cannot be disenchanted"))
    -- an enchanter and tailor who is a rogue and carries skeleton keys
    local known = { [13262] = true, [1804] = true }
    C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end,
        GetSpellBookItemInfo = function(i) return ({ [11] = { spellID = 7411 }, [21] = { spellID = 99 }, [22] = { spellID = 3908 }, [31] = { spellID = 7620 } })[i] end }
    C_Spell = { GetSpellName = function(id) return ({ [13262] = "Disenchant", [1804] = "Pick Lock" })[id] end }
    GetProfessions = function() return 1, 2, nil, 4 end
    GetProfessionInfo = function(i)
        if i == 1 then return "Enchanting", 0, 1, 75, 1, 10, 333 elseif i == 2 then return "Tailoring", 0, 1, 75, 2, 20, 197 end
        return "Fishing", 0, 1, 75, 1, 30, 356
    end
    local recipes = { [1] = { true, 2589, 2320 }, [2] = { true, 2589 }, [3] = { false, 2589, 77 } }
    local open = { professionID = 197, professionName = "Tailoring" }
    C_TradeSkillUI = {
        CanTradeSkillShowCraftingUI = function(id) return id == 7411 or id == 3908 end,
        GetChildProfessionInfo = function() return { professionID = 0 } end, GetBaseProfessionInfo = function() return open end,
        GetAllRecipeIDs = function() return { 1, 2, 3 } end, GetRecipeInfo = function(id) return { learned = recipes[id][1] } end,
        GetRecipeSchematic = function(id) local l = {}; for i = 2, #recipes[id] do l[#l + 1] = { reagents = { { itemID = recipes[id][i] }, { itemID = recipes[id][i] } } } end
            return { reagentSlotSchematics = l } end,
    }
    C_Timer = { After = function(_, fn) later[#later + 1] = fn end }
    local function run() while later[1] do table.remove(later, 1)() end end
    local function fire() rawget(P._event, "__scripts").OnEvent(P._event, "TRADE_SKILL_LIST_UPDATE") end
    fire(); fire(); out[#out + 1] = #later; run()
    local function uses(id) local l = {}; for _, u in ipairs(P.uses(id)) do l[#l + 1] = u.name .. u.n .. ":" .. u.spell end; return table.concat(l, "+") end
    out[#out + 1] = uses(2589) .. "/" .. uses(2320) .. "/" .. uses(77)
    -- somebody else's window is not yours
    C_TradeSkillUI.IsTradeSkillLinked = function() return true end
    recipes[1][2] = 78; P.read(); run(); out[#out + 1] = uses(78) .. uses(2589); C_TradeSkillUI.IsTradeSkillLinked = nil; recipes[1][2] = 2589
    -- the menu
    local items = { { 10, 4, 2, tip("Soulbound") }, { 2589, 7, 1, tip("Junk") }, { 4633, 15, 1, tip("Locked", "Requires Lockpicking (125)") } }
    local at, bagged = 1, { [15869] = 1, [15870] = 2, [15872] = 1 }
    C_Item = { GetItemInfoInstant = function(id) for _, i in ipairs(items) do if i[1] == id then return id, "", "", "", 1, i[2], 5 end end return id, "", "", "", 1, 15, 0 end,
        GetItemInfo = function(id) for _, i in ipairs(items) do if i[1] == id then return "n", "l", i[3] end end end,
        GetItemCount = function(id) return bagged[id] or 0 end, IsUsableItem = function(id) return id ~= 15872 end }
    C_Container = { GetContainerItemInfo = function(_, s) return { itemID = items[at][1], hyperlink = "|cff|Hitem:1|h[Thing]|h|r", stackCount = 1 } end,
        SortBags = function() end, PickupContainerItem = function() end }
    C_TooltipInfo = { GetBagItem = function() return { lines = items[at][4] } end }
    local btn = CreateFrame("Button", "FakeCraft", UIParent)
    btn.GetBagID = function() return 1 end; btn.GetID = function() return 7 end
    local function attr(e, k) local v = e:GetAttribute(k); if type(v) == "table" then v = nil end; return v end       -- the stub gives a table for one never set
    local function menu(n)
        at = n; UF.ItemMenu.open(btn)
        local l = {}
        for i = 1, 12 do local e = _G["UbermocForeverItemMenuEntry" .. i]
            if e:IsShown() and (e:GetAttribute("type") == "spell" or e:GetAttribute("type") == "item") then
                l[#l + 1] = e:GetText() .. "=" .. tostring(attr(e, "spell") or attr(e, "item")) .. "@" .. tostring(attr(e, "target-bag")) .. "." .. tostring(attr(e, "target-slot"))
            end end
        UbermocForeverItemMenu:Hide()
        return "[" .. table.concat(l, "+") .. "]"
    end
    out[#out + 1] = menu(1) .. menu(2) .. menu(3)
    P.toggle(); out[#out + 1] = menu(1); P.toggle()
    MerchantFrame = CreateFrame("Frame", nil, UIParent); out[#out + 1] = menu(1)
    out[#out + 1] = tostring(P.keyFor(150)) .. tostring(P.keyFor(200)) .. tostring(P.keyFor())
    for _, k in ipairs(names) do rawset(_G, k, saved[k]) end
    UF.guid = guid
    UF.DB().professionItems, UF.DB().itemProfessions = nil, nil
    return table.concat(out, ",")
end""")()
assert str(r) == ("ynnyny225yyynnyyyn,1,Tailoring2:3908/Tailoring1:3908/,Tailoring2:3908,"
    "[Disenchant=13262@1.7][Tailoring (2 recipes)=3908@nil.nil][Pick Lock (needs 125)=1804@1.7+Open with a skeleton key=item:15870@1.7],[],[],15870nil15869"), r
print("Professions in the Y menu: disenchant by the tooltip, locked boxes, and the professions that use the item: OK")

# Gamepad layout: bars that are off in the game are switched on (the others stay as they are), and only those go off again with the layout
r = L("""function()
    local UF = UbermocForever
    local B = UF.GamepadBar
    local out, sent = {}, 0
    local bars = { false, true, false, true, false, false, false }
    local saved = { UbermocForeverDB.gbar, B.hiddenBars, GetActionBarToggles, SetActionBarToggles, UF.guid, InCombatLockdown }
    UF.guid = function() return "me" end
    InCombatLockdown = function() return false end
    GetActionBarToggles = function() return bars[1], bars[2], bars[3], bars[4], bars[5], bars[6], bars[7] end
    SetActionBarToggles = function(...) sent = sent + 1; bars = { ... } end
    local function now() local t = {}; for k = 1, 7 do t[k] = bars[k] and 1 or 0 end; return table.concat(t) end
    B.hiddenBars = function() return { 2, 4 } end
    UbermocForeverDB.gbar = { on = false }
    B.barsOn(); out[#out + 1] = now()
    UbermocForeverDB.gbar.on = true
    B.barsOn(); out[#out + 1] = now() .. tostring(B.barSetting(2)) .. tostring(B.barSetting(6))
    B.barsOn(); out[#out + 1] = sent
    B.barsBack(); out[#out + 1] = now() .. sent
    B.barsBack(); out[#out + 1] = sent
    UbermocForeverDB.gbar, B.hiddenBars, GetActionBarToggles, SetActionBarToggles, UF.guid, InCombatLockdown = saved[1], saved[2], saved[3], saved[4], saved[5], saved[6]
    return table.concat(out, ",")
end""")()
assert str(r) == "0101000,1111000truefalse,1,01010002,2", r
print("Gamepad layout: action bars that are off are switched on and given back: OK")

print("VERSION", L("UbermocForever").getVersion())
print("ALL TESTS PASSED")

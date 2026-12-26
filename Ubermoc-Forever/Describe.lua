----------------------------------------------------------------------
-- Ubermoc Forever: what a setting does, in words (UF.Describe), 1.3.126.
-- Every button of the options window carries a title and a description. The panel on the right of the window shows them, for the
-- controller HIGHLIGHT (Nav.focus) or for the button under the MOUSE, whichever moved last. There is no tooltip (until 1.4.11 there was one:
-- it said the same and lay over the settings).
-- A description can be fixed (Describe.set) or worked out when it is asked (Describe.fn), for rows whose meaning depends
-- on what is selected (an opacity line of the Fading page, a bind row).
-- Only our own buttons and our own fonts are touched; nothing of the game's.
----------------------------------------------------------------------
local _, UF = ...
local D = {}
UF.Describe = D

D.DEFAULT_TITLE = "Ubermoc Forever"
D.DEFAULT_TEXT = "Move the highlight over a setting to read here what it does."

local mouse            -- the button under the mouse, while the mouse is what moved last
local restX, restY     -- where the mouse was when the highlight last moved
local function enter(self)
    -- a page that opens or scrolls under a mouse lying still "enters" buttons too: the highlight keeps the panel then
    if restX and GetCursorPosition then
        local x, y = GetCursorPosition()
        if x == restX and y == restY then return end
    end
    mouse = self
    D.refresh()
end
local function leave(self)
    if mouse == self then mouse = nil; D.refresh() end
end
local function highlightMoved()
    mouse = nil
    if GetCursorPosition then restX, restY = GetCursorPosition() end
    D.refresh()
end

local function wire(b)
    b:SetScript("OnEnter", enter)
    b:SetScript("OnLeave", leave)
end

-- a part of b that takes the mouse itself (the arrows of a line): the mouse on it counts as on b
function D.part(a, b)
    a:HookScript("OnEnter", function() enter(b) end)
    a:HookScript("OnLeave", function() leave(b) end)
end

-- a fixed title and text
function D.set(b, title, text)
    if not b then return end
    b.ufTitle, b.ufDesc = title, text
    wire(b)
end

-- a title and text worked out when asked: fn(button) returns title, text
function D.fn(b, fn)
    if not b then return end
    b.ufDescFn = fn
    wire(b)
end

-- title, text of a button, or nil when it has none
function D.of(b)
    if not b then return nil end
    if b.ufDescFn then
        local ok, title, text = pcall(b.ufDescFn, b)
        if ok and title then return title, text end
    end
    return b.ufTitle, b.ufDesc
end

-- The panel: two font strings (title, text).
local panelTitle, panelText
function D.bind(titleFS, textFS)
    panelTitle, panelText = titleFS, textFS
    if UF.Nav then UF.Nav.onFocus = highlightMoved end
    D.refresh()
end

function D.refresh()
    if not (panelTitle and panelText) then return end
    local focus = UF.Nav and UF.Nav.focus
    local title, text
    if mouse and (not mouse.IsVisible or mouse:IsVisible()) then title, text = D.of(mouse) end
    if not title and focus and (not focus.IsVisible or focus:IsVisible()) then title, text = D.of(focus) end
    if not title then title, text = D.DEFAULT_TITLE, D.DEFAULT_TEXT end
    panelTitle:SetText(title)
    panelText:SetText(text or "")
end

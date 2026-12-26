----------------------------------------------------------------------
-- Ubermoc Forever: one look for all our windows, the game's own.
--   * Questions and small menus wear what the game menu wears: its dialog border and the title on a plate at the top edge
--     (DialogBorderTemplate and DialogHeaderTemplate, Blizzard_SharedXML/Shared/Dialog/DialogTemplates.xml).
--   * Lists look like the game's Settings: its bars for groups that open, its highlight and its line under a heading
--     (Blizzard_SharedXML/ListTemplates.xml, Blizzard_Settings_Shared).
--   * Items stand on the name plate of the quest window's rewards (UI-QuestItemNameFrame), with the border the bags give their quality.
--   * Buttons are the game's red ones (128-RedButton), sliders, check boxes and scroll bars those of its Settings, and everything sounds like the
--     same thing in the game's own windows (Blizzard_SharedXML/Mainline/SoundKitConstants.lua).
-- Every piece has a plain stand-in, so a client without the art still shows a usable window.
----------------------------------------------------------------------
local _, UF = ...
local L = {}
UF.Look = L

L.HEAD_UP = 14          -- how far a title plate reaches over the top edge: what hangs above the window starts here

function L.has(atlas)
    local info = C_Texture and C_Texture.GetAtlasInfo
    if not info then return false end
    local ok, there = pcall(info, atlas)
    return ok and there ~= nil
end

----------------------------------------------------------------------
-- Sounds: what the game plays for the same thing. Its question windows (StaticPopup) make their own.
----------------------------------------------------------------------
local SOUND = {
    open = "IG_CHARACTER_INFO_OPEN", close = "IG_CHARACTER_INFO_CLOSE",             -- a window
    ask = "IG_MAINMENU_OPEN", answered = "IG_MAINMENU_CLOSE",                       -- a question
    tab = "IG_CHARACTER_INFO_TAB", press = "IG_MAINMENU_OPTION",
    on = "IG_MAINMENU_OPTION_CHECKBOX_ON", off = "IG_MAINMENU_OPTION_CHECKBOX_OFF",  -- a check box; also a choice, and a list that opens and closes
    place = "UI_MAP_WAYPOINT_CLICK_TO_PLACE",
}
function L.soundsOn() return UF.DB().sounds ~= false end
function L.toggleSounds() UF.DB().sounds = not L.soundsOn() end
function L.sound(what)
    local kit = _G.SOUNDKIT and _G.SOUNDKIT[SOUND[what]]
    if kit and PlaySound and L.soundsOn() then PlaySound(kit) end
end

-- A window that asks something, or a small list: heard when it comes and goes.
function L.heard(f, shown, hidden)
    f:HookScript("OnShow", function() L.sound(shown) end)
    f:HookScript("OnHide", function() L.sound(hidden) end)
end

-- A picture over the whole of f, or a plain colour when the game does not have it.
function L.art(f, layer, atlas, r, g, b, a)
    local t = f:CreateTexture(nil, layer)
    t:SetAllPoints(f)
    if L.has(atlas) then t:SetAtlas(atlas) else t:SetColorTexture(r, g, b, a) end
    return t
end

local function piece(f, template)
    local ok, p = pcall(CreateFrame, "Frame", nil, f, template)
    if not (ok and p) then return nil end
    p:EnableMouse(false)
    return p
end

-- The border and the back of the game's dialogs.
function L.dialog(f)
    local border = piece(f, "DialogBorderTemplate")
    if border then
        border:SetAllPoints(f)
    elseif f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                        tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    f.lookBorder = border
    return border
end

-- The title on its plate. max: the widest the words get before they are cut. Returns an object with SetText; its width is the plate's.
local PLATE = 64        -- headerTextPadding of the template
function L.header(f, max)
    local h = piece(f, "DialogHeaderTemplate")
    local fs = h and type(h.Text) == "table" and h.Text or nil
    if not fs then
        if h then h:Hide() end
        h = nil
        fs = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        fs:SetPoint("TOP", f, "TOP", 0, -14)
    end
    fs:SetWordWrap(false)
    local title = { text = fs, plate = h, width = 0 }
    function title:SetText(t)
        fs:SetWidth(0)              -- as wide as the words
        fs:SetText(t)
        local w = tonumber(fs:GetStringWidth()) or 0
        if max and w > max then w = max; fs:SetWidth(max) end
        self.width = w + PLATE
        if h then h:SetWidth(self.width) end
    end
    return title
end

-- A sunken panel inside a window, a little darker so words are easy to read on it.
function L.well(f)
    local inset = piece(f, "InsetFrameTemplate")
    if inset then
        inset:SetAllPoints(f)
        local dark = f:CreateTexture(nil, "BACKGROUND")
        dark:SetAllPoints(f)
        dark:SetColorTexture(0, 0, 0, 0.35)
    else
        UF.Rows.box(f, { 0, 0, 0, 0.35 }, { 0.42, 0.33, 0.18, 0.8 })
    end
    return inset
end

-- The name plate beside an item's picture, w wide. The art (128 x 64) has clear edges of 10 on both sides, so it is drawn larger than what is seen.
function L.itemPlate(f, icon, w)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetTexture("Interface\\QuestFrame\\UI-QuestItemNameFrame")
    t:SetSize(w * 128 / 108, 62)
    t:SetPoint("LEFT", icon, "RIGHT", -10 * w / 108, 0)
    return t
end

-- The bar of a group that opens and closes: b:SetOpen(open) turns its arrow. Without the art, a plus and a minus.
local BAR_L, BAR_M, BAR_R, BAR_OPEN = "Options_ListExpand_Left", "_Options_ListExpand_Middle", "Options_ListExpand_Right", "Options_ListExpand_Right_Expanded"
function L.bar(b)
    if not (L.has(BAR_L) and L.has(BAR_M) and L.has(BAR_R) and L.has(BAR_OPEN)) then
        local icon = b:CreateTexture(nil, "ARTWORK")
        icon:SetSize(16, 16)
        icon:SetPoint("RIGHT", -6, 0)
        function b:SetOpen(open) icon:SetTexture(open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up") end
        return false
    end
    local caps = {}
    for _, layer in ipairs({ "BACKGROUND", "HIGHLIGHT" }) do
        local left, mid, right = b:CreateTexture(nil, layer), b:CreateTexture(nil, layer), b:CreateTexture(nil, layer)
        left:SetAtlas(BAR_L, true); left:SetPoint("LEFT")
        right:SetAtlas(BAR_R, true); right:SetPoint("RIGHT")
        mid:SetAtlas(BAR_M)
        mid:SetPoint("TOPLEFT", left, "TOPRIGHT"); mid:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")
        if layer == "HIGHLIGHT" then
            for _, t in ipairs({ left, mid, right }) do t:SetBlendMode("ADD"); t:SetAlpha(0.4) end
        end
        caps[#caps + 1] = right
    end
    function b:SetOpen(open)
        for _, t in ipairs(caps) do t:SetAtlas(open and BAR_OPEN or BAR_R, true) end
    end
    return true
end

-- The line under a heading
function L.divider(f, width)
    local t = f:CreateTexture(nil, "ARTWORK")
    if L.has("Options_HorizontalDivider") then t:SetAtlas("Options_HorizontalDivider") else t:SetColorTexture(1, 0.82, 0.12, 0.25) end
    t:SetSize(width, 2)
    return t
end

----------------------------------------------------------------------
-- Buttons
----------------------------------------------------------------------
-- The game's red button, as its game menu and newer windows have it: its picture keeps its shape at any height, where the older one is made for 22.
-- secure: one that acts through its attributes. b:SetWords(pad, words): with the picture of the controller button that presses it in front, 0.8 of its
-- height, left out while it cannot be pressed, as the game does in its own controller mode (FrameReformUtility.lua).
function L.button(parent, w, h, name, secure)
    local kind = secure and "SecureActionButtonTemplate," or ""
    local ok, b
    if L.has("128-RedButton-Left") then ok, b = pcall(CreateFrame, "Button", name, parent, kind .. "SharedButtonSmallTemplate") end
    if not ok then b = CreateFrame("Button", name, parent, kind .. "UIPanelButtonTemplate") end
    b:SetSize(w, h)
    function b:SetWords(pad, words) self:SetText((self:IsEnabled() and UF.legendGlyph(pad, math.floor(h * 0.8)) .. " " or "") .. words) end
    return b
end

----------------------------------------------------------------------
-- Items
----------------------------------------------------------------------
-- The colour the bags give an item's border; nil for one they give none.
local function borderColor(link)
    local q = link and C_Item and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(link)
    if type(q) ~= "number" then return nil end
    local CM = _G.ColorManager
    if CM and CM.GetColorDataForBagItemQuality then
        local c = CM.GetColorDataForBagItemQuality(q)
        if c then return c.r, c.g, c.b end
    elseif q > 1 and C_Item.GetItemQualityColor then
        return C_Item.GetItemQualityColor(q)
    end
end
-- An item's picture: t:SetItem(picture, link, count) gives it the border of its quality and, for more than one, how many (ItemButtonTemplate).
function L.itemIcon(f, size)
    local t = f:CreateTexture(nil, "ARTWORK")
    t:SetSize(size, size)
    t.rim = f:CreateTexture(nil, "OVERLAY")
    t.rim:SetAllPoints(t)
    t.rim:SetTexture("Interface\\Common\\WhiteIconFrame")
    t.many = f:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    t.many:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -5, 2)
    function t:SetItem(picture, link, count)
        self:SetTexture(picture)
        local r, g, b = borderColor(picture and link)
        self.rim:SetShown(r ~= nil)
        if r then self.rim:SetVertexColor(r, g, b) end
        self.many:SetText((count or 1) > 1 and count or "")
    end
    return t
end
-- An item on a line of a window: what it is there for, its picture and its name on the plate, w wide. two: with a second line under the name (r.value).
function L.itemRow(f, y, words, w, two)
    local r = {}
    r.head = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.head:SetPoint("TOPLEFT", f, "TOPLEFT", 24, y)
    r.head:SetText(words)
    r.icon = L.itemIcon(f, 37)
    r.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 24, y - 16)
    L.itemPlate(f, r.icon, w)
    local function line(point, dy)
        local fs = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint(point, r.icon, point:gsub("LEFT", "RIGHT"), 8, dy)
        fs:SetWidth(w - 14)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        return fs
    end
    if two then r.name, r.value = line("TOPLEFT", -4), line("BOTTOMLEFT", 4) else r.name = line("LEFT", 0) end
    return r
end

----------------------------------------------------------------------
-- The parts of the game's Settings
----------------------------------------------------------------------
-- How much, on its slider (MinimalSlider.xml): s:SetShare(0 to 1); nil: nothing chosen, so no knob. It only shows; the line it is on changes the value.
local S_LEFT, S_MID, S_RIGHT, S_KNOB = "Minimal_SliderBar_Left", "_Minimal_SliderBar_Middle", "Minimal_SliderBar_Right", "Minimal_SliderBar_Button"
function L.slider(f, width)
    local s = CreateFrame("Frame", nil, f)
    s:SetSize(width, 19)
    s:EnableMouse(false)
    local knob, half = s:CreateTexture(nil, "OVERLAY"), 3
    s.knob = knob
    if L.has(S_LEFT) and L.has(S_MID) and L.has(S_RIGHT) and L.has(S_KNOB) then
        local left, mid, right = s:CreateTexture(nil, "ARTWORK"), s:CreateTexture(nil, "ARTWORK"), s:CreateTexture(nil, "ARTWORK")
        left:SetAtlas(S_LEFT, true); left:SetPoint("LEFT")
        right:SetAtlas(S_RIGHT, true); right:SetPoint("RIGHT")
        mid:SetAtlas(S_MID, true)
        mid:SetPoint("TOPLEFT", left, "TOPRIGHT"); mid:SetPoint("TOPRIGHT", right, "TOPLEFT")
        knob:SetAtlas(S_KNOB, true)
        half = (tonumber(C_Texture.GetAtlasInfo(S_KNOB).width) or 20) / 2
    else
        local line = s:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 1, 1, 0.2)
        line:SetPoint("LEFT"); line:SetPoint("RIGHT"); line:SetHeight(4)
        knob:SetColorTexture(0.86, 0.62, 0.2, 1)
        knob:SetSize(2 * half, 16)
    end
    function s:SetShare(v)
        knob:SetShown(v ~= nil)
        self:SetAlpha(v and 1 or 0.5)
        if v then knob:SetPoint("CENTER", self, "LEFT", half + (width - 2 * half) * math.max(0, math.min(1, v)), 0) end
    end
    return s
end

-- What scrolls, with its thin bar (ScrollFrameTemplate), which is there only while there is something to scroll. notch: how far the wheel goes.
function L.scroll(parent, notch)
    local ok, sf = pcall(CreateFrame, "ScrollFrame", nil, parent, "ScrollFrameTemplate")
    if not ok then return CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate") end
    local bar = sf.ScrollBar
    if type(bar) == "table" and bar.SetHideIfUnscrollable then
        bar:SetHideIfUnscrollable(true)
        bar:Update()
    end
    if notch and sf.SetPanExtent then sf:SetPanExtent(notch) end
    return sf
end

-- The game's sunken rim round something in f, just outside it.
function L.rim(f, round)
    local rim = piece(f, "InsetFrameTemplate")
    if rim then
        if type(rim.Bg) == "table" then rim.Bg:Hide() end
    else
        rim = CreateFrame("Frame", nil, f)
        UF.Rows.box(rim, { 0, 0, 0, 0 }, { 0.42, 0.33, 0.18, 0.8 })
    end
    rim:SetPoint("TOPLEFT", round, "TOPLEFT", -3, 3)
    rim:SetPoint("BOTTOMRIGHT", round, "BOTTOMRIGHT", 3, -3)
    return rim
end

----------------------------------------------------------------------
-- On the screen
----------------------------------------------------------------------
-- Gives a picture the look of the game's action buttons: rounded corners and the frame round it (ActionButtonTemplate.xml, made for a button of 45;
-- Forever keeps that frame on every bar). Returns fit(size), called with how big the picture is now, or nil when the game does not have the art.
local ICON_MASK, ICON_FRAME, ICON_OVER = "UI-HUD-ActionBar-IconFrame-Mask", "UI-HUD-ActionBar-IconFrame", "UI-HUD-ActionBar-IconFrame-Mouseover"
function L.actionFrame(f, icon)
    if not (L.has(ICON_MASK) and L.has(ICON_FRAME) and L.has(ICON_OVER)) then return nil end
    local info = C_Texture.GetAtlasInfo(ICON_MASK)
    local mask = f:CreateMaskTexture()
    mask:SetAtlas(ICON_MASK, false, nil, nil, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("CENTER", icon, "CENTER")
    icon:AddMaskTexture(mask)
    local frame, over = f:CreateTexture(nil, "OVERLAY"), f:CreateTexture(nil, "HIGHLIGHT")
    frame:SetAtlas(ICON_FRAME)
    over:SetAtlas(ICON_OVER)
    for _, t in ipairs({ frame, over }) do t:SetPoint("TOPLEFT", icon, "TOPLEFT") end
    return function(size)
        local k = size / 45
        mask:SetSize((info.width or 64) * k, (info.height or 64) * k)
        for _, t in ipairs({ frame, over }) do t:SetSize(46 * k, 45 * k) end
    end
end

-- What appears on the screen comes up softly, like the game's own marker of a quest. Going away is at once.
-- The back of a small picture of the screen: the painting Forever shows behind your class's talents (Blizzard_PlayerSpells/Camelot/ClassTalents/
-- Blizzard_ClassTalentUtil.lua, SpecializationVisuals), cut from its middle to the shape of the picture; else the panel of the previews in the
-- game's own Settings (Nameplates.xml, NamePlatePreviewTemplate).
function L.scene(f, w, h)
    local t = f:CreateTexture(nil, "BACKGROUND")
    t:SetAllPoints(f)
    local class = UnitClassBase and UnitClassBase("player")
    local name = "talent-background-" .. (type(class) == "string" and class:lower() or "?")
    local i = L.has(name) and C_Texture.GetAtlasInfo(name)
    if i and i.width and i.leftTexCoord then
        t:SetAtlas(name)
        local left, right, top, bottom = i.leftTexCoord, i.rightTexCoord, i.topTexCoord, i.bottomTexCoord
        local part = (w / h) / (i.width / i.height)      -- how much of its width shows; over 1: how much of its height does not
        if part < 1 then
            local cut = (right - left) * (1 - part) / 2
            left, right = left + cut, right - cut
        else
            local cut = (bottom - top) * (1 - 1 / part) / 2
            top, bottom = top + cut, bottom - cut
        end
        t:SetTexCoord(left, right, top, bottom)
    elseif L.has("options_frame_child") then t:SetAtlas("options_frame_child")
    else t:SetColorTexture(0.11, 0.1, 0.1, 1) end
    return t
end

function L.fadeIn(f)
    local g = f.ubfIn
    if not g then
        g = f:CreateAnimationGroup()
        g.up = g:CreateAnimation("Alpha")
        g.up:SetDuration(0.25)
        g.up:SetSmoothing("OUT")
        f.ubfIn = g
    end
    g:Stop()
    g.up:SetFromAlpha(0)
    g.up:SetToAlpha(f:GetAlpha())
    g:Play()
end

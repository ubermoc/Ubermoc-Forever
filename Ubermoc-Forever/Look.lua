----------------------------------------------------------------------
-- Ubermoc Forever: one look for all our windows, the game's own.
--   * Questions and small menus wear what the game menu wears: its dialog border and the title on a plate at the top edge
--     (DialogBorderTemplate and DialogHeaderTemplate, Blizzard_SharedXML/Shared/Dialog/DialogTemplates.xml).
--   * Lists look like the game's Settings: its bars for groups that open, its highlight and its line under a heading
--     (Blizzard_SharedXML/ListTemplates.xml, Blizzard_Settings_Shared).
--   * Items stand on the name plate of the quest window's rewards (UI-QuestItemNameFrame).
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

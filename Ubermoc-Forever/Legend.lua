----------------------------------------------------------------------
-- Ubermoc Forever: the legend
-- A row of the game's own button pictures with what each does on the page you are on:
--   first button  = select / accept       second button = decline / back
--   third button  = clear (only on the key binds page)
--   fourth button = menus, and changes to fit the page.
--   left / right bumper = the previous / next hold on the key binds page.
-- The pictures follow the controller in use, so a Switch controller shows its own letters.
-- It looks like the game's own legend for controllers (Blizzard_GamepadSharedUtility InputPrompts/InputLegendPromptGroup.lua): the label in the
-- game's gold font, two buttons that belong together joined by a slash, and under a window the footer frame the game hangs there.
----------------------------------------------------------------------
local _, UF = ...

-- (the triggers and D-pad are used by the bar shown over the game's own windows, see GameNav.lua)
local ROLES = { "PAD1", "PAD2", "PAD3", "PAD4", "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADDUP", "PADLSTICK", "PADRSTICK", "PADBACK" }

-- How much a legend of this natural width is shrunk to fit the room it has: not at all when it fits, else down to a quarter smaller.
local MIN_SCALE = 0.75
function UF.legendScale(total, maxWidth, noWrap)
    if not maxWidth or total <= maxWidth then return 1 end
    return math.max(noWrap and 0.5 or MIN_SCALE, maxWidth / total)
end

-- Where each item of a legend goes. widths: the width of each item; limit: the room (nil = no limit); gap: space between items.
-- Fits on one row: they follow each other. Otherwise they go in a tidy grid of equal-width cells, evenly filled
-- (6 items in 3 + 3, not 4 + 2), so the rows line up instead of ending ragged. Returns { width, rows, items = { {x, row}, ... } }.
function UF.legendGrid(widths, limit, gap)
    gap = gap or 14
    local n = #widths
    local total = math.max(0, gap * (n - 1))
    local cell = 0
    for _, w in ipairs(widths) do total = total + w; cell = math.max(cell, w) end
    local items = {}
    if n == 0 then return { width = 1, rows = 1, items = items } end
    if not limit or total <= limit then
        local x = 0
        for i, w in ipairs(widths) do items[i] = { x = x, row = 0 }; x = x + w + gap end
        return { width = total, rows = 1, items = items }
    end
    local cols = math.max(1, math.min(n, math.floor((limit + gap) / (cell + gap))))
    local rows = math.ceil(n / cols)
    cols = math.ceil(n / rows)
    for i = 1, n do items[i] = { x = ((i - 1) % cols) * (cell + gap), row = math.floor((i - 1) / cols) } end
    return { width = cols * cell + (cols - 1) * gap, rows = rows, items = items }
end

-- The game's footer frame for button prompts, as the back of a frame (its atlases, LEGEND_BACKGROUND_..._ATLAS in the file above; they stretch
-- by themselves). Without them the border of the game's dialogs.
UF.FOOTER_PAD = 10          -- LEGEND_BACKGROUND_PADDING
local FOOTER_BACK, FOOTER_EDGE = "gamepad-footer-slot-bg", "gamepad-footer-slot-frameneutral"
function UF.footerArt(f)
    local info = C_Texture and C_Texture.GetAtlasInfo
    local ok, has = pcall(function() return info and info(FOOTER_BACK) and info(FOOTER_EDGE) and true or false end)
    if ok and has then
        f.slot = f:CreateTexture(nil, "BACKGROUND")
        f.slot:SetAllPoints(f)
        f.slot:SetAtlas(FOOTER_BACK)
        f.edge = f:CreateTexture(nil, "BORDER")
        f.edge:SetAllPoints(f)
        f.edge:SetAtlas(FOOTER_EDGE)
        return "footer"
    end
    local made, border = pcall(CreateFrame, "Frame", nil, f, "DialogBorderDarkTemplate")
    if made and border then border:SetAllPoints(f); f.edge = border end
    return "dialog"
end

-- A button's picture at the size of the legend (the game's string carries a size of its own)
local ICON = 20             -- the game uses 24 under its windows and 18 in its screen legend
function UF.legendGlyph(pad, size)
    local s = UF.glyph(pad)
    size = size or ICON
    return (s:gsub("(|A:[^:|]+):[%d%.]+:[%d%.]+", "%1:" .. size .. ":" .. size))
end
-- Two buttons that do one thing (previous and next): the left one has an empty label and is drawn with the right one, "LB / RB Tab".
local PARTNER = { PADLSHOULDER = "PADRSHOULDER", PADLTRIGGER = "PADRTRIGGER" }
local LEFT = { PADRSHOULDER = "PADLSHOULDER", PADRTRIGGER = "PADLTRIGGER" }
function UF.legendItem(texts, pad, size)
    local t = texts[pad]
    if not t then return nil end
    if t == "" and PARTNER[pad] and texts[PARTNER[pad]] then return nil end
    local left = LEFT[pad]
    if left and texts[left] == "" then return UF.legendGlyph(left, size) .. " / " .. UF.legendGlyph(pad, size) .. " " .. t end
    return UF.legendGlyph(pad, size) .. " " .. t
end

local GAP, ROW = 15, 26
-- small: the size of the prompts inside a window's own button bar
function UF.CreateLegend(parent, small)
    local size, GAP = small and 16 or nil, small and 12 or GAP
    local legend = CreateFrame("Frame", nil, parent)
    legend:SetHeight(22)
    legend.items = {}
    for i, pad in ipairs(ROLES) do
        local fs = legend:CreateFontString(nil, "OVERLAY", small and "GameFontNormalSmall" or "GameFontNormal")
        fs:SetJustifyH("LEFT"); fs:SetWordWrap(false)
        legend.items[i] = fs
    end
    legend.texts = {}

    function legend:Set(texts)
        self.texts = texts or {}
        self:Refresh()
    end

    -- With a maximum width (the bar under a game window) the items wrap onto more rows instead of running wider than the window.
    -- noWrap: one row only (a bar that has no room for a second): it shrinks further instead of wrapping.
    function legend:SetMaxWidth(w, noWrap)
        if self.maxWidth ~= w or self.noWrap ~= noWrap then
            self.maxWidth, self.noWrap = w, noWrap
            self:Refresh()
        end
    end

    function legend:Refresh()
        -- First the natural width of everything on one row; with a limit it is shrunk to fit, and only wraps when that is not enough.
        local total, n = 0, 0
        for i, pad in ipairs(ROLES) do
            local t = UF.legendItem(self.texts, pad, size)
            if t then
                self.items[i]:SetText(t)
                total = total + (self.items[i]:GetStringWidth() or 0) + GAP
                n = n + 1
            end
        end
        total = math.max(0, total - GAP)
        local scale = UF.legendScale(total, self.maxWidth, self.noWrap)
        self:SetScale(scale)
        local limit = (self.maxWidth and not self.noWrap) and (self.maxWidth / scale) or nil
        local shown, widths = {}, {}
        for i, pad in ipairs(ROLES) do
            local fs = self.items[i]
            local t = UF.legendItem(self.texts, pad, size)
            if t then
                fs:SetText(t)
                shown[#shown + 1] = fs
                widths[#widths + 1] = fs:GetStringWidth() or 0
            else
                fs:Hide()
            end
        end
        local grid = UF.legendGrid(widths, limit, GAP)
        for k, fs in ipairs(shown) do
            local at = grid.items[k]
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", self, "TOPLEFT", at.x, -ROW / 2 - at.row * ROW)
            fs:Show()
        end
        self:SetWidth(math.max(grid.width, 1))
        self:SetHeight(ROW * grid.rows)
    end

    UF.OnDetect(function() if legend:IsVisible() then legend:Refresh() end end)
    return legend
end

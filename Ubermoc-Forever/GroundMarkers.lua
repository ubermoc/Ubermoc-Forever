----------------------------------------------------------------------
-- Ubermoc Forever: markers on the ground (UF.GroundMarkers, 1.4.135). A wheel (Wheel.lua) with the game's eight world markers. Flick the right stick to one and
-- it is put down where the pointer dot is, at once and without the circle to place; choosing one that is down already moves it there. Y takes the one
-- pointed at away, and all of them when none is. The game allows them in a group only (in a raid: the leader and the assistants), so the button is bound
-- only while you are in one. Marks over a target's head are in the target's menu (MarkerMenu.lua).
-- They are the game's own commands, /worldmarker and /clearworldmarker (Blizzard_ChatFrameBase/Shared/SlashCommands.lua: the @ goes to PlaceRaidMarker).
-- Its numbers for the ground are not those of the marks over heads: Blizzard_CompactRaidFrameManager.lua, WORLD_RAID_MARKER_ORDER.
----------------------------------------------------------------------
local _, UF = ...
local Wh = UF.Wheel
local W
local WORLD = { 5, 6, 3, 2, 7, 1, 4, 8 }                 -- a mark's number over heads (star, circle, diamond, triangle, moon, square, cross, skull) -> its number on the ground
local function read()
    local out = {}
    local put, clear = _G.SLASH_WORLD_MARKER1 or "/worldmarker", _G.SLASH_CLEAR_WORLD_MARKER1 or "/clearworldmarker"
    for spot = 1, 8 do
        local mark = 9 - spot                                -- the skull on top, then as the game's list goes
        local n = WORLD[mark]
        local ok, down = pcall(function() return IsRaidMarkerActive and IsRaidMarkerActive(n) end)
        down = ok and Wh.plain(down) and true or false
        out[spot] = { id = n, spot = spot, type = "macro", macro = clear .. " " .. n .. "\n" .. put .. " [@cursor] " .. n, type2 = "macro", macro2 = clear .. " " .. n,
            name = _G["RAID_TARGET_" .. mark] or "Marker " .. mark, icon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. mark, square = true, active = down,
            hint = down and "Move it here\n" .. UF.legendGlyph("PAD4", 13) .. " Remove" or "Put it down" }
    end
    return out
end
W = Wh.new({ name = "UbermocForeverGroundMarkers", title = "Markers", setting = "groundMarkers", keySetting = "groundMarkersKey", first = "CTRL-PADPADDLE2", items = read,
    when = "[group] 1; 0", events = { "GROUP_ROSTER_UPDATE", "RAID_TARGET_UPDATE" },
    none = { type2 = "macro", macro2 = (_G.SLASH_CLEAR_WORLD_MARKER1 or "/clearworldmarker") .. " " .. (_G.ALL or "all") },
    idle = function() return "Flick the right stick\n" .. UF.legendGlyph("PAD4", 13) .. " Clear all" end,
    avoid = function() local P = UF.PetWheel; return P.on() and P.key() or nil end })
UF.GroundMarkers = W

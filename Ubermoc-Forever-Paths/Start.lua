-- Ubermoc Forever: paths. This folder holds the walking maps and the route finder of Shortest Path Forever (GPL-3.0-or-later, SOURCE.txt);
-- Start.lua gives them the few things they ask their own addon for, Finish.lua hands them to Ubermoc Forever (QuestTrail.lua).
local _, ns = ...
local UF = _G.UbermocForever
if not UF then ns.broken = true return end          -- every file of theirs stops at this

ns.Init = function(fn) fn() end                      -- "when the saved settings are there": they are, this folder loads later
ns.NavVersion = function() return "f88d0477" end     -- the maps the floor saved at logout belongs to (SOURCE.txt)
ns.charDB = UF.QuestTrail and UF.QuestTrail.charDB() or {}
-- While the arrow has no way yet the search takes a third of each frame, else 2.5 ms (PathJobs.lua budget, which asks these two).
ns.JourneyPlan = function() return not UF.QuestTrail.waiting() end
ns.JourneyStatus = function() return true end
-- where you stand: x to the north and y to the west in yards, nothing, the continent
ns.JourneyPosition = function()
    local here = UF.QuestGuide and UF.QuestGuide.here()
    if here then return here.wx, here.wy, nil, here.cont end
end

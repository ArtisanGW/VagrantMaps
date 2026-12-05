-- The zone map's tab (Shift+M, the "Zone Map" tab above the map), cosmetic:
-- - Its default spot moves to the top left: the game's own (bottom right, above
--   the bag bar) sits under the gamepad UI. A spot the player dragged it to stays.
-- - Dragging it works again. Unlocked (right-click the tab, the game's lock), a
--   held left click on the tab moves it and the map with it; the game's own drag
--   handler then calls StartMoving on the map, which is not movable, an error.
--   Without the drag registration only the tab's click path moves it.
local _, addon = ...

local DEFAULT_SPOT = { point = "CENTER", relativePoint = "TOPLEFT", x = 83, y = -168 }

-- The game puts a saved spot back on ADDON_LOADED (and marks the tab user placed);
-- either order with this works: theirs clears our points.
local function PlaceTab()
    local tab = BattlefieldMapTab
    if not tab or tab:IsForbidden() then return end
    tab:RegisterForDrag()
    if tab:IsUserPlaced() then return end
    tab:ClearAllPoints()
    tab:SetPoint(DEFAULT_SPOT.point, UIParent, DEFAULT_SPOT.relativePoint, DEFAULT_SPOT.x, DEFAULT_SPOT.y)
end
addon.PlaceZoneMapTab = PlaceTab

EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", PlaceTab)

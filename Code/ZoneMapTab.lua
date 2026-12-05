-- The zone map's tab (Shift+M, the "Zone Map" tab above the map):
-- - Lock zone map checkbox: the game's own lock (BattlefieldMapOptions.locked, on by
--   default). Its only switch is the tab's right-click menu, which doesn't open with
--   the Gamepad UI on.
-- - Dragging it works. Unlocked, a held left click on the tab moves it and the map
--   with it; the game's own drag handler then calls StartMoving on the map, which
--   is not movable, an error. Without the drag registration only the tab's click
--   path moves it.
local _, addon = ...

local ZONE_MAP_ADDON = "Blizzard_BattlefieldMap"

-- The lock is saved with the zone map's addon, which loads when the map first opens.
local function ZoneMapOptions()
    if not C_AddOns.IsAddOnLoaded(ZONE_MAP_ADDON) then C_AddOns.LoadAddOn(ZONE_MAP_ADDON) end
    return BattlefieldMapOptions
end

function addon.IsZoneMapLocked()
    local options = ZoneMapOptions()
    return not options or options.locked
end

function addon.SetZoneMapLocked(locked)
    local options = ZoneMapOptions()
    if options then options.locked = locked end
end

EventUtil.ContinueOnAddOnLoaded(ZONE_MAP_ADDON, function()
    local tab = BattlefieldMapTab
    if tab and not tab:IsForbidden() then tab:RegisterForDrag() end
end)

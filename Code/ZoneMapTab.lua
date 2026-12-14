-- Zone map tab: a Lock zone map checkbox for the game's lock (its only switch,
-- the tab's right-click menu, won't open with the Gamepad UI). Dragging: the
-- game's handler calls StartMoving on the unmovable map: only clicks move it.
local _, addon = ...

local ZONE_MAP_ADDON = "Blizzard_BattlefieldMap"

-- The lock is saved with the zone map's addon, loaded on the map's first open.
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

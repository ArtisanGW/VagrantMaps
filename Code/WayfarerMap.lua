-- Wayfarer Map: a hand-painted map of the ground you can walk on, over the minimap and the
-- zone map (Shift+M), with dungeon and raid pins.
-- Files, in load order:
--   Code/SettingsGroup.lua  one Options > AddOns row for our addons of one system
--   Code/WayfarerMap.lua  saved settings, events
--   Code/WalkMap/Zone<uiMapID>.lua  each zone: where its picture lies in the world, its dungeon pins
--   Code/WalkMap.lua      the map on the minimap and the zone map
--   Code/FreeMap.lua      the free map (outlines over the world) and its button on the zone map
--   Code/ZoneMapSize.lua  resizing the zone map (the slider and a drag handle)
--   Code/ZoneMapTab.lua   the zone map tab: its lock, dragging it
--   Code/Settings.lua     the settings page (Options > AddOns), /wfmp
local addonName, addon = ...

local DEFAULTS = {
    walkMap = false, walkMapOnMinimap = true, dungeonPins = true, zoneMapZoomOut = 3, zoneMapSize = 1,
    walkMapGrainStep = 2, climbPaths = false, climbPathsOpacity = 0.45, firePins = false, caveSize = 1,
    -- caveLook 4: Hill, the fourth of WalkMap.lua's cave looks (V5 "under the hill", picked 2026-12-05).
    caveLook = 4,
    -- caveViewLook 1: Rock, the first of WalkMap.lua's in-cave views.
    caveViewLook = 1,
    -- freeMapIcon 11: the letter W, the last of FreeMap.lua's icons.
    freeMap = false, freeMapIcon = 11, freeMapArrowSize = 40,
}
addon.DEFAULTS = DEFAULTS

function addon.Settings()
    WayfarerMapDB = WayfarerMapDB or {}
    local settings = WayfarerMapDB
    for key, value in pairs(DEFAULTS) do
        if settings[key] == nil then settings[key] = value end
    end
    return settings
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(_, event, loadedName)
    if event == "ADDON_LOADED" then
        if loadedName ~= addonName then return end
        addon.RegisterSettings()
        return
    end
    addon.RefreshWalkMap()
    addon.RefreshFreeMap()
end)

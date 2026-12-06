-- Wayfarer Map: a hand-painted map of the ground you can walk on, over the minimap and the
-- zone map (Shift+M), with dungeon and raid pins.
-- Files, in load order:
--   Code/SettingsGroup.lua  one Options > AddOns row for our addons of one system
--   Code/WayfarerMap.lua  saved settings, events
--   Code/Packs.lua        the data packs (WayfarerMap_Data, _Caves, ...): each zone's pictures and data, merged at login
--   Code/Popup.lua        a popup with a link to copy (the "Get the addon" buttons for missing packs)
--   Code/FlightFloor.lua  which floor of a building the player is on (a flight master's distance)
--   Code/WalkMap.lua      the map on the minimap and the zone map
--   Code/WireframeMap.lua      the wireframe map (outlines over the world) and its button on the zone map
--   Code/ZoneMapSize.lua  resizing the zone map (the slider and a drag handle)
--   Code/ZoneMapTab.lua   the zone map tab: its lock, dragging it
--   Code/QuestGivers.lua  quest givers from QuestieDB, for the zone map (QuestGivers.xml: their pin)
--   Code/ZoneMapQuests.lua  quest pins, quest areas, quest givers and waypoints on the zone map
--   Code/Settings.lua     the settings page (Options > AddOns), /wfmp
local addonName, addon = ...

local DEFAULTS = {
    walkMap = false, walkMapOnMinimap = true, wholeMap = false, dungeonPins = true, zoneMapZoomOut = 3, zoneMapSize = 1,
    walkMapGrain = 45, climbPaths = false, climbPathsOpacity = 0.45, firePins = false, cookingFirePins = true, caveSize = 1,
    -- iconStyle 1: Classic, the game atlas icons for caves, dungeons and raids (WalkMap.lua PIN_ICONS), 2: Painted.
    iconStyle = 1,
    -- caveLook 3: Hill, the third of WalkMap.lua's cave looks (V5 "under the hill", picked 2026-12-05).
    caveLook = 3,
    -- caveViewLook 1: Rock, the first of WalkMap.lua's in-cave views.
    caveViewLook = 1,
    -- buildingViewLook 1: Parchment, buildingLook 1: Cutaway, the first of WalkMap.lua's building looks.
    buildingViewLook = 1, buildingLook = 1,
    -- Building floors: off, it tracks a flight master in place of the player's own tracking while inside.
    buildingFloors = false,
    wireframeMap = false, wireframeMapArrowSize = 40, wireframeMapYards = 1400,
    -- Shared settings: off, each map has its own pins, icons and lines (settings.maps); on, every map uses the
    -- ones at the top of the saved settings.
    sharedSettings = false,
    -- Quest pins, quest areas, quest givers and waypoints on the zone map (ZoneMapQuests.lua).
    zoneMapQuests = false, zoneMapQuestAreas = false, zoneMapQuestGivers = false, zoneMapWaypoints = false,
}
addon.DEFAULTS = DEFAULTS

-- What each map sets for itself (Settings.lua: its page), saved in settings.maps[map name]. A map's own
-- settings start as the top level ones, the choices made before maps had their own (2026-12-06).
addon.MAP_SETTING_KEYS = {
    minimap = { "dungeonPins", "cookingFirePins", "firePins", "caveSize", "iconStyle", "climbPaths", "climbPathsOpacity",
        "walkMapGrain" },
    zoneMap = { "dungeonPins", "cookingFirePins", "firePins", "caveSize", "iconStyle", "climbPaths", "climbPathsOpacity",
        "walkMapGrain" },
    wireframeMap = { "dungeonPins", "cookingFirePins", "firePins", "caveSize", "iconStyle" },
}

local filledSettings  -- the saved settings table the maps' own settings were last filled in
function addon.Settings()
    WayfarerMapDB = WayfarerMapDB or {}
    local settings = WayfarerMapDB
    for key, value in pairs(DEFAULTS) do
        if settings[key] == nil then settings[key] = value end
    end
    if filledSettings ~= settings then
        filledSettings = settings
        settings.maps = settings.maps or {}
        for mapName, keys in pairs(addon.MAP_SETTING_KEYS) do
            local mapSettings = settings.maps[mapName] or {}
            settings.maps[mapName] = mapSettings
            for _, key in ipairs(keys) do
                if mapSettings[key] == nil then mapSettings[key] = settings[key] end
            end
        end
    end
    return settings
end

-- The pins, icons and lines one map uses (mapName: "minimap", "zoneMap" or "wireframeMap"): its own, or with
-- Shared settings on, the ones every map shares.
function addon.MapSettings(mapName)
    local settings = addon.Settings()
    if settings.sharedSettings then return settings end
    return settings.maps[mapName]
end

-- The wireframe map was the free map until 2026-12-05: its saved choices carry over once.
local function MoveFreeMapSettings()
    local settings = WayfarerMapDB
    if not settings then return end
    for key, value in pairs(settings) do
        local renamed = key:match("^freeMap(.*)$")
        if renamed and settings["wireframeMap" .. renamed] == nil then settings["wireframeMap" .. renamed] = value end
    end
    for key in pairs(settings) do
        if key:match("^freeMap") then settings[key] = nil end
    end
    settings.wireframeMapIcon = nil
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(_, event, loadedName)
    if event == "ADDON_LOADED" then
        if loadedName == addonName then MoveFreeMapSettings() end
        return
    end
    -- At login every pack has loaded (each is an addon of its own): the zones, then the settings page,
    -- which leaves out what a missing pack holds. Before the other files' PLAYER_LOGIN (this frame is the first).
    if event == "PLAYER_LOGIN" then
        if not addon.walkMapZones then addon.LoadPacks() end
        addon.RegisterSettings()
        return
    end
    addon.RefreshWalkMap()
    addon.RefreshWireframeMap()
end)

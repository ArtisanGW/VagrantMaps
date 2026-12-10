-- Vagrant Maps: a hand-painted map of the ground you can walk on, over the minimap and the
-- zone map (Shift+M), with dungeon and raid pins.
-- Files, in load order:
--   Code/SettingsGroup.lua  one Options > AddOns row for our addons of one system
--   Code/VagrantMaps.lua  saved settings, events
--   Code/Packs.lua        the data packs (VagrantMaps_Data, _Caves, ...): each zone's pictures and data, merged at login
--   Code/Popup.lua        a popup with a link to copy (the "Get the addon" buttons for missing packs)
--   Code/TrackingHold.lua  tracking a flight master for its distance, the player's own tracking kept
--   Code/FlightFloor.lua  which floor of a building the player is on (a flight master's distance)
--   Code/DungeonPosition.lua  where in a dungeon the player is and on which floor (flight masters' distances)
--   Code/WalkMap.lua      the map on the minimap and the zone map
--   Code/OpenMapLayer.lua  the painted map over OpenMap's stitched world map (OpenMapAPI)
--   Code/CookingFires.lua  the player's own cooking fires as pins on the map
--   Code/WireframeMap.lua      the wireframe map (outlines over the world) and its button on the zone map
--   Code/ZoneMapSize.lua  resizing the zone map (the slider and a drag handle)
--   Code/ZoneMapTab.lua   the zone map tab: its lock, dragging it
--   Code/Settings.lua     the settings page (Options > AddOns), /vmap
local _, addon = ...

local DEFAULTS = {
    -- World map: off, the game's world map (M) keeps its own pictures (experimental).
    worldMap = false,
    walkMap = false, walkMapOnMinimap = true, wholeMap = false, dungeonPins = true, zoneMapZoomOut = 3, zoneMapSize = 1,
    walkMapGrain = 45, climbPaths = false, climbPathsOpacity = 0.45, firePins = false, cookingFirePins = true, caveSize = 1,
    -- iconStyle 1: Classic, the game atlas icons for caves, dungeons and raids (WalkMap.lua PIN_ICONS), 2: Painted.
    iconStyle = 1,
    -- caveLook 3: Hill, the third of WalkMap.lua's cave looks (V5 "under the hill", picked 2026-12-05).
    caveLook = 3,
    -- caveViewLook 1: Rock, the first of WalkMap.lua's in-cave views.
    caveViewLook = 1,
    -- buildingViewLook 1: Parchment, the first of WalkMap.lua's in-building views.
    buildingViewLook = 1,
    -- Seamless transition: off, the minimap fades through the cave's rock or the building's surround color.
    seamlessTransition = false,
    -- Tunnels: off, a city's tunnel (Orgrimmar's gate) shows its inside only where the game counts it as indoors.
    tunnelViews = false,
    -- Colored trees: on, getting the Colored Trees pack is the player's choice.
    coloredTrees = true,
    -- Building floors: off, it tracks a flight master in place of the player's own tracking while inside.
    buildingFloors = false,
    -- Dungeon insides: off, it tracks flight masters in place of the player's own tracking while inside.
    -- dungeonLook 1: Parchment plan, the first of WalkMap.lua's dungeon looks.
    dungeonInsides = false, dungeonLook = 1,
    wireframeMap = false, wireframeMapArrowSize = 40, wireframeMapYards = 1400,
    -- Shared settings: off, each map has its own pins, icons and lines (settings.maps); on, every map uses the
    -- ones at the top of the saved settings.
    sharedSettings = false,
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
    VagrantMapsDB = VagrantMapsDB or {}
    local settings = VagrantMapsDB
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

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(_, event)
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

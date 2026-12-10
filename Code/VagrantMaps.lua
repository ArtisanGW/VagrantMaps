-- Vagrant Maps: a hand-painted map of the ground you can walk on, over the minimap and the
-- zone map (Shift+M), with dungeon and raid pins.
-- Files, in load order:
--   Code/SettingsGroup.lua  one Options > AddOns row for our addons of one system
--   Code/VagrantMaps.lua  saved settings, events
--   Code/Packs.lua        the data packs (VagrantMaps_Data, _Caves, ...): each zone's pictures and data, merged at login
--   Code/Popup.lua        a popup with a link to copy (the "Get the addon" buttons for missing downloads)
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
    -- Show on: the minimap, the zone map (Shift+M) and the world map (M, experimental), each on its own.
    walkMapOnMinimap = true, walkMapOnZoneMap = true, worldMap = true,
    fogOfWar = true, dungeonPins = true, zoneMapZoomOut = 3, zoneMapSize = 1,
    walkMapGrain = 45, climbPaths = false, climbPathsOpacity = 0.45, firePins = false, cookingFirePins = true, caveSize = 1,
    -- iconStyle 1: Classic, the game atlas icons for caves, dungeons and raids (WalkMap.lua PIN_ICONS), 2: Painted.
    iconStyle = 1,
    -- The insides' looks (caveInsideLook, buildingInsideLook, dungeonInsideLook, zoneMapCaveLook) are saved once
    -- picked, by file name; their defaults are in WalkMap.lua's look lists.
    -- Smooth entry: off, the minimap fades through the cave's rock or the building's surround color.
    seamlessTransition = false,
    -- Tunnels: off, a city's tunnel (Orgrimmar's gate) shows its inside only where the game counts it as indoors.
    tunnelViews = false,
    -- Colored trees: on, getting the Colored Trees pack is the player's choice.
    coloredTrees = true,
    -- Building floors: off, it tracks a flight master in place of the player's own tracking while inside.
    buildingFloors = false,
    -- Dungeon insides: on, while inside it tracks flight masters in place of the player's own tracking. A saved
    -- value stays (the old default, off, was saved too).
    dungeonInsides = true,
    wireframeMap = false, wireframeMapArrowSize = 40, wireframeMapYards = 1400,
    -- Text size: our popup's text and the wireframe map button's letter, in px.
    textSize = 12,
}
addon.DEFAULTS = DEFAULTS
addon.SETTINGS_VERSION = 2

-- Version 1 (up to 1.2.0) saved the looks as slider steps: each old key, its new one and the look of each step.
-- Step 1 of the building and dungeon looks (Parchment) was their default, so it can't be told from a choice: none
-- is saved for it, the new default shows.
local OLD_LOOK_KEYS = {
    caveViewLook = { key = "caveInsideLook", looks = { "rock", "parchment", "strata", "lantern", "washes" } },
    buildingViewLook = { key = "buildingInsideLook", looks = { [2] = "timber" } },
    dungeonLook = { key = "dungeonInsideLook", looks = { [2] = "lamplit", [3] = "cutaway", [4] = "treasure", [5] = "lantern" } },
    caveLook = { key = "zoneMapCaveLook", looks = { "cutaway", "depth", "hill" } },
}

-- Version 1 to 2: the looks by name, Fog of war in place of Whole map (its opposite), and one set of pins, icons
-- and lines for every map: the minimap's own (settings.maps.minimap) unless Shared settings was on. The old keys
-- go once copied.
local function MigrateSettings(settings)
    for oldKey, migration in pairs(OLD_LOOK_KEYS) do
        if settings[oldKey] ~= nil then
            settings[migration.key] = migration.looks[settings[oldKey]]
            settings[oldKey] = nil
        end
    end
    if settings.wholeMap ~= nil then
        settings.fogOfWar = not settings.wholeMap
        settings.wholeMap = nil
    end
    if settings.maps and settings.maps.minimap and not settings.sharedSettings then
        for key, value in pairs(settings.maps.minimap) do settings[key] = value end
    end
    settings.maps, settings.sharedSettings = nil, nil
    settings.settingsVersion = addon.SETTINGS_VERSION
end

-- Redraw map (walkMap) was the switch over the minimap and the zone map: each map has its own now. Run by the
-- key's presence, so a table already at version 2 with it is moved too. World map keeps its saved value.
local function MigrateRedrawTextures(settings)
    if settings.walkMap == nil then return end
    settings.walkMapOnMinimap = settings.walkMap and settings.walkMapOnMinimap ~= false
    settings.walkMapOnZoneMap = settings.walkMap
    settings.walkMap = nil
end

-- Whether any map shows the painted map (Show on: minimap, zone map or world map).
function addon.PaintsAnyMap()
    local settings = addon.Settings()
    return settings.walkMapOnMinimap or settings.walkMapOnZoneMap or settings.worldMap
end

function addon.Settings()
    VagrantMapsDB = VagrantMapsDB or {}
    local settings = VagrantMapsDB
    if (settings.settingsVersion or 1) < addon.SETTINGS_VERSION then MigrateSettings(settings) end
    MigrateRedrawTextures(settings)
    for key, value in pairs(DEFAULTS) do
        if settings[key] == nil then settings[key] = value end
    end
    return settings
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(_, event)
    -- At login every pack has loaded (each is an addon of its own): the zones, then the settings page, whose
    -- rows follow which packs are installed. Before the other files' PLAYER_LOGIN (this frame is the first).
    if event == "PLAYER_LOGIN" then
        if not addon.walkMapZones then addon.LoadPacks() end
        addon.RegisterSettings()
        return
    end
    addon.RefreshWalkMap()
    addon.RefreshWireframeMap()
end)

-- Vagrant Maps: a hand-painted map of the walkable ground over the minimap and
-- zone map (Shift+M), with dungeon and raid pins. This file: saved settings and
-- events. Load order: the .toc; each file's job: its top comment.
local _, addon = ...

local DEFAULTS = {
    -- Show on: minimap, zone map (Shift+M) and world map (M, experimental).
    vagrantMapOnMinimap = true, vagrantMapOnZoneMap = true, worldMap = true,
    -- Battlegrounds painted too: Warsong, Arathi, Alterac, Darkspear Islands.
    battlegrounds = true,
    fogOfWar = true, dungeonPins = true,
    -- City names: quarter names over Undercity, Ironforge and Orgrimmar.
    cityNames = true,
    zoneMapZoomOut = 3, zoneMapSize = 1,
    vagrantMapGrain = 45, climbPaths = false, climbPathsOpacity = 0.45, firePins = false, cookingFirePins = true,
    caveSize = 1,
    -- iconStyle 1: Game (atlas icons, VagrantMap.lua PIN_ICONS), 2: Painted.
    iconStyle = 1,
    -- Inside and city looks are saved once picked, by file name; defaults are
    -- in VagrantMap.lua's look lists.
    -- Smooth entry off: the minimap fades through the rock or surround colour.
    seamlessTransition = false,
    -- Tunnels off: a tunnel's inside shows only where the game says indoors.
    tunnelViews = false,
    -- Colored trees: on, getting the Colored Trees pack is the player's choice.
    coloredTrees = true,
    -- Building floors: tracks a flight master inside, not the player's own.
    buildingFloors = false,
    wireframeMap = false, wireframeMapArrowSize = 40, wireframeMapYards = 1400,
    -- Wireframe map: lines a little see-through, no walkable ground fill.
    wireframeMapLines = 0.85, wireframeMapGround = 0,
}
addon.DEFAULTS = DEFAULTS
addon.SETTINGS_VERSION = 2

-- Settings before SETTINGS_VERSION kept looks as slider steps: old key, new
-- key, each step's look. Step 1 of building and dungeon looks (Parchment) was
-- the default, not told from a choice: nothing saved, the new default shows.
local OLD_LOOK_KEYS = {
    caveViewLook = { key = "caveInsideLook", looks = { "rock", "parchment", "strata", "lantern", "washes" } },
    buildingViewLook = { key = "buildingInsideLook", looks = { [2] = "timber" } },
    dungeonLook = { key = "dungeonInsideLook",
        looks = { [2] = "lamplit", [3] = "cutaway", [4] = "treasure", [5] = "lantern" } },
    caveLook = { key = "zoneMapCaveLook", looks = { "cutaway", "depth", "hill" } },
}

-- To SETTINGS_VERSION: looks by name, Fog of war for Whole map (its opposite),
-- one set of pins, icons and lines for all maps (the minimap's unless Shared
-- settings was on). Old keys go once copied.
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
    -- An icon style past the list (a broken file) goes back to the default.
    if settings.iconStyle ~= nil and not addon.PIN_ICONS[settings.iconStyle] then settings.iconStyle = nil end
    settings.settingsVersion = addon.SETTINGS_VERSION
end

-- Old walkMap* keys move to their new key once, unless it is set already. Runs
-- on the old key's presence, before MigrateRedrawTextures (reads the new keys).
local RENAMED_KEYS = {
    walkMapOnMinimap = "vagrantMapOnMinimap", walkMapOnZoneMap = "vagrantMapOnZoneMap",
    walkMapGrain = "vagrantMapGrain",
}
local function MigrateRenamedKeys(settings)
    for oldKey, newKey in pairs(RENAMED_KEYS) do
        if settings[oldKey] ~= nil then
            if settings[newKey] == nil then settings[newKey] = settings[oldKey] end
            settings[oldKey] = nil
        end
    end
end

-- Redraw map (walkMap) switched minimap and zone map at once; now each has one.
-- now. Runs on the key's presence, even in a migrated table. The old world map
-- needed both Redraw map and World map on.
local function MigrateRedrawTextures(settings)
    if settings.walkMap == nil then return end
    settings.vagrantMapOnMinimap = settings.walkMap and settings.vagrantMapOnMinimap ~= false
    settings.vagrantMapOnZoneMap = settings.walkMap
    settings.worldMap = settings.walkMap and settings.worldMap
    settings.walkMap = nil
end

-- Whether any map shows the painted map (Show on: minimap, zone or world map).
function addon.PaintsAnyMap()
    local settings = addon.Settings()
    return settings.vagrantMapOnMinimap or settings.vagrantMapOnZoneMap or settings.worldMap
end

function addon.Settings()
    VagrantMapsDB = VagrantMapsDB or {}
    local settings = VagrantMapsDB
    if (settings.settingsVersion or 1) < addon.SETTINGS_VERSION then MigrateSettings(settings) end
    MigrateRenamedKeys(settings)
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
    -- At login every pack has loaded (each its own addon): zones, then the
    -- settings page (rows per pack). This frame's PLAYER_LOGIN runs first.
    if event == "PLAYER_LOGIN" then
        if not addon.vagrantMapZones then addon.LoadPacks() end
        -- No zone to paint: one chat line says why, with the download link.
        local dataState = addon.BundleState("Data")
        if dataState ~= "loaded" and not next(addon.vagrantMapZones) then
            print("Vagrant Maps: Vagrant Maps Data is " .. (dataState == "outdated" and "out of date" or "missing")
                .. ". Its link is in Options > AddOns > Map > Vagrant Maps.")
        end
        addon.RegisterSettings()
        return
    end
    addon.RefreshVagrantMap()
    addon.RefreshWireframeMap()
end)

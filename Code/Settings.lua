-- The settings page (Options > AddOns > Map > Wayfarer Map): checkboxes and sliders, so the
-- controller can move through the page. /wfmp and the addon compartment open it.
local _, addon = ...

local function addSlider(category, key, label, tooltip, minimum, maximum, step, formatter, onChange)
    local variableName = "WayfarerMap_" .. key
    local setting = Settings.RegisterAddOnSetting(category, variableName, key, addon.Settings(),
        Settings.VarType.Number, label, addon.DEFAULTS[key])
    local options = Settings.CreateSliderOptions(minimum, maximum, step)
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatter)
    Settings.CreateSlider(category, setting, options, tooltip)
    Settings.SetOnValueChangedCallback(variableName, onChange)
end

local function addCheckbox(category, key, label, tooltip, onChange)
    local variableName = "WayfarerMap_" .. key
    local setting = Settings.RegisterAddOnSetting(category, variableName, key, addon.Settings(),
        Settings.VarType.Boolean, label, addon.DEFAULTS[key])
    Settings.CreateCheckbox(category, setting, tooltip)
    Settings.SetOnValueChangedCallback(variableName, onChange)
end

function addon.RegisterSettings()
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then return end
    local category = addon.SettingsGroup.Register("Map", "Wayfarer Map")
    addon.category = category

    addCheckbox(category, "walkMap", "Walk map",
        "Over the minimap and the zone map (Shift+M): the ground you can walk on, hand-painted.",
        addon.RefreshWalkMap)
    addCheckbox(category, "walkMapOnMinimap", "On the minimap",
        "Draws the walk map over the minimap. Off: the game minimap shows (Walk map on).",
        addon.RefreshWalkMap)
    addCheckbox(category, "dungeonPins", "Dungeon pins",
        "Shows the dungeon and raid entrances on the walk map.", addon.RefreshWalkMap)
    addCheckbox(category, "firePins", "Campfires",
        "Shows the campfires, bonfires and braziers on the walk map.", addon.RefreshWalkMap)
    addSlider(category, "caveSize", "Cave size",
        "How big the cave entrances show on the walk map.", 0.5, 2, 0.1,
        function(value) return string.format("%d%%", value * 100 + 0.5) end, addon.RefreshWalkMap)
    addSlider(category, "caveViewLook", "Cave inside",
        "How the minimap paints a cave while you are in it: Rock, Parchment, Strata, Lantern or Washes.", 1, #addon.CAVE_VIEW_LOOKS, 1,
        function(value) return addon.CAVE_VIEW_LOOKS[value].name end, addon.RefreshWalkMap)
    addSlider(category, "caveLook", "Cave look",
        "How the cave you are in shows on the zone map (Shift+M): Cutaway, Plan, Depth or Hill.", 1, #addon.CAVE_LOOKS, 1,
        function(value) return addon.CAVE_LOOKS[value].name end, addon.RefreshWalkMap)
    addCheckbox(category, "climbPaths", "Climb paths",
        "Thin brown lines on the minimap: the ways up the mountains you can walk (Walk map on).",
        addon.RefreshWalkMap)
    addSlider(category, "climbPathsOpacity", "Climb path opacity",
        "How strongly the climb paths show over the map (Climb paths on).", 0.3, 1, 0.05,
        function(value) return string.format("%d%%", value * 100 + 0.5) end, addon.RefreshWalkMap)
    addSlider(category, "walkMapGrainStep", "Map grain",
        "The paper grain over the walk map: none, 20, 50 or 70% (Walk map on).", 0, #addon.GRAIN_STRENGTHS, 1,
        function(value)
            local strength = addon.GRAIN_STRENGTHS[value]
            return strength and strength .. "%" or "None"
        end, addon.RefreshWalkMap)
    addSlider(category, "zoneMapZoomOut", "Zone map zoom out",
        "How many times farther out than the minimap the zone map opens, centered on you (Walk map on).",
        addon.ZONE_MAP_ZOOM_OUT_MIN, addon.ZONE_MAP_ZOOM_OUT_MAX, 1,
        function(value) return value .. "x" end, addon.RefreshWalkMap)
    addSlider(category, "zoneMapSize", "Zone map size",
        "How big the zone map (Shift+M) is. You can also drag the handle in its bottom right corner.",
        addon.ZONE_MAP_SIZE_MIN, addon.ZONE_MAP_SIZE_MAX, 0.1,
        function(value) return string.format("%d%%", value * 100 + 0.5) end, addon.ApplyZoneMapSize)
    local lockSetting = Settings.RegisterProxySetting(category, "WayfarerMap_zoneMapLocked", Settings.VarType.Boolean,
        "Lock zone map", true, addon.IsZoneMapLocked, addon.SetZoneMapLocked)
    Settings.CreateCheckbox(category, lockSetting,
        "Off: hold left click on the Zone Map tab (Shift+M) and drag to move the zone map.")
    addCheckbox(category, "freeMap", "Free map",
        "A button on the zone map (Shift+M) switches to outlines of the ground you can walk on, over the world around you.",
        addon.RefreshFreeMap)
    addSlider(category, "freeMapIcon", "Button icon",
        "The picture on the free map button (Free map on).", 1, #addon.FREE_MAP_ICONS, 1,
        function(value) return addon.FREE_MAP_ICONS[value].name end, addon.RefreshFreeMap)
    addSlider(category, "freeMapArrowSize", "Free map arrow",
        "The size of your arrow on the free map (Free map on).",
        addon.FREE_MAP_ARROW_SIZE_MIN, addon.FREE_MAP_ARROW_SIZE_MAX, 4,
        function(value) return value .. " px" end, addon.RefreshFreeMap)
end

local function openSettings()
    if addon.category then Settings.OpenToCategory(addon.category:GetID()) end
end

function WayfarerMap_OnAddonCompartmentClick()
    openSettings()
end

SLASH_WAYFARERMAP1 = "/wfmp"
SLASH_WAYFARERMAP2 = "/wayfarermap"
SlashCmdList.WAYFARERMAP = openSettings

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

-- A "Get the addon" row for each pack not installed (Packs.lua), "Update" for one of another format.
local function addPackButtons(layout)
    if not (layout and CreateSettingsButtonInitializer) then return end
    for _, info in ipairs(addon.PACKS) do
        if not addon.HasPack(info.name) then
            local outdated = addon.PackState(info.name) == "outdated"
            layout:AddInitializer(CreateSettingsButtonInitializer(info.label, outdated and "Update" or "Get the addon",
                function() addon.ShowPackLink(info) end,
                info.title .. "\n\n" .. info.tooltip .. "\n\nA separate download, so updates to Wayfarer Map stay small."
                    .. (outdated and "\n\nThe one installed is out of date." or ""), true))
        end
    end
end

function addon.RegisterSettings()
    if addon.category then return end
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then return end
    local category, layout = addon.SettingsGroup.Register("Map", "Wayfarer Map")
    addon.category = category
    addPackButtons(layout)

    addCheckbox(category, "walkMap", "Walk map",
        "Over the minimap and the zone map (Shift+M): the ground you can walk on, hand-painted.",
        addon.RefreshWalkMap)
    addCheckbox(category, "walkMapOnMinimap", "On the minimap",
        "Draws the walk map over the minimap. Off: the game minimap shows (Walk map on).",
        addon.RefreshWalkMap)
    addCheckbox(category, "wholeMap", "Whole map",
        "Shows the whole walk map on the zone map (Shift+M). Off: painted fog over the parts you have not discovered yet (Walk map on).",
        addon.RefreshWalkMap)
    addCheckbox(category, "dungeonPins", "Dungeon pins",
        "Shows the dungeon and raid entrances on the walk map.", addon.RefreshWalkMap)
    addCheckbox(category, "cookingFirePins", "Cooking fires",
        "Shows the cooking fires you have stood near, and your own campfire while it burns.", addon.RefreshWalkMap)
    addCheckbox(category, "firePins", "Map campfires",
        "Shows the campfires, bonfires and cooking spits drawn in the game world. Some are only for show.",
        addon.RefreshWalkMap)
    addSlider(category, "caveSize", "Cave size",
        "How big the cave entrances show on the walk map.", 0.5, 2, 0.1,
        function(value) return string.format("%d%%", value * 100 + 0.5) end, addon.RefreshWalkMap)
    addSlider(category, "iconStyle", "Icons",
        "The cave, dungeon and raid pins: Classic (the familiar map icons) or Painted (caves turned the way they open).",
        1, #addon.PIN_ICONS, 1, function(value) return addon.PIN_ICONS[value].name end, addon.RefreshWalkMap)
    if addon.HasPack("Caves") then
        addSlider(category, "caveViewLook", "Cave inside",
            "How the minimap paints a cave while you are in it: Rock, Parchment, Strata, Lantern or Washes.", 1, #addon.CAVE_VIEW_LOOKS, 1,
            function(value) return addon.CAVE_VIEW_LOOKS[value].name end, addon.RefreshWalkMap)
        addSlider(category, "caveLook", "Cave look",
            "How the cave you are in shows on the zone map (Shift+M): Cutaway, Depth or Hill.", 1, #addon.CAVE_LOOKS, 1,
            function(value) return addon.CAVE_LOOKS[value].name end, addon.RefreshWalkMap)
    end
    if addon.HasPack("Buildings") then
        addSlider(category, "buildingViewLook", "Building inside",
            "How the minimap paints a building while you are in it: Parchment, Timber or Lamplit.", 1, #addon.BUILDING_VIEW_LOOKS, 1,
            function(value) return addon.BUILDING_VIEW_LOOKS[value].name end, addon.RefreshWalkMap)
        addSlider(category, "buildingLook", "Building look",
            "How the building you are in shows on the zone map (Shift+M): Cutaway, Paper or Roof.", 1, #addon.BUILDING_LOOKS, 1,
            function(value) return addon.BUILDING_LOOKS[value].name end, addon.RefreshWalkMap)
        addCheckbox(category, "buildingFloors", "Building floors",
            "Inside a building with floors, the maps show the floor you are on. While inside, it tracks a far flight master to know your height: your own tracking comes back when you leave. Off: the ground floor.",
            addon.RefreshWalkMap)
    end
    if addon.HasPack("Climb") then
        addCheckbox(category, "climbPaths", "Climb paths",
            "Thin brown lines on the minimap and the zone map (Shift+M): the ways up the mountains you can walk (Walk map on).",
            addon.RefreshWalkMap)
        addSlider(category, "climbPathsOpacity", "Climb path opacity",
            "How strongly the climb paths show over the map (Climb paths on).", 0.3, 1, 0.05,
            function(value) return string.format("%d%%", value * 100 + 0.5) end, addon.RefreshWalkMap)
    end
    addSlider(category, "walkMapGrain", "Map grain",
        "How strong the paper grain over the walk map is (Walk map on).", 0, 100, 5,
        function(value) return string.format("%d%%", value) end, addon.RefreshWalkMap)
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
    if addon.HasPack("Wireframe") then
        addCheckbox(category, "wireframeMap", "Wireframe map",
            "A button on the zone map (Shift+M) switches to outlines of the ground you can walk on, over the world around you.",
            addon.RefreshWireframeMap)
        addSlider(category, "wireframeMapArrowSize", "Wireframe map arrow",
            "The size of your arrow on the wireframe map (Wireframe map on).",
            addon.WIREFRAME_MAP_ARROW_SIZE_MIN, addon.WIREFRAME_MAP_ARROW_SIZE_MAX, 4,
            function(value) return value .. " px" end, addon.RefreshWireframeMap)
    end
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

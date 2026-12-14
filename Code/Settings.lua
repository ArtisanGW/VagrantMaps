-- The settings (Options > AddOns > Map > Vagrant Maps): checkboxes, sliders and buttons, so the controller can
-- move through them. /vmap and the addon compartment open them.
-- Four pages, one set of settings for every map:
--   Vagrant Maps    which maps show the painted map, the insides' looks, then what every map shares
--   Insides         caves, tunnels and building floors
--   Pins and paths  the pins, icons and climb paths
--   Zone map        its zoom, size and lock, and the wireframe map
-- The rows are made once: which packs are installed only changes on a reload. A row whose pack is missing (Vagrant
-- Maps Extras) shows greyed out, or on the Vagrant Maps page, a "Get the addon" button in its place.
local _, addon = ...

local function percent(value) return string.format("%d%%", value * 100 + 0.5) end

local function refreshEveryMap()
    addon.RefreshVagrantMap()
    addon.RefreshWireframeMap()
end

-- A pack's missing line for a tooltip: its download is missing or of another format.
local function missingPackLine(packName)
    if addon.PackState(packName) == "outdated" then return "Needs the new Vagrant Maps Extras" end
    return "Needs Vagrant Maps Extras"
end

-- The control of a setting: a slider when row.minimum is set, else a checkbox. row.pack: greyed out until that
-- pack is installed, row.missingTooltip under its missing line.
local function addControl(category, setting, row)
    local tooltip = row.tooltip
    local packMissing = row.pack and not addon.HasPack(row.pack)
    if packMissing then
        tooltip = tooltip .. "\n\n" .. missingPackLine(row.pack)
        if row.missingTooltip then tooltip = tooltip .. "\n" .. row.missingTooltip end
    end
    local initializer
    if row.minimum then
        local options = Settings.CreateSliderOptions(row.minimum, row.maximum, row.step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, row.format)
        initializer = Settings.CreateSlider(category, setting, options, tooltip)
    else
        initializer = Settings.CreateCheckbox(category, setting, tooltip)
    end
    if packMissing then initializer:AddModifyPredicate(function() return false end) end
    return initializer
end

-- A row of one saved setting (VagrantMapsDB[row.key], variable VagrantMaps_<key>).
local function addRow(category, row, onChange)
    local variableName = "VagrantMaps_" .. row.key
    local default = addon.DEFAULTS[row.key]
    local variableType = type(default) == "boolean" and Settings.VarType.Boolean or Settings.VarType.Number
    -- A checkbox whose pack is missing shows off and is never set: the saved choice stays for when the pack comes.
    if row.pack and variableType == Settings.VarType.Boolean and not addon.HasPack(row.pack) then
        local setting = Settings.RegisterProxySetting(category, variableName, variableType, row.label, false,
            function() return false end, function() end)
        return addControl(category, setting, row)
    end
    local setting = Settings.RegisterAddOnSetting(category, variableName, row.key, addon.Settings(), variableType,
        row.label, default)
    Settings.SetOnValueChangedCallback(variableName, onChange)
    return addControl(category, setting, row)
end

-- A look's step on its slider: the look, else the default one.
local function lookIndex(looks, chosenLook)
    for index, look in ipairs(looks) do
        if look == chosenLook then return index end
    end
    for index, look in ipairs(looks) do
        if look.default then return index end
    end
end

-- A slider over row.looks (VagrantMap.lua), saved as the look's file name in VagrantMapsDB[row.key]. It shows the
-- look in use (addon.ChosenLook): the default one while the chosen one's pack is missing.
local function addLookRow(category, row, onChange)
    local looks = row.looks
    local function getIndex() return lookIndex(looks, addon.ChosenLook(looks, row.key)) end
    local function setIndex(index)
        addon.Settings()[row.key] = looks[index].file
        onChange()
    end
    local setting = Settings.RegisterProxySetting(category, "VagrantMaps_" .. row.key, Settings.VarType.Number,
        row.label, lookIndex(looks, nil), getIndex, setIndex)
    local names = {}
    for _, look in ipairs(looks) do
        local name = look.name
        if look.default then name = name .. " (default)" end
        names[#names + 1] = "• " .. name
    end
    row.tooltip = row.tooltip .. "\n" .. table.concat(names, "\n")
    row.minimum, row.maximum, row.step = 1, #looks, 1
    row.format = function(value) return looks[value] and looks[value].name or "" end
    return addControl(category, setting, row)
end

-- A row on the Vagrant Maps page whose pack ships in Vagrant Maps Extras: the row while the pack is installed, else
-- a "Get the addon" button ("Update" for one of another format) under the same label; missingTooltip says what
-- shows until then (for looks, the default one).
local function addExtrasRow(category, layout, row, onChange)
    if addon.HasPack(row.pack) then
        if row.looks then return addLookRow(category, row, onChange) end
        return addRow(category, row, onChange)
    end
    if row.looks then
        row.missingTooltip = "The " .. row.looks[lookIndex(row.looks, nil)].name .. " look shows until then."
    end
    local outdated = addon.PackState(row.pack) == "outdated"
    layout:AddInitializer(CreateSettingsButtonInitializer(row.label, outdated and "Update" or "Get the addon",
        function() addon.ShowBundleLink("Extras") end,
        row.label .. "\n\n" .. missingPackLine(row.pack) .. ", a separate download.\n\n" .. row.missingTooltip, true))
end

-- A button that can't be clicked, with its tooltip shown all the same.
local function addDisabledButton(layout, label, buttonText, tooltip)
    local button = CreateSettingsButtonInitializer(label, buttonText, function() end, tooltip, true)
    button:AddModifyPredicate(function() return false end)
    -- A disabled button shows no tooltip unless it keeps its mouse scripts.
    local initFrame = button.InitFrame
    button.InitFrame = function(self, frame)
        initFrame(self, frame)
        if frame.Button then frame.Button:SetMotionScriptsWhileDisabled(true) end
    end
    layout:AddInitializer(button)
end

local function buildMainPage(category, layout)
    local dataState = addon.BundleState("Data")
    if dataState ~= "loaded" then
        local bundle = addon.BUNDLES.Data
        local buttonText = dataState == "outdated" and "Update" or "Get the addon"
        layout:AddInitializer(CreateSettingsButtonInitializer("Data", buttonText,
            function() addon.ShowBundleLink("Data") end,
            bundle.title .. "\n\nThe painted maps, the insides and the climb paths."
                .. " Vagrant Maps draws nothing without it."
                .. (dataState == "outdated" and "\n\nThe one installed is out of date." or ""), true))
    end
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Show on"))
    addRow(category, { key = "vagrantMapOnMinimap", label = "Show on minimap",
        tooltip = "Paints the ground of the minimap in watercolor. Off, the game minimap shows." },
        addon.RefreshVagrantMap)
    addRow(category, { key = "vagrantMapOnZoneMap", label = "Show on zone map",
        tooltip = "Paints the zone map (Shift+M) in watercolor, centered on you. Off, the game zone map shows." },
        addon.RefreshVagrantMap)
    addRow(category, { key = "worldMap", label = "Show on world map",
        tooltip = "Paints a zone's page of the world map (M). Experimental, it may change or go wrong." },
        addon.RefreshVagrantMap)
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Looks"))
    addExtrasRow(category, layout, { key = "coloredTrees", label = "Colored trees", pack = "Trees",
        tooltip = "Every tree in its own colors (autumn, gold, pine, dead and burnt trees). Off, every tree is green.",
        missingTooltip = "Every tree is green until then." }, addon.RefreshVagrantMap)
    addExtrasRow(category, layout, { key = "buildingInsideLook", label = "Building looks", pack = "BuildingLooks",
        looks = addon.BUILDING_VIEW_LOOKS, tooltip = "How the minimap paints a building while you are in it:" },
        addon.RefreshVagrantMap)
    addExtrasRow(category, layout, { key = "caveInsideLook", label = "Cave looks", pack = "CaveLooks",
        looks = addon.CAVE_VIEW_LOOKS, tooltip = "How the minimap paints a cave while you are in it:" },
        addon.RefreshVagrantMap)
    addExtrasRow(category, layout, { key = "cityLook", label = "City looks", pack = "CityLooks",
        looks = addon.CITY_LOOKS, tooltip = "How the maps paint Undercity, Ironforge and Orgrimmar:" },
        addon.RefreshVagrantMap)
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Maps"))
    addRow(category, { key = "battlegrounds", label = "Battlegrounds",
        tooltip = "Paints the battleground maps:\n"
            .. "• Warsong Gulch\n"
            .. "• Arathi Basin\n"
            .. "• Alterac Valley\n"
            .. "• Darkspear Islands\n"
            .. "Off, the game maps show there." }, function()
        addon.LoadPacks()
        refreshEveryMap()
    end)
    addRow(category, { key = "fogOfWar", label = "Fog of war",
        tooltip = "Painted fog over the parts of the zone map and world map you have not discovered yet." },
        addon.RefreshVagrantMap)
    addRow(category, { key = "cityNames", label = "City names",
        tooltip = "Writes the quarters' names over Undercity, Ironforge and Orgrimmar on the zone map and world map." },
        addon.RefreshVagrantMap)
    addRow(category, { key = "vagrantMapGrain", label = "Map grain",
        tooltip = "How strong the paper grain over the painted map is.",
        minimum = 0, maximum = 100, step = 5, format = function(value) return string.format("%d%%", value) end },
        addon.RefreshVagrantMap)
    -- OpenMap does not work with the painted map yet: a button that cannot be clicked, its tooltip says why.
    addDisabledButton(layout, "OpenMap", "Addon not compatible",
        "OpenMap\n\nA seamless world map. Not working with Vagrant Maps at the moment;"
            .. " the painted map does not show over it yet.")
end

local function buildInsidesPage(category)
    addRow(category, { key = "tunnelViews", label = "Tunnels",
        tooltip = "Shows the inside of a city's tunnels while you are in them,"
            .. " though the game counts them as outdoors:\n"
            .. "• The gate of Orgrimmar\n"
            .. "• The Cleft of Shadow" }, addon.RefreshVagrantMap)
    addRow(category, { key = "seamlessTransition", label = "Smooth entry",
        tooltip = "Going in or out of a cave or building, the outdoors stays visible around the inside"
            .. " while it fades in. Off, the minimap fades through the inside's color." },
        addon.RefreshVagrantMap)
    addRow(category, { key = "buildingFloors", label = "Building floors",
        tooltip = "Inside a building with floors:\n"
            .. "• Shows the floor of the building you are in\n"
            .. "• While inside, tracks a far flight master to find the floor;"
            .. " your own tracking comes back when you leave" },
        addon.RefreshVagrantMap)
    addLookRow(category, { key = "zoneMapCaveLook", label = "Zone map cave look", pack = "CaveLooks",
        looks = addon.CAVE_LOOKS, tooltip = "How the zone map shows the cave you are in:",
        missingTooltip = "Without it the zone map shows no cave." }, addon.RefreshVagrantMap)
end

local function buildPinsPage(category)
    addRow(category, { key = "dungeonPins", label = "Dungeons and raids",
        tooltip = "Shows the dungeon and raid entrances." },
        refreshEveryMap)
    addRow(category, { key = "cookingFirePins", label = "Cooking fires",
        tooltip = "Shows the cooking fires you have stood near, and your own campfire while it burns." },
        refreshEveryMap)
    addRow(category, { key = "firePins", label = "Map campfires",
        tooltip = "Shows the campfires, bonfires and cooking spits drawn in the game world. Some are only for show." },
        refreshEveryMap)
    addRow(category, { key = "caveSize", label = "Cave size", tooltip = "How big the cave entrances show.",
        minimum = 0.5, maximum = 2, step = 0.1, format = percent }, refreshEveryMap)
    addRow(category, { key = "iconStyle", label = "Icons", tooltip = "The cave, dungeon and raid pins:\n"
            .. "• Game, the familiar map icons\n"
            .. "• Painted, caves turned the way they open",
        minimum = 1, maximum = #addon.PIN_ICONS, step = 1,
        format = function(value) return addon.PIN_ICONS[value].name end },
        refreshEveryMap)
    addRow(category, { key = "climbPaths", label = "Climb paths",
        tooltip = "Thin brown lines, the ways up the mountains you can walk." }, addon.RefreshVagrantMap)
    addRow(category, { key = "climbPathsOpacity", label = "Paths opacity",
        tooltip = "How strongly the climb paths show (Climb paths on).", minimum = 0.3, maximum = 1, step = 0.05,
        format = percent }, addon.RefreshVagrantMap)
end

local function buildZoneMapPage(category)
    addRow(category, { key = "zoneMapZoomOut", label = "Zoom out",
        tooltip = "How many times farther out than the minimap the zone map opens, centered on you"
            .. " (Show on zone map on).",
        minimum = addon.ZONE_MAP_ZOOM_OUT_MIN, maximum = addon.ZONE_MAP_ZOOM_OUT_MAX, step = 1,
        format = function(value) return value .. "x" end }, addon.RefreshVagrantMap)
    addRow(category, { key = "zoneMapSize", label = "Size",
        tooltip = "How big the zone map is. You can also drag the handle in its bottom right corner.",
        minimum = addon.ZONE_MAP_SIZE_MIN, maximum = addon.ZONE_MAP_SIZE_MAX, step = 0.1, format = percent },
        addon.ApplyZoneMapSize)
    local lockSetting = Settings.RegisterProxySetting(category, "VagrantMaps_zoneMapLocked", Settings.VarType.Boolean,
        "Lock", true, addon.IsZoneMapLocked, addon.SetZoneMapLocked)
    Settings.CreateCheckbox(category, lockSetting,
        "Off, hold left click on the Zone Map tab and drag to move the zone map.")
    addRow(category, { key = "wireframeMap", label = "Wireframe map", pack = "Wireframe",
        tooltip = "A button on the zone map (Shift+M) switches to outlines of the ground you can walk on,"
            .. " over the world around you." },
        addon.RefreshWireframeMap)
    addRow(category, { key = "wireframeMapArrowSize", label = "Wireframe arrow", pack = "Wireframe",
        tooltip = "The size of your arrow on the wireframe map (Wireframe map on).",
        minimum = addon.WIREFRAME_MAP_ARROW_SIZE_MIN, maximum = addon.WIREFRAME_MAP_ARROW_SIZE_MAX, step = 4,
        format = function(value) return value .. " px" end }, addon.RefreshWireframeMap)
    addRow(category, { key = "wireframeMapLines", label = "Wireframe lines", pack = "Wireframe",
        tooltip = "How strongly the wireframe map draws its lines, hatching and roads (Wireframe map on).",
        minimum = 0.1, maximum = 1, step = 0.05, format = percent }, addon.RefreshWireframeMap)
    addRow(category, { key = "wireframeMapGround", label = "Wireframe ground", pack = "Wireframe",
        tooltip = "How strongly the wireframe map fills the ground you can walk on (Wireframe map on).",
        minimum = 0, maximum = 1, step = 0.05, format = percent }, addon.RefreshWireframeMap)
end

function addon.RegisterSettings()
    if addon.category then return end
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then return end
    local category, layout = addon.SettingsGroup.Register("Map", "Vagrant Maps")
    addon.category = category
    buildMainPage(category, layout)
    buildInsidesPage((Settings.RegisterVerticalLayoutSubcategory(category, "Insides")))
    buildPinsPage((Settings.RegisterVerticalLayoutSubcategory(category, "Pins and paths")))
    buildZoneMapPage((Settings.RegisterVerticalLayoutSubcategory(category, "Zone map")))
end

local function openSettings()
    if addon.category then Settings.OpenToCategory(addon.category:GetID()) end
end

function VagrantMaps_OnAddonCompartmentClick()
    openSettings()
end

SLASH_VAGRANTMAPS1 = "/vmap"
SLASH_VAGRANTMAPS2 = "/vagrantmaps"
SlashCmdList.VAGRANTMAPS = openSettings

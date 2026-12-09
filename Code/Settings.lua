-- The settings (Options > AddOns > Map > Vagrant Maps): checkboxes, sliders and buttons, so the controller can
-- move through them. /vmap and the addon compartment open them.
-- The Vagrant Maps page holds what every map shares (the packs' Get the addon buttons, Walk map, Building
-- floors, Dungeon insides); a page per map (Minimap, Zone map, Wireframe map) holds that map's own. Each map has its own pins,
-- icons and lines (addon.MAP_SETTING_KEYS), unless Shared settings is on: then one set on the Vagrant Maps
-- page serves every map.
-- A page's rows follow Shared settings the next time the game draws the page (Options reopened, or the page
-- picked again): rows changed while a page is on screen (shown by a condition of ours, or a redraw we ask
-- for) taint the controller's navigation of the page.
local _, addon = ...

local settingObjects = {}  -- variable name -> its setting: registered once, its rows made each time a page is built
local pages = {}           -- { category, layout, build, builtShared }: our pages, and Shared settings when last built

local function percent(value) return string.format("%d%%", value * 100 + 0.5) end

local function refreshEveryMap()
    addon.RefreshWalkMap()
    addon.RefreshWireframeMap()
end

-- A row of one setting: a checkbox, or a slider when row.minimum is set. The setting is the key in
-- variableTable, saved as VagrantMaps_<variablePrefix><key>.
local function addRow(category, row, variableTable, variablePrefix, onChange)
    local variableName = "VagrantMaps_" .. variablePrefix .. row.key
    local setting = settingObjects[variableName]
    if not setting then
        local default = addon.DEFAULTS[row.key]
        local variableType = type(default) == "boolean" and Settings.VarType.Boolean or Settings.VarType.Number
        setting = Settings.RegisterAddOnSetting(category, variableName, row.key, variableTable, variableType, row.label,
            default)
        Settings.SetOnValueChangedCallback(variableName, onChange)
        settingObjects[variableName] = setting
    end
    if row.minimum then
        local options = Settings.CreateSliderOptions(row.minimum, row.maximum, row.step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, row.format)
        Settings.CreateSlider(category, setting, options, row.tooltip)
    else
        Settings.CreateCheckbox(category, setting, row.tooltip)
    end
end

-- The pins, icons and lines rows, each map's own or shared (addon.MAP_SETTING_KEYS). pack: shown only while
-- that pack is installed.
local function mapRows()
    return {
        { key = "dungeonPins", label = "Dungeon pins", tooltip = "Shows the dungeon and raid entrances." },
        { key = "cookingFirePins", label = "Cooking fires",
          tooltip = "Shows the cooking fires you have stood near, and your own campfire while it burns." },
        { key = "firePins", label = "Map campfires",
          tooltip = "Shows the campfires, bonfires and cooking spits drawn in the game world. Some are only for show." },
        { key = "caveSize", label = "Cave size", tooltip = "How big the cave entrances show.",
          minimum = 0.5, maximum = 2, step = 0.1, format = percent },
        { key = "iconStyle", label = "Icons",
          tooltip = "The cave, dungeon and raid pins: Classic (the familiar map icons) or Painted (caves turned the way they open).",
          minimum = 1, maximum = #addon.PIN_ICONS, step = 1, format = function(value) return addon.PIN_ICONS[value].name end },
        { key = "climbPaths", label = "Climb paths", pack = "Climb",
          tooltip = "Thin brown lines: the ways up the mountains you can walk." },
        { key = "climbPathsOpacity", label = "Climb path opacity", pack = "Climb",
          tooltip = "How strongly the climb paths show (Climb paths on).", minimum = 0.3, maximum = 1, step = 0.05,
          format = percent },
        { key = "walkMapGrain", label = "Map grain", tooltip = "How strong the paper grain over the walk map is.",
          minimum = 0, maximum = 100, step = 5, format = function(value) return string.format("%d%%", value) end },
    }
end

-- The rows of the keys a map sets (MAP_SETTING_KEYS[mapName]): in variableTable, saved under variablePrefix.
local function addMapRows(category, keys, variableTable, variablePrefix, onChange)
    local wanted = {}
    for _, key in ipairs(keys) do wanted[key] = true end
    for _, row in ipairs(mapRows()) do
        if wanted[row.key] and (not row.pack or addon.HasPack(row.pack)) then
            addRow(category, row, variableTable, variablePrefix, onChange)
        end
    end
end

-- A map's own pins, icons and lines on its page; none while Shared settings is on.
local function addOwnMapRows(category, mapName, onChange)
    local settings = addon.Settings()
    if settings.sharedSettings then return end
    addMapRows(category, addon.MAP_SETTING_KEYS[mapName], settings.maps[mapName], mapName .. "_", onChange)
end

-- A "Get the addon" row for each pack not installed (Packs.lua), "Update" for one of another format.
local function addPackButtons(layout)
    if not (layout and CreateSettingsButtonInitializer) then return end
    for _, info in ipairs(addon.PACKS) do
        if not addon.HasPack(info.name) then
            local outdated = addon.PackState(info.name) == "outdated"
            layout:AddInitializer(CreateSettingsButtonInitializer(info.label, outdated and "Update" or "Get the addon",
                function() addon.ShowPackLink(info) end,
                info.title .. "\n\n" .. info.tooltip .. "\n\nA separate download, so updates to Vagrant Maps stay small."
                    .. (outdated and "\n\nThe one installed is out of date." or ""), true))
        end
    end
    -- OpenMap does not work with the painted map yet: a button that cannot be clicked, its tooltip says why.
    if not _G.OpenMapAPI then
        local button = CreateSettingsButtonInitializer("OpenMap", "Get the addon", function() end,
            "OpenMap\n\nA seamless world map. Not working with Vagrant Maps at the moment: the painted map does not show over it yet.", true)
        button:AddModifyPredicate(function() return false end)
        -- A disabled button shows no tooltip unless it keeps its mouse scripts.
        local initFrame = button.InitFrame
        button.InitFrame = function(self, frame)
            initFrame(self, frame)
            if frame.Button then frame.Button:SetMotionScriptsWhileDisabled(true) end
        end
        layout:AddInitializer(button)
    end
end

local function buildMainPage(category, layout)
    local settings = addon.Settings()
    addPackButtons(layout)
    addRow(category, { key = "walkMap", label = "Redraw map",
        tooltip = "Over the minimap and the zone map (Shift+M)" },
        settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "worldMap", label = "World map (experimental)",
        tooltip = "Also over a zone's page of the world map (M), with Redraw map on. Experimental: it may change or go wrong." },
        settings, "", addon.RefreshWalkMap)
    if addon.HasPack("Trees") then
        addRow(category, { key = "coloredTrees", label = "Colored trees",
            tooltip = "Every tree in its own colors: autumn, gold, pine, dead and burnt trees. Off: every tree green." },
            settings, "", addon.RefreshWalkMap)
    end
    if addon.HasPack("Buildings") then
        addRow(category, { key = "buildingFloors", label = "Building floors",
            tooltip = "Inside a building with floors, the maps show the floor you are on. While inside, it tracks a far flight master to know your height: your own tracking comes back when you leave. Off: the ground floor." },
            settings, "", addon.RefreshWalkMap)
    end
    if addon.HasPack("Dungeons") then
        addRow(category, { key = "dungeonInsides", label = "Dungeon insides",
            tooltip = "Inside a dungeon or raid, the maps show its painted floor you are on (Redraw map on). While inside, it tracks far flight masters to know where you are: your own tracking comes back when you leave. Off: the game minimap." },
            settings, "", addon.RefreshWalkMap)
        addRow(category, { key = "dungeonLook", label = "Dungeon look",
            tooltip = "How a dungeon's floor is painted: Parchment plan, Lamplit, Cutaway, Treasure map or Lantern.",
            minimum = 1, maximum = #addon.DUNGEON_LOOKS, step = 1,
            format = function(value) return addon.DUNGEON_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    addRow(category, { key = "sharedSettings", label = "Shared settings",
        tooltip = "One set of pins, icons and lines for every map, on this page. Off: each map sets its own on its page. The pages refresh once Options is opened again." },
        settings, "", refreshEveryMap)
    if settings.sharedSettings then
        addMapRows(category, addon.MAP_SETTING_KEYS.minimap, settings, "", refreshEveryMap)
    end
end

local function buildMinimapPage(category)
    local settings = addon.Settings()
    addRow(category, { key = "walkMapOnMinimap", label = "On the minimap",
        tooltip = "Draws the walk map over the minimap. Off: the game minimap shows (Redraw map on)." },
        settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "seamlessTransition", label = "Seamless transition",
        tooltip = "Going in or out of a cave or building, the outdoors stays visible around the inside while it fades in. Off: the minimap fades through the inside's color." },
        settings, "", addon.RefreshWalkMap)
    if addon.HasPack("Caves") then
        addRow(category, { key = "tunnelViews", label = "Tunnels",
            tooltip = "Shows the inside of a city's tunnels (the gate of Orgrimmar, the Cleft of Shadow) while you are in them, though the game counts them as outdoors. Off: the painted map stays as it is.",
            }, settings, "", addon.RefreshWalkMap)
        addRow(category, { key = "caveViewLook", label = "Cave inside",
            tooltip = "How the minimap paints a cave while you are in it: Rock, Parchment, Strata, Lantern or Washes.",
            minimum = 1, maximum = #addon.CAVE_VIEW_LOOKS, step = 1,
            format = function(value) return addon.CAVE_VIEW_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    if addon.HasPack("Buildings") then
        addRow(category, { key = "buildingViewLook", label = "Building inside",
            tooltip = "How the minimap paints a building while you are in it: Parchment or Timber.",
            minimum = 1, maximum = #addon.BUILDING_VIEW_LOOKS, step = 1,
            format = function(value) return addon.BUILDING_VIEW_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    addOwnMapRows(category, "minimap", addon.RefreshWalkMap)
end

local function buildZoneMapPage(category)
    local settings = addon.Settings()
    addRow(category, { key = "wholeMap", label = "Whole map",
        tooltip = "Shows the whole walk map. Off: painted fog over the parts you have not discovered yet (Redraw map on)." },
        settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "zoneMapZoomOut", label = "Zoom out",
        tooltip = "How many times farther out than the minimap the zone map opens, centered on you (Redraw map on).",
        minimum = addon.ZONE_MAP_ZOOM_OUT_MIN, maximum = addon.ZONE_MAP_ZOOM_OUT_MAX, step = 1,
        format = function(value) return value .. "x" end }, settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "zoneMapSize", label = "Size",
        tooltip = "How big the zone map is. You can also drag the handle in its bottom right corner.",
        minimum = addon.ZONE_MAP_SIZE_MIN, maximum = addon.ZONE_MAP_SIZE_MAX, step = 0.1, format = percent },
        settings, "", addon.ApplyZoneMapSize)
    local lockSetting = settingObjects.VagrantMaps_zoneMapLocked
    if not lockSetting then
        lockSetting = Settings.RegisterProxySetting(category, "VagrantMaps_zoneMapLocked", Settings.VarType.Boolean,
            "Lock", true, addon.IsZoneMapLocked, addon.SetZoneMapLocked)
        settingObjects.VagrantMaps_zoneMapLocked = lockSetting
    end
    Settings.CreateCheckbox(category, lockSetting, "Off: hold left click on the Zone Map tab and drag to move the zone map.")
    if addon.HasPack("Caves") then
        addRow(category, { key = "caveLook", label = "Cave look",
            tooltip = "How the cave you are in shows: Cutaway, Depth or Hill.",
            minimum = 1, maximum = #addon.CAVE_LOOKS, step = 1,
            format = function(value) return addon.CAVE_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    addOwnMapRows(category, "zoneMap", addon.RefreshWalkMap)
end

local function buildWireframeMapPage(category)
    local settings = addon.Settings()
    addRow(category, { key = "wireframeMap", label = "Wireframe map",
        tooltip = "A button on the zone map (Shift+M) switches to outlines of the ground you can walk on, over the world around you." },
        settings, "", addon.RefreshWireframeMap)
    addRow(category, { key = "wireframeMapArrowSize", label = "Arrow size",
        tooltip = "The size of your arrow on the wireframe map (Wireframe map on).",
        minimum = addon.WIREFRAME_MAP_ARROW_SIZE_MIN, maximum = addon.WIREFRAME_MAP_ARROW_SIZE_MAX, step = 4,
        format = function(value) return value .. " px" end }, settings, "", addon.RefreshWireframeMap)
    addOwnMapRows(category, "wireframeMap", addon.RefreshWireframeMap)
end

-- The page's rows from scratch, for the current Shared settings.
local function buildPage(page)
    local initializers = page.layout:GetInitializers()
    for index = #initializers, 1, -1 do initializers[index] = nil end
    page.builtShared = addon.Settings().sharedSettings
    page.build(page.category, page.layout)
end

local function addPage(category, layout, build)
    local page = { category = category, layout = layout, build = build }
    pages[#pages + 1] = page
    buildPage(page)
end

function addon.RegisterSettings()
    if addon.category then return end
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then return end
    local category, layout = addon.SettingsGroup.Register("Map", "Vagrant Maps")
    addon.category = category
    addPage(category, layout, buildMainPage)
    local minimapCategory, minimapLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Minimap")
    addPage(minimapCategory, minimapLayout, buildMinimapPage)
    local zoneMapCategory, zoneMapLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Zone map")
    addPage(zoneMapCategory, zoneMapLayout, buildZoneMapPage)
    if addon.HasPack("Wireframe") then
        local wireframeCategory, wireframeLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Wireframe map")
        addPage(wireframeCategory, wireframeLayout, buildWireframeMapPage)
    end
    -- Runs just before the game draws a page from its rows.
    hooksecurefunc(SettingsPanel, "SetCurrentLayout", function(_, shownLayout)
        for _, page in ipairs(pages) do
            if page.layout == shownLayout and page.builtShared ~= addon.Settings().sharedSettings then buildPage(page) end
        end
    end)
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

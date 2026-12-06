-- The settings (Options > AddOns > Map > Wayfarer Map): checkboxes, sliders and buttons, so the controller can
-- move through them. /wfmp and the addon compartment open them.
-- The Wayfarer Map page holds what every map shares (the packs' Get the addon buttons, Walk map, Building
-- floors); a page per map (Minimap, Zone map, Wireframe map) holds that map's own. Each map has its own pins,
-- icons and lines (addon.MAP_SETTING_KEYS), unless Shared settings is on: then one set on the Wayfarer Map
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
-- variableTable, saved as WayfarerMap_<variablePrefix><key>.
local function addRow(category, row, variableTable, variablePrefix, onChange)
    local variableName = "WayfarerMap_" .. variablePrefix .. row.key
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
                info.title .. "\n\n" .. info.tooltip .. "\n\nA separate download, so updates to Wayfarer Map stay small."
                    .. (outdated and "\n\nThe one installed is out of date." or ""), true))
        end
    end
end

local function buildMainPage(category, layout)
    local settings = addon.Settings()
    addPackButtons(layout)
    addRow(category, { key = "walkMap", label = "Walk map",
        tooltip = "Over the minimap and the zone map (Shift+M): the ground you can walk on, hand-painted." },
        settings, "", addon.RefreshWalkMap)
    if addon.HasPack("Buildings") then
        addRow(category, { key = "buildingFloors", label = "Building floors",
            tooltip = "Inside a building with floors, the maps show the floor you are on. While inside, it tracks a far flight master to know your height: your own tracking comes back when you leave. Off: the ground floor." },
            settings, "", addon.RefreshWalkMap)
    end
    addRow(category, { key = "sharedSettings", label = "Shared settings",
        tooltip = "One set of pins, icons and lines for every map, on this page. Off: each map sets its own on its page. The pages change once Options is opened again." },
        settings, "", refreshEveryMap)
    if settings.sharedSettings then
        addMapRows(category, addon.MAP_SETTING_KEYS.minimap, settings, "", refreshEveryMap)
    end
end

local function buildMinimapPage(category)
    local settings = addon.Settings()
    addRow(category, { key = "walkMapOnMinimap", label = "On the minimap",
        tooltip = "Draws the walk map over the minimap. Off: the game minimap shows (Walk map on)." },
        settings, "", addon.RefreshWalkMap)
    if addon.HasPack("Caves") then
        addRow(category, { key = "caveViewLook", label = "Cave inside",
            tooltip = "How the minimap paints a cave while you are in it: Rock, Parchment, Strata, Lantern or Washes.",
            minimum = 1, maximum = #addon.CAVE_VIEW_LOOKS, step = 1,
            format = function(value) return addon.CAVE_VIEW_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    if addon.HasPack("Buildings") then
        addRow(category, { key = "buildingViewLook", label = "Building inside",
            tooltip = "How the minimap paints a building while you are in it: Parchment, Timber or Lamplit.",
            minimum = 1, maximum = #addon.BUILDING_VIEW_LOOKS, step = 1,
            format = function(value) return addon.BUILDING_VIEW_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    addOwnMapRows(category, "minimap", addon.RefreshWalkMap)
end

local function buildZoneMapPage(category, layout)
    local settings = addon.Settings()
    addRow(category, { key = "wholeMap", label = "Whole map",
        tooltip = "Shows the whole walk map. Off: painted fog over the parts you have not discovered yet (Walk map on)." },
        settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "zoneMapZoomOut", label = "Zoom out",
        tooltip = "How many times farther out than the minimap the zone map opens, centered on you (Walk map on).",
        minimum = addon.ZONE_MAP_ZOOM_OUT_MIN, maximum = addon.ZONE_MAP_ZOOM_OUT_MAX, step = 1,
        format = function(value) return value .. "x" end }, settings, "", addon.RefreshWalkMap)
    addRow(category, { key = "zoneMapSize", label = "Size",
        tooltip = "How big the zone map is. You can also drag the handle in its bottom right corner.",
        minimum = addon.ZONE_MAP_SIZE_MIN, maximum = addon.ZONE_MAP_SIZE_MAX, step = 0.1, format = percent },
        settings, "", addon.ApplyZoneMapSize)
    local lockSetting = settingObjects.WayfarerMap_zoneMapLocked
    if not lockSetting then
        lockSetting = Settings.RegisterProxySetting(category, "WayfarerMap_zoneMapLocked", Settings.VarType.Boolean,
            "Lock", true, addon.IsZoneMapLocked, addon.SetZoneMapLocked)
        settingObjects.WayfarerMap_zoneMapLocked = lockSetting
    end
    Settings.CreateCheckbox(category, lockSetting, "Off: hold left click on the Zone Map tab and drag to move the zone map.")
    if addon.HasPack("Caves") then
        addRow(category, { key = "caveLook", label = "Cave look",
            tooltip = "How the cave you are in shows: Cutaway, Depth or Hill.",
            minimum = 1, maximum = #addon.CAVE_LOOKS, step = 1,
            format = function(value) return addon.CAVE_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    if addon.HasPack("Buildings") then
        addRow(category, { key = "buildingLook", label = "Building look",
            tooltip = "How the building you are in shows: Cutaway, Paper or Roof.",
            minimum = 1, maximum = #addon.BUILDING_LOOKS, step = 1,
            format = function(value) return addon.BUILDING_LOOKS[value].name end }, settings, "", addon.RefreshWalkMap)
    end
    addRow(category, { key = "zoneMapQuests", label = "Quests",
        tooltip = "Your quests' pins and numbers, as on the world map." }, settings, "", addon.RefreshZoneMapQuests)
    addRow(category, { key = "zoneMapQuestAreas", label = "Quest areas",
        tooltip = "The shaded area where the focused quest's objectives are." }, settings, "", addon.RefreshZoneMapQuests)
    if addon.QuestGivers.HasQuestieDB() then
        addRow(category, { key = "zoneMapQuestGivers", label = "Quest givers",
            tooltip = "A ! where each quest you can pick up starts, from QuestieDB. Low level ones while the minimap tracks them." },
            settings, "", addon.RefreshZoneMapQuests)
    elseif CreateSettingsButtonInitializer then
        layout:AddInitializer(CreateSettingsButtonInitializer("Quest givers", "Get the addon",
            addon.ShowQuestieDBLink, "A ! where each quest you can pick up starts. Needs QuestieDB, the quest database.",
            true))
    end
    addRow(category, { key = "zoneMapWaypoints", label = "Waypoints",
        tooltip = "The map pin you set, and the focused quest's next stop." }, settings, "", addon.RefreshZoneMapQuests)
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
    local category, layout = addon.SettingsGroup.Register("Map", "Wayfarer Map")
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

function WayfarerMap_OnAddonCompartmentClick()
    openSettings()
end

SLASH_WAYFARERMAP1 = "/wfmp"
SLASH_WAYFARERMAP2 = "/wayfarermap"
SlashCmdList.WAYFARERMAP = openSettings

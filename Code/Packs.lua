-- The map's pictures and zone data come in packs, each an addon folder of its own (WayfarerMap_Data,
-- WayfarerMap_Caves, ...; made by DevTools terrain_map/wayfarermap_packs.py), so an update to this addon's
-- code doesn't mean downloading the pictures again. Each pack's Pack.lua registers it in the global
-- WayfarerMapPacks: { formatVersion, mediaPath, zones = { [uiMapID] = the zone's fields this pack owns } }.
-- At login (WayfarerMap.lua) the Data pack makes each zone of addon.walkMapZones and the others add their
-- fields to it, with each pack's pictures path in the zone field the pack names (pathField): its Media
-- folder plus "Zone<uiMapID>_". A missing pack only leaves its feature out.
local _, addon = ...

-- The packs' format this code reads (wayfarermap_packs.FORMAT_VERSION): a pack of another format is skipped.
addon.DATA_FORMAT = 1

-- Each pack: its name in WayfarerMapPacks, its addon folder and title, the zone field its pictures path goes in,
-- and its settings row's label, tooltip and page for the "Get the addon" button. The Data pack first: the
-- others add to its zones. The links are the CurseForge pages the packs will have once released.
addon.PACKS = {
    { name = "Data", folder = "WayfarerMap_Data", title = "Wayfarer Map Data", pathField = "tilePath",
      label = "Painted map", link = "https://www.curseforge.com/wow/addons/wayfarer-map-data",
      tooltip = "The painted map of each zone, with its dungeon, fire and cave pins. Wayfarer Map draws nothing without it." },
    { name = "Caves", folder = "WayfarerMap_Caves", title = "Wayfarer Map Caves", pathField = "caveTilePath",
      label = "Cave insides", link = "https://www.curseforge.com/wow/addons/wayfarer-map-caves",
      tooltip = "The insides of caves, shown while you are in one." },
    { name = "Buildings", folder = "WayfarerMap_Buildings", title = "Wayfarer Map Buildings",
      pathField = "buildingTilePath", label = "Building insides",
      link = "https://www.curseforge.com/wow/addons/wayfarer-map-buildings",
      tooltip = "The insides of buildings and their floors, shown while you are in one." },
    { name = "Wireframe", folder = "WayfarerMap_Wireframe", title = "Wayfarer Map Wireframe",
      pathField = "outlineTilePath", label = "Wireframe map",
      link = "https://www.curseforge.com/wow/addons/wayfarer-map-wireframe",
      tooltip = "The outlines for the wireframe map." },
    { name = "Climb", folder = "WayfarerMap_Climb", title = "Wayfarer Map Climb Paths", pathField = "climbTilePath",
      label = "Climb paths", link = "https://www.curseforge.com/wow/addons/wayfarer-map-climb-paths",
      tooltip = "The climb path lines over the walk map." },
}

-- Each pack's state, by name: "loaded", "outdated" (another format) or nil (not installed).
local packStates = {}

function addon.LoadPacks()
    local registry = WayfarerMapPacks or {}
    local zones = {}
    for _, info in ipairs(addon.PACKS) do
        local pack = registry[info.name]
        packStates[info.name] = nil
        if pack and pack.formatVersion ~= addon.DATA_FORMAT then
            packStates[info.name] = "outdated"
        elseif pack then
            packStates[info.name] = "loaded"
            for mapID, fields in pairs(pack.zones) do
                local zone = zones[mapID]
                if info.name == "Data" then
                    zone = {}
                    zones[mapID] = zone
                end
                if zone then
                    for key, value in pairs(fields) do zone[key] = value end
                    zone[info.pathField] = pack.mediaPath .. "Zone" .. mapID .. "_"
                end
            end
        end
    end
    addon.walkMapZones = zones
end

function addon.HasPack(name)
    return packStates[name] == "loaded"
end

function addon.PackState(name)
    return packStates[name]
end

-- The pack's link to copy, and a Reload for once it is installed (Popup.lua).
function addon.ShowPackLink(info)
    local verb = packStates[info.name] == "outdated" and "update" or "get"
    addon.Popup.Show({
        text = "To " .. verb .. " " .. info.title .. ":\n"
            .. "• Copy the link (Ctrl+C)\n"
            .. "• Install it\n"
            .. "• Reload",
        copyText = info.link,
        buttons = { { text = "Reload", reload = true }, { text = "Close" } },
    })
end

-- The map's pictures and zone data come in packs, each an addon folder of its own (VagrantMaps_Data,
-- VagrantMaps_Caves, ...; made by DevTools terrain_map/vagrantmaps_packs.py), so an update to this addon's
-- code doesn't mean downloading the pictures again. Each pack's Pack.lua registers it in the global
-- VagrantMapsPacks: { formatVersion, mediaPath, zones = { [uiMapID] = the zone's fields this pack owns } }.
-- At login (VagrantMaps.lua) the Data pack makes each zone of addon.walkMapZones and the others add their
-- fields to it, with each pack's pictures path in the zone field the pack names (pathField): its Media
-- folder plus "Zone<uiMapID>_". The Dungeons pack holds no zones: its dungeons (pack.dungeons, by the instance
-- ID GetInstanceInfo gives) go to addon.dungeonInstances, each floor with its pictures path (tilePrefix: its
-- Media folder plus "Floor<floorID>_"). A missing pack only leaves its feature out.
local _, addon = ...

-- The packs' format this code reads (vagrantmaps_packs.FORMAT_VERSION): a pack of another format is skipped.
addon.DATA_FORMAT = 1

-- Each pack: its name in VagrantMapsPacks, its addon folder and title, the zone field its pictures path goes in,
-- and its settings row's label, tooltip and page for the "Get the addon" button. The Data pack first: the
-- others add to its zones. The Data and Dungeons packs ship in the Vagrant Maps Data project; the other packs
-- all ship in the Vagrant Maps Extras project, so their buttons give that page.
addon.PACKS = {
    { name = "Data", title = "Vagrant Maps Data", pathField = "tilePath",
      label = "Painted map", link = "https://www.curseforge.com/wow/addons/vagrant-maps-data",
      tooltip = "The painted map of each zone, with its dungeon, fire and cave pins. Vagrant Maps draws nothing without it." },
    { name = "Dungeons", title = "Vagrant Maps Dungeons",
      label = "Dungeon insides", link = "https://www.curseforge.com/wow/addons/vagrant-maps-data",
      tooltip = "The insides of dungeons and raids, floor by floor, in five painted looks." },
    { name = "Caves", title = "Vagrant Maps Caves", pathField = "caveTilePath",
      label = "Cave insides", link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras",
      tooltip = "The insides of caves, shown while you are in one." },
    { name = "Buildings", title = "Vagrant Maps Buildings",
      pathField = "buildingTilePath", label = "Building insides",
      link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras",
      tooltip = "The insides of buildings and their floors, shown while you are in one." },
    { name = "Wireframe", title = "Vagrant Maps Wireframe",
      pathField = "outlineTilePath", label = "Wireframe map",
      link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras",
      tooltip = "The outlines for the wireframe map." },
    { name = "Climb", title = "Vagrant Maps Climb Paths", pathField = "climbTilePath",
      label = "Climb paths", link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras",
      tooltip = "The climb path lines over the walk map." },
    { name = "Trees", title = "Vagrant Maps Colored Trees", pathField = "treeTilePath",
      label = "Colored trees", link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras",
      tooltip = "Every tree in its own colors: autumn, gold, pine, dead and burnt trees." },
}

-- Each pack's state, by name: "loaded", "outdated" (another format) or nil (not installed).
local packStates = {}

function addon.LoadPacks()
    local registry = VagrantMapsPacks or {}
    local zones = {}
    local instances = {}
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
            for instanceID, instance in pairs(pack.dungeons or {}) do
                for _, floor in ipairs(instance.floors) do
                    floor.tilePrefix = pack.mediaPath .. "Floor" .. floor.id .. "_"
                end
                instances[instanceID] = instance
            end
        end
    end
    addon.walkMapZones = zones
    addon.dungeonInstances = instances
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

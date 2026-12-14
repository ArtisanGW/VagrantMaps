-- The map's pictures and zone data come in packs, each an addon folder of its own (VagrantMaps_Data,
-- VagrantMaps_Caves, ...; made by DevTools terrain_map/vagrantmaps_packs.py), so an update to this addon's
-- code doesn't mean downloading the pictures again. Each pack's Pack.lua registers it in the global
-- VagrantMapsPacks: { formatVersion, mediaPath, zones = { [uiMapID] = the zone's fields this pack owns } }.
-- At login (VagrantMaps.lua) the Data pack makes each zone of addon.vagrantMapZones and the others add their
-- fields to it, with each pack's pictures path in the zone field the pack names (pathField): its Media
-- folder plus "Zone<uiMapID>_". A looks pack (CaveLooks, BuildingLooks) owns no fields: its empty zones only get
-- that path. The Dungeons pack holds no zones: its dungeons (pack.dungeons, by the instance ID GetInstanceInfo
-- gives) go to addon.dungeonInstances; each floor gets a pictures path per pack (floorPathField: the pack's Media
-- folder plus "Floor<floorID>_"), the Dungeons pack's and the DungeonLooks pack's. A missing pack only leaves its
-- feature out. The battlegrounds' zones load only with Battlegrounds on (the setting reloads the packs).
local _, addon = ...

-- The battlegrounds' zone maps: Alterac Valley, Warsong Gulch, Arathi Basin, Darkspear Islands.
local BATTLEGROUND_MAPS = { [1459] = true, [1460] = true, [1461] = true, [2524] = true }

-- The packs' format this code reads (vagrantmaps_packs.FORMAT_VERSION): a pack of another format is skipped.
-- Format 2: the insides' default looks in Caves, Buildings and Dungeons, the others in the looks packs.
addon.DATA_FORMAT = 2

-- The downloads the packs come in, each a CurseForge project: Data (needed), Extras and DungeonLooks (optional;
-- DungeonLooks also holds the city looks: Extras is near the CurseForge size limit).
addon.BUNDLES = {
    Data = { title = "Vagrant Maps Data", link = "https://www.curseforge.com/wow/addons/vagrant-maps-data" },
    Extras = { title = "Vagrant Maps Extras", link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras" },
    DungeonLooks = { title = "Vagrant Maps Dungeon Looks",
        link = "https://www.curseforge.com/wow/addons/vagrant-dungeons-looks" },
}

-- Each pack: its name in VagrantMapsPacks (its folder: VagrantMaps_<name>), its download (addon.BUNDLES), and the
-- zone field (pathField) or floor field (floorPathField) its pictures path goes in. The Data pack first: the others
-- add to its zones; each looks pack after its default pack.
addon.PACKS = {
    { name = "Data", bundle = "Data", pathField = "tilePath" },
    { name = "Dungeons", bundle = "Data", floorPathField = "tilePrefix" },
    { name = "Caves", bundle = "Data", pathField = "caveTilePath" },
    { name = "Buildings", bundle = "Data", pathField = "buildingTilePath" },
    { name = "Climb", bundle = "Data", pathField = "climbTilePath" },
    { name = "CaveLooks", bundle = "Extras", pathField = "caveLooksTilePath" },
    { name = "BuildingLooks", bundle = "Extras", pathField = "buildingLooksTilePath" },
    { name = "CityLooks", bundle = "DungeonLooks", pathField = "cityLooksTilePath" },
    -- Its own download, not part of Extras: Extras counts as installed without it.
    { name = "DungeonLooks", bundle = "DungeonLooks", floorPathField = "looksTilePrefix" },
    { name = "Trees", bundle = "Extras", pathField = "treeTilePath" },
    { name = "Wireframe", bundle = "Extras", pathField = "outlineTilePath" },
}

-- Each pack's state, by name: "loaded", "outdated" (another format) or nil (not installed).
local packStates = {}

function addon.LoadPacks()
    local registry = VagrantMapsPacks or {}
    local showBattlegrounds = addon.Settings().battlegrounds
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
                if info.name == "Data" and (showBattlegrounds or not BATTLEGROUND_MAPS[mapID]) then
                    -- A battleground keeps no fog of war: the game's own maps have none there.
                    zone = { battleground = BATTLEGROUND_MAPS[mapID] }
                    zones[mapID] = zone
                end
                if zone then
                    for key, value in pairs(fields) do zone[key] = value end
                    zone[info.pathField] = pack.mediaPath .. "Zone" .. mapID .. "_"
                end
            end
            for instanceID, instance in pairs(pack.dungeons or {}) do instances[instanceID] = instance end
            if info.floorPathField then
                for _, instance in pairs(instances) do
                    for _, floor in ipairs(instance.floors) do
                        floor[info.floorPathField] = pack.mediaPath .. "Floor" .. floor.id .. "_"
                    end
                end
            end
        end
    end
    addon.vagrantMapZones = zones
    addon.dungeonInstances = instances
end

function addon.HasPack(name)
    return packStates[name] == "loaded"
end

function addon.PackState(name)
    return packStates[name]
end

-- A download's state: "loaded" with all its packs loaded, "outdated" with one of another format, else nil.
function addon.BundleState(bundleName)
    local state = "loaded"
    for _, info in ipairs(addon.PACKS) do
        if info.bundle == bundleName then
            if packStates[info.name] == "outdated" then return "outdated" end
            if packStates[info.name] ~= "loaded" then state = nil end
        end
    end
    return state
end

-- The download's link to copy, and a Reload for once it is installed (Popup.lua).
function addon.ShowBundleLink(bundleName)
    local bundle = addon.BUNDLES[bundleName]
    local verb = addon.BundleState(bundleName) == "outdated" and "update" or "get"
    addon.Popup.Show({
        text = "To " .. verb .. " " .. bundle.title .. ":\n"
            .. "• Copy the link (Ctrl+C)\n"
            .. "• Install it\n"
            .. "• Reload",
        copyText = bundle.link,
        buttons = { { text = "Reload", reload = true }, { text = "Close" } },
    })
end

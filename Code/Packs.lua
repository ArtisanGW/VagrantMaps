-- Pictures and zone data ship in packs (addons of their own), so code updates
-- need no re-download. Each Pack.lua registers in VagrantMapsPacks; at login,
-- Data pack makes the zones, the others add fields. A missing pack: no feature.
local _, addon = ...

-- Battleground zone maps: Alterac Valley, Warsong, Arathi, Darkspear Islands.
local BATTLEGROUND_MAPS = { [1459] = true, [1460] = true, [1461] = true, [2524] = true }

-- Pack format this code reads (vagrantmaps_packs.FORMAT_VERSION); others are
-- skipped. This format: default inside looks in Caves, Buildings and Dungeons,
-- the others in the looks packs.
addon.DATA_FORMAT = 2

-- The downloads, each a CurseForge project: Data (needed), Extras, Trees and
-- DungeonLooks (optional; Trees, the colored trees, is its own download:
-- Extras is near the size limit with them).
addon.BUNDLES = {
    Data = { title = "Vagrant Maps Data", link = "https://www.curseforge.com/wow/addons/vagrant-maps-data" },
    Extras = { title = "Vagrant Maps Extras", link = "https://www.curseforge.com/wow/addons/vagrant-maps-extras" },
    Trees = { title = "Vagrant Maps Trees", link = "https://www.curseforge.com/wow/addons/vagrant-maps-trees" },
    DungeonLooks = { title = "Vagrant Maps Dungeon Looks",
        link = "https://www.curseforge.com/wow/addons/vagrant-dungeons-looks" },
}

-- Each pack: its VagrantMapsPacks name (folder VagrantMaps_<name>), download,
-- and the zone (pathField) or floor (floorPathField) field of its pictures
-- path. Data first (the others add to its zones); looks packs after defaults.
addon.PACKS = {
    { name = "Data", bundle = "Data", pathField = "tilePath" },
    { name = "Dungeons", bundle = "Data", floorPathField = "tilePrefix" },
    { name = "Caves", bundle = "Data", pathField = "caveTilePath" },
    { name = "Buildings", bundle = "Data", pathField = "buildingTilePath" },
    { name = "Climb", bundle = "Data", pathField = "climbTilePath" },
    { name = "CaveLooks", bundle = "Extras", pathField = "caveLooksTilePath" },
    { name = "BuildingLooks", bundle = "Extras", pathField = "buildingLooksTilePath" },
    { name = "CityLooks", bundle = "Extras", pathField = "cityLooksTilePath" },
    -- Own download, not in Extras: Extras counts as installed without it.
    { name = "DungeonLooks", bundle = "DungeonLooks", floorPathField = "looksTilePrefix" },
    { name = "Trees", bundle = "Trees", pathField = "treeTilePath" },
    { name = "Wireframe", bundle = "Extras", pathField = "outlineTilePath" },
}

-- Each pack's state: "loaded", "outdated" (another format) or nil (missing).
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
                    -- No fog: the game's maps have none there.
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

-- A download's state: "loaded" (all packs), "outdated" (one of another
-- format), else nil.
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

-- The download a pack comes in: its BUNDLES name.
function addon.PackBundle(packName)
    for _, info in ipairs(addon.PACKS) do
        if info.name == packName then return info.bundle end
    end
end

-- The download's link to copy, and a Reload for once installed (Popup.lua).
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

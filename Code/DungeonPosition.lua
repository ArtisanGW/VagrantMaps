-- Dungeon insides (on hold): addons get no position in an instance (no
-- UnitPosition, no map), so DungeonZone returns nil and the game minimap shows.
-- Kept for a future way to place the player: instance lookup, floor boxes.
local _, addon = ...

-- Yards around a part's box still inside it (standing a little over its floor).
local BOX_MARGIN, BOX_MARGIN_UP = 2, 4
-- The shown floor stays until the player is this far outside its boxes.
local KEEP_YARDS = 6
local state = {}     -- { floor, fix = { x, y, z } } once the spot is known

-- The Dungeons pack's instance the player is in, or nil.
local function CurrentInstance() -- luacheck: ignore 211 (on hold)
    local _, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType == "none" or not addon.dungeonInstances then return nil end
    local instance = addon.dungeonInstances[instanceID]
    return instance and instanceID, instance
end

-- Yards from the spot to the box (0 inside it, with the margins).
local function BoxDistance(box, x, y, z)
    local dx = math.max(box[1] - BOX_MARGIN - x, 0, x - box[4] - BOX_MARGIN)
    local dy = math.max(box[2] - BOX_MARGIN - y, 0, y - box[5] - BOX_MARGIN)
    local dz = math.max(box[3] - BOX_MARGIN - z, 0, z - box[6] - BOX_MARGIN_UP)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function FloorDistance(floor, x, y, z)
    local nearest = math.huge
    for _, box in ipairs(floor.boxes) do nearest = math.min(nearest, BoxDistance(box, x, y, z)) end
    return nearest
end

-- Floor of the smallest box holding the spot, else the nearest. The shown
-- floor stays while the spot is within KEEP_YARDS of it.
local function FloorAt(instance, x, y, z) -- luacheck: ignore 211 (on hold)
    if state.floor and FloorDistance(state.floor, x, y, z) <= KEEP_YARDS then return state.floor end
    local found, foundVolume, nearest, nearestDistance
    for _, floor in ipairs(instance.floors) do
        for _, box in ipairs(floor.boxes) do
            local distance = BoxDistance(box, x, y, z)
            if distance == 0 then
                local volume = (box[4] - box[1]) * (box[5] - box[2]) * math.min(box[6] - box[3], 1000)
                if not found or volume < foundVolume then found, foundVolume = floor, volume end
            elseif not nearest or distance < nearestDistance then
                nearest, nearestDistance = floor, distance
            end
        end
    end
    return found or nearest
end

-- A floor in a look as a Vagrant Map zone (drawn as a zone): the look's tiles
-- (tilePrefix or looksTilePrefix, Packs.lua), flat tiles and surround colour.
local zones = {}
local function FloorZone(floor, look)
    local key = floor.id .. "_" .. look.file
    if zones[key] then return zones[key] end
    local surround = look.surround
    local flatTiles = {}
    for tile in (floor.flat[look.file] or ""):gmatch("%S+") do
        flatTiles[tile] = { surround.red, surround.green, surround.blue, 1 }
    end
    local zone = {
        dungeonFloor = floor, surround = surround, flatTiles = flatTiles,
        tilePath = floor[look.pathField] .. look.file .. "_",
    }
    for _, field in ipairs({ "cellSize", "worldTop", "firstRow", "firstColumn", "width", "height", "tileSize",
        "tileRows", "tileColumns" }) do
        zone[field] = floor[field]
    end
    zones[key] = zone
    return zone
end

-- The player's dungeon floor as a zone in the Dungeon looks' look, and its key
-- (a uiMapID stand-in), or nil: nothing finds that floor now.
function addon.DungeonZone()
    if not (state.floor and state.fix) then return nil end
    local look = addon.ChosenLook(addon.DUNGEON_LOOKS, "dungeonInsideLook")
    local zone = FloorZone(state.floor, look)
    zone.key = "dungeon" .. state.floor.id .. "_" .. look.file
    return zone, zone.key
end

-- The player's spot (world yards, x north, y west) in the dungeon, or nil.
function addon.DungeonPlayerWorld()
    return state.fix and state.fix.x, state.fix and state.fix.y
end

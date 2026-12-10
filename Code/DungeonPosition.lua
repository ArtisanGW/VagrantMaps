-- Dungeon insides (Dungeon insides checkbox, off by default): inside a dungeon or raid of the Dungeons pack, the
-- maps show its floor the player is on, painted (Dungeon looks slider). The game gives addons no position inside
-- an instance (UnitPosition is nil, there is no instance map), but it does give the straight distance to a
-- tracked flight master (TrackingHold.lua), measured in the instance's own coordinates to the master's spot on
-- its continent. So while inside this tracks MASTERS in turn, a few frames each, and finds the player's spot
-- (x, y and height) that fits the last distance to each (least squares, from the spot found last). The floor is
-- the one whose building part holds that spot (the pack's boxes). Until each master gave a distance, or after the
-- player tracked something else, the maps show the game's own minimap.
local _, addon = ...

-- Flight masters far apart and at different heights, so the distances pin the spot down in all three directions
-- (picked offline from the classic TaxiNodes for every instance's parts). Either side can track any of them.
local MASTERS = {
    { id = 6, x = -4821.78, y = -1155.44, z = 502.21 },    -- Ironforge
    { id = 61, x = 2302.39, y = -2524.55, z = 104.4 },     -- Splintertree Post
    { id = 79, x = -6113.82, y = -1142.7, z = -187.63 },   -- Marshal's Refuge
    { id = 31, x = -4491.88, y = -775.89, z = -39.52 },    -- Thalanaar
    { id = 52, x = 6799.24, y = -4742.44, z = 701.5 },     -- Everlook
    { id = 75, x = -6554.93, y = -1100.05, z = 309.57 },   -- Thorium Point
}
-- Frames each master is tracked: the frame it is set, the distance may still be the last master's.
local FRAMES_PER_MASTER = 2
-- A master the game gives no distance to this many frames running is left out until the next round.
local MISSED_FRAMES = 10
-- Yards around a part's box that still count as in it (the player stands on its floor, a little over it).
local BOX_MARGIN, BOX_MARGIN_UP = 2, 4
-- The floor shown keeps the player this far outside its boxes before another takes its place.
local KEEP_YARDS = 6
-- No map asked for the floor this long (both hidden): the tracking goes back.
local UNASKED_SECONDS = 0.5

local state = {}     -- this instance: { instanceID, readings = { [master] = yards }, fix = { x, y, z }, floor }
local tracking       -- { index, frames, missed } while a master is tracked
local refused        -- the instance the player tracked something else in
local lastFrame, lastZone

-- The Dungeons pack's instance the player is in, or nil.
local function CurrentInstance()
    local _, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType == "none" or not addon.dungeonInstances then return nil end
    local instance = addon.dungeonInstances[instanceID]
    return instance and instanceID, instance
end

local owner = {}
function owner.OnRefused()
    refused, tracking = state.instanceID, nil
    state.fix, state.floor = nil, nil
end

local function TrackMaster(index)
    tracking = { index = index, frames = 0, missed = 0 }
    addon.HoldTracking(owner, MASTERS[index].id)
end

local function Release()
    if not tracking then return end
    tracking = nil
    addon.ReleaseTracking(owner)
end

-- The middle of the instance's parts: where the first fix starts from.
local function Middle(instance)
    local x, y, z, count = 0, 0, 0, 0
    for _, floor in ipairs(instance.floors) do
        for _, box in ipairs(floor.boxes) do
            x, y = x + (box[1] + box[4]) / 2, y + (box[2] + box[5]) / 2
            z, count = z + Clamp((box[3] + box[6]) / 2, -1000, 1000), count + 1
        end
    end
    return x / count, y / count, z / count
end

-- Gauss-Newton: the spot whose distances to the masters best fit the readings, from (x, y, z).
local function Solve(x, y, z)
    for _ = 1, 6 do
        local a11, a12, a13, a22, a23, a33, b1, b2, b3 = 1e-6, 0, 0, 1e-6, 0, 1e-6, 0, 0, 0
        for index, yards in pairs(state.readings) do
            local master = MASTERS[index]
            local dx, dy, dz = x - master.x, y - master.y, z - master.z
            local length = math.sqrt(dx * dx + dy * dy + dz * dz)
            local ux, uy, uz = dx / length, dy / length, dz / length
            local miss = length - yards
            a11, a12, a13 = a11 + ux * ux, a12 + ux * uy, a13 + ux * uz
            a22, a23, a33 = a22 + uy * uy, a23 + uy * uz, a33 + uz * uz
            b1, b2, b3 = b1 + ux * miss, b2 + uy * miss, b3 + uz * miss
        end
        -- The 3x3 system by Cramer's rule.
        local det = a11 * (a22 * a33 - a23 * a23) - a12 * (a12 * a33 - a23 * a13) + a13 * (a12 * a23 - a22 * a13)
        if det == 0 then return x, y, z end
        local sx = (b1 * (a22 * a33 - a23 * a23) - a12 * (b2 * a33 - a23 * b3) + a13 * (b2 * a23 - a22 * b3)) / det
        local sy = (a11 * (b2 * a33 - a23 * b3) - b1 * (a12 * a33 - a23 * a13) + a13 * (a12 * b3 - b2 * a13)) / det
        local sz = (a11 * (a22 * b3 - b2 * a23) - a12 * (a12 * b3 - b2 * a13) + b1 * (a12 * a23 - a22 * a13)) / det
        x, y, z = x - sx, y - sy, z - sz
    end
    return x, y, z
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

-- The floor of the smallest box holding the spot; else the nearest. The floor shown stays while the spot is
-- within KEEP_YARDS of it.
local function FloorAt(instance, x, y, z)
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

local function Update(instanceID, instance)
    if instanceID ~= state.instanceID then
        Release()
        state = { instanceID = instanceID, readings = {} }
        if instanceID ~= refused then refused = nil end
    end
    if not instanceID or refused == instanceID then
        Release()
        return
    end
    if not tracking then
        TrackMaster(1)
        return
    end
    tracking.frames = tracking.frames + 1
    if tracking.frames < FRAMES_PER_MASTER then return end
    local yards = addon.HeldDistance(owner)
    if yards then
        state.readings[tracking.index] = yards
    else
        tracking.missed = tracking.missed + 1
        if tracking.missed < MISSED_FRAMES then return end
        state.readings[tracking.index] = nil
    end
    TrackMaster(tracking.index % #MASTERS + 1)
    local count = 0
    for _ in pairs(state.readings) do count = count + 1 end
    if count < 4 then return end
    local fix = state.fix
    local x, y, z
    if fix then x, y, z = Solve(fix.x, fix.y, fix.z) else x, y, z = Solve(Middle(instance)) end
    state.fix = { x = x, y = y, z = z }
    state.floor = FloorAt(instance, x, y, z)
end

-- The floor in a look as a walk map zone (WalkMap.lua draws it as it draws a zone): its look's tiles (from the
-- look's pack: the floor's tilePrefix or looksTilePrefix, Packs.lua), flat tiles in the look's surround color, the
-- surround color around it.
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

-- The dungeon floor the player is on as a walk map zone in the Dungeon looks setting's look, and its key (as a
-- zone's uiMapID for WalkMap.lua's checks), or nil: not in a dungeon of the pack, the setting off, or not known
-- yet. Worked out once a frame, whichever map asks first.
function addon.DungeonZone()
    local now = GetTime()
    if lastFrame == now then return lastZone, lastZone and lastZone.key end
    lastFrame = now
    local settings = addon.Settings()
    local instanceID, instance
    if addon.PaintsAnyMap() and settings.dungeonInsides then instanceID, instance = CurrentInstance() end
    local ok, problem = pcall(Update, instanceID, instance)
    if not ok then geterrorhandler()(problem) end
    local look = addon.ChosenLook(addon.DUNGEON_LOOKS, "dungeonInsideLook")
    lastZone = state.floor and state.fix and FloorZone(state.floor, look) or nil
    if lastZone then lastZone.key = "dungeon" .. state.floor.id .. "_" .. look.file end
    return lastZone, lastZone and lastZone.key
end

-- The player's spot (world yards, x north, y west) in the dungeon, or nil.
function addon.DungeonPlayerWorld()
    return state.fix and state.fix.x, state.fix and state.fix.y
end

local events = CreateFrame("Frame")
events:SetScript("OnUpdate", function()
    if tracking and GetTime() - lastFrame > UNASKED_SECONDS then
        Release()
        state = {}
    end
end)

-- Building floors (off by default): addons get no height (UnitPosition z is 0)
-- but get the distance to the tracked target, so inside we track a far flight
-- master above or below and solve the height (TrackingHold.lua keeps yours).
local _, addon = ...

-- A floor is the player's when at most this far above their feet (a room's
-- height is its floor's 25th percentile: steps and raised parts lie above it).
local FEET_YARDS = 2.5
-- Height range that fits: this far under the lowest room to over the highest.
local BELOW_YARDS, ABOVE_YARDS = 8, 20
-- A master with no distance this many frames running: the next is tried.
local MISSED_FRAMES = 10
-- Unasked this long (maps hidden, or a zone without a Vagrant Map): release.
local UNASKED_SECONDS = 0.5

local held          -- { building, nodes, nodeIndex, frames, missed }
local refused       -- building given up: tracked something else, or all failed
local lastFloor     -- { building, floor } found last, kept between fixes
local lastFrame, lastResult  -- when a map last asked (GetTime), its floor

local function SideNodes(building)
    local faction = UnitFactionGroup("player")
    return building.nodes and building.nodes[faction == "Alliance" and "alliance" or "horde"]
end

-- The holder (TrackingHold.lua): told when the player tracks something else.
local owner = {}
function owner.OnRefused()
    refused, held = held and held.building, nil
end

local function TrackNode(index)
    held.nodeIndex, held.frames, held.missed = index, 0, 0
    addon.HoldTracking(owner, held.nodes[index].id)
end

-- Gives tracking back (leaving the building, setting off, logging out).
local function Release()
    if not held then return end
    held = nil
    addon.ReleaseTracking(owner)
end
addon.ReleaseFlightFloor = Release

-- Player height (world yards) from the master's distance, or nil: of the two
-- answers (above or under the master), the one in the building's range.
local function PlayerHeight(zone, building, column, row)
    local distance = addon.HeldDistance(owner)
    if not distance then return nil end
    local node = held.nodes[held.nodeIndex]
    local worldX = zone.worldTop - (zone.firstRow + row) * zone.cellSize
    local worldY = zone.worldTop - (zone.firstColumn + column) * zone.cellSize
    local rise = distance * distance - ((worldX - node.x) ^ 2 + (worldY - node.y) ^ 2)
    if rise < 0 then return nil end
    rise = math.sqrt(rise)
    local lowest, highest = math.huge, -math.huge
    for _, room in ipairs(building.rooms) do
        lowest, highest = math.min(lowest, room.height), math.max(highest, room.height)
    end
    for _, height in ipairs({ node.z - rise, node.z + rise }) do
        if height >= lowest - BELOW_YARDS and height <= highest + ABOVE_YARDS then return height end
    end
end

-- Floor of the highest room under the player's feet; nil outside every box.
local function FloorAt(building, column, row, height)
    local found
    for _, room in ipairs(building.rooms) do
        if column >= room.left and column <= room.right and row >= room.top and row <= room.bottom
            and room.height <= height + FEET_YARDS and (not found or room.height > found.height) then
            found = room
        end
    end
    return found and found.floor
end

local function Update(zone, building, column, row)
    if held and held.building ~= building then Release() end
    if not (building and #building.rooms > 0 and addon.Settings().buildingFloors) then
        Release()
        if not building then refused, lastFloor = nil, nil end
        return nil
    end
    if lastFloor and lastFloor.building ~= building then lastFloor = nil end
    if refused == building then return nil end
    if not held then
        local nodes = SideNodes(building)
        if not (nodes and nodes[1]) then
            refused = building
            return nil
        end
        held = { building = building, nodes = nodes }
        TrackNode(1)
        return lastFloor and lastFloor.floor
    end
    held.frames = held.frames + 1
    -- The frame the master was set, the distance may still be the last thing's.
    if held.frames < 2 then return lastFloor and lastFloor.floor end
    local height = PlayerHeight(zone, building, column, row)
    if height then
        held.missed = 0
        local floor = FloorAt(building, column, row, height)
        if floor then lastFloor = { building = building, floor = floor } end
    else
        held.missed = held.missed + 1
        if held.missed >= MISSED_FRAMES then
            if held.nodeIndex < #held.nodes then
                TrackNode(held.nodeIndex + 1)
            else
                Release()
                refused = building
            end
        end
    end
    return lastFloor and lastFloor.floor
end

-- Floor to show for the building the player is in (nil building: none; nil
-- result: ground floor), worked out once a frame for whichever map asks first.
function addon.BuildingFloor(zone, building, column, row)
    local now = GetTime()
    if lastFrame ~= now then
        lastFrame = now
        local ok, result = pcall(Update, zone, building, column, row)
        if not ok then
            geterrorhandler()(result)
            result = nil
        end
        lastResult = result
    end
    return lastResult
end

local events = CreateFrame("Frame")
events:SetScript("OnUpdate", function()
    if held and GetTime() - lastFrame > UNASKED_SECONDS then
        Release()
        refused, lastFloor = nil, nil
    end
end)

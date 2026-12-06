-- Building floors (Building floors checkbox, off by default): which floor of a building the player stands on.
-- The game gives addons no height (UnitPosition's z is always 0). It does give the straight distance to what
-- the player tracks (C_Navigation.GetDistance), so inside a building with floors this tracks a flight master
-- of the player's side far above or below (TaxiNodes, chosen offline per building: buildingInsides' nodes),
-- and the height follows from that distance and the flat one to the master. The player's own tracked quest
-- or pin is kept and given back on leaving; the game's on-screen beacon is hidden meanwhile. Tracking
-- something else while inside is the player's choice: the floor goes back to unknown (the ground floor shows)
-- until they leave and come in again.
local _, addon = ...

-- A floor is the player's when its height is at most this far over their feet (a room's height is the 25th
-- percentile of its floor: steps and raised parts lie above it).
local FEET_YARDS = 2.5
-- The height that fits the building: from this far under its lowest room to this far over its highest.
local BELOW_YARDS, ABOVE_YARDS = 8, 20
-- A master the game gives no distance to this many frames running: the next one is tried.
local MISSED_FRAMES = 10
-- No map asked for the floor this long (both hidden, or a zone without a walk map): the tracking goes back.
local UNASKED_SECONDS = 0.5

local held          -- while tracking a master: { building, nodes, nodeIndex, saved, frames, missed }
local refused       -- the building the player tracked something else in (or every master failed)
local lastFloor     -- { building, floor } the floor found last, kept between fixes
local lastFrame, lastResult  -- when a map last asked (GetTime) and the floor it got

local function SideNodes(building)
    local faction = UnitFactionGroup("player")
    return building.nodes and building.nodes[faction == "Alliance" and "alliance" or "horde"]
end

-- What the player tracks, to give it back.
local function SavedTracking()
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    return {
        questID = C_SuperTrack.GetSuperTrackedQuestID(),
        pinType = pinType, pinID = pinID,
        userWaypoint = C_SuperTrack.IsSuperTrackingUserWaypoint and C_SuperTrack.IsSuperTrackingUserWaypoint(),
        vignette = C_SuperTrack.GetSuperTrackedVignette and C_SuperTrack.GetSuperTrackedVignette(),
    }
end

local function Restore(saved)
    C_SuperTrack.ClearSuperTrackedMapPin()
    if saved.questID and saved.questID ~= 0 then
        C_SuperTrack.SetSuperTrackedQuestID(saved.questID)
    elseif saved.pinType then
        C_SuperTrack.SetSuperTrackedMapPin(saved.pinType, saved.pinID)
    elseif saved.userWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    elseif saved.vignette then
        C_SuperTrack.SetSuperTrackedVignette(saved.vignette)
    end
end

local function TrackingOurNode()
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    return held and pinType == Enum.SuperTrackingMapPinType.TaxiNode and pinID == held.nodes[held.nodeIndex].id
end

local function TrackNode(index)
    held.nodeIndex, held.frames, held.missed = index, 0, 0
    C_SuperTrack.SetSuperTrackedMapPin(Enum.SuperTrackingMapPinType.TaxiNode, held.nodes[index].id)
end

-- Gives the player's tracking back (leaving the building, the setting off, logging out).
local function Release()
    if not held then return end
    local saved = held.saved
    held = nil
    local ok, problem = pcall(Restore, saved)
    if not ok then geterrorhandler()(problem) end
end
addon.ReleaseFlightFloor = Release

-- The player's height (world yards) from the tracked master's distance, or nil: two answers, one above
-- the master and one under it; the one in the building's height range.
local function PlayerHeight(zone, building, column, row)
    local distance = C_Navigation.GetDistance()
    if not distance or (issecretvalue and issecretvalue(distance)) or distance <= 0 then return nil end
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

-- The floor of the highest room under the player's feet, or nil when no room's box holds them.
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
        held = { building = building, nodes = nodes, saved = SavedTracking() }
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

-- The floor to show for the building the player is in (building nil: not in one; returns nil: the ground floor
-- picture), once a frame whichever map asks first (the minimap and the zone map both draw it).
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
events:RegisterEvent("SUPER_TRACKING_CHANGED")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGOUT" then
        Release()
    elseif held and not TrackingOurNode() then
        -- The player tracked something else: theirs now, nothing to give back.
        refused, held = held.building, nil
    end
end)
events:SetScript("OnUpdate", function()
    if held and GetTime() - lastFrame > UNASKED_SECONDS then
        Release()
        refused, lastFloor = nil, nil
    end
end)

-- The beacon on the screen would point at the master: see-through while one is held (a post-hook on the
-- game's own alpha update, which runs each frame).
EventUtil.ContinueOnAddOnLoaded("Blizzard_QuestNavigation", function()
    hooksecurefunc(SuperTrackedFrame, "UpdateAlpha", function(frame)
        if held then frame:SetAlpha(0) end
    end)
end)

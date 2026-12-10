-- Holding the player's tracking for a flight master: the game gives addons no height, and inside a dungeon no
-- position at all, but it does give the straight distance to what the player tracks (C_Navigation.GetDistance).
-- Building floors (FlightFloor.lua) and dungeon insides (DungeonPosition.lua) track masters (TaxiNodes) for it.
-- The player's own tracked quest or pin is kept and given back on release; the game's on-screen beacon is hidden
-- meanwhile. Tracking something else while held is the player's choice: the holder is told (owner.OnRefused)
-- and nothing is given back.
local _, addon = ...

local held  -- { owner, nodeID, saved }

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

-- Tracks the flight master nodeID for owner, keeping the player's own tracking the first time.
function addon.HoldTracking(owner, nodeID)
    if not held then held = { saved = SavedTracking() } end
    held.owner, held.nodeID = owner, nodeID
    C_SuperTrack.SetSuperTrackedMapPin(Enum.SuperTrackingMapPinType.TaxiNode, nodeID)
end

-- Gives the player's tracking back, when owner holds it.
function addon.ReleaseTracking(owner)
    if not held or held.owner ~= owner then return end
    local saved = held.saved
    held = nil
    local ok, problem = pcall(Restore, saved)
    if not ok then geterrorhandler()(problem) end
end

local function TrackingHeldNode()
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    return pinType == Enum.SuperTrackingMapPinType.TaxiNode and pinID == held.nodeID
end

-- The straight distance in yards to owner's held master, or nil (another holder took the tracking since, none
-- given, or a secret value).
function addon.HeldDistance(owner)
    if not (held and held.owner == owner and TrackingHeldNode()) then return nil end
    local distance = C_Navigation.GetDistance()
    if not distance or (issecretvalue and issecretvalue(distance)) or distance <= 0 then return nil end
    return distance
end

local events = CreateFrame("Frame")
events:RegisterEvent("SUPER_TRACKING_CHANGED")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent", function(_, event)
    if not held then return end
    if event == "PLAYER_LOGOUT" then
        addon.ReleaseTracking(held.owner)
    elseif not TrackingHeldNode() then
        -- The player tracked something else: theirs now, nothing to give back.
        local owner = held.owner
        held = nil
        owner.OnRefused()
    end
end)

-- The beacon on the screen would point at the master: see-through while one is held (a post-hook on the
-- game's own alpha update, which runs each frame).
EventUtil.ContinueOnAddOnLoaded("Blizzard_QuestNavigation", function()
    hooksecurefunc(SuperTrackedFrame, "UpdateAlpha", function(frame)
        if held then frame:SetAlpha(0) end
    end)
end)

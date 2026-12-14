-- Holds the player's tracking on a flight master: addons get no height, but get
-- the distance to the tracked target (FlightFloor.lua). The player's own comes
-- back on release; retracking while held is their choice (owner.OnRefused).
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

-- Tracks master nodeID for owner, saving the player's own tracking first time.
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

-- Straight distance in yards to owner's held master, or nil (taken by another
-- holder, none given, or a secret value).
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

-- The on-screen beacon would point at the master: see-through while held
-- (a post-hook on the game's own alpha update, run each frame).
EventUtil.ContinueOnAddOnLoaded("Blizzard_QuestNavigation", function()
    hooksecurefunc(SuperTrackedFrame, "UpdateAlpha", function(frame)
        if held then frame:SetAlpha(0) end
    end)
end)

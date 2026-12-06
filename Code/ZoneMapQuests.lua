-- Quests on the zone map (Shift+M), each off by default and turned on from the Zone map page: the game's own
-- world map data providers (Blizzard_SharedMapDataProviders), which the game leaves off the zone map, and ours:
-- - Quests: QuestDataProviderMixin, the quest pins and numbers
-- - Quest areas: QuestBlobDataProviderMixin, the shaded area of the focused quest
-- - Quest givers: QuestGiverDataProviderMixin (QuestGivers.lua, from QuestieDB), the quests you can pick up; the
--   game's QuestOfferDataProviderMixin knows only quest lines, none for most quest givers on forever
-- - Waypoints: WaypointLocationDataProviderMixin (the map pin you set) and SuperTrackWaypointDataProviderMixin
--   (the focused quest's next stop)
-- The zone map has no pin levels for them (they would fall to the default level, under the walk map): each goes
-- in once, at the place the world map gives it (Blizzard_WorldMap.lua, its pinFrameLevelsManager list).
-- The game adds its providers before its maps open; one added to an open map gets the map's OnShow from here,
-- and one removed from an open map its OnHide. Removed, some leave callbacks behind (forever, 2026-12-06: the
-- quest pins' Supertracking.OnChanged, the quest area's highlight callbacks, unregistered under the wrong
-- names), which then run on a provider with no map: those are unregistered here too. The quest area's one
-- permanent pin (acquired in its OnAdded) is released here as well.
local _, addon = ...

-- Each setting and the providers it adds: the game's mixins, or ours (addon.<name>).
local QUEST_LAYERS = {
    { key = "zoneMapQuests", mixins = { "QuestDataProviderMixin" } },
    { key = "zoneMapQuestAreas", mixins = { "QuestBlobDataProviderMixin" } },
    { key = "zoneMapQuestGivers", mixins = { "QuestGiverDataProviderMixin" } },
    { key = "zoneMapWaypoints", mixins = { "WaypointLocationDataProviderMixin", "SuperTrackWaypointDataProviderMixin" } },
}

-- The pin levels the providers use: each above the one named after it, in the world map's order.
local function frameLevels()
    return {
        { "PIN_FRAME_LEVEL_QUEST_BLOB", "PIN_FRAME_LEVEL_FOG_OF_WAR" },
        { "PIN_FRAME_LEVEL_QUEST_OFFER", "PIN_FRAME_LEVEL_VIGNETTE", QuestOfferDataProviderMixin.PIN_LEVEL_RANGE },
        { "PIN_FRAME_LEVEL_QUEST_PING", "PIN_FRAME_LEVEL_QUEST_OFFER" },
        { "PIN_FRAME_LEVEL_ACTIVE_QUEST", "PIN_FRAME_LEVEL_QUEST_PING", C_QuestLog.GetMaxNumQuests() },
        { "PIN_FRAME_LEVEL_SUPER_TRACKED_CONTENT", "PIN_FRAME_LEVEL_ACTIVE_QUEST" },
        { "PIN_FRAME_LEVEL_SUPER_TRACKED_QUEST", "PIN_FRAME_LEVEL_SUPER_TRACKED_CONTENT" },
        { "PIN_FRAME_LEVEL_WAYPOINT_LOCATION", "PIN_FRAME_LEVEL_BATTLEFIELD_FLAG" },
    }
end

-- The callbacks a removed provider may leave: EventRegistry's and the map's own. Unregistering one it doesn't
-- have does nothing.
local LEFTOVER_REGISTRY_EVENTS = { "Supertracking.OnChanged", "SetHighlightedQuestPOI", "ClearHighlightedQuestPOI",
    "MapCanvas.PingQuestID", "MapCanvas.PingWaypointLocation" }
local LEFTOVER_MAP_EVENTS = { "SetHighlightedQuestID", "ClearHighlightedQuestID", "SetFocusedQuestID",
    "ClearFocusedQuestID", "SetBounty", "WaypointLocationToggleUpdate" }

local providers = {}  -- setting key -> its providers, made the first time it is turned on
local levelsAdded = false

local function addFrameLevels(map)
    if levelsAdded then return end
    levelsAdded = true
    local manager = map:GetPinFrameLevelsManager()
    for _, level in ipairs(frameLevels()) do
        if not manager.definitions[level[1]] then manager:InsertFrameLevelAbove(level[1], level[2], level[3]) end
    end
end

-- The Quests, Quest areas, Quest givers and Waypoints settings, and the zone map's first load.
function addon.RefreshZoneMapQuests()
    local map = BattlefieldMapFrame
    if not map or map:IsForbidden() then return end
    local settings = addon.Settings()
    for _, layer in ipairs(QUEST_LAYERS) do
        local added = providers[layer.key]
        if settings[layer.key] and not added then
            addFrameLevels(map)
            added = {}
            for _, mixinName in ipairs(layer.mixins) do
                local provider = CreateFromMixins(addon[mixinName] or _G[mixinName])
                added[#added + 1] = provider
                map:AddDataProvider(provider)
                if map:IsShown() then
                    provider:OnShow()
                    provider:RefreshAllData()
                end
            end
            providers[layer.key] = added
        elseif added and not settings[layer.key] then
            for _, provider in ipairs(added) do
                if map:IsShown() then provider:OnHide() end
                map:RemoveDataProvider(provider)
                for _, event in ipairs(LEFTOVER_REGISTRY_EVENTS) do EventRegistry:UnregisterCallback(event, provider) end
                for _, event in ipairs(LEFTOVER_MAP_EVENTS) do map:UnregisterCallback(event, provider) end
                local leftoverPins = {}
                for pin in map:EnumeratePinsByTemplate("QuestBlobPinTemplate") do
                    if pin.dataProvider == provider then leftoverPins[#leftoverPins + 1] = pin end
                end
                for _, pin in ipairs(leftoverPins) do map:RemovePin(pin) end
            end
            providers[layer.key] = nil
        end
    end
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", addon.RefreshZoneMapQuests)

-- Quest givers on the zone map (its Quest givers option, ZoneMapQuests.lua): a "!" where each quest you can pick
-- up starts, from QuestieDB. The game's own quest offer pins only know quests of a quest line, and forever has
-- none for most quest givers (2026-12-06: none in Durotar, the Barrens, Mulgore or Hillsbrad, on M too); the
-- minimap's "!" blips are the game engine's own, with no API. QuestieDB's devs asked addons to read it through
-- its public API (LibQuestieDB) at run time, never a copy. Without QuestieDB the option shows nothing, and its
-- settings row offers the addon (Settings.lua).
-- Each giver's place: its first spawn point in each area of the game's maps. Which quests are yours to pick up
-- is checked each time the map is drawn: level, race, class, the quests before it, done or in your log. Quests
-- that need a profession, a reputation, a spell or an item are left out (the game knows those, QuestieDB can't
-- say). Low level quests show only while the minimap tracks them (Low Level Quests), faded as the game's are.
local _, addon = ...

local QuestGivers = {}
addon.QuestGivers = QuestGivers

-- The LibQuestieDB API version this file is written for.
local QUESTIEDB_CONTRACT = 5
local PIN_TEMPLATE = "WayfarerMapQuestGiverPinTemplate"
local TRIVIAL_ALPHA = 0.5

local questieDB        -- LibQuestieDB once it agrees to QUESTIEDB_CONTRACT
local giversByMap      -- uiMapID -> list of { name, x, y, questIDs }, built on first use

-- LibQuestieDB, or nil when it isn't there or doesn't agree to QUESTIEDB_CONTRACT.
local function getQuestieDB()
    if not questieDB then
        local library = _G.LibQuestieDB
        if library and library.RequireContract(QUESTIEDB_CONTRACT) then questieDB = library end
    end
    return questieDB
end

function QuestGivers.HasQuestieDB()
    return getQuestieDB() ~= nil
end

-- The Quest givers row's "Get the addon" button (Settings.lua): QuestieDB's link to copy, and a Reload.
function addon.ShowQuestieDBLink()
    addon.Popup.Show({
        text = "To get QuestieDB:\n"
            .. "• Copy the link (Ctrl+C)\n"
            .. "• Install it\n"
            .. "• Reload",
        copyText = "https://www.curseforge.com/wow/addons/questiedb",
        buttons = { { text = "Reload", reload = true }, { text = "Close" } },
    })
end

-- QuestieDB's areaID -> the game's uiMapID (0 is QuestieDB's "don't show"). Its list and the overrides that win
-- over it are kept as Lua source.
local function areaMaps(database)
    local maps = {}
    local zones = database.Support.Get("ZoneDB")
    local lists = zones and zones.private or {}
    for _, listName in ipairs({ "areaIdToUiMapId", "areaIdToUiMapIdOverride" }) do
        local list = lists[listName]
        if type(list) == "string" then list = loadstring(list)() end
        for areaID, uiMapID in pairs(list or {}) do maps[areaID] = uiMapID end
    end
    return maps
end

-- Every quest giver of the player's faction (NPCs friendly to it, and objects), with the quests it starts, by map.
local function buildGivers(database)
    local maps = areaMaps(database)
    local factionLetter = UnitFactionGroup("player") == "Horde" and "H" or "A"
    local giversByKey = {}
    giversByMap = {}
    local function addGiver(key, givers, giverID, questID)
        local spawns = givers.spawns(giverID)
        for areaID, points in pairs(spawns or {}) do
            local uiMapID = maps[areaID]
            if uiMapID and uiMapID > 0 then
                for _, point in ipairs(points) do
                    if point[1] >= 0 and point[2] >= 0 then
                        local placeKey = key .. giverID .. ":" .. uiMapID
                        local giver = giversByKey[placeKey]
                        if not giver then
                            giver = { name = givers.name(giverID), x = point[1] / 100, y = point[2] / 100, questIDs = {} }
                            giversByKey[placeKey] = giver
                            giversByMap[uiMapID] = giversByMap[uiMapID] or {}
                            table.insert(giversByMap[uiMapID], giver)
                        end
                        table.insert(giver.questIDs, questID)
                        break
                    end
                end
            end
        end
    end
    for _, questID in ipairs(database.Quest.GetAllIds()) do
        local startedBy = database.Quest.startedBy(questID)
        if startedBy then
            for _, npcID in ipairs(startedBy[1] or {}) do
                local friendlyTo = database.Npc.friendlyToFaction(npcID)
                if friendlyTo and friendlyTo:find(factionLetter) then addGiver("npc", database.Npc, npcID, questID) end
            end
            for _, objectID in ipairs(startedBy[2] or {}) do addGiver("object", database.Object, objectID, questID) end
        end
    end
end

-- The mask has the bit of this ID (no mask or 0: any). The masks go past 32 bits, so no bit.band.
local function maskAllows(mask, bitValue)
    if not mask or mask == 0 or not bitValue then return true end
    return math.floor(mask / bitValue) % 2 == 1
end

local function isDone(questID) return C_QuestLog.IsQuestFlaggedCompleted(questID) end
local function isTaken(questID) return C_QuestLog.IsOnQuest(questID) or isDone(questID) end

local function anyOf(questIDs, test)
    for _, questID in ipairs(questIDs or {}) do
        if test(questID) then return true end
    end
    return false
end

local function allOf(questIDs, test)
    for _, questID in ipairs(questIDs or {}) do
        if not test(questID) then return false end
    end
    return true
end

-- The quest is the player's to pick up now. Its level is checked by the caller.
local function isAvailable(database, questID, player)
    local quest = database.Quest
    if isTaken(questID) then return false end
    if (quest.requiredLevel(questID) or 0) > player.level then return false end
    local maxLevel = quest.requiredMaxLevel(questID)
    if maxLevel and maxLevel > 0 and player.level > maxLevel then return false end
    if not maskAllows(quest.requiredRaces(questID), player.raceBit) then return false end
    if not maskAllows(quest.requiredClasses(questID), player.classBit) then return false end
    if quest.requiredSkill(questID) or quest.requiredMinRep(questID) or quest.requiredMaxRep(questID)
        or quest.requiredSpell(questID) or quest.requiredSpecialization(questID) or quest.requiredRanks(questID)
        or quest.requiredSourceItems(questID) then
        return false
    end
    if not allOf(quest.preQuestGroup(questID), isDone) then return false end
    local singles = quest.preQuestSingle(questID)
    if singles and singles[1] and not anyOf(singles, isDone) then return false end
    if anyOf(quest.exclusiveTo(questID), isTaken) then return false end
    local endsWith = quest.availableUntilCompleted(questID)
    if endsWith and isDone(endsWith) then return false end
    local startsWith = quest.availableStartingWith(questID)
    if startsWith and not isTaken(startsWith) then return false end
    local disabledBy = quest.disabledByQuest(questID)
    if disabledBy and C_QuestLog.IsOnQuest(disabledBy) then return false end
    return true
end

-- The minimap tracks Low Level Quests (Enum.MinimapTrackingFilter.TrivialQuests).
local function tracksLowLevelQuests()
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local filter = C_Minimap.GetTrackingFilter(index)
        if filter and filter.filterID == Enum.MinimapTrackingFilter.TrivialQuests then
            local info = C_Minimap.GetTrackingInfo(index)
            return info and info.active
        end
    end
    return false
end

-- The givers on the map with a quest the player can pick up: { name, x, y, quests = { { name, trivial } },
-- trivial (every quest low level) }. An empty list without QuestieDB.
function QuestGivers.OnMap(uiMapID)
    local database = getQuestieDB()
    if not database or not uiMapID then return {} end
    if not giversByMap then buildGivers(database) end
    local _, _, raceID = UnitRace("player")
    local _, _, classID = UnitClass("player")
    local player = { level = UnitLevel("player"), raceBit = database.Enum.raceMaskById[raceID],
        classBit = classID and 2 ^ (classID - 1) }
    local trivialBelow = player.level - UnitQuestTrivialLevelRange("player")
    local showTrivial = tracksLowLevelQuests()
    local shown = {}
    for _, giver in ipairs(giversByMap[uiMapID] or {}) do
        local quests, allTrivial = {}, true
        for _, questID in ipairs(giver.questIDs) do
            local trivial = (database.Quest.questLevel(questID) or player.level) <= trivialBelow
            if (showTrivial or not trivial) and isAvailable(database, questID, player) then
                table.insert(quests, { name = database.Quest.name(questID), trivial = trivial })
                allTrivial = allTrivial and trivial
            end
        end
        if quests[1] then
            table.insert(shown, { name = giver.name, x = giver.x, y = giver.y, quests = quests, trivial = allTrivial })
        end
    end
    return shown
end

-- The pin: the game's quest offer "!" (QuestOfferDataProvider.lua's atlas), the giver and its quests on hover.
WayfarerMapQuestGiverPinMixin = CreateFromMixins(MapCanvasPinMixin)

function WayfarerMapQuestGiverPinMixin:OnLoad()
    self:UseFrameLevelType("PIN_FRAME_LEVEL_QUEST_OFFER")
    self:SetScalingLimits(1, 1.0, 1.2)
end

function WayfarerMapQuestGiverPinMixin:OnAcquired(giver)
    self.giver = giver
    self.Icon:SetAtlas("QuestNormal")
    self:SetAlpha(giver.trivial and TRIVIAL_ALPHA or 1)
    self:SetPosition(giver.x, giver.y)
end

function WayfarerMapQuestGiverPinMixin:OnMouseEnter()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.giver.name or "")
    for _, quest in ipairs(self.giver.quests) do
        local color = quest.trivial and GRAY_FONT_COLOR or HIGHLIGHT_FONT_COLOR
        GameTooltip:AddLine(quest.name, color:GetRGB())
    end
    GameTooltip:Show()
end

function WayfarerMapQuestGiverPinMixin:OnMouseLeave()
    GameTooltip:Hide()
end

-- The provider the Quest givers option adds to the zone map (ZoneMapQuests.lua).
local REFRESH_EVENTS = { "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "PLAYER_LEVEL_UP",
    "MINIMAP_UPDATE_TRACKING" }

addon.QuestGiverDataProviderMixin = CreateFromMixins(MapCanvasDataProviderMixin)
local QuestGiverDataProviderMixin = addon.QuestGiverDataProviderMixin

function QuestGiverDataProviderMixin:OnShow()
    for _, event in ipairs(REFRESH_EVENTS) do self:RegisterEvent(event) end
end

function QuestGiverDataProviderMixin:OnHide()
    for _, event in ipairs(REFRESH_EVENTS) do self:UnregisterEvent(event) end
end

function QuestGiverDataProviderMixin:OnEvent()
    self:RefreshAllData()
end

function QuestGiverDataProviderMixin:RemoveAllData()
    self:GetMap():RemoveAllPinsByTemplate(PIN_TEMPLATE)
end

function QuestGiverDataProviderMixin:RefreshAllData()
    self:RemoveAllData()
    local map = self:GetMap()
    for _, giver in ipairs(QuestGivers.OnMap(map:GetMapID())) do map:AcquirePin(PIN_TEMPLATE, giver) end
end

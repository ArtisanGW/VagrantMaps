-- Stand-ins for the game, enough to run the addon outside it: frames that
-- remember what was done to them, the player frame, the player's health,
-- power, money and bags, and values that are secret like the game's.
-- Returns the harness the tests drive. Run from the repo root.
local harness = { frames = {} }

-- A secret number: any compare or math on it is an error, as in the game.
local secretMeta = {}
local function refuse() error("attempt to use a secret number value", 2) end
for _, name in ipairs({ "__lt", "__le", "__eq", "__add", "__sub", "__mul", "__div", "__unm", "__concat" }) do
    secretMeta[name] = refuse
end
function harness.secret(value) return setmetatable({ value = value }, secretMeta) end
issecretvalue = function(value) return getmetatable(value) == secretMeta end

local function newRegion()
    local region = { alpha = 1, shown = true, points = {} }
    function region:SetShown(shown) self.shown = shown end
    function region:Show() self.shown = true end
    function region:Hide() self.shown = false end
    function region:IsShown() return self.shown end
    function region:SetTexture(file, wrapHorizontal, wrapVertical)
        self.texture, self.colorTexture, self.atlas, self.wrap = file, nil, nil, { wrapHorizontal, wrapVertical }
    end
    function region:SetAtlas(atlas) self.atlas, self.texture, self.colorTexture = atlas, nil, nil end
    function region:AddMaskTexture(mask)
        self.masks = rawget(self, "masks") or {}
        self.masks[#self.masks + 1] = mask
    end
    function region:SetRotation(radians) self.rotation = radians end
    function region:SetDrawLayer(layer, subLevel) self.layer, self.subLevel = layer, subLevel end
    function region:SetColorTexture(r, g, b, a) self.texture, self.colorTexture = nil, { r, g, b, a } end
    function region:GetTexture() return rawget(self, "texture") end
    function region:GetStringWidth() return #(rawget(self, "text") or "") * 7 end
    function region:SetInputKey(key) self.inputKey = key end
    function region:SetText(text) self.text = text end
    function region:GetFont() return self.fontPath or "Fonts\\FRIZQT__.TTF", self.fontSize or 12, self.fontFlags or "" end
    function region:SetFont(path, size, flags) self.fontPath, self.fontSize, self.fontFlags = path, size, flags end
    function region:SetPoint(...) self.points[#self.points + 1] = { ... } end
    function region:ClearAllPoints() self.points = {} end
    function region:GetPoint(index)
        local point = self.points[index]
        return point[1], point[2], point[3], point[4], point[5]
    end
    function region:SetWidth(width) self.width = width end
    function region:SetHeight(height) self.height = height end
    function region:SetSize(width, height) self.width, self.height = width, height end
    function region:SetTexCoord(...) self.texCoord = { ... } end
    function region:SetScale(scale) self.scale = scale end
    function region:SetStatusBarColor(r, g, b, a) self.color = { r, g, b, a } end
    function region:SetVertexColor(r, g, b) self.vertexColor = { r, g, b } end
    function region:SetDesaturated(desaturated) self.desaturated = desaturated end
    function region:SetAlpha(alpha) self.alpha = alpha end
    function region:GetAlpha() return self.alpha end
    function region:SetGradient(orientation, startColor, endColor) self.gradient = { orientation, startColor, endColor } end
    return setmetatable(region, { __index = function() return function() end end })
end

local function newFrame(frameType, parent)
    local frame = newRegion()
    frame.frameType, frame.parent, frame.events, frame.textures, frame.fontStrings = frameType, parent, {}, {}, {}
    frame.statusBarTexture = newRegion()
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:RegisterUnitEvent(event) self.events[event] = true end
    function frame:UnregisterEvent(event) self.events[event] = nil end
    function frame:UnregisterAllEvents() self.events = {} end
    frame.scripts, frame.keyboard = {}, false
    function frame:SetScript(scriptName, handler)
        self.scripts[scriptName] = handler
        if scriptName == "OnEvent" then self.onEvent = handler end
    end
    -- Show and Hide run the OnShow and OnHide scripts (and their hooks) when the state changes.
    function frame:Show()
        if not self.shown and self.scripts.OnShow then self.scripts.OnShow(self) end
        self.shown = true
    end
    function frame:Hide()
        if self.shown and self.scripts.OnHide then self.scripts.OnHide(self) end
        self.shown = false
    end
    function frame:SetShown(shown) if shown then self:Show() else self:Hide() end end
    function frame:HookScript(scriptName, hook)
        local original = self.scripts[scriptName]
        self.scripts[scriptName] = function(...)
            if original then original(...) end
            hook(...)
        end
    end
    function frame:GetHeight() return rawget(self, "height") or 0 end
    function frame:GetFrameStrata() return rawget(self, "strata") or "MEDIUM" end
    function frame:GetFontString()
        self.fontString = rawget(self, "fontString") or newRegion()
        return self.fontString
    end
    function frame:SetText(text) self:GetFontString():SetText(text) end
    function frame:GetParent() return self.parent end
    function frame:SetParent(newParent) self.parent = newParent end
    function frame:IsForbidden() return false end
    function frame:SetFrameStrata(strata) self.strata = strata end
    function frame:GetFrameLevel() return 2 end
    function frame:IsShown() return self.shown end
    function frame:IsVisible() return self.shown end
    -- rect: { left, bottom, width, height }, set by a test; nil: not on screen yet.
    function frame:GetRect()
        local rect = rawget(self, "rect")
        if rect then return rect[1], rect[2], rect[3], rect[4] end
    end
    function frame:GetEffectiveScale() return rawget(self, "effectiveScale") or 1 end
    function frame:GetSize() return self.width, self.height end
    function frame:EnableKeyboard(enabled) self.keyboard = enabled end
    function frame:SetPropagateKeyboardInput(propagate) self.propagate = propagate end
    function frame:SetClipsChildren(clips) self.clipsChildren = clips end
    function frame:GetStatusBarTexture() return self.statusBarTexture end
    function frame:CreateTexture(_, layer, _, subLevel)
        local texture = newRegion()
        texture.layer, texture.subLevel = layer, subLevel
        self.textures[#self.textures + 1] = texture
        return texture
    end
    function frame:CreateMaskTexture() return newRegion() end
    function frame:GetWidth() return rawget(self, "width") or 0 end
    function frame:GetLeft() return rawget(self, "left") or 0 end
    function frame:GetTop() return rawget(self, "top") or 0 end
    function frame:EnableMouse(enabled) self.mouse = enabled end
    function frame:IsMouseEnabled() return rawget(self, "mouse") or false end
    function frame:SetMovable(movable) self.movable = movable end
    function frame:RegisterForDrag(...) self.dragButtons = { ... } end
    function frame:StartMoving() self.moving = true end
    function frame:StopMovingOrSizing() self.moving = false end
    function frame:CreateFontString()
        local fontString = newRegion()
        self.fontStrings[#self.fontStrings + 1] = fontString
        return fontString
    end
    function frame:SetMinMaxValues(minimum, maximum) self.minimum, self.maximum = minimum, maximum end
    function frame:SetValue(value) self.value = value end
    function frame:GetValue() return self.value end
    harness.frames[#harness.frames + 1] = frame
    return frame
end
CreateFrame = function(frameType, name, parent)
    local frame = newFrame(frameType, parent)
    if name then _G[name] = frame end
    return frame
end

function harness.fire(event, ...)
    for _, frame in ipairs(harness.frames) do
        if frame.onEvent and frame.events[event] then frame.onEvent(frame, event, ...) end
    end
end

UIParent = newFrame("Frame")
UIParent.width, UIParent.height = 1920, 1200
harness.shift = false
IsShiftKeyDown = function() return harness.shift end
hooksecurefunc = function(object, name, hook)
    local original = object[name]
    object[name] = function(...)
        local results = { original(...) }
        hook(...)
        return unpack(results)
    end
end
PlayerFrame = newFrame("Button", UIParent)

harness.now = 0
GetTime = function() return harness.now end

local inCombat = false
InCombatLockdown = function() return inCombat end
function harness.setCombat(value)
    inCombat = value
    if not value then harness.fire("PLAYER_REGEN_ENABLED") end
end
geterrorhandler = function() return error end

Enum = { PowerType = { Mana = 0, Rage = 1, Energy = 3 }, UIMapType = { Continent = 2, Zone = 3 },
    SuperTrackingMapPinType = { AreaPOI = 0, QuestOffer = 1, TaxiNode = 2, DigSite = 3 },
    Profession = { Cooking = 13 } }

-- What the player tracks (harness.superTrack: { questID, pinType, pinID }), each change firing
-- SUPER_TRACKING_CHANGED; harness.navigationDistance: C_Navigation.GetDistance (yards to it).
harness.superTrack = { questID = 0 }
local function track(state)
    harness.superTrack = state
    harness.fire("SUPER_TRACKING_CHANGED")
end
C_SuperTrack = {
    GetSuperTrackedQuestID = function() return harness.superTrack.questID end,
    GetSuperTrackedMapPin = function() return harness.superTrack.pinType, harness.superTrack.pinID end,
    SetSuperTrackedQuestID = function(questID) track({ questID = questID }) end,
    SetSuperTrackedMapPin = function(pinType, pinID) track({ questID = 0, pinType = pinType, pinID = pinID }) end,
    ClearSuperTrackedMapPin = function()
        if harness.superTrack.pinType then track({ questID = harness.superTrack.questID }) end
    end,
    IsSuperTrackingUserWaypoint = function() return false end,
    GetSuperTrackedVignette = function() return nil end,
}
C_Navigation = { GetDistance = function() return harness.navigationDistance end }
-- harness.instanceID: the dungeon the player is in (GetInstanceInfo's eighth value); nil: not in one.
GetInstanceInfo = function()
    if not harness.instanceID then return "Kalimdor", "none", 0, "", 5, 0, false, 1 end
    return "Ragefire Chasm", "party", 1, "Normal", 5, 0, false, harness.instanceID
end
UnitFactionGroup = function() return harness.faction or "Horde" end
harness.nearCookingFire = false
C_TradeSkillUI = { IsNearProfessionSpellFocus = function(profession)
    return profession == Enum.Profession.Cooking and harness.nearCookingFire
end }
PowerBarColor = { MANA = { r = 0, g = 0, b = 1 }, RAGE = { r = 1, g = 0, b = 0 }, ENERGY = { r = 1, g = 1, b = 0 } }
local powerType, powerToken = Enum.PowerType.Mana, "MANA"
UnitPowerType = function() return powerType, powerToken end
function harness.setPowerType(value, token)
    powerType, powerToken = value, token
    harness.fire("UNIT_DISPLAYPOWER", "player")
end

harness.health, harness.maxHealth = harness.secret(800), harness.secret(1000)
UnitHealth = function() return harness.health end
UnitHealthMax = function() return harness.maxHealth end
harness.power, harness.maxPower = harness.secret(300), harness.secret(500)
harness.mana, harness.maxMana = harness.secret(200), harness.secret(400)
UnitPower = function(_, powerTypeAsked)
    if powerTypeAsked == Enum.PowerType.Mana then return harness.mana end
    return harness.power
end
UnitPowerMax = function(_, powerTypeAsked)
    if powerTypeAsked == Enum.PowerType.Mana then return harness.maxMana end
    return harness.maxPower
end
harness.class = "PRIEST"
UnitClass = function() return harness.class, harness.class end
harness.faction = "Horde"
UnitFactionGroup = function() return harness.faction, harness.faction end

harness.money, harness.freeSlots = 0, 0
GetMoney = function() return harness.money end
C_Container = { CalculateTotalNumberOfFreeBagSlots = function() return harness.freeSlots end }
COPPER_PER_SILVER, COPPER_PER_GOLD = 100, 10000
BreakUpLargeNumbers = function(number)
    local text = tostring(number)
    repeat
        local count
        text, count = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
    until count == 0
    return text
end

SlashCmdList = {}

-- The Vagrant Map: the minimap, the player's map position, and the zone map (Shift+M).
Clamp = function(value, minimum, maximum) return math.min(math.max(value, minimum), maximum) end
Lerp = function(startValue, endValue, amount) return startValue + (endValue - startValue) * amount end
-- harness.indoors: the player is indoors (a cave, a building).
IsIndoors = function() return harness.indoors == true end
GetSubZoneText = function() return harness.subZone or "" end
-- harness.cvars: the game's settings by name (strings).
harness.cvars = {}
GetCVar = function(name) return harness.cvars[name] end
CreateFromMixins = function(...)
    local object = {}
    for _, mixin in ipairs({ ... }) do for key, value in pairs(mixin) do object[key] = value end end
    return object
end
MapCanvasDataProviderMixin = {}
function MapCanvasDataProviderMixin:OnAdded(map) self.owningMap = map end
function MapCanvasDataProviderMixin:GetMap() return self.owningMap end
function MapCanvasDataProviderMixin:RegisterEvent(event)
    self.events = self.events or {}
    self.events[event] = true
end
function MapCanvasDataProviderMixin:UnregisterEvent(event) if self.events then self.events[event] = nil end end
-- harness.explored[mapID]: the discovered areas C_MapExplorationInfo gives (the game's format); nil: none.
C_MapExplorationInfo = { GetExploredMapTextures = function(mapID) return harness.explored and harness.explored[mapID] end }
local addOnLoadedCallbacks = {}
C_AddOns = { IsAddOnLoaded = function() return true end, LoadAddOn = function() end }
EventUtil = { ContinueOnAddOnLoaded = function(name, callback)
    addOnLoadedCallbacks[name] = addOnLoadedCallbacks[name] or {}
    table.insert(addOnLoadedCallbacks[name], callback)
end }
Minimap = newFrame("Frame", UIParent)
Minimap.width, Minimap.height, Minimap.zoom = 140, 140, 0
function Minimap:GetWidth() return self.width end
function Minimap:GetZoom() return self.zoom end
-- harness.groundDrawn: whether the game minimap draws its ground (C_Minimap.SetDrawGroundTextures).
harness.groundDrawn = true
C_Minimap = {
    GetDrawGroundTextures = function() return harness.groundDrawn end,
    SetDrawGroundTextures = function(drawn) harness.groundDrawn = drawn end,
}
-- harness.mapID: the map the player is on; harness.mapPosition: { x, y } on it (0-1).
C_Map = {
    GetBestMapForUnit = function() return harness.mapID end,
    -- harness.mapInfo[mapID]: C_Map.GetMapInfo; harness.mapRects[mapID]: { left, right, top, bottom }
    -- on its continent; harness.mapChildren[mapID]: its child maps. nil: no continent, no neighbours.
    GetMapInfo = function(mapID) return harness.mapInfo and harness.mapInfo[mapID] end,
    GetMapRectOnMap = function(mapID) return unpack(harness.mapRects[mapID]) end,
    GetMapChildrenInfo = function(mapID) return harness.mapChildren[mapID] end,
    GetMapArtLayers = function() return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end,
    GetPlayerMapPosition = function(mapID)
        if mapID ~= harness.mapID or not harness.mapPosition then return nil end
        return { x = harness.mapPosition[1], y = harness.mapPosition[2] }
    end,
    -- The world map each zone map lies on (the game's UiMapAssignment MapID): 1 Kalimdor but the listed ones.
    GetWorldPosFromMapPos = function(mapID) return harness.zoneWorldMaps[mapID] or 1 end,
}
GameFontNormal = newRegion()
CreateVector2D = function(x, y) return { x = x, y = y } end
harness.zoneWorldMaps = { [2521] = 2991, [2665] = 2991 }
for _, easternMapID in ipairs({ 1416, 1417, 1418, 1419, 1420, 1421, 1422, 1423, 1424, 1425, 1426, 1427, 1428, 1429, 1430,
    1431, 1432, 1433, 1434, 1435, 1436, 1437, 1453, 1455, 1458, 2548 }) do
    harness.zoneWorldMaps[easternMapID] = 0
end
-- harness.worldPosition: { x north, y west, z, world map } the player's world position; nil: in a dungeon.
UnitPosition = function()
    if harness.worldPosition then return unpack(harness.worldPosition) end
end
-- harness.facing: the player's facing in radians (0 north, counterclockwise).
harness.facing = 0
GetPlayerFacing = function() return harness.facing end
harness.cursorX, harness.cursorY = 0, 0
GetCursorPosition = function() return harness.cursorX, harness.cursorY end
harness.altDown, harness.mouseButtons = false, {}
-- A secret value on forever: comparing it is an error.
GetUnitSpeed = function() return setmetatable({}, { __lt = function() error("attempt to compare a secret number value") end, __le = function() error("attempt to compare a secret number value") end }) end
IsAltKeyDown = function() return harness.altDown end
IsMouseButtonDown = function(button) return harness.mouseButtons[button] or false end
-- Key bindings: key -> action; SaveBindings counts its calls.
harness.bindings, harness.bindingSaves = {}, 0
GetBindingAction = function(key) return harness.bindings[key] or "" end
GetBindingKey = function(action)
    for key, bound in pairs(harness.bindings) do
        if bound == action then return key end
    end
end
SetBinding = function(key, action) harness.bindings[key] = action end
GetCurrentBindingSet = function() return 2 end
SaveBindings = function() harness.bindingSaves = harness.bindingSaves + 1 end

-- A map frame (the zone map's or the world map's) with a canvas childWidth wide, two zoom levels of its own.
local function newMap(childWidth)
    local map = newFrame("Frame", UIParent)
    map.canvas = newFrame("Frame", map)
    map.canvas.width, map.canvas.height = childWidth, childWidth * 2 / 3
    local scroll = newFrame("ScrollFrame", map)
    scroll.Child = newFrame("Frame", scroll)
    scroll.Child.width = childWidth
    function scroll.Child:GetWidth() return self.width end
    scroll.mapID = harness.mapID
    function scroll:CreateZoomLevels() self.zoomLevels = { { scale = 0.3, layerIndex = 1 }, { scale = 0.42, layerIndex = 1 } } end
    function scroll:ResetZoom() self:InstantPanAndZoom(self.zoomLevels[1].scale, 0.5, 0.5, true) end
    function scroll:OnCanvasSizeChanged()
        self:CreateZoomLevels()
        self:ResetZoom()
    end
    function scroll:GetScaleForMinZoom() return self.zoomLevels[1].scale end
    function scroll:GetScaleForMaxZoom() return self.zoomLevels[#self.zoomLevels].scale end
    function scroll:InstantPanAndZoom(scale, panX, panY)
        self.scale, self.panTarget = scale, { panX, panY }
    end
    function scroll:SetPanTarget(panX, panY) self.panTarget = { panX, panY } end
    function scroll:GetCurrentLayerIndex() return 1 end
    scroll.scrollXExtentsMin, scroll.scrollXExtentsMax, scroll.scrollYExtentsMin, scroll.scrollYExtentsMax = 0, 1, 0, 1
    map.ScrollContainer = scroll
    function map:AddDataProvider(provider)
        self.dataProvider = provider
        provider:OnAdded(self)
    end
    function map:GetCanvas() return self.canvas end
    function map:GetCanvasContainer() return scroll end
    function map:GetPinFrameLevelsManager() return { GetValidFrameLevel = function() return 3 end } end
    function map:GetMapID() return scroll.mapID end
    -- The game's own: a new map redraws every layer.
    function map:SetMapID(mapID)
        if scroll.mapID == mapID then return end
        scroll.mapID = mapID
        self.dataProvider:OnMapChanged()
    end
    function map:GetGlobalAlpha() return 1 end
    function map:GetCanvasScale() return scroll.scale or 1 end
    return map
end

-- Loads the zone map with a canvas childWidth wide, two zoom levels of its own.
function harness.loadZoneMap(childWidth)
    local map = newMap(childWidth)
    local scroll = map.ScrollContainer
    scroll.width = 686  -- a zone map window about a third of the screen wide
    map.BorderFrame = newFrame("Frame", map)
    map.BorderFrame.strata = "HIGH"
    map.BorderFrame.CloseButton = newFrame("Button", map.BorderFrame)
    BattlefieldMapFrame = map
    local tab = newFrame("Button", UIParent)
    tab.dragButtons = { "LeftButton" }
    function tab:RegisterForDrag(...) self.dragButtons = { ... } end
    BattlefieldMapTab = tab
    scroll:OnCanvasSizeChanged()
    for _, callback in ipairs(addOnLoadedCallbacks.Blizzard_BattlefieldMap) do callback() end
    return map
end

-- Loads the world map (M) with a canvas childWidth wide, on the map harness.mapID.
function harness.loadWorldMap(childWidth)
    local map = newMap(childWidth)
    map.ScrollContainer.width = UIParent.width  -- the full-screen map
    WorldMapFrame = map
    map.ScrollContainer:OnCanvasSizeChanged()
    for _, callback in ipairs(addOnLoadedCallbacks.Blizzard_WorldMap) do callback() end
    return map
end

-- The game's Shift+M: opens the zone map, or closes it.
BattlefieldMap_ToggleUI = function() BattlefieldMapFrame:SetShown(not BattlefieldMapFrame:IsShown()) end
GameTooltip = newFrame("Frame", UIParent)
GameTooltip.shown = false

-- Dragging a frame's Edit Mode box: where the game leaves it after the drag.
function harness.drag(frame, point, relativePoint, x, y)
    local box
    for _, candidate in ipairs(harness.frames) do
        if candidate.parent == frame and candidate.scripts.OnDragStart then box = candidate end
    end
    box.scripts.OnDragStart(box)
    frame:ClearAllPoints()
    frame:SetPoint(point, UIParent, relativePoint, x, y)
    box.scripts.OnDragStop(box)
    return box
end

-- The Settings API: every row made in harness.settingsRows, in order ({ kind = "checkbox", "slider", "button" or
-- "header", label, buttonText, onClick, setting, options (a slider's minimum, maximum, step, formatter), tooltip,
-- modifyPredicate }); each page's layout in harness.settingsPages[page name] (its rows: layout:GetInitializers()).
-- A proxy setting keeps its getValue and setValue.
harness.settingsRows = {}
harness.settingsPages = {}
local function newPage(name)
    local layout = { initializers = {} }
    function layout:GetInitializers() return self.initializers end
    function layout:AddInitializer(initializer)
        table.insert(self.initializers, initializer)
        table.insert(harness.settingsRows, initializer)
        return initializer
    end
    harness.settingsPages[name] = layout
    return { name = name, layout = layout, GetID = function() return name end }, layout
end
local function addModifyPredicate(initializer, predicate) initializer.modifyPredicate = predicate end
local function addSettingsRow(kind)
    return function(category, setting, options, tooltip)
        if kind == "checkbox" then options, tooltip = nil, options end
        return category.layout:AddInitializer({ kind = kind, label = setting.label, setting = setting, options = options,
            tooltip = tooltip, AddModifyPredicate = addModifyPredicate })
    end
end
Settings = {
    VarType = { Boolean = "boolean", Number = "number" },
    RegisterVerticalLayoutCategory = newPage,
    RegisterVerticalLayoutSubcategory = function(_, name) return newPage(name) end,
    RegisterInitializer = function() end,
    RegisterAddOnCategory = function() end,
    RegisterAddOnSetting = function(_, variableName, key, variableTable, _, label)
        return { variableName = variableName, key = key, variableTable = variableTable, label = label }
    end,
    RegisterProxySetting = function(_, variableName, _, label, default, getValue, setValue)
        return { variableName = variableName, label = label, default = default, getValue = getValue, setValue = setValue }
    end,
    CreateSliderOptions = function(minimum, maximum, step)
        local options = { minimum = minimum, maximum = maximum, step = step }
        function options:SetLabelFormatter(_, formatter) self.formatter = formatter end
        return options
    end,
    CreateSlider = addSettingsRow("slider"),
    CreateCheckbox = addSettingsRow("checkbox"),
    SetOnValueChangedCallback = function() end,
    OpenToCategory = function() end,
}
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }
function CreateSettingsButtonInitializer(label, buttonText, onClick, tooltip)
    return { kind = "button", label = label, buttonText = buttonText, onClick = onClick, tooltip = tooltip,
        AddModifyPredicate = addModifyPredicate }
end
function CreateSettingsListSectionHeaderInitializer(label) return { kind = "header", label = label } end

-- The data packs (Addons/VagrantMapsData, made by DevTools terrain_map): tests/run_both.sh says where.
harness.DATA_ROOT = os.getenv("VAGRANT_MAPS_DATA") or "../VagrantMapsData"
harness.PACKS = { "Data", "Dungeons", "Caves", "Buildings", "Climb", "CaveLooks", "BuildingLooks", "CityLooks", "DungeonLooks",
    "Wireframe" }

-- Loads a pack's files in its toc's order, as the game does an addon of its own (packName: "Data", ...).
function harness.loadPack(packName)
    local folder = harness.DATA_ROOT .. "/VagrantMaps_" .. packName
    local pack = {}
    for line in io.lines(folder .. "/VagrantMaps_" .. packName .. ".toc") do
        local path = line:match("^([^#%s].-%.lua)%s*$")
        if path then assert(loadfile(folder .. "/" .. path:gsub("\\", "/")))("VagrantMaps_" .. packName, pack) end
    end
end

-- Loads the addon's files in toc order with one shared addon table, then the packs (packNames: the
-- ones installed, every pack by default), then fires the load events.
function harness.load(packNames)
    local addon = {}
    for line in io.lines("VagrantMaps.toc") do
        local path = line:match("^(Code[/\\].-%.lua)%s*$")
        if path then assert(loadfile((path:gsub("\\", "/"))))("VagrantMaps", addon) end
    end
    harness.addon = addon
    harness.fire("ADDON_LOADED", "VagrantMaps")
    for _, packName in ipairs(packNames or harness.PACKS) do harness.loadPack(packName) end
    harness.fire("PLAYER_LOGIN")
    harness.fire("PLAYER_ENTERING_WORLD")
    -- The game's on-screen beacon (Blizzard_QuestNavigation): its alpha set each frame by UpdateAlpha.
    SuperTrackedFrame = newFrame("Frame", UIParent)
    function SuperTrackedFrame:UpdateAlpha() self:SetAlpha(1) end
    for _, callback in ipairs(addOnLoadedCallbacks.Blizzard_QuestNavigation or {}) do callback() end
    return addon
end


return harness

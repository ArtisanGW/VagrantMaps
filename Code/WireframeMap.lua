-- The wireframe map (Wireframe map checkbox, off by default): Diablo style outlines of the walkable
-- ground, hatching inside what blocks the way and the roads, with the same cave, fire and dungeon pins as the
-- minimap, drawn over the game world around the player, north up.
-- Two layers of tiles of their own (Wireframe pack, Packs.lua; DevTools terrain_map/export_vagrantmaps.py
-- draws them): the lines (Zone<uiMapID>_outline_<row>_<column>; outlineTileSize, outlineTileRows,
-- outlineTileColumns, outlineFlatTiles in the zone's Lua), as see-through as Wireframe lines says, over the
-- walkable ground's fill (Zone<uiMapID>_ground_<row>_<column>; ground*), as see-through as Wireframe ground says
-- (none by default). Clicks go through it to the world.
-- A small button on the zone map (Shift+M), left of its close button, switches to it; a Zone map
-- button above it switches back, and Shift+M opening the zone map closes it too. The button shows
-- the letter W; a drag moves it anywhere inside the zone map (wireframeMapButtonX, wireframeMapButtonY: its
-- top left from the map's top left).
-- Zoom: the Wireframe map zoom in / out keys (Key Bindings > AddOns > Vagrant Maps), Alt + mouse wheel by
-- default (bound once at login, only where the game left those keys free). Standing still, Alt +
-- left drag moves around the zone; walking brings it back on you. Only while Alt is held does the
-- wireframe map take the mouse, so plain clicks still reach the world under it.
local _, addon = ...

local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local ARROW_TEXTURE = "Interface\\Minimap\\MinimapArrow"
-- A circle this share of the screen height, wireframeMapYards across (1400 by default: 3x the minimap's
-- farthest view), a little see-through. Each zoom step shows ZOOM_STEP times less or more.
local SCREEN_SHARE = 0.6
local ZOOM_STEP = 1.25
local MIN_YARDS, MAX_YARDS = 350, 2800
local ZOOM_KEYS = {
    VAGRANTMAPS_WIREFRAMEMAP_ZOOMIN = "ALT-MOUSEWHEELUP",
    VAGRANTMAPS_WIREFRAMEMAP_ZOOMOUT = "ALT-MOUSEWHEELDOWN",
}
BINDING_HEADER_VAGRANTMAPS = "Vagrant Maps"
BINDING_NAME_VAGRANTMAPS_WIREFRAMEMAP_ZOOMIN = "Wireframe map zoom in"
BINDING_NAME_VAGRANTMAPS_WIREFRAMEMAP_ZOOMOUT = "Wireframe map zoom out"
local BUTTON_SIZE = 22
local BACK_BUTTON_HEIGHT = 22
addon.WIREFRAME_MAP_ARROW_SIZE_MIN = 16
addon.WIREFRAME_MAP_ARROW_SIZE_MAX = 64

local wireframeMap, zoneMapButton

-- The round view ----------------------------------------------------------

-- The layers, lowest first: name (the tiles' "<name>_" and the zone's <name>Tile* fields) and the setting that
-- says how see-through it is.
local LAYERS = {
    { name = "ground", setting = "wireframeMapGround", sublevel = 0 },
    { name = "outline", setting = "wireframeMapLines", sublevel = 1 },
}

local function ShowLayerTiles(layer, zone)
    for _, tile in ipairs(layer.tiles) do tile:Hide() end
    local alpha = addon.Settings()[layer.setting]
    local rows, columns = zone[layer.name .. "TileRows"], zone[layer.name .. "TileColumns"]
    if alpha <= 0 or not rows then return end
    local index = 0
    for tileRow = 0, rows - 1 do
        for tileColumn = 0, columns - 1 do
            index = index + 1
            local tile = layer.tiles[index]
            if not tile then
                tile = wireframeMap.canvas:CreateTexture(nil, "ARTWORK", nil, layer.sublevel)
                tile:AddMaskTexture(wireframeMap.mask)
                layer.tiles[index] = tile
            end
            addon.ShowTile(tile, zone.outlineTilePath .. layer.name .. "_", tileRow, tileColumn,
                zone[layer.name .. "FlatTiles"])
            tile.tileRow, tile.tileColumn = tileRow, tileColumn
            tile:SetAlpha(alpha)
            tile:Show()
        end
    end
end

-- A new zone, or the Wireframe lines / ground sliders moved (zoneID nil).
local function ShowTiles(zone, zoneID)
    if wireframeMap.zoneID == zoneID then return end
    wireframeMap.zoneID = zoneID
    for _, layer in ipairs(LAYERS) do ShowLayerTiles(layer, zone) end
end

-- Each frame: the outlines around the player. Off our zones (or a zone exported before the
-- outlines were) nothing is drawn; the frame stays shown and notices when we are back.
local function Follow()
    local zone, mapID = addon.CurrentZone()
    local column, row
    if zone and zone.outlineTileSize then column, row = addon.PlayerCell(zone, mapID) end
    if not column then
        wireframeMap.view:Hide()
        return
    end
    ShowTiles(zone, mapID)
    wireframeMap.view:Show()
    local pixelsPerCell = wireframeMap:GetWidth() / (addon.Settings().wireframeMapYards / zone.cellSize)
    -- Walking: the player's spot changed since the last frame (GetUnitSpeed is a secret value on forever).
    local moving = column ~= wireframeMap.lastColumn or row ~= wireframeMap.lastRow
    wireframeMap.lastColumn, wireframeMap.lastRow = column, row
    if moving then wireframeMap.panColumn, wireframeMap.panRow, wireframeMap.panStart = 0, 0, nil end
    local start = wireframeMap.panStart
    if start and not IsMouseButtonDown("LeftButton") then
        wireframeMap.panStart, start = nil, nil
    elseif start then
        local x, y = GetCursorPosition()
        local scale = wireframeMap:GetEffectiveScale()
        wireframeMap.panColumn = start.column - (x / scale - start.x) / pixelsPerCell
        wireframeMap.panRow = start.row + (y / scale - start.y) / pixelsPerCell
    end
    local takesMouse = start ~= nil or (IsAltKeyDown() and not moving)
    if takesMouse ~= wireframeMap:IsMouseEnabled() then wireframeMap:EnableMouse(takesMouse) end
    local panX, panY = wireframeMap.panColumn * pixelsPerCell, wireframeMap.panRow * pixelsPerCell
    local canvas = wireframeMap.canvas
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", wireframeMap, "CENTER", -column * pixelsPerCell - panX, row * pixelsPerCell + panY)
    canvas:SetSize(zone.width * pixelsPerCell, zone.height * pixelsPerCell)
    for _, layer in ipairs(LAYERS) do
        local tileSize = (zone[layer.name .. "TileSize"] or 0) * pixelsPerCell
        for _, tile in ipairs(layer.tiles) do
            if tile:IsShown() then
                tile:ClearAllPoints()
                tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", tile.tileColumn * tileSize, -tile.tileRow * tileSize)
                tile:SetSize(tileSize, tileSize)
            end
        end
    end
    -- The same cave, fire and dungeon pins as the minimap and the zone map, over the outlines.
    addon.PlacePins(wireframeMap.pins, canvas, zone, 0, 0, pixelsPerCell, pixelsPerCell, wireframeMap.mask)
    wireframeMap.arrow:SetPoint("CENTER", wireframeMap, "CENTER", -panX, panY)
    local facing = GetPlayerFacing()
    if facing then wireframeMap.arrow:SetRotation(facing) end
end

local ShowWireframeMap

local function Build()
    wireframeMap = CreateFrame("Frame", nil, UIParent)
    wireframeMap:SetFrameStrata("BACKGROUND")
    local size = UIParent:GetHeight() * SCREEN_SHARE
    wireframeMap:SetSize(size, size)
    wireframeMap:SetPoint("CENTER")
    wireframeMap:EnableMouse(false)
    wireframeMap.panColumn, wireframeMap.panRow = 0, 0
    wireframeMap:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local x, y = GetCursorPosition()
        local scale = self:GetEffectiveScale()
        self.panStart = { x = x / scale, y = y / scale, column = self.panColumn, row = self.panRow }
    end)
    wireframeMap:SetClipsChildren(true)
    wireframeMap:Hide()
    for _, layer in ipairs(LAYERS) do layer.tiles = {} end
    wireframeMap.pins = {}
    wireframeMap.mask = wireframeMap:CreateMaskTexture()
    wireframeMap.mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    wireframeMap.mask:SetAllPoints(wireframeMap)
    wireframeMap.view = CreateFrame("Frame", nil, wireframeMap)
    wireframeMap.view:SetAllPoints(wireframeMap)
    wireframeMap.canvas = CreateFrame("Frame", nil, wireframeMap.view)
    -- Its own frame above the canvas: a child frame draws over its parent's textures.
    local arrowFrame = CreateFrame("Frame", nil, wireframeMap.view)
    arrowFrame:SetAllPoints(wireframeMap)
    arrowFrame:SetFrameLevel(wireframeMap.canvas:GetFrameLevel() + 1)
    wireframeMap.arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    wireframeMap.arrow:SetTexture(ARROW_TEXTURE)
    wireframeMap:SetScript("OnUpdate", Follow)
    -- Outside the round view (it clips its children), right above it: under it, the gamepad UI covers it.
    local backButton = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
    backButton:SetText("Zone map")
    backButton:SetSize(backButton:GetFontString():GetStringWidth() + 24, BACK_BUTTON_HEIGHT)
    backButton:SetScript("OnClick", function() ShowWireframeMap(false) end)
    backButton:SetPoint("BOTTOM", wireframeMap, "TOP", 0, 4)
    backButton:SetFrameStrata("LOW")
    backButton:Hide()
    wireframeMap.backButton = backButton
    wireframeMap:HookScript("OnShow", function() backButton:Show() end)
    wireframeMap:HookScript("OnHide", function() backButton:Hide() end)
end

local function ApplyArrowSize()
    local size = addon.Settings().wireframeMapArrowSize
    wireframeMap.arrow:SetSize(size, size)
end

-- Shows the wireframe map instead of the zone map (true), or the zone map instead of it (false).
-- Remembered, so a /reload brings the wireframe map back.
function ShowWireframeMap(show)
    local settings = addon.Settings()
    settings.wireframeMapOpen = show or nil
    if not wireframeMap then Build() end
    ApplyArrowSize()
    wireframeMap:SetShown(show)
    local zoneMapShown = BattlefieldMapFrame and BattlefieldMapFrame:IsShown() or false
    if show == zoneMapShown then BattlefieldMap_ToggleUI() end
end

-- The Wireframe map zoom keys (Bindings.xml): +1 a step in, -1 a step out, while it is open.
function VagrantMaps_ZoomWireframeMap(steps)
    if not (wireframeMap and wireframeMap:IsShown()) then return end
    local settings = addon.Settings()
    settings.wireframeMapYards = math.max(MIN_YARDS,
        math.min(MAX_YARDS, settings.wireframeMapYards / ZOOM_STEP ^ steps))
end

-- Once: Alt + mouse wheel on the zoom keys, each only if the game has nothing on it and the player
-- has no key on that zoom yet. Rebinding or clearing them in Key Bindings stays.
local function BindDefaultZoomKeys()
    local settings = addon.Settings()
    if settings.wireframeMapZoomKeysBound or InCombatLockdown() then return end
    for action, key in pairs(ZOOM_KEYS) do
        if (GetBindingAction(key) or "") == "" and not GetBindingKey(action) then SetBinding(key, action) end
    end
    SaveBindings(GetCurrentBindingSet())
    settings.wireframeMapZoomKeysBound = true
end
local loginFrame = CreateFrame("Frame")
loginFrame:RegisterEvent("PLAYER_LOGIN")
loginFrame:SetScript("OnEvent", BindDefaultZoomKeys)

-- The button on the zone map ----------------------------------------------

-- Left of the close button until first dragged; then where it was dropped, kept inside the map.
local function PlaceZoneMapButton()
    local settings = addon.Settings()
    zoneMapButton:ClearAllPoints()
    if not settings.wireframeMapButtonX then
        zoneMapButton:SetPoint("RIGHT", BattlefieldMapFrame.BorderFrame.CloseButton, "LEFT", 2, 0)
        return
    end
    local x = math.max(0, math.min(settings.wireframeMapButtonX, BattlefieldMapFrame:GetWidth() - BUTTON_SIZE))
    local y = math.min(0, math.max(settings.wireframeMapButtonY, BUTTON_SIZE - BattlefieldMapFrame:GetHeight()))
    zoneMapButton:SetPoint("TOPLEFT", BattlefieldMapFrame, "TOPLEFT", x, y)
end

-- A small square like the game's own: a gold W on dark, the square highlight, and the pressed
-- look. Above the map's border (its close button's level).
local function BuildZoneMapButton()
    local closeButton = BattlefieldMapFrame.BorderFrame.CloseButton
    zoneMapButton = CreateFrame("Button", nil, BattlefieldMapFrame)
    zoneMapButton:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    zoneMapButton:SetFrameStrata(BattlefieldMapFrame.BorderFrame:GetFrameStrata())
    zoneMapButton:SetFrameLevel(closeButton:GetFrameLevel())
    local background = zoneMapButton:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(zoneMapButton)
    background:SetColorTexture(0, 0, 0, 0.75)
    local letter = zoneMapButton:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    letter:SetPoint("CENTER", zoneMapButton, "CENTER", 1, 0)
    letter:SetText("W")
    zoneMapButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    zoneMapButton:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    zoneMapButton:SetMovable(true)
    zoneMapButton:RegisterForDrag("LeftButton")
    zoneMapButton:SetScript("OnDragStart", function(self)
        self.dragged = true
        self:StartMoving()
    end)
    zoneMapButton:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local settings = addon.Settings()
        settings.wireframeMapButtonX = self:GetLeft() - BattlefieldMapFrame:GetLeft()
        settings.wireframeMapButtonY = self:GetTop() - BattlefieldMapFrame:GetTop()
        PlaceZoneMapButton()
    end)
    -- A drag ends in a click too: that one doesn't open the wireframe map.
    zoneMapButton:SetScript("OnMouseDown", function(self) self.dragged = false end)
    zoneMapButton:SetScript("OnClick", function(self)
        if not self.dragged then ShowWireframeMap(true) end
    end)
    zoneMapButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Wireframe map")
        GameTooltip:Show()
    end)
    zoneMapButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    PlaceZoneMapButton()
end

-- The Wireframe map checkbox, with the Wireframe pack that holds its outlines.
local function WireframeMapOn()
    return addon.Settings().wireframeMap and addon.HasPack("Wireframe")
end

-- The Wireframe map checkbox, its arrow, lines and ground sliders, and at login.
function addon.RefreshWireframeMap()
    local settings = addon.Settings()
    if zoneMapButton then zoneMapButton:SetShown(WireframeMapOn()) end
    if wireframeMap then
        ApplyArrowSize()
        wireframeMap.zoneID = nil
        wireframeMap:SetShown(WireframeMapOn() and settings.wireframeMapOpen or false)
    elseif WireframeMapOn() and settings.wireframeMapOpen then
        ShowWireframeMap(true)
    end
end

-- The zone map loads when first opened (or at login when its setting keeps it open).
EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
    BuildZoneMapButton()
    zoneMapButton:SetShown(WireframeMapOn())
    -- Shift+M (or the game's own toggle) opens the zone map: the wireframe map gives way.
    BattlefieldMapFrame:HookScript("OnShow", function()
        if wireframeMap and wireframeMap:IsShown() then
            addon.Settings().wireframeMapOpen = nil
            wireframeMap:Hide()
        end
    end)
end)

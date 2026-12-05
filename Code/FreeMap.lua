-- The free map (Free map checkbox, off by default): Diablo / Path of Exile style outlines of the
-- walkable ground, the water and the houses, drawn over the game world around the player, north up.
-- The outlines are tiles of their own (Zone<uiMapID>_outline_<row>_<column> in Code/Media/WalkMap,
-- outlineTileSize, outlineTileRows, outlineTileColumns and outlineFlatTiles in the zone's Lua), cut by
-- DevTools terrain_map/export_wayfarermap.py from walkable_mask.py's zone_<uiMapID>_outline.png at half
-- size. Clicks go through it to the world.
-- A small button on the zone map (Shift+M), left of its close button, switches to it; a Zone map
-- button above it switches back, and Shift+M opening the zone map closes it too. The Button icon
-- slider picks the button's picture: a game icon or the letter W.
local _, addon = ...

local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local ARROW_TEXTURE = "Interface\\Minimap\\MinimapArrow"
-- A circle this share of the screen height, this many yards across (3x the minimap's farthest
-- view), a little see-through.
local SCREEN_SHARE = 0.6
local YARDS_ACROSS = 1400
local ALPHA = 0.85
local BUTTON_SIZE = 22
local BACK_BUTTON_HEIGHT = 22
-- The Button icon slider's choices, in its order; the last one is the letter W (no file).
local ICONS = {
    { name = "Far Sight", file = "Interface\\Icons\\Spell_Nature_FarSight" },
    { name = "Pathfinding", file = "Interface\\Icons\\Ability_Hunter_Pathfinding" },
    { name = "Spyglass", file = "Interface\\Icons\\INV_Misc_Spyglass_03" },
    { name = "Eagle Eye", file = "Interface\\Icons\\Ability_Hunter_EagleEye" },
    { name = "Tracking", file = "Interface\\Icons\\Ability_Tracking" },
    { name = "Map", file = "Interface\\Icons\\INV_Misc_Map02" },
    { name = "Old map", file = "Interface\\Icons\\INV_Misc_Map_01" },
    { name = "Mind Vision", file = "Interface\\Icons\\Spell_Holy_MindVision" },
    { name = "Town Watch", file = "Interface\\Icons\\Ability_TownWatch" },
    { name = "Grid", file = "Interface\\Icons\\INV_Misc_PunchCards_Blue" },
    { name = "W" },
}
addon.FREE_MAP_ICONS = ICONS
addon.FREE_MAP_ARROW_SIZE_MIN = 16
addon.FREE_MAP_ARROW_SIZE_MAX = 64

local freeMap, zoneMapButton

-- The round view ----------------------------------------------------------

local function ShowOutlineTiles(zone, zoneID)
    if freeMap.zoneID == zoneID then return end
    freeMap.zoneID = zoneID
    for _, tile in ipairs(freeMap.tiles) do tile:Hide() end
    local index = 0
    for tileRow = 0, zone.outlineTileRows - 1 do
        for tileColumn = 0, zone.outlineTileColumns - 1 do
            index = index + 1
            local tile = freeMap.tiles[index]
            if not tile then
                tile = freeMap.canvas:CreateTexture(nil, "ARTWORK")
                tile:AddMaskTexture(freeMap.mask)
                freeMap.tiles[index] = tile
            end
            addon.ShowTile(tile, zone, tileRow, tileColumn, "outline_", zone.outlineFlatTiles)
            tile.tileRow, tile.tileColumn = tileRow, tileColumn
            tile:Show()
        end
    end
end

-- Each frame: the outlines around the player. Off our zones (or a zone exported before the
-- outlines were) nothing is drawn; the frame stays shown and notices when we are back.
local function Follow()
    local zone, mapID = addon.CurrentZone()
    local column, row
    if zone and zone.outlineTileSize then column, row = addon.PlayerCell(zone, mapID) end
    if not column then
        freeMap.view:Hide()
        return
    end
    ShowOutlineTiles(zone, mapID)
    freeMap.view:Show()
    local pixelsPerCell = freeMap:GetWidth() / (YARDS_ACROSS / zone.cellSize)
    local canvas = freeMap.canvas
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", freeMap, "CENTER", -column * pixelsPerCell, row * pixelsPerCell)
    canvas:SetSize(zone.width * pixelsPerCell, zone.height * pixelsPerCell)
    local tileSize = zone.outlineTileSize * pixelsPerCell
    for _, tile in ipairs(freeMap.tiles) do
        if tile:IsShown() then
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", tile.tileColumn * tileSize, -tile.tileRow * tileSize)
            tile:SetSize(tileSize, tileSize)
        end
    end
    local facing = GetPlayerFacing()
    if facing then freeMap.arrow:SetRotation(facing) end
end

local ShowFreeMap

local function Build()
    freeMap = CreateFrame("Frame", nil, UIParent)
    freeMap:SetFrameStrata("BACKGROUND")
    local size = UIParent:GetHeight() * SCREEN_SHARE
    freeMap:SetSize(size, size)
    freeMap:SetPoint("CENTER")
    freeMap:EnableMouse(false)
    freeMap:SetAlpha(ALPHA)
    freeMap:SetClipsChildren(true)
    freeMap:Hide()
    freeMap.tiles = {}
    freeMap.mask = freeMap:CreateMaskTexture()
    freeMap.mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    freeMap.mask:SetAllPoints(freeMap)
    freeMap.view = CreateFrame("Frame", nil, freeMap)
    freeMap.view:SetAllPoints(freeMap)
    freeMap.canvas = CreateFrame("Frame", nil, freeMap.view)
    -- Its own frame above the canvas: a child frame draws over its parent's textures.
    local arrowFrame = CreateFrame("Frame", nil, freeMap.view)
    arrowFrame:SetAllPoints(freeMap)
    arrowFrame:SetFrameLevel(freeMap.canvas:GetFrameLevel() + 1)
    freeMap.arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    freeMap.arrow:SetTexture(ARROW_TEXTURE)
    freeMap.arrow:SetPoint("CENTER", freeMap, "CENTER")
    freeMap:SetScript("OnUpdate", Follow)
    -- Outside the round view (it clips its children), right above it: under it, the gamepad UI covers it.
    local backButton = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
    backButton:SetText("Zone map")
    backButton:SetSize(backButton:GetFontString():GetStringWidth() + 24, BACK_BUTTON_HEIGHT)
    backButton:SetScript("OnClick", function() ShowFreeMap(false) end)
    backButton:SetPoint("BOTTOM", freeMap, "TOP", 0, 4)
    backButton:SetFrameStrata("LOW")
    backButton:Hide()
    freeMap.backButton = backButton
    freeMap:HookScript("OnShow", function() backButton:Show() end)
    freeMap:HookScript("OnHide", function() backButton:Hide() end)
end

local function ApplyArrowSize()
    local size = addon.Settings().freeMapArrowSize
    freeMap.arrow:SetSize(size, size)
end

-- Shows the free map instead of the zone map (true), or the zone map instead of it (false).
-- Remembered, so a /reload brings the free map back.
function ShowFreeMap(show)
    local settings = addon.Settings()
    settings.freeMapOpen = show or nil
    if not freeMap then Build() end
    ApplyArrowSize()
    freeMap:SetShown(show)
    local zoneMapShown = BattlefieldMapFrame and BattlefieldMapFrame:IsShown() or false
    if show == zoneMapShown then BattlefieldMap_ToggleUI() end
end

-- The button on the zone map ----------------------------------------------

local function ApplyButtonIcon()
    local icon = ICONS[addon.Settings().freeMapIcon] or ICONS[#ICONS]
    zoneMapButton.icon:SetShown(icon.file ~= nil)
    zoneMapButton.letter:SetShown(icon.file == nil)
    if icon.file then zoneMapButton.icon:SetTexture(icon.file) end
end

-- A small square like the game's own: the icon with its edge trimmed (or a gold W on dark), the
-- square highlight, and the pressed look. Above the map's border (its close button's level).
local function BuildZoneMapButton()
    local closeButton = BattlefieldMapFrame.BorderFrame.CloseButton
    zoneMapButton = CreateFrame("Button", nil, BattlefieldMapFrame)
    zoneMapButton:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    zoneMapButton:SetFrameStrata(BattlefieldMapFrame.BorderFrame:GetFrameStrata())
    zoneMapButton:SetFrameLevel(closeButton:GetFrameLevel())
    zoneMapButton:SetPoint("RIGHT", closeButton, "LEFT", 2, 0)
    local background = zoneMapButton:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(zoneMapButton)
    background:SetColorTexture(0, 0, 0, 0.75)
    zoneMapButton.icon = zoneMapButton:CreateTexture(nil, "ARTWORK")
    zoneMapButton.icon:SetAllPoints(zoneMapButton)
    zoneMapButton.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    zoneMapButton.letter = zoneMapButton:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    zoneMapButton.letter:SetPoint("CENTER", zoneMapButton, "CENTER", 1, 0)
    zoneMapButton.letter:SetText("W")
    zoneMapButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    zoneMapButton:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    zoneMapButton:SetScript("OnClick", function() ShowFreeMap(true) end)
    zoneMapButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Free map")
        GameTooltip:Show()
    end)
    zoneMapButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    ApplyButtonIcon()
end

-- The Free map checkbox, Button icon and Free map arrow sliders, and at login.
function addon.RefreshFreeMap()
    local settings = addon.Settings()
    if zoneMapButton then
        zoneMapButton:SetShown(settings.freeMap)
        ApplyButtonIcon()
    end
    if freeMap then
        ApplyArrowSize()
        freeMap:SetShown(settings.freeMap and settings.freeMapOpen or false)
    elseif settings.freeMap and settings.freeMapOpen then
        ShowFreeMap(true)
    end
end

-- The zone map loads when first opened (or at login when its setting keeps it open).
EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
    BuildZoneMapButton()
    zoneMapButton:SetShown(addon.Settings().freeMap)
    -- Shift+M (or the game's own toggle) opens the zone map: the free map gives way.
    BattlefieldMapFrame:HookScript("OnShow", function()
        if freeMap and freeMap:IsShown() then
            addon.Settings().freeMapOpen = nil
            freeMap:Hide()
        end
    end)
end)

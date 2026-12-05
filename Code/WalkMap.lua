-- The walk map (Walk map checkbox, off by default): a hand-drawn map of the
-- walkable ground over the game minimap, a picture made offline from the
-- terrain (DevTools terrain_map, Code/WalkMap/Zone<uiMapID>.lua + Code/Media/WalkMap),
-- centered on the player at the minimap's zoom, with a round mask and an own
-- player arrow on top. North stays up (a rotating minimap is not followed). It
-- covers the game minimap's own blips (gathering nodes, group members, quest spots).
-- Off our zones it draws nothing and the game minimap shows.
-- The game zone map (Shift+M, Blizzard_BattlefieldMap) gets the whole picture
-- too: a layer of its own on the map canvas, below the player and group dots.
-- On our zones it opens on the player, zoomed out a set number of times from
-- the minimap (yards per screen pixel; the Zone map zoom out slider, 2-7x),
-- and pans after the player as they move (a drag looks around until then).
-- Fog of war (Whole map checkbox off, its default): as on the game map, only
-- the parts the character discovered show the picture; the rest is painted fog,
-- the zone's own and the neighbouring zones' alike. The game says what was
-- discovered (C_MapExplorationInfo, the pieces of art its own maps draw there);
-- each piece masks a copy of the picture over the fog. Where no zone map can
-- ever be discovered (the open sea) there is no fog. The minimap has no fog,
-- as in the game.
-- Dungeon and raid entrances get pins on both maps (Dungeon pins checkbox): the
-- painted marks, drawn over the picture instead of painted into it. Campfires,
-- bonfires, pyres and ground braziers too (Campfires checkbox, off by default),
-- and cave mouths, each turned the way its cave opens (Cave size slider).
-- Climb paths (Climb paths checkbox, minimap only): thin brown lines up the
-- mountains, tiles of their own over the picture's, faded by the Climb path
-- opacity slider.
local _, addon = ...

local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local ARROW_TEXTURE = "Interface\\Minimap\\MinimapArrow"
local ARROW_SIZE = 24
local BACKGROUND = { red = 0.16, green = 0.20, blue = 0.19 }
-- Paper grain is a tiled texture laid over the map (not baked into the tiles). The Map grain slider
-- picks none or one of GRAIN_STRENGTHS, each its own texture (GRAIN_TEXTURES) with the strength baked in
-- (DevTools terrain_map/make_grain.py): black with the shade in its alpha, drawn with the normal
-- blend, so it darkens the map under it. Not "MOD": MOD ignores alpha, so the round minimap mask
-- could not cut it and the grain showed square. GRAIN_TILE_PIXELS is how many canvas pixels one
-- grain tile spans (map-fixed).
local GRAIN_STRENGTHS = { 20, 50, 70 }
local GRAIN_TEXTURES = {
    [20] = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\grain_shade_20.png",
    [50] = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\grain_shade_50.png",
    [70] = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\grain_shade_70.png",
}
addon.GRAIN_STRENGTHS = GRAIN_STRENGTHS
local GRAIN_TILE_PIXELS = 170
-- The painted fog over the undiscovered parts of the zone map (Art/Tools/fog/export_fog.py), bottom to
-- top: the zone's ground colour, blurred to one wash (FOG_FOLDER Zone<id>_color.png, stretched over the
-- map); a watercolour wash (wash.png, stretched over the map's width); smaller washes (detail.png,
-- seamless, FOG_DETAIL_PIXELS canvas pixels a tile, map-fixed). All three are masked by
-- Zone<id>_explorable.png: where any zone map can be discovered (no fog on the open sea).
local FOG_FOLDER = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Fog\\"
local FOG_DETAIL_PIXELS = 590
-- The pin pictures (DevTools terrain_map/export_wayfarermap.py): the mark in the middle half of the
-- picture, its shadow around it. PIN_CELLS: the picture's width in cells, twice the mark's.
-- FIRE_PIN_YARDS: the fire picture's width in yards, twice the flame's height.
local PIN_TEXTURES = {
    dungeon = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\dungeon.png",
    raid = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\raid.png",
    fire = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\fire.png",
    cave = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\cave.png",
}
local PIN_CELLS = { dungeon = 92, raid = 120 }
local FIRE_PIN_YARDS = 32
-- The cave pin's width in yards at 100% (painted_caves.CAVE_SIZE 42 px at 5 px a 4.17-yard cell).
local CAVE_PIN_YARDS = 35
-- The zone map stops at 4 wheel steps (about 1.4x); ours goes on, each step
-- 1.5x, up to 10x the whole-zone view: close to the minimap's yards per pixel.
local ZONE_MAP_ZOOM_STEP = 1.5
local ZONE_MAP_MAX_ZOOM = 10
-- Yards across the outdoor minimap at each zoom level (0 = farthest).
local MINIMAP_YARDS = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 }
addon.ZONE_MAP_ZOOM_OUT_MIN = 2
addon.ZONE_MAP_ZOOM_OUT_MAX = 7

local overlay, view, canvas, arrow, grainMinimap
local tiles = {}
local climbTiles = {}
local minimapPins = {}
local shownZoneID
local zoneMapProvider

local function Zones()
    return addon.walkMapZones or {}
end

-- Tile the grain texture of the strength the Map grain slider picks over a map canvas; hidden at none.
local function ApplyGrain(grain, mapCanvas)
    local strength = GRAIN_STRENGTHS[addon.Settings().walkMapGrainStep]
    grain:SetShown(strength ~= nil)
    if not strength then return end
    if grain.strength ~= strength then
        grain:SetTexture(GRAIN_TEXTURES[strength], "REPEAT", "REPEAT")
        grain.strength = strength
    end
    grain:SetAllPoints(mapCanvas)
    local repeats = mapCanvas:GetWidth() / GRAIN_TILE_PIXELS
    grain:SetTexCoord(0, repeats, 0, repeats)
end

-- The player's spot on the zone picture, in cells from its top left corner.
local function PlayerCell(zone, mapID)
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then return nil end
    local region = zone.region
    local worldX = region.maxX - position.y * (region.maxX - region.minX)
    local worldY = region.maxY - position.x * (region.maxY - region.minY)
    local column = (zone.worldTop - worldY) / zone.cellSize - zone.firstColumn
    local row = (zone.worldTop - worldX) / zone.cellSize - zone.firstRow
    return column, row
end

local function MinimapYards()
    -- The game's own minimap view radius, when the client has it (forever does),
    -- matches every zoom level exactly; MINIMAP_YARDS is only the fallback.
    local radius = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
    if radius and radius > 0 then return radius * 2 end
    return MINIMAP_YARDS[Minimap:GetZoom()] or MINIMAP_YARDS[0]
end

local function MinimapYardsPerScreenPixel()
    return MinimapYards() / (Minimap:GetWidth() * Minimap:GetEffectiveScale())
end

local function CurrentZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    while mapID do
        if Zones()[mapID] then return Zones()[mapID], mapID end
        local info = C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID ~= 0 and info.parentMapID or nil
    end
end

-- A tile of one flat color (open sea, empty backdrop) is not shipped: its color is drawn instead.
-- layerName: "" for the painted picture, "outline_" for the free map's outlines (FreeMap.lua);
-- flatTiles: that layer's flat tiles from the zone's Lua.
local function ShowTile(tile, zone, tileRow, tileColumn, layerName, flatTiles)
    local key = tileRow .. "_" .. tileColumn
    local color = flatTiles and flatTiles[key]
    if color then
        tile:SetColorTexture(color[1], color[2], color[3], color[4])
    else
        tile:SetTexture(zone.tilePath .. layerName .. key)
    end
end

-- Where the picture's top left corner lies on the zone map (0-1), and the size of one cell there.
local function PictureOnMap(zone)
    local region = zone.region
    local mapWidthYards, mapHeightYards = region.maxY - region.minY, region.maxX - region.minX
    local left = (region.maxY - (zone.worldTop - zone.firstColumn * zone.cellSize)) / mapWidthYards
    local top = (region.maxX - (zone.worldTop - zone.firstRow * zone.cellSize)) / mapHeightYards
    return left, top, zone.cellSize / mapWidthYards, zone.cellSize / mapHeightYards
end

-- The zone's pins on a map (caves, Campfires, Dungeon pins): one texture per spot from the pins list
-- (made as needed), centered on its spot: the picture's top left at (left, top) px, a cell
-- pixelsPerColumn wide and pixelsPerRow high (the zone map stretches the picture to its shape). mask:
-- the minimap's round mask, or nil. Caves and fires go first, so a dungeon pin covers them at its door.
local function PlacePins(pins, parent, zone, left, top, pixelsPerColumn, pixelsPerRow, mask)
    local settings = addon.Settings()
    local spots = {}
    local caveCells = CAVE_PIN_YARDS * settings.caveSize / zone.cellSize
    for _, cave in ipairs(zone.caves or {}) do
        spots[#spots + 1] = { row = cave.row, column = cave.column, texture = PIN_TEXTURES.cave, cells = caveCells,
            angle = math.rad(cave.angle) }
    end
    if settings.firePins then
        local fireCells = FIRE_PIN_YARDS / zone.cellSize
        for _, fire in ipairs(zone.fires or {}) do
            spots[#spots + 1] = { row = fire.row, column = fire.column, texture = PIN_TEXTURES.fire, cells = fireCells }
        end
    end
    if settings.dungeonPins then
        for _, entrance in ipairs(zone.dungeons or {}) do
            spots[#spots + 1] = { row = entrance.row, column = entrance.column,
                texture = PIN_TEXTURES[entrance.kind], cells = PIN_CELLS[entrance.kind] }
        end
    end
    for index, spot in ipairs(spots) do
        local pin = pins[index]
        if not pin then
            pin = parent:CreateTexture(nil, "ARTWORK", nil, 2)
            if mask then pin:AddMaskTexture(mask) end
            pins[index] = pin
        end
        pin:SetTexture(spot.texture)
        pin:SetRotation(spot.angle or 0)
        local size = spot.cells * pixelsPerColumn
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", parent, "TOPLEFT", left + spot.column * pixelsPerColumn,
            -(top + spot.row * pixelsPerRow))
        pin:SetSize(size, size)
        pin:Show()
    end
    for index = #spots + 1, #pins do pins[index]:Hide() end
end

-- Shared with the free map (FreeMap.lua).
addon.PlayerCell = PlayerCell
addon.CurrentZone = CurrentZone
addon.ShowTile = ShowTile

-- Minimap ------------------------------------------------------------------

local function ShowZoneTiles(zone, zoneID)
    if shownZoneID == zoneID then return end
    shownZoneID = zoneID
    for _, tile in ipairs(tiles) do tile:Hide() end
    local index = 0
    for tileRow = 0, zone.tileRows - 1 do
        for tileColumn = 0, zone.tileColumns - 1 do
            index = index + 1
            local tile = tiles[index]
            if not tile then
                tile = canvas:CreateTexture(nil, "ARTWORK")
                tile:AddMaskTexture(overlay.mask)
                tiles[index] = tile
            end
            ShowTile(tile, zone, tileRow, tileColumn, "", zone.flatTiles)
            tile.tileRow, tile.tileColumn = tileRow, tileColumn
            tile:Show()
        end
    end
    -- The climb path tiles: only where a line runs, over the picture tile of the same key.
    for _, climbTile in ipairs(climbTiles) do climbTile:Hide() end
    if not addon.Settings().climbPaths then return end
    index = 0
    for tileRow = 0, zone.tileRows - 1 do
        for tileColumn = 0, zone.tileColumns - 1 do
            local key = tileRow .. "_" .. tileColumn
            if zone.climbTiles and zone.climbTiles[key] then
                index = index + 1
                local climbTile = climbTiles[index]
                if not climbTile then
                    climbTile = canvas:CreateTexture(nil, "ARTWORK", nil, 1)
                    climbTile:AddMaskTexture(overlay.mask)
                    climbTiles[index] = climbTile
                end
                climbTile:SetTexture(zone.tilePath .. "climb_" .. key)
                climbTile:SetAlpha(addon.Settings().climbPathsOpacity)
                climbTile.tileRow, climbTile.tileColumn = tileRow, tileColumn
                climbTile:Show()
            end
        end
    end
end

local function Follow()
    local zone, mapID = CurrentZone()
    local column, row
    if zone then column, row = PlayerCell(zone, mapID) end
    if not column then
        view:Hide()
        return
    end
    ShowZoneTiles(zone, mapID)
    view:Show()
    local pixelsPerCell = overlay:GetWidth() / (MinimapYards() / zone.cellSize)
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", overlay, "CENTER", -column * pixelsPerCell, row * pixelsPerCell)
    canvas:SetSize(zone.width * pixelsPerCell, zone.height * pixelsPerCell)
    local tileSize = zone.tileSize * pixelsPerCell
    for _, tileList in ipairs({ tiles, climbTiles }) do
        for _, tile in ipairs(tileList) do
            if tile:IsShown() then
                tile:ClearAllPoints()
                tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", tile.tileColumn * tileSize, -tile.tileRow * tileSize)
                tile:SetSize(tileSize, tileSize)
            end
        end
    end
    PlacePins(minimapPins, canvas, zone, 0, 0, pixelsPerCell, pixelsPerCell, overlay.mask)
    ApplyGrain(grainMinimap, canvas)
    local facing = GetPlayerFacing()
    if facing then arrow:SetRotation(facing) end
end

local function Build()
    overlay = CreateFrame("Frame", nil, Minimap)
    overlay:SetAllPoints(Minimap)
    overlay:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    overlay:SetClipsChildren(true)
    overlay.mask = overlay:CreateMaskTexture()
    overlay.mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    overlay.mask:SetAllPoints(overlay)
    -- Everything drawn: hidden off our zones so the game minimap shows. The
    -- overlay itself stays shown, its OnUpdate notices when we are back.
    view = CreateFrame("Frame", nil, overlay)
    view:SetAllPoints(overlay)
    local background = view:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(view)
    background:SetColorTexture(BACKGROUND.red, BACKGROUND.green, BACKGROUND.blue)
    background:AddMaskTexture(overlay.mask)
    canvas = CreateFrame("Frame", nil, view)
    -- Grain over the map tiles, inside the round mask, darkening what is under it.
    grainMinimap = canvas:CreateTexture(nil, "OVERLAY")
    grainMinimap:AddMaskTexture(overlay.mask)
    -- Its own frame above the canvas: a child frame draws over its parent's textures.
    local arrowFrame = CreateFrame("Frame", nil, view)
    arrowFrame:SetAllPoints(overlay)
    arrowFrame:SetFrameLevel(canvas:GetFrameLevel() + 1)
    arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetSize(ARROW_SIZE, ARROW_SIZE)
    arrow:SetPoint("CENTER", overlay, "CENTER")
    overlay:SetScript("OnUpdate", Follow)
end

local function ShowOnMinimap()
    if not (addon.Settings().walkMap and addon.Settings().walkMapOnMinimap) then
        if overlay then overlay:Hide() end
        return
    end
    if not overlay then Build() end
    overlay:Show()
    shownZoneID = nil  -- a setting changed: the tiles are shown again (Climb paths, its opacity)
    Follow()
end

-- Zone map (Shift+M) -------------------------------------------------------

-- A data provider: the map's own way to add a layer. It draws in the fog of
-- war level, which this map doesn't use: above the map art and the explored
-- areas, below every dot.
zoneMapProvider = CreateFromMixins(MapCanvasDataProviderMixin)

function zoneMapProvider:OnAdded(map)
    MapCanvasDataProviderMixin.OnAdded(self, map)
    local mapCanvas = map:GetCanvas()
    self.layer = CreateFrame("Frame", nil, mapCanvas)
    self.layer:SetAllPoints(mapCanvas)
    self.layer:SetFrameLevel(map:GetPinFrameLevelsManager():GetValidFrameLevel("PIN_FRAME_LEVEL_FOG_OF_WAR"))
    self.layer:SetClipsChildren(true)
    -- Hidden until RefreshAllData finds one of our zones: no following before the map is set.
    self.layer:Hide()
    self.layer:SetScript("OnUpdate", function() self:FollowPlayer() end)
    local background = self.layer:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(self.layer)
    background:SetColorTexture(BACKGROUND.red, BACKGROUND.green, BACKGROUND.blue)
    -- The fog, over the whole picture (BORDER: above the tiles, below the discovered copies).
    self.explorableMask = self.layer:CreateMaskTexture()
    self.explorableMask:SetAllPoints(self.layer)
    self.fogColor = self.layer:CreateTexture(nil, "BORDER", nil, 0)
    self.fogWash = self.layer:CreateTexture(nil, "BORDER", nil, 1)
    self.fogWash:SetTexture(FOG_FOLDER .. "wash.png")
    self.fogDetail = self.layer:CreateTexture(nil, "BORDER", nil, 2)
    self.fogDetail:SetTexture(FOG_FOLDER .. "detail.png", "REPEAT", "REPEAT")
    self.fogTextures = { self.fogColor, self.fogWash, self.fogDetail }
    for _, texture in ipairs(self.fogTextures) do
        texture:SetAllPoints(self.layer)
        texture:AddMaskTexture(self.explorableMask)
    end
    self.tiles = {}
    -- One per piece of discovered art: its mask, and the copies of our tiles under it.
    self.exploredPieces = {}
    self.pins = {}
    self.grain = self.layer:CreateTexture(nil, "OVERLAY")
end

-- A new area discovered while the zone map is open.
function zoneMapProvider:OnShow()
    self:RegisterEvent("MAP_EXPLORATION_UPDATED")
    self:ApplyDefaultZoom()
end

function zoneMapProvider:OnHide()
    self:UnregisterEvent("MAP_EXPLORATION_UPDATED")
end

function zoneMapProvider:OnEvent(event)
    if event == "MAP_EXPLORATION_UPDATED" then self:RefreshAllData() end
end

-- One of our tiles on the zone map: its file (or flat color) at its place, in canvas pixels.
local function PlaceZoneMapTile(tile, zone, place, layer, tileWidth, tileHeight)
    ShowTile(tile, zone, place.row, place.column, "", zone.flatTiles)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer, "TOPLEFT", place.left, -place.top)
    tile:SetSize(tileWidth, tileHeight)
    tile:Show()
end

-- The smallest file side (a power of two, 16 at least) that holds a piece this many pixels long:
-- the game's art pieces are stored in such files, the rest of the file left empty.
local function FileSide(pixels)
    local side = 16
    while side < pixels do side = side * 2 end
    return side
end

-- The continent a zone map is on (its rectangle there places the neighbours' pieces); nil if none.
local function ContinentOf(mapID)
    local info = C_Map.GetMapInfo(mapID)
    while info and info.mapType ~= Enum.UIMapType.Continent do
        info = info.parentMapID and C_Map.GetMapInfo(info.parentMapID)
    end
    return info and info.mapID
end

-- The zone maps whose rectangle overlaps this one's, this one first: each with its rectangle on this
-- map (0-1, may run past it). Their discovered parts are drawn here too.
local function OverlappingMaps(mapID)
    local found = { { mapID = mapID, left = 0, right = 1, top = 0, bottom = 1 } }
    local continentID = ContinentOf(mapID)
    local left, right, top, bottom
    if continentID then left, right, top, bottom = C_Map.GetMapRectOnMap(mapID, continentID) end
    if left and right > left and bottom > top then
        for _, child in ipairs(C_Map.GetMapChildrenInfo(continentID, Enum.UIMapType.Zone) or {}) do
            local otherLeft, otherRight, otherTop, otherBottom = C_Map.GetMapRectOnMap(child.mapID, continentID)
            if child.mapID ~= mapID and otherLeft and otherLeft < right and left < otherRight
                and otherTop < bottom and top < otherBottom then
                local width, height = right - left, bottom - top
                found[#found + 1] = { mapID = child.mapID,
                    left = (otherLeft - left) / width, right = (otherRight - left) / width,
                    top = (otherTop - top) / height, bottom = (otherBottom - top) / height }
            end
        end
    end
    return found
end

-- The discovered parts of the map and of its neighbours, as the game's own maps draw them
-- (MapExplorationDataProvider): each explored area is art cut in tiles of the map art layer's tile
-- size; one entry per tile, in this map's canvas pixels. Areas shown only under the mouse are left out.
local function ExploredPieces(map)
    local pieces = {}
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    for _, other in ipairs(OverlappingMaps(map:GetMapID())) do
        local explored = C_MapExplorationInfo.GetExploredMapTextures(other.mapID)
        local layers = C_Map.GetMapArtLayers(other.mapID)
        local layerIndex = other.mapID == map:GetMapID() and map:GetCanvasContainer():GetCurrentLayerIndex() or 1
        local layer = explored and layers and layers[layerIndex]
        if layer then
            -- The other map's art pixels in this map's canvas pixels.
            local scaleX = (other.right - other.left) * mapWidth / layer.layerWidth
            local scaleY = (other.bottom - other.top) * mapHeight / layer.layerHeight
            local shiftX, shiftY = other.left * mapWidth, other.top * mapHeight
            for _, area in ipairs(explored) do
                if not area.isShownByMouseOver then
                    local columns = math.ceil(area.textureWidth / layer.tileWidth)
                    local rows = math.ceil(area.textureHeight / layer.tileHeight)
                    for row = 1, rows do
                        for column = 1, columns do
                            local left = area.offsetX + layer.tileWidth * (column - 1)
                            local top = area.offsetY + layer.tileHeight * (row - 1)
                            local width = math.min(layer.tileWidth, area.textureWidth - layer.tileWidth * (column - 1))
                            local height = math.min(layer.tileHeight, area.textureHeight - layer.tileHeight * (row - 1))
                            pieces[#pieces + 1] = { file = area.fileDataIDs[(row - 1) * columns + column],
                                left = shiftX + left * scaleX, top = shiftY + top * scaleY,
                                width = width * scaleX, height = height * scaleY,
                                fileWidth = FileSide(width) * scaleX, fileHeight = FileSide(height) * scaleY }
                        end
                    end
                end
            end
        end
    end
    return pieces
end

-- Fog of war: for each discovered piece, its art as a mask over copies of the tiles it touches.
function zoneMapProvider:ShowExplored(zone, places, tileWidth, tileHeight)
    local index = 0
    for _, piece in ipairs(ExploredPieces(self:GetMap())) do
        local touched = {}
        for _, place in ipairs(places) do
            if place.left < piece.left + piece.width and piece.left < place.left + tileWidth
                and place.top < piece.top + piece.height and piece.top < place.top + tileHeight then
                touched[#touched + 1] = place
            end
        end
        -- A piece past the picture (far in a neighbouring zone) has nothing to show.
        if #touched > 0 then
            index = index + 1
            local slot = self.exploredPieces[index]
            if not slot then
                slot = { mask = self.layer:CreateMaskTexture(), tiles = {} }
                self.exploredPieces[index] = slot
            end
            slot.mask:SetTexture(piece.file, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            slot.mask:ClearAllPoints()
            slot.mask:SetPoint("TOPLEFT", self.layer, "TOPLEFT", piece.left, -piece.top)
            slot.mask:SetSize(piece.fileWidth, piece.fileHeight)
            for count, place in ipairs(touched) do
                local tile = slot.tiles[count]
                if not tile then
                    tile = self.layer:CreateTexture(nil, "ARTWORK")
                    tile:AddMaskTexture(slot.mask)
                    slot.tiles[count] = tile
                end
                PlaceZoneMapTile(tile, zone, place, self.layer, tileWidth, tileHeight)
            end
        end
    end
end

function zoneMapProvider:RefreshAllData()
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    local settings = addon.Settings()
    for _, tile in ipairs(self.tiles) do tile:Hide() end
    for _, slot in ipairs(self.exploredPieces) do
        for _, tile in ipairs(slot.tiles) do tile:Hide() end
    end
    for _, pin in ipairs(self.pins) do pin:Hide() end
    if not (settings.walkMap and zone) then
        self.layer:Hide()
        return
    end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    -- Not sized yet (at login): OnCanvasSizeChanged draws it once it is.
    if mapWidth == 0 or mapHeight == 0 then return end
    local left, top, cellWidth, cellHeight = PictureOnMap(zone)
    local tileWidth, tileHeight = zone.tileSize * cellWidth * mapWidth, zone.tileSize * cellHeight * mapHeight
    local places = {}
    for tileRow = 0, zone.tileRows - 1 do
        for tileColumn = 0, zone.tileColumns - 1 do
            places[#places + 1] = { row = tileRow, column = tileColumn,
                left = left * mapWidth + tileColumn * tileWidth, top = top * mapHeight + tileRow * tileHeight }
        end
    end
    for index, place in ipairs(places) do
        local tile = self.tiles[index] or self.layer:CreateTexture(nil, "BACKGROUND", nil, 1)
        self.tiles[index] = tile
        PlaceZoneMapTile(tile, zone, place, self.layer, tileWidth, tileHeight)
    end
    for _, texture in ipairs(self.fogTextures) do texture:SetShown(not settings.wholeMap) end
    if not settings.wholeMap then
        local mapID = map:GetMapID()
        self.explorableMask:SetTexture(FOG_FOLDER .. "Zone" .. mapID .. "_explorable.png",
            "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        self.fogColor:SetTexture(FOG_FOLDER .. "Zone" .. mapID .. "_color.png")
        -- wash.png is square and spans the map's width; detail.png repeats.
        self.fogWash:SetTexCoord(0, 1, 0, mapHeight / mapWidth)
        local repeats = mapWidth / FOG_DETAIL_PIXELS
        self.fogDetail:SetTexCoord(0, repeats, 0, repeats * mapHeight / mapWidth)
        self:ShowExplored(zone, places, tileWidth, tileHeight)
    end
    PlacePins(self.pins, self.layer, zone, left * mapWidth, top * mapHeight, cellWidth * mapWidth,
        cellHeight * mapHeight)
    ApplyGrain(self.grain, self.layer)
    self:OnGlobalAlphaChanged()
    self.layer:Show()
end

-- Yards per screen pixel on the zone map at a canvas scale.
local function ZoneMapYardsPerScreenPixel(scroll, zone, scale)
    local zoneWidthYards = zone.region.maxY - zone.region.minY
    return zoneWidthYards / (scroll.Child:GetWidth() * scale * scroll:GetEffectiveScale())
end

-- Centers the zone map on the player, zoomed out zoneMapZoomOut times from the minimap.
function zoneMapProvider:ApplyDefaultZoom()
    local settings = addon.Settings()
    local map = self:GetMap()
    local mapID = map:GetMapID()
    local zone = Zones()[mapID]
    if not (settings.walkMap and zone and map:IsVisible()) then return end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then return end
    local scroll = map.ScrollContainer
    local wantedYardsPerPixel = MinimapYardsPerScreenPixel() * settings.zoneMapZoomOut
    local scale = ZoneMapYardsPerScreenPixel(scroll, zone, 1) / wantedYardsPerPixel
    scale = Clamp(scale, scroll:GetScaleForMinZoom(), scroll:GetScaleForMaxZoom())
    scroll:InstantPanAndZoom(scale, position.x, position.y, true)
    self.followedX, self.followedY = position.x, position.y
end

-- Each frame the layer shows: when the player moved, the map's own smooth pan
-- goes to them. Standing still leaves the map where a drag put it.
function zoneMapProvider:FollowPlayer()
    local map = self:GetMap()
    local position = C_Map.GetPlayerMapPosition(map:GetMapID(), "player")
    if not position or (position.x == self.followedX and position.y == self.followedY) then return end
    self.followedX, self.followedY = position.x, position.y
    local scroll = map.ScrollContainer
    scroll:SetPanTarget(Clamp(position.x, scroll.scrollXExtentsMin, scroll.scrollXExtentsMax),
        Clamp(position.y, scroll.scrollYExtentsMin, scroll.scrollYExtentsMax))
end

function zoneMapProvider:OnMapChanged() self:RefreshAllData() end
function zoneMapProvider:OnCanvasSizeChanged() self:RefreshAllData() end

-- The map's own see-through setting (its Opacity slider).
function zoneMapProvider:OnGlobalAlphaChanged()
    self.layer:SetAlpha(self:GetMap():GetGlobalAlpha())
end

-- Post-hook on the map's own zoom levels: more wheel steps on our zones.
local function AddZoomLevels(scroll)
    if not (addon.Settings().walkMap and Zones()[scroll.mapID]) then return end
    local levels = scroll.zoomLevels
    local layerIndex, maxScale = levels[#levels].layerIndex, levels[1].scale * ZONE_MAP_MAX_ZOOM
    while levels[#levels].scale < maxScale do
        levels[#levels + 1] = { scale = math.min(levels[#levels].scale * ZONE_MAP_ZOOM_STEP, maxScale), layerIndex = layerIndex }
    end
end

-- The zone map loads when first opened (or at login when its setting keeps it open).
EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
    BattlefieldMapFrame:AddDataProvider(zoneMapProvider)
    local scroll = BattlefieldMapFrame.ScrollContainer
    hooksecurefunc(scroll, "CreateZoomLevels", AddZoomLevels)
    -- A new map or frame size puts it back to the whole zone: ours instead.
    hooksecurefunc(scroll, "ResetZoom", function() zoneMapProvider:ApplyDefaultZoom() end)
    if scroll.zoomLevels then AddZoomLevels(scroll) end
    -- Loaded and shown already: draw and zoom now.
    if BattlefieldMapFrame:GetMapID() then
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
end)

-- The Walk map, Whole map, Dungeon pins, Campfires, Cave size and Climb paths settings and the Zone map zoom out slider, and at login (the
-- zone map may be open from before the player's position was known).
function addon.RefreshWalkMap()
    ShowOnMinimap()
    if zoneMapProvider:GetMap() then
        local scroll = zoneMapProvider:GetMap().ScrollContainer
        -- Its zoom levels are made per map: made again so the extra steps come or go.
        if scroll.mapID then scroll:OnCanvasSizeChanged() end
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
end

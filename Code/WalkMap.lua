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
-- Dungeon and raid entrances get pins on both maps (Dungeon pins checkbox): the
-- painted marks, drawn over the picture instead of painted into it. Campfires,
-- bonfires, pyres and ground braziers too (Campfires checkbox, off by default),
-- and cave mouths, each turned the way its cave opens (Cave size slider).
-- Climb paths (Climb paths checkbox, minimap only): thin brown lines up the
-- mountains, tiles of their own over the picture's, faded by the Climb path
-- opacity slider.
-- Caves: inside one (IsIndoors, the player over its floor) the minimap fades to
-- an in-cave view (the game's own indoor picture, painted; nothing above ground
-- shows), and the zone map lays the cave's inside over its picture in the Cave
-- look slider's look (its layout seen from further out). Outside, both maps show
-- only its mouth. The game zooms its minimap in indoors, and ours follows
-- (C_Minimap.GetViewRadius).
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
-- The pin pictures (DevTools terrain_map/export_wayfarermap.py): the mark in the middle half of the
-- picture, its shadow around it. PIN_CELLS: the picture's width in cells, twice the mark's.
-- FIRE_PIN_YARDS: the fire picture's width in yards, twice the flame's height.
local PIN_TEXTURES = {
    dungeon = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\dungeon.png",
    raid = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\raid.png",
    fire = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\fire.png",
    cave = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\cave.png",
    caveExit = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\cave_exit.png",
}
local PIN_CELLS = { dungeon = 92, raid = 120 }
local FIRE_PIN_YARDS = 32
-- The cave pin's width in yards at 100% (painted_caves.CAVE_SIZE 42 px at 5 px a 4.17-yard cell).
local CAVE_PIN_YARDS = 35
-- The cave pictures (Zone<uiMapID>_cave<n>_<look>, export_wayfarermap.py): the minimap's in-cave views,
-- one per Cave inside slider step, and the zone map's, one per Cave look slider step. They fade in and
-- out over CAVE_FADE_SECONDS. rock: the in-cave view's rock color around its picture (the mean at the picture's
-- edge, where it fades out: painted_cave_insides.VIEW_EDGE_FADE).
local CAVE_VIEW_LOOKS = {
    { file = "rock", name = "Rock", rock = { red = 0.36, green = 0.26, blue = 0.16 } },
    { file = "parchment", name = "Parchment", rock = { red = 0.83, green = 0.74, blue = 0.53 } },
    { file = "strata", name = "Strata", rock = { red = 0.60, green = 0.45, blue = 0.20 } },
    { file = "lantern", name = "Lantern", rock = { red = 0.18, green = 0.13, blue = 0.08 } },
    { file = "washes", name = "Washes", rock = { red = 0.47, green = 0.33, blue = 0.19 } },
}
addon.CAVE_VIEW_LOOKS = CAVE_VIEW_LOOKS
local CAVE_LOOKS = {
    { file = "cutaway", name = "Cutaway" },
    { file = "plan", name = "Plan" },
    { file = "depth", name = "Depth" },
    { file = "hill", name = "Hill" },
}
addon.CAVE_LOOKS = CAVE_LOOKS
local CAVE_FADE_SECONDS = 0.4
-- The zone map stops at 4 wheel steps (about 1.4x); ours goes on, each step
-- 1.5x, up to 10x the whole-zone view: close to the minimap's yards per pixel.
local ZONE_MAP_ZOOM_STEP = 1.5
local ZONE_MAP_MAX_ZOOM = 10
-- Yards across the outdoor minimap at each zoom level (0 = farthest).
local MINIMAP_YARDS = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 }
addon.ZONE_MAP_ZOOM_OUT_MIN = 2
addon.ZONE_MAP_ZOOM_OUT_MAX = 7

local overlay, view, canvas, arrow, grainMinimap, caveMinimap
local tiles = {}
local caveExits = {}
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

-- The minimap's width in yards outdoors, kept while the player is outdoors: indoors the game zooms its
-- minimap in, and the cave exit pins keep the size the cave pins have outdoors.
local outdoorMinimapYards
-- True from a cave fade's start until its zoom has eased back out: the game says outdoors a frame or two
-- before it zooms back out, and its zoomed-in width must not count as the outdoor one.
local caveZoomSettling = false
local function OutdoorMinimapYards()
    if outdoorMinimapYards then return outdoorMinimapYards end
    -- Logged in indoors: the outdoor zoom level the game keeps.
    return MINIMAP_YARDS[tonumber(GetCVar("minimapZoom"))] or MINIMAP_YARDS[0]
end

-- The yards across our minimap: the game's, eased over CAVE_FADE_SECONDS when it changes. The game zooms its
-- minimap in at once going indoors (and out leaving): without the ease, the outdoor picture flashed at the
-- cave's zoom before the cave fade began. Zooming eases the same way.
local minimapZoom = {}
local function EasedMinimapYards(targetYards, elapsed)
    if not minimapZoom.toYards then
        minimapZoom.fromYards, minimapZoom.toYards, minimapZoom.progress = targetYards, targetYards, 1
    elseif targetYards ~= minimapZoom.toYards then
        minimapZoom.fromYards, minimapZoom.toYards, minimapZoom.progress = minimapZoom.shownYards, targetYards, 0
    end
    minimapZoom.progress = math.min(1, minimapZoom.progress + (elapsed or CAVE_FADE_SECONDS) / CAVE_FADE_SECONDS)
    -- Eased in and out, and even in scale (a ratio a step), so zooming in and out look alike.
    local eased = minimapZoom.progress * minimapZoom.progress * (3 - 2 * minimapZoom.progress)
    minimapZoom.shownYards = minimapZoom.fromYards * (minimapZoom.toYards / minimapZoom.fromYards) ^ eased
    return minimapZoom.shownYards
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

-- The cave the player is inside (zone.caveInsides), or nil: indoors, over its floor's box. Where boxes
-- overlap, the one whose middle is nearest.
local function CaveAt(zone, column, row)
    if not (column and zone.caveInsides and IsIndoors()) then return nil end
    local found, foundDistance
    for _, cave in ipairs(zone.caveInsides) do
        if column >= cave.floorLeft and column <= cave.floorRight and row >= cave.floorTop and row <= cave.floorBottom then
            local distance = (column - (cave.floorLeft + cave.floorRight) / 2) ^ 2
                + (row - (cave.floorTop + cave.floorBottom) / 2) ^ 2
            if not found or distance < foundDistance then found, foundDistance = cave, distance end
        end
    end
    return found
end

-- Lays a cave's inside picture (cave: from CaveAt, or nil for none) on a map: the picture's top left at
-- (left, top) px, a cell pixelsPerColumn wide and pixelsPerRow high, in the look named lookFile. The texture
-- keeps the cave it shows and fades to it: leaving a cave fades the last one out.
local function PlaceCave(texture, zone, cave, lookFile, left, top, pixelsPerColumn, pixelsPerRow, elapsed)
    if cave and (cave ~= texture.cave or lookFile ~= texture.lookFile) then
        texture.cave, texture.lookFile = cave, lookFile
        texture:SetTexture(zone.tilePath .. "cave" .. cave.index .. "_" .. lookFile)
    end
    local step = (elapsed or CAVE_FADE_SECONDS) / CAVE_FADE_SECONDS
    texture.fade = Clamp((texture.fade or 0) + (cave and step or -step), 0, 1)
    if texture.fade == 0 or not texture.cave then
        texture.cave = nil
        texture:Hide()
        return
    end
    local shown = texture.cave
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", texture:GetParent(), "TOPLEFT", left + shown.column * pixelsPerColumn,
        -(top + shown.row * pixelsPerRow))
    texture:SetSize(shown.size * pixelsPerColumn, shown.size * pixelsPerRow)
    texture:SetAlpha(texture.fade)
    texture:Show()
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
            pin = parent:CreateTexture(nil, "ARTWORK", nil, 3)
            if mask then pin:AddMaskTexture(mask) end
            pins[index] = pin
        end
        pin:SetTexture(spot.texture)
        pin.isCave = spot.texture == PIN_TEXTURES.cave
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

local function Follow(_, elapsed)
    local zone, mapID = CurrentZone()
    local column, row
    if zone then column, row = PlayerCell(zone, mapID) end
    if not column then
        view:Hide()
        return
    end
    if shownZoneID ~= mapID then caveMinimap.cave, caveMinimap.fade = nil, 0 end
    ShowZoneTiles(zone, mapID)
    view:Show()
    local minimapYards = MinimapYards()
    local pixelsPerCell = overlay:GetWidth() / (EasedMinimapYards(minimapYards, elapsed) / zone.cellSize)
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
    local viewLook = CAVE_VIEW_LOOKS[addon.Settings().caveViewLook]
    PlaceCave(caveMinimap, zone, CaveAt(zone, column, row), viewLook.file, 0, 0, pixelsPerCell, pixelsPerCell, elapsed)
    PlacePins(minimapPins, canvas, zone, 0, 0, pixelsPerCell, pixelsPerCell, overlay.mask)
    -- In a cave, the fade dips through the cave's rock: what lies above ground fades to it in the fade's
    -- first half, the in-cave view fades in from it in the second. Both at once showed the view's square.
    local inCave = caveMinimap:IsShown() and caveMinimap.fade or 0
    if inCave > 0 then
        caveZoomSettling = true
    elseif minimapZoom.progress == 1 and not IsIndoors() then
        caveZoomSettling = false
    end
    if not (IsIndoors() or caveZoomSettling) then outdoorMinimapYards = minimapYards end
    local outdoorFade, caveFade = math.min(1, inCave * 2), math.max(0, inCave * 2 - 1)
    caveMinimap:SetAlpha(caveFade)
    for _, tile in ipairs(tiles) do tile:SetAlpha(1 - outdoorFade) end
    -- The cave pins turn into the exit pins drawn over them (not through the rock, the pin flashed): kept at the
    -- exit pins' size, fading out late. The other pins fade with the picture.
    local exitPinSize = CAVE_PIN_YARDS * addon.Settings().caveSize * overlay:GetWidth() / OutdoorMinimapYards()
    for _, pin in ipairs(minimapPins) do
        if pin.isCave then
            pin:SetAlpha(1 - inCave ^ 3)
            if caveZoomSettling then pin:SetSize(exitPinSize, exitPinSize) end
        else
            pin:SetAlpha(1 - outdoorFade)
        end
    end
    for _, climbTile in ipairs(climbTiles) do climbTile:SetAlpha(addon.Settings().climbPathsOpacity * (1 - outdoorFade)) end
    -- The ways out: the cave's own pin at each of its mouths, tan and dark swapped, as big on screen as the
    -- cave pins outdoors (the minimap zooms in indoors).
    local shownCave = caveMinimap:IsShown() and caveMinimap.cave
    local exits = shownCave and shownCave.exits or {}
    for index, caveExitSpot in ipairs(exits) do
        local caveExit = caveExits[index]
        if not caveExit then
            caveExit = canvas:CreateTexture(nil, "ARTWORK", nil, 3)
            caveExit:SetTexture(PIN_TEXTURES.caveExit)
            caveExit:AddMaskTexture(overlay.mask)
            caveExits[index] = caveExit
        end
        caveExit:ClearAllPoints()
        caveExit:SetPoint("CENTER", canvas, "TOPLEFT", caveExitSpot.column * pixelsPerCell, -caveExitSpot.row * pixelsPerCell)
        caveExit:SetSize(exitPinSize, exitPinSize)
        caveExit:SetRotation(math.rad(caveExitSpot.angle))
        caveExit:SetAlpha(inCave)
        caveExit:Show()
    end
    for index = #exits + 1, #caveExits do caveExits[index]:Hide() end
    view.background:SetColorTexture(Lerp(BACKGROUND.red, viewLook.rock.red, outdoorFade),
        Lerp(BACKGROUND.green, viewLook.rock.green, outdoorFade), Lerp(BACKGROUND.blue, viewLook.rock.blue, outdoorFade))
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
    view.background = view:CreateTexture(nil, "BACKGROUND")
    view.background:SetAllPoints(view)
    view.background:SetColorTexture(BACKGROUND.red, BACKGROUND.green, BACKGROUND.blue)
    view.background:AddMaskTexture(overlay.mask)
    canvas = CreateFrame("Frame", nil, view)
    -- Grain over the map tiles, inside the round mask, darkening what is under it.
    grainMinimap = canvas:CreateTexture(nil, "OVERLAY")
    grainMinimap:AddMaskTexture(overlay.mask)
    -- The in-cave view: over the picture and the climb paths, under the pins.
    caveMinimap = canvas:CreateTexture(nil, "ARTWORK", nil, 2)
    caveMinimap:AddMaskTexture(overlay.mask)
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
    shownZoneID = nil  -- a setting changed: the tiles are shown again (Climb paths, its opacity, Cave look)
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
    self.layer:SetScript("OnUpdate", function(_, elapsed) self:FollowPlayer(elapsed) end)
    local background = self.layer:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(self.layer)
    background:SetColorTexture(BACKGROUND.red, BACKGROUND.green, BACKGROUND.blue)
    self.tiles = {}
    self.pins = {}
    self.grain = self.layer:CreateTexture(nil, "OVERLAY")
    self.cave = self.layer:CreateTexture(nil, "ARTWORK", nil, 2)
end

function zoneMapProvider:RefreshAllData()
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    for _, tile in ipairs(self.tiles) do tile:Hide() end
    for _, pin in ipairs(self.pins) do pin:Hide() end
    if not (addon.Settings().walkMap and zone) then
        self.layer:Hide()
        return
    end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    local left, top, cellWidth, cellHeight = PictureOnMap(zone)
    local tileWidth, tileHeight = zone.tileSize * cellWidth * mapWidth, zone.tileSize * cellHeight * mapHeight
    local index = 0
    for tileRow = 0, zone.tileRows - 1 do
        for tileColumn = 0, zone.tileColumns - 1 do
            index = index + 1
            local tile = self.tiles[index] or self.layer:CreateTexture(nil, "ARTWORK")
            self.tiles[index] = tile
            ShowTile(tile, zone, tileRow, tileColumn, "", zone.flatTiles)
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", self.layer, "TOPLEFT",
                left * mapWidth + tileColumn * tileWidth, -(top * mapHeight + tileRow * tileHeight))
            tile:SetSize(tileWidth, tileHeight)
            tile:Show()
        end
    end
    PlacePins(self.pins, self.layer, zone, left * mapWidth, top * mapHeight, cellWidth * mapWidth,
        cellHeight * mapHeight)
    self.cave.cave, self.cave.fade = nil, 0
    self:PlaceCave()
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

-- The cave the player is inside, on the zone map too: its layout seen from further out.
function zoneMapProvider:PlaceCave(elapsed)
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    if not zone then return end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    local left, top, cellWidth, cellHeight = PictureOnMap(zone)
    PlaceCave(self.cave, zone, CaveAt(zone, PlayerCell(zone, map:GetMapID())), CAVE_LOOKS[addon.Settings().caveLook].file,
        left * mapWidth, top * mapHeight,
        cellWidth * mapWidth, cellHeight * mapHeight, elapsed)
end

-- Each frame the layer shows: the cave inside follows the player in and out, and when the player
-- moved, the map's own smooth pan goes to them. Standing still leaves the map where a drag put it.
function zoneMapProvider:FollowPlayer(elapsed)
    self:PlaceCave(elapsed)
    local map = self:GetMap()
    local position = C_Map.GetPlayerMapPosition(map:GetMapID(), "player")
    if not position or (position.x == self.followedX and position.y == self.followedY) then return end
    self.followedX, self.followedY = position.x, position.y
    local scroll = map.ScrollContainer
    scroll:SetPanTarget(Clamp(position.x, scroll.scrollXExtentsMin, scroll.scrollXExtentsMax),
        Clamp(position.y, scroll.scrollYExtentsMin, scroll.scrollYExtentsMax))
end

function zoneMapProvider:OnMapChanged() self:RefreshAllData() end
function zoneMapProvider:OnShow() self:ApplyDefaultZoom() end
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

-- The Walk map, Dungeon pins, Campfires, Cave size, Cave look and Climb paths settings and the Zone map zoom out slider, and at login (the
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

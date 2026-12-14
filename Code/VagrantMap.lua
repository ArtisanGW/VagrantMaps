-- Vagrant Map: our painted walkable ground under the game minimap and on the
-- zone and world maps. SetDrawGroundTextures(false) hides only the game ground:
-- its blips and arrow still show over our picture, indoors too.
local _, addon = ...

local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- CLAMP, not clamp-to-black: on an 8x8 texture that fades the edge over half
-- a texel, a sixteenth of the minimap.
local SQUARE_MASK = "Interface\\Buttons\\WHITE8X8"
local ARROW_TEXTURE = "Interface\\Minimap\\MinimapArrow"
local ARROW_SIZE = 24
local BACKGROUND = { red = 0.16, green = 0.20, blue = 0.19 }
-- Paper grain: a tiled black texture (shade in alpha, Map grain slider) over
-- the map, normal blend. Not MOD: MOD ignores alpha, so the round mask couldn't
-- cut it. GRAIN_TILE_PIXELS: canvas pixels a grain tile spans (map-fixed).
local GRAIN_TEXTURE = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\grain_shade.png"
local GRAIN_TILE_PIXELS = 170
-- Fog over undiscovered zone map parts, bottom to top: ground colour wash,
-- wash.png, detail.png (FOG_DETAIL_PIXELS a tile); all masked by
-- Zone<id>_explorable.png (where a zone map can be discovered: not open sea).
local FOG_FOLDER = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\Fog\\"
local FOG_DETAIL_PIXELS = 590
-- Side of Zone<id>_explorable.png: stretched, its edge fades over a texel.
local FOG_MASK_TEXELS = 512
-- Pin pictures: the mark in the middle half, its shadow around it. PIN_CELLS:
-- picture width in cells (twice the mark). FIRE_PIN_YARDS: fire picture width
-- in yards, twice the mark height. Fire pins are hand-drawn, not exported.
local PIN_TEXTURES = {
    dungeon = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\dungeon.png",
    raid = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\raid.png",
    fire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\campfire.png",
    cookingFire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\cooking_fire.png",
    campfire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\campfire.png",
    cave = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\cave.png",
    caveExit = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\cave_exit.png",
}
local PIN_CELLS = { dungeon = 92, raid = 120 }
local FIRE_PIN_YARDS = 32
-- Cave pin width in yards at 100% (CAVE_SIZE 42 px at 5 px a 4.17-yard cell).
local CAVE_PIN_YARDS = 35
-- Pin icons (Icons slider): Game uses the game atlas, Painted ours. caveScale,
-- entranceScale: atlas picture size vs the painted pin, so both marks look as
-- big. Fill: atlas cave 2/3, arch 4/5, crests ~all; ours cave ~all, others 1/2.
local PIN_ICONS = {
    { name = "Game", entranceAtlas = "CaveUnderground-Up", exitAtlas = "CaveUnderground-Down", caveScale = 1.3,
        dungeonAtlas = "Delves-Bountiful",
        raidAtlas = { Horde = "HordeAssaultsMapBanner", Alliance = "AllianceAssaultsMapBanner",
            Neutral = "MajorFactions_MapIcons_Centaur64" },
        entranceScale = { dungeon = 0.64, raid = 0.55 } },
    { name = "Painted", entrance = PIN_TEXTURES.cave, exit = PIN_TEXTURES.caveExit, caveScale = 1, turned = true },
}
addon.PIN_ICONS = PIN_ICONS

-- A file or a game atlas icon (SetTexture keeps an atlas' coords: reset them).
local function ShowPinPicture(pin, file, atlas)
    if atlas then
        pin:SetAtlas(atlas)
    else
        pin:SetTexture(file, "CLAMP", "CLAMP", "TRILINEAR")
        pin:SetTexCoord(0, 1, 0, 1)
    end
    -- Moving pins: no pixel snapping, so they glide instead of jitter.
    pin:SetSnapToPixelGrid(false)
    pin:SetTexelSnappingBias(0)
end
-- Inside looks, saved by file name (nil: default). default: shown until one is
-- picked; pack: the pack with its pictures; pathField: the zone or floor field
-- with its pictures path. rock: in-cave colour around the view (edge mean).
local CAVE_VIEW_LOOKS = {
    { file = "rock", name = "Rock", default = true, pack = "Caves", pathField = "caveTilePath",
      rock = { red = 0.36, green = 0.26, blue = 0.16 } },
    { file = "parchment", name = "Parchment", pack = "CaveLooks", pathField = "caveLooksTilePath",
      rock = { red = 0.83, green = 0.74, blue = 0.53 } },
    { file = "strata", name = "Strata", pack = "CaveLooks", pathField = "caveLooksTilePath",
      rock = { red = 0.60, green = 0.45, blue = 0.20 } },
    { file = "lantern", name = "Lantern", pack = "CaveLooks", pathField = "caveLooksTilePath",
      rock = { red = 0.18, green = 0.13, blue = 0.08 } },
    { file = "washes", name = "Washes", pack = "CaveLooks", pathField = "caveLooksTilePath",
      rock = { red = 0.47, green = 0.33, blue = 0.19 } },
}
addon.CAVE_VIEW_LOOKS = CAVE_VIEW_LOOKS
local CAVE_LOOKS = {
    { file = "cutaway", name = "Cutaway", pack = "CaveLooks", pathField = "caveLooksTilePath" },
    { file = "depth", name = "Depth", pack = "CaveLooks", pathField = "caveLooksTilePath" },
    -- Hill: V5 "under the hill".
    { file = "hill", name = "Hill", default = true, pack = "CaveLooks", pathField = "caveLooksTilePath" },
}
addon.CAVE_LOOKS = CAVE_LOOKS
local CAVE_FADE_SECONDS = 0.4
-- Building pictures: the minimap's in-building views (Building looks slider),
-- see-through around the building; surround: the colour drawn around it. The
-- zone map: Cutaway over the roof. Old looks: archive-building-looks branch.
local BUILDING_VIEW_LOOKS = {
    { file = "open", name = "Open", default = true, pack = "Buildings", pathField = "buildingTilePath",
      surround = { red = 241 / 255, green = 221 / 255, blue = 165 / 255 } },
    { file = "plan", name = "Parchment", pack = "BuildingLooks", pathField = "buildingLooksTilePath",
      surround = { red = 241 / 255, green = 221 / 255, blue = 165 / 255 } },
    { file = "timber", name = "Timber", pack = "BuildingLooks", pathField = "buildingLooksTilePath",
      surround = { red = 78 / 255, green = 54 / 255, blue = 40 / 255 } },
    { file = "lamplit", name = "Lamplit", pack = "BuildingLooks", pathField = "buildingLooksTilePath",
      surround = { red = 44 / 255, green = 30 / 255, blue = 24 / 255 } },
    { file = "washes", name = "Washes", pack = "BuildingLooks", pathField = "buildingLooksTilePath",
      surround = { red = 196 / 255, green = 170 / 255, blue = 124 / 255 } },
}
addon.BUILDING_VIEW_LOOKS = BUILDING_VIEW_LOOKS
local BUILDING_ZONE_MAP_LOOK = { file = "cutaway", pack = "BuildingLooks", pathField = "buildingLooksTilePath" }
-- Dungeon floor pictures, one per Dungeon looks step; surround: the colour
-- beyond the walls, drawn around the picture and for its flat tiles.
local DUNGEON_LOOKS = {
    { file = "plan", name = "Parchment plan", pack = "DungeonLooks", pathField = "looksTilePrefix",
      surround = { red = 241 / 255, green = 221 / 255, blue = 165 / 255 } },
    { file = "lamplit", name = "Lamplit", pack = "DungeonLooks", pathField = "looksTilePrefix",
      surround = { red = 36 / 255, green = 26 / 255, blue = 22 / 255 } },
    { file = "cutaway", name = "Cutaway", default = true, pack = "Dungeons", pathField = "tilePrefix",
      surround = { red = 150 / 255, green = 120 / 255, blue = 96 / 255 } },
    { file = "treasure", name = "Treasure map", pack = "DungeonLooks", pathField = "looksTilePrefix",
      surround = { red = 222 / 255, green = 196 / 255, blue = 142 / 255 } },
    { file = "lantern", name = "Lantern", pack = "DungeonLooks", pathField = "looksTilePrefix",
      surround = { red = 58 / 255, green = 48 / 255, blue = 68 / 255 } },
}
addon.DUNGEON_LOOKS = DUNGEON_LOOKS
-- Underground city levels (zone.cityFloors), one per City looks step: cutaway
-- in the Data pack (the zone's own picture), the others in Vagrant Maps Extras;
-- surround: the colour around the city.
local CITY_LOOKS = {}
for _, look in ipairs(DUNGEON_LOOKS) do
    CITY_LOOKS[#CITY_LOOKS + 1] = { file = look.file, name = look.name, default = look.default,
        pack = look.default and "Data" or "CityLooks", pathField = look.default and "tilePath" or "cityLooksTilePath",
        surround = look.surround }
end
addon.CITY_LOOKS = CITY_LOOKS
-- City names: paper with dark outline and ink shadow, a word a line. Sizes are
-- for the full-screen world map; smaller map windows shrink them by their share
-- of screen width (else Orgrimmar's overlapped), down to CITY_NAME_MIN_SIZE.
local CITY_NAME_SIZES = { 28, 24 }
local CITY_NAME_MIN_SIZE = 8
local CITY_NAME_INK = { 83 / 255, 33 / 255, 0 }
local CITY_NAME_PAPER = { 251 / 255, 240 / 255, 208 / 255 }

-- The look a setting shows: the chosen one while its pack is installed, else
-- the default, else nil (draw nothing). The saved choice is kept for later.
function addon.ChosenLook(looks, settingKey)
    local chosen, default
    for _, look in ipairs(looks) do
        if addon.HasPack(look.pack) then
            if look.file == addon.Settings()[settingKey] then chosen = look end
            if look.default then default = look end
        end
    end
    return chosen or default
end

local DUNGEON_DOT_SIZE = 12
-- The zone map stops at 4 wheel steps (about 1.4x); ours goes on, each step
-- 1.5x, up to 10x the whole-zone view: close to the minimap's yards per pixel.
local ZONE_MAP_ZOOM_STEP = 1.5
local ZONE_MAP_MAX_ZOOM = 10
-- Yards across the outdoor minimap at each zoom level (0 = farthest).
local MINIMAP_YARDS = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 }
addon.ZONE_MAP_ZOOM_OUT_MIN = 2
addon.ZONE_MAP_ZOOM_OUT_MAX = 7

local overlay, view, canvas, arrow, grainMinimap, insideMinimap
local tiles = {}
local neighborTiles = {}
local caveExits = {}
local climbTiles = {}
local minimapPins = {}
local shownZoneID
-- Underground city level and look the minimap shows (ChooseCityPicture).
local shownCityKey
-- True: square minimap, false: round, nil: the mask has no shape yet.
local minimapSquare
local zoneMapProvider
-- Game ground setting before we first hid it; nil while the game decides.
local groundBefore
local CAN_HIDE_GROUND = C_Minimap ~= nil and C_Minimap.SetDrawGroundTextures ~= nil
    and C_Minimap.GetDrawGroundTextures ~= nil

local function Zones()
    return addon.vagrantMapZones or {}
end

-- Tiles the grain over a map canvas at the Map grain strength; hidden at 0%.
local function ApplyGrain(grain, mapCanvas)
    local strength = addon.Settings().vagrantMapGrain
    grain:SetShown(strength > 0)
    if strength == 0 then return end
    if not grain:GetTexture() then grain:SetTexture(GRAIN_TEXTURE, "REPEAT", "REPEAT") end
    grain:SetAlpha(strength / 100)
    grain:SetAllPoints(mapCanvas)
    local repeats = mapCanvas:GetWidth() / GRAIN_TILE_PIXELS
    grain:SetTexCoord(0, repeats, 0, repeats)
end

-- Zone map's world map (instance ID: 1 Kalimdor, 0 Eastern Kingdoms), cached.
local zoneWorldMaps = {}
local function ZoneWorldMap(mapID)
    if zoneWorldMaps[mapID] == nil then
        zoneWorldMaps[mapID] = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(0.5, 0.5)) or false
    end
    return zoneWorldMaps[mapID]
end
addon.ZoneWorldMap = ZoneWorldMap

-- Player world position in yards (x north, y west) from their zone map spot;
-- with no spot there (zone by place), their own position on its world map.
local function PlayerWorld(zone, mapID)
    if zone.dungeonFloor then return addon.DungeonPlayerWorld() end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then
        local worldX, worldY, _, worldMap = UnitPosition("player")
        if worldX and worldMap == ZoneWorldMap(mapID) then return worldX, worldY end
        return nil
    end
    local region = zone.region
    return region.maxX - position.y * (region.maxX - region.minX),
        region.maxY - position.x * (region.maxY - region.minY)
end

-- Player spot on the zone map (0-1, beyond when off the map): the game's, else
-- from their world position (PlayerWorld); or nil.
local function PlayerOnZoneMap(zone, mapID)
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if position then return position.x, position.y end
    local worldX, worldY = PlayerWorld(zone, mapID)
    if not worldX then return nil end
    local region = zone.region
    return (region.maxY - worldY) / (region.maxY - region.minY), (region.maxX - worldX) / (region.maxX - region.minX)
end

local function PlayerCell(zone, mapID)
    local worldX, worldY = PlayerWorld(zone, mapID)
    if not worldX then return nil end
    local column = (zone.worldTop - worldY) / zone.cellSize - zone.firstColumn
    local row = (zone.worldTop - worldX) / zone.cellSize - zone.firstRow
    return column, row
end

local function MinimapYards()
    -- The game's minimap view radius (forever has it) fits every zoom exactly;
    -- MINIMAP_YARDS is only the fallback.
    local radius = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
    if radius and radius > 0 then return radius * 2 end
    return MINIMAP_YARDS[Minimap:GetZoom()] or MINIMAP_YARDS[0]
end

-- Minimap width in yards outdoors: indoors the game zooms in, and cave exit
-- pins keep the outdoor cave pin size.
local outdoorMinimapYards
-- True from a cave fade's start until its zoom eased back out: the game says
-- outdoors a frame or two before zooming out; that width isn't the outdoor one.
local caveZoomSettling = false
local function OutdoorMinimapYards()
    if outdoorMinimapYards then return outdoorMinimapYards end
    -- Logged in indoors: the outdoor zoom level the game keeps.
    return MINIMAP_YARDS[tonumber(GetCVar("minimapZoom"))] or MINIMAP_YARDS[0]
end

-- Yards across our minimap, eased over CAVE_FADE_SECONDS: the game zooms in at
-- once indoors, so without the ease the outdoor picture flashed at cave zoom.
-- Zooming eases the same way.
local minimapZoom = {}
local function EasedMinimapYards(targetYards, elapsed)
    if not minimapZoom.toYards then
        minimapZoom.fromYards, minimapZoom.toYards, minimapZoom.progress = targetYards, targetYards, 1
    elseif targetYards ~= minimapZoom.toYards then
        minimapZoom.fromYards, minimapZoom.toYards, minimapZoom.progress = minimapZoom.shownYards, targetYards, 0
    end
    minimapZoom.progress = math.min(1, minimapZoom.progress + (elapsed or CAVE_FADE_SECONDS) / CAVE_FADE_SECONDS)
    -- Smoothstep, even in scale (a ratio a step): zoom in and out look alike.
    local eased = minimapZoom.progress * minimapZoom.progress * (3 - 2 * minimapZoom.progress)
    minimapZoom.shownYards = minimapZoom.fromYards * (minimapZoom.toYards / minimapZoom.fromYards) ^ eased
    return minimapZoom.shownYards
end

local function MinimapYardsPerScreenPixel()
    return MinimapYards() / (Minimap:GetWidth() * Minimap:GetEffectiveScale())
end

-- Yards from a world position to the picture's nearest edge, negative outside.
local function PictureDepth(zone, worldX, worldY)
    local column = (zone.worldTop - worldY) / zone.cellSize - zone.firstColumn
    local row = (zone.worldTop - worldX) / zone.cellSize - zone.firstRow
    return math.min(column, zone.width - column, row, zone.height - row) * zone.cellSize
end

-- Zone whose picture is under the player where the game names no zone (a flight
-- between zones gets the continent). Keeps the last pick while it still holds
-- the player, else the deepest. Nil in a dungeon or past every picture.
local placeZoneID
local function ZoneByPlace()
    local worldX, worldY, _, worldMap = UnitPosition("player")
    if not worldX then return nil end
    local keptZone = Zones()[placeZoneID]
    if keptZone and ZoneWorldMap(placeZoneID) == worldMap and PictureDepth(keptZone, worldX, worldY) >= 0 then
        return keptZone, placeZoneID
    end
    local foundZone, foundID, foundDepth
    for mapID, zone in pairs(Zones()) do
        if ZoneWorldMap(mapID) == worldMap then
            local depth = PictureDepth(zone, worldX, worldY)
            if depth >= 0 and (not foundDepth or depth > foundDepth) then
                foundZone, foundID, foundDepth = zone, mapID, depth
            end
        end
    end
    placeZoneID = foundID
    return foundZone, foundID
end

-- Zone the game names for the player (its map or a parent), and its uiMapID.
local function GameZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    while mapID do
        if Zones()[mapID] then return Zones()[mapID], mapID end
        local info = C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID ~= 0 and info.parentMapID or nil
    end
end

-- The player's zone and uiMapID: the game's, else the zone by place.
local function CurrentZone()
    local zone, mapID = GameZone()
    if zone then return zone, mapID end
    return ZoneByPlace()
end

-- A flat-colour tile isn't shipped: its colour is drawn. path: the layer's path
-- before the tile key (zone.tilePath, or outlineTilePath .. "outline_");
-- flatTiles: that layer's flat tiles.
local function ShowTile(tile, path, tileRow, tileColumn, flatTiles)
    local key = tileRow .. "_" .. tileColumn
    local color = flatTiles and flatTiles[key]
    if color then
        tile:SetColorTexture(color[1], color[2], color[3], color[4])
    else
        tile:SetTexture(path .. key)
    end
end

-- A painted tile: Colored Trees pack's when on and it has one (zone.treeTiles),
-- an underground city's level/look (ChooseCityPicture), else the Data pack's.
local function ShowPaintedTile(tile, zone, tileRow, tileColumn)
    local key = tileRow .. "_" .. tileColumn
    if zone.treeTiles and zone.treeTiles[key] and addon.Settings().coloredTrees then
        tile:SetTexture(zone.treeTilePath .. "trees_" .. key)
    elseif zone.cityTilePath then
        ShowTile(tile, zone.cityTilePath, tileRow, tileColumn, zone.cityFlatTiles)
    else
        ShowTile(tile, zone.tilePath, tileRow, tileColumn, zone.flatTiles)
    end
end

-- The cave or building entered, per list: kept while indoors over its box, so
-- an overlapping box (just above or below) does not take over on the way.
local entered = {}

local function OverFloor(inside, column, row)
    return column >= inside.floorLeft and column <= inside.floorRight
        and row >= inside.floorTop and row <= inside.floorBottom
end

-- Squared cells from (column, row) to the cave's nearest exit, or to the box
-- middle when it lists none (buildings).
local function InsideDistance(inside, column, row)
    local nearest
    for _, exit in ipairs(inside.exits or {}) do
        local distance = (column - exit.column) ^ 2 + (row - exit.row) ^ 2
        if not nearest or distance < nearest then nearest = distance end
    end
    return nearest or (column - (inside.floorLeft + inside.floorRight) / 2) ^ 2
        + (row - (inside.floorTop + inside.floorBottom) / 2) ^ 2
end

-- The inside the player is in (indoors, over its box): the one entered, else
-- the nearest way out where boxes overlap. A city passage counts outdoors too
-- (Tunnels on, or its subZone text): the game says IsIndoors() false there.
local function InsideAt(zone, listName, column, row)
    local list = zone[listName]
    if not (column and list) then
        entered[listName] = nil
        return nil
    end
    local indoors = IsIndoors()
    local tunnels = addon.Settings().tunnelViews
    local subZone = GetSubZoneText()
    local kept = entered[listName]
    if kept and kept.zone == zone and (indoors or ((tunnels or kept.inside.subZone == subZone) and kept.inside.passage))
        and OverFloor(kept.inside, column, row) then
        return kept.inside
    end
    local found, foundDistance
    for _, inside in ipairs(list) do
        if (indoors or ((tunnels or inside.subZone == subZone) and inside.passage))
            and OverFloor(inside, column, row) then
            local distance = InsideDistance(inside, column, row)
            if not found or distance < foundDistance then found, foundDistance = inside, distance end
        end
    end
    entered[listName] = found and { zone = zone, inside = found }
    return found
end

-- A zone's look (addon.ChosenLook) while the zone has its pictures, else the
-- list default (looks pack without this zone in Data), else nil.
local function ZoneLook(zone, looks, settingKey)
    local look = addon.ChosenLook(looks, settingKey)
    if look and zone[look.pathField] then return look end
    for _, candidate in ipairs(looks) do
        if candidate.default and zone[candidate.pathField] then return candidate end
    end
end

-- What the player is inside, its picture path in a look (caveLook/buildingLook;
-- nil: no picture of that kind) and surround colour; nil outside. Cave first,
-- then building floor (FlightFloor.lua); in a city, the city's floor.
local function InsideOf(zone, column, row, caveLook, buildingLook)
    local cave = InsideAt(zone, "caveInsides", column, row)
    if cave then
        addon.BuildingFloor(zone, nil)
        if not caveLook then return nil end
        return cave, zone[caveLook.pathField] .. "cave" .. cave.index .. "_" .. caveLook.file, caveLook.rock
    end
    local building = InsideAt(zone, "buildingInsides", column, row)
    local floor = addon.BuildingFloor(zone, building or (column and zone.cityBuilding), column, row)
    if not (building and buildingLook) then return nil end
    return building, zone[buildingLook.pathField] .. "building" .. building.index .. "_" .. (floor or "ground") .. "_"
        .. buildingLook.file, buildingLook.surround
end

-- An underground city's level picture: the level the subzone text names, else
-- the floor stood on (FlightFloor.lua), else the lowest. Returns a key of level
-- and look, so each map redraws when it changes.
local function ChooseCityPicture(zone, column, row)
    local floors = zone.cityFloors
    local level = floors[1]
    if column then
        level = floors[addon.BuildingFloor(zone, zone.cityBuilding, column, row) or 1] or level
        local subZone = GetSubZoneText()
        for _, other in ipairs(floors) do
            if other.subZone == subZone then level = other end
        end
    end
    local look = ZoneLook(zone, CITY_LOOKS, "cityLook")
    -- (An open air city has only its cutaway picture: every look shows it.)
    if level == floors[1] and (look.file == "cutaway" or not level.flatTiles[look.file]) then
        zone.cityTilePath, zone.cityFlatTiles = zone.tilePath, zone.flatTiles
    else
        zone.cityTilePath = zone[look.pathField] .. "city" .. level.level .. "_" .. look.file .. "_"
        zone.cityFlatTiles = level.flatTiles[look.file]
    end
    zone.surround, zone.cityLevel = look.surround, level
    return level.level .. "_" .. look.file
end

-- Lays the inside picture (inside from InsideOf, or nil) on a map, top left at
-- (left, top) px, a cell pixelsPerColumn x pixelsPerRow. The texture keeps
-- what it shows and fades to it: leaving fades the last one out.
local function PlaceInside(texture, inside, file, surround, left, top, pixelsPerColumn, pixelsPerRow, elapsed)
    if inside and (inside ~= texture.inside or file ~= texture.file) then
        texture.inside, texture.file, texture.surround = inside, file, surround
        texture:SetTexture(file)
    end
    local step = (elapsed or CAVE_FADE_SECONDS) / CAVE_FADE_SECONDS
    texture.fade = Clamp((texture.fade or 0) + (inside and step or -step), 0, 1)
    if texture.fade == 0 or not texture.inside then
        texture.inside = nil
        texture:Hide()
        return
    end
    local shown = texture.inside
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", texture:GetParent(), "TOPLEFT", left + shown.column * pixelsPerColumn,
        -(top + shown.row * pixelsPerRow))
    texture:SetSize(shown.size * pixelsPerColumn, shown.size * pixelsPerRow)
    texture:SetAlpha(texture.fade)
    texture:Show()
end

-- The picture's top left on the zone map (0-1), and one cell's size there.
local function PictureOnMap(zone)
    local region = zone.region
    local mapWidthYards, mapHeightYards = region.maxY - region.minY, region.maxX - region.minX
    local left = (region.maxY - (zone.worldTop - zone.firstColumn * zone.cellSize)) / mapWidthYards
    local top = (region.maxX - (zone.worldTop - zone.firstRow * zone.cellSize)) / mapHeightYards
    return left, top, zone.cellSize / mapWidthYards, zone.cellSize / mapHeightYards
end

-- The zone's uiMapID (the cooking fires are saved by it).
local function ZoneMapID(zone)
    for mapID, other in pairs(Zones()) do
        if other == zone then return mapID end
    end
end

-- The zone's pins on a map: one texture per spot (made as needed), centered on
-- it; mask: the minimap's round mask, or nil. Caves and fires go first, so a
-- dungeon pin covers them at its door.
local function PlacePins(pins, parent, zone, left, top, pixelsPerColumn, pixelsPerRow, mask)
    if zone.dungeonFloor then
        for _, pin in ipairs(pins) do pin:Hide() end
        return
    end
    local settings = addon.Settings()
    local spots = {}
    local icons = PIN_ICONS[settings.iconStyle]
    local caveCells = CAVE_PIN_YARDS * settings.caveSize * icons.caveScale / zone.cellSize
    for _, cave in ipairs(zone.caves or {}) do
        spots[#spots + 1] = { row = cave.row, column = cave.column, texture = icons.entrance,
            atlas = icons.entranceAtlas, cells = caveCells, isCave = true,
            angle = icons.turned and math.rad(cave.angle) or 0 }
    end
    local fireCells = FIRE_PIN_YARDS / zone.cellSize
    if settings.firePins then
        for _, fire in ipairs(zone.fires or {}) do
            spots[#spots + 1] = { row = fire.row, column = fire.column, texture = PIN_TEXTURES.fire, cells = fireCells }
        end
    end
    if settings.cookingFirePins then
        for _, fire in ipairs(addon.CookingFireSpots(zone, ZoneMapID(zone))) do
            spots[#spots + 1] = { row = fire.row, column = fire.column, texture = PIN_TEXTURES[fire.kind],
                cells = fireCells }
        end
    end
    if settings.dungeonPins then
        for _, entrance in ipairs(zone.dungeons or {}) do
            local atlas = icons.dungeonAtlas
            if atlas and entrance.kind == "raid" then
                atlas = icons.raidAtlas[UnitFactionGroup("player")] or icons.raidAtlas.Neutral
            end
            spots[#spots + 1] = { row = entrance.row, column = entrance.column,
                texture = PIN_TEXTURES[entrance.kind], atlas = atlas,
                cells = PIN_CELLS[entrance.kind] * (atlas and icons.entranceScale[entrance.kind] or 1) }
        end
    end
    for index, spot in ipairs(spots) do
        local pin = pins[index]
        if not pin then
            pin = parent:CreateTexture(nil, "ARTWORK", nil, 4)
            if mask then pin:AddMaskTexture(mask) end
            pins[index] = pin
        end
        ShowPinPicture(pin, spot.texture, spot.atlas)
        pin.isCave = spot.isCave
        -- Spot and own angle (false: upright), for Rotate minimap.
        pin.spotColumn, pin.spotRow = spot.column, spot.row
        pin.ownAngle = spot.isCave and icons.turned and spot.angle or false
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

-- Shared with the wireframe map (WireframeMap.lua).
addon.PlayerCell = PlayerCell
addon.PlayerWorld = PlayerWorld
addon.CurrentZone = CurrentZone
addon.ShowTile = ShowTile
addon.ShowPaintedTile = ShowPaintedTile
addon.PlacePins = PlacePins

-- Neighbors: the next zone's picture under ours -------------------------------

-- A zone picture can end inside the minimap (Orgrimmar's 50 yards past its map,
-- minimap 233): other zones' pictures lie under it, so no empty edge shows.
local NEIGHBOR_YARDS = MINIMAP_YARDS[0] / 2

-- Neighbour search radius: NEIGHBOR_YARDS covers a round or north-up square
-- minimap; a turned square one reaches its corners, sqrt(2) times as far.
local function NeighborYards(turned)
    if minimapSquare and turned then return NEIGHBOR_YARDS * math.sqrt(2) end
    return NEIGHBOR_YARDS
end

-- Preload --------------------------------------------------------------------

-- The game draws nothing until a texture loads its file (a zone's first entry
-- showed bare background for a frame or more), so every zone whose picture
-- holds the player has its files held by unseen textures in advance.
local PRELOAD_SECONDS = 1
local preloadFrame
local preloadTextures = {}
local preloadedZones

local function PreloadTexture(index)
    local texture = preloadTextures[index]
    if not texture then
        texture = preloadFrame:CreateTexture()
        texture:SetAllPoints(preloadFrame)
        preloadTextures[index] = texture
    end
    return texture
end

-- Gives unseen textures the files (tiles, climb paths, fog) of every zone whose
-- picture holds the player; only when those zones or file settings changed.
local function PreloadZonesAtPlayer()
    local worldX, worldY, _, worldMap = UnitPosition("player")
    if not worldX then return end
    local settings = addon.Settings()
    local zoneIDs = {}
    for mapID, zone in pairs(Zones()) do
        if ZoneWorldMap(mapID) == worldMap and PictureDepth(zone, worldX, worldY) >= -NeighborYards(true) then
            zoneIDs[#zoneIDs + 1] = mapID
        end
    end
    table.sort(zoneIDs)
    local wanted = table.concat(zoneIDs, ",") .. (settings.coloredTrees and " trees" or "")
        .. (settings.fogOfWar and " fog" or "")
    if wanted == preloadedZones then return end
    preloadedZones = wanted
    local index = 0
    for _, mapID in ipairs(zoneIDs) do
        local zone = Zones()[mapID]
        for tileRow = 0, zone.tileRows - 1 do
            for tileColumn = 0, zone.tileColumns - 1 do
                local key = tileRow .. "_" .. tileColumn
                if not (zone.flatTiles and zone.flatTiles[key]) then
                    index = index + 1
                    ShowPaintedTile(PreloadTexture(index), zone, tileRow, tileColumn)
                end
                if zone.climbTiles and zone.climbTiles[key] then
                    index = index + 1
                    PreloadTexture(index):SetTexture(zone.climbTilePath .. "climb_" .. key)
                end
            end
        end
        if settings.fogOfWar and not zone.battleground then
            for _, fogFile in ipairs({ "_explorable.png", "_color.png" }) do
                index = index + 1
                PreloadTexture(index):SetTexture(FOG_FOLDER .. "Zone" .. mapID .. fogFile)
            end
        end
    end
    for unused = index + 1, #preloadTextures do preloadTextures[unused]:SetTexture(nil) end
end

-- With the Vagrant Map on, once every PRELOAD_SECONDS.
local function ShowPreload()
    if not preloadFrame then
        preloadFrame = CreateFrame("Frame", nil, UIParent)
        preloadFrame:SetSize(1, 1)
        preloadFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT")
        preloadFrame:SetAlpha(0)
        local sincePreload = PRELOAD_SECONDS
        preloadFrame:SetScript("OnUpdate", function(_, elapsed)
            sincePreload = sincePreload + elapsed
            if sincePreload < PRELOAD_SECONDS then return end
            sincePreload = 0
            PreloadZonesAtPlayer()
        end)
    end
    preloadFrame:SetShown(addon.PaintsAnyMap())
    preloadedZones = nil
end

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
            ShowPaintedTile(tile, zone, tileRow, tileColumn)
            tile.tileRow, tile.tileColumn = tileRow, tileColumn
            tile:Show()
        end
    end
    -- Climb path tiles: only where a line runs, over the same-key tile.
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
                    climbTile = canvas:CreateTexture(nil, "ARTWORK", nil, 2)
                    climbTile:AddMaskTexture(overlay.mask)
                    climbTiles[index] = climbTile
                end
                climbTile:SetTexture(zone.climbTilePath .. "climb_" .. key)
                climbTile.tileRow, climbTile.tileColumn = tileRow, tileColumn
                climbTile:Show()
            end
        end
    end
end

local function HideGameGround()
    if groundBefore ~= nil then return end
    groundBefore = C_Minimap.GetDrawGroundTextures()
    C_Minimap.SetDrawGroundTextures(false)
end

local function RestoreGameGround()
    if groundBefore == nil then return end
    C_Minimap.SetDrawGroundTextures(groundBefore)
    groundBefore = nil
end

-- Under (true): picture below the game minimap, its ground hidden, its arrow
-- shown; the game still draws blips and border and hides its indoor picture.
-- Over (false): our picture as its child above it, our arrow, ground back.
local function SetUnderGameMinimap(under)
    if overlay.underGame == under then return end
    overlay.underGame = under
    if under then
        overlay:SetFrameStrata("BACKGROUND")
        HideGameGround()
    else
        overlay:SetFrameStrata(Minimap:GetFrameStrata())
        overlay:SetFrameLevel(Minimap:GetFrameLevel() + 5)
        RestoreGameGround()
    end
    arrow:SetShown(not under)
end

-- Rotate minimap on: the turn (radians, counterclockwise as SetRotation) that
-- puts the player's facing up; 0 with it off.
local function MinimapTurn()
    if GetCVar("rotateMinimap") ~= "1" then return 0 end
    return -(GetPlayerFacing() or 0)
end

-- Frames can't turn, textures can: places a texture with its middle at (column,
-- row) around the player, turned by turn; its picture turned turn + ownAngle
-- (nil: upright, as the game's blips).
local function TurnAroundPlayer(texture, column, row, playerColumn, playerRow, pixelsPerCell, turn, ownAngle)
    local right, up = (column - playerColumn) * pixelsPerCell, (playerRow - row) * pixelsPerCell
    local cosine, sine = math.cos(turn), math.sin(turn)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", overlay, "CENTER", right * cosine - up * sine, right * sine + up * cosine)
    texture:SetRotation(ownAngle and turn + ownAngle or 0)
end

-- Puts other zones' tiles in the minimap view under the current zone's, scaled
-- to its cells. An outdoor city (drawnOverZone: clear outside its walls) goes
-- over the zone instead, so both sides of the border match. Rest hidden.
local function PlaceNeighbors(zone, zoneID, column, row, pixelsPerCell, turn)
    if zone.dungeonFloor then
        for _, tile in ipairs(neighborTiles) do tile:Hide() end
        return
    end
    local settings = addon.Settings()
    local worldMap = ZoneWorldMap(zoneID)
    local reach = NeighborYards(turn ~= 0) / zone.cellSize
    local index = 0
    for mapID, neighbor in pairs(Zones()) do
        if mapID ~= zoneID and ZoneWorldMap(mapID) == worldMap and not neighbor.dungeonFloor
            and neighbor.worldTop == zone.worldTop then
            local scale = neighbor.cellSize / zone.cellSize
            local tileSize = neighbor.tileSize * scale
            local shiftColumn = neighbor.firstColumn * scale - zone.firstColumn
            local shiftRow = neighbor.firstRow * scale - zone.firstRow
            for tileRow = 0, neighbor.tileRows - 1 do
                for tileColumn = 0, neighbor.tileColumns - 1 do
                    local left = shiftColumn + tileColumn * tileSize
                    local top = shiftRow + tileRow * tileSize
                    if left < column + reach and left + tileSize > column - reach
                        and top < row + reach and top + tileSize > row - reach then
                        index = index + 1
                        local tile = neighborTiles[index]
                        if not tile then
                            tile = canvas:CreateTexture(nil, "ARTWORK")
                            tile:AddMaskTexture(overlay.mask)
                            neighborTiles[index] = tile
                        end
                        tile:SetDrawLayer("ARTWORK", neighbor.drawnOverZone and 1 or -1)
                        -- Same key (settings included): file not set again.
                        local source = mapID .. "_" .. tileRow .. "_" .. tileColumn
                            .. (settings.coloredTrees and "t" or "")
                        if tile.source ~= source then
                            tile.source = source
                            ShowPaintedTile(tile, neighbor, tileRow, tileColumn)
                        end
                        if turn ~= 0 then
                            TurnAroundPlayer(tile, left + tileSize / 2, top + tileSize / 2,
                                column, row, pixelsPerCell, turn, 0)
                        else
                            tile:ClearAllPoints()
                            tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", left * pixelsPerCell, -top * pixelsPerCell)
                            tile:SetRotation(0)
                        end
                        local size = tileSize * pixelsPerCell + (turn ~= 0 and 1 or 0)
                        tile:SetSize(size, size)
                        tile:Show()
                    end
                end
            end
        end
    end
    for unused = index + 1, #neighborTiles do neighborTiles[unused]:Hide() end
end

-- Whether the inside view covers the cell: a cave view its whole picture, a
-- building view its floor box (see-through around the building).
local function InsideCovers(inside, column, row)
    if not inside then return false end
    if inside.exits then
        return column >= inside.column and column <= inside.column + inside.size
            and row >= inside.row and row <= inside.row + inside.size
    end
    return column >= inside.floorLeft and column <= inside.floorRight
        and row >= inside.floorTop and row <= inside.floorBottom
end

-- Mask follows GetMinimapShape (set by whatever reshapes the minimap): square
-- on "SQUARE", round otherwise. Set again only when the shape changed.
local function ApplyMinimapShape()
    local square = GetMinimapShape ~= nil and GetMinimapShape() == "SQUARE"
    if square == minimapSquare then return end
    minimapSquare = square
    if square then
        overlay.mask:SetTexture(SQUARE_MASK, "CLAMP", "CLAMP")
    else
        overlay.mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    end
end

local function Follow(_, elapsed)
    ApplyMinimapShape()
    local zone, mapID = addon.DungeonZone()
    if not zone then zone, mapID = CurrentZone() end
    local column, row
    if zone then column, row = PlayerCell(zone, mapID) end
    if not column then
        SetUnderGameMinimap(false)
        view:Hide()
        return
    end
    if shownZoneID ~= mapID then insideMinimap.inside, insideMinimap.fade = nil, 0 end
    local cityKey = zone.cityFloors and ChooseCityPicture(zone, column, row)
    if cityKey ~= shownCityKey then shownZoneID, shownCityKey = nil, cityKey end
    ShowZoneTiles(zone, mapID)
    view:Show()
    local minimapYards = MinimapYards()
    local pixelsPerCell = overlay:GetWidth() / (EasedMinimapYards(minimapYards, elapsed) / zone.cellSize)
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", overlay, "CENTER", -column * pixelsPerCell, row * pixelsPerCell)
    canvas:SetSize(zone.width * pixelsPerCell, zone.height * pixelsPerCell)
    -- Rotate minimap on: each texture is turned around the player.
    local turn = MinimapTurn()
    -- Turned tiles a pixel bigger, so no hairline shows between them.
    local tileSize = zone.tileSize * pixelsPerCell + (turn ~= 0 and 1 or 0)
    for _, tileList in ipairs({ tiles, climbTiles }) do
        for _, tile in ipairs(tileList) do
            if tile:IsShown() then
                if turn ~= 0 then
                    TurnAroundPlayer(tile, (tile.tileColumn + 0.5) * zone.tileSize,
                        (tile.tileRow + 0.5) * zone.tileSize, column, row, pixelsPerCell, turn, 0)
                else
                    tile:ClearAllPoints()
                    tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", tile.tileColumn * tileSize, -tile.tileRow * tileSize)
                    tile:SetRotation(0)
                end
                tile:SetSize(tileSize, tileSize)
            end
        end
    end
    PlaceNeighbors(zone, mapID, column, row, pixelsPerCell, turn)
    local inside, file, surround = InsideOf(zone, column, row, ZoneLook(zone, CAVE_VIEW_LOOKS, "caveInsideLook"),
        ZoneLook(zone, BUILDING_VIEW_LOOKS, "buildingInsideLook"))
    PlaceInside(insideMinimap, inside, file, surround, 0, 0, pixelsPerCell, pixelsPerCell, elapsed)
    local shownInside = insideMinimap:IsShown() and insideMinimap.inside
    if shownInside then
        local middle = shownInside.size / 2
        if turn ~= 0 then
            TurnAroundPlayer(insideMinimap, shownInside.column + middle, shownInside.row + middle, column, row,
                pixelsPerCell, turn, 0)
        else
            insideMinimap:SetRotation(0)
        end
    end
    PlacePins(minimapPins, canvas, zone, 0, 0, pixelsPerCell, pixelsPerCell, overlay.mask)
    if turn ~= 0 then
        for _, pin in ipairs(minimapPins) do
            if pin:IsShown() then
                TurnAroundPlayer(pin, pin.spotColumn, pin.spotRow, column, row, pixelsPerCell, turn,
                    pin.ownAngle)
            end
        end
    end
    -- In a cave the fade dips through the rock (in a building, its surround):
    -- outdoors fades out in the first half, the inside in during the second.
    -- Both at once showed the view's square.
    local inCave = insideMinimap:IsShown() and insideMinimap.fade or 0
    if inCave > 0 then
        caveZoomSettling = true
    elseif minimapZoom.progress == 1 and not IsIndoors() then
        caveZoomSettling = false
    end
    if not (IsIndoors() or caveZoomSettling) then outdoorMinimapYards = minimapYards end
    SetUnderGameMinimap(CAN_HIDE_GROUND)
    -- Smooth entry (seamlessTransition): the inside view fades in over the
    -- outdoors, which shows around its see-through edges; no colour dip.
    local seamless = addon.Settings().seamlessTransition
    local outdoorFade, caveFade = math.min(1, inCave * 2), math.max(0, inCave * 2 - 1)
    if seamless then outdoorFade, caveFade = 0, inCave end
    insideMinimap:SetAlpha(caveFade)
    for _, tileList in ipairs({ tiles, neighborTiles }) do
        for _, tile in ipairs(tileList) do tile:SetAlpha(1 - outdoorFade) end
    end
    -- Cave pins turn into the exit pins over them: kept at exit pin size,
    -- fading out late (through the rock they flashed). Others fade with the
    -- picture; smooth entry: only those the inside view covers.
    local minimapSettings = addon.Settings()
    local icons = PIN_ICONS[minimapSettings.iconStyle]
    local exitPinSize = CAVE_PIN_YARDS * minimapSettings.caveSize * icons.caveScale * overlay:GetWidth()
        / OutdoorMinimapYards()
    for _, pin in ipairs(minimapPins) do
        if seamless and not InsideCovers(shownInside, pin.spotColumn, pin.spotRow) then
            pin:SetAlpha(1)
        elseif pin.isCave then
            pin:SetAlpha(1 - inCave ^ 3)
            if caveZoomSettling then pin:SetSize(exitPinSize, exitPinSize) end
        else
            pin:SetAlpha(1 - inCave)
        end
    end
    for _, climbTile in ipairs(climbTiles) do
        climbTile:SetAlpha(minimapSettings.climbPathsOpacity * (1 - outdoorFade))
    end
    -- Ways out: the cave's pin at each mouth, tan and dark swapped, as big as
    -- outdoor cave pins (the minimap zooms in indoors). Passages have none.
    local exits = shownInside and not shownInside.passage and shownInside.exits or {}
    for index, caveExitSpot in ipairs(exits) do
        local caveExit = caveExits[index]
        if not caveExit then
            caveExit = canvas:CreateTexture(nil, "ARTWORK", nil, 4)
            caveExit:AddMaskTexture(overlay.mask)
            caveExits[index] = caveExit
        end
        caveExit:SetSize(exitPinSize, exitPinSize)
        ShowPinPicture(caveExit, icons.exit, icons.exitAtlas)
        local exitAngle = icons.turned and math.rad(caveExitSpot.angle) or nil
        if turn ~= 0 then
            TurnAroundPlayer(caveExit, caveExitSpot.column, caveExitSpot.row, column, row, pixelsPerCell, turn,
                exitAngle)
        else
            caveExit:ClearAllPoints()
            caveExit:SetPoint("CENTER", canvas, "TOPLEFT", caveExitSpot.column * pixelsPerCell,
                -caveExitSpot.row * pixelsPerCell)
            caveExit:SetRotation(exitAngle or 0)
        end
        caveExit:SetAlpha(inCave)
        caveExit:Show()
    end
    for index = #exits + 1, #caveExits do caveExits[index]:Hide() end
    local around, ground = insideMinimap.surround, zone.surround or BACKGROUND
    view.background:SetColorTexture(Lerp(ground.red, around.red, outdoorFade),
        Lerp(ground.green, around.green, outdoorFade), Lerp(ground.blue, around.blue, outdoorFade))
    ApplyGrain(grainMinimap, canvas)
    local facing = GetPlayerFacing()
    -- Our arrow shows only where the game's can't (no SetDrawGroundTextures);
    -- on a turned map it points up.
    if facing then arrow:SetRotation(facing + turn) end
end

local function Build()
    overlay = CreateFrame("Frame", nil, Minimap)
    overlay:SetAllPoints(Minimap)
    overlay:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    overlay:SetClipsChildren(true)
    overlay.mask = overlay:CreateMaskTexture()
    overlay.mask:SetAllPoints(overlay)
    ApplyMinimapShape()
    -- Everything drawn: hidden off our zones so the game minimap shows. The
    -- overlay itself stays shown, its OnUpdate notices when we are back.
    view = CreateFrame("Frame", nil, overlay)
    view:SetAllPoints(overlay)
    view.background = view:CreateTexture(nil, "BACKGROUND")
    view.background:SetAllPoints(view)
    view.background:SetColorTexture(BACKGROUND.red, BACKGROUND.green, BACKGROUND.blue)
    view.background:AddMaskTexture(overlay.mask)
    canvas = CreateFrame("Frame", nil, view)
    -- Grain over the tiles, inside the minimap mask, darkening what is under.
    grainMinimap = canvas:CreateTexture(nil, "OVERLAY")
    grainMinimap:AddMaskTexture(overlay.mask)
    -- In-cave or in-building view: over picture and climb paths, under pins.
    insideMinimap = canvas:CreateTexture(nil, "ARTWORK", nil, 3)
    insideMinimap:AddMaskTexture(overlay.mask)
    insideMinimap.surround = BACKGROUND
    -- Own frame above the canvas: a child frame draws over parent textures.
    local arrowFrame = CreateFrame("Frame", nil, view)
    arrowFrame:SetAllPoints(overlay)
    arrowFrame:SetFrameLevel(canvas:GetFrameLevel() + 1)
    arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture(ARROW_TEXTURE, "CLAMP", "CLAMP", "TRILINEAR")
    arrow:SetSnapToPixelGrid(false)
    arrow:SetTexelSnappingBias(0)
    arrow:SetSize(ARROW_SIZE, ARROW_SIZE)
    arrow:SetPoint("CENTER", overlay, "CENTER")
    overlay:SetScript("OnUpdate", Follow)
end

local function ShowOnMinimap()
    if not addon.Settings().vagrantMapOnMinimap then
        if overlay then
            SetUnderGameMinimap(false)
            overlay:Hide()
        end
        return
    end
    if not overlay then Build() end
    overlay:Show()
    shownZoneID = nil  -- a setting changed: show the tiles again
    Follow()
end

-- The game ground setting may outlive the session: restored at logout/reload.
local logoutFrame = CreateFrame("Frame")
logoutFrame:RegisterEvent("PLAYER_LOGOUT")
logoutFrame:SetScript("OnEvent", RestoreGameGround)

-- Zone map (Shift+M) -------------------------------------------------------

-- A data provider: the map's own way to add a layer. It draws in the fog of
-- war level, which this map doesn't use: above the map art and the explored
-- areas, below every dot.
local zoneMapMixin = CreateFromMixins(MapCanvasDataProviderMixin)

function zoneMapMixin:OnAdded(map)
    MapCanvasDataProviderMixin.OnAdded(self, map)
    local mapCanvas = map:GetCanvas()
    self.layer = CreateFrame("Frame", nil, mapCanvas)
    self.layer:SetAllPoints(mapCanvas)
    self.layer:SetFrameLevel(map:GetPinFrameLevelsManager():GetValidFrameLevel("PIN_FRAME_LEVEL_FOG_OF_WAR"))
    self.layer:SetClipsChildren(true)
    -- Hidden until RefreshAllData finds one of our zones (no map set yet).
    self.layer:Hide()
    -- Our own frame hears it: the map's provider events write the map's own
    -- tables, which would taint it.
    self.layer:SetScript("OnEvent", function() self:RefreshAllData() end)
    if not self.isWorldMap then
        self.layer:SetScript("OnUpdate", function(_, elapsed) self:FollowPlayer(elapsed) end)
    end
    self.background = self.layer:CreateTexture(nil, "BACKGROUND")
    self.background:SetAllPoints(self.layer)
    -- Fog over the picture (BORDER: above tiles, below discovered copies).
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
    self.climbTiles = {}
    self.cityNames = {}
    -- One per discovered art piece: its mask, our tile copies under it.
    self.exploredPieces = {}
    self.pins = {}
    self.grain = self.layer:CreateTexture(nil, "OVERLAY")
    self.inside = self.layer:CreateTexture(nil, "ARTWORK", nil, 2)
    -- In a dungeon: the player's dot (the game draws none) and a watch showing
    -- the floor when known or changed, whatever map the game set (none there).
    self.dot = self.layer:CreateTexture(nil, "OVERLAY", nil, 1)
    self.dot:SetSize(DUNGEON_DOT_SIZE, DUNGEON_DOT_SIZE)
    self.dot:SetColorTexture(1, 0.82, 0.25)
    self.dot:SetSnapToPixelGrid(false)
    self.dot:SetTexelSnappingBias(0)
    local dotMask = self.layer:CreateMaskTexture()
    dotMask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    dotMask:SetAllPoints(self.dot)
    dotMask:SetSnapToPixelGrid(false)
    dotMask:SetTexelSnappingBias(0)
    self.dot:AddMaskTexture(dotMask)
    self.watch = CreateFrame("Frame", nil, map)
    self.watch:SetScript("OnUpdate", function() self:WatchDungeon() end)
end

-- A new area discovered while the zone map is open.
function zoneMapMixin:OnShow()
    self.layer:RegisterEvent("MAP_EXPLORATION_UPDATED")
    self:ApplyDefaultZoom()
end

function zoneMapMixin:OnHide()
    self.layer:UnregisterEvent("MAP_EXPLORATION_UPDATED")
    self.dungeonMapID = nil
end

-- One of our tiles on the zone map: file (or flat colour) at its place, px.
local function PlaceZoneMapTile(tile, zone, place, layer, tileWidth, tileHeight)
    ShowPaintedTile(tile, zone, place.row, place.column)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer, "TOPLEFT", place.left, -place.top)
    tile:SetSize(tileWidth, tileHeight)
    tile:Show()
end

-- A climb path tile over the picture tile at place where a line runs (Climb
-- paths on); hidden otherwise.
local function PlaceZoneMapClimbTile(tile, zone, place, layer, tileWidth, tileHeight)
    local settings = addon.Settings()
    local key = place.row .. "_" .. place.column
    if not (settings.climbPaths and zone.climbTiles and zone.climbTiles[key]) then
        tile:Hide()
        return
    end
    tile:SetTexture(zone.climbTilePath .. "climb_" .. key)
    tile:SetAlpha(settings.climbPathsOpacity)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer, "TOPLEFT", place.left, -place.top)
    tile:SetSize(tileWidth, tileHeight)
    tile:Show()
end

-- Smallest power-of-two file side (16 at least) holding this many pixels: the
-- game stores its art pieces in such files, the rest left empty.
local function FileSide(pixels)
    local side = 16
    while side < pixels do side = side * 2 end
    return side
end

-- The continent a zone map is on (places the neighbours' pieces), or nil.
local function ContinentOf(mapID)
    local info = C_Map.GetMapInfo(mapID)
    while info and info.mapType ~= Enum.UIMapType.Continent do
        info = info.parentMapID and C_Map.GetMapInfo(info.parentMapID)
    end
    return info and info.mapID
end

-- Zone maps whose rectangle overlaps this one's, this one first, each with its
-- rectangle on this map (0-1, may run past). Their discovered parts show here.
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

-- Discovered parts of the map and its neighbours, as MapExplorationDataProvider
-- draws them: one entry per art tile, in this map's canvas pixels. Areas shown
-- only under the mouse are left out.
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
                                -- Mask coords end mid last art pixel, so
                                -- the empty file rest won't fade the edge.
                                maskRight = (width - 0.5) / FileSide(width),
                                maskBottom = (height - 0.5) / FileSide(height) }
                        end
                    end
                end
            end
        end
    end
    return pieces
end

-- A copy of a tile at place, cut to a discovered piece's box (rect + margin).
local function CutToPiece(tile, place, box, layer, tileWidth, tileHeight)
    local left = math.max(place.left, box.left)
    local right = math.min(place.left + tileWidth, box.right)
    local top = math.max(place.top, box.top)
    local bottom = math.min(place.top + tileHeight, box.bottom)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer, "TOPLEFT", left, -top)
    tile:SetSize(right - left, bottom - top)
    tile:SetTexCoord((left - place.left) / tileWidth, (right - place.left) / tileWidth,
        (top - place.top) / tileHeight, (bottom - place.top) / tileHeight)
end

-- Fog of war: each discovered piece's art masks copies of the tiles it
-- touches (and their climb path tiles).
function zoneMapMixin:ShowExplored(zone, places, tileWidth, tileHeight)
    local index = 0
    -- Each piece's copies reach two fog mask texels past it (where its clamped
    -- edge runs on): the fog's soft edge at a zone rectangle's end stays under
    -- them, and neighbouring pieces' copies overlap.
    local mapWidth, mapHeight = self:GetMap():GetCanvas():GetSize()
    local marginX, marginY = 2 * mapWidth / FOG_MASK_TEXELS, 2 * mapHeight / FOG_MASK_TEXELS
    for _, piece in ipairs(ExploredPieces(self:GetMap())) do
        local box = { left = piece.left - marginX, right = piece.left + piece.width + marginX,
            top = piece.top - marginY, bottom = piece.top + piece.height + marginY }
        local touched = {}
        for _, place in ipairs(places) do
            if place.left < box.right and box.left < place.left + tileWidth
                and place.top < box.bottom and box.top < place.top + tileHeight then
                touched[#touched + 1] = place
            end
        end
        -- A piece past the picture (far in a neighbour zone) shows nothing.
        if #touched > 0 then
            index = index + 1
            local slot = self.exploredPieces[index]
            if not slot then
                slot = { mask = self.layer:CreateMaskTexture(), tiles = {}, climbTiles = {} }
                self.exploredPieces[index] = slot
            end
            -- Mask clamped (not faded) at its edges: a fading edge left a
            -- line of fog where two pieces meet, wide on a city map.
            slot.mask:SetTexture(piece.file, "CLAMP", "CLAMP")
            slot.mask:SetTexCoord(0, piece.maskRight, 0, piece.maskBottom)
            slot.mask:ClearAllPoints()
            slot.mask:SetPoint("TOPLEFT", self.layer, "TOPLEFT", piece.left, -piece.top)
            slot.mask:SetSize(piece.width, piece.height)
            for count, place in ipairs(touched) do
                local tile = slot.tiles[count]
                if not tile then
                    tile = self.layer:CreateTexture(nil, "ARTWORK")
                    tile:AddMaskTexture(slot.mask)
                    slot.tiles[count] = tile
                end
                PlaceZoneMapTile(tile, zone, place, self.layer, tileWidth, tileHeight)
                CutToPiece(tile, place, box, self.layer, tileWidth, tileHeight)
                local climbTile = slot.climbTiles[count]
                if not climbTile then
                    climbTile = self.layer:CreateTexture(nil, "ARTWORK", nil, 1)
                    climbTile:AddMaskTexture(slot.mask)
                    slot.climbTiles[count] = climbTile
                end
                PlaceZoneMapClimbTile(climbTile, zone, place, self.layer, tileWidth, tileHeight)
                CutToPiece(climbTile, place, box, self.layer, tileWidth, tileHeight)
            end
        end
    end
end

function zoneMapMixin:RefreshAllData()
    local map = self:GetMap()
    local dungeon, dungeonKey = addon.DungeonZone()
    -- The dungeon on the map shown when the floor came; another map browsed
    -- to shows as it is.
    if dungeon and self.dungeonMapID and self.dungeonMapID ~= map:GetMapID() then dungeon = nil end
    if dungeon then self.dungeonMapID = map:GetMapID() else self.shownFloor = nil end
    local zone = dungeon or Zones()[map:GetMapID()]
    local settings = addon.Settings()
    self.dungeon, self.dungeonKey = nil, dungeonKey
    self.dot:Hide()
    for _, tile in ipairs(self.tiles) do tile:Hide() end
    for _, tile in ipairs(self.climbTiles) do tile:Hide() end
    for _, slot in ipairs(self.exploredPieces) do
        for _, tile in ipairs(slot.tiles) do tile:Hide() end
        for _, tile in ipairs(slot.climbTiles) do tile:Hide() end
    end
    for _, pin in ipairs(self.pins) do pin:Hide() end
    for _, label in ipairs(self.cityNames) do label:Hide() end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    -- No canvas size while the map loads (fog coords would divide by zero):
    -- OnCanvasSizeChanged draws it. OpenMapLayer.lua draws over OpenMap's
    -- stitched map; it loads later, so the first refresh lacks it.
    local stitched = addon.OpenMapStitched and addon.OpenMapStitched()
    local shownOnThisMap = (self.isWorldMap and settings.worldMap and not stitched)
        or (not self.isWorldMap and settings.vagrantMapOnZoneMap)
    if not (shownOnThisMap and zone and mapWidth > 0) then
        self.layer:Hide()
        return
    end
    if dungeon then
        self:ShowDungeon(dungeon, mapWidth, mapHeight)
        return
    end
    self.cityKey = zone.cityFloors and ChooseCityPicture(zone, PlayerCell(zone, map:GetMapID()))
    local background = zone.surround or BACKGROUND
    self.background:SetColorTexture(background.red, background.green, background.blue)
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
        -- Over the picture, under the fog (discovered copies have their own).
        local climbTile = self.climbTiles[index] or self.layer:CreateTexture(nil, "BACKGROUND", nil, 2)
        self.climbTiles[index] = climbTile
        PlaceZoneMapClimbTile(climbTile, zone, place, self.layer, tileWidth, tileHeight)
    end
    local fogOfWar = settings.fogOfWar and not zone.battleground
    for _, texture in ipairs(self.fogTextures) do texture:SetShown(fogOfWar) end
    if fogOfWar then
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
    self:ShowCityNames(zone)
    self.inside.inside, self.inside.fade = nil, 0
    self:PlaceInside()
    ApplyGrain(self.grain, self.layer)
    self:OnGlobalAlphaChanged()
    self.layer:Show()
end

-- A dungeon floor on the zone or world map: whole floor fitted, surround colour
-- around, no fog (the game keeps none for dungeons) and no pins.
function zoneMapMixin:ShowDungeon(zone, mapWidth, mapHeight)
    local scale = math.min(mapWidth / zone.width, mapHeight / zone.height)
    local left, top = (mapWidth - zone.width * scale) / 2, (mapHeight - zone.height * scale) / 2
    local tileSide = zone.tileSize * scale
    local index = 0
    for tileRow = 0, zone.tileRows - 1 do
        for tileColumn = 0, zone.tileColumns - 1 do
            index = index + 1
            local tile = self.tiles[index] or self.layer:CreateTexture(nil, "BACKGROUND", nil, 1)
            self.tiles[index] = tile
            PlaceZoneMapTile(tile, zone, { row = tileRow, column = tileColumn, left = left + tileColumn * tileSide,
                top = top + tileRow * tileSide }, self.layer, tileSide, tileSide)
        end
    end
    for _, texture in ipairs(self.fogTextures) do texture:Hide() end
    self.inside.inside, self.inside.fade = nil, 0
    self.inside:Hide()
    local surround = zone.surround
    self.background:SetColorTexture(surround.red, surround.green, surround.blue)
    self.dungeon = { zone = zone, left = left, top = top, scale = scale }
    -- A new floor shows whole. After self.dungeon is set, else ResetZoom's hook
    -- zooms in on the player outside again. Not on the world map: zoom written
    -- by our code taints it (see AddZoomLevels).
    if self.shownFloor ~= zone.dungeonFloor and not self.isWorldMap then
        self:GetMap().ScrollContainer:ResetZoom()
        self.shownFloor = zone.dungeonFloor
    end
    self:PlaceDungeonPlayer()
    ApplyGrain(self.grain, self.layer)
    self:OnGlobalAlphaChanged()
    self.layer:Show()
end

function zoneMapMixin:PlaceDungeonPlayer()
    local shown = self.dungeon
    local column, row = PlayerCell(shown.zone)
    self.dot:SetShown(column ~= nil)
    if not column then return end
    self.dot:ClearAllPoints()
    self.dot:SetPoint("CENTER", self.layer, "TOPLEFT", shown.left + column * shown.scale,
        -(shown.top + row * shown.scale))
end

-- Each zone map frame: the dungeon floor follows the player's floor.
function zoneMapMixin:WatchDungeon()
    local _, key = addon.DungeonZone()
    if key ~= self.dungeonKey then self:RefreshAllData() end
    if self.dungeon then self:PlaceDungeonPlayer() end
end

-- Yards per screen pixel on the zone map at a canvas scale.
local function ZoneMapYardsPerScreenPixel(scroll, zone, scale)
    local zoneWidthYards = zone.region.maxY - zone.region.minY
    return zoneWidthYards / (scroll.Child:GetWidth() * scale * scroll:GetEffectiveScale())
end

-- Centers the zone map on the player, zoneMapZoomOut times out from minimap.
function zoneMapMixin:ApplyDefaultZoom()
    local settings = addon.Settings()
    local map = self:GetMap()
    local mapID = map:GetMapID()
    local zone = Zones()[mapID]
    if self.isWorldMap or self.dungeon or not (settings.vagrantMapOnZoneMap and zone and map:IsVisible()) then
        return
    end
    local playerX, playerY = PlayerOnZoneMap(zone, mapID)
    if not playerX then return end
    local scroll = map.ScrollContainer
    local wantedYardsPerPixel = MinimapYardsPerScreenPixel() * settings.zoneMapZoomOut
    local scale = ZoneMapYardsPerScreenPixel(scroll, zone, 1) / wantedYardsPerPixel
    scale = Clamp(scale, scroll:GetScaleForMinZoom(), scroll:GetScaleForMaxZoom())
    scroll:InstantPanAndZoom(scale, playerX, playerY, true)
    self.followedX, self.followedY = playerX, playerY
end

-- The inside the player is in, on the zone map too, seen from further out.
function zoneMapMixin:PlaceInside(elapsed)
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    if not zone or self.dungeon then return end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    local left, top, cellWidth, cellHeight = PictureOnMap(zone)
    local column, row = PlayerCell(zone, map:GetMapID())
    -- No zone map look without Vagrant Maps Extras (or this zone in it).
    local buildingLook = zone[BUILDING_ZONE_MAP_LOOK.pathField] and BUILDING_ZONE_MAP_LOOK or nil
    local inside, file = InsideOf(zone, column, row, ZoneLook(zone, CAVE_LOOKS, "zoneMapCaveLook"), buildingLook)
    PlaceInside(self.inside, inside, file, nil, left * mapWidth, top * mapHeight,
        cellWidth * mapWidth, cellHeight * mapHeight, elapsed)
end

-- Each frame: the inside follows the player in and out; once the player moves,
-- the map pans to them. Standing still leaves it where a drag put it.
function zoneMapMixin:FollowPlayer(elapsed)
    if self.dungeon then return end
    self:ShowZoneByPlace()
    self:PlaceInside(elapsed)
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    if not zone then return end
    if zone.cityFloors and ChooseCityPicture(zone, PlayerCell(zone, map:GetMapID())) ~= self.cityKey then
        self:RefreshAllData()
    end
    local playerX, playerY = PlayerOnZoneMap(zone, map:GetMapID())
    if not playerX or (playerX == self.followedX and playerY == self.followedY) then return end
    self.followedX, self.followedY = playerX, playerY
    local scroll = map.ScrollContainer
    scroll:SetPanTarget(Clamp(playerX, scroll.scrollXExtentsMin, scroll.scrollXExtentsMax),
        Clamp(playerY, scroll.scrollYExtentsMin, scroll.scrollYExtentsMax))
end

-- Where the game names no zone (a flight between zones), show the zone under
-- the player as the minimap does. The game sets its map only on a zone name
-- change (to the continent if none) and keeps the old zone until then.
function zoneMapMixin:ShowZoneByPlace()
    local map = self:GetMap()
    if self.isWorldMap or not addon.Settings().vagrantMapOnZoneMap or GameZone() then return end
    local _, zoneID = ZoneByPlace()
    if zoneID and map:GetMapID() ~= zoneID then map:SetMapID(zoneID) end
end

-- An underground city's part names (City names; zone.cityNames) for the level
-- shown, a surface level its own. Same size on screen at any zoom.
function zoneMapMixin:ShowCityNames(zone)
    if not (zone.cityNames and zone.cityLevel and addon.Settings().cityNames) then return end
    local surfaceLevel = zone.cityLevel.subZone and zone.cityLevel.level
    local share = math.min(1, self:GetMap():GetCanvasContainer():GetWidth() / UIParent:GetWidth())
    local sizes = {}
    for index, size in ipairs(CITY_NAME_SIZES) do
        sizes[index] = math.max(CITY_NAME_MIN_SIZE, math.floor(size * share + 0.5))
    end
    local index = 0
    for _, name in ipairs(zone.cityNames) do
        if name.level == surfaceLevel then
            index = index + 1
            local label = self.cityNames[index]
            if not label then
                label = self.layer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                label:SetTextColor(CITY_NAME_PAPER[1], CITY_NAME_PAPER[2], CITY_NAME_PAPER[3])
                label:SetShadowColor(CITY_NAME_INK[1], CITY_NAME_INK[2], CITY_NAME_INK[3], 1)
                label:SetShadowOffset(1, -1)
                self.cityNames[index] = label
            end
            label:SetFont(GameFontNormal:GetFont(), name.small and sizes[2] or sizes[1], "OUTLINE")
            label:SetText((name.name:upper():gsub(" ", "\n")))
            label.zone, label.spot = zone, name
            label:Show()
        end
    end
    self:PlaceCityNames()
end

function zoneMapMixin:PlaceCityNames()
    local map = self:GetMap()
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    local scale = 1 / map:GetCanvasScale()
    for _, label in ipairs(self.cityNames) do
        if label:IsShown() then
            local left, top, cellWidth, cellHeight = PictureOnMap(label.zone)
            label:SetScale(scale)
            label:ClearAllPoints()
            label:SetPoint("CENTER", self.layer, "TOPLEFT", (left + label.spot.column * cellWidth) * mapWidth / scale,
                -(top + label.spot.row * cellHeight) * mapHeight / scale)
        end
    end
end

function zoneMapMixin:OnCanvasScaleChanged() self:PlaceCityNames() end
function zoneMapMixin:OnMapChanged() self:RefreshAllData() end
function zoneMapMixin:OnCanvasSizeChanged() self:RefreshAllData() end

-- The map's own see-through setting (its Opacity slider).
function zoneMapMixin:OnGlobalAlphaChanged()
    self.layer:SetAlpha(self:GetMap():GetGlobalAlpha())
end

-- Two copies of the mixin (made once all methods exist): the zone map (Shift+M)
-- follows the player; the world map (M) shows the whole zone the game set.
zoneMapProvider = CreateFromMixins(zoneMapMixin)
local worldMapProvider = CreateFromMixins(zoneMapMixin)
worldMapProvider.isWorldMap = true

-- Post-hook on the zone map's zoom levels: more wheel steps on our zones. Not
-- the world map: our tables there taint its code, and closing it then blocks
-- SetPreferredGamepadInteractTarget (taint log). It keeps the game's steps.
local function AddZoomLevels(scroll)
    if not (Zones()[scroll.mapID] and addon.Settings().vagrantMapOnZoneMap) then return end
    local levels = scroll.zoomLevels
    local layerIndex, maxScale = levels[#levels].layerIndex, levels[1].scale * ZONE_MAP_MAX_ZOOM
    while levels[#levels].scale < maxScale do
        levels[#levels + 1] = { scale = math.min(levels[#levels].scale * ZONE_MAP_ZOOM_STEP, maxScale),
            layerIndex = layerIndex }
    end
end

-- The zone map loads on first open (or at login if its setting keeps it open).
EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
    BattlefieldMapFrame:AddDataProvider(zoneMapProvider)
    local scroll = BattlefieldMapFrame.ScrollContainer
    hooksecurefunc(scroll, "CreateZoomLevels", AddZoomLevels)
    -- A new map or frame size puts it back to the whole zone: ours instead.
    hooksecurefunc(scroll, "ResetZoom", function() zoneMapProvider:ApplyDefaultZoom() end)
    -- After the game sets its map (our maps keep the layer's own check running;
    -- the continent hides it).
    hooksecurefunc(BattlefieldMapFrame, "SetMapID", function() zoneMapProvider:ShowZoneByPlace() end)
    if scroll.zoomLevels then AddZoomLevels(scroll) end
    -- Loaded and shown already: draw and zoom now.
    if BattlefieldMapFrame:GetMapID() then
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
end)

-- The world map (M) loads on demand too; fog as the zone map, game zoom steps.
EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", function()
    WorldMapFrame:AddDataProvider(worldMapProvider)
    if WorldMapFrame:GetMapID() then worldMapProvider:RefreshAllData() end
end)

-- On changes to the Show on, Fog of war, pins, Cave size, cave look, Climb
-- paths and zoom out settings, and at login (zone map may be open early).
function addon.RefreshVagrantMap()
    if not addon.PaintsAnyMap() then addon.ReleaseFlightFloor() end
    ShowPreload()
    ShowOnMinimap()
    if zoneMapProvider:GetMap() then
        local scroll = zoneMapProvider:GetMap().ScrollContainer
        -- Zoom levels are made per map: made again so extra steps come or go.
        if scroll.mapID then scroll:OnCanvasSizeChanged() end
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
    if worldMapProvider:GetMap() then worldMapProvider:RefreshAllData() end
    addon.RefreshOpenMapLayer()
end

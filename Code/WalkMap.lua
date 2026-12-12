-- The walk map (Show on minimap, zone map, world map checkboxes): a hand-drawn map of the
-- walkable ground over the game minimap, a picture made offline from the
-- terrain (DevTools terrain_map, shipped in the data packs: Packs.lua),
-- centered on the player at the minimap's zoom, with a round mask (square on a square minimap: the
-- shape the global GetMinimapShape gives, checked each frame). North stays up,
-- or with Rotate minimap on it turns with the game minimap (the player's facing up).
-- It lies under the game minimap, which stops drawing its own ground and indoor
-- pictures (C_Minimap.SetDrawGroundTextures), so the game's blips (gathering nodes,
-- group members, quest spots, tracked NPCs such as innkeepers, its player arrow)
-- show on the picture, indoors too. On a client without that call it covers the
-- minimap with an own player arrow, blips included.
-- Off our zones it draws nothing and the game minimap shows. Where the game names no zone (between two
-- zones on a flight), the zone whose picture lies under the player is drawn (ZoneByPlace).
-- The game zone map (Shift+M, Blizzard_BattlefieldMap) gets the whole picture
-- too: a layer of its own on the map canvas, below the player and group dots.
-- On our zones it opens on the player, zoomed out a set number of times from
-- the minimap (yards per screen pixel; the Zone map zoom out slider, 2-7x),
-- and pans after the player as they move (a drag looks around until then).
-- Fog of war (Fog of war checkbox on, its default): as on the game map, only
-- the parts the character discovered show the picture; the rest is painted fog,
-- the zone's own and the neighbouring zones' alike. The game says what was
-- discovered (C_MapExplorationInfo, the pieces of art its own maps draw there);
-- each piece masks a copy of the picture over the fog. Where no zone map can
-- ever be discovered (the open sea) there is no fog. The minimap has no fog,
-- as in the game.
-- Dungeon and raid entrances get pins on both maps (Dungeons and raids checkbox): the
-- painted marks, drawn over the picture instead of painted into it. Cooking fires
-- too (Cooking fires checkbox, CookingFires.lua: the ones the player has stood near,
-- and their own campfire while it burns), the campfires, bonfires and cooking spits
-- drawn in the world (Map campfires checkbox, off by default), and cave mouths,
-- each turned the way its cave opens (Cave size slider).
-- Climb paths (Climb paths checkbox): thin brown lines up the mountains, tiles
-- of their own over the picture's, faded by the Paths opacity slider; on
-- the zone map under the fog, like the picture.
-- Caves: inside one (IsIndoors, the player over its floor) the minimap fades to
-- an in-cave view (the game's own indoor picture, painted; nothing above ground
-- shows), and the zone map lays the cave's inside over its picture in the Cave
-- look slider's look (its layout seen from further out). Outside, both maps show
-- only its mouth. The game zooms its minimap in indoors, and ours follows
-- (C_Minimap.GetViewRadius).
-- Buildings the same: inside one the minimap fades to its inside (the game's own
-- indoor picture, painted) and the zone map lays its floor plan over its roof. A
-- building with floors shows the floor the player is on (FlightFloor.lua, Building
-- floors checkbox), the ground floor while that isn't known.
-- Dungeons (on hold: DungeonPosition.lua finds no floor now, the game minimap shows inside): the maps would show
-- the painted floor the player is on, in the Dungeon looks' look, drawn as a zone is. The game
-- gives no facing there: the minimap stays north up with the game's own arrow; the zone map (and the world map,
-- World map on) shows the whole floor with a dot for the player.
local _, addon = ...

local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- Clamped, not clamped to black: on an 8x8 texture that fades the edge over half a texel, a sixteenth of the minimap.
local SQUARE_MASK = "Interface\\Buttons\\WHITE8X8"
local ARROW_TEXTURE = "Interface\\Minimap\\MinimapArrow"
local ARROW_SIZE = 24
local BACKGROUND = { red = 0.16, green = 0.20, blue = 0.19 }
-- Paper grain is a tiled texture laid over the map (not baked into the tiles): GRAIN_TEXTURE, built at
-- full strength (DevTools terrain_map/make_grain.py), its alpha set to the Map grain slider's 0-100%.
-- Black with the shade in its alpha, drawn with the normal
-- blend, so it darkens the map under it. Not "MOD": MOD ignores alpha, so the round minimap mask
-- could not cut it and the grain showed square. GRAIN_TILE_PIXELS is how many canvas pixels one
-- grain tile spans (map-fixed).
local GRAIN_TEXTURE = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\grain_shade.png"
local GRAIN_TILE_PIXELS = 170
-- The painted fog over the undiscovered parts of the zone map (Art/Tools/fog/export_fog.py), bottom to
-- top: the zone's ground colour, blurred to one wash (FOG_FOLDER Zone<id>_color.png, stretched over the
-- map); a watercolour wash (wash.png, stretched over the map's width); smaller washes (detail.png,
-- seamless, FOG_DETAIL_PIXELS canvas pixels a tile, map-fixed). All three are masked by
-- Zone<id>_explorable.png: where any zone map can be discovered (no fog on the open sea).
local FOG_FOLDER = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\Fog\\"
local FOG_DETAIL_PIXELS = 590
-- Zone<id>_explorable.png's side: stretched over the map, its edge fades over about a texel.
local FOG_MASK_TEXELS = 512
-- The pin pictures (DevTools terrain_map/export_vagrantmaps.py): the mark in the middle half of the
-- picture, its shadow around it. PIN_CELLS: the picture's width in cells, twice the mark's.
-- FIRE_PIN_YARDS: the fire pictures' width in yards, twice the mark's height. The campfire and cooking
-- fire pins are drawn by hand (Art/Renders/2026-12-06-fire-pins), not by export_vagrantmaps.py.
local PIN_TEXTURES = {
    dungeon = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\dungeon.png",
    raid = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\raid.png",
    fire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\campfire.png",
    cookingFire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\cooking_fire.png",
    campfire = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\campfire.png",
    cave = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\cave.png",
    caveExit = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\cave_exit.png",
}
local PIN_CELLS = { dungeon = 92, raid = 120 }
local FIRE_PIN_YARDS = 32
-- The cave pin's width in yards at 100% (painted_caves.CAVE_SIZE 42 px at 5 px a 4.17-yard cell).
local CAVE_PIN_YARDS = 35
-- The walk map's cave, dungeon and raid pins (Icons slider): Game, pictures from the game's icon atlas
-- (caves: an arrow up into the hill at an entrance, down at the way out, upright; dungeons: the lit stone
-- arch; raids: the player's faction crest on crossed swords, a neutral player the shield on crossed
-- spears), or Painted, ours, the caves turned the way each opens. The game's own maps are left alone.
-- caveScale, entranceScale: the picture's size against the painted pin, so both marks show as big (the
-- atlas cave mark fills two thirds of its picture, the arch four fifths, the crests nearly all; our cave
-- nearly all, our dungeon and raid half).
local PIN_ICONS = {
    { name = "Game", entranceAtlas = "CaveUnderground-Up", exitAtlas = "CaveUnderground-Down", caveScale = 1.3,
        dungeonAtlas = "Delves-Bountiful",
        raidAtlas = { Horde = "HordeAssaultsMapBanner", Alliance = "AllianceAssaultsMapBanner",
            Neutral = "MajorFactions_MapIcons_Centaur64" },
        entranceScale = { dungeon = 0.64, raid = 0.55 } },
    { name = "Painted", entrance = PIN_TEXTURES.cave, exit = PIN_TEXTURES.caveExit, caveScale = 1, turned = true },
}
addon.PIN_ICONS = PIN_ICONS

-- A pin texture shows a file or one of the game's atlas icons (SetTexture keeps an atlas' coords).
local function ShowPinPicture(pin, file, atlas)
    if atlas then
        pin:SetAtlas(atlas)
    else
        pin:SetTexture(file)
        pin:SetTexCoord(0, 1, 0, 1)
    end
end
-- The insides' looks, each saved by its file name (settings caveInsideLook, buildingInsideLook, dungeonInsideLook,
-- zoneMapCaveLook; nil: the default). default: the look shown until the player picks one; for the minimap's, the one
-- that ships in its inside's own pack (Caves, Buildings, Dungeons: the Vagrant Maps Data download), the others in
-- its looks pack (Vagrant Maps Extras). pack: the one a look's pictures are in, pathField: the zone's (or dungeon
-- floor's) field that holds its pictures path (Packs.lua).
-- The cave pictures (Zone<uiMapID>_cave<n>_<look>, export_vagrantmaps.py): the minimap's in-cave views,
-- one per Cave looks slider step, and the zone map's, one per Zone map cave look slider step. They fade in and
-- out over CAVE_FADE_SECONDS. rock: the in-cave view's rock color around its picture (the mean at the picture's
-- edge, where it fades out: painted_cave_insides.VIEW_EDGE_FADE).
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
    -- Hill: V5 "under the hill", picked 2026-12-05.
    { file = "hill", name = "Hill", default = true, pack = "CaveLooks", pathField = "caveLooksTilePath" },
}
addon.CAVE_LOOKS = CAVE_LOOKS
local CAVE_FADE_SECONDS = 0.4
-- The building pictures (Zone<uiMapID>_building<n>_<floor>_<look>, export_vagrantmaps.py; Fable's looks, picked
-- 2026-12-06; cut to these on 2026-12-07, the others kept on the archive-building-looks branch): the minimap's
-- in-building views (Building looks slider; open, lamplit and washes made 2026-12-10), see-through around the building
-- (painted_building_looks.VIEW_HALO), surround: the color drawn around it (painted_building_looks.SURROUND);
-- and the zone map's, the Cutaway look over the building's roof.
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
-- The dungeon floor pictures (Floor<floorID>_<look>_<row>_<column>, DevTools export_dungeons.py; Fable's looks,
-- 2026-12-09), one per Dungeon looks slider step; surround: the color beyond the walls (painted_dungeons.LOOKS),
-- drawn around the picture and for its flat tiles.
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
-- The underground cities' levels (Undercity, Ironforge: zone.cityFloors, DevTools city_floors.py) in the dungeon
-- looks, one per City looks step (setting cityLook): cutaway in the Data pack (the zone's own picture), the others
-- in City Looks (Vagrant Maps Extras); surround: the color around the city.
local CITY_LOOKS = {}
for _, look in ipairs(DUNGEON_LOOKS) do
    CITY_LOOKS[#CITY_LOOKS + 1] = { file = look.file, name = look.name, default = look.default,
        pack = look.default and "Data" or "CityLooks", pathField = look.default and "tilePath" or "cityLooksTilePath",
        surround = look.surround }
end
addon.CITY_LOOKS = CITY_LOOKS
-- The city names on the zone map (City names): paper with a dark outline and an ink shadow, readable over any
-- part of the picture, a word a line; a surface level's name smaller. Bigger on the world map (M), which shows the
-- city far larger than the zone map (Shift+M).
local CITY_NAME_SIZES = { zoneMap = { 10, 9 }, worldMap = { 28, 24 } }
local CITY_NAME_INK = { 83 / 255, 33 / 255, 0 }
local CITY_NAME_PAPER = { 251 / 255, 240 / 255, 208 / 255 }

-- The look a setting (settingKey, a look's file name) shows: the chosen one while its pack is installed, else
-- the default one, else nil (no pack holds a look of it: nothing is drawn). The saved choice is kept, so it comes
-- back once its pack is installed.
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
-- The underground city's level and look the minimap shows (ChooseCityPicture), nil elsewhere.
local shownCityKey
-- True while the minimap is square, false while round, nil before the mask has a shape (ApplyMinimapShape).
local minimapSquare
local zoneMapProvider
-- The game's own ground setting, read before we first hide it; nil while the game draws it as it chose.
local groundBefore
local CAN_HIDE_GROUND = C_Minimap ~= nil and C_Minimap.SetDrawGroundTextures ~= nil and C_Minimap.GetDrawGroundTextures ~= nil

local function Zones()
    return addon.walkMapZones or {}
end

-- Tile the grain texture over a map canvas at the Map grain slider strength; hidden at 0%.
local function ApplyGrain(grain, mapCanvas)
    local strength = addon.Settings().walkMapGrain
    grain:SetShown(strength > 0)
    if strength == 0 then return end
    if not grain:GetTexture() then grain:SetTexture(GRAIN_TEXTURE, "REPEAT", "REPEAT") end
    grain:SetAlpha(strength / 100)
    grain:SetAllPoints(mapCanvas)
    local repeats = mapCanvas:GetWidth() / GRAIN_TILE_PIXELS
    grain:SetTexCoord(0, repeats, 0, repeats)
end

-- The world map (the game's instance ID: 1 Kalimdor, 0 the Eastern Kingdoms) a zone map lies on, asked once.
local zoneWorldMaps = {}
local function ZoneWorldMap(mapID)
    if zoneWorldMaps[mapID] == nil then
        zoneWorldMaps[mapID] = C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(0.5, 0.5)) or false
    end
    return zoneWorldMaps[mapID]
end
addon.ZoneWorldMap = ZoneWorldMap

-- The player's world position in yards (x north, y west), from their spot on the zone's map. Where the game
-- gives no spot on that map (a zone picked by place, ZoneByPlace), their own world position on its world map.
local function PlayerWorld(zone, mapID)
    if zone.dungeonFloor then return addon.DungeonPlayerWorld() end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then
        local worldX, worldY, _, worldMap = UnitPosition("player")
        if worldX and worldMap == ZoneWorldMap(mapID) then return worldX, worldY end
        return nil
    end
    local region = zone.region
    return region.maxX - position.y * (region.maxX - region.minX), region.maxY - position.x * (region.maxY - region.minY)
end

-- The player's spot on the zone's map (0-1, past it when they are off the map), or nil: the game's, else
-- from their world position (PlayerWorld).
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

-- How far inside a zone's picture a world position lies: yards to the picture's nearest edge, negative outside.
local function PictureDepth(zone, worldX, worldY)
    local column = (zone.worldTop - worldY) / zone.cellSize - zone.firstColumn
    local row = (zone.worldTop - worldX) / zone.cellSize - zone.firstRow
    return math.min(column, zone.width - column, row, zone.height - row) * zone.cellSize
end

-- The zone whose picture lies under the player, for where the game names no zone map: a flight between two
-- zones leaves every zone map's rectangle and gets the continent (Moonglade to Thunder Bluff, from the Zoram
-- Strand to Stonetalon Peak). The zone picked last while its picture still holds the player, else the one
-- they are deepest in. Nil in a dungeon (no world position) and where no picture reaches.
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

-- The zone the game names for the player and its uiMapID: the game's map for them or one of its parents.
local function GameZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    while mapID do
        if Zones()[mapID] then return Zones()[mapID], mapID end
        local info = C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID ~= 0 and info.parentMapID or nil
    end
end

-- The zone the player is in and its uiMapID: the one the game names, else the zone by place.
local function CurrentZone()
    local zone, mapID = GameZone()
    if zone then return zone, mapID end
    return ZoneByPlace()
end

-- A tile of one flat color (open sea, empty backdrop) is not shipped: its color is drawn instead.
-- path: the layer's pictures path before the tile's key (zone.tilePath for the painted picture,
-- zone.outlineTilePath .. "outline_" for the wireframe map's outlines, WireframeMap.lua);
-- flatTiles: that layer's flat tiles from the zone's Lua.
local function ShowTile(tile, path, tileRow, tileColumn, flatTiles)
    local key = tileRow .. "_" .. tileColumn
    local color = flatTiles and flatTiles[key]
    if color then
        tile:SetColorTexture(color[1], color[2], color[3], color[4])
    else
        tile:SetTexture(path .. key)
    end
end

-- A tile of the painted picture: with Colored trees on, the Colored Trees pack's tile where it has one
-- (zone.treeTiles); an underground city's, its level and look's (ChooseCityPicture); else the Data pack's.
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

-- The cave or building the player went into (by list: "caveInsides", "buildingInsides"): kept while they stay
-- indoors over its floor's box, so one whose box overlaps it (just under or over it) doesn't take its place on the way.
local entered = {}

local function OverFloor(inside, column, row)
    return column >= inside.floorLeft and column <= inside.floorRight and row >= inside.floorTop and row <= inside.floorBottom
end

-- Squared cells from (column, row) to the cave's nearest exit, or to the floor box's middle when it
-- has none listed (buildings).
local function InsideDistance(inside, column, row)
    local nearest
    for _, exit in ipairs(inside.exits or {}) do
        local distance = (column - exit.column) ^ 2 + (row - exit.row) ^ 2
        if not nearest or distance < nearest then nearest = distance end
    end
    return nearest or (column - (inside.floorLeft + inside.floorRight) / 2) ^ 2
        + (row - (inside.floorTop + inside.floorBottom) / 2) ^ 2
end

-- The cave or building of the zone's list the player is inside, or nil: indoors, over its floor's box. The
-- one they went into while still over it; else, where boxes overlap, the one whose way out is nearest
-- (the player has just come in through it). A city's roofed passage (inside.passage, Orgrimmar's gate tunnel)
-- counts without indoors when the Tunnels setting is on, or while the game's subzone text is the passage's own
-- (inside.subZone, the Cleft of Shadow): the game calls it outdoors (IsIndoors() is false there).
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
    if kept and kept.zone == zone and (indoors or ((tunnels or kept.inside.subZone == subZone) and kept.inside.passage)) and OverFloor(kept.inside, column, row) then
        return kept.inside
    end
    local found, foundDistance
    for _, inside in ipairs(list) do
        if (indoors or ((tunnels or inside.subZone == subZone) and inside.passage)) and OverFloor(inside, column, row) then
            local distance = InsideDistance(inside, column, row)
            if not found or distance < foundDistance then found, foundDistance = inside, distance end
        end
    end
    entered[listName] = found and { zone = zone, inside = found }
    return found
end

-- The look a zone shows (addon.ChosenLook) while the zone has its pictures, else its list's default one (a looks
-- pack without a zone the Data pack has), else nil: no picture.
local function ZoneLook(zone, looks, settingKey)
    local look = addon.ChosenLook(looks, settingKey)
    if look and zone[look.pathField] then return look end
    for _, candidate in ipairs(looks) do
        if candidate.default and zone[candidate.pathField] then return candidate end
    end
end

-- What the player is inside, its picture's path (from the look's pack: its pathField) in a look (caveLook: one of
-- CAVE_VIEW_LOOKS or CAVE_LOOKS, buildingLook: one of BUILDING_VIEW_LOOKS or BUILDING_ZONE_MAP_LOOK; nil: no picture
-- of that kind; a look's pathField is set on the zone, ZoneLook) and the color around it; nil outside. A cave first, then a
-- building: the floor they stand on (FlightFloor.lua), the ground floor while unknown. Outside a building in an
-- underground city, the city's floor is looked for (zone.cityBuilding, ChooseCityPicture).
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

-- An underground city's picture (zone.cityFloors): the level the player is on in the City looks' look. The level
-- the game's subzone text names (the Ruins of Lordaeron, up the lifts), else the floor they stand on
-- (FlightFloor.lua, Building floors on: zone.cityBuilding), else the lowest; away from the city (column nil) the
-- lowest. Sets the zone's city tile path, flat tiles, surround color and shown level; returns a key of the
-- level and look, so each map redraws when it changes.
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
    if level == floors[1] and look.file == "cutaway" then
        zone.cityTilePath, zone.cityFlatTiles = zone.tilePath, zone.flatTiles
    else
        zone.cityTilePath = zone[look.pathField] .. "city" .. level.level .. "_" .. look.file .. "_"
        zone.cityFlatTiles = level.flatTiles[look.file]
    end
    zone.surround, zone.cityLevel = look.surround, level
    return level.level .. "_" .. look.file
end

-- Lays the picture of what the player is inside (inside: from InsideOf, or nil for none) on a map: the
-- picture's top left at (left, top) px, a cell pixelsPerColumn wide and pixelsPerRow high; file: its picture's
-- path; surround: the color around it (the minimap's background). The texture keeps what it
-- shows and fades to it: leaving fades the last one out.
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

-- Where the picture's top left corner lies on the zone map (0-1), and the size of one cell there.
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

-- The zone's pins on a map (caves, Cooking fires, Map campfires, Dungeons and raids): one texture per spot from the pins list
-- (made as needed), centered on its spot: the picture's top left at (left, top) px, a cell
-- pixelsPerColumn wide and pixelsPerRow high (the zone map stretches the picture to its shape). mask:
-- the minimap's round mask, or nil. Caves and fires go first, so a dungeon pin covers them at its door.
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
            spots[#spots + 1] = { row = fire.row, column = fire.column, texture = PIN_TEXTURES[fire.kind], cells = fireCells }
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
            pin = parent:CreateTexture(nil, "ARTWORK", nil, 3)
            if mask then pin:AddMaskTexture(mask) end
            pins[index] = pin
        end
        ShowPinPicture(pin, spot.texture, spot.atlas)
        pin.isCave = spot.isCave
        -- Where it lies and its own angle (false: it stays upright), for the minimap turning with Rotate minimap.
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

-- A zone's picture can end inside the minimap (Orgrimmar's reaches 50 yards past its map, the minimap 233): the
-- pictures of the other zones lie under it, so the minimap has no empty edge before the game names the next zone.
local NEIGHBOR_YARDS = MINIMAP_YARDS[0] / 2

-- How far the neighbors are looked for: NEIGHBOR_YARDS around the player covers a round minimap and a square one
-- north up; a square one turned (Rotate minimap) reaches its corners, sqrt(2) times as far, in any direction.
local function NeighborYards(turned)
    if minimapSquare and turned then return NEIGHBOR_YARDS * math.sqrt(2) end
    return NEIGHBOR_YARDS
end

-- Preload --------------------------------------------------------------------

-- The game loads a picture file when a texture is first given it, and draws nothing until then: the first
-- time a zone was entered, both maps showed only their flat background for a frame or more (probe,
-- 2026-12-09: Orgrimmar from Durotar, its 4 tiles shown and none loaded). Near a border the next zone's
-- picture already lies under the player (the pictures reach past their zones), so every zone whose picture
-- holds the player has its files held by textures nobody sees, and they are loaded when the maps turn to it.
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

-- Gives the unseen textures the files of every zone whose picture holds the player: its picture tiles, climb
-- path tiles and fog. Only when those zones or the settings that pick the files changed.
local function PreloadZonesAtPlayer()
    local worldX, worldY, _, worldMap = UnitPosition("player")
    if not worldX then return end
    local settings = addon.Settings()
    local zoneIDs = {}
    for mapID, zone in pairs(Zones()) do
        if ZoneWorldMap(mapID) == worldMap and PictureDepth(zone, worldX, worldY) >= -NeighborYards(true) then zoneIDs[#zoneIDs + 1] = mapID end
    end
    table.sort(zoneIDs)
    local wanted = table.concat(zoneIDs, ",") .. (settings.coloredTrees and " trees" or "") .. (settings.fogOfWar and " fog" or "")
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

-- With the walk map on, once every PRELOAD_SECONDS.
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

-- Under the game minimap (true): the picture draws below it (strata BACKGROUND), the game's ground is hidden and
-- the game's own player arrow shows. Over it (false): as the minimap's child above it, with our arrow, the game's
-- ground back. Probes (2026-12-06): with the ground hidden the game still draws every blip and its border, and
-- indoors its building picture is hidden too.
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

-- Rotate minimap on: the game turns its minimap so the player's facing points up, the picture turns the same way
-- (radians, counterclockwise as SetRotation). 0 with it off.
local function MinimapTurn()
    if GetCVar("rotateMinimap") ~= "1" then return 0 end
    return -(GetPlayerFacing() or 0)
end

-- Frames can't turn, textures can: a texture of the picture, its middle at (column, row) in cells, is placed around
-- the player at the minimap's middle, turned by turn, and its own picture turned by turn + ownAngle (nil: it stays
-- upright, as the game's blips do).
local function TurnAroundPlayer(texture, column, row, playerColumn, playerRow, pixelsPerCell, turn, ownAngle)
    local right, up = (column - playerColumn) * pixelsPerCell, (playerRow - row) * pixelsPerCell
    local cosine, sine = math.cos(turn), math.sin(turn)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", overlay, "CENTER", right * cosine - up * sine, right * sine + up * cosine)
    texture:SetRotation(ownAngle and turn + ownAngle or 0)
end

-- Puts the other zones' picture tiles that reach into the minimap's view under the current zone's, in its cells.
-- Used tiles are kept in neighborTiles; the rest are hidden.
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
        if mapID ~= zoneID and ZoneWorldMap(mapID) == worldMap and neighbor.cellSize == zone.cellSize
            and neighbor.worldTop == zone.worldTop then
            local shiftColumn, shiftRow = neighbor.firstColumn - zone.firstColumn, neighbor.firstRow - zone.firstRow
            for tileRow = 0, neighbor.tileRows - 1 do
                for tileColumn = 0, neighbor.tileColumns - 1 do
                    local left = shiftColumn + tileColumn * neighbor.tileSize
                    local top = shiftRow + tileRow * neighbor.tileSize
                    if left < column + reach and left + neighbor.tileSize > column - reach
                        and top < row + reach and top + neighbor.tileSize > row - reach then
                        index = index + 1
                        local tile = neighborTiles[index]
                        if not tile then
                            tile = canvas:CreateTexture(nil, "ARTWORK", nil, -1)
                            tile:AddMaskTexture(overlay.mask)
                            neighborTiles[index] = tile
                        end
                        -- The same file again is not set again (the picture's settings are part of what it shows).
                        local source = mapID .. "_" .. tileRow .. "_" .. tileColumn .. (settings.coloredTrees and "t" or "")
                        if tile.source ~= source then
                            tile.source = source
                            ShowPaintedTile(tile, neighbor, tileRow, tileColumn)
                        end
                        if turn ~= 0 then
                            TurnAroundPlayer(tile, left + neighbor.tileSize / 2, top + neighbor.tileSize / 2, column, row,
                                pixelsPerCell, turn, 0)
                        else
                            tile:ClearAllPoints()
                            tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", left * pixelsPerCell, -top * pixelsPerCell)
                            tile:SetRotation(0)
                        end
                        local size = neighbor.tileSize * pixelsPerCell + (turn ~= 0 and 1 or 0)
                        tile:SetSize(size, size)
                        tile:Show()
                    end
                end
            end
        end
    end
    for unused = index + 1, #neighborTiles do neighborTiles[unused]:Hide() end
end

-- Whether the shown inside view (inside: a cave or a building, or nil) covers the cell: a cave view its whole
-- picture, a building view its floors' box (it is see-through around the building).
local function InsideCovers(inside, column, row)
    if not inside then return false end
    if inside.exits then
        return column >= inside.column and column <= inside.column + inside.size
            and row >= inside.row and row <= inside.row + inside.size
    end
    return column >= inside.floorLeft and column <= inside.floorRight
        and row >= inside.floorTop and row <= inside.floorBottom
end

-- The mask follows the minimap's shape: square where the global GetMinimapShape (set by whatever reshapes the
-- minimap) says "SQUARE", round otherwise. Set again only when the shape changed.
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
    -- Rotate minimap on: each texture is placed again turned around the player (TurnAroundPlayer).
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
    -- In a cave, the fade dips through the cave's rock (in a building, its surround color): what lies above
    -- ground fades to it in the fade's first half, the inside view fades in from it in the second. Both at once
    -- showed the view's square.
    local inCave = insideMinimap:IsShown() and insideMinimap.fade or 0
    if inCave > 0 then
        caveZoomSettling = true
    elseif minimapZoom.progress == 1 and not IsIndoors() then
        caveZoomSettling = false
    end
    if not (IsIndoors() or caveZoomSettling) then outdoorMinimapYards = minimapYards end
    SetUnderGameMinimap(CAN_HIDE_GROUND)
    -- Smooth entry (seamlessTransition): the outdoors stays under the inside view, which fades in over it (the views are
    -- see-through at their edges, a building's all around the building, so the outdoors shows around them); no dip
    -- through the inside's color.
    local seamless = addon.Settings().seamlessTransition
    local outdoorFade, caveFade = math.min(1, inCave * 2), math.max(0, inCave * 2 - 1)
    if seamless then outdoorFade, caveFade = 0, inCave end
    insideMinimap:SetAlpha(caveFade)
    for _, tileList in ipairs({ tiles, neighborTiles }) do
        for _, tile in ipairs(tileList) do tile:SetAlpha(1 - outdoorFade) end
    end
    -- The cave pins turn into the exit pins drawn over them (not through the rock, the pin flashed): kept at the
    -- exit pins' size, fading out late. The other pins fade with the picture. Smooth entry: only the pins
    -- the inside view covers do, the ones on the outdoors around it stay as they are.
    local minimapSettings = addon.Settings()
    local icons = PIN_ICONS[minimapSettings.iconStyle]
    local exitPinSize = CAVE_PIN_YARDS * minimapSettings.caveSize * icons.caveScale * overlay:GetWidth() / OutdoorMinimapYards()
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
    for _, climbTile in ipairs(climbTiles) do climbTile:SetAlpha(minimapSettings.climbPathsOpacity * (1 - outdoorFade)) end
    -- The ways out: the cave's own pin at each of its mouths, tan and dark swapped, as big on screen as the
    -- cave pins outdoors (the minimap zooms in indoors).
    -- A passage (a tunnel) has no cave exit pins: it is a street under a roof.
    local exits = shownInside and not shownInside.passage and shownInside.exits or {}
    for index, caveExitSpot in ipairs(exits) do
        local caveExit = caveExits[index]
        if not caveExit then
            caveExit = canvas:CreateTexture(nil, "ARTWORK", nil, 3)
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
    -- Our arrow shows only where the game's can't (no SetDrawGroundTextures); on a turned map it points up.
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
    -- Grain over the map tiles, inside the minimap's mask, darkening what is under it.
    grainMinimap = canvas:CreateTexture(nil, "OVERLAY")
    grainMinimap:AddMaskTexture(overlay.mask)
    -- The in-cave or in-building view: over the picture and the climb paths, under the pins.
    insideMinimap = canvas:CreateTexture(nil, "ARTWORK", nil, 2)
    insideMinimap:AddMaskTexture(overlay.mask)
    insideMinimap.surround = BACKGROUND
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
    if not addon.Settings().walkMapOnMinimap then
        if overlay then
            SetUnderGameMinimap(false)
            overlay:Hide()
        end
        return
    end
    if not overlay then Build() end
    overlay:Show()
    shownZoneID = nil  -- a setting changed: the tiles are shown again (Climb paths, its opacity, Cave look)
    Follow()
end

-- The game's ground setting may be kept past the session: put back at logout (and /reload).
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
    -- Hidden until RefreshAllData finds one of our zones: no following before the map is set.
    self.layer:Hide()
    if not self.isWorldMap then self.layer:SetScript("OnUpdate", function(_, elapsed) self:FollowPlayer(elapsed) end) end
    self.background = self.layer:CreateTexture(nil, "BACKGROUND")
    self.background:SetAllPoints(self.layer)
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
    self.climbTiles = {}
    self.cityNames = {}
    -- One per piece of discovered art: its mask, and the copies of our tiles under it.
    self.exploredPieces = {}
    self.pins = {}
    self.grain = self.layer:CreateTexture(nil, "OVERLAY")
    self.inside = self.layer:CreateTexture(nil, "ARTWORK", nil, 2)
    -- In a dungeon: the player's dot (the game draws none there), and a watch that shows the floor once it is known
    -- and when it changes, whatever map the game set (it has none for the dungeon).
    self.dot = self.layer:CreateTexture(nil, "OVERLAY", nil, 1)
    self.dot:SetSize(DUNGEON_DOT_SIZE, DUNGEON_DOT_SIZE)
    self.dot:SetColorTexture(1, 0.82, 0.25)
    local dotMask = self.layer:CreateMaskTexture()
    dotMask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    dotMask:SetAllPoints(self.dot)
    self.dot:AddMaskTexture(dotMask)
    self.watch = CreateFrame("Frame", nil, map)
    self.watch:SetScript("OnUpdate", function() self:WatchDungeon() end)
end

-- A new area discovered while the zone map is open.
function zoneMapMixin:OnShow()
    self:RegisterEvent("MAP_EXPLORATION_UPDATED")
    self:ApplyDefaultZoom()
end

function zoneMapMixin:OnHide()
    self:UnregisterEvent("MAP_EXPLORATION_UPDATED")
    self.dungeonMapID = nil
end

function zoneMapMixin:OnEvent(event)
    if event == "MAP_EXPLORATION_UPDATED" then self:RefreshAllData() end
end

-- One of our tiles on the zone map: its file (or flat color) at its place, in canvas pixels.
local function PlaceZoneMapTile(tile, zone, place, layer, tileWidth, tileHeight)
    ShowPaintedTile(tile, zone, place.row, place.column)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer, "TOPLEFT", place.left, -place.top)
    tile:SetSize(tileWidth, tileHeight)
    tile:Show()
end

-- A climb path tile on the zone map over the picture tile at place, when a line runs there (Climb paths
-- on); hidden otherwise.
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
                                -- The mask's texture coords: up to the middle of the art's last pixel, so the
                                -- empty rest of the file does not fade its edge.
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

-- A copy of a tile at place, cut to the part inside a discovered piece's box (its rectangle and margin).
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

-- Fog of war: for each discovered piece, its art as a mask over copies of the tiles it touches (and of their
-- climb path tiles).
function zoneMapMixin:ShowExplored(zone, places, tileWidth, tileHeight)
    local index = 0
    -- Each piece's copies reach two fog mask texels past it, where its mask's clamped edge runs on: the
    -- fog's soft edge, where a zone's rectangle ends inside the map (Durotar's in Orgrimmar), stays under
    -- them; and two pieces' copies overlap where they meet.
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
        -- A piece past the picture (far in a neighbouring zone) has nothing to show.
        if #touched > 0 then
            index = index + 1
            local slot = self.exploredPieces[index]
            if not slot then
                slot = { mask = self.layer:CreateMaskTexture(), tiles = {}, climbTiles = {} }
                self.exploredPieces[index] = slot
            end
            -- The mask covers the piece, clamped (not faded to black) at its edges: an edge that fades leaves
            -- a line of fog where two pieces meet, several pixels wide on a city map, where the neighbouring
            -- zones' pieces are drawn big.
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
    -- The dungeon on the map the zone map (or world map) showed when the floor came; another map browsed to shows as it is.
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
    -- The canvas has no size yet while the game loads the map (the fog's texture coords would divide
    -- by zero); OnCanvasSizeChanged draws it once it has one.
    local shownOnThisMap = (self.isWorldMap and settings.worldMap) or (not self.isWorldMap and settings.walkMapOnZoneMap)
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
        -- Over the picture, under the fog (the discovered copies get their own).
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

-- A dungeon floor (DungeonPosition.lua) on the zone map or world map: the whole floor fitted to the map, its
-- surround color around it, no fog (the game keeps none for dungeons) and no pins.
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
    -- A new floor shows whole: the map may still be zoomed in where the player was outside. After self.dungeon
    -- is set: the zone map's ResetZoom hook (ApplyDefaultZoom) would zoom in on the player outside again. Not the
    -- world map's: its zoom written from our code would taint it (see AddZoomLevels).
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
    self.dot:SetPoint("CENTER", self.layer, "TOPLEFT", shown.left + column * shown.scale, -(shown.top + row * shown.scale))
end

-- Each frame the zone map shows: the dungeon floor comes, changes or goes as the player's floor does.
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

-- Centers the zone map on the player, zoomed out zoneMapZoomOut times from the minimap.
function zoneMapMixin:ApplyDefaultZoom()
    local settings = addon.Settings()
    local map = self:GetMap()
    local mapID = map:GetMapID()
    local zone = Zones()[mapID]
    if self.isWorldMap or self.dungeon or not (settings.walkMapOnZoneMap and zone and map:IsVisible()) then return end
    local playerX, playerY = PlayerOnZoneMap(zone, mapID)
    if not playerX then return end
    local scroll = map.ScrollContainer
    local wantedYardsPerPixel = MinimapYardsPerScreenPixel() * settings.zoneMapZoomOut
    local scale = ZoneMapYardsPerScreenPixel(scroll, zone, 1) / wantedYardsPerPixel
    scale = Clamp(scale, scroll:GetScaleForMinZoom(), scroll:GetScaleForMaxZoom())
    scroll:InstantPanAndZoom(scale, playerX, playerY, true)
    self.followedX, self.followedY = playerX, playerY
end

-- The cave or building the player is inside, on the zone map too: its layout seen from further out.
function zoneMapMixin:PlaceInside(elapsed)
    local map = self:GetMap()
    local zone = Zones()[map:GetMapID()]
    if not zone or self.dungeon then return end
    local mapWidth, mapHeight = map:GetCanvas():GetSize()
    local left, top, cellWidth, cellHeight = PictureOnMap(zone)
    local column, row = PlayerCell(zone, map:GetMapID())
    -- Without Vagrant Maps Extras (or its pictures of this zone) no zone map look: no picture.
    local buildingLook = zone[BUILDING_ZONE_MAP_LOOK.pathField] and BUILDING_ZONE_MAP_LOOK or nil
    local inside, file = InsideOf(zone, column, row, ZoneLook(zone, CAVE_LOOKS, "zoneMapCaveLook"), buildingLook)
    PlaceInside(self.inside, inside, file, nil, left * mapWidth, top * mapHeight,
        cellWidth * mapWidth, cellHeight * mapHeight, elapsed)
end

-- Each frame the layer shows: the cave or building inside follows the player in and out, and when the player
-- moved, the map's own smooth pan goes to them. Standing still leaves the map where a drag put it.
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

-- Where the game names no zone for the player (ZoneByPlace: between two zones on a flight), the zone map
-- shows the zone whose picture lies under them, as the minimap does. The game sets its zone map only when
-- the player's zone name changes, to the continent when it names no zone then (probe, 2026-12-09: Kalimdor
-- on the way from the Veiled Sea to Stonetalon Peak), and keeps the zone left behind until then.
function zoneMapMixin:ShowZoneByPlace()
    local map = self:GetMap()
    if self.isWorldMap or not addon.Settings().walkMapOnZoneMap or GameZone() then return end
    local _, zoneID = ZoneByPlace()
    if zoneID and map:GetMapID() ~= zoneID then map:SetMapID(zoneID) end
end

-- The names of an underground city's parts over its picture (City names; zone.cityNames): those of the level
-- shown, a surface level's (one the subzone text picks) its own, the city's levels the quarters'. Kept at their
-- size on screen whatever the zoom.
function zoneMapMixin:ShowCityNames(zone)
    if not (zone.cityNames and zone.cityLevel and addon.Settings().cityNames) then return end
    local surfaceLevel = zone.cityLevel.subZone and zone.cityLevel.level
    local sizes = self.isWorldMap and CITY_NAME_SIZES.worldMap or CITY_NAME_SIZES.zoneMap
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

-- Two maps carry it, each with its own copy (made once the mixin's methods are all defined): the zone map
-- (Shift+M) follows the player; the world map (M) shows the whole picture of the zone it is on, as the game set it
-- (worldMapProvider, isWorldMap).
zoneMapProvider = CreateFromMixins(zoneMapMixin)
local worldMapProvider = CreateFromMixins(zoneMapMixin)
worldMapProvider.isWorldMap = true

-- Post-hook on the zone map's own zoom levels: more wheel steps on our zones. Not on the world map (M): the
-- levels are tables our code makes, and the game's own world map code reads them while it opens, closes and
-- moves the controller focus; that taints it, and closing it then blocks SetPreferredGamepadInteractTarget
-- (taint log, 2026-12-12). The world map keeps the game's zoom steps.
local function AddZoomLevels(scroll)
    if not (Zones()[scroll.mapID] and addon.Settings().walkMapOnZoneMap) then return end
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
    -- After the game set its map (a map of ours keeps our layer's own check running; the continent hides it).
    hooksecurefunc(BattlefieldMapFrame, "SetMapID", function() zoneMapProvider:ShowZoneByPlace() end)
    if scroll.zoomLevels then AddZoomLevels(scroll) end
    -- Loaded and shown already: draw and zoom now.
    if BattlefieldMapFrame:GetMapID() then
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
end)

-- The world map (M): loads on demand too. Attached passively to WorldMapFrame:GetCanvas() via
-- hooksecurefunc / HookScript rather than WorldMapFrame:AddDataProvider, so no addon table is
-- inserted into Blizzard's WorldMapFrame.dataProviders or ScrollContainer.zoomLevels (avoiding
-- secure world-map taint with a controller or during combat lockdown).
EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", function()
    worldMapProvider:OnAdded(WorldMapFrame)
    if worldMapProvider.layer then
        worldMapProvider.layer:RegisterEvent("MAP_EXPLORATION_UPDATED")
        worldMapProvider.layer:SetScript("OnEvent", function()
            if WorldMapFrame:IsShown() then worldMapProvider:RefreshAllData() end
        end)
    end
    if type(WorldMapFrame.OnMapChanged) == "function" then
        hooksecurefunc(WorldMapFrame, "OnMapChanged", function() worldMapProvider:RefreshAllData() end)
    end
    if type(WorldMapFrame.SetMapID) == "function" then
        hooksecurefunc(WorldMapFrame, "SetMapID", function() worldMapProvider:RefreshAllData() end)
    end
    if type(WorldMapFrame.OnCanvasScaleChanged) == "function" then
        hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function() worldMapProvider:OnCanvasScaleChanged() end)
    end
    if type(WorldMapFrame.OnGlobalAlphaChanged) == "function" then
        hooksecurefunc(WorldMapFrame, "OnGlobalAlphaChanged", function() worldMapProvider:OnGlobalAlphaChanged() end)
    end
    if WorldMapFrame.ScrollContainer and type(WorldMapFrame.ScrollContainer.OnCanvasSizeChanged) == "function" then
        hooksecurefunc(WorldMapFrame.ScrollContainer, "OnCanvasSizeChanged", function() worldMapProvider:RefreshAllData() end)
    end
    WorldMapFrame:HookScript("OnShow", function() worldMapProvider:RefreshAllData() end)
    WorldMapFrame:HookScript("OnHide", function() worldMapProvider.dungeonMapID = nil end)
    if WorldMapFrame:GetMapID() then worldMapProvider:RefreshAllData() end
end)

-- The Show on, Battlegrounds, Fog of war, Dungeons and raids, Cooking fires, Map campfires, Cave size, Zone map cave look and Climb paths settings and the Zone map zoom out slider, and at login (the
-- zone map may be open from before the player's position was known).
function addon.RefreshWalkMap()
    if not addon.PaintsAnyMap() then addon.ReleaseFlightFloor() end
    ShowPreload()
    ShowOnMinimap()
    if zoneMapProvider:GetMap() then
        local scroll = zoneMapProvider:GetMap().ScrollContainer
        -- Its zoom levels are made per map: made again so the extra steps come or go.
        if scroll.mapID then scroll:OnCanvasSizeChanged() end
        zoneMapProvider:RefreshAllData()
        zoneMapProvider:ApplyDefaultZoom()
    end
    if worldMapProvider:GetMap() then worldMapProvider:RefreshAllData() end
    addon.RefreshOpenMapLayer()
end

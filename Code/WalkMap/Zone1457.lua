-- Made by DevTools terrain_map/export_wayfarermap.py 1457; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1457] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 9532.5869140625, maxX = 10238.31640625, minY = 1880.0295410156, maxY = 2938.3627929688 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 8130,
    firstColumn = 16890,
    width = 1390,
    height = 965,
    tileSize = 1024,
    tileRows = 1,
    tileColumns = 2,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1457_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 1,
    outlineTileColumns = 1,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
    },
}

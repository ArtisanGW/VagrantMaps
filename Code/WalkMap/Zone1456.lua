-- Made by DevTools terrain_map/export_wayfarermap.py 1456; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1456] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1545.8332519531, maxX = -849.99993896484, minY = -527.08331298828, maxY = 516.66662597656 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 21435,
    firstColumn = 19800,
    width = 1370,
    height = 955,
    tileSize = 1024,
    tileRows = 1,
    tileColumns = 2,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1456_",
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
        { row = 229.6, column = 772.6 },
        { row = 227.6, column = 767.3 },
        { row = 222.9, column = 778.4 },
        { row = 461.9, column = 723.2 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 313.7, column = 429.6, angle = 85.5 },
        { row = 864.6, column = 256.3, angle = 79.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_0"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 132, column = 284, size = 256, floorTop = 163, floorLeft = 314, floorBottom = 324, floorRight = 445, exits = { { row = 313.7, column = 429.6, angle = 85.5 }, } },
        { index = 2, row = 810, column = 191, size = 128, floorTop = 840, floorLeft = 223, floorBottom = 875, floorRight = 270, exits = { { row = 864.6, column = 256.3, angle = 79.0 }, } },
    },
}

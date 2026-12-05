-- Made by DevTools terrain_map/export_wayfarermap.py 1436; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1436] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11733.333007812, maxX = -9400.0, minY = -483.33331298828, maxY = 3016.6665039062 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31280,
    firstColumn = 16380,
    width = 5160,
    height = 3760,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1436_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 3,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 2830.0, column = 2188.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1865.5, column = 1749.1 },
        { row = 2395.9, column = 1849.6 },
        { row = 2501.4, column = 1798.8 },
        { row = 3307.4, column = 2508.9 },
        { row = 3262.1, column = 3830.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1766.8, column = 1751.3, angle = 163.6 },
        { row = 2518.5, column = 2266.1, angle = 165.0 },
        { row = 2833.0, column = 2189.2, angle = -109.4 },
        { row = 1138.3, column = 2356.6, angle = -15.4 },
        { row = 1000.3, column = 3867.8, angle = -58.2 },
        { row = 185.6, column = 4813.3, angle = 10.3 },
        { row = 2638.3, column = 5132.0, angle = -140.1 },
        { row = 3042.7, column = 4951.1, angle = -62.7 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1701, column = 1650, size = 256, floorTop = 1733, floorLeft = 1681, floorBottom = 1919, floorRight = 1793, exitRow = 1766.8, exitColumn = 1751.3, exitAngle = 163.6 },
        { index = 2, row = 2442, column = 2026, size = 512, floorTop = 2473, floorLeft = 2056, floorBottom = 2824, floorRight = 2357, exitRow = 2518.5, exitColumn = 2266.1, exitAngle = 165.0 },
        { index = 3, row = 2769, column = 2083, size = 256, floorTop = 2799, floorLeft = 2114, floorBottom = 2869, floorRight = 2288, exitRow = 2833.0, exitColumn = 2189.2, exitAngle = 250.6 },
        { index = 4, row = 943, column = 2291, size = 512, floorTop = 976, floorLeft = 2321, floorBottom = 1185, floorRight = 2445, exitRow = 1138.3, exitColumn = 2356.6, exitAngle = 344.6 },
        { index = 5, row = 829, column = 3812, size = 256, floorTop = 860, floorLeft = 3844, floorBottom = 1040, floorRight = 4013, exitRow = 1000.3, exitColumn = 3867.8, exitAngle = 301.8 },
        { index = 6, row = 0, column = 4715, size = 512, floorTop = 19, floorLeft = 4746, floorBottom = 230, floorRight = 4856, exitRow = 185.6, exitColumn = 4813.3, exitAngle = 10.3 },
        { index = 7, row = 2612, column = 5099, size = 128, floorTop = 2643, floorLeft = 5131, floorBottom = 2685, floorRight = 5157, exitRow = 2638.3, exitColumn = 5132.0, exitAngle = 219.9 },
        { index = 8, row = 2751, column = 4889, size = 512, floorTop = 2848, floorLeft = 4920, floorBottom = 3061, floorRight = 5159, exitRow = 3042.7, exitColumn = 4951.1, exitAngle = 297.3 },
    },
}

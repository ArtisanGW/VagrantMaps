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
        ["0_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["1_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["2_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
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
        { row = 1748.5, column = 1781.7, angle = 148.0 },
        { row = 2492.3, column = 2267.8, angle = 179.0 },
        { row = 2840.0, column = 2128.4, angle = -95.8 },
        { row = 1171.3, column = 2351.8, angle = -8.8 },
        { row = 1010.2, column = 3878.1, angle = 31.5 },
        { row = 216.8, column = 4825.4, angle = 20.7 },
        { row = 2656.2, column = 5146.7, angle = -127.0 },
        { row = 3008.5, column = 4962.7, angle = -53.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1701, column = 1650, size = 256, floorTop = 1733, floorLeft = 1681, floorBottom = 1919, floorRight = 1793, exits = { { row = 1748.5, column = 1781.7, angle = 148.0 }, } },
        { index = 2, row = 2442, column = 2026, size = 512, floorTop = 2473, floorLeft = 2056, floorBottom = 2824, floorRight = 2357, exits = { { row = 2492.3, column = 2267.8, angle = 179.0 }, } },
        { index = 3, row = 2769, column = 2083, size = 256, floorTop = 2799, floorLeft = 2114, floorBottom = 2869, floorRight = 2288, exits = { { row = 2840.0, column = 2128.4, angle = 264.2 }, } },
        { index = 4, row = 943, column = 2291, size = 512, floorTop = 976, floorLeft = 2321, floorBottom = 1185, floorRight = 2445, exits = { { row = 1171.3, column = 2351.8, angle = 351.2 }, } },
        { index = 5, row = 829, column = 3812, size = 256, floorTop = 860, floorLeft = 3844, floorBottom = 1040, floorRight = 4013, exits = { { row = 1010.2, column = 3878.1, angle = 31.5 }, { row = 991.1, column = 3859.6, angle = 282.0 }, { row = 1017.5, column = 3852.4, angle = 0.0 }, } },
        { index = 6, row = 0, column = 4715, size = 512, floorTop = 19, floorLeft = 4746, floorBottom = 230, floorRight = 4856, exits = { { row = 216.8, column = 4825.4, angle = 20.7 }, } },
        { index = 7, row = 2612, column = 5099, size = 128, floorTop = 2643, floorLeft = 5131, floorBottom = 2685, floorRight = 5157, exits = { { row = 2656.2, column = 5146.7, angle = 233.0 }, } },
        { index = 8, row = 2751, column = 4889, size = 512, floorTop = 2848, floorLeft = 4920, floorBottom = 3061, floorRight = 5159, exits = { { row = 3008.5, column = 4962.7, angle = 306.5 }, } },
    },
}

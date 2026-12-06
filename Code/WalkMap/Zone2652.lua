-- Made by DevTools terrain_map/export_wayfarermap.py 2652; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[2652] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -3266.666015625, maxX = -1900.0, minY = -25.0, maxY = 2025.0 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 22280,
    firstColumn = 17570,
    width = 3420,
    height = 2600,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone2652_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 2,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 866.7, column = 11.9 },
        { row = 895.7, column = 10.3 },
        { row = 2460.8, column = 153.5 },
        { row = 241.7, column = 554.2 },
        { row = 413.8, column = 771.7 },
        { row = 230.2, column = 530.2 },
        { row = 436.0, column = 542.5 },
        { row = 447.6, column = 452.6 },
        { row = 460.2, column = 749.4 },
        { row = 427.2, column = 540.3 },
        { row = 229.9, column = 560.9 },
        { row = 218.3, column = 536.9 },
        { row = 177.9, column = 602.6 },
        { row = 184.9, column = 606.8 },
        { row = 421.9, column = 773.5 },
        { row = 455.3, column = 761.4 },
        { row = 703.8, column = 667.1 },
        { row = 716.0, column = 670.8 },
        { row = 463.0, column = 457.6 },
        { row = 294.4, column = 528.4 },
        { row = 422.3, column = 562.0 },
        { row = 505.0, column = 441.8 },
        { row = 490.7, column = 1501.8 },
        { row = 641.4, column = 2132.3 },
        { row = 613.1, column = 2112.4 },
        { row = 598.5, column = 2237.6 },
        { row = 579.4, column = 2121.8 },
        { row = 431.5, column = 2174.3 },
        { row = 436.9, column = 2129.7 },
        { row = 501.8, column = 2128.1 },
        { row = 413.0, column = 2164.4 },
        { row = 452.3, column = 2165.3 },
        { row = 507.0, column = 2141.1 },
        { row = 817.8, column = 3304.3 },
        { row = 817.5, column = 3319.2 },
        { row = 815.8, column = 3327.4 },
        { row = 812.1, column = 3334.5 },
        { row = 806.8, column = 3314.0 },
        { row = 804.7, column = 3320.3 },
        { row = 801.2, column = 3327.1 },
        { row = 818.1, column = 3311.5 },
        { row = 806.6, column = 3307.0 },
        { row = 1737.6, column = 3090.2 },
        { row = 1744.6, column = 3090.8 },
        { row = 1725.2, column = 3083.1 },
        { row = 1731.6, column = 3087.4 },
        { row = 1745.9, column = 3102.2 },
        { row = 1738.7, column = 3101.7 },
        { row = 1731.1, column = 3100.2 },
        { row = 1723.2, column = 3097.5 },
        { row = 1716.6, column = 3093.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1074.4, column = 2540.0, angle = 75.5 },
        { row = 19.6, column = 2486.3, angle = 79.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 903, column = 0, size = 512, floorTop = 948, floorLeft = 0, floorBottom = 1131, floorRight = 49, exits = { { row = 948.2, column = -86.3, angle = 207.0 }, } },
        { index = 2, row = 923, column = 2238, size = 512, floorTop = 954, floorLeft = 2269, floorBottom = 1160, floorRight = 2569, exits = { { row = 1074.4, column = 2540.0, angle = 75.5 }, } },
        { index = 3, row = 0, column = 2421, size = 128, floorTop = 1, floorLeft = 2453, floorBottom = 28, floorRight = 2499, exits = { { row = 19.6, column = 2486.3, angle = 79.0 }, } },
    },
}

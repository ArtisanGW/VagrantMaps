-- Made by DevTools terrain_map/export_wayfarermap.py 1411; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1411] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1716.6666259766, maxX = 1808.3332519531, minY = -7249.9995117188, maxY = -1962.4998779297 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 17830,
    firstColumn = 22350,
    width = 7305,
    height = 5190,
    tileSize = 1024,
    tileRows = 6,
    tileColumns = 8,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1411_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["1_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["4_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["4_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
        ["1_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["2_3"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 3680.0, column = 585.0, kind = "dungeon" },
        { row = 469.9, column = 3438.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 3367.3, column = 1144.8 },
        { row = 3361.8, column = 1143.6 },
        { row = 3356.0, column = 1144.4 },
        { row = 3350.3, column = 1145.3 },
        { row = 636.6, column = 1962.1 },
        { row = 622.5, column = 1941.9 },
        { row = 622.5, column = 1917.3 },
        { row = 793.5, column = 1532.0 },
        { row = 804.9, column = 1571.4 },
        { row = 17.2, column = 2132.1 },
        { row = 615.7, column = 1992.7 },
        { row = 634.9, column = 2004.9 },
        { row = 646.6, column = 1991.2 },
        { row = 686.8, column = 2066.9 },
        { row = 686.2, column = 2123.2 },
        { row = 674.8, column = 2175.0 },
        { row = 632.7, column = 2196.6 },
        { row = 621.1, column = 2241.4 },
        { row = 597.5, column = 2252.2 },
        { row = 1192.5, column = 3529.0 },
        { row = 1914.2, column = 3988.4 },
        { row = 4136.8, column = 4760.2 },
        { row = 4147.8, column = 4771.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 3653.9, column = 572.8, angle = 25.5 },
        { row = 519.7, column = 1346.6, angle = -99.0 },
        { row = 2266.4, column = 798.0, angle = -75.0 },
        { row = 811.1, column = 1511.3, angle = 137.5 },
        { row = 3380.1, column = 1927.0, angle = 11.5 },
        { row = 2792.3, column = 2035.9, angle = 161.0 },
        { row = 1024.6, column = 2389.4, angle = 79.0 },
        { row = 2845.7, column = 3362.6, angle = 6.5 },
        { row = 3374.4, column = 3168.2, angle = 87.5 },
        { row = 879.3, column = 3965.3, angle = 45.0 },
        { row = 1683.1, column = 3835.0, angle = 11.5 },
        { row = 1640.7, column = 3799.2, angle = -82.5 },
        { row = 1655.4, column = 3872.6, angle = 97.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_3"] = true,
        ["2_3"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 361, column = 1226, size = 512, floorTop = 392, floorLeft = 1255, floorBottom = 572, floorRight = 1526, exits = { { row = 519.7, column = 1346.6, angle = 261.0 }, } },
        { index = 2, row = 2219, column = 753, size = 128, floorTop = 2250, floorLeft = 784, floorBottom = 2281, floorRight = 833, exits = { { row = 2266.4, column = 798.0, angle = 285.0 }, } },
        { index = 3, row = 733, column = 1381, size = 512, floorTop = 763, floorLeft = 1412, floorBottom = 1008, floorRight = 1634, exits = { { row = 811.1, column = 1511.3, angle = 137.5 }, } },
        { index = 4, row = 3225, column = 1849, size = 256, floorTop = 3256, floorLeft = 1880, floorBottom = 3384, floorRight = 1945, exits = { { row = 3380.1, column = 1927.0, angle = 11.5 }, } },
        { index = 5, row = 2746, column = 1927, size = 512, floorTop = 2776, floorLeft = 1957, floorBottom = 2974, floorRight = 2051, exits = { { row = 2792.3, column = 2035.9, angle = 161.0 }, } },
        { index = 6, row = 900, column = 2174, size = 256, floorTop = 930, floorLeft = 2205, floorBottom = 1063, floorRight = 2394, exits = { { row = 1024.6, column = 2389.4, angle = 79.0 }, } },
        { index = 7, row = 2628, column = 3122, size = 512, floorTop = 2659, floorLeft = 3152, floorBottom = 2865, floorRight = 3391, exits = { { row = 2845.7, column = 3362.6, angle = 6.5 }, } },
        { index = 8, row = 3312, column = 3015, size = 256, floorTop = 3342, floorLeft = 3045, floorBottom = 3395, floorRight = 3173, exits = { { row = 3374.4, column = 3168.2, angle = 87.5 }, } },
        { index = 9, row = 739, column = 3687, size = 512, floorTop = 769, floorLeft = 3717, floorBottom = 957, floorRight = 3982, exits = { { row = 879.3, column = 3965.3, angle = 45.0 }, } },
        { index = 10, row = 1472, column = 3734, size = 256, floorTop = 1503, floorLeft = 3764, floorBottom = 1694, floorRight = 3888, exits = { { row = 1683.1, column = 3835.0, angle = 11.5 }, } },
        { index = 11, row = 1602, column = 3755, size = 256, floorTop = 1632, floorLeft = 3786, floorBottom = 1670, floorRight = 3885, exits = { { row = 1640.7, column = 3799.2, angle = 277.5 }, { row = 1655.4, column = 3872.6, angle = 97.5 }, } },
    },
}

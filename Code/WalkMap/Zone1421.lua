-- Made by DevTools terrain_map/export_wayfarermap.py 1421; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1421] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1133.3332519531, maxX = 1666.6666259766, minY = -750.0, maxY = 3449.9997558594 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 18000,
    firstColumn = 15860,
    width = 6000,
    height = 4320,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1421_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_1"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 3,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 2757.2, column = 2734.1, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 33.0, column = 1979.2 },
        { row = 433.6, column = 2618.5 },
        { row = 330.4, column = 3011.2 },
        { row = 3351.1, column = 2750.7 },
        { row = 3354.4, column = 2784.9 },
        { row = 4121.3, column = 3163.7 },
        { row = 4253.0, column = 2890.3 },
        { row = 230.1, column = 4343.9 },
        { row = 229.8, column = 4325.3 },
        { row = 4060.4, column = 4001.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 24.0, column = 2427.7, angle = 101.2 },
        { row = 929.6, column = 2274.2, angle = 19.7 },
        { row = 2024.5, column = 3337.5, angle = -76.8 },
        { row = 2901.8, column = 3509.9, angle = 65.0 },
        { row = 3892.1, column = 3392.1, angle = -44.1 },
        { row = 3510.4, column = 4387.0, angle = 48.5 },
        { row = 2183.4, column = 4939.3, angle = 12.0 },
        { row = 2466.9, column = 4983.1, angle = 51.5 },
        { row = 2806.6, column = 5098.2, angle = 66.0 },
        { row = 1990.3, column = 5833.4, angle = -31.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 0, column = 2193, size = 512, floorTop = 0, floorLeft = 2226, floorBottom = 82, floorRight = 2441, exits = { { row = 24.0, column = 2427.7, angle = 101.2 }, } },
        { index = 2, row = 700, column = 2166, size = 512, floorTop = 732, floorLeft = 2197, floorBottom = 943, floorRight = 2309, exits = { { row = 929.6, column = 2274.2, angle = 19.7 }, } },
        { index = 3, row = 1941, column = 3292, size = 256, floorTop = 1971, floorLeft = 3322, floorBottom = 2039, floorRight = 3440, exits = { { row = 2024.5, column = 3337.5, angle = 283.2 }, } },
        { index = 4, row = 2785, column = 3301, size = 256, floorTop = 2815, floorLeft = 3332, floorBottom = 2912, floorRight = 3523, exits = { { row = 2901.8, column = 3509.9, angle = 65.0 }, } },
        { index = 5, row = 3650, column = 3332, size = 512, floorTop = 3681, floorLeft = 3366, floorBottom = 3968, floorRight = 3643, exits = { { row = 3892.1, column = 3392.1, angle = 315.9 }, } },
        { index = 6, row = 3271, column = 4323, size = 512, floorTop = 3301, floorLeft = 4355, floorBottom = 3529, floorRight = 4591, exits = { { row = 3510.4, column = 4387.0, angle = 48.5 }, { row = 3511.3, column = 4376.5, angle = 318.5 }, { row = 3497.6, column = 4363.7, angle = 299.0 }, } },
        { index = 7, row = 2117, column = 4893, size = 128, floorTop = 2148, floorLeft = 4923, floorBottom = 2196, floorRight = 4954, exits = { { row = 2183.4, column = 4939.3, angle = 12.0 }, } },
        { index = 8, row = 2316, column = 4787, size = 512, floorTop = 2347, floorLeft = 4819, floorBottom = 2493, floorRight = 5011, exits = { { row = 2466.9, column = 4983.1, angle = 51.5 }, } },
        { index = 9, row = 2584, column = 4865, size = 512, floorTop = 2615, floorLeft = 4931, floorBottom = 2869, floorRight = 5111, exits = { { row = 2806.6, column = 5098.2, angle = 66.0 }, } },
        { index = 10, row = 1782, column = 5776, size = 512, floorTop = 1813, floorLeft = 5807, floorBottom = 2019, floorRight = 5934, exits = { { row = 1990.3, column = 5833.4, angle = 329.0 }, } },
    },
}

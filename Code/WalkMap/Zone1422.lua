-- Made by DevTools terrain_map/export_wayfarermap.py 1422; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1422] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 499.99996948242, maxX = 3366.6665039062, minY = -3883.3332519531, maxY = 416.66665649414 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 15960,
    firstColumn = 19500,
    width = 6120,
    height = 4400,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1422_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 3,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 1049.1, column = 1953.5, kind = "dungeon" },
        { row = 1049.3, column = 1953.5, kind = "dungeon" },
        { row = 2990.3, column = 4043.1, kind = "dungeon" },
        { row = 449.2, column = 5034.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2270.1, column = 703.9 },
        { row = 2269.8, column = 685.3 },
        { row = 1483.3, column = 2062.7 },
        { row = 1058.1, column = 2771.2 },
        { row = 1014.0, column = 2742.6 },
        { row = 970.5, column = 2760.0 },
        { row = 983.2, column = 2846.3 },
        { row = 1071.0, column = 2881.9 },
        { row = 1162.5, column = 2782.0 },
        { row = 958.9, column = 2798.9 },
        { row = 3365.0, column = 2694.9 },
        { row = 4134.8, column = 2725.5 },
        { row = 4131.1, column = 2776.5 },
        { row = 4180.1, column = 2801.8 },
        { row = 4202.3, column = 2795.4 },
        { row = 4214.1, column = 2775.9 },
        { row = 4146.1, column = 2754.3 },
        { row = 1179.7, column = 2909.9 },
        { row = 1242.0, column = 2959.0 },
        { row = 1219.0, column = 2979.5 },
        { row = 1299.0, column = 3269.0 },
        { row = 1757.8, column = 3218.4 },
        { row = 1891.4, column = 3109.6 },
        { row = 3231.1, column = 3133.3 },
        { row = 3226.5, column = 3155.8 },
        { row = 3191.4, column = 3119.7 },
        { row = 3181.7, column = 3139.5 },
        { row = 3301.5, column = 3169.7 },
        { row = 3309.8, column = 3142.2 },
        { row = 3263.8, column = 3135.3 },
        { row = 3259.9, column = 3155.4 },
        { row = 3338.8, column = 3125.4 },
        { row = 3317.1, column = 3203.1 },
        { row = 3240.0, column = 4017.2 },
        { row = 4264.5, column = 4108.7 },
        { row = 2092.4, column = 4683.5 },
        { row = 2037.1, column = 6037.9 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 4223.4, column = 1299.3, angle = 12.0 },
        { row = 4030.3, column = 2193.4, angle = -31.0 },
        { row = 885.7, column = 2845.0, angle = 0.7 },
        { row = 1803.1, column = 3809.7, angle = 83.5 },
        { row = 484.1, column = 4678.5, angle = -84.3 },
        { row = 501.3, column = 4750.4, angle = 95.7 },
        { row = 3976.9, column = 5528.8, angle = -161.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_3"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 4157, column = 1253, size = 128, floorTop = 4188, floorLeft = 1283, floorBottom = 4236, floorRight = 1314, exits = { { row = 4223.4, column = 1299.3, angle = 12.0 }, } },
        { index = 2, row = 3822, column = 2136, size = 512, floorTop = 3853, floorLeft = 2167, floorBottom = 4059, floorRight = 2294, exits = { { row = 4030.3, column = 2193.4, angle = 329.0 }, } },
        { index = 3, row = 746, column = 2772, size = 256, floorTop = 776, floorLeft = 2803, floorBottom = 899, floorRight = 2858, exits = { { row = 885.7, column = 2845.0, angle = 0.7 }, } },
        { index = 4, row = 1543, column = 3586, size = 512, floorTop = 1574, floorLeft = 3617, floorBottom = 1836, floorRight = 3833, exits = { { row = 1803.1, column = 3809.7, angle = 83.5 }, } },
        { index = 5, row = 433, column = 4631, size = 256, floorTop = 476, floorLeft = 4669, floorBottom = 515, floorRight = 4763, exits = { { row = 484.1, column = 4678.5, angle = 275.7 }, { row = 501.3, column = 4750.4, angle = 95.7 }, } },
        { index = 6, row = 3932, column = 5384, size = 512, floorTop = 3964, floorLeft = 5413, floorBottom = 4158, floorRight = 5669, exits = { { row = 3976.9, column = 5528.8, angle = 199.0 }, } },
    },
}

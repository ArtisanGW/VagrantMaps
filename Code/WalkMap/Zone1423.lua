-- Made by DevTools terrain_map/export_wayfarermap.py 1423; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1423] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 825.0, maxX = 3691.6669921875, minY = -6558.333984375, maxY = -2256.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 15565,
    firstColumn = 22705,
    width = 6125,
    height = 4400,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1423_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 3,
    outlineFlatTiles = {
        ["2_2"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 3385.3, column = 838.1, kind = "dungeon" },
        { row = 844.2, column = 1829.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1694.0, column = 64.0 },
        { row = 2152.8, column = 13.4 },
        { row = 3635.0, column = 812.2 },
        { row = 2487.4, column = 1478.5 },
        { row = 2432.1, column = 2832.9 },
        { row = 1048.8, column = 3446.2 },
        { row = 757.9, column = 3781.6 },
        { row = 2856.6, column = 4003.1 },
        { row = 2912.1, column = 4004.1 },
        { row = 2293.3, column = 4575.9 },
        { row = 2128.4, column = 4576.7 },
        { row = 2323.8, column = 4468.4 },
        { row = 2484.9, column = 4766.9 },
        { row = 2543.7, column = 4815.2 },
        { row = 2440.3, column = 4808.2 },
        { row = 2739.9, column = 4558.1 },
        { row = 2560.6, column = 4806.0 },
        { row = 2840.5, column = 4251.1 },
        { row = 2819.0, column = 4237.1 },
        { row = 2913.6, column = 4285.3 },
        { row = 2941.0, column = 4272.5 },
        { row = 2923.5, column = 4312.5 },
        { row = 2950.8, column = 4301.1 },
        { row = 2362.2, column = 4818.5 },
        { row = 2691.2, column = 4747.2 },
        { row = 2485.6, column = 4526.2 },
        { row = 2351.7, column = 4858.8 },
        { row = 2331.4, column = 4837.9 },
        { row = 2771.1, column = 5032.4 },
        { row = 2921.2, column = 4937.4 },
        { row = 2942.2, column = 4935.7 },
        { row = 3322.1, column = 5116.3 },
        { row = 3047.1, column = 4933.5 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2198.1, column = 604.7, angle = 83.5 },
        { row = 879.1, column = 1473.5, angle = -84.3 },
        { row = 896.3, column = 1545.4, angle = 95.7 },
        { row = 4371.9, column = 2323.8, angle = -161.0 },
        { row = 3079.1, column = 3596.1, angle = -109.5 },
        { row = 3245.6, column = 4139.1, angle = 109.5 },
        { row = 2006.9, column = 4871.4, angle = 40.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_0"] = true,
        ["0_1"] = true,
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_0"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["3_1"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1938, column = 381, size = 512, floorTop = 1969, floorLeft = 412, floorBottom = 2231, floorRight = 628, exits = { { row = 2198.1, column = 604.7, angle = 83.5 }, } },
        { index = 2, row = 828, column = 1426, size = 256, floorTop = 871, floorLeft = 1464, floorBottom = 910, floorRight = 1558, exits = { { row = 879.1, column = 1473.5, angle = 275.7 }, { row = 896.3, column = 1545.4, angle = 95.7 }, } },
        { index = 3, row = 4327, column = 2179, size = 512, floorTop = 4359, floorLeft = 2308, floorBottom = 4398, floorRight = 2353, exits = { { row = 4371.9, column = 2323.8, angle = 199.0 }, } },
        { index = 4, row = 3024, column = 3536, size = 512, floorTop = 3056, floorLeft = 3582, floorBottom = 3158, floorRight = 3778, exits = { { row = 3079.1, column = 3596.1, angle = 250.5 }, } },
        { index = 5, row = 3170, column = 3936, size = 256, floorTop = 3200, floorLeft = 3966, floorBottom = 3336, floorRight = 4152, exits = { { row = 3245.6, column = 4139.1, angle = 109.5 }, } },
        { index = 6, row = 1814, column = 4807, size = 256, floorTop = 1844, floorLeft = 4838, floorBottom = 2033, floorRight = 4999, exits = { { row = 2006.9, column = 4871.4, angle = 40.0 }, { row = 1990.8, column = 4850.3, angle = 290.5 }, { row = 2018.0, column = 4847.1, angle = 0.0 }, } },
    },
}

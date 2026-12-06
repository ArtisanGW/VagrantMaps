-- Made by DevTools terrain_map/export_wayfarermap.py 1432; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1432] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -6327.0830078125, maxX = -4487.5, minY = -4752.0830078125, maxY = -1993.7498779297 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 25385,
    firstColumn = 22390,
    width = 4270,
    height = 3165,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1432_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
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
        { row = 2362.0, column = 1605.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1139.9, column = 1324.2 },
        { row = 1435.2, column = 1330.3 },
        { row = 911.2, column = 1865.9 },
        { row = 1067.9, column = 2286.9 },
        { row = 934.2, column = 2939.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1964.8, column = 109.1, angle = -17.0 },
        { row = 1487.9, column = 1111.3, angle = 38.5 },
        { row = 2860.8, column = 1049.5, angle = -55.0 },
        { row = 246.8, column = 1712.4, angle = -128.0 },
        { row = 193.5, column = 1817.6, angle = -133.4 },
        { row = 903.0, column = 1657.8, angle = -173.3 },
        { row = 1166.0, column = 1337.0, angle = -124.5 },
        { row = 1841.9, column = 1709.2, angle = 55.0 },
        { row = 2346.0, column = 1635.7, angle = 142.0 },
        { row = 2398.8, column = 1735.9, angle = -134.5 },
        { row = 2410.5, column = 1555.1, angle = 63.5 },
        { row = 2357.2, column = 1502.5, angle = -116.5 },
        { row = 2120.7, column = 2523.4, angle = -153.5 },
        { row = 1623.9, column = 3122.3, angle = -96.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1664, column = 24, size = 512, floorTop = 1693, floorLeft = 53, floorBottom = 1975, floorRight = 276, exits = { { row = 1964.8, column = 109.1, angle = 343.0 }, } },
        { index = 2, row = 1422, column = 1056, size = 128, floorTop = 1453, floorLeft = 1087, floorBottom = 1500, floorRight = 1126, exits = { { row = 1487.9, column = 1111.3, angle = 38.5 }, } },
        { index = 3, row = 2806, column = 1004, size = 128, floorTop = 2836, floorLeft = 1036, floorBottom = 2874, floorRight = 1084, exits = { { row = 2860.8, column = 1049.5, angle = 305.0 }, } },
        { index = 4, row = 203, column = 1665, size = 128, floorTop = 235, floorLeft = 1697, floorBottom = 279, floorRight = 1741, exits = { { row = 246.8, column = 1712.4, angle = 232.0 }, } },
        { index = 5, row = 136, column = 1769, size = 128, floorTop = 181, floorLeft = 1801, floorBottom = 225, floorRight = 1844, exits = { { row = 193.5, column = 1817.6, angle = 226.6 }, } },
        { index = 6, row = 858, column = 1576, size = 512, floorTop = 889, floorLeft = 1606, floorBottom = 1104, floorRight = 1705, exits = { { row = 903.0, column = 1657.8, angle = 186.7 }, } },
        { index = 7, row = 1122, column = 1290, size = 128, floorTop = 1154, floorLeft = 1322, floorBottom = 1197, floorRight = 1366, exits = { { row = 1166.0, column = 1337.0, angle = 235.5 }, } },
        { index = 8, row = 1779, column = 1650, size = 128, floorTop = 1810, floorLeft = 1678, floorBottom = 1854, floorRight = 1723, exits = { { row = 1841.9, column = 1709.2, angle = 55.0 }, } },
        { index = 9, row = 2296, column = 1511, size = 512, floorTop = 2326, floorLeft = 1540, floorBottom = 2594, floorRight = 1731, exits = { { row = 2346.0, column = 1635.7, angle = 142.0 }, } },
        { index = 10, row = 2354, column = 1688, size = 128, floorTop = 2386, floorLeft = 1719, floorBottom = 2432, floorRight = 1761, exits = { { row = 2398.8, column = 1735.9, angle = 225.5 }, } },
        { index = 11, row = 2314, column = 1456, size = 256, floorTop = 2345, floorLeft = 1487, floorBottom = 2420, floorRight = 1568, exits = { { row = 2410.5, column = 1555.1, angle = 63.5 }, { row = 2357.2, column = 1502.5, angle = 243.5 }, } },
        { index = 12, row = 2076, column = 2475, size = 128, floorTop = 2108, floorLeft = 2506, floorBottom = 2155, floorRight = 2543, exits = { { row = 2120.7, column = 2523.4, angle = 206.5 }, } },
        { index = 13, row = 1584, column = 3078, size = 128, floorTop = 1614, floorLeft = 3109, floorBottom = 1647, floorRight = 3157, exits = { { row = 1623.9, column = 3122.3, angle = 263.5 }, } },
    },
}

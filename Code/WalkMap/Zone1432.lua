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
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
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
        { row = 1978.2, column = 106.2, angle = -15.7 },
        { row = 1508.9, column = 1121.1, angle = 25.2 },
        { row = 2869.2, column = 1028.0, angle = -68.2 },
        { row = 228.7, column = 1698.0, angle = -141.1 },
        { row = 174.6, column = 1805.1, angle = -146.5 },
        { row = 936.2, column = 1662.0, angle = -179.9 },
        { row = 1148.8, column = 1321.5, angle = -137.6 },
        { row = 1859.2, column = 1724.5, angle = 41.9 },
        { row = 2361.0, column = 1603.7, angle = -160.0 },
        { row = 2379.3, column = 1723.7, angle = -147.6 },
        { row = 2425.3, column = 1572.9, angle = 44.6 },
        { row = 2098.2, column = 2518.2, angle = -166.6 },
        { row = 1616.1, column = 3100.6, angle = -109.6 },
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
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1664, column = 24, size = 512, floorTop = 1693, floorLeft = 53, floorBottom = 1975, floorRight = 276, exitRow = 1978.2, exitColumn = 106.2, exitAngle = 344.3 },
        { index = 2, row = 1422, column = 1056, size = 128, floorTop = 1453, floorLeft = 1087, floorBottom = 1500, floorRight = 1126, exitRow = 1508.9, exitColumn = 1121.1, exitAngle = 25.2 },
        { index = 3, row = 2806, column = 1004, size = 128, floorTop = 2836, floorLeft = 1036, floorBottom = 2874, floorRight = 1084, exitRow = 2869.2, exitColumn = 1028.0, exitAngle = 291.8 },
        { index = 4, row = 203, column = 1665, size = 128, floorTop = 235, floorLeft = 1697, floorBottom = 279, floorRight = 1741, exitRow = 228.7, exitColumn = 1698.0, exitAngle = 218.9 },
        { index = 5, row = 136, column = 1769, size = 128, floorTop = 181, floorLeft = 1801, floorBottom = 225, floorRight = 1844, exitRow = 174.6, exitColumn = 1805.1, exitAngle = 213.5 },
        { index = 6, row = 858, column = 1576, size = 512, floorTop = 889, floorLeft = 1606, floorBottom = 1104, floorRight = 1705, exitRow = 936.2, exitColumn = 1662.0, exitAngle = 180.1 },
        { index = 7, row = 1122, column = 1290, size = 128, floorTop = 1154, floorLeft = 1322, floorBottom = 1197, floorRight = 1366, exitRow = 1148.8, exitColumn = 1321.5, exitAngle = 222.4 },
        { index = 8, row = 1779, column = 1650, size = 128, floorTop = 1810, floorLeft = 1678, floorBottom = 1854, floorRight = 1723, exitRow = 1859.2, exitColumn = 1724.5, exitAngle = 41.9 },
        { index = 9, row = 2296, column = 1511, size = 512, floorTop = 2326, floorLeft = 1540, floorBottom = 2594, floorRight = 1731, exitRow = 2361.0, exitColumn = 1603.7, exitAngle = 200.0 },
        { index = 10, row = 2354, column = 1688, size = 128, floorTop = 2386, floorLeft = 1719, floorBottom = 2432, floorRight = 1761, exitRow = 2379.3, exitColumn = 1723.7, exitAngle = 212.4 },
        { index = 11, row = 2314, column = 1456, size = 256, floorTop = 2345, floorLeft = 1487, floorBottom = 2420, floorRight = 1568, exitRow = 2425.3, exitColumn = 1572.9, exitAngle = 44.6 },
        { index = 12, row = 2076, column = 2475, size = 128, floorTop = 2108, floorLeft = 2506, floorBottom = 2155, floorRight = 2543, exitRow = 2098.2, exitColumn = 2518.2, exitAngle = 193.4 },
        { index = 13, row = 1584, column = 3078, size = 128, floorTop = 1614, floorLeft = 3109, floorBottom = 1647, floorRight = 3157, exitRow = 1616.1, exitColumn = 3100.6, exitAngle = 250.4 },
    },
}

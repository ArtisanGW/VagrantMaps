-- Made by DevTools terrain_map/export_wayfarermap.py 1433; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1433] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -10022.916015625, maxX = -8575.0, minY = -3852.083984375, maxY = -1681.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 30290,
    firstColumn = 22015,
    width = 3565,
    height = 2695,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1433_",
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
        { row = 2394.1, column = 3260.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1713.6, column = 1481.0 },
        { row = 1940.2, column = 1112.6 },
        { row = 650.1, column = 1919.9 },
        { row = 488.1, column = 1900.3 },
        { row = 686.4, column = 1907.1 },
        { row = 664.0, column = 1820.8 },
        { row = 459.7, column = 1959.9 },
        { row = 696.9, column = 1805.9 },
        { row = 748.9, column = 1906.7 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 598.2, column = 1198.8, angle = 93.0 },
        { row = 946.9, column = 867.0, angle = 52.5 },
        { row = 201.8, column = 1366.2, angle = 145.5 },
        { row = 782.8, column = 1685.7, angle = 142.0 },
        { row = 409.1, column = 1982.9, angle = 27.0 },
        { row = 833.6, column = 2017.2, angle = 141.5 },
        { row = 1020.7, column = 2321.5, angle = 9.5 },
        { row = 715.0, column = 1960.2, angle = -116.0 },
        { row = 647.8, column = 2495.8, angle = 155.0 },
        { row = 1959.5, column = 2361.2, angle = -125.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 537, column = 973, size = 512, floorTop = 567, floorLeft = 1004, floorBottom = 801, floorRight = 1219, exits = { { row = 598.2, column = 1198.8, angle = 93.0 }, } },
        { index = 2, row = 660, column = 701, size = 512, floorTop = 690, floorLeft = 732, floorBottom = 982, floorRight = 968, exits = { { row = 946.9, column = 867.0, angle = 52.5 }, } },
        { index = 3, row = 144, column = 1264, size = 256, floorTop = 183, floorLeft = 1295, floorBottom = 288, floorRight = 1383, exits = { { row = 201.8, column = 1366.2, angle = 145.5 }, } },
        { index = 4, row = 735, column = 1622, size = 128, floorTop = 767, floorLeft = 1652, floorBottom = 811, floorRight = 1698, exits = { { row = 782.8, column = 1685.7, angle = 142.0 }, } },
        { index = 5, row = 343, column = 1931, size = 128, floorTop = 374, floorLeft = 1960, floorBottom = 422, floorRight = 1997, exits = { { row = 409.1, column = 1982.9, angle = 27.0 }, } },
        { index = 6, row = 789, column = 1956, size = 128, floorTop = 820, floorLeft = 1986, floorBottom = 866, floorRight = 2026, exits = { { row = 833.6, column = 2017.2, angle = 141.5 }, } },
        { index = 7, row = 954, column = 2277, size = 128, floorTop = 985, floorLeft = 2307, floorBottom = 1033, floorRight = 2338, exits = { { row = 1020.7, column = 2321.5, angle = 9.5 }, } },
        { index = 8, row = 672, column = 1914, size = 128, floorTop = 703, floorLeft = 1946, floorBottom = 745, floorRight = 1991, exits = { { row = 715.0, column = 1960.2, angle = 244.0 }, } },
        { index = 9, row = 578, column = 2355, size = 512, floorTop = 618, floorLeft = 2386, floorBottom = 930, floorRight = 2598, exits = { { row = 647.8, column = 2495.8, angle = 155.0 }, } },
        { index = 10, row = 1916, column = 2314, size = 128, floorTop = 1947, floorLeft = 2345, floorBottom = 1991, floorRight = 2390, exits = { { row = 1959.5, column = 2361.2, angle = 235.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1553, column = 71, size = 42.666666666666664, floorTop = 1561, floorLeft = 79, floorBottom = 1581, floorRight = 100, rooms = { }, nodes = { } },
        { index = 2, row = 1624, column = 157, size = 85.33333333333333, floorTop = 1632, floorLeft = 165, floorBottom = 1664, floorRight = 198, rooms = { { floor = 1, height = 57.5, top = 1632.9, left = 168.1, bottom = 1646.8, right = 182.1 }, { floor = 1, height = 57.5, top = 1646.8, left = 168.1, bottom = 1660.4, right = 181.3 }, { floor = 1, height = 57.9, top = 1643.1, left = 181.3, bottom = 1660.2, right = 194.7 }, { floor = 2, height = 62.3, top = 1646.8, left = 165.7, bottom = 1663.5, right = 182.1 }, { floor = 2, height = 62.3, top = 1644.4, left = 182.1, bottom = 1663.6, right = 197.0 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 3, row = 1901, column = 124, size = 85.33333333333333, floorTop = 1909, floorLeft = 132, floorBottom = 1943, floorRight = 166, rooms = { }, nodes = { } },
        { index = 4, row = 1179, column = 950, size = 42.666666666666664, floorTop = 1187, floorLeft = 958, floorBottom = 1207, floorRight = 977, rooms = { }, nodes = { } },
        { index = 5, row = 1177, column = 984, size = 42.666666666666664, floorTop = 1185, floorLeft = 992, floorBottom = 1206, floorRight = 1013, rooms = { }, nodes = { } },
        { index = 6, row = 1216, column = 915, size = 85.33333333333333, floorTop = 1224, floorLeft = 923, floorBottom = 1256, floorRight = 955, rooms = { { floor = 1, height = 78.1, top = 1239.1, left = 923.5, bottom = 1253.3, right = 937.5 }, { floor = 1, height = 78.1, top = 1240.1, left = 937.4, bottom = 1253.4, right = 951.0 }, { floor = 1, height = 78.4, top = 1226.6, left = 933.8, bottom = 1240.2, right = 951.1 }, { floor = 2, height = 82.9, top = 1239.3, left = 937.4, bottom = 1255.8, right = 954.1 }, { floor = 2, height = 82.9, top = 1224.4, left = 935.1, bottom = 1239.4, right = 954.3 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 7, row = 1258, column = 889, size = 42.666666666666664, floorTop = 1266, floorLeft = 897, floorBottom = 1282, floorRight = 915, rooms = { }, nodes = { } },
        { index = 8, row = 739, column = 1269, size = 42.666666666666664, floorTop = 747, floorLeft = 1277, floorBottom = 765, floorRight = 1294, rooms = { }, nodes = { } },
        { index = 9, row = 1208, column = 1025, size = 170.66666666666666, floorTop = 1216, floorLeft = 1033, floorBottom = 1286, floorRight = 1066, rooms = { { floor = 1, height = 57.2, top = 1216.6, left = 1036.9, bottom = 1240.7, right = 1062.7 }, { floor = 1, height = 64.3, top = 1277.7, left = 1040.6, bottom = 1285.4, right = 1046.1 }, { floor = 1, height = 64.4, top = 1240.4, left = 1033.5, bottom = 1278.3, right = 1065.6 }, { floor = 2, height = 66.4, top = 1221.2, left = 1036.9, bottom = 1240.5, right = 1052.6 }, { floor = 2, height = 69.1, top = 1272.8, left = 1040.7, bottom = 1277.9, right = 1050.0 }, { floor = 2, height = 71.2, top = 1255.0, left = 1047.9, bottom = 1264.8, right = 1065.5 }, { floor = 2, height = 71.2, top = 1259.8, left = 1035.1, bottom = 1277.9, right = 1051.9 }, { floor = 2, height = 71.2, top = 1242.2, left = 1035.4, bottom = 1259.3, right = 1051.6 }, { floor = 2, height = 74.2, top = 1264.6, left = 1052.5, bottom = 1279.9, right = 1065.4 }, { floor = 3, height = 75.0, top = 1220.6, left = 1034.7, bottom = 1242.6, right = 1049.5 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 10, row = 1232, column = 1077, size = 85.33333333333333, floorTop = 1240, floorLeft = 1085, floorBottom = 1282, floorRight = 1136, rooms = { }, nodes = { } },
        { index = 11, row = 2286, column = 1251, size = 85.33333333333333, floorTop = 2294, floorLeft = 1259, floorBottom = 2325, floorRight = 1297, rooms = { }, nodes = { } },
        { index = 12, row = 2654, column = 1585, size = 42.666666666666664, floorTop = 2662, floorLeft = 1593, floorBottom = 2679, floorRight = 1610, rooms = { }, nodes = { } },
        { index = 13, row = 1311, column = 1965, size = 85.33333333333333, floorTop = 1319, floorLeft = 1973, floorBottom = 1354, floorRight = 2008, rooms = { }, nodes = { } },
        { index = 14, row = 1405, column = 2112, size = 170.66666666666666, floorTop = 1413, floorLeft = 2120, floorBottom = 1487, floorRight = 2182, rooms = { { floor = 1, height = 139.6, top = 1446.4, left = 2120.7, bottom = 1460.1, right = 2129.9 }, { floor = 1, height = 140.1, top = 1439.9, left = 2128.7, bottom = 1464.7, right = 2142.1 }, { floor = 1, height = 140.7, top = 1465.6, left = 2159.5, bottom = 1486.4, right = 2182.0 }, { floor = 1, height = 141.5, top = 1473.3, left = 2126.0, bottom = 1485.3, right = 2145.4 }, { floor = 1, height = 141.6, top = 1464.1, left = 2131.4, bottom = 1474.6, right = 2142.4 }, { floor = 1, height = 141.7, top = 1462.8, left = 2146.0, bottom = 1473.4, right = 2156.9 }, { floor = 1, height = 141.8, top = 1425.6, left = 2142.9, bottom = 1439.3, right = 2153.7 }, { floor = 1, height = 141.8, top = 1472.4, left = 2144.5, bottom = 1483.9, right = 2160.0 }, { floor = 1, height = 141.9, top = 1427.8, left = 2128.3, bottom = 1440.5, right = 2139.1 }, { floor = 1, height = 142.3, top = 1432.3, left = 2143.3, bottom = 1463.5, right = 2174.9 }, { floor = 2, height = 150.3, top = 1422.9, left = 2143.7, bottom = 1436.1, right = 2161.9 }, { floor = 2, height = 152.7, top = 1424.2, left = 2132.5, bottom = 1435.6, right = 2144.6 }, { floor = 1, height = 154.7, top = 1413.6, left = 2158.8, bottom = 1436.4, right = 2176.2 }, { floor = 2, height = 157.6, top = 1425.1, left = 2121.6, bottom = 1438.6, right = 2133.4 }, { floor = 2, height = 158.1, top = 1434.3, left = 2120.0, bottom = 1468.2, right = 2173.7 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, }, alliance = { { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 15, row = 2274, column = 1811, size = 42.666666666666664, floorTop = 2282, floorLeft = 1819, floorBottom = 2303, floorRight = 1837, rooms = { }, nodes = { } },
        { index = 16, row = 2277, column = 1849, size = 42.666666666666664, floorTop = 2285, floorLeft = 1857, floorBottom = 2298, floorRight = 1870, rooms = { }, nodes = { } },
        { index = 17, row = 2318, column = 1798, size = 42.666666666666664, floorTop = 2326, floorLeft = 1806, floorBottom = 2339, floorRight = 1819, rooms = { }, nodes = { } },
        { index = 18, row = 1289, column = 2388, size = 85.33333333333333, floorTop = 1297, floorLeft = 2396, floorBottom = 1354, floorRight = 2459, rooms = { { floor = 1, height = 115.7, top = 1324.3, left = 2441.9, bottom = 1331.4, right = 2458.3 }, { floor = 2, height = 126.9, top = 1297.3, left = 2396.1, bottom = 1353.5, right = 2452.2 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, }, } },
        { index = 19, row = 71, column = 3340, size = 85.33333333333333, floorTop = 79, floorLeft = 3348, floorBottom = 143, floorRight = 3409, rooms = { { floor = 1, height = 38.1, top = 79.3, left = 3381.0, bottom = 96.2, right = 3390.9 }, { floor = 2, height = 49.4, top = 82.6, left = 3348.7, bottom = 143.0, right = 3409.0 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 20, row = 425, column = 3024, size = 42.666666666666664, floorTop = 433, floorLeft = 3032, floorBottom = 453, floorRight = 3052, rooms = { }, nodes = { } },
        { index = 21, row = 1027, column = 3298, size = 42.666666666666664, floorTop = 1035, floorLeft = 3306, floorBottom = 1054, floorRight = 3326, rooms = { }, nodes = { } },
        { index = 22, row = 1116, column = 3400, size = 85.33333333333333, floorTop = 1124, floorLeft = 3408, floorBottom = 1160, floorRight = 3439, rooms = { }, nodes = { } },
        { index = 23, row = 1128, column = 3238, size = 85.33333333333333, floorTop = 1136, floorLeft = 3246, floorBottom = 1172, floorRight = 3286, rooms = { { floor = 1, height = 37.0, top = 1145.4, left = 3267.8, bottom = 1163.5, right = 3285.3 }, { floor = 1, height = 37.0, top = 1140.3, left = 3255.8, bottom = 1157.3, right = 3273.3 }, { floor = 1, height = 37.3, top = 1152.6, left = 3250.1, bottom = 1169.5, right = 3269.4 }, { floor = 2, height = 41.7, top = 1136.7, left = 3253.1, bottom = 1157.3, right = 3274.2 }, { floor = 2, height = 41.8, top = 1151.3, left = 3246.7, bottom = 1171.4, right = 3269.6 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, }, } },
    },
}

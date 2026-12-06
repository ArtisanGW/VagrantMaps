-- Made by DevTools terrain_map/export_wayfarermap.py 1447; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1447] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 1960.4166259766, maxX = 5341.6665039062, minY = -8347.916015625, maxY = -3277.0832519531 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 13590,
    firstColumn = 23930,
    width = 7045,
    height = 5015,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1447_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
        ["0_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["1_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["2_3"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 4709.9, column = 1858.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 275.8, column = 971.5 },
        { row = 116.4, column = 619.2 },
        { row = 541.8, column = 674.1 },
        { row = 3139.4, column = 2769.3 },
        { row = 3592.1, column = 3003.7 },
        { row = 3740.0, column = 3073.3 },
        { row = 1358.8, column = 3739.2 },
        { row = 1111.6, column = 4593.6 },
        { row = 1712.0, column = 4725.6 },
        { row = 1625.9, column = 4604.0 },
        { row = 1648.8, column = 4550.4 },
        { row = 1346.8, column = 4313.5 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1047.5, column = 578.9, angle = -72.0 },
        { row = 1603.1, column = 712.7, angle = -160.0 },
        { row = 1342.4, column = 1676.9, angle = 15.0 },
        { row = 1267.8, column = 1681.9, angle = -165.0 },
        { row = 1439.2, column = 1614.4, angle = 120.9 },
        { row = 1453.8, column = 1542.9, angle = -59.1 },
        { row = 1574.6, column = 1448.8, angle = 178.5 },
        { row = 1644.9, column = 1422.8, angle = -1.5 },
        { row = 1380.8, column = 1235.0, angle = -107.5 },
        { row = 1425.2, column = 1295.4, angle = 72.5 },
        { row = 1124.1, column = 2249.9, angle = 106.6 },
        { row = 1121.0, column = 2175.5, angle = -73.4 },
        { row = 1084.0, column = 1952.6, angle = 176.0 },
        { row = 1289.3, column = 2140.5, angle = 17.5 },
        { row = 1214.4, column = 2142.3, angle = -162.5 },
        { row = 1319.0, column = 1897.0, angle = 32.6 },
        { row = 1246.6, column = 1879.4, angle = -147.4 },
        { row = 1423.3, column = 1963.2, angle = -170.7 },
        { row = 1495.8, column = 1950.5, angle = 9.2 },
        { row = 3152.4, column = 2034.5, angle = 179.5 },
        { row = 3587.6, column = 2068.5, angle = -76.0 },
        { row = 59.2, column = 2592.9, angle = -66.5 },
        { row = 116.3, column = 2436.7, angle = 149.5 },
        { row = 137.1, column = 2571.4, angle = -134.5 },
        { row = 311.8, column = 2511.9, angle = -122.0 },
        { row = 2442.8, column = 3816.9, angle = -80.0 },
        { row = 3134.5, column = 4193.1, angle = -35.0 },
        { row = 3090.3, column = 4253.6, angle = 145.0 },
        { row = 3958.0, column = 4354.6, angle = 161.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["2_1"] = true,
        ["2_2"] = true,
        ["3_1"] = true,
        ["3_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 836, column = 437, size = 512, floorTop = 865, floorLeft = 467, floorBottom = 1096, floorRight = 733, exits = { { row = 1047.5, column = 578.9, angle = 288.0 }, } },
        { index = 2, row = 1558, column = 638, size = 256, floorTop = 1590, floorLeft = 669, floorBottom = 1773, floorRight = 804, exits = { { row = 1603.1, column = 712.7, angle = 200.0 }, } },
        { index = 3, row = 1223, column = 1634, size = 256, floorTop = 1255, floorLeft = 1666, floorBottom = 1354, floorRight = 1698, exits = { { row = 1342.4, column = 1676.9, angle = 15.0 }, { row = 1267.8, column = 1681.9, angle = 195.0 }, } },
        { index = 4, row = 1383, column = 1489, size = 256, floorTop = 1424, floorLeft = 1533, floorBottom = 1464, floorRight = 1629, exits = { { row = 1439.2, column = 1614.4, angle = 120.9 }, { row = 1453.8, column = 1542.9, angle = 300.9 }, } },
        { index = 5, row = 1531, column = 1379, size = 256, floorTop = 1562, floorLeft = 1409, floorBottom = 1656, floorRight = 1456, exits = { { row = 1574.6, column = 1448.8, angle = 178.5 }, { row = 1644.9, column = 1422.8, angle = 358.5 }, } },
        { index = 6, row = 1339, column = 1189, size = 256, floorTop = 1370, floorLeft = 1220, floorBottom = 1434, floorRight = 1308, exits = { { row = 1380.8, column = 1235.0, angle = 252.5 }, { row = 1425.2, column = 1295.4, angle = 72.5 }, } },
        { index = 7, row = 1074, column = 2121, size = 256, floorTop = 1104, floorLeft = 2163, floorBottom = 1134, floorRight = 2262, exits = { { row = 1124.1, column = 2249.9, angle = 106.6 }, { row = 1121.0, column = 2175.5, angle = 286.6 }, } },
        { index = 8, row = 1040, column = 1900, size = 128, floorTop = 1070, floorLeft = 1930, floorBottom = 1118, floorRight = 1963, exits = { { row = 1084.0, column = 1952.6, angle = 176.0 }, } },
        { index = 9, row = 1170, column = 2094, size = 256, floorTop = 1202, floorLeft = 2129, floorBottom = 1301, floorRight = 2160, exits = { { row = 1289.3, column = 2140.5, angle = 17.5 }, { row = 1214.4, column = 2142.3, angle = 197.5 }, } },
        { index = 10, row = 1192, column = 1837, size = 256, floorTop = 1235, floorLeft = 1867, floorBottom = 1332, floorRight = 1912, exits = { { row = 1319.0, column = 1897.0, angle = 32.6 }, { row = 1246.6, column = 1879.4, angle = 212.6 }, } },
        { index = 11, row = 1371, column = 1905, size = 256, floorTop = 1408, floorLeft = 1935, floorBottom = 1505, floorRight = 1971, exits = { { row = 1423.3, column = 1963.2, angle = 189.3 }, { row = 1495.8, column = 1950.5, angle = 9.2 }, } },
        { index = 12, row = 3109, column = 1983, size = 128, floorTop = 3139, floorLeft = 2013, floorBottom = 3187, floorRight = 2045, exits = { { row = 3152.4, column = 2034.5, angle = 179.5 }, } },
        { index = 13, row = 3541, column = 2024, size = 128, floorTop = 3571, floorLeft = 2056, floorBottom = 3602, floorRight = 2103, exits = { { row = 3587.6, column = 2068.5, angle = 284.0 }, } },
        { index = 14, row = 8, column = 2548, size = 128, floorTop = 40, floorLeft = 2579, floorBottom = 76, floorRight = 2628, exits = { { row = 59.2, column = 2592.9, angle = 293.5 }, } },
        { index = 15, row = 69, column = 2375, size = 128, floorTop = 100, floorLeft = 2405, floorBottom = 146, floorRight = 2447, exits = { { row = 116.3, column = 2436.7, angle = 149.5 }, } },
        { index = 16, row = 93, column = 2523, size = 128, floorTop = 125, floorLeft = 2555, floorBottom = 170, floorRight = 2599, exits = { { row = 137.1, column = 2571.4, angle = 225.5 }, } },
        { index = 17, row = 268, column = 2465, size = 128, floorTop = 300, floorLeft = 2497, floorBottom = 342, floorRight = 2541, exits = { { row = 311.8, column = 2511.9, angle = 238.0 }, } },
        { index = 18, row = 2398, column = 3773, size = 128, floorTop = 2428, floorLeft = 3805, floorBottom = 2459, floorRight = 3851, exits = { { row = 2442.8, column = 3816.9, angle = 280.0 }, } },
        { index = 19, row = 3043, column = 4149, size = 256, floorTop = 3073, floorLeft = 4181, floorBottom = 3148, floorRight = 4266, exits = { { row = 3134.5, column = 4193.1, angle = 325.0 }, { row = 3090.3, column = 4253.6, angle = 145.0 }, } },
        { index = 20, row = 3912, column = 4297, size = 128, floorTop = 3943, floorLeft = 4327, floorBottom = 3989, floorRight = 4365, exits = { { row = 3958.0, column = 4354.6, angle = 161.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 464, column = 213, size = 42.666666666666664, floorTop = 472, floorLeft = 221, floorBottom = 486, floorRight = 236, rooms = { }, nodes = { } },
        { index = 2, row = 181, column = 52, size = 170.66666666666666, floorTop = 189, floorLeft = 60, floorBottom = 281, floorRight = 134, rooms = { { floor = 1, height = 1542.5, top = 189.6, left = 61.0, bottom = 262.0, right = 133.0 }, { floor = 2, height = 1551.7, top = 249.9, left = 74.8, bottom = 280.1, right = 94.1 }, { floor = 2, height = 1553.0, top = 235.0, left = 63.2, bottom = 258.3, right = 114.7 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, { id = 63, x = 7787.72, y = -2404.10, z = 489.56 }, }, alliance = { { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, { id = 49, x = 7458.45, y = -2487.21, z = 462.33 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, }, } },
        { index = 3, row = 452, column = 74, size = 85.33333333333333, floorTop = 460, floorLeft = 82, floorBottom = 504, floorRight = 134, rooms = { { floor = 1, height = 1542.9, top = 460.9, left = 82.4, bottom = 503.2, right = 131.2 }, { floor = 2, height = 1557.2, top = 465.8, left = 108.3, bottom = 492.1, right = 133.5 }, { floor = 2, height = 1559.4, top = 473.9, left = 93.6, bottom = 490.3, right = 109.9 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 61, x = 2302.39, y = -2524.55, z = 104.40 }, { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, }, alliance = { { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, { id = 49, x = 7458.45, y = -2487.21, z = 462.33 }, }, } },
        { index = 4, row = 649, column = 124, size = 85.33333333333333, floorTop = 657, floorLeft = 132, floorBottom = 710, floorRight = 176, rooms = { }, nodes = { } },
        { index = 5, row = 707, column = 498, size = 85.33333333333333, floorTop = 715, floorLeft = 506, floorBottom = 758, floorRight = 543, rooms = { { floor = 1, height = 1647.4, top = 719.9, left = 506.5, bottom = 758.0, right = 542.6 }, { floor = 2, height = 1686.9, top = 715.8, left = 506.8, bottom = 747.3, right = 538.1 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 61, x = 2302.39, y = -2524.55, z = 104.40 }, }, alliance = { { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, }, } },
        { index = 6, row = 3912, column = 744, size = 170.66666666666666, floorTop = 3920, floorLeft = 752, floorBottom = 4008, floorRight = 843, rooms = { { floor = 1, height = 99.3, top = 3920.6, left = 800.4, bottom = 3930.3, right = 810.8 }, { floor = 1, height = 99.3, top = 3997.7, left = 795.9, bottom = 4007.4, right = 806.3 }, { floor = 1, height = 99.3, top = 3986.8, left = 794.4, bottom = 3998.2, right = 809.8 }, { floor = 1, height = 99.3, top = 3929.8, left = 797.3, bottom = 3941.2, right = 812.7 }, { floor = 1, height = 99.3, top = 3960.8, left = 833.9, bottom = 3971.2, right = 842.2 }, { floor = 1, height = 99.3, top = 3956.8, left = 764.6, bottom = 3967.2, right = 772.9 }, { floor = 1, height = 99.3, top = 3954.0, left = 752.9, bottom = 3969.4, right = 765.1 }, { floor = 1, height = 99.6, top = 3938.5, left = 775.9, bottom = 3989.6, right = 831.0 }, { floor = 2, height = 103.8, top = 3928.6, left = 821.1, bottom = 3947.2, right = 840.7 }, { floor = 2, height = 103.9, top = 3925.3, left = 769.0, bottom = 3944.5, right = 788.6 }, { floor = 2, height = 103.9, top = 3981.0, left = 766.0, bottom = 3999.7, right = 785.6 }, { floor = 2, height = 103.9, top = 3983.4, left = 818.0, bottom = 4002.6, right = 837.8 }, { floor = 1, height = 104.1, top = 3921.1, left = 782.4, bottom = 3934.2, right = 801.3 }, { floor = 1, height = 104.1, top = 3921.6, left = 809.2, bottom = 3936.0, right = 828.0 }, { floor = 2, height = 104.1, top = 3939.6, left = 765.9, bottom = 3958.4, right = 779.6 }, { floor = 1, height = 104.1, top = 3942.8, left = 829.2, bottom = 3961.7, right = 842.1 }, { floor = 1, height = 104.2, top = 3991.9, left = 778.8, bottom = 4006.3, right = 797.6 }, { floor = 1, height = 104.2, top = 3993.8, left = 805.4, bottom = 4006.9, right = 824.4 }, { floor = 1, height = 104.2, top = 3966.3, left = 765.3, bottom = 3985.1, right = 777.6 }, { floor = 2, height = 104.2, top = 3969.5, left = 827.2, bottom = 3988.4, right = 841.5 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 7, row = 3766, column = 862, size = 42.666666666666664, floorTop = 3774, floorLeft = 870, floorBottom = 3791, floorRight = 888, rooms = { }, nodes = { } },
        { index = 8, row = 4152, column = 695, size = 42.666666666666664, floorTop = 4160, floorLeft = 703, floorBottom = 4178, floorRight = 721, rooms = { }, nodes = { } },
        { index = 9, row = 4010, column = 644, size = 42.666666666666664, floorTop = 4018, floorLeft = 652, floorBottom = 4041, floorRight = 677, rooms = { }, nodes = { } },
        { index = 10, row = 4254, column = 530, size = 42.666666666666664, floorTop = 4262, floorLeft = 538, floorBottom = 4278, floorRight = 555, rooms = { }, nodes = { } },
        { index = 11, row = 2068, column = 2245, size = 85.33333333333333, floorTop = 2076, floorLeft = 2253, floorBottom = 2141, floorRight = 2318, rooms = { { floor = 1, height = 270.3, top = 2119.1, left = 2258.5, bottom = 2134.1, right = 2274.0 }, { floor = 2, height = 281.5, top = 2076.8, left = 2253.3, bottom = 2140.9, right = 2317.4 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 12, row = 2992, column = 2245, size = 42.666666666666664, floorTop = 3000, floorLeft = 2253, floorBottom = 3018, floorRight = 2269, rooms = { }, nodes = { } },
        { index = 13, row = 2554, column = 2898, size = 170.66666666666666, floorTop = 2562, floorLeft = 2906, floorBottom = 2702, floorRight = 3050, rooms = { }, nodes = { } },
        { index = 14, row = 4152, column = 3216, size = 42.666666666666664, floorTop = 4160, floorLeft = 3224, floorBottom = 4181, floorRight = 3248, rooms = { }, nodes = { } },
        { index = 15, row = 2547, column = 3954, size = 170.66666666666666, floorTop = 2555, floorLeft = 3962, floorBottom = 2693, floorRight = 4099, rooms = { }, nodes = { } },
    },
}

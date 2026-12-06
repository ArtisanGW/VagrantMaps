-- Made by DevTools terrain_map/export_wayfarermap.py 1437; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1437] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -4904.1665039062, maxX = -2147.9165039062, minY = -4525.0, maxY = -389.58331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 22575,
    firstColumn = 20465,
    width = 5925,
    height = 4265,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1437_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 3742.1, column = 813.4 },
        { row = 3302.3, column = 1914.6 },
        { row = 3853.2, column = 1537.9 },
        { row = 2336.2, column = 2905.3 },
        { row = 150.1, column = 3700.7 },
        { row = 260.2, column = 3367.9 },
        { row = 218.1, column = 3550.8 },
        { row = 3949.9, column = 3249.2 },
        { row = 4245.2, column = 3255.3 },
        { row = 3721.2, column = 3790.9 },
        { row = 3877.9, column = 4211.9 },
        { row = 3744.2, column = 4864.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 4255.2, column = 115.4, angle = -121.0 },
        { row = 3944.0, column = 277.2, angle = 80.5 },
        { row = 3447.5, column = 1019.2, angle = -124.5 },
        { row = 4149.6, column = 1779.8, angle = 16.5 },
        { row = 333.4, column = 1998.2, angle = 23.0 },
        { row = 258.8, column = 1992.8, angle = -157.0 },
        { row = 366.5, column = 2587.6, angle = -35.0 },
        { row = 2199.5, column = 2397.3, angle = -123.5 },
        { row = 2559.6, column = 3071.9, angle = 74.0 },
        { row = 247.0, column = 4007.4, angle = -174.0 },
        { row = 1618.6, column = 3930.2, angle = -37.0 },
        { row = 3056.8, column = 3637.4, angle = -128.0 },
        { row = 3003.5, column = 3742.6, angle = -133.4 },
        { row = 3713.0, column = 3582.8, angle = -173.3 },
        { row = 3976.0, column = 3262.0, angle = -124.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["3_3"] = true,
        ["3_5"] = true,
        ["4_5"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 3889, column = 211, size = 128, floorTop = 3920, floorLeft = 244, floorBottom = 3954, floorRight = 291, exits = { { row = 3944.0, column = 277.2, angle = 80.5 }, } },
        { index = 2, row = 3404, column = 972, size = 128, floorTop = 3435, floorLeft = 1003, floorBottom = 3478, floorRight = 1048, exits = { { row = 3447.5, column = 1019.2, angle = 235.5 }, } },
        { index = 3, row = 4083, column = 1732, size = 128, floorTop = 4115, floorLeft = 1762, floorBottom = 4162, floorRight = 1793, exits = { { row = 4149.6, column = 1779.8, angle = 16.5 }, } },
        { index = 4, row = 215, column = 1951, size = 256, floorTop = 247, floorLeft = 1981, floorBottom = 345, floorRight = 2012, exits = { { row = 333.4, column = 1998.2, angle = 23.0 }, { row = 258.8, column = 1992.8, angle = 203.0 }, } },
        { index = 5, row = 307, column = 2544, size = 128, floorTop = 338, floorLeft = 2573, floorBottom = 380, floorRight = 2619, exits = { { row = 366.5, column = 2587.6, angle = 325.0 }, } },
        { index = 6, row = 2156, column = 2350, size = 128, floorTop = 2188, floorLeft = 2380, floorBottom = 2230, floorRight = 2425, exits = { { row = 2199.5, column = 2397.3, angle = 236.5 }, } },
        { index = 7, row = 2359, column = 2705, size = 512, floorTop = 2390, floorLeft = 2736, floorBottom = 2689, floorRight = 3127, exits = { { row = 2559.6, column = 3071.9, angle = 74.0 }, } },
        { index = 8, row = 203, column = 3862, size = 512, floorTop = 234, floorLeft = 3891, floorBottom = 454, floorRight = 4114, exits = { { row = 247.0, column = 4007.4, angle = 186.0 }, } },
        { index = 9, row = 1343, column = 3760, size = 512, floorTop = 1374, floorLeft = 3790, floorBottom = 1659, floorRight = 4031, exits = { { row = 1618.6, column = 3930.2, angle = 323.0 }, } },
        { index = 10, row = 3013, column = 3590, size = 128, floorTop = 3045, floorLeft = 3622, floorBottom = 3089, floorRight = 3666, exits = { { row = 3056.8, column = 3637.4, angle = 232.0 }, } },
        { index = 11, row = 2946, column = 3694, size = 128, floorTop = 2991, floorLeft = 3726, floorBottom = 3035, floorRight = 3769, exits = { { row = 3003.5, column = 3742.6, angle = 226.6 }, } },
        { index = 12, row = 3668, column = 3501, size = 512, floorTop = 3699, floorLeft = 3531, floorBottom = 3914, floorRight = 3630, exits = { { row = 3713.0, column = 3582.8, angle = 186.7 }, } },
        { index = 13, row = 3932, column = 3215, size = 128, floorTop = 3964, floorLeft = 3247, floorBottom = 4007, floorRight = 3291, exits = { { row = 3976.0, column = 3262.0, angle = 235.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 2314, column = 923, size = 170.66666666666666, floorTop = 2322, floorLeft = 931, floorBottom = 2419, floorRight = 1029, rooms = { { floor = 1, height = 4.7, top = 2371.4, left = 956.4, bottom = 2401.9, right = 990.0 }, { floor = 1, height = 10.4, top = 2347.2, left = 982.4, bottom = 2359.4, right = 995.9 }, { floor = 1, height = 11.0, top = 2352.6, left = 971.1, bottom = 2372.5, right = 996.8 }, { floor = 1, height = 11.5, top = 2339.6, left = 952.1, bottom = 2358.6, right = 968.5 }, { floor = 1, height = 11.5, top = 2365.1, left = 1000.0, bottom = 2384.1, right = 1016.3 }, { floor = 1, height = 12.1, top = 2360.6, left = 955.3, bottom = 2373.1, right = 967.8 }, { floor = 2, height = 12.1, top = 2377.8, left = 986.4, bottom = 2390.3, right = 998.9 }, { floor = 1, height = 12.1, top = 2347.7, left = 962.1, bottom = 2360.2, right = 974.6 }, { floor = 1, height = 12.1, top = 2364.9, left = 993.3, bottom = 2377.4, right = 1005.8 }, { floor = 1, height = 12.3, top = 2353.8, left = 945.9, bottom = 2370.7, right = 961.1 }, { floor = 1, height = 12.3, top = 2379.3, left = 993.8, bottom = 2396.1, right = 1009.0 }, { floor = 2, height = 15.1, top = 2347.0, left = 1003.8, bottom = 2370.2, right = 1028.4 }, { floor = 2, height = 15.8, top = 2322.1, left = 956.9, bottom = 2345.3, right = 981.5 }, { floor = 3, height = 16.0, top = 2364.9, left = 955.2, bottom = 2404.4, right = 990.7 }, { floor = 2, height = 17.0, top = 2365.8, left = 931.6, bottom = 2392.8, right = 958.1 }, { floor = 2, height = 17.0, top = 2391.3, left = 979.4, bottom = 2418.3, right = 1005.9 }, { floor = 4, height = 20.3, top = 2359.3, left = 947.6, bottom = 2378.2, right = 964.5 }, { floor = 4, height = 20.3, top = 2380.0, left = 986.6, bottom = 2398.9, right = 1002.9 }, { floor = 5, height = 23.9, top = 2349.4, left = 954.9, bottom = 2364.1, right = 969.2 }, { floor = 5, height = 23.9, top = 2370.1, left = 993.9, bottom = 2384.8, right = 1008.2 }, { floor = 5, height = 25.4, top = 2369.8, left = 932.9, bottom = 2391.8, right = 958.9 }, { floor = 5, height = 25.4, top = 2393.5, left = 977.9, bottom = 2416.7, right = 1002.1 }, { floor = 3, height = 26.2, top = 2339.7, left = 960.1, bottom = 2354.2, right = 975.4 }, { floor = 3, height = 26.2, top = 2360.1, left = 998.4, bottom = 2374.9, right = 1013.3 }, { floor = 5, height = 27.1, top = 2343.8, left = 953.9, bottom = 2401.8, right = 1003.1 }, { floor = 3, height = 28.7, top = 2322.6, left = 958.4, bottom = 2344.6, right = 980.5 }, { floor = 3, height = 28.7, top = 2347.5, left = 1005.2, bottom = 2369.0, right = 1027.4 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 2, row = 2308, column = 856, size = 85.33333333333333, floorTop = 2316, floorLeft = 864, floorBottom = 2356, floorRight = 899, rooms = { { floor = 1, height = 11.2, top = 2338.1, left = 871.9, bottom = 2355.7, right = 890.1 }, { floor = 1, height = 11.2, top = 2326.2, left = 878.2, bottom = 2343.9, right = 895.3 }, { floor = 1, height = 11.6, top = 2320.4, left = 866.2, bottom = 2341.4, right = 883.2 }, { floor = 2, height = 16.0, top = 2323.6, left = 878.2, bottom = 2344.8, right = 899.0 }, { floor = 2, height = 16.0, top = 2316.9, left = 864.3, bottom = 2339.9, right = 884.5 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 3, row = 2295, column = 879, size = 42.666666666666664, floorTop = 2303, floorLeft = 887, floorBottom = 2322, floorRight = 907, rooms = { }, nodes = { } },
        { index = 4, row = 2450, column = 984, size = 170.66666666666666, floorTop = 2458, floorLeft = 992, floorBottom = 2530, floorRight = 1031, rooms = { { floor = 1, height = 2.9, top = 2504.5, left = 998.4, bottom = 2528.5, right = 1024.3 }, { floor = 1, height = 10.1, top = 2459.8, left = 1011.2, bottom = 2472.4, right = 1020.5 }, { floor = 1, height = 10.1, top = 2466.8, left = 995.5, bottom = 2504.7, right = 1027.6 }, { floor = 1, height = 10.6, top = 2458.8, left = 1012.9, bottom = 2467.2, right = 1022.8 }, { floor = 2, height = 12.1, top = 2504.6, left = 1008.5, bottom = 2523.9, right = 1024.3 }, { floor = 2, height = 13.8, top = 2463.9, left = 992.9, bottom = 2529.4, right = 1030.6 }, { floor = 2, height = 16.9, top = 2480.4, left = 995.6, bottom = 2490.1, right = 1013.2 }, { floor = 2, height = 16.9, top = 2467.3, left = 1009.3, bottom = 2485.3, right = 1026.1 }, { floor = 2, height = 16.9, top = 2485.8, left = 1009.6, bottom = 2502.9, right = 1025.8 }, { floor = 3, height = 16.9, top = 2502.6, left = 1011.6, bottom = 2524.5, right = 1026.5 }, { floor = 2, height = 17.0, top = 2465.2, left = 995.8, bottom = 2480.5, right = 1008.7 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 5, row = 2432, column = 1030, size = 85.33333333333333, floorTop = 2440, floorLeft = 1038, floorBottom = 2470, floorRight = 1069, rooms = { }, nodes = { } },
        { index = 6, row = 2409, column = 1055, size = 42.666666666666664, floorTop = 2417, floorLeft = 1063, floorBottom = 2437, floorRight = 1083, rooms = { }, nodes = { } },
        { index = 7, row = 2382, column = 1063, size = 42.666666666666664, floorTop = 2390, floorLeft = 1071, floorBottom = 2406, floorRight = 1090, rooms = { }, nodes = { } },
        { index = 8, row = 2419, column = 783, size = 85.33333333333333, floorTop = 2427, floorLeft = 791, floorBottom = 2469, floorRight = 842, rooms = { }, nodes = { } },
        { index = 9, row = 1320, column = 1739, size = 85.33333333333333, floorTop = 1328, floorLeft = 1747, floorBottom = 1348, floorRight = 1774, rooms = { }, nodes = { } },
        { index = 10, row = 2898, column = 1677, size = 170.66666666666666, floorTop = 2906, floorLeft = 1685, floorBottom = 3043, floorRight = 1712, rooms = { }, nodes = { } },
        { index = 11, row = 2819, column = 1497, size = 85.33333333333333, floorTop = 2827, floorLeft = 1505, floorBottom = 2852, floorRight = 1538, rooms = { }, nodes = { } },
        { index = 12, row = 2874, column = 1349, size = 42.666666666666664, floorTop = 2882, floorLeft = 1357, floorBottom = 2904, floorRight = 1382, rooms = { }, nodes = { } },
        { index = 13, row = 2733, column = 1770, size = 85.33333333333333, floorTop = 2741, floorLeft = 1778, floorBottom = 2762, floorRight = 1805, rooms = { }, nodes = { } },
        { index = 14, row = 2667, column = 1841, size = 42.666666666666664, floorTop = 2675, floorLeft = 1849, floorBottom = 2696, floorRight = 1875, rooms = { }, nodes = { } },
        { index = 15, row = 357, column = 2386, size = 170.66666666666666, floorTop = 365, floorLeft = 2394, floorBottom = 403, floorRight = 2476, rooms = { { floor = 1, height = 0.4, top = 367.3, left = 2425.5, bottom = 399.8, right = 2462.1 }, { floor = 1, height = 0.4, top = 371.3, left = 2408.7, bottom = 402.5, right = 2433.7 }, { floor = 1, height = 0.5, top = 384.4, left = 2394.5, bottom = 399.7, right = 2413.9 }, { floor = 2, height = 7.7, top = 368.9, left = 2423.2, bottom = 386.3, right = 2445.1 }, { floor = 2, height = 7.7, top = 381.1, left = 2427.1, bottom = 399.7, right = 2448.6 }, { floor = 2, height = 7.7, top = 372.9, left = 2408.1, bottom = 391.3, right = 2426.6 }, { floor = 2, height = 7.7, top = 387.1, left = 2411.9, bottom = 402.9, right = 2430.2 }, { floor = 2, height = 7.7, top = 366.2, left = 2442.6, bottom = 390.7, right = 2465.6 }, { floor = 1, height = 8.2, top = 365.2, left = 2460.6, bottom = 385.1, right = 2475.3 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 17, x = -916.29, y = -3496.89, z = 70.45 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 43, x = 283.74, y = -2002.76, z = 194.74 }, }, } },
        { index = 16, row = 3379, column = 2040, size = 85.33333333333333, floorTop = 3387, floorLeft = 2048, floorBottom = 3433, floorRight = 2095, rooms = { }, nodes = { } },
        { index = 17, row = 3834, column = 2103, size = 85.33333333333333, floorTop = 3842, floorLeft = 2111, floorBottom = 3869, floorRight = 2132, rooms = { }, nodes = { } },
        { index = 18, row = 1048, column = 2778, size = 85.33333333333333, floorTop = 1056, floorLeft = 2786, floorBottom = 1111, floorRight = 2824, rooms = { { floor = 1, height = 70.9, top = 1092.7, left = 2787.2, bottom = 1109.0, right = 2803.4 }, { floor = 2, height = 77.4, top = 1092.3, left = 2786.1, bottom = 1110.5, right = 2812.8 }, { floor = 2, height = 79.2, top = 1068.1, left = 2786.5, bottom = 1100.6, right = 2824.0 }, { floor = 1, height = 82.3, top = 1056.5, left = 2815.7, bottom = 1070.3, right = 2822.9 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 11, x = 1568.62, y = 267.97, z = -43.10 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 19, row = 963, column = 2853, size = 85.33333333333333, floorTop = 971, floorLeft = 2861, floorBottom = 998, floorRight = 2880, rooms = { }, nodes = { } },
        { index = 20, row = 958, column = 2816, size = 85.33333333333333, floorTop = 966, floorLeft = 2824, floorBottom = 996, floorRight = 2848, rooms = { }, nodes = { } },
        { index = 21, row = 1000, column = 2727, size = 85.33333333333333, floorTop = 1008, floorLeft = 2735, floorBottom = 1050, floorRight = 2775, rooms = { }, nodes = { } },
        { index = 22, row = 1076, column = 2851, size = 85.33333333333333, floorTop = 1084, floorLeft = 2859, floorBottom = 1111, floorRight = 2879, rooms = { }, nodes = { } },
        { index = 23, row = 1262, column = 2638, size = 85.33333333333333, floorTop = 1270, floorLeft = 2646, floorBottom = 1333, floorRight = 2715, rooms = { { floor = 1, height = -0.4, top = 1279.2, left = 2683.1, bottom = 1323.4, right = 2714.6 }, { floor = 1, height = 3.9, top = 1297.7, left = 2669.2, bottom = 1305.1, right = 2683.7 }, { floor = 1, height = 7.4, top = 1270.5, left = 2648.6, bottom = 1293.1, right = 2674.0 }, { floor = 1, height = 7.4, top = 1308.2, left = 2647.0, bottom = 1333.0, right = 2672.4 }, { floor = 1, height = 8.0, top = 1292.8, left = 2663.1, bottom = 1309.1, right = 2669.7 }, { floor = 2, height = 11.6, top = 1278.9, left = 2673.4, bottom = 1286.3, right = 2687.9 }, { floor = 1, height = 12.2, top = 1316.7, left = 2671.8, bottom = 1324.1, right = 2686.2 }, { floor = 2, height = 16.3, top = 1273.4, left = 2685.9, bottom = 1328.7, right = 2708.7 }, { floor = 3, height = 22.0, top = 1296.7, left = 2676.5, bottom = 1319.9, right = 2694.6 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 24, row = 2911, column = 2835, size = 85.33333333333333, floorTop = 2919, floorLeft = 2843, floorBottom = 2969, floorRight = 2890, rooms = { }, nodes = { } },
        { index = 25, row = 3655, column = 3180, size = 85.33333333333333, floorTop = 3663, floorLeft = 3188, floorBottom = 3710, floorRight = 3238, rooms = { }, nodes = { } },
        { index = 26, row = 4129, column = 2797, size = 85.33333333333333, floorTop = 4137, floorLeft = 2805, floorBottom = 4184, floorRight = 2851, rooms = { }, nodes = { } },
        { index = 27, row = 4135, column = 2641, size = 170.66666666666666, floorTop = 4143, floorLeft = 2649, floorBottom = 4243, floorRight = 2758, rooms = { { floor = 1, height = 403.5, top = 4143.9, left = 2740.5, bottom = 4162.7, right = 2757.9 }, { floor = 1, height = 403.6, top = 4150.8, left = 2730.4, bottom = 4171.3, right = 2750.7 }, { floor = 1, height = 406.0, top = 4160.5, left = 2699.7, bottom = 4198.4, right = 2739.5 }, { floor = 1, height = 419.5, top = 4188.5, left = 2668.1, bottom = 4226.4, right = 2707.9 }, { floor = 2, height = 426.7, top = 4215.6, left = 2656.9, bottom = 4236.1, right = 2677.2 }, { floor = 1, height = 427.8, top = 4224.2, left = 2649.7, bottom = 4242.9, right = 2667.1 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 16, x = -1240.53, y = -2515.11, z = 22.16 }, }, } },
        { index = 28, row = 281, column = 3337, size = 170.66666666666666, floorTop = 289, floorLeft = 3345, floorBottom = 436, floorRight = 3446, rooms = { }, nodes = { } },
        { index = 29, row = 249, column = 3474, size = 85.33333333333333, floorTop = 257, floorLeft = 3482, floorBottom = 289, floorRight = 3523, rooms = { }, nodes = { } },
        { index = 30, row = 4216, column = 3559, size = 42.666666666666664, floorTop = 4224, floorLeft = 3567, floorBottom = 4249, floorRight = 3590, rooms = { }, nodes = { } },
        { index = 31, row = 4143, column = 3701, size = 85.33333333333333, floorTop = 4151, floorLeft = 3709, floorBottom = 4170, floorRight = 3736, rooms = { }, nodes = { } },
        { index = 32, row = 3683, column = 3752, size = 85.33333333333333, floorTop = 3691, floorLeft = 3760, floorBottom = 3712, floorRight = 3787, rooms = { }, nodes = { } },
        { index = 33, row = 111, column = 4914, size = 42.666666666666664, floorTop = 119, floorLeft = 4922, floorBottom = 139, floorRight = 4948, rooms = { }, nodes = { } },
        { index = 34, row = 3817, column = 4870, size = 85.33333333333333, floorTop = 3825, floorLeft = 4878, floorBottom = 3858, floorRight = 4918, rooms = { }, nodes = { } },
        { index = 35, row = 3681, column = 4648, size = 85.33333333333333, floorTop = 3689, floorLeft = 4656, floorBottom = 3728, floorRight = 4693, rooms = { }, nodes = { } },
    },
}

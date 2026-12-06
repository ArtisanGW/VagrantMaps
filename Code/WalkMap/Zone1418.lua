-- Made by DevTools terrain_map/export_wayfarermap.py 1418; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1418] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -7547.9165039062, maxX = -5889.5830078125, minY = -4566.6665039062, maxY = -2079.1665039062 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27065,
    firstColumn = 22490,
    width = 3945,
    height = 2950,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1418_",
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
        { row = 682.0, column = 1505.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2413.5, column = 538.8 },
        { row = 2105.8, column = 776.8 },
        { row = 2234.1, column = 3116.5 },
        { row = 2160.0, column = 3073.0 },
        { row = 2025.0, column = 3089.8 },
        { row = 2380.9, column = 3082.3 },
        { row = 2265.2, column = 2695.1 },
        { row = 2562.7, column = 2720.1 },
        { row = 2665.7, column = 2646.5 },
        { row = 2665.1, column = 2937.2 },
        { row = 2495.0, column = 2932.5 },
        { row = 2420.6, column = 2947.1 },
        { row = 2493.6, column = 2771.4 },
        { row = 1622.3, column = 3594.1 },
        { row = 2006.6, column = 3492.2 },
        { row = 1802.2, column = 3224.5 },
        { row = 1826.4, column = 3367.8 },
        { row = 1915.9, column = 3474.1 },
        { row = 1861.4, column = 3146.0 },
        { row = 2192.3, column = 3258.2 },
        { row = 2265.5, column = 3282.7 },
        { row = 2053.2, column = 3492.0 },
        { row = 2058.3, column = 3319.5 },
        { row = 2185.6, column = 3287.0 },
        { row = 2012.6, column = 3182.5 },
        { row = 2097.4, column = 3424.5 },
        { row = 1966.8, column = 3869.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 284.8, column = 9.1, angle = -17.0 },
        { row = 2186.2, column = 339.6, angle = -148.0 },
        { row = 1180.8, column = 949.5, angle = -55.0 },
        { row = 2380.2, column = 618.8, angle = -20.5 },
        { row = 2771.3, column = 1202.3, angle = 126.5 },
        { row = 161.9, column = 1609.2, angle = 55.0 },
        { row = 666.0, column = 1535.7, angle = 142.0 },
        { row = 718.8, column = 1635.9, angle = -134.5 },
        { row = 730.5, column = 1455.1, angle = 63.5 },
        { row = 677.2, column = 1402.5, angle = -116.5 },
        { row = 2594.7, column = 1636.2, angle = -66.0 },
        { row = 440.7, column = 2423.4, angle = -153.5 },
        { row = 2621.3, column = 2439.2, angle = 10.5 },
        { row = 2547.2, column = 2450.1, angle = -169.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_0"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 0, column = 0, size = 512, floorTop = 14, floorLeft = 0, floorBottom = 295, floorRight = 175, exits = { { row = 284.8, column = 9.1, angle = 343.0 }, } },
        { index = 2, row = 2141, column = 291, size = 128, floorTop = 2172, floorLeft = 322, floorBottom = 2221, floorRight = 361, exits = { { row = 2186.2, column = 339.6, angle = 212.0 }, } },
        { index = 3, row = 1126, column = 904, size = 128, floorTop = 1156, floorLeft = 936, floorBottom = 1194, floorRight = 984, exits = { { row = 1180.8, column = 949.5, angle = 305.0 }, } },
        { index = 4, row = 2317, column = 577, size = 128, floorTop = 2349, floorLeft = 607, floorBottom = 2394, floorRight = 646, exits = { { row = 2380.2, column = 618.8, angle = 339.5 }, } },
        { index = 5, row = 2723, column = 1044, size = 256, floorTop = 2752, floorLeft = 1074, floorBottom = 2949, floorRight = 1260, exits = { { row = 2771.3, column = 1202.3, angle = 126.5 }, } },
        { index = 6, row = 99, column = 1550, size = 128, floorTop = 130, floorLeft = 1578, floorBottom = 174, floorRight = 1623, exits = { { row = 161.9, column = 1609.2, angle = 55.0 }, } },
        { index = 7, row = 616, column = 1411, size = 512, floorTop = 646, floorLeft = 1440, floorBottom = 914, floorRight = 1631, exits = { { row = 666.0, column = 1535.7, angle = 142.0 }, } },
        { index = 8, row = 674, column = 1588, size = 128, floorTop = 706, floorLeft = 1619, floorBottom = 752, floorRight = 1661, exits = { { row = 718.8, column = 1635.9, angle = 225.5 }, } },
        { index = 9, row = 634, column = 1356, size = 256, floorTop = 665, floorLeft = 1387, floorBottom = 740, floorRight = 1468, exits = { { row = 730.5, column = 1455.1, angle = 63.5 }, { row = 677.2, column = 1402.5, angle = 243.5 }, } },
        { index = 10, row = 2544, column = 1591, size = 128, floorTop = 2574, floorLeft = 1623, floorBottom = 2608, floorRight = 1671, exits = { { row = 2594.7, column = 1636.2, angle = 294.0 }, } },
        { index = 11, row = 396, column = 2375, size = 128, floorTop = 428, floorLeft = 2406, floorBottom = 475, floorRight = 2443, exits = { { row = 440.7, column = 2423.4, angle = 206.5 }, } },
        { index = 12, row = 2503, column = 2400, size = 256, floorTop = 2535, floorLeft = 2430, floorBottom = 2632, floorRight = 2466, exits = { { row = 2621.3, column = 2439.2, angle = 10.5 }, { row = 2547.2, column = 2450.1, angle = 190.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 505, column = 411, size = 85.33333333333333, floorTop = 513, floorLeft = 419, floorBottom = 543, floorRight = 442, rooms = { }, nodes = { } },
        { index = 2, row = 1371, column = 543, size = 85.33333333333333, floorTop = 1379, floorLeft = 551, floorBottom = 1423, floorRight = 603, rooms = { }, nodes = { } },
        { index = 3, row = 410, column = 1120, size = 85.33333333333333, floorTop = 418, floorLeft = 1128, floorBottom = 466, floorRight = 1175, rooms = { }, nodes = { } },
        { index = 4, row = 79, column = 915, size = 170.66666666666666, floorTop = 87, floorLeft = 923, floorBottom = 188, floorRight = 1032, rooms = { { floor = 1, height = 378.7, top = 168.6, left = 1013.9, bottom = 187.2, right = 1031.4 }, { floor = 1, height = 378.8, top = 159.9, left = 1004.0, bottom = 180.4, right = 1024.3 }, { floor = 1, height = 381.1, top = 132.5, left = 973.6, bottom = 170.6, right = 1013.2 }, { floor = 1, height = 394.7, top = 104.2, left = 942.1, bottom = 142.3, right = 981.8 }, { floor = 2, height = 401.7, top = 94.4, left = 931.1, bottom = 114.9, right = 951.4 }, { floor = 1, height = 402.9, top = 87.5, left = 923.9, bottom = 106.1, right = 941.4 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, }, } },
        { index = 5, row = 77, column = 682, size = 170.66666666666666, floorTop = 85, floorLeft = 690, floorBottom = 177, floorRight = 805, rooms = { { floor = 1, height = 403.2, top = 85.5, left = 788.4, bottom = 105.1, right = 804.7 }, { floor = 1, height = 403.3, top = 91.8, left = 777.3, bottom = 112.5, right = 797.3 }, { floor = 1, height = 405.7, top = 100.5, left = 743.9, bottom = 136.5, right = 785.0 }, { floor = 1, height = 419.2, top = 125.3, left = 709.9, bottom = 161.4, right = 751.0 }, { floor = 2, height = 426.4, top = 149.4, left = 697.7, bottom = 170.0, right = 717.6 }, { floor = 1, height = 427.5, top = 156.7, left = 690.2, bottom = 176.3, right = 706.5 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, }, } },
        { index = 6, row = 1406, column = 652, size = 42.666666666666664, floorTop = 1414, floorLeft = 660, floorBottom = 1432, floorRight = 676, rooms = { }, nodes = { } },
        { index = 7, row = 2854, column = 1154, size = 85.33333333333333, floorTop = 2862, floorLeft = 1162, floorBottom = 2902, floorRight = 1198, rooms = { }, nodes = { } },
        { index = 8, row = 972, column = 1648, size = 170.66666666666666, floorTop = 980, floorLeft = 1656, floorBottom = 1104, floorRight = 1787, rooms = { { floor = 1, height = 285.6, top = 1017.4, left = 1697.6, bottom = 1071.9, right = 1756.4 }, { floor = 2, height = 297.2, top = 1001.4, left = 1717.3, bottom = 1030.3, right = 1750.7 }, { floor = 2, height = 297.2, top = 1043.7, left = 1683.0, bottom = 1074.6, right = 1714.9 }, { floor = 1, height = 302.4, top = 1011.3, left = 1656.8, bottom = 1045.9, right = 1685.3 }, { floor = 1, height = 302.4, top = 980.1, left = 1682.6, bottom = 1010.8, right = 1716.3 }, { floor = 2, height = 302.5, top = 1054.6, left = 1744.3, bottom = 1088.4, right = 1773.6 }, { floor = 1, height = 302.5, top = 1066.4, left = 1708.6, bottom = 1103.4, right = 1749.7 }, { floor = 2, height = 302.5, top = 1020.9, left = 1745.6, bottom = 1058.0, right = 1786.8 }, { floor = 3, height = 303.8, top = 999.5, left = 1673.3, bottom = 1082.1, right = 1761.4 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 9, row = 2836, column = 1734, size = 170.66666666666666, floorTop = 2844, floorLeft = 1742, floorBottom = 2939, floorRight = 1833, rooms = { }, nodes = { } },
        { index = 10, row = 2749, column = 1723, size = 85.33333333333333, floorTop = 2757, floorLeft = 1731, floorBottom = 2799, floorRight = 1784, rooms = { { floor = 1, height = 187.9, top = 2757.6, left = 1733.8, bottom = 2798.9, right = 1783.2 }, { floor = 2, height = 202.2, top = 2760.3, left = 1731.5, bottom = 2786.1, right = 1757.4 }, { floor = 2, height = 204.4, top = 2770.4, left = 1754.6, bottom = 2786.3, right = 1770.9 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, }, } },
        { index = 11, row = 2399, column = 1739, size = 341.3333333333333, floorTop = 2407, floorLeft = 1747, floorBottom = 2596, floorRight = 1869, rooms = { }, nodes = { } },
        { index = 12, row = 1251, column = 2139, size = 85.33333333333333, floorTop = 1259, floorLeft = 2147, floorBottom = 1302, floorRight = 2196, rooms = { { floor = 1, height = 292.9, top = 1259.6, left = 2164.7, bottom = 1301.3, right = 2195.7 }, { floor = 1, height = 296.7, top = 1276.9, left = 2155.1, bottom = 1283.8, right = 2164.7 }, { floor = 1, height = 299.1, top = 1277.0, left = 2147.5, bottom = 1284.6, right = 2155.1 }, { floor = 2, height = 304.6, top = 1284.6, left = 2147.4, bottom = 1301.9, right = 2170.5 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, }, } },
        { index = 13, row = 1292, column = 2429, size = 341.3333333333333, floorTop = 1300, floorLeft = 2437, floorBottom = 1388, floorRight = 2609, rooms = { }, nodes = { } },
        { index = 14, row = 2679, column = 1926, size = 42.666666666666664, floorTop = 2687, floorLeft = 1934, floorBottom = 2701, floorRight = 1947, rooms = { }, nodes = { } },
        { index = 15, row = 2413, column = 2179, size = 42.666666666666664, floorTop = 2421, floorLeft = 2187, floorBottom = 2446, floorRight = 2213, rooms = { }, nodes = { } },
        { index = 16, row = 2793, column = 2120, size = 42.666666666666664, floorTop = 2801, floorLeft = 2128, floorBottom = 2825, floorRight = 2153, rooms = { }, nodes = { } },
        { index = 17, row = 1911, column = 3067, size = 85.33333333333333, floorTop = 1919, floorLeft = 3075, floorBottom = 1952, floorRight = 3114, rooms = { }, nodes = { } },
        { index = 18, row = 2043, column = 2752, size = 85.33333333333333, floorTop = 2051, floorLeft = 2760, floorBottom = 2103, floorRight = 2818, rooms = { { floor = 1, height = 266.3, top = 2055.1, left = 2766.5, bottom = 2096.9, right = 2807.1 }, { floor = 2, height = 288.9, top = 2052.0, left = 2760.3, bottom = 2102.9, right = 2817.8 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 19, row = 2022, column = 2962, size = 85.33333333333333, floorTop = 2030, floorLeft = 2970, floorBottom = 2090, floorRight = 3023, rooms = { { floor = 1, height = 253.2, top = 2039.3, left = 2978.5, bottom = 2082.3, right = 3018.5 }, { floor = 2, height = 275.8, top = 2030.1, left = 2970.3, bottom = 2089.4, right = 3022.7 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 20, row = 2193, column = 2891, size = 85.33333333333333, floorTop = 2201, floorLeft = 2899, floorBottom = 2237, floorRight = 2940, rooms = { }, nodes = { } },
        { index = 21, row = 2168, column = 2678, size = 85.33333333333333, floorTop = 2176, floorLeft = 2686, floorBottom = 2212, floorRight = 2729, rooms = { }, nodes = { } },
        { index = 22, row = 1963, column = 3018, size = 85.33333333333333, floorTop = 1971, floorLeft = 3026, floorBottom = 2010, floorRight = 3067, rooms = { }, nodes = { } },
        { index = 23, row = 2473, column = 3086, size = 85.33333333333333, floorTop = 2481, floorLeft = 3094, floorBottom = 2521, floorRight = 3131, rooms = { }, nodes = { } },
        { index = 24, row = 2843, column = 3029, size = 85.33333333333333, floorTop = 2851, floorLeft = 3037, floorBottom = 2900, floorRight = 3081, rooms = { { floor = 1, height = 4.0, top = 2868.3, left = 3038.6, bottom = 2899.3, right = 3080.3 }, { floor = 1, height = 7.8, top = 2858.7, left = 3056.1, bottom = 2868.3, right = 3062.9 }, { floor = 1, height = 10.2, top = 2851.1, left = 3055.2, bottom = 2858.7, right = 3062.9 }, { floor = 2, height = 15.8, top = 2851.0, left = 3038.0, bottom = 2874.1, right = 3055.2 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 25, row = 1551, column = 3424, size = 170.66666666666666, floorTop = 1559, floorLeft = 3432, floorBottom = 1668, floorRight = 3541, rooms = { }, nodes = { } },
        { index = 26, row = 1834, column = 3467, size = 85.33333333333333, floorTop = 1842, floorLeft = 3475, floorBottom = 1885, floorRight = 3512, rooms = { }, nodes = { } },
        { index = 27, row = 2093, column = 3507, size = 85.33333333333333, floorTop = 2101, floorLeft = 3515, floorBottom = 2141, floorRight = 3552, rooms = { }, nodes = { } },
        { index = 28, row = 2896, column = 3353, size = 85.33333333333333, floorTop = 2904, floorLeft = 3361, floorBottom = 2929, floorRight = 3392, rooms = { }, nodes = { } },
        { index = 29, row = 1818, column = 3774, size = 85.33333333333333, floorTop = 1826, floorLeft = 3782, floorBottom = 1884, floorRight = 3836, rooms = { { floor = 1, height = 92.8, top = 1834.1, left = 3792.7, bottom = 1876.6, right = 3826.5 }, { floor = 2, height = 115.3, top = 1826.7, left = 3782.6, bottom = 1883.1, right = 3835.8 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, }, alliance = { { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
    },
}

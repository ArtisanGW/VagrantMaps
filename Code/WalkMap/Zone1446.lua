-- Made by DevTools terrain_map/export_wayfarermap.py 1446; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1446] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -10475.0, maxX = -5875.0, minY = -7118.7495117188, maxY = -218.74998474121 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27050,
    firstColumn = 20260,
    width = 9240,
    height = 6480,
    tileSize = 1024,
    tileRows = 7,
    tileColumns = 10,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1446_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["0_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["1_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["1_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["2_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["2_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["3_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["3_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["4_6"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["4_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["4_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["5_1"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["5_7"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["5_8"] = { 0.451, 0.6314, 0.6392, 1.0 },
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 4,
    outlineTileColumns = 5,
    outlineFlatTiles = {
        ["0_4"] = { 0.0, 0.0, 0.0, 0.0 },
        ["1_4"] = { 0.0, 0.0, 0.0, 0.0 },
        ["2_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["2_4"] = { 0.0, 0.0, 0.0, 0.0 },
        ["3_1"] = { 0.0, 0.0, 0.0, 0.0 },
        ["3_2"] = { 0.0, 0.0, 0.0, 0.0 },
        ["3_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["3_4"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 1578.7, column = 3689.5, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 485.1, column = 1392.2 },
        { row = 769.1, column = 3269.3 },
        { row = 1747.3, column = 3961.7 },
        { row = 1166.5, column = 3495.9 },
        { row = 2099.8, column = 3817.8 },
        { row = 5423.3, column = 4624.2 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 992.3, column = 70.5, angle = -50.0 },
        { row = 781.4, column = 1503.4, angle = 37.0 },
        { row = 8.3, column = 2173.7, angle = 160.0 },
        { row = 2058.0, column = 1785.0, angle = -120.5 },
        { row = 2086.2, column = 1896.2, angle = 44.0 },
        { row = 1072.9, column = 2430.7, angle = -83.5 },
        { row = 681.9, column = 2442.9, angle = -120.5 },
        { row = 854.3, column = 3871.2, angle = -80.0 },
        { row = 3271.0, column = 5813.9, angle = 148.3 },
        { row = 2248.9, column = 6044.2, angle = 90.0 },
        { row = 2817.2, column = 6243.5, angle = 74.5 },
        { row = 2774.9, column = 6181.7, angle = -105.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_4"] = true,
        ["1_5"] = true,
        ["3_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 859, column = 26, size = 512, floorTop = 889, floorLeft = 57, floorBottom = 1033, floorRight = 291, exits = { { row = 992.3, column = 70.5, angle = 310.0 }, } },
        { index = 2, row = 606, column = 1340, size = 256, floorTop = 637, floorLeft = 1370, floorBottom = 793, floorRight = 1523, exits = { { row = 781.4, column = 1503.4, angle = 37.0 }, } },
        { index = 3, row = 0, column = 2064, size = 256, floorTop = 1, floorLeft = 2095, floorBottom = 190, floorRight = 2187, exits = { { row = 8.3, column = 2173.7, angle = 160.0 }, } },
        { index = 4, row = 2015, column = 1738, size = 128, floorTop = 2046, floorLeft = 1768, floorBottom = 2088, floorRight = 1814, exits = { { row = 2058.0, column = 1785.0, angle = 239.5 }, } },
        { index = 5, row = 2021, column = 1839, size = 128, floorTop = 2053, floorLeft = 1870, floorBottom = 2098, floorRight = 1911, exits = { { row = 2086.2, column = 1896.2, angle = 44.0 }, } },
        { index = 6, row = 897, column = 2383, size = 512, floorTop = 928, floorLeft = 2414, floorBottom = 1132, floorRight = 2676, exits = { { row = 1072.9, column = 2430.7, angle = 276.5 }, } },
        { index = 7, row = 639, column = 2396, size = 256, floorTop = 670, floorLeft = 2427, floorBottom = 777, floorRight = 2615, exits = { { row = 681.9, column = 2442.9, angle = 239.5 }, } },
        { index = 8, row = 529, column = 2368, size = 256, floorTop = 559, floorLeft = 2400, floorBottom = 721, floorRight = 2543, exits = { { row = 705.6, column = 2412.4, angle = 313.5 }, } },
        { index = 9, row = 809, column = 3827, size = 128, floorTop = 839, floorLeft = 3859, floorBottom = 871, floorRight = 3906, exits = { { row = 854.3, column = 3871.2, angle = 280.0 }, } },
        { index = 10, row = 3143, column = 5596, size = 512, floorTop = 3172, floorLeft = 5626, floorBottom = 3409, floorRight = 6044, exits = { { row = 3271.0, column = 5813.9, angle = 148.3 }, } },
        { index = 11, row = 2197, column = 5977, size = 128, floorTop = 2228, floorLeft = 6009, floorBottom = 2258, floorRight = 6057, exits = { { row = 2248.9, column = 6044.2, angle = 90.0 }, } },
        { index = 12, row = 2734, column = 6136, size = 256, floorTop = 2764, floorLeft = 6167, floorBottom = 2826, floorRight = 6257, exits = { { row = 2817.2, column = 6243.5, angle = 74.5 }, { row = 2774.9, column = 6181.7, angle = 254.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 450, column = 1013, size = 170.66666666666666, floorTop = 458, floorLeft = 1021, floorBottom = 536, floorRight = 1129, rooms = { }, nodes = { } },
        { index = 2, row = 520, column = 1268, size = 170.66666666666666, floorTop = 528, floorLeft = 1276, floorBottom = 610, floorRight = 1384, rooms = { }, nodes = { } },
        { index = 3, row = 19, column = 1771, size = 170.66666666666666, floorTop = 27, floorLeft = 1779, floorBottom = 135, floorRight = 1848, rooms = { }, nodes = { } },
        { index = 4, row = 631, column = 1673, size = 170.66666666666666, floorTop = 639, floorLeft = 1681, floorBottom = 746, floorRight = 1757, rooms = { }, nodes = { } },
        { index = 5, row = 1744, column = 3972, size = 42.666666666666664, floorTop = 1752, floorLeft = 3980, floorBottom = 1765, floorRight = 3995, rooms = { }, nodes = { } },
        { index = 6, row = 2041, column = 3812, size = 42.666666666666664, floorTop = 2049, floorLeft = 3820, floorBottom = 2064, floorRight = 3834, rooms = { }, nodes = { } },
        { index = 7, row = 3642, column = 3882, size = 85.33333333333333, floorTop = 3650, floorLeft = 3890, floorBottom = 3685, floorRight = 3930, rooms = { }, nodes = { } },
        { index = 8, row = 1151, column = 4072, size = 170.66666666666666, floorTop = 1159, floorLeft = 4080, floorBottom = 1256, floorRight = 4221, rooms = { }, nodes = { } },
        { index = 9, row = 2016, column = 4696, size = 42.666666666666664, floorTop = 2024, floorLeft = 4704, floorBottom = 2038, floorRight = 4718, rooms = { }, nodes = { } },
        { index = 10, row = 1953, column = 4681, size = 42.666666666666664, floorTop = 1961, floorLeft = 4689, floorBottom = 1976, floorRight = 4704, rooms = { }, nodes = { } },
        { index = 11, row = 1984, column = 4664, size = 85.33333333333333, floorTop = 1992, floorLeft = 4672, floorBottom = 2019, floorRight = 4699, rooms = { }, nodes = { } },
        { index = 12, row = 901, column = 4803, size = 42.666666666666664, floorTop = 909, floorLeft = 4811, floorBottom = 924, floorRight = 4834, rooms = { }, nodes = { } },
        { index = 13, row = 883, column = 4956, size = 42.666666666666664, floorTop = 891, floorLeft = 4964, floorBottom = 911, floorRight = 4981, rooms = { }, nodes = { } },
        { index = 14, row = 1971, column = 4813, size = 42.666666666666664, floorTop = 1979, floorLeft = 4821, floorBottom = 1994, floorRight = 4836, rooms = { }, nodes = { } },
        { index = 15, row = 1996, column = 4810, size = 85.33333333333333, floorTop = 2004, floorLeft = 4818, floorBottom = 2044, floorRight = 4853, rooms = { }, nodes = { } },
        { index = 16, row = 2051, column = 4792, size = 85.33333333333333, floorTop = 2059, floorLeft = 4800, floorBottom = 2085, floorRight = 4827, rooms = { }, nodes = { } },
        { index = 17, row = 2054, column = 4760, size = 85.33333333333333, floorTop = 2062, floorLeft = 4768, floorBottom = 2121, floorRight = 4802, rooms = { }, nodes = { } },
        { index = 18, row = 4654, column = 4987, size = 170.66666666666666, floorTop = 4662, floorLeft = 4995, floorBottom = 4776, floorRight = 5120, rooms = { { floor = 1, height = -45.7, top = 4719.3, left = 5057.3, bottom = 4775.7, right = 5119.1 }, { floor = 1, height = -38.5, top = 4707.3, left = 5005.0, bottom = 4755.6, right = 5064.0 }, { floor = 2, height = -28.5, top = 4662.1, left = 4995.7, bottom = 4721.2, right = 5058.0 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 19, row = 1488, column = 5870, size = 42.666666666666664, floorTop = 1496, floorLeft = 5878, floorBottom = 1513, floorRight = 5899, rooms = { }, nodes = { } },
        { index = 20, row = 3103, column = 5728, size = 42.666666666666664, floorTop = 3111, floorLeft = 5736, floorBottom = 3135, floorRight = 5762, rooms = { }, nodes = { } },
        { index = 21, row = 1683, column = 5984, size = 42.666666666666664, floorTop = 1691, floorLeft = 5992, floorBottom = 1706, floorRight = 6007, rooms = { }, nodes = { } },
        { index = 22, row = 1672, column = 6010, size = 42.666666666666664, floorTop = 1680, floorLeft = 6018, floorBottom = 1706, floorRight = 6044, rooms = { }, nodes = { } },
        { index = 23, row = 1788, column = 6020, size = 42.666666666666664, floorTop = 1796, floorLeft = 6028, floorBottom = 1810, floorRight = 6042, rooms = { }, nodes = { } },
        { index = 24, row = 3021, column = 6438, size = 85.33333333333333, floorTop = 3029, floorLeft = 6446, floorBottom = 3080, floorRight = 6497, rooms = { { floor = 1, height = 3.3, top = 3029.6, left = 6461.1, bottom = 3079.0, right = 6496.8 }, { floor = 2, height = 6.8, top = 3042.4, left = 6446.6, bottom = 3080.0, right = 6473.4 }, { floor = 3, height = 13.7, top = 3039.8, left = 6446.6, bottom = 3078.1, right = 6480.4 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 25, row = 3124, column = 6530, size = 85.33333333333333, floorTop = 3132, floorLeft = 6538, floorBottom = 3165, floorRight = 6587, rooms = { }, nodes = { } },
        { index = 26, row = 3093, column = 6482, size = 85.33333333333333, floorTop = 3101, floorLeft = 6490, floorBottom = 3151, floorRight = 6525, rooms = { }, nodes = { } },
        { index = 27, row = 1895, column = 6688, size = 85.33333333333333, floorTop = 1903, floorLeft = 6696, floorBottom = 1951, floorRight = 6744, rooms = { }, nodes = { } },
        { index = 28, row = 2023, column = 6655, size = 170.66666666666666, floorTop = 2031, floorLeft = 6663, floorBottom = 2103, floorRight = 6720, rooms = { { floor = 1, height = 0.1, top = 2053.9, left = 6675.2, bottom = 2093.5, right = 6713.5 }, { floor = 1, height = 0.2, top = 2040.5, left = 6666.4, bottom = 2071.2, right = 6699.1 }, { floor = 1, height = 1.1, top = 2031.7, left = 6663.6, bottom = 2051.7, right = 6681.7 }, { floor = 2, height = 7.4, top = 2052.1, left = 6685.6, bottom = 2075.6, right = 6706.9 }, { floor = 2, height = 7.4, top = 2060.5, left = 6674.2, bottom = 2083.1, right = 6696.6 }, { floor = 2, height = 7.4, top = 2039.9, left = 6676.1, bottom = 2059.9, right = 6696.6 }, { floor = 2, height = 7.4, top = 2047.5, left = 6665.9, bottom = 2068.0, right = 6685.1 }, { floor = 2, height = 7.4, top = 2070.2, left = 6689.2, bottom = 2096.2, right = 6715.4 }, { floor = 2, height = 8.0, top = 2085.2, left = 6700.0, bottom = 2102.8, right = 6719.2 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 29, row = 2936, column = 6717, size = 170.66666666666666, floorTop = 2944, floorLeft = 6725, floorBottom = 3019, floorRight = 6777, rooms = { { floor = 1, height = 0.2, top = 2954.7, left = 6730.3, bottom = 2994.0, right = 6767.6 }, { floor = 1, height = 0.2, top = 2978.8, left = 6742.3, bottom = 3008.4, right = 6775.0 }, { floor = 1, height = 1.2, top = 2998.6, left = 6758.8, bottom = 3018.6, right = 6776.1 }, { floor = 2, height = 7.5, top = 2972.6, left = 6735.7, bottom = 2995.9, right = 6756.3 }, { floor = 2, height = 7.5, top = 2966.0, left = 6746.7, bottom = 2988.6, right = 6768.5 }, { floor = 2, height = 7.5, top = 2989.2, left = 6744.6, bottom = 3009.0, right = 6764.7 }, { floor = 2, height = 7.5, top = 2982.1, left = 6756.8, bottom = 3002.4, right = 6775.4 }, { floor = 2, height = 7.5, top = 2951.8, left = 6728.7, bottom = 2977.3, right = 6754.7 }, { floor = 2, height = 8.0, top = 2944.4, left = 6725.6, bottom = 2961.3, right = 6745.1 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 30, row = 2934, column = 6756, size = 170.66666666666666, floorTop = 2942, floorLeft = 6764, floorBottom = 3016, floorRight = 6818, rooms = { { floor = 1, height = 0.2, top = 2966.4, left = 6774.3, bottom = 3005.9, right = 6812.1 }, { floor = 1, height = 0.3, top = 2952.4, left = 6766.4, bottom = 2982.5, right = 6799.1 }, { floor = 1, height = 1.2, top = 2942.7, left = 6764.6, bottom = 2962.8, right = 6782.2 }, { floor = 2, height = 7.5, top = 2964.6, left = 6785.3, bottom = 2988.0, right = 6806.2 }, { floor = 2, height = 7.5, top = 2972.3, left = 6773.4, bottom = 2994.9, right = 6795.5 }, { floor = 2, height = 7.5, top = 2951.8, left = 6776.5, bottom = 2971.7, right = 6796.8 }, { floor = 2, height = 7.5, top = 2958.8, left = 6765.9, bottom = 2979.2, right = 6784.8 }, { floor = 2, height = 7.5, top = 2983.0, left = 6787.7, bottom = 3008.7, right = 6813.8 }, { floor = 2, height = 8.1, top = 2998.6, left = 6797.8, bottom = 3015.8, right = 6817.2 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 53, x = 6813.06, y = -4611.12, z = 710.67 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 52, x = 6799.24, y = -4742.44, z = 701.50 }, }, } },
        { index = 31, row = 4951, column = 6984, size = 42.666666666666664, floorTop = 4959, floorLeft = 6992, floorBottom = 4978, floorRight = 7011, rooms = { }, nodes = { } },
        { index = 32, row = 5001, column = 6973, size = 42.666666666666664, floorTop = 5009, floorLeft = 6981, floorBottom = 5034, floorRight = 7002, rooms = { }, nodes = { } },
        { index = 33, row = 5537, column = 7026, size = 85.33333333333333, floorTop = 5545, floorLeft = 7034, floorBottom = 5571, floorRight = 7075, rooms = { }, nodes = { } },
        { index = 34, row = 5548, column = 6965, size = 42.666666666666664, floorTop = 5556, floorLeft = 6973, floorBottom = 5575, floorRight = 6991, rooms = { }, nodes = { } },
    },
}

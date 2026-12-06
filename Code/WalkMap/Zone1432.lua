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
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 569, column = 115, size = 85.33333333333333, floorTop = 577, floorLeft = 123, floorBottom = 623, floorRight = 170, rooms = { }, nodes = { } },
        { index = 2, row = 1024, column = 178, size = 85.33333333333333, floorTop = 1032, floorLeft = 186, floorBottom = 1059, floorRight = 207, rooms = { }, nodes = { } },
        { index = 3, row = 2185, column = 511, size = 85.33333333333333, floorTop = 2193, floorLeft = 519, floorBottom = 2223, floorRight = 542, rooms = { }, nodes = { } },
        { index = 4, row = 3051, column = 643, size = 85.33333333333333, floorTop = 3059, floorLeft = 651, floorBottom = 3103, floorRight = 703, rooms = { }, nodes = { } },
        { index = 5, row = 101, column = 910, size = 85.33333333333333, floorTop = 109, floorLeft = 918, floorBottom = 159, floorRight = 965, rooms = { }, nodes = { } },
        { index = 6, row = 845, column = 1255, size = 85.33333333333333, floorTop = 853, floorLeft = 1263, floorBottom = 900, floorRight = 1313, rooms = { }, nodes = { } },
        { index = 7, row = 1319, column = 872, size = 85.33333333333333, floorTop = 1327, floorLeft = 880, floorBottom = 1374, floorRight = 926, rooms = { }, nodes = { } },
        { index = 8, row = 1325, column = 716, size = 170.66666666666666, floorTop = 1333, floorLeft = 724, floorBottom = 1433, floorRight = 833, rooms = { { floor = 1, height = 403.5, top = 1333.9, left = 815.5, bottom = 1352.7, right = 832.9 }, { floor = 1, height = 403.6, top = 1340.8, left = 805.4, bottom = 1361.3, right = 825.7 }, { floor = 1, height = 406.0, top = 1350.5, left = 774.7, bottom = 1388.4, right = 814.5 }, { floor = 1, height = 419.5, top = 1378.5, left = 743.1, bottom = 1416.4, right = 782.9 }, { floor = 2, height = 426.7, top = 1405.6, left = 731.9, bottom = 1426.1, right = 752.2 }, { floor = 1, height = 427.8, top = 1414.2, left = 724.7, bottom = 1432.9, right = 742.1 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 16, x = -1240.53, y = -2515.11, z = 22.16 }, }, } },
        { index = 9, row = 2090, column = 1220, size = 85.33333333333333, floorTop = 2098, floorLeft = 1228, floorBottom = 2146, floorRight = 1275, rooms = { }, nodes = { } },
        { index = 10, row = 1759, column = 1015, size = 170.66666666666666, floorTop = 1767, floorLeft = 1023, floorBottom = 1868, floorRight = 1132, rooms = { { floor = 1, height = 378.7, top = 1848.6, left = 1113.9, bottom = 1867.2, right = 1131.4 }, { floor = 1, height = 378.8, top = 1839.9, left = 1104.0, bottom = 1860.4, right = 1124.3 }, { floor = 1, height = 381.1, top = 1812.5, left = 1073.6, bottom = 1850.6, right = 1113.2 }, { floor = 1, height = 394.7, top = 1784.2, left = 1042.1, bottom = 1822.3, right = 1081.8 }, { floor = 2, height = 401.7, top = 1774.4, left = 1031.1, bottom = 1794.9, right = 1051.4 }, { floor = 1, height = 402.9, top = 1767.5, left = 1023.9, bottom = 1786.1, right = 1041.4 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, }, } },
        { index = 11, row = 1636, column = 954, size = 85.33333333333333, floorTop = 1644, floorLeft = 962, floorBottom = 1694, floorRight = 1010, rooms = { }, nodes = { } },
        { index = 12, row = 1757, column = 782, size = 170.66666666666666, floorTop = 1765, floorLeft = 790, floorBottom = 1857, floorRight = 905, rooms = { { floor = 1, height = 403.2, top = 1765.5, left = 888.4, bottom = 1785.1, right = 904.7 }, { floor = 1, height = 403.3, top = 1771.8, left = 877.3, bottom = 1792.5, right = 897.3 }, { floor = 1, height = 405.7, top = 1780.5, left = 843.9, bottom = 1816.5, right = 885.0 }, { floor = 1, height = 419.2, top = 1805.3, left = 809.9, bottom = 1841.4, right = 851.0 }, { floor = 2, height = 426.4, top = 1829.4, left = 797.7, bottom = 1850.0, right = 817.6 }, { floor = 1, height = 427.5, top = 1836.7, left = 790.2, bottom = 1856.3, right = 806.5 }, }, nodes = { horde = { { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, }, alliance = { { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, }, } },
        { index = 13, row = 3086, column = 752, size = 42.666666666666664, floorTop = 3094, floorLeft = 760, floorBottom = 3112, floorRight = 776, rooms = { }, nodes = { } },
        { index = 14, row = 1485, column = 1570, size = 42.666666666666664, floorTop = 1493, floorLeft = 1578, floorBottom = 1514, floorRight = 1604, rooms = { }, nodes = { } },
        { index = 15, row = 1417, column = 1609, size = 85.33333333333333, floorTop = 1425, floorLeft = 1617, floorBottom = 1455, floorRight = 1640, rooms = { }, nodes = { } },
        { index = 16, row = 1453, column = 1657, size = 85.33333333333333, floorTop = 1461, floorLeft = 1665, floorBottom = 1488, floorRight = 1684, rooms = { }, nodes = { } },
        { index = 17, row = 1406, column = 1634, size = 42.666666666666664, floorTop = 1414, floorLeft = 1642, floorBottom = 1439, floorRight = 1665, rooms = { }, nodes = { } },
        { index = 18, row = 1333, column = 1776, size = 85.33333333333333, floorTop = 1341, floorLeft = 1784, floorBottom = 1360, floorRight = 1811, rooms = { }, nodes = { } },
        { index = 19, row = 873, column = 1827, size = 85.33333333333333, floorTop = 881, floorLeft = 1835, floorBottom = 902, floorRight = 1862, rooms = { }, nodes = { } },
        { index = 20, row = 1520, column = 1598, size = 170.66666666666666, floorTop = 1528, floorLeft = 1606, floorBottom = 1592, floorRight = 1676, rooms = { { floor = 1, height = 312.0, top = 1572.1, left = 1606.9, bottom = 1591.2, right = 1634.2 }, { floor = 1, height = 312.5, top = 1558.7, left = 1647.5, bottom = 1578.2, right = 1675.8 }, { floor = 1, height = 315.1, top = 1551.8, left = 1631.9, bottom = 1571.8, right = 1651.5 }, { floor = 1, height = 315.4, top = 1570.5, left = 1633.0, bottom = 1588.7, right = 1651.2 }, { floor = 2, height = 321.9, top = 1568.0, left = 1631.4, bottom = 1589.7, right = 1658.2 }, { floor = 2, height = 323.6, top = 1542.5, left = 1625.2, bottom = 1574.1, right = 1667.5 }, { floor = 1, height = 326.8, top = 1529.0, left = 1649.2, bottom = 1543.9, right = 1658.9 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 76, x = -635.26, y = -4720.50, z = 5.38 }, }, alliance = { { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 21, row = 1542, column = 1687, size = 42.666666666666664, floorTop = 1550, floorLeft = 1695, floorBottom = 1575, floorRight = 1717, rooms = { }, nodes = { } },
        { index = 22, row = 1505, column = 1691, size = 85.33333333333333, floorTop = 1513, floorLeft = 1699, floorBottom = 1544, floorRight = 1723, rooms = { }, nodes = { } },
        { index = 23, row = 2652, column = 1748, size = 170.66666666666666, floorTop = 2660, floorLeft = 1756, floorBottom = 2784, floorRight = 1887, rooms = { { floor = 1, height = 285.6, top = 2697.4, left = 1797.6, bottom = 2751.9, right = 1856.4 }, { floor = 2, height = 297.2, top = 2681.4, left = 1817.3, bottom = 2710.3, right = 1850.7 }, { floor = 2, height = 297.2, top = 2723.7, left = 1783.0, bottom = 2754.6, right = 1814.9 }, { floor = 1, height = 302.4, top = 2691.3, left = 1756.8, bottom = 2725.9, right = 1785.3 }, { floor = 1, height = 302.4, top = 2660.1, left = 1782.6, bottom = 2690.8, right = 1816.3 }, { floor = 2, height = 302.5, top = 2734.6, left = 1844.3, bottom = 2768.4, right = 1873.6 }, { floor = 1, height = 302.5, top = 2746.4, left = 1808.6, bottom = 2783.4, right = 1849.7 }, { floor = 2, height = 302.5, top = 2700.9, left = 1845.6, bottom = 2738.0, right = 1886.8 }, { floor = 3, height = 303.8, top = 2679.5, left = 1773.3, bottom = 2762.1, right = 1861.4 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 24, row = 2931, column = 2239, size = 85.33333333333333, floorTop = 2939, floorLeft = 2247, floorBottom = 2982, floorRight = 2296, rooms = { { floor = 1, height = 292.9, top = 2939.6, left = 2264.7, bottom = 2981.3, right = 2295.7 }, { floor = 1, height = 296.7, top = 2956.9, left = 2255.1, bottom = 2963.8, right = 2264.7 }, { floor = 1, height = 299.1, top = 2957.0, left = 2247.5, bottom = 2964.6, right = 2255.1 }, { floor = 2, height = 304.6, top = 2964.6, left = 2247.4, bottom = 2981.9, right = 2270.5 }, }, nodes = { horde = { { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 7, x = -3792.26, y = -783.29, z = 9.06 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, }, } },
        { index = 25, row = 2972, column = 2529, size = 341.3333333333333, floorTop = 2980, floorLeft = 2537, floorBottom = 3068, floorRight = 2709, rooms = { }, nodes = { } },
        { index = 26, row = 1007, column = 2945, size = 85.33333333333333, floorTop = 1015, floorLeft = 2953, floorBottom = 1048, floorRight = 2993, rooms = { }, nodes = { } },
        { index = 27, row = 871, column = 2723, size = 85.33333333333333, floorTop = 879, floorLeft = 2731, floorBottom = 918, floorRight = 2768, rooms = { }, nodes = { } },
    },
}

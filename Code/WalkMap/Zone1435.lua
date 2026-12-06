-- Made by DevTools terrain_map/export_wayfarermap.py 1435; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1435] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11150.0, maxX = -9620.8330078125, minY = -4516.6665039062, maxY = -2222.9165039062 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31540,
    firstColumn = 22665,
    width = 3710,
    height = 2795,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1435_",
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
        { row = 1144.1, column = 2610.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 463.6, column = 831.0 },
        { row = 690.2, column = 462.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1778.5, column = 857.4, angle = -166.5 },
        { row = 1929.0, column = 1482.0, angle = -56.0 },
        { row = 1994.7, column = 1626.1, angle = 4.0 },
        { row = 709.5, column = 1711.2, angle = -125.0 },
        { row = 2499.9, column = 1923.3, angle = -56.5 },
        { row = 1903.1, column = 2302.3, angle = 164.5 },
        { row = 37.5, column = 3233.1, angle = 134.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1734, column = 810, size = 128, floorTop = 1765, floorLeft = 842, floorBottom = 1813, floorRight = 873, exits = { { row = 1778.5, column = 857.4, angle = 193.5 }, } },
        { index = 2, row = 1476, column = 1423, size = 1024, floorTop = 1507, floorLeft = 1466, floorBottom = 2011, floorRight = 2275, exits = { { row = 1929.0, column = 1482.0, angle = 304.0 }, { row = 1994.7, column = 1626.1, angle = 4.0 }, } },
        { index = 3, row = 666, column = 1664, size = 128, floorTop = 697, floorLeft = 1695, floorBottom = 741, floorRight = 1740, exits = { { row = 709.5, column = 1711.2, angle = 235.0 }, } },
        { index = 4, row = 2347, column = 1887, size = 256, floorTop = 2378, floorLeft = 1918, floorBottom = 2511, floorRight = 2106, exits = { { row = 2499.9, column = 1923.3, angle = 303.5 }, } },
        { index = 5, row = 1856, column = 2109, size = 512, floorTop = 1890, floorLeft = 2139, floorBottom = 2174, floorRight = 2324, exits = { { row = 1903.1, column = 2302.3, angle = 164.5 }, } },
        { index = 6, row = 0, column = 3168, size = 128, floorTop = 24, floorLeft = 3199, floorBottom = 63, floorRight = 3245, exits = { { row = 37.5, column = 3233.1, angle = 134.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 8, column = 239, size = 42.666666666666664, floorTop = 16, floorLeft = 247, floorBottom = 32, floorRight = 265, rooms = { }, nodes = { } },
        { index = 2, row = 2113, column = 176, size = 341.3333333333333, floorTop = 2121, floorLeft = 184, floorBottom = 2278, floorRight = 299, rooms = { { floor = 1, height = 49.3, top = 2249.0, left = 198.8, bottom = 2277.3, right = 226.4 }, { floor = 1, height = 52.7, top = 2124.5, left = 248.6, bottom = 2172.0, right = 298.1 }, { floor = 2, height = 79.9, top = 2132.8, left = 252.9, bottom = 2178.6, right = 294.5 }, { floor = 3, height = 93.0, top = 2121.2, left = 242.4, bottom = 2165.2, right = 292.4 }, { floor = 1, height = 97.8, top = 2181.9, left = 185.0, bottom = 2212.8, right = 216.6 }, { floor = 1, height = 231.4, top = 2219.0, left = 185.3, bottom = 2238.8, right = 205.0 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 20, x = -12414.18, y = 146.29, z = 3.28 }, }, alliance = { { id = 12, x = -10515.46, y = -1261.65, z = 41.34 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 3, row = 2260, column = 296, size = 42.666666666666664, floorTop = 2268, floorLeft = 304, floorBottom = 2288, floorRight = 322, rooms = { }, nodes = { } },
        { index = 4, row = 2046, column = 379, size = 85.33333333333333, floorTop = 2054, floorLeft = 387, floorBottom = 2092, floorRight = 419, rooms = { }, nodes = { } },
        { index = 5, row = 2327, column = 20, size = 85.33333333333333, floorTop = 2335, floorLeft = 28, floorBottom = 2374, floorRight = 57, rooms = { }, nodes = { } },
        { index = 6, row = 1036, column = 601, size = 85.33333333333333, floorTop = 1044, floorLeft = 609, floorBottom = 1075, floorRight = 647, rooms = { }, nodes = { } },
        { index = 7, row = 1404, column = 935, size = 42.666666666666664, floorTop = 1412, floorLeft = 943, floorBottom = 1429, floorRight = 960, rooms = { }, nodes = { } },
        { index = 8, row = 1922, column = 971, size = 170.66666666666666, floorTop = 1930, floorLeft = 979, floorBottom = 2017, floorRight = 1053, rooms = { { floor = 1, height = 13.2, top = 1930.0, left = 979.1, bottom = 2003.8, right = 1052.9 }, { floor = 2, height = 22.0, top = 1986.9, left = 1026.6, bottom = 2016.3, right = 1051.5 }, { floor = 2, height = 23.4, top = 1971.3, left = 1008.2, bottom = 2003.8, right = 1052.9 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 45, x = -11112.25, y = -3435.74, z = 79.09 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 9, row = 1990, column = 599, size = 85.33333333333333, floorTop = 1998, floorLeft = 607, floorBottom = 2029, floorRight = 645, rooms = { }, nodes = { } },
        { index = 10, row = 61, column = 1315, size = 85.33333333333333, floorTop = 69, floorLeft = 1323, floorBottom = 104, floorRight = 1358, rooms = { }, nodes = { } },
        { index = 11, row = 155, column = 1462, size = 170.66666666666666, floorTop = 163, floorLeft = 1470, floorBottom = 237, floorRight = 1532, rooms = { { floor = 1, height = 139.6, top = 196.4, left = 1470.7, bottom = 210.1, right = 1479.9 }, { floor = 1, height = 140.1, top = 189.9, left = 1478.7, bottom = 214.7, right = 1492.1 }, { floor = 1, height = 140.7, top = 215.6, left = 1509.5, bottom = 236.4, right = 1532.0 }, { floor = 1, height = 141.5, top = 223.3, left = 1476.0, bottom = 235.3, right = 1495.4 }, { floor = 1, height = 141.6, top = 214.1, left = 1481.4, bottom = 224.6, right = 1492.4 }, { floor = 1, height = 141.7, top = 212.8, left = 1496.0, bottom = 223.4, right = 1506.9 }, { floor = 1, height = 141.8, top = 175.6, left = 1492.9, bottom = 189.3, right = 1503.7 }, { floor = 1, height = 141.8, top = 222.4, left = 1494.5, bottom = 233.9, right = 1510.0 }, { floor = 1, height = 141.9, top = 177.8, left = 1478.3, bottom = 190.5, right = 1489.1 }, { floor = 1, height = 142.3, top = 182.3, left = 1493.3, bottom = 213.5, right = 1524.9 }, { floor = 2, height = 150.3, top = 172.9, left = 1493.7, bottom = 186.1, right = 1511.9 }, { floor = 2, height = 152.7, top = 174.2, left = 1482.5, bottom = 185.6, right = 1494.6 }, { floor = 1, height = 154.7, top = 163.6, left = 1508.8, bottom = 186.4, right = 1526.2 }, { floor = 2, height = 157.6, top = 175.1, left = 1471.6, bottom = 188.6, right = 1483.4 }, { floor = 2, height = 158.1, top = 184.3, left = 1470.0, bottom = 218.2, right = 1523.7 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, }, alliance = { { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, }, } },
        { index = 12, row = 1024, column = 1161, size = 42.666666666666664, floorTop = 1032, floorLeft = 1169, floorBottom = 1053, floorRight = 1187, rooms = { }, nodes = { } },
        { index = 13, row = 1027, column = 1199, size = 42.666666666666664, floorTop = 1035, floorLeft = 1207, floorBottom = 1048, floorRight = 1220, rooms = { }, nodes = { } },
        { index = 14, row = 1068, column = 1148, size = 42.666666666666664, floorTop = 1076, floorLeft = 1156, floorBottom = 1089, floorRight = 1169, rooms = { }, nodes = { } },
        { index = 15, row = 1441, column = 1625, size = 42.666666666666664, floorTop = 1449, floorLeft = 1633, floorBottom = 1474, floorRight = 1658, rooms = { }, nodes = { } },
        { index = 16, row = 1498, column = 1623, size = 42.666666666666664, floorTop = 1506, floorLeft = 1631, floorBottom = 1531, floorRight = 1655, rooms = { }, nodes = { } },
        { index = 17, row = 2045, column = 1112, size = 42.666666666666664, floorTop = 2053, floorLeft = 1120, floorBottom = 2067, floorRight = 1134, rooms = { }, nodes = { } },
        { index = 18, row = 39, column = 1738, size = 85.33333333333333, floorTop = 47, floorLeft = 1746, floorBottom = 104, floorRight = 1809, rooms = { { floor = 1, height = 115.7, top = 74.3, left = 1791.9, bottom = 81.4, right = 1808.3 }, { floor = 2, height = 126.9, top = 47.3, left = 1746.1, bottom = 103.5, right = 1802.2 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 3203, x = -7923.74, y = -4782.96, z = 21.58 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 5, x = -9429.10, y = -2231.40, z = 68.65 }, }, } },
        { index = 19, row = 1491, column = 1694, size = 85.33333333333333, floorTop = 1499, floorLeft = 1702, floorBottom = 1553, floorRight = 1741, rooms = { }, nodes = { } },
        { index = 20, row = 1466, column = 1770, size = 85.33333333333333, floorTop = 1474, floorLeft = 1778, floorBottom = 1518, floorRight = 1829, rooms = { { floor = 1, height = 25.5, top = 1475.0, left = 1778.3, bottom = 1514.9, right = 1826.1 }, { floor = 2, height = 39.8, top = 1492.7, left = 1801.9, bottom = 1517.1, right = 1828.3 }, { floor = 2, height = 41.9, top = 1485.9, left = 1791.1, bottom = 1501.5, right = 1807.9 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 45, x = -11112.25, y = -3435.74, z = 79.09 }, { id = 71, x = -8364.61, y = -2738.35, z = 185.46 }, }, } },
        { index = 21, row = 1409, column = 1778, size = 42.666666666666664, floorTop = 1417, floorLeft = 1786, floorBottom = 1442, floorRight = 1811, rooms = { }, nodes = { } },
        { index = 22, row = 2005, column = 1838, size = 170.66666666666666, floorTop = 2013, floorLeft = 1846, floorBottom = 2099, floorRight = 1934, rooms = { { floor = 1, height = 59.7, top = 2023.8, left = 1876.9, bottom = 2051.5, right = 1907.0 }, { floor = 1, height = 65.4, top = 2069.0, left = 1878.7, bottom = 2079.5, right = 1892.5 }, { floor = 1, height = 66.0, top = 2056.4, left = 1875.3, bottom = 2072.2, right = 1900.9 }, { floor = 1, height = 67.1, top = 2048.4, left = 1902.5, bottom = 2060.0, right = 1913.9 }, { floor = 2, height = 67.1, top = 2040.1, left = 1868.8, bottom = 2051.8, right = 1880.3 }, { floor = 1, height = 67.1, top = 2062.6, left = 1899.2, bottom = 2074.2, right = 1910.7 }, { floor = 1, height = 67.1, top = 2054.4, left = 1865.5, bottom = 2066.0, right = 1877.0 }, { floor = 1, height = 67.3, top = 2048.2, left = 1911.1, bottom = 2064.5, right = 1924.1 }, { floor = 1, height = 67.3, top = 2036.0, left = 1858.3, bottom = 2052.3, right = 1871.3 }, { floor = 1, height = 67.3, top = 2062.2, left = 1907.6, bottom = 2081.1, right = 1921.1 }, { floor = 1, height = 67.3, top = 2050.0, left = 1854.8, bottom = 2068.9, right = 1868.3 }, { floor = 3, height = 71.0, top = 2022.6, left = 1876.4, bottom = 2058.2, right = 1908.5 }, { floor = 1, height = 72.0, top = 2025.8, left = 1909.9, bottom = 2050.0, right = 1933.2 }, { floor = 1, height = 72.0, top = 2013.8, left = 1858.0, bottom = 2038.0, right = 1881.2 }, { floor = 1, height = 74.3, top = 2066.4, left = 1846.8, bottom = 2086.4, right = 1869.3 }, { floor = 2, height = 75.3, top = 2041.1, left = 1905.9, bottom = 2059.9, right = 1920.5 }, { floor = 3, height = 75.3, top = 2031.2, left = 1864.0, bottom = 2049.9, right = 1877.8 }, { floor = 1, height = 78.9, top = 2078.4, left = 1898.6, bottom = 2098.3, right = 1921.0 }, { floor = 2, height = 78.9, top = 2057.6, left = 1904.5, bottom = 2070.8, right = 1917.0 }, { floor = 2, height = 78.9, top = 2047.6, left = 1861.5, bottom = 2060.9, right = 1874.0 }, { floor = 3, height = 80.4, top = 2026.8, left = 1907.6, bottom = 2046.2, right = 1931.9 }, { floor = 2, height = 80.4, top = 2014.8, left = 1860.3, bottom = 2034.1, right = 1883.5 }, { floor = 2, height = 81.2, top = 2068.5, left = 1900.2, bottom = 2081.5, right = 1914.5 }, { floor = 2, height = 81.2, top = 2058.6, left = 1859.0, bottom = 2071.7, right = 1873.1 }, { floor = 4, height = 82.1, top = 2025.3, left = 1870.8, bottom = 2080.7, right = 1910.6 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 23, row = 2160, column = 1858, size = 170.66666666666666, floorTop = 2168, floorLeft = 1866, floorBottom = 2267, floorRight = 1966, rooms = { { floor = 1, height = 59.8, top = 2214.9, left = 1911.2, bottom = 2248.6, right = 1942.9 }, { floor = 1, height = 65.5, top = 2194.9, left = 1898.7, bottom = 2207.5, right = 1912.1 }, { floor = 1, height = 66.1, top = 2199.5, left = 1898.8, bottom = 2220.6, right = 1924.2 }, { floor = 1, height = 67.1, top = 2226.0, left = 1898.2, bottom = 2238.6, right = 1910.9 }, { floor = 2, height = 67.1, top = 2206.1, left = 1928.0, bottom = 2218.6, right = 1940.7 }, { floor = 1, height = 67.1, top = 2213.7, left = 1890.3, bottom = 2226.3, right = 1902.9 }, { floor = 1, height = 67.1, top = 2193.8, left = 1920.1, bottom = 2206.4, right = 1932.7 }, { floor = 1, height = 67.3, top = 2228.1, left = 1888.4, bottom = 2244.9, right = 1904.2 }, { floor = 1, height = 67.3, top = 2198.6, left = 1933.9, bottom = 2215.4, right = 1949.6 }, { floor = 1, height = 67.3, top = 2214.9, left = 1879.9, bottom = 2233.7, right = 1897.0 }, { floor = 1, height = 67.3, top = 2185.3, left = 1925.4, bottom = 2204.2, right = 1942.5 }, { floor = 3, height = 71.0, top = 2211.1, left = 1906.3, bottom = 2249.0, right = 1945.7 }, { floor = 2, height = 72.1, top = 2238.7, left = 1893.6, bottom = 2266.2, right = 1920.8 }, { floor = 2, height = 72.1, top = 2209.6, left = 1938.4, bottom = 2237.2, right = 1965.5 }, { floor = 2, height = 74.3, top = 2168.0, left = 1911.2, bottom = 2192.0, right = 1936.1 }, { floor = 4, height = 75.4, top = 2228.4, left = 1894.6, bottom = 2247.0, right = 1911.6 }, { floor = 4, height = 75.4, top = 2204.3, left = 1931.2, bottom = 2223.0, right = 1948.6 }, { floor = 2, height = 79.0, top = 2197.0, left = 1866.6, bottom = 2220.9, right = 1891.6 }, { floor = 5, height = 79.0, top = 2218.9, left = 1888.5, bottom = 2233.9, right = 1903.2 }, { floor = 5, height = 79.0, top = 2194.9, left = 1925.5, bottom = 2209.9, right = 1940.2 }, { floor = 5, height = 80.5, top = 2240.8, left = 1896.9, bottom = 2265.0, right = 1921.1 }, { floor = 5, height = 80.5, top = 2213.5, left = 1938.1, bottom = 2236.0, right = 1964.2 }, { floor = 2, height = 81.3, top = 2209.4, left = 1882.5, bottom = 2224.5, right = 1897.4 }, { floor = 3, height = 81.3, top = 2185.7, left = 1918.7, bottom = 2200.5, right = 1934.1 }, { floor = 5, height = 82.2, top = 2190.8, left = 1891.9, bottom = 2248.8, right = 1943.7 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 24, row = 2085, column = 1965, size = 85.33333333333333, floorTop = 2093, floorLeft = 1973, floorBottom = 2153, floorRight = 2037, rooms = { { floor = 1, height = 68.7, top = 2123.4, left = 1973.2, bottom = 2131.7, right = 1989.8 }, { floor = 2, height = 79.9, top = 2094.0, left = 1978.1, bottom = 2152.2, right = 2036.2 }, }, nodes = { horde = { { id = 56, x = -10456.97, y = -3279.25, z = 21.35 }, { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, }, } },
        { index = 25, row = 2058, column = 1940, size = 85.33333333333333, floorTop = 2066, floorLeft = 1948, floorBottom = 2097, floorRight = 1977, rooms = { }, nodes = { } },
        { index = 26, row = 2000, column = 1955, size = 42.666666666666664, floorTop = 2008, floorLeft = 1963, floorBottom = 2023, floorRight = 1978, rooms = { }, nodes = { } },
        { index = 27, row = 11, column = 3593, size = 85.33333333333333, floorTop = 19, floorLeft = 3601, floorBottom = 62, floorRight = 3657, rooms = { { floor = 1, height = 40.5, top = 19.4, left = 3618.3, bottom = 61.3, right = 3656.3 }, { floor = 2, height = 44.3, top = 24.2, left = 3618.1, bottom = 35.4, right = 3629.8 }, { floor = 2, height = 46.7, top = 20.0, left = 3611.8, bottom = 29.5, right = 3622.0 }, { floor = 3, height = 52.2, top = 25.5, left = 3601.4, bottom = 53.0, right = 3623.0 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 3276, x = -9104.10, y = -4830.47, z = 23.19 }, { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, }, } },
        { index = 28, row = 45, column = 3666, size = 42.666666666666664, floorTop = 53, floorLeft = 3674, floorBottom = 74, floorRight = 3693, rooms = { }, nodes = { } },
    },
}

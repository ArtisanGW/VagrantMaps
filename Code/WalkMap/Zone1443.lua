-- Made by DevTools terrain_map/export_wayfarermap.py 1443; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1443] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -2545.8332519531, maxX = 452.08331298828, minY = -262.5, maxY = 4233.3330078125 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 19455,
    firstColumn = 14920,
    width = 6355,
    height = 4555,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1443_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["1_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["2_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["3_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 2744.2, column = 2050.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1809.5, column = 5126.5 },
        { row = 1413.1, column = 5868.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 3773.2, column = 2563.7, angle = -153.0 },
        { row = 3899.4, column = 5190.0, angle = 75.5 },
        { row = 1150.2, column = 5262.8, angle = 43.5 },
        { row = 1054.6, column = 5064.3, angle = -28.5 },
        { row = 1291.5, column = 5436.6, angle = -157.0 },
        { row = 2293.7, column = 5309.6, angle = 85.5 },
        { row = 2844.6, column = 5136.3, angle = 79.0 },
        { row = 1334.8, column = 6026.6, angle = -135.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_3"] = true,
        ["0_4"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_4"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
        ["3_4"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 3728, column = 2479, size = 512, floorTop = 3760, floorLeft = 2510, floorBottom = 3994, floorRight = 2700, exits = { { row = 3773.2, column = 2563.7, angle = 207.0 }, } },
        { index = 2, row = 3748, column = 4888, size = 512, floorTop = 3779, floorLeft = 4919, floorBottom = 3985, floorRight = 5219, exits = { { row = 3899.4, column = 5190.0, angle = 75.5 }, } },
        { index = 3, row = 947, column = 4974, size = 512, floorTop = 977, floorLeft = 5004, floorBottom = 1195, floorRight = 5286, exits = { { row = 1150.2, column = 5262.8, angle = 43.5 }, } },
        { index = 4, row = 994, column = 5021, size = 128, floorTop = 1025, floorLeft = 5052, floorBottom = 1070, floorRight = 5094, exits = { { row = 1054.6, column = 5064.3, angle = 331.5 }, } },
        { index = 5, row = 1247, column = 5388, size = 128, floorTop = 1278, floorLeft = 5423, floorBottom = 1326, floorRight = 5456, exits = { { row = 1291.5, column = 5436.6, angle = 203.0 }, } },
        { index = 6, row = 2112, column = 5164, size = 256, floorTop = 2143, floorLeft = 5194, floorBottom = 2304, floorRight = 5325, exits = { { row = 2293.7, column = 5309.6, angle = 85.5 }, } },
        { index = 7, row = 2790, column = 5071, size = 128, floorTop = 2820, floorLeft = 5103, floorBottom = 2855, floorRight = 5150, exits = { { row = 2844.6, column = 5136.3, angle = 79.0 }, } },
        { index = 8, row = 1290, column = 5978, size = 128, floorTop = 1323, floorLeft = 6011, floorBottom = 1368, floorRight = 6053, exits = { { row = 1334.8, column = 6026.6, angle = 224.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 2909, column = 1756, size = 85.33333333333333, floorTop = 2917, floorLeft = 1764, floorBottom = 2958, floorRight = 1808, rooms = { }, nodes = { } },
        { index = 2, row = 1477, column = 3285, size = 170.66666666666666, floorTop = 1485, floorLeft = 3293, floorBottom = 1556, floorRight = 3382, rooms = { { floor = 1, height = 132.4, top = 1485.5, left = 3293.1, bottom = 1556.0, right = 3364.9 }, { floor = 2, height = 141.7, top = 1525.4, left = 3351.6, bottom = 1546.0, right = 3381.7 }, { floor = 2, height = 143.1, top = 1505.1, left = 3336.3, bottom = 1555.4, right = 3362.0 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 38, x = -1767.64, y = 3263.89, z = 4.94 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 37, x = 139.24, y = 1325.82, z = 193.50 }, }, } },
        { index = 3, row = 1385, column = 3389, size = 170.66666666666666, floorTop = 1393, floorLeft = 3397, floorBottom = 1490, floorRight = 3493, rooms = { { floor = 1, height = 139.3, top = 1457.6, left = 3406.5, bottom = 1469.8, right = 3418.8 }, { floor = 1, height = 139.3, top = 1413.4, left = 3470.8, bottom = 1425.6, right = 3483.1 }, { floor = 1, height = 139.4, top = 1417.2, left = 3461.2, bottom = 1433.2, right = 3476.3 }, { floor = 1, height = 139.4, top = 1449.7, left = 3413.1, bottom = 1465.7, right = 3428.3 }, { floor = 1, height = 139.4, top = 1406.8, left = 3419.0, bottom = 1418.3, right = 3430.8 }, { floor = 1, height = 139.4, top = 1464.9, left = 3458.7, bottom = 1475.9, right = 3470.3 }, { floor = 1, height = 139.4, top = 1470.1, left = 3461.1, bottom = 1486.8, right = 3478.1 }, { floor = 1, height = 139.7, top = 1414.9, left = 3418.2, bottom = 1468.2, right = 3471.4 }, { floor = 1, height = 143.8, top = 1471.0, left = 3428.2, bottom = 1489.6, right = 3444.2 }, { floor = 1, height = 143.8, top = 1439.1, left = 3473.3, bottom = 1456.6, right = 3492.8 }, { floor = 1, height = 143.8, top = 1393.7, left = 3445.3, bottom = 1412.4, right = 3461.4 }, { floor = 1, height = 143.9, top = 1426.7, left = 3397.0, bottom = 1444.0, right = 3416.5 }, { floor = 2, height = 144.2, top = 1464.8, left = 3412.3, bottom = 1479.7, right = 3430.7 }, { floor = 1, height = 144.2, top = 1441.8, left = 3403.0, bottom = 1461.2, right = 3413.1 }, { floor = 1, height = 144.2, top = 1469.3, left = 3442.6, bottom = 1480.7, right = 3461.6 }, { floor = 2, height = 144.2, top = 1412.6, left = 3408.3, bottom = 1431.8, right = 3424.3 }, { floor = 1, height = 144.2, top = 1422.1, left = 3476.5, bottom = 1441.5, right = 3486.2 }, { floor = 2, height = 144.2, top = 1403.6, left = 3458.9, bottom = 1418.5, right = 3477.2 }, { floor = 2, height = 144.3, top = 1451.4, left = 3465.2, bottom = 1470.1, right = 3481.2 }, { floor = 1, height = 144.3, top = 1402.7, left = 3427.6, bottom = 1413.9, right = 3446.9 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 38, x = -1767.64, y = 3263.89, z = 4.94 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 37, x = 139.24, y = 1325.82, z = 193.50 }, }, } },
        { index = 4, row = 1548, column = 3441, size = 42.666666666666664, floorTop = 1556, floorLeft = 3449, floorBottom = 1572, floorRight = 3466, rooms = { }, nodes = { } },
        { index = 5, row = 1258, column = 3492, size = 42.666666666666664, floorTop = 1266, floorLeft = 3500, floorBottom = 1292, floorRight = 3526, rooms = { }, nodes = { } },
        { index = 6, row = 1291, column = 3538, size = 42.666666666666664, floorTop = 1299, floorLeft = 3546, floorBottom = 1325, floorRight = 3570, rooms = { }, nodes = { } },
        { index = 7, row = 1412, column = 3563, size = 42.666666666666664, floorTop = 1420, floorLeft = 3571, floorBottom = 1438, floorRight = 3588, rooms = { }, nodes = { } },
        { index = 8, row = 1570, column = 3348, size = 85.33333333333333, floorTop = 1578, floorLeft = 3356, floorBottom = 1617, floorRight = 3388, rooms = { }, nodes = { } },
        { index = 9, row = 1625, column = 3299, size = 42.666666666666664, floorTop = 1633, floorLeft = 3307, floorBottom = 1651, floorRight = 3323, rooms = { }, nodes = { } },
        { index = 10, row = 2486, column = 3436, size = 85.33333333333333, floorTop = 2494, floorLeft = 3444, floorBottom = 2526, floorRight = 3476, rooms = { }, nodes = { } },
        { index = 11, row = 812, column = 3917, size = 85.33333333333333, floorTop = 820, floorLeft = 3925, floorBottom = 862, floorRight = 3966, rooms = { }, nodes = { } },
        { index = 12, row = 1889, column = 3816, size = 42.666666666666664, floorTop = 1897, floorLeft = 3824, floorBottom = 1922, floorRight = 3850, rooms = { }, nodes = { } },
        { index = 13, row = 2685, column = 3761, size = 42.666666666666664, floorTop = 2693, floorLeft = 3769, floorBottom = 2708, floorRight = 3784, rooms = { }, nodes = { } },
        { index = 14, row = 4269, column = 4169, size = 170.66666666666666, floorTop = 4277, floorLeft = 4177, floorBottom = 4393, floorRight = 4288, rooms = { }, nodes = { } },
        { index = 15, row = 3528, column = 4538, size = 85.33333333333333, floorTop = 3536, floorLeft = 4546, floorBottom = 3572, floorRight = 4577, rooms = { }, nodes = { } },
        { index = 16, row = 3205, column = 4811, size = 85.33333333333333, floorTop = 3213, floorLeft = 4819, floorBottom = 3256, floorRight = 4867, rooms = { { floor = 1, height = 109.1, top = 3237.9, left = 4825.4, bottom = 3245.8, right = 4833.0 }, { floor = 1, height = 109.1, top = 3236.8, left = 4819.8, bottom = 3252.4, right = 4830.6 }, { floor = 2, height = 122.1, top = 3213.8, left = 4820.5, bottom = 3255.0, right = 4866.9 }, { floor = 3, height = 149.8, top = 3223.9, left = 4832.5, bottom = 3245.1, right = 4855.6 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 79, x = -6113.82, y = -1142.70, z = -187.63 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 79, x = -6113.82, y = -1142.70, z = -187.63 }, }, } },
        { index = 17, row = 3988, column = 4307, size = 85.33333333333333, floorTop = 3996, floorLeft = 4315, floorBottom = 4026, floorRight = 4350, rooms = { }, nodes = { } },
        { index = 18, row = 2412, column = 5346, size = 85.33333333333333, floorTop = 2420, floorLeft = 5354, floorBottom = 2471, floorRight = 5401, rooms = { }, nodes = { } },
        { index = 19, row = 2321, column = 5571, size = 85.33333333333333, floorTop = 2329, floorLeft = 5579, floorBottom = 2363, floorRight = 5632, rooms = { }, nodes = { } },
        { index = 20, row = 2305, column = 5506, size = 85.33333333333333, floorTop = 2313, floorLeft = 5514, floorBottom = 2345, floorRight = 5542, rooms = { }, nodes = { } },
        { index = 21, row = 2339, column = 5415, size = 170.66666666666666, floorTop = 2347, floorLeft = 5423, floorBottom = 2433, floorRight = 5509, rooms = { }, nodes = { } },
        { index = 22, row = 1979, column = 5552, size = 42.666666666666664, floorTop = 1987, floorLeft = 5560, floorBottom = 2005, floorRight = 5582, rooms = { }, nodes = { } },
        { index = 23, row = 2433, column = 5496, size = 85.33333333333333, floorTop = 2441, floorLeft = 5504, floorBottom = 2486, floorRight = 5539, rooms = { }, nodes = { } },
        { index = 24, row = 2499, column = 5352, size = 85.33333333333333, floorTop = 2507, floorLeft = 5360, floorBottom = 2539, floorRight = 5391, rooms = { }, nodes = { } },
        { index = 25, row = 2511, column = 5488, size = 170.66666666666666, floorTop = 2519, floorLeft = 5496, floorBottom = 2615, floorRight = 5545, rooms = { }, nodes = { } },
        { index = 26, row = 2498, column = 5586, size = 85.33333333333333, floorTop = 2506, floorLeft = 5594, floorBottom = 2540, floorRight = 5624, rooms = { }, nodes = { } },
        { index = 27, row = 2505, column = 5655, size = 85.33333333333333, floorTop = 2513, floorLeft = 5663, floorBottom = 2566, floorRight = 5705, rooms = { }, nodes = { } },
        { index = 28, row = 831, column = 6175, size = 85.33333333333333, floorTop = 839, floorLeft = 6183, floorBottom = 893, floorRight = 6229, rooms = { }, nodes = { } },
        { index = 29, row = 849, column = 5950, size = 85.33333333333333, floorTop = 857, floorLeft = 5958, floorBottom = 891, floorRight = 5987, rooms = { }, nodes = { } },
        { index = 30, row = 2379, column = 5660, size = 170.66666666666666, floorTop = 2387, floorLeft = 5668, floorBottom = 2516, floorRight = 5725, rooms = { }, nodes = { } },
        { index = 31, row = 2005, column = 5578, size = 42.666666666666664, floorTop = 2013, floorLeft = 5586, floorBottom = 2035, floorRight = 5604, rooms = { }, nodes = { } },
        { index = 32, row = 2687, column = 5708, size = 85.33333333333333, floorTop = 2695, floorLeft = 5716, floorBottom = 2727, floorRight = 5748, rooms = { }, nodes = { } },
        { index = 33, row = 2722, column = 5628, size = 170.66666666666666, floorTop = 2730, floorLeft = 5636, floorBottom = 2808, floorRight = 5702, rooms = { }, nodes = { } },
        { index = 34, row = 3831, column = 5949, size = 85.33333333333333, floorTop = 3839, floorLeft = 5957, floorBottom = 3892, floorRight = 5997, rooms = { }, nodes = { } },
        { index = 35, row = 4440, column = 5791, size = 85.33333333333333, floorTop = 4448, floorLeft = 5799, floorBottom = 4499, floorRight = 5847, rooms = { }, nodes = { } },
    },
}

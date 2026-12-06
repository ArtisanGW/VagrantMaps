-- Made by DevTools terrain_map/export_wayfarermap.py 2482; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[2482] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 3989.5830078125, maxX = 6304.166015625, minY = -4395.833984375, maxY = -922.916015625 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 12435,
    firstColumn = 21105,
    width = 5130,
    height = 3735,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone2482_",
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2264.7, column = 1476.7 },
        { row = 2296.8, column = 1408.0 },
        { row = 367.2, column = 2415.5 },
        { row = 2499.5, column = 2572.6 },
        { row = 2395.7, column = 1963.5 },
        { row = 2601.2, column = 2533.5 },
        { row = 2491.0, column = 2603.3 },
        { row = 1430.8, column = 3796.5 },
        { row = 1271.4, column = 3444.2 },
        { row = 1696.8, column = 3499.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2219.8, column = 104.2, angle = 163.0 },
        { row = 284.1, column = 1287.6, angle = -114.5 },
        { row = 2202.5, column = 3403.9, angle = -72.0 },
        { row = 2758.1, column = 3537.7, angle = -160.0 },
        { row = 656.1, column = 4612.5, angle = 70.0 },
        { row = 2497.4, column = 4501.9, angle = 15.0 },
        { row = 2422.8, column = 4506.9, angle = -165.0 },
        { row = 2594.2, column = 4439.4, angle = 120.9 },
        { row = 2608.8, column = 4367.9, angle = -59.1 },
        { row = 2729.6, column = 4273.8, angle = 178.5 },
        { row = 2799.9, column = 4247.8, angle = -1.5 },
        { row = 2535.8, column = 4060.0, angle = -107.5 },
        { row = 2580.2, column = 4120.4, angle = 72.5 },
        { row = 1151.5, column = 4774.3, angle = 32.0 },
        { row = 2279.1, column = 5074.9, angle = 106.6 },
        { row = 2276.0, column = 5000.5, angle = -73.4 },
        { row = 2239.0, column = 4777.6, angle = 176.0 },
        { row = 2444.3, column = 4965.5, angle = 17.5 },
        { row = 2369.4, column = 4967.3, angle = -162.5 },
        { row = 2474.0, column = 4722.0, angle = 32.6 },
        { row = 2401.6, column = 4704.4, angle = -147.4 },
        { row = 2578.3, column = 4788.2, angle = -170.7 },
        { row = 2650.8, column = 4775.5, angle = 9.2 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1454, column = 0, size = 1024, floorTop = 1547, floorLeft = 0, floorBottom = 2024, floorRight = 225, exits = { { row = 2183.6, column = -152.0, angle = 12.0 }, } },
        { index = 2, row = 2180, column = 0, size = 256, floorTop = 2211, floorLeft = 2, floorBottom = 2351, floorRight = 127, exits = { { row = 2219.8, column = 104.2, angle = 163.0 }, } },
        { index = 3, row = 214, column = 1217, size = 512, floorTop = 243, floorLeft = 1248, floorBottom = 543, floorRight = 1641, exits = { { row = 284.1, column = 1287.6, angle = 245.5 }, } },
        { index = 4, row = 1991, column = 3262, size = 512, floorTop = 2020, floorLeft = 3292, floorBottom = 2251, floorRight = 3558, exits = { { row = 2202.5, column = 3403.9, angle = 288.0 }, } },
        { index = 5, row = 2713, column = 3463, size = 256, floorTop = 2745, floorLeft = 3494, floorBottom = 2928, floorRight = 3629, exits = { { row = 2758.1, column = 3537.7, angle = 200.0 }, } },
        { index = 6, row = 553, column = 4144, size = 1024, floorTop = 584, floorLeft = 4175, floorBottom = 1073, floorRight = 4644, exits = { { row = 656.1, column = 4612.5, angle = 70.0 }, } },
        { index = 7, row = 2378, column = 4459, size = 256, floorTop = 2410, floorLeft = 4491, floorBottom = 2509, floorRight = 4523, exits = { { row = 2497.4, column = 4501.9, angle = 15.0 }, { row = 2422.8, column = 4506.9, angle = 195.0 }, } },
        { index = 8, row = 2538, column = 4314, size = 256, floorTop = 2579, floorLeft = 4358, floorBottom = 2619, floorRight = 4454, exits = { { row = 2594.2, column = 4439.4, angle = 120.9 }, { row = 2608.8, column = 4367.9, angle = 300.9 }, } },
        { index = 9, row = 2686, column = 4204, size = 256, floorTop = 2717, floorLeft = 4234, floorBottom = 2811, floorRight = 4281, exits = { { row = 2729.6, column = 4273.8, angle = 178.5 }, { row = 2799.9, column = 4247.8, angle = 358.5 }, } },
        { index = 10, row = 2494, column = 4014, size = 256, floorTop = 2525, floorLeft = 4045, floorBottom = 2589, floorRight = 4133, exits = { { row = 2535.8, column = 4060.0, angle = 252.5 }, { row = 2580.2, column = 4120.4, angle = 72.5 }, } },
        { index = 11, row = 1086, column = 4721, size = 128, floorTop = 1116, floorLeft = 4751, floorBottom = 1165, floorRight = 4789, exits = { { row = 1151.5, column = 4774.3, angle = 32.0 }, } },
        { index = 12, row = 2229, column = 4946, size = 256, floorTop = 2259, floorLeft = 4988, floorBottom = 2289, floorRight = 5087, exits = { { row = 2279.1, column = 5074.9, angle = 106.6 }, { row = 2276.0, column = 5000.5, angle = 286.6 }, } },
        { index = 13, row = 2195, column = 4725, size = 128, floorTop = 2225, floorLeft = 4755, floorBottom = 2273, floorRight = 4788, exits = { { row = 2239.0, column = 4777.6, angle = 176.0 }, } },
        { index = 14, row = 2325, column = 4919, size = 256, floorTop = 2357, floorLeft = 4954, floorBottom = 2456, floorRight = 4985, exits = { { row = 2444.3, column = 4965.5, angle = 17.5 }, { row = 2369.4, column = 4967.3, angle = 197.5 }, } },
        { index = 15, row = 2347, column = 4662, size = 256, floorTop = 2390, floorLeft = 4692, floorBottom = 2487, floorRight = 4737, exits = { { row = 2474.0, column = 4722.0, angle = 32.6 }, { row = 2401.6, column = 4704.4, angle = 212.6 }, } },
        { index = 16, row = 2526, column = 4730, size = 256, floorTop = 2563, floorLeft = 4760, floorBottom = 2660, floorRight = 4796, exits = { { row = 2578.3, column = 4788.2, angle = 189.3 }, { row = 2650.8, column = 4775.5, angle = 9.2 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 2212, column = 1273, size = 42.666666666666664, floorTop = 2220, floorLeft = 1281, floorBottom = 2224, floorRight = 1291, rooms = { }, nodes = { } },
        { index = 2, row = 3217, column = 931, size = 42.666666666666664, floorTop = 3225, floorLeft = 939, floorBottom = 3247, floorRight = 960, rooms = { }, nodes = { } },
        { index = 3, row = 607, column = 1678, size = 42.666666666666664, floorTop = 615, floorLeft = 1686, floorBottom = 636, floorRight = 1707, rooms = { }, nodes = { } },
        { index = 4, row = 2050, column = 1429, size = 42.666666666666664, floorTop = 2058, floorLeft = 1437, floorBottom = 2078, floorRight = 1463, rooms = { }, nodes = { } },
        { index = 5, row = 1520, column = 2514, size = 170.66666666666666, floorTop = 1528, floorLeft = 2522, floorBottom = 1611, floorRight = 2619, rooms = { }, nodes = { } },
        { index = 6, row = 1363, column = 2515, size = 42.666666666666664, floorTop = 1371, floorLeft = 2523, floorBottom = 1395, floorRight = 2548, rooms = { }, nodes = { } },
        { index = 7, row = 1333, column = 2474, size = 42.666666666666664, floorTop = 1341, floorLeft = 2482, floorBottom = 1355, floorRight = 2497, rooms = { }, nodes = { } },
        { index = 8, row = 1619, column = 3038, size = 42.666666666666664, floorTop = 1627, floorLeft = 3046, floorBottom = 1641, floorRight = 3061, rooms = { }, nodes = { } },
        { index = 9, row = 1336, column = 2877, size = 170.66666666666666, floorTop = 1344, floorLeft = 2885, floorBottom = 1436, floorRight = 2959, rooms = { { floor = 1, height = 1542.5, top = 1344.6, left = 2886.0, bottom = 1417.0, right = 2958.0 }, { floor = 2, height = 1551.7, top = 1404.9, left = 2899.8, bottom = 1435.1, right = 2919.1 }, { floor = 2, height = 1553.0, top = 1390.0, left = 2888.2, bottom = 1413.3, right = 2939.7 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, { id = 63, x = 7787.72, y = -2404.10, z = 489.56 }, }, alliance = { { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, { id = 49, x = 7458.45, y = -2487.21, z = 462.33 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, }, } },
        { index = 10, row = 1607, column = 2899, size = 85.33333333333333, floorTop = 1615, floorLeft = 2907, floorBottom = 1659, floorRight = 2959, rooms = { { floor = 1, height = 1542.9, top = 1615.9, left = 2907.4, bottom = 1658.2, right = 2956.2 }, { floor = 2, height = 1557.2, top = 1620.8, left = 2933.3, bottom = 1647.1, right = 2958.5 }, { floor = 2, height = 1559.4, top = 1628.9, left = 2918.6, bottom = 1645.3, right = 2934.9 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 61, x = 2302.39, y = -2524.55, z = 104.40 }, { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, }, alliance = { { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, { id = 49, x = 7458.45, y = -2487.21, z = 462.33 }, }, } },
        { index = 11, row = 1686, column = 2808, size = 42.666666666666664, floorTop = 1694, floorLeft = 2816, floorBottom = 1720, floorRight = 2839, rooms = { }, nodes = { } },
        { index = 12, row = 1804, column = 2949, size = 85.33333333333333, floorTop = 1812, floorLeft = 2957, floorBottom = 1865, floorRight = 3001, rooms = { }, nodes = { } },
        { index = 13, row = 1862, column = 3323, size = 85.33333333333333, floorTop = 1870, floorLeft = 3331, floorBottom = 1913, floorRight = 3368, rooms = { { floor = 1, height = 1647.4, top = 1874.9, left = 3331.5, bottom = 1913.0, right = 3367.6 }, { floor = 2, height = 1686.9, top = 1870.8, left = 3331.8, bottom = 1902.3, right = 3363.1 }, }, nodes = { horde = { { id = 44, x = 3661.52, y = -4390.38, z = 113.05 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 61, x = 2302.39, y = -2524.55, z = 104.40 }, }, alliance = { { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 64, x = 2721.99, y = -3880.64, z = 100.87 }, { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, }, } },
    },
}

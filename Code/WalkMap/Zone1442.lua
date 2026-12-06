-- Made by DevTools terrain_map/export_wayfarermap.py 1442; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1442] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -339.58331298828, maxX = 2916.6665039062, minY = -1637.4998779297, maxY = 3245.8332519531 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 16500,
    firstColumn = 16105,
    width = 6820,
    height = 4865,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1442_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["2_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 4764.5, column = 3941.5 },
        { row = 4368.1, column = 4683.1 },
        { row = 4843.3, column = 5659.7 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1092.5, column = 2205.0, angle = 0.0 },
        { row = 1627.2, column = 2782.4, angle = -26.0 },
        { row = 2255.3, column = 2850.5, angle = -156.0 },
        { row = 1791.9, column = 4065.0, angle = 49.0 },
        { row = 1860.1, column = 3906.9, angle = 49.0 },
        { row = 1770.3, column = 3626.8, angle = -56.0 },
        { row = 4105.2, column = 4077.8, angle = 43.5 },
        { row = 4009.6, column = 3879.3, angle = -28.5 },
        { row = 4246.5, column = 4251.6, angle = -157.0 },
        { row = 2804.1, column = 4806.4, angle = -145.0 },
        { row = 4289.8, column = 4841.6, angle = -135.5 },
        { row = 1680.0, column = 5248.9, angle = 158.5 },
        { row = 2125.4, column = 5070.9, angle = -8.0 },
        { row = 115.7, column = 5978.9, angle = 118.0 },
        { row = 127.7, column = 5904.9, angle = -62.0 },
        { row = 1174.7, column = 6656.4, angle = -4.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["2_5"] = true,
        ["3_3"] = true,
        ["3_4"] = true,
        ["3_5"] = true,
        ["4_4"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 684, column = 1574, size = 128, floorTop = 715, floorLeft = 1605, floorBottom = 763, floorRight = 1636, exits = { { row = 728.5, column = 1621.4, angle = 191.5 }, } },
        { index = 2, row = 860, column = 1922, size = 512, floorTop = 892, floorLeft = 1952, floorBottom = 1195, floorRight = 2264, exits = { { row = 1092.5, column = 2205.0, angle = 0.0 }, { row = 1101.2, column = 2201.0, angle = 166.0 }, } },
        { index = 3, row = 1566, column = 2740, size = 128, floorTop = 1597, floorLeft = 2770, floorBottom = 1642, floorRight = 2811, exits = { { row = 1627.2, column = 2782.4, angle = 334.0 }, } },
        { index = 4, row = 2210, column = 2802, size = 128, floorTop = 2241, floorLeft = 2836, floorBottom = 2290, floorRight = 2870, exits = { { row = 2255.3, column = 2850.5, angle = 204.0 }, } },
        { index = 5, row = 1353, column = 3574, size = 1024, floorTop = 1384, floorLeft = 3606, floorBottom = 1875, floorRight = 4082, exits = { { row = 1791.9, column = 4065.0, angle = 49.0 }, { row = 1860.1, column = 3906.9, angle = 49.0 }, { row = 1770.3, column = 3626.8, angle = 304.0 }, } },
        { index = 6, row = 3902, column = 3789, size = 512, floorTop = 3932, floorLeft = 3819, floorBottom = 4150, floorRight = 4101, exits = { { row = 4105.2, column = 4077.8, angle = 43.5 }, } },
        { index = 7, row = 3949, column = 3836, size = 128, floorTop = 3980, floorLeft = 3867, floorBottom = 4025, floorRight = 3909, exits = { { row = 4009.6, column = 3879.3, angle = 331.5 }, } },
        { index = 8, row = 4202, column = 4203, size = 128, floorTop = 4233, floorLeft = 4238, floorBottom = 4281, floorRight = 4271, exits = { { row = 4246.5, column = 4251.6, angle = 203.0 }, } },
        { index = 9, row = 2744, column = 4643, size = 256, floorTop = 2775, floorLeft = 4673, floorBottom = 2959, floorRight = 4839, exits = { { row = 2804.1, column = 4806.4, angle = 215.0 }, { row = 2822.0, column = 4826.1, angle = 105.5 }, { row = 2795.1, column = 4831.6, angle = 0.0 }, } },
        { index = 10, row = 4245, column = 4793, size = 128, floorTop = 4278, floorLeft = 4826, floorBottom = 4323, floorRight = 4868, exits = { { row = 4289.8, column = 4841.6, angle = 224.5 }, } },
        { index = 11, row = 1630, column = 5021, size = 1024, floorTop = 1661, floorLeft = 5052, floorBottom = 2137, floorRight = 5269, exits = { { row = 1680.0, column = 5248.9, angle = 158.5 }, { row = 2125.4, column = 5070.9, angle = 352.0 }, } },
        { index = 12, row = 4789, column = 5578, size = 256, floorTop = 4819, floorLeft = 5609, floorBottom = 4863, floorRight = 5769, exits = { { row = 4935.1, column = 5766.4, angle = 50.0 }, } },
        { index = 13, row = 67, column = 5860, size = 256, floorTop = 100, floorLeft = 5891, floorBottom = 142, floorRight = 5992, exits = { { row = 115.7, column = 5978.9, angle = 118.0 }, { row = 127.7, column = 5904.9, angle = 298.0 }, } },
        { index = 14, row = 1108, column = 6616, size = 128, floorTop = 1139, floorLeft = 6647, floorBottom = 1187, floorRight = 6678, exits = { { row = 1174.7, column = 6656.4, angle = 355.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 4432, column = 2100, size = 170.66666666666666, floorTop = 4440, floorLeft = 2108, floorBottom = 4511, floorRight = 2197, rooms = { { floor = 1, height = 132.4, top = 4440.5, left = 2108.1, bottom = 4511.0, right = 2179.9 }, { floor = 2, height = 141.7, top = 4480.4, left = 2166.6, bottom = 4501.0, right = 2196.7 }, { floor = 2, height = 143.1, top = 4460.1, left = 2151.3, bottom = 4510.4, right = 2177.0 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 38, x = -1767.64, y = 3263.89, z = 4.94 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 37, x = 139.24, y = 1325.82, z = 193.50 }, }, } },
        { index = 2, row = 4340, column = 2204, size = 170.66666666666666, floorTop = 4348, floorLeft = 2212, floorBottom = 4445, floorRight = 2308, rooms = { { floor = 1, height = 139.3, top = 4412.6, left = 2221.5, bottom = 4424.8, right = 2233.8 }, { floor = 1, height = 139.3, top = 4368.4, left = 2285.8, bottom = 4380.6, right = 2298.1 }, { floor = 1, height = 139.4, top = 4372.2, left = 2276.2, bottom = 4388.2, right = 2291.3 }, { floor = 1, height = 139.4, top = 4404.7, left = 2228.1, bottom = 4420.7, right = 2243.3 }, { floor = 1, height = 139.4, top = 4361.8, left = 2234.0, bottom = 4373.3, right = 2245.8 }, { floor = 1, height = 139.4, top = 4419.9, left = 2273.7, bottom = 4430.9, right = 2285.3 }, { floor = 1, height = 139.4, top = 4425.1, left = 2276.1, bottom = 4441.8, right = 2293.1 }, { floor = 1, height = 139.7, top = 4369.9, left = 2233.2, bottom = 4423.2, right = 2286.4 }, { floor = 1, height = 143.8, top = 4426.0, left = 2243.2, bottom = 4444.6, right = 2259.2 }, { floor = 1, height = 143.8, top = 4394.1, left = 2288.3, bottom = 4411.6, right = 2307.8 }, { floor = 1, height = 143.8, top = 4348.7, left = 2260.3, bottom = 4367.4, right = 2276.4 }, { floor = 1, height = 143.9, top = 4381.7, left = 2212.0, bottom = 4399.0, right = 2231.5 }, { floor = 2, height = 144.2, top = 4419.8, left = 2227.3, bottom = 4434.7, right = 2245.7 }, { floor = 1, height = 144.2, top = 4396.8, left = 2218.0, bottom = 4416.2, right = 2228.1 }, { floor = 1, height = 144.2, top = 4424.3, left = 2257.6, bottom = 4435.7, right = 2276.6 }, { floor = 2, height = 144.2, top = 4367.6, left = 2223.3, bottom = 4386.8, right = 2239.3 }, { floor = 1, height = 144.2, top = 4377.1, left = 2291.5, bottom = 4396.5, right = 2301.2 }, { floor = 2, height = 144.2, top = 4358.6, left = 2273.9, bottom = 4373.5, right = 2292.2 }, { floor = 2, height = 144.3, top = 4406.4, left = 2280.2, bottom = 4425.1, right = 2296.2 }, { floor = 1, height = 144.3, top = 4357.7, left = 2242.6, bottom = 4368.9, right = 2261.9 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 38, x = -1767.64, y = 3263.89, z = 4.94 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 37, x = 139.24, y = 1325.82, z = 193.50 }, }, } },
        { index = 3, row = 4503, column = 2256, size = 42.666666666666664, floorTop = 4511, floorLeft = 2264, floorBottom = 4527, floorRight = 2281, rooms = { }, nodes = { } },
        { index = 4, row = 4213, column = 2307, size = 42.666666666666664, floorTop = 4221, floorLeft = 2315, floorBottom = 4247, floorRight = 2341, rooms = { }, nodes = { } },
        { index = 5, row = 4246, column = 2353, size = 42.666666666666664, floorTop = 4254, floorLeft = 2361, floorBottom = 4280, floorRight = 2385, rooms = { }, nodes = { } },
        { index = 6, row = 4367, column = 2378, size = 42.666666666666664, floorTop = 4375, floorLeft = 2386, floorBottom = 4393, floorRight = 2403, rooms = { }, nodes = { } },
        { index = 7, row = 4525, column = 2163, size = 85.33333333333333, floorTop = 4533, floorLeft = 2171, floorBottom = 4572, floorRight = 2203, rooms = { }, nodes = { } },
        { index = 8, row = 4580, column = 2114, size = 42.666666666666664, floorTop = 4588, floorLeft = 2122, floorBottom = 4606, floorRight = 2138, rooms = { }, nodes = { } },
        { index = 9, row = 703, column = 2650, size = 42.666666666666664, floorTop = 711, floorLeft = 2658, floorBottom = 733, floorRight = 2682, rooms = { }, nodes = { } },
        { index = 10, row = 3767, column = 2732, size = 85.33333333333333, floorTop = 3775, floorLeft = 2740, floorBottom = 3817, floorRight = 2781, rooms = { }, nodes = { } },
        { index = 11, row = 664, column = 3533, size = 42.666666666666664, floorTop = 672, floorLeft = 3541, floorBottom = 694, floorRight = 3562, rooms = { }, nodes = { } },
        { index = 12, row = 2870, column = 3235, size = 85.33333333333333, floorTop = 2878, floorLeft = 3243, floorBottom = 2930, floorRight = 3288, rooms = { }, nodes = { } },
        { index = 13, row = 16, column = 4177, size = 85.33333333333333, floorTop = 24, floorLeft = 4185, floorBottom = 67, floorRight = 4223, rooms = { }, nodes = { } },
        { index = 14, row = 2906, column = 3920, size = 42.666666666666664, floorTop = 2914, floorLeft = 3928, floorBottom = 2935, floorRight = 3945, rooms = { }, nodes = { } },
        { index = 15, row = 743, column = 4899, size = 42.666666666666664, floorTop = 751, floorLeft = 4907, floorBottom = 775, floorRight = 4930, rooms = { }, nodes = { } },
        { index = 16, row = 590, column = 4738, size = 42.666666666666664, floorTop = 598, floorLeft = 4746, floorBottom = 620, floorRight = 4769, rooms = { }, nodes = { } },
        { index = 17, row = 3786, column = 4990, size = 85.33333333333333, floorTop = 3794, floorLeft = 4998, floorBottom = 3848, floorRight = 5044, rooms = { }, nodes = { } },
        { index = 18, row = 3804, column = 4765, size = 85.33333333333333, floorTop = 3812, floorLeft = 4773, floorBottom = 3846, floorRight = 4802, rooms = { }, nodes = { } },
        { index = 19, row = 4463, column = 5996, size = 42.666666666666664, floorTop = 4471, floorLeft = 6004, floorBottom = 4488, floorRight = 6022, rooms = { }, nodes = { } },
        { index = 20, row = 700, column = 6605, size = 85.33333333333333, floorTop = 708, floorLeft = 6613, floorBottom = 750, floorRight = 6651, rooms = { { floor = 1, height = 194.9, top = 708.5, left = 6613.6, bottom = 743.9, right = 6650.1 }, { floor = 2, height = 234.3, top = 718.2, left = 6616.7, bottom = 749.5, right = 6647.0 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 61, x = 2302.39, y = -2524.55, z = 104.40 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 65, x = 6205.88, y = -1949.63, z = 571.29 }, }, } },
        { index = 21, row = 2261, column = 6590, size = 42.666666666666664, floorTop = 2269, floorLeft = 6598, floorBottom = 2272, floorRight = 6605, rooms = { }, nodes = { } },
        { index = 22, row = 3043, column = 6501, size = 42.666666666666664, floorTop = 3051, floorLeft = 6509, floorBottom = 3074, floorRight = 6535, rooms = { }, nodes = { } },
        { index = 23, row = 2963, column = 6328, size = 42.666666666666664, floorTop = 2971, floorLeft = 6336, floorBottom = 2992, floorRight = 6357, rooms = { }, nodes = { } },
        { index = 24, row = 4327, column = 6715, size = 42.666666666666664, floorTop = 4335, floorLeft = 6723, floorBottom = 4360, floorRight = 6746, rooms = { }, nodes = { } },
    },
}

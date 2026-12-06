-- Made by DevTools terrain_map/export_wayfarermap.py 1438; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1438] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 8437.5, maxX = 11831.25, minY = -1277.0832519531, maxY = 3814.5832519531 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 5800,
    firstColumn = 15420,
    width = 7070,
    height = 5030,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1438_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["0_1"] = { 0.451, 0.6314, 0.6392, 1.0 },
        ["0_5"] = { 0.451, 0.6314, 0.6392, 1.0 },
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
        ["0_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["1_3"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2842.2, column = 3191.4, angle = 136.5 },
        { row = 2325.8, column = 3622.9, angle = -172.0 },
        { row = 2603.8, column = 3818.5, angle = 18.5 },
        { row = 2582.5, column = 3307.9, angle = 14.0 },
        { row = 3534.8, column = 3750.4, angle = -113.5 },
        { row = 1758.6, column = 3951.1, angle = 10.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 2765, column = 3059, size = 512, floorTop = 2795, floorLeft = 3091, floorBottom = 3039, floorRight = 3313, exits = { { row = 2842.2, column = 3191.4, angle = 136.5 }, } },
        { index = 2, row = 2282, column = 3575, size = 128, floorTop = 2314, floorLeft = 3604, floorBottom = 2360, floorRight = 3636, exits = { { row = 2325.8, column = 3622.9, angle = 188.0 }, } },
        { index = 3, row = 2416, column = 3564, size = 512, floorTop = 2446, floorLeft = 3594, floorBottom = 2627, floorRight = 3841, exits = { { row = 2603.8, column = 3818.5, angle = 18.5 }, } },
        { index = 4, row = 2516, column = 3261, size = 128, floorTop = 2548, floorLeft = 3292, floorBottom = 2595, floorRight = 3322, exits = { { row = 2582.5, column = 3307.9, angle = 14.0 }, } },
        { index = 5, row = 3492, column = 3704, size = 128, floorTop = 3523, floorLeft = 3734, floorBottom = 3563, floorRight = 3780, exits = { { row = 3534.8, column = 3750.4, angle = 246.5 }, } },
        { index = 6, row = 1447, column = 3834, size = 512, floorTop = 1477, floorLeft = 3865, floorBottom = 1774, floorRight = 4049, exits = { { row = 1758.6, column = 3951.1, angle = 10.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 2477, column = 3019, size = 42.666666666666664, floorTop = 2485, floorLeft = 3027, floorBottom = 2507, floorRight = 3051, rooms = { }, nodes = { } },
        { index = 2, row = 2773, column = 3844, size = 85.33333333333333, floorTop = 2781, floorLeft = 3852, floorBottom = 2819, floorRight = 3894, rooms = { { floor = 1, height = 1315.4, top = 2782.0, left = 3852.1, bottom = 2818.9, right = 3887.2 }, { floor = 2, height = 1354.9, top = 2786.0, left = 3861.9, bottom = 2816.4, right = 3893.1 }, }, nodes = { horde = { { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, { id = 63, x = 7787.72, y = -2404.10, z = 489.56 }, { id = 58, x = 3374.71, y = 996.97, z = 5.19 }, }, alliance = { { id = 27, x = 8643.59, y = 841.05, z = 23.30 }, { id = 26, x = 6341.38, y = 557.68, z = 16.29 }, { id = 62, x = 7793.61, y = -2403.47, z = 489.32 }, }, } },
        { index = 3, row = 2026, column = 4043, size = 170.66666666666666, floorTop = 2034, floorLeft = 4051, floorBottom = 2176, floorRight = 4141, rooms = { { floor = 1, height = 1322.7, top = 2072.6, left = 4059.9, bottom = 2139.0, right = 4112.4 }, { floor = 1, height = 1335.0, top = 2035.0, left = 4094.9, bottom = 2081.7, right = 4140.7 }, { floor = 2, height = 1346.8, top = 2116.8, left = 4084.4, bottom = 2175.6, right = 4135.7 }, { floor = 2, height = 1388.1, top = 2117.5, left = 4051.4, bottom = 2143.5, right = 4073.8 }, { floor = 2, height = 1407.3, top = 2067.6, left = 4080.4, bottom = 2099.3, right = 4111.6 }, }, nodes = { horde = { { id = 63, x = 7787.72, y = -2404.10, z = 489.56 }, { id = 69, x = 7470.39, y = -2123.38, z = 492.34 }, { id = 58, x = 3374.71, y = 996.97, z = 5.19 }, }, alliance = { { id = 27, x = 8643.59, y = 841.05, z = 23.30 }, { id = 26, x = 6341.38, y = 557.68, z = 16.29 }, { id = 62, x = 7793.61, y = -2403.47, z = 489.32 }, }, } },
        { index = 4, row = 2934, column = 3985, size = 42.666666666666664, floorTop = 2942, floorLeft = 3993, floorBottom = 2966, floorRight = 4016, rooms = { }, nodes = { } },
        { index = 5, row = 2883, column = 4617, size = 42.666666666666664, floorTop = 2891, floorLeft = 4625, floorBottom = 2915, floorRight = 4647, rooms = { }, nodes = { } },
        { index = 6, row = 2785, column = 4581, size = 42.666666666666664, floorTop = 2793, floorLeft = 4589, floorBottom = 2816, floorRight = 4611, rooms = { }, nodes = { } },
    },
}

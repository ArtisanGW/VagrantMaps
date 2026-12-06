-- Made by DevTools terrain_map/export_wayfarermap.py 2652; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[2652] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -3266.666015625, maxX = -1900.0, minY = -25.0, maxY = 2025.0 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 22280,
    firstColumn = 17570,
    width = 3420,
    height = 2600,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone2652_",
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1074.4, column = 2540.0, angle = 75.5 },
        { row = 19.6, column = 2486.3, angle = 79.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 903, column = 0, size = 512, floorTop = 948, floorLeft = 0, floorBottom = 1131, floorRight = 49, exits = { { row = 948.2, column = -86.3, angle = 207.0 }, } },
        { index = 2, row = 923, column = 2238, size = 512, floorTop = 954, floorLeft = 2269, floorBottom = 1160, floorRight = 2569, exits = { { row = 1074.4, column = 2540.0, angle = 75.5 }, } },
        { index = 3, row = 0, column = 2421, size = 128, floorTop = 1, floorLeft = 2453, floorBottom = 28, floorRight = 2499, exits = { { row = 19.6, column = 2486.3, angle = 79.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1444, column = 1519, size = 170.66666666666666, floorTop = 1452, floorLeft = 1527, floorBottom = 1568, floorRight = 1638, rooms = { }, nodes = { } },
        { index = 2, row = 703, column = 1888, size = 85.33333333333333, floorTop = 711, floorLeft = 1896, floorBottom = 747, floorRight = 1927, rooms = { }, nodes = { } },
        { index = 3, row = 380, column = 2161, size = 85.33333333333333, floorTop = 388, floorLeft = 2169, floorBottom = 431, floorRight = 2217, rooms = { { floor = 1, height = 109.1, top = 412.9, left = 2175.4, bottom = 420.8, right = 2183.0 }, { floor = 1, height = 109.1, top = 411.8, left = 2169.8, bottom = 427.4, right = 2180.6 }, { floor = 2, height = 122.1, top = 388.8, left = 2170.5, bottom = 430.0, right = 2216.9 }, { floor = 3, height = 149.8, top = 398.9, left = 2182.5, bottom = 420.1, right = 2205.6 }, }, nodes = { horde = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 79, x = -6113.82, y = -1142.70, z = -187.63 }, }, alliance = { { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, { id = 79, x = -6113.82, y = -1142.70, z = -187.63 }, }, } },
        { index = 4, row = 1163, column = 1657, size = 85.33333333333333, floorTop = 1171, floorLeft = 1665, floorBottom = 1201, floorRight = 1700, rooms = { }, nodes = { } },
        { index = 5, row = 1765, column = 2186, size = 85.33333333333333, floorTop = 1773, floorLeft = 2194, floorBottom = 1804, floorRight = 2230, rooms = { }, nodes = { } },
        { index = 6, row = 2407, column = 2564, size = 170.66666666666666, floorTop = 2415, floorLeft = 2572, floorBottom = 2561, floorRight = 2682, rooms = { }, nodes = { } },
        { index = 7, row = 1006, column = 3299, size = 85.33333333333333, floorTop = 1014, floorLeft = 3307, floorBottom = 1067, floorRight = 3347, rooms = { }, nodes = { } },
        { index = 8, row = 1615, column = 3141, size = 85.33333333333333, floorTop = 1623, floorLeft = 3149, floorBottom = 1674, floorRight = 3197, rooms = { }, nodes = { } },
        { index = 9, row = 1686, column = 3150, size = 85.33333333333333, floorTop = 1694, floorLeft = 3158, floorBottom = 1724, floorRight = 3192, rooms = { }, nodes = { } },
    },
}

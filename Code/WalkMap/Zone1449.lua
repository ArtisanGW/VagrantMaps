-- Made by DevTools terrain_map/export_wayfarermap.py 1449; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1449] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -8433.3330078125, maxX = -5966.6665039062, minY = -3166.6665039062, maxY = 533.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27155,
    firstColumn = 19360,
    width = 5400,
    height = 3920,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1449_",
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
        { row = 1473.7, column = 4589.5, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2389.1, column = 203.1 },
        { row = 380.1, column = 2292.2 },
        { row = 664.1, column = 4169.3 },
        { row = 1642.3, column = 4861.7 },
        { row = 1061.5, column = 4395.9 },
        { row = 1994.8, column = 4717.8 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 887.3, column = 970.5, angle = -50.0 },
        { row = 2419.2, column = 865.9, angle = -59.5 },
        { row = 676.4, column = 2403.4, angle = 37.0 },
        { row = 1953.0, column = 2685.0, angle = -120.5 },
        { row = 1981.2, column = 2796.2, angle = 44.0 },
        { row = 967.9, column = 3330.7, angle = -83.5 },
        { row = 576.9, column = 3342.9, angle = -120.5 },
        { row = 749.3, column = 4771.2, angle = -80.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 754, column = 926, size = 512, floorTop = 784, floorLeft = 957, floorBottom = 928, floorRight = 1191, exits = { { row = 887.3, column = 970.5, angle = 310.0 }, } },
        { index = 2, row = 2366, column = 821, size = 128, floorTop = 2396, floorLeft = 853, floorBottom = 2432, floorRight = 901, exits = { { row = 2419.2, column = 865.9, angle = 300.5 }, } },
        { index = 3, row = 501, column = 2240, size = 256, floorTop = 532, floorLeft = 2270, floorBottom = 688, floorRight = 2423, exits = { { row = 676.4, column = 2403.4, angle = 37.0 }, } },
        { index = 4, row = 0, column = 2964, size = 256, floorTop = 0, floorLeft = 2999, floorBottom = 85, floorRight = 3087, exits = { { row = -96.7, column = 3073.7, angle = 160.0 }, } },
        { index = 5, row = 1910, column = 2638, size = 128, floorTop = 1941, floorLeft = 2668, floorBottom = 1983, floorRight = 2714, exits = { { row = 1953.0, column = 2685.0, angle = 239.5 }, } },
        { index = 6, row = 1916, column = 2739, size = 128, floorTop = 1948, floorLeft = 2770, floorBottom = 1993, floorRight = 2811, exits = { { row = 1981.2, column = 2796.2, angle = 44.0 }, } },
        { index = 7, row = 792, column = 3283, size = 512, floorTop = 823, floorLeft = 3314, floorBottom = 1027, floorRight = 3576, exits = { { row = 967.9, column = 3330.7, angle = 276.5 }, } },
        { index = 8, row = 534, column = 3296, size = 256, floorTop = 565, floorLeft = 3327, floorBottom = 672, floorRight = 3515, exits = { { row = 576.9, column = 3342.9, angle = 239.5 }, } },
        { index = 9, row = 424, column = 3268, size = 256, floorTop = 454, floorLeft = 3300, floorBottom = 616, floorRight = 3443, exits = { { row = 600.6, column = 3312.4, angle = 313.5 }, } },
        { index = 10, row = 704, column = 4727, size = 128, floorTop = 734, floorLeft = 4759, floorBottom = 766, floorRight = 4806, exits = { { row = 749.3, column = 4771.2, angle = 280.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1431, column = 117, size = 85.33333333333333, floorTop = 1439, floorLeft = 125, floorBottom = 1481, floorRight = 159, rooms = { }, nodes = { } },
        { index = 2, row = 1976, column = 706, size = 85.33333333333333, floorTop = 1984, floorLeft = 714, floorBottom = 2022, floorRight = 739, rooms = { }, nodes = { } },
        { index = 3, row = 345, column = 1913, size = 170.66666666666666, floorTop = 353, floorLeft = 1921, floorBottom = 431, floorRight = 2029, rooms = { }, nodes = { } },
        { index = 4, row = 415, column = 2168, size = 170.66666666666666, floorTop = 423, floorLeft = 2176, floorBottom = 505, floorRight = 2284, rooms = { }, nodes = { } },
        { index = 5, row = 526, column = 2573, size = 170.66666666666666, floorTop = 534, floorLeft = 2581, floorBottom = 641, floorRight = 2657, rooms = { }, nodes = { } },
        { index = 6, row = 1639, column = 4872, size = 42.666666666666664, floorTop = 1647, floorLeft = 4880, floorBottom = 1660, floorRight = 4895, rooms = { }, nodes = { } },
        { index = 7, row = 1936, column = 4712, size = 42.666666666666664, floorTop = 1944, floorLeft = 4720, floorBottom = 1959, floorRight = 4734, rooms = { }, nodes = { } },
        { index = 8, row = 3537, column = 4782, size = 85.33333333333333, floorTop = 3545, floorLeft = 4790, floorBottom = 3580, floorRight = 4830, rooms = { }, nodes = { } },
        { index = 9, row = 1046, column = 4972, size = 170.66666666666666, floorTop = 1054, floorLeft = 4980, floorBottom = 1151, floorRight = 5121, rooms = { }, nodes = { } },
    },
}

-- Made by DevTools terrain_map/export_wayfarermap.py 1451; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1451] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -8281.25, maxX = -5958.333984375, minY = -945.833984375, maxY = 2537.5 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27150,
    firstColumn = 16955,
    width = 5140,
    height = 3745,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1451_",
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
        { row = 3067.4, column = 1693.4, kind = "raid" },
        { row = 3064.1, column = 1692.9, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2844.2, column = 1294.8 },
        { row = 2778.9, column = 1235.8 },
        { row = 610.7, column = 2072.7 },
        { row = 1361.5, column = 1666.1 },
        { row = 1735.2, column = 2070.8 },
        { row = 1944.8, column = 1863.8 },
        { row = 1766.0, column = 2109.0 },
        { row = 1676.5, column = 2131.2 },
        { row = 2394.1, column = 2608.1 },
        { row = 385.1, column = 4697.2 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 892.3, column = 3375.5, angle = -50.0 },
        { row = 2424.2, column = 3270.9, angle = -59.5 },
        { row = 681.4, column = 4808.4, angle = 37.0 },
        { row = 1958.0, column = 5090.0, angle = -120.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["3_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 759, column = 3331, size = 512, floorTop = 789, floorLeft = 3362, floorBottom = 933, floorRight = 3596, exits = { { row = 892.3, column = 3375.5, angle = 310.0 }, } },
        { index = 2, row = 2371, column = 3226, size = 128, floorTop = 2401, floorLeft = 3258, floorBottom = 2437, floorRight = 3306, exits = { { row = 2424.2, column = 3270.9, angle = 300.5 }, } },
        { index = 3, row = 506, column = 4645, size = 256, floorTop = 537, floorLeft = 4675, floorBottom = 693, floorRight = 4828, exits = { { row = 681.4, column = 4808.4, angle = 37.0 }, } },
        { index = 4, row = 1915, column = 5043, size = 128, floorTop = 1945, floorLeft = 5074, floorBottom = 1988, floorRight = 5120, exits = { { row = 1958.0, column = 5090.0, angle = 239.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1219, column = 2141, size = 170.66666666666666, floorTop = 1227, floorLeft = 2149, floorBottom = 1327, floorRight = 2284, rooms = { { floor = 1, height = -47.3, top = 1229.3, left = 2149.8, bottom = 1284.4, right = 2215.0 }, { floor = 1, height = -40.1, top = 1227.9, left = 2211.3, bottom = 1282.0, right = 2267.7 }, { floor = 2, height = -30.2, top = 1258.5, left = 2230.3, bottom = 1326.1, right = 2283.8 }, }, nodes = { horde = { { id = 72, x = -6811.39, y = 836.74, z = 49.81 }, { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, }, alliance = { { id = 73, x = -6761.83, y = 772.03, z = 88.91 }, { id = 559, x = 5283.19, y = -3306.70, z = 1658.93 }, { id = 3242, x = 4393.52, y = -2836.35, z = 1108.13 }, }, } },
        { index = 2, row = 1436, column = 2522, size = 85.33333333333333, floorTop = 1444, floorLeft = 2530, floorBottom = 1486, floorRight = 2564, rooms = { }, nodes = { } },
        { index = 3, row = 1981, column = 3111, size = 85.33333333333333, floorTop = 1989, floorLeft = 3119, floorBottom = 2027, floorRight = 3144, rooms = { }, nodes = { } },
        { index = 4, row = 350, column = 4318, size = 170.66666666666666, floorTop = 358, floorLeft = 4326, floorBottom = 436, floorRight = 4434, rooms = { }, nodes = { } },
        { index = 5, row = 420, column = 4573, size = 170.66666666666666, floorTop = 428, floorLeft = 4581, floorBottom = 510, floorRight = 4689, rooms = { }, nodes = { } },
        { index = 6, row = 531, column = 4978, size = 170.66666666666666, floorTop = 539, floorLeft = 4986, floorBottom = 646, floorRight = 5062, rooms = { }, nodes = { } },
    },
}

-- Made by DevTools terrain_map/export_wayfarermap.py 2521; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[2521] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 1247.9169921875, maxX = 4956.25, minY = -1331.25, maxY = 4231.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 14050,
    firstColumn = 14920,
    width = 7635,
    height = 5410,
    tileSize = 1024,
    tileRows = 6,
    tileColumns = 8,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone2521_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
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
        { row = 2011.8, column = 2981.3 },
        { row = 3811.8, column = 3398.8 },
        { row = 2920.5, column = 3779.8 },
        { row = 2768.4, column = 4354.3 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1692.7, column = 3022.4, angle = 39.5 },
        { row = 2090.0, column = 3758.8, angle = -44.5 },
        { row = 3525.9, column = 3911.5, angle = 11.0 },
        { row = 3401.8, column = 4097.3, angle = -116.0 },
        { row = 2082.0, column = 4738.8, angle = -17.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_4"] = true,
        ["1_5"] = true,
        ["2_2"] = true,
        ["2_5"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
        ["4_3"] = true,
        ["4_4"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1439, column = 2775, size = 512, floorTop = 1471, floorLeft = 2806, floorBottom = 1716, floorRight = 3046, exits = { { row = 1692.7, column = 3022.4, angle = 39.5 }, } },
        { index = 2, row = 1910, column = 3714, size = 256, floorTop = 1939, floorLeft = 3746, floorBottom = 2105, floorRight = 3885, exits = { { row = 2090.0, column = 3758.8, angle = 315.5 }, } },
        { index = 3, row = 3277, column = 3751, size = 512, floorTop = 3353, floorLeft = 3781, floorBottom = 3537, floorRight = 4046, exits = { { row = 3525.9, column = 3911.5, angle = 11.0 }, } },
        { index = 4, row = 3359, column = 4051, size = 128, floorTop = 3389, floorLeft = 4082, floorBottom = 3432, floorRight = 4128, exits = { { row = 3401.8, column = 4097.3, angle = 244.0 }, } },
        { index = 5, row = 1783, column = 4686, size = 512, floorTop = 1813, floorLeft = 4716, floorBottom = 2095, floorRight = 4906, exits = { { row = 2082.0, column = 4738.8, angle = 343.0 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1454, column = 3303, size = 42.666666666666664, floorTop = 1462, floorLeft = 3311, floorBottom = 1483, floorRight = 3333, rooms = { }, nodes = { } },
        { index = 2, row = 1499, column = 3233, size = 85.33333333333333, floorTop = 1507, floorLeft = 3241, floorBottom = 1546, floorRight = 3285, rooms = { { floor = 1, height = 982.4, top = 1508.6, left = 3241.6, bottom = 1545.2, right = 3280.1 }, { floor = 2, height = 1021.9, top = 1507.8, left = 3252.2, bottom = 1539.7, right = 3284.2 }, }, nodes = { horde = { }, alliance = { }, } },
        { index = 3, row = 2396, column = 3385, size = 42.666666666666664, floorTop = 2404, floorLeft = 3393, floorBottom = 2426, floorRight = 3416, rooms = { }, nodes = { } },
        { index = 4, row = 2635, column = 3467, size = 42.666666666666664, floorTop = 2643, floorLeft = 3475, floorBottom = 2665, floorRight = 3499, rooms = { }, nodes = { } },
        { index = 5, row = 4127, column = 3574, size = 42.666666666666664, floorTop = 4135, floorLeft = 3582, floorBottom = 4157, floorRight = 3604, rooms = { }, nodes = { } },
        { index = 6, row = 1772, column = 4247, size = 85.33333333333333, floorTop = 1780, floorLeft = 4255, floorBottom = 1809, floorRight = 4289, rooms = { }, nodes = { } },
        { index = 7, row = 3079, column = 4204, size = 42.666666666666664, floorTop = 3087, floorLeft = 4212, floorBottom = 3108, floorRight = 4234, rooms = { }, nodes = { } },
        { index = 8, row = 4094, column = 4071, size = 42.666666666666664, floorTop = 4102, floorLeft = 4079, floorBottom = 4122, floorRight = 4100, rooms = { }, nodes = { } },
        { index = 9, row = 1679, column = 4498, size = 85.33333333333333, floorTop = 1687, floorLeft = 4506, floorBottom = 1729, floorRight = 4543, rooms = { }, nodes = { } },
        { index = 10, row = 1989, column = 4420, size = 85.33333333333333, floorTop = 1997, floorLeft = 4428, floorBottom = 2025, floorRight = 4461, rooms = { }, nodes = { } },
        { index = 11, row = 2785, column = 4468, size = 85.33333333333333, floorTop = 2793, floorLeft = 4476, floorBottom = 2821, floorRight = 4510, rooms = { }, nodes = { } },
        { index = 12, row = 2766, column = 4326, size = 85.33333333333333, floorTop = 2774, floorLeft = 4334, floorBottom = 2807, floorRight = 4362, rooms = { }, nodes = { } },
        { index = 13, row = 3699, column = 4516, size = 42.666666666666664, floorTop = 3707, floorLeft = 4524, floorBottom = 3730, floorRight = 4547, rooms = { }, nodes = { } },
        { index = 14, row = 3821, column = 4328, size = 42.666666666666664, floorTop = 3829, floorLeft = 4336, floorBottom = 3851, floorRight = 4357, rooms = { }, nodes = { } },
        { index = 15, row = 3863, column = 4875, size = 85.33333333333333, floorTop = 3871, floorLeft = 4883, floorBottom = 3908, floorRight = 4926, rooms = { { floor = 1, height = 695.9, top = 3871.0, left = 4888.3, bottom = 3907.0, right = 4925.4 }, { floor = 2, height = 735.4, top = 3875.1, left = 4883.7, bottom = 3905.9, right = 4915.1 }, }, nodes = { horde = { }, alliance = { }, } },
        { index = 16, row = 4052, column = 4748, size = 42.666666666666664, floorTop = 4060, floorLeft = 4756, floorBottom = 4082, floorRight = 4780, rooms = { }, nodes = { } },
        { index = 17, row = 4053, column = 4718, size = 42.666666666666664, floorTop = 4061, floorLeft = 4726, floorBottom = 4082, floorRight = 4747, rooms = { }, nodes = { } },
        { index = 18, row = 4076, column = 4756, size = 42.666666666666664, floorTop = 4084, floorLeft = 4764, floorBottom = 4105, floorRight = 4788, rooms = { }, nodes = { } },
    },
}

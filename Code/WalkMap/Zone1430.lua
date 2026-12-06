-- Made by DevTools terrain_map/export_wayfarermap.py 1430; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1430] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11533.333007812, maxX = -9866.666015625, minY = -3333.3332519531, maxY = -833.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31835,
    firstColumn = 20995,
    width = 3960,
    height = 2960,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1430_",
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
        { row = 2944.3, column = 954.5, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 952.1, column = 1189.1 },
        { row = 947.3, column = 1183.1 },
        { row = 921.2, column = 1137.7 },
        { row = 829.5, column = 1188.3 },
        { row = 921.8, column = 1128.8 },
        { row = 2611.6, column = 1164.9 },
        { row = 1083.8, column = 1662.3 },
        { row = 168.6, column = 2501.0 },
        { row = 395.2, column = 2132.6 },
        { row = 2634.7, column = 2323.7 },
        { row = 2678.5, column = 2397.3 },
        { row = 2664.5, column = 2325.7 },
        { row = 2653.7, column = 2357.9 },
        { row = 2647.4, column = 2353.1 },
        { row = 2669.5, column = 2329.5 },
        { row = 2687.8, column = 2365.4 },
        { row = 2706.2, column = 2327.7 },
        { row = 2665.3, column = 2347.7 },
        { row = 2635.5, column = 2328.6 },
        { row = 2628.2, column = 3034.3 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2101.2, column = 531.7, angle = -127.0 },
        { row = 2453.5, column = 347.7, angle = -53.5 },
        { row = 1348.4, column = 1284.4, angle = 20.6 },
        { row = 1933.8, column = 852.5, angle = -170.3 },
        { row = 1483.5, column = 2527.4, angle = -166.5 },
        { row = 1634.0, column = 3152.0, angle = -56.0 },
        { row = 1699.7, column = 3296.1, angle = 4.0 },
        { row = 414.5, column = 3381.2, angle = -125.0 },
        { row = 2204.9, column = 3593.3, angle = -56.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 2057, column = 484, size = 128, floorTop = 2089, floorLeft = 515, floorBottom = 2133, floorRight = 559, exits = { { row = 2101.2, column = 531.7, angle = 233.0 }, } },
        { index = 2, row = 2196, column = 274, size = 512, floorTop = 2227, floorLeft = 305, floorBottom = 2507, floorRight = 680, exits = { { row = 2453.5, column = 347.7, angle = 306.5 }, } },
        { index = 3, row = 1282, column = 1235, size = 128, floorTop = 1314, floorLeft = 1265, floorBottom = 1361, floorRight = 1299, exits = { { row = 1348.4, column = 1284.4, angle = 20.6 }, } },
        { index = 4, row = 1889, column = 806, size = 256, floorTop = 1919, floorLeft = 838, floorBottom = 2037, floorRight = 901, exits = { { row = 1933.8, column = 852.5, angle = 189.7 }, } },
        { index = 5, row = 1439, column = 2480, size = 128, floorTop = 1470, floorLeft = 2512, floorBottom = 1518, floorRight = 2543, exits = { { row = 1483.5, column = 2527.4, angle = 193.5 }, } },
        { index = 6, row = 1181, column = 3093, size = 1024, floorTop = 1212, floorLeft = 3137, floorBottom = 1717, floorRight = 3945, exits = { { row = 1634.0, column = 3152.0, angle = 304.0 }, { row = 1699.7, column = 3296.1, angle = 4.0 }, } },
        { index = 7, row = 371, column = 3334, size = 128, floorTop = 402, floorLeft = 3365, floorBottom = 446, floorRight = 3410, exits = { { row = 414.5, column = 3381.2, angle = 235.0 }, } },
        { index = 8, row = 2052, column = 3557, size = 256, floorTop = 2083, floorLeft = 3588, floorBottom = 2216, floorRight = 3776, exits = { { row = 2204.9, column = 3593.3, angle = 303.5 }, } },
        { index = 9, row = 1561, column = 3779, size = 512, floorTop = 1633, floorLeft = 3809, floorBottom = 1878, floorRight = 3959, exits = { { row = 1608.1, column = 3972.3, angle = 164.5 }, } },
    },
}

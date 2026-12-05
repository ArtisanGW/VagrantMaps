-- Made by DevTools terrain_map/export_wayfarermap.py 1424; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1424] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1733.3332519531, maxX = 400.0, minY = -2133.3332519531, maxY = 1066.6666259766 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 19520,
    firstColumn = 18720,
    width = 4800,
    height = 3520,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1424_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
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
        { row = 2601.3, column = 303.7 },
        { row = 2733.0, column = 30.3 },
        { row = 3050.7, column = 89.9 },
        { row = 3034.5, column = 105.7 },
        { row = 3069.6, column = 27.0 },
        { row = 3080.1, column = 4.9 },
        { row = 3058.7, column = 97.7 },
        { row = 3042.5, column = 113.9 },
        { row = 3020.7, column = 750.5 },
        { row = 3452.8, column = 571.8 },
        { row = 2540.4, column = 1141.1 },
        { row = 574.8, column = 3505.5 },
        { row = 571.1, column = 3556.5 },
        { row = 620.1, column = 3581.8 },
        { row = 642.3, column = 3575.4 },
        { row = 654.1, column = 3555.9 },
        { row = 586.1, column = 3534.3 },
        { row = 2415.2, column = 4021.5 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 496.5, column = 510.0, angle = -46.0 },
        { row = 1354.0, column = 628.1, angle = 80.6 },
        { row = 2378.9, column = 513.5, angle = -52.4 },
        { row = 1984.0, column = 1514.3, angle = -50.6 },
        { row = 686.5, column = 2078.7, angle = -1.1 },
        { row = 946.9, column = 2130.5, angle = 53.4 },
        { row = 1293.3, column = 2250.2, angle = 50.9 },
        { row = 477.7, column = 2974.3, angle = -29.1 },
        { row = 974.6, column = 3463.9, angle = -56.1 },
        { row = 3411.1, column = 3746.9, angle = 3.4 },
        { row = 3436.8, column = 4315.3, angle = -48.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_3"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 421, column = 432, size = 256, floorTop = 451, floorLeft = 462, floorBottom = 519, floorRight = 580, exitRow = 496.5, exitColumn = 510.0, exitAngle = 314.0 },
        { index = 2, row = 1265, column = 441, size = 256, floorTop = 1295, floorLeft = 472, floorBottom = 1392, floorRight = 663, exitRow = 1354.0, exitColumn = 628.1, exitAngle = 80.6 },
        { index = 3, row = 2130, column = 472, size = 512, floorTop = 2161, floorLeft = 506, floorBottom = 2448, floorRight = 783, exitRow = 2378.9, exitColumn = 513.5, exitAngle = 307.6 },
        { index = 4, row = 1751, column = 1463, size = 512, floorTop = 1781, floorLeft = 1495, floorBottom = 2009, floorRight = 1731, exitRow = 1984.0, exitColumn = 1514.3, exitAngle = 309.4 },
        { index = 5, row = 597, column = 2033, size = 128, floorTop = 628, floorLeft = 2063, floorBottom = 676, floorRight = 2094, exitRow = 686.5, exitColumn = 2078.7, exitAngle = 358.9 },
        { index = 6, row = 796, column = 1927, size = 512, floorTop = 827, floorLeft = 1959, floorBottom = 973, floorRight = 2151, exitRow = 946.9, exitColumn = 2130.5, exitAngle = 53.4 },
        { index = 7, row = 1064, column = 2005, size = 512, floorTop = 1095, floorLeft = 2071, floorBottom = 1349, floorRight = 2251, exitRow = 1293.3, exitColumn = 2250.2, exitAngle = 50.9 },
        { index = 8, row = 262, column = 2916, size = 512, floorTop = 293, floorLeft = 2947, floorBottom = 499, floorRight = 3074, exitRow = 477.7, exitColumn = 2974.3, exitAngle = 330.9 },
        { index = 9, row = 870, column = 3438, size = 256, floorTop = 903, floorLeft = 3469, floorBottom = 974, floorRight = 3555, exitRow = 974.6, exitColumn = 3463.9, exitAngle = 303.9 },
        { index = 10, row = 3270, column = 3696, size = 256, floorTop = 3302, floorLeft = 3726, floorBottom = 3400, floorRight = 3757, exitRow = 3411.1, exitColumn = 3746.9, exitAngle = 3.4 },
        { index = 11, row = 3362, column = 4289, size = 128, floorTop = 3393, floorLeft = 4318, floorBottom = 3435, floorRight = 4364, exitRow = 3436.8, exitColumn = 4315.3, exitAngle = 311.9 },
        { index = 12, row = 1169, column = 4739, size = 128, floorTop = 1199, floorLeft = 4770, floorBottom = 1232, floorRight = 4797, exitRow = 1238.8, exitColumn = 4822.3, exitAngle = 58.5 },
    },
}

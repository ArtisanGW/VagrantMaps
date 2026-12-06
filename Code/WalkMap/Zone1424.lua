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
        { row = 504.5, column = 477.5, angle = -76.8 },
        { row = 1381.8, column = 649.9, angle = 65.0 },
        { row = 2372.1, column = 532.1, angle = -44.1 },
        { row = 1990.4, column = 1527.0, angle = 48.5 },
        { row = 663.4, column = 2079.3, angle = 12.0 },
        { row = 946.9, column = 2123.1, angle = 51.5 },
        { row = 1286.6, column = 2238.2, angle = 66.0 },
        { row = 470.3, column = 2973.4, angle = -31.0 },
        { row = 959.9, column = 3481.7, angle = -37.0 },
        { row = 917.8, column = 3543.7, angle = 143.0 },
        { row = 3388.4, column = 3743.2, angle = 23.0 },
        { row = 3313.8, column = 3737.8, angle = -157.0 },
        { row = 3421.5, column = 4332.6, angle = -35.0 },
        { row = 2389.4, column = 4798.4, angle = -2.0 },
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
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 421, column = 432, size = 256, floorTop = 451, floorLeft = 462, floorBottom = 519, floorRight = 580, exits = { { row = 504.5, column = 477.5, angle = 283.2 }, } },
        { index = 2, row = 1265, column = 441, size = 256, floorTop = 1295, floorLeft = 472, floorBottom = 1392, floorRight = 663, exits = { { row = 1381.8, column = 649.9, angle = 65.0 }, } },
        { index = 3, row = 2130, column = 472, size = 512, floorTop = 2161, floorLeft = 506, floorBottom = 2448, floorRight = 783, exits = { { row = 2372.1, column = 532.1, angle = 315.9 }, } },
        { index = 4, row = 1751, column = 1463, size = 512, floorTop = 1781, floorLeft = 1495, floorBottom = 2009, floorRight = 1731, exits = { { row = 1990.4, column = 1527.0, angle = 48.5 }, { row = 1991.3, column = 1516.5, angle = 318.5 }, { row = 1977.6, column = 1503.7, angle = 299.0 }, } },
        { index = 5, row = 597, column = 2033, size = 128, floorTop = 628, floorLeft = 2063, floorBottom = 676, floorRight = 2094, exits = { { row = 663.4, column = 2079.3, angle = 12.0 }, } },
        { index = 6, row = 796, column = 1927, size = 512, floorTop = 827, floorLeft = 1959, floorBottom = 973, floorRight = 2151, exits = { { row = 946.9, column = 2123.1, angle = 51.5 }, } },
        { index = 7, row = 1064, column = 2005, size = 512, floorTop = 1095, floorLeft = 2071, floorBottom = 1349, floorRight = 2251, exits = { { row = 1286.6, column = 2238.2, angle = 66.0 }, } },
        { index = 8, row = 262, column = 2916, size = 512, floorTop = 293, floorLeft = 2947, floorBottom = 499, floorRight = 3074, exits = { { row = 470.3, column = 2973.4, angle = 329.0 }, } },
        { index = 9, row = 870, column = 3438, size = 256, floorTop = 903, floorLeft = 3469, floorBottom = 974, floorRight = 3555, exits = { { row = 959.9, column = 3481.7, angle = 323.0 }, { row = 917.8, column = 3543.7, angle = 143.0 }, } },
        { index = 10, row = 3270, column = 3696, size = 256, floorTop = 3302, floorLeft = 3726, floorBottom = 3400, floorRight = 3757, exits = { { row = 3388.4, column = 3743.2, angle = 23.0 }, { row = 3313.8, column = 3737.8, angle = 203.0 }, } },
        { index = 11, row = 3362, column = 4289, size = 128, floorTop = 3393, floorLeft = 4318, floorBottom = 3435, floorRight = 4364, exits = { { row = 3421.5, column = 4332.6, angle = 325.0 }, } },
        { index = 12, row = 1169, column = 4739, size = 128, floorTop = 1199, floorLeft = 4770, floorBottom = 1232, floorRight = 4797, exits = { { row = 1226.6, column = 4802.7, angle = 71.5 }, } },
    },
}

-- Made by DevTools terrain_map/export_wayfarermap.py 1435; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1435] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11150.0, maxX = -9620.8330078125, minY = -4516.6665039062, maxY = -2222.9165039062 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31540,
    firstColumn = 22665,
    width = 3710,
    height = 2795,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1435_",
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
        { row = 1144.1, column = 2610.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 463.6, column = 831.0 },
        { row = 690.2, column = 462.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1778.5, column = 857.4, angle = -166.5 },
        { row = 1929.0, column = 1482.0, angle = -56.0 },
        { row = 1994.7, column = 1626.1, angle = 4.0 },
        { row = 709.5, column = 1711.2, angle = -125.0 },
        { row = 2499.9, column = 1923.3, angle = -56.5 },
        { row = 1903.1, column = 2302.3, angle = 164.5 },
        { row = 37.5, column = 3233.1, angle = 134.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1734, column = 810, size = 128, floorTop = 1765, floorLeft = 842, floorBottom = 1813, floorRight = 873, exits = { { row = 1778.5, column = 857.4, angle = 193.5 }, } },
        { index = 2, row = 1476, column = 1423, size = 1024, floorTop = 1507, floorLeft = 1466, floorBottom = 2011, floorRight = 2275, exits = { { row = 1929.0, column = 1482.0, angle = 304.0 }, { row = 1994.7, column = 1626.1, angle = 4.0 }, } },
        { index = 3, row = 666, column = 1664, size = 128, floorTop = 697, floorLeft = 1695, floorBottom = 741, floorRight = 1740, exits = { { row = 709.5, column = 1711.2, angle = 235.0 }, } },
        { index = 4, row = 2347, column = 1887, size = 256, floorTop = 2378, floorLeft = 1918, floorBottom = 2511, floorRight = 2106, exits = { { row = 2499.9, column = 1923.3, angle = 303.5 }, } },
        { index = 5, row = 1856, column = 2109, size = 512, floorTop = 1890, floorLeft = 2139, floorBottom = 2174, floorRight = 2324, exits = { { row = 1903.1, column = 2302.3, angle = 164.5 }, } },
        { index = 6, row = 0, column = 3168, size = 128, floorTop = 24, floorLeft = 3199, floorBottom = 63, floorRight = 3245, exits = { { row = 37.5, column = 3233.1, angle = 134.0 }, } },
    },
}

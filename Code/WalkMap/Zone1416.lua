-- Made by DevTools terrain_map/export_wayfarermap.py 1416; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1416] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -366.66665649414, maxX = 1500.0, minY = -2016.6666259766, maxY = 783.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 18200,
    firstColumn = 19060,
    width = 4320,
    height = 3200,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1416_",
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
        { row = 30.1, column = 1143.9 },
        { row = 29.8, column = 1125.3 },
        { row = 1125.0, column = 3134.9 },
        { row = 1894.8, column = 3165.5 },
        { row = 1891.1, column = 3216.5 },
        { row = 1940.1, column = 3241.8 },
        { row = 1962.3, column = 3235.4 },
        { row = 1974.1, column = 3215.9 },
        { row = 1906.1, column = 3194.3 },
        { row = 991.1, column = 3573.3 },
        { row = 986.5, column = 3595.8 },
        { row = 951.4, column = 3559.7 },
        { row = 941.7, column = 3579.5 },
        { row = 1061.5, column = 3609.7 },
        { row = 1069.8, column = 3582.2 },
        { row = 1023.8, column = 3575.3 },
        { row = 1019.9, column = 3595.4 },
        { row = 1098.8, column = 3565.4 },
        { row = 1077.1, column = 3643.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1824.5, column = 137.5, angle = -76.8 },
        { row = 2701.8, column = 309.9, angle = 65.0 },
        { row = 1983.4, column = 1739.3, angle = 12.0 },
        { row = 2266.9, column = 1783.1, angle = 51.5 },
        { row = 2606.6, column = 1898.2, angle = 66.0 },
        { row = 1790.3, column = 2633.4, angle = -31.0 },
        { row = 2279.9, column = 3141.7, angle = -37.0 },
        { row = 2237.8, column = 3203.7, angle = 143.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1741, column = 92, size = 256, floorTop = 1771, floorLeft = 122, floorBottom = 1839, floorRight = 240, exits = { { row = 1824.5, column = 137.5, angle = 283.2 }, } },
        { index = 2, row = 2585, column = 101, size = 256, floorTop = 2615, floorLeft = 132, floorBottom = 2712, floorRight = 323, exits = { { row = 2701.8, column = 309.9, angle = 65.0 }, } },
        { index = 3, row = 3071, column = 1123, size = 512, floorTop = 3101, floorLeft = 1194, floorBottom = 3199, floorRight = 1390, exits = { { row = 3310.4, column = 1187.0, angle = 48.5 }, { row = 3311.3, column = 1176.5, angle = 318.5 }, { row = 3297.6, column = 1163.7, angle = 299.0 }, } },
        { index = 4, row = 1917, column = 1693, size = 128, floorTop = 1948, floorLeft = 1723, floorBottom = 1996, floorRight = 1754, exits = { { row = 1983.4, column = 1739.3, angle = 12.0 }, } },
        { index = 5, row = 2116, column = 1587, size = 512, floorTop = 2147, floorLeft = 1619, floorBottom = 2293, floorRight = 1811, exits = { { row = 2266.9, column = 1783.1, angle = 51.5 }, } },
        { index = 6, row = 2384, column = 1665, size = 512, floorTop = 2415, floorLeft = 1731, floorBottom = 2669, floorRight = 1911, exits = { { row = 2606.6, column = 1898.2, angle = 66.0 }, } },
        { index = 7, row = 1582, column = 2576, size = 512, floorTop = 1613, floorLeft = 2607, floorBottom = 1819, floorRight = 2734, exits = { { row = 1790.3, column = 2633.4, angle = 329.0 }, } },
        { index = 8, row = 2190, column = 3098, size = 256, floorTop = 2223, floorLeft = 3129, floorBottom = 2294, floorRight = 3215, exits = { { row = 2279.9, column = 3141.7, angle = 323.0 }, { row = 2237.8, column = 3203.7, angle = 143.0 }, } },
    },
}

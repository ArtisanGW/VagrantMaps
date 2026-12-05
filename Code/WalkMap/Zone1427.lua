-- Made by DevTools terrain_map/export_wayfarermap.py 1427; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1427] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -7587.4995117188, maxX = -6100.0, minY = -2554.1665039062, maxY = -322.91665649414 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27320,
    firstColumn = 20385,
    width = 3635,
    height = 2745,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1427_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 2,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 2339.0, column = 1635.0, kind = "dungeon" },
        { row = 1896.0, column = 1051.0, kind = "dungeon" },
        { row = 2172.7, column = 1339.0, kind = "raid" },
        { row = 2342.0, column = 1634.0, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2341.2, column = 863.3 },
        { row = 888.5, column = 1419.1 },
        { row = 2158.5, column = 2643.8 },
        { row = 2555.6, column = 2315.8 },
        { row = 2547.3, column = 2321.1 },
        { row = 1327.2, column = 2819.3 },
        { row = 1324.3, column = 2824.8 },
        { row = 1324.2, column = 2829.7 },
        { row = 1850.8, column = 2881.8 },
        { row = 2699.0, column = 3249.6 },
        { row = 2227.7, column = 2707.9 },
        { row = 2221.9, column = 2695.8 },
        { row = 2367.8, column = 2745.0 },
        { row = 2179.5, column = 2666.9 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1898.0, column = 1049.5, angle = 99.1 },
        { row = 1428.5, column = 1587.0, angle = -13.7 },
        { row = 1127.6, column = 1073.6, angle = 106.2 },
        { row = 43.2, column = 2111.2, angle = -15.7 },
        { row = 1429.7, column = 1450.0, angle = 55.2 },
        { row = 2341.6, column = 1636.4, angle = 144.4 },
        { row = 1909.3, column = 2437.3, angle = -161.1 },
        { row = 934.2, column = 3033.0, angle = -68.2 },
        { row = 2144.4, column = 2710.9, angle = -33.6 },
        { row = 2522.2, column = 3272.4, angle = -175.5 },
        { row = 426.0, column = 3608.7, angle = -160.0 },
        { row = 490.3, column = 3577.9, angle = 44.6 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1778, column = 743, size = 512, floorTop = 1808, floorLeft = 774, floorBottom = 2046, floorRight = 1065, exitRow = 1898.0, exitColumn = 1049.5, exitAngle = 99.1 },
        { index = 2, row = 772, column = 1330, size = 1024, floorTop = 803, floorLeft = 1361, floorBottom = 1442, floorRight = 1901, exitRow = 1428.5, exitColumn = 1587.0, exitAngle = 346.3 },
        { index = 3, row = 1018, column = 788, size = 512, floorTop = 1050, floorLeft = 818, floorBottom = 1286, floorRight = 1086, exitRow = 1127.6, exitColumn = 1073.6, exitAngle = 106.2 },
        { index = 4, row = 0, column = 2029, size = 512, floorTop = 0, floorLeft = 2092, floorBottom = 40, floorRight = 2154, exitRow = 43.2, exitColumn = 2111.2, exitAngle = 344.3 },
        { index = 5, row = 1357, column = 1368, size = 128, floorTop = 1388, floorLeft = 1399, floorBottom = 1426, floorRight = 1445, exitRow = 1429.7, exitColumn = 1450.0, exitAngle = 55.2 },
        { index = 6, row = 2316, column = 1540, size = 256, floorTop = 2347, floorLeft = 1571, floorBottom = 2436, floorRight = 1634, exitRow = 2341.6, exitColumn = 1636.4, exitAngle = 144.4 },
        { index = 7, row = 1886, column = 2396, size = 128, floorTop = 1917, floorLeft = 2427, floorBottom = 1966, floorRight = 2466, exitRow = 1909.3, exitColumn = 2437.3, exitAngle = 198.9 },
        { index = 8, row = 871, column = 3009, size = 128, floorTop = 901, floorLeft = 3041, floorBottom = 939, floorRight = 3089, exitRow = 934.2, exitColumn = 3033.0, exitAngle = 291.8 },
        { index = 9, row = 2062, column = 2682, size = 128, floorTop = 2094, floorLeft = 2712, floorBottom = 2139, floorRight = 2751, exitRow = 2144.4, exitColumn = 2710.9, exitAngle = 326.4 },
        { index = 10, row = 2468, column = 3149, size = 512, floorTop = 2497, floorLeft = 3179, floorBottom = 2744, floorRight = 3365, exitRow = 2522.2, exitColumn = 3272.4, exitAngle = 184.5 },
        { index = 11, row = 361, column = 3516, size = 512, floorTop = 408, floorLeft = 3545, floorBottom = 654, floorRight = 3633, exitRow = 426.0, exitColumn = 3608.7, exitAngle = 200.0 },
        { index = 12, row = 379, column = 3461, size = 256, floorTop = 410, floorLeft = 3492, floorBottom = 485, floorRight = 3573, exitRow = 490.3, exitColumn = 3577.9, exitAngle = 44.6 },
    },
}

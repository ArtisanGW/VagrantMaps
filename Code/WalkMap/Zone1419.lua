-- Made by DevTools terrain_map/export_wayfarermap.py 1419; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1419] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -12800.0, maxX = -10566.666015625, minY = -4591.6665039062, maxY = -1241.6666259766 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 32675,
    firstColumn = 21485,
    width = 4980,
    height = 3640,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1419_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 3,
    outlineFlatTiles = {
        ["1_2"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 9.1, column = 3790.2, kind = "dungeon" },
        { row = 2104.3, column = 464.5, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 112.1, column = 699.1 },
        { row = 107.3, column = 693.1 },
        { row = 81.2, column = 647.7 },
        { row = 81.8, column = 638.8 },
        { row = 1771.6, column = 674.9 },
        { row = 2183.2, column = 759.3 },
        { row = 243.8, column = 1172.3 },
        { row = 2448.8, column = 1369.8 },
        { row = 2526.1, column = 1332.6 },
        { row = 2382.5, column = 1335.1 },
        { row = 2475.6, column = 1265.6 },
        { row = 2436.3, column = 1021.6 },
        { row = 2466.2, column = 1021.7 },
        { row = 2466.2, column = 1002.6 },
        { row = 2401.9, column = 1002.6 },
        { row = 2366.6, column = 1021.7 },
        { row = 2366.5, column = 1002.7 },
        { row = 2436.6, column = 1002.8 },
        { row = 2401.3, column = 1022.0 },
        { row = 2601.5, column = 1151.3 },
        { row = 2629.4, column = 1244.8 },
        { row = 2641.3, column = 1311.5 },
        { row = 2633.3, column = 1255.7 },
        { row = 2629.0, column = 1310.5 },
        { row = 1794.7, column = 1833.7 },
        { row = 1838.5, column = 1907.3 },
        { row = 1824.5, column = 1835.7 },
        { row = 1813.7, column = 1867.9 },
        { row = 1807.4, column = 1863.1 },
        { row = 1829.5, column = 1839.5 },
        { row = 1847.8, column = 1875.4 },
        { row = 1866.2, column = 1837.7 },
        { row = 1825.3, column = 1857.7 },
        { row = 1795.5, column = 1838.6 },
        { row = 1788.2, column = 2544.3 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1243.3, column = 27.0, angle = -140.1 },
        { row = 531.3, column = 797.3, angle = 7.5 },
        { row = 1126.7, column = 368.4, angle = -139.5 },
        { row = 620.4, column = 2037.4, angle = -179.6 },
        { row = 862.6, column = 2821.3, angle = -41.1 },
        { row = 1361.5, column = 3108.4, angle = -56.4 },
        { row = 749.1, column = 3485.8, angle = 154.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1217, column = 0, size = 128, floorTop = 1249, floorLeft = 27, floorBottom = 1293, floorRight = 71, exitRow = 1243.3, exitColumn = 27.0, exitAngle = 219.9 },
        { index = 2, row = 1356, column = 0, size = 512, floorTop = 1386, floorLeft = 0, floorBottom = 1668, floorRight = 191, exitRow = 1647.7, exitColumn = -153.9, exitAngle = 297.3 },
        { index = 3, row = 442, column = 745, size = 128, floorTop = 474, floorLeft = 775, floorBottom = 521, floorRight = 809, exitRow = 531.3, exitColumn = 797.3, exitAngle = 7.5 },
        { index = 4, row = 1049, column = 316, size = 256, floorTop = 1079, floorLeft = 348, floorBottom = 1197, floorRight = 411, exitRow = 1126.7, exitColumn = 368.4, exitAngle = 220.5 },
        { index = 5, row = 599, column = 1990, size = 128, floorTop = 630, floorLeft = 2022, floorBottom = 678, floorRight = 2053, exitRow = 620.4, exitColumn = 2037.4, exitAngle = 180.4 },
        { index = 6, row = 341, column = 2603, size = 1024, floorTop = 372, floorLeft = 2646, floorBottom = 876, floorRight = 3455, exitRow = 862.6, exitColumn = 2821.3, exitAngle = 318.9 },
        { index = 7, row = 1212, column = 3067, size = 256, floorTop = 1243, floorLeft = 3098, floorBottom = 1376, floorRight = 3286, exitRow = 1361.5, exitColumn = 3108.4, exitAngle = 303.6 },
        { index = 8, row = 721, column = 3289, size = 512, floorTop = 755, floorLeft = 3319, floorBottom = 1039, floorRight = 3504, exitRow = 749.1, exitColumn = 3485.8, exitAngle = 154.1 },
    },
}

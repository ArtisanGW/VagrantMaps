-- Made by DevTools terrain_map/export_wayfarermap.py 1433; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1433] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -10022.916015625, maxX = -8575.0, minY = -3852.083984375, maxY = -1681.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 30290,
    firstColumn = 22015,
    width = 3565,
    height = 2695,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1433_",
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
        { row = 2394.1, column = 3260.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2497.1, column = 169.1 },
        { row = 2492.3, column = 163.1 },
        { row = 2466.2, column = 117.7 },
        { row = 2374.5, column = 168.3 },
        { row = 2466.8, column = 108.8 },
        { row = 2628.8, column = 642.3 },
        { row = 1713.6, column = 1481.0 },
        { row = 1940.2, column = 1112.6 },
        { row = 285.3, column = 1789.8 },
        { row = 281.6, column = 1797.5 },
        { row = 650.1, column = 1919.9 },
        { row = 488.1, column = 1900.3 },
        { row = 686.4, column = 1907.1 },
        { row = 664.0, column = 1820.8 },
        { row = 459.7, column = 1959.9 },
        { row = 696.9, column = 1805.9 },
        { row = 748.9, column = 1906.7 },
        { row = 71.0, column = 3398.8 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 598.2, column = 1198.8, angle = 93.0 },
        { row = 946.9, column = 867.0, angle = 52.5 },
        { row = 201.8, column = 1366.2, angle = 145.5 },
        { row = 782.8, column = 1685.7, angle = 142.0 },
        { row = 409.1, column = 1982.9, angle = 27.0 },
        { row = 833.6, column = 2017.2, angle = 141.5 },
        { row = 1020.7, column = 2321.5, angle = 9.5 },
        { row = 715.0, column = 1960.2, angle = -116.0 },
        { row = 647.8, column = 2495.8, angle = 155.0 },
        { row = 1959.5, column = 2361.2, angle = -125.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 537, column = 973, size = 512, floorTop = 567, floorLeft = 1004, floorBottom = 801, floorRight = 1219, exits = { { row = 598.2, column = 1198.8, angle = 93.0 }, } },
        { index = 2, row = 660, column = 701, size = 512, floorTop = 690, floorLeft = 732, floorBottom = 982, floorRight = 968, exits = { { row = 946.9, column = 867.0, angle = 52.5 }, } },
        { index = 3, row = 144, column = 1264, size = 256, floorTop = 183, floorLeft = 1295, floorBottom = 288, floorRight = 1383, exits = { { row = 201.8, column = 1366.2, angle = 145.5 }, } },
        { index = 4, row = 735, column = 1622, size = 128, floorTop = 767, floorLeft = 1652, floorBottom = 811, floorRight = 1698, exits = { { row = 782.8, column = 1685.7, angle = 142.0 }, } },
        { index = 5, row = 343, column = 1931, size = 128, floorTop = 374, floorLeft = 1960, floorBottom = 422, floorRight = 1997, exits = { { row = 409.1, column = 1982.9, angle = 27.0 }, } },
        { index = 6, row = 789, column = 1956, size = 128, floorTop = 820, floorLeft = 1986, floorBottom = 866, floorRight = 2026, exits = { { row = 833.6, column = 2017.2, angle = 141.5 }, } },
        { index = 7, row = 954, column = 2277, size = 128, floorTop = 985, floorLeft = 2307, floorBottom = 1033, floorRight = 2338, exits = { { row = 1020.7, column = 2321.5, angle = 9.5 }, } },
        { index = 8, row = 672, column = 1914, size = 128, floorTop = 703, floorLeft = 1946, floorBottom = 745, floorRight = 1991, exits = { { row = 715.0, column = 1960.2, angle = 244.0 }, } },
        { index = 9, row = 578, column = 2355, size = 512, floorTop = 618, floorLeft = 2386, floorBottom = 930, floorRight = 2598, exits = { { row = 647.8, column = 2495.8, angle = 155.0 }, } },
        { index = 10, row = 1916, column = 2314, size = 128, floorTop = 1947, floorLeft = 2345, floorBottom = 1991, floorRight = 2390, exits = { { row = 1959.5, column = 2361.2, angle = 235.0 }, } },
    },
}

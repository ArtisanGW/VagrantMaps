-- Made by DevTools terrain_map/export_wayfarermap.py 1429; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1429] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -10254.166015625, maxX = -7939.5830078125, minY = -1935.4166259766, maxY = 1535.4166259766 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 29525,
    firstColumn = 18155,
    width = 5125,
    height = 3735,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1429_",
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
        { row = 1469.9, column = 1307.4, kind = "dungeon" },
        { row = 137.0, column = 3864.0, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1640.5, column = 2483.6 },
        { row = 1662.2, column = 2492.5 },
        { row = 136.2, column = 3093.3 },
        { row = 1276.4, column = 3804.8 },
        { row = 3262.1, column = 4029.1 },
        { row = 3257.3, column = 4023.1 },
        { row = 3231.2, column = 3977.7 },
        { row = 3139.5, column = 4028.3 },
        { row = 3231.8, column = 3968.8 },
        { row = 350.6, column = 4545.8 },
        { row = 342.3, column = 4551.1 },
        { row = 3393.8, column = 4502.3 },
        { row = 22.7, column = 4937.9 },
        { row = 16.9, column = 4925.8 },
        { row = 162.8, column = 4975.0 },
        { row = 2705.2, column = 4972.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 3503.5, column = 6.7, angle = 148.0 },
        { row = 2926.3, column = 576.8, angle = -8.8 },
        { row = 2765.2, column = 2103.1, angle = 31.5 },
        { row = 1361.4, column = 2470.4, angle = -22.8 },
        { row = 1971.8, column = 3050.4, angle = 20.7 },
        { row = 156.6, column = 3854.9, angle = 163.5 },
        { row = 217.8, column = 3811.5, angle = -16.5 },
        { row = 1049.6, column = 3721.8, angle = 109.5 },
        { row = 1254.9, column = 3722.2, angle = 65.5 },
        { row = 3658.4, column = 4124.4, angle = 20.6 },
        { row = 1363.2, column = 5058.8, angle = 93.0 },
        { row = 1711.9, column = 4727.0, angle = 52.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 2698, column = 516, size = 512, floorTop = 2731, floorLeft = 546, floorBottom = 2940, floorRight = 670, exits = { { row = 2926.3, column = 576.8, angle = 351.2 }, } },
        { index = 2, row = 2584, column = 2037, size = 256, floorTop = 2615, floorLeft = 2069, floorBottom = 2795, floorRight = 2238, exits = { { row = 2765.2, column = 2103.1, angle = 31.5 }, { row = 2746.1, column = 2084.6, angle = 282.0 }, { row = 2772.5, column = 2077.4, angle = 0.0 }, } },
        { index = 3, row = 1152, column = 2420, size = 512, floorTop = 1183, floorLeft = 2451, floorBottom = 1377, floorRight = 2598, exits = { { row = 1361.4, column = 2470.4, angle = 337.2 }, } },
        { index = 4, row = 1743, column = 2940, size = 512, floorTop = 1774, floorLeft = 2971, floorBottom = 1985, floorRight = 3082, exits = { { row = 1971.8, column = 3050.4, angle = 20.7 }, } },
        { index = 5, row = 111, column = 3770, size = 256, floorTop = 142, floorLeft = 3801, floorBottom = 231, floorRight = 3864, exits = { { row = 156.6, column = 3854.9, angle = 163.5 }, { row = 217.8, column = 3811.5, angle = 343.5 }, } },
        { index = 6, row = 1001, column = 3656, size = 128, floorTop = 1036, floorLeft = 3686, floorBottom = 1068, floorRight = 3734, exits = { { row = 1049.6, column = 3721.8, angle = 109.5 }, } },
        { index = 7, row = 1195, column = 3660, size = 128, floorTop = 1225, floorLeft = 3690, floorBottom = 1265, floorRight = 3737, exits = { { row = 1254.9, column = 3722.2, angle = 65.5 }, } },
        { index = 8, row = 3592, column = 4075, size = 128, floorTop = 3624, floorLeft = 4105, floorBottom = 3671, floorRight = 4139, exits = { { row = 3658.4, column = 4124.4, angle = 20.6 }, } },
        { index = 9, row = 1302, column = 4833, size = 512, floorTop = 1332, floorLeft = 4864, floorBottom = 1566, floorRight = 5079, exits = { { row = 1363.2, column = 5058.8, angle = 93.0 }, } },
        { index = 10, row = 1425, column = 4561, size = 512, floorTop = 1455, floorLeft = 4592, floorBottom = 1747, floorRight = 4828, exits = { { row = 1711.9, column = 4727.0, angle = 52.5 }, } },
    },
}

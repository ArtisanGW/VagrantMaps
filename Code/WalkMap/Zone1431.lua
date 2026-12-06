-- Made by DevTools terrain_map/export_wayfarermap.py 1431; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1431] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11516.666015625, maxX = -9716.666015625, minY = -1866.6666259766, maxY = 833.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31655,
    firstColumn = 19000,
    width = 4200,
    height = 3120,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1431_",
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
        { row = 2887.1, column = 1210.1 },
        { row = 1132.1, column = 3184.1 },
        { row = 1127.3, column = 3178.1 },
        { row = 1101.2, column = 3132.7 },
        { row = 1009.5, column = 3183.3 },
        { row = 1101.8, column = 3123.8 },
        { row = 2791.6, column = 3159.9 },
        { row = 1263.8, column = 3657.3 },
        { row = 575.2, column = 4127.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 635.2, column = 1258.1, angle = 31.5 },
        { row = 2281.2, column = 2526.7, angle = -127.0 },
        { row = 2633.5, column = 2342.7, angle = -53.5 },
        { row = 1528.4, column = 3279.4, angle = 20.6 },
        { row = 2113.8, column = 2847.5, angle = -170.3 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 454, column = 1192, size = 256, floorTop = 485, floorLeft = 1224, floorBottom = 665, floorRight = 1393, exits = { { row = 635.2, column = 1258.1, angle = 31.5 }, { row = 616.1, column = 1239.6, angle = 282.0 }, { row = 642.5, column = 1232.4, angle = 0.0 }, } },
        { index = 2, row = 2237, column = 2479, size = 128, floorTop = 2269, floorLeft = 2510, floorBottom = 2313, floorRight = 2554, exits = { { row = 2281.2, column = 2526.7, angle = 233.0 }, } },
        { index = 3, row = 2376, column = 2269, size = 512, floorTop = 2407, floorLeft = 2300, floorBottom = 2687, floorRight = 2675, exits = { { row = 2633.5, column = 2342.7, angle = 306.5 }, } },
        { index = 4, row = 1462, column = 3230, size = 128, floorTop = 1494, floorLeft = 3260, floorBottom = 1541, floorRight = 3294, exits = { { row = 1528.4, column = 3279.4, angle = 20.6 }, } },
        { index = 5, row = 2069, column = 2801, size = 256, floorTop = 2099, floorLeft = 2833, floorBottom = 2217, floorRight = 2896, exits = { { row = 2113.8, column = 2847.5, angle = 189.7 }, } },
    },
}

-- Made by DevTools terrain_map/export_wayfarermap.py 1437; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1437] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -4904.1665039062, maxX = -2147.9165039062, minY = -4525.0, maxY = -389.58331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 22575,
    firstColumn = 20465,
    width = 5925,
    height = 4265,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1437_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 3,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 3742.1, column = 813.4 },
        { row = 3302.3, column = 1914.6 },
        { row = 3853.2, column = 1537.9 },
        { row = 2336.2, column = 2905.3 },
        { row = 150.1, column = 3700.7 },
        { row = 260.2, column = 3367.9 },
        { row = 218.1, column = 3550.8 },
        { row = 3949.9, column = 3249.2 },
        { row = 4245.2, column = 3255.3 },
        { row = 3721.2, column = 3790.9 },
        { row = 3877.9, column = 4211.9 },
        { row = 3744.2, column = 4864.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 4239.0, column = 98.9, angle = -134.2 },
        { row = 3953.0, column = 298.5, angle = 67.3 },
        { row = 3430.3, column = 1003.8, angle = -137.8 },
        { row = 4172.7, column = 1781.0, angle = 3.3 },
        { row = 356.1, column = 2001.9, angle = 3.4 },
        { row = 381.8, column = 2570.3, angle = -48.1 },
        { row = 2182.6, column = 2381.5, angle = -136.6 },
        { row = 2573.9, column = 3099.1, angle = 73.0 },
        { row = 233.3, column = 4007.2, angle = 177.0 },
        { row = 1644.2, column = 3921.1, angle = 5.7 },
        { row = 2984.6, column = 3730.1, angle = -146.5 },
        { row = 3746.2, column = 3587.0, angle = -179.9 },
        { row = 3958.8, column = 3246.5, angle = -137.6 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["3_3"] = true,
        ["3_5"] = true,
        ["4_5"] = true,
    },
}

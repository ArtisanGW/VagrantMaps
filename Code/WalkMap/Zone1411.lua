-- Made by DevTools terrain_map/export_wayfarermap.py 1411; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1411] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1716.6666259766, maxX = 1808.3332519531, minY = -7249.9995117188, maxY = -1962.4998779297 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 17830,
    firstColumn = 22350,
    width = 7305,
    height = 5190,
    tileSize = 1024,
    tileRows = 6,
    tileColumns = 8,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1411_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["1_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["4_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["4_6"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
        ["1_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["2_3"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 3680.0, column = 585.0, kind = "dungeon" },
        { row = 469.9, column = 3438.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 3367.3, column = 1144.8 },
        { row = 3361.8, column = 1143.6 },
        { row = 3356.0, column = 1144.4 },
        { row = 3350.3, column = 1145.3 },
        { row = 636.6, column = 1962.1 },
        { row = 622.5, column = 1941.9 },
        { row = 622.5, column = 1917.3 },
        { row = 793.5, column = 1532.0 },
        { row = 804.9, column = 1571.4 },
        { row = 17.2, column = 2132.1 },
        { row = 615.7, column = 1992.7 },
        { row = 634.9, column = 2004.9 },
        { row = 646.6, column = 1991.2 },
        { row = 686.8, column = 2066.9 },
        { row = 686.2, column = 2123.2 },
        { row = 674.8, column = 2175.0 },
        { row = 632.7, column = 2196.6 },
        { row = 621.1, column = 2241.4 },
        { row = 597.5, column = 2252.2 },
        { row = 1192.5, column = 3529.0 },
        { row = 1914.2, column = 3988.4 },
        { row = 4136.8, column = 4760.2 },
        { row = 4147.8, column = 4771.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 3764.4, column = 644.3, angle = -16.0 },
        { row = 518.8, column = 1345.6, angle = -53.3 },
        { row = 2267.0, column = 774.9, angle = -88.2 },
        { row = 810.8, column = 1512.6, angle = -176.8 },
        { row = 3374.1, column = 1925.8, angle = 6.1 },
        { row = 2816.9, column = 2010.5, angle = 176.6 },
        { row = 1023.4, column = 2383.3, angle = 79.1 },
        { row = 2812.6, column = 3375.0, angle = 64.5 },
        { row = 3374.1, column = 3162.1, angle = 82.1 },
        { row = 845.6, column = 3954.3, angle = 103.0 },
        { row = 1648.9, column = 3844.4, angle = 27.1 },
        { row = 1638.3, column = 3776.2, angle = -101.6 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_3"] = true,
        ["2_3"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
}

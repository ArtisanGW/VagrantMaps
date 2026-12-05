-- Made by DevTools terrain_map/export_wayfarermap.py 1438; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1438] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 8437.5, maxX = 11831.25, minY = -1277.0832519531, maxY = 3814.5832519531 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 5800,
    firstColumn = 15420,
    width = 7070,
    height = 5030,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1438_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["0_1"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["0_5"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
        ["0_3"] = { 0.0, 0.0, 0.0, 0.0 },
        ["1_3"] = { 0.0, 0.0, 0.0, 0.0 },
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2842.2, column = 3191.4, angle = 136.5 },
        { row = 2325.8, column = 3622.9, angle = -172.0 },
        { row = 2603.8, column = 3818.5, angle = 18.5 },
        { row = 2582.5, column = 3307.9, angle = 14.0 },
        { row = 3534.8, column = 3750.4, angle = -113.5 },
        { row = 1758.6, column = 3951.1, angle = 10.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 2765, column = 3059, size = 512, floorTop = 2795, floorLeft = 3091, floorBottom = 3039, floorRight = 3313, exits = { { row = 2842.2, column = 3191.4, angle = 136.5 }, } },
        { index = 2, row = 2282, column = 3575, size = 128, floorTop = 2314, floorLeft = 3604, floorBottom = 2360, floorRight = 3636, exits = { { row = 2325.8, column = 3622.9, angle = 188.0 }, } },
        { index = 3, row = 2416, column = 3564, size = 512, floorTop = 2446, floorLeft = 3594, floorBottom = 2627, floorRight = 3841, exits = { { row = 2603.8, column = 3818.5, angle = 18.5 }, } },
        { index = 4, row = 2516, column = 3261, size = 128, floorTop = 2548, floorLeft = 3292, floorBottom = 2595, floorRight = 3322, exits = { { row = 2582.5, column = 3307.9, angle = 14.0 }, } },
        { index = 5, row = 3492, column = 3704, size = 128, floorTop = 3523, floorLeft = 3734, floorBottom = 3563, floorRight = 3780, exits = { { row = 3534.8, column = 3750.4, angle = 246.5 }, } },
        { index = 6, row = 1447, column = 3834, size = 512, floorTop = 1477, floorLeft = 3865, floorBottom = 1774, floorRight = 4049, exits = { { row = 1758.6, column = 3951.1, angle = 10.0 }, } },
    },
}

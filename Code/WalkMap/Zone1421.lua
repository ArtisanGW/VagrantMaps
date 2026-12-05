-- Made by DevTools terrain_map/export_wayfarermap.py 1421; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1421] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -1133.3332519531, maxX = 1666.6666259766, minY = -750.0, maxY = 3449.9997558594 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 18000,
    firstColumn = 15860,
    width = 6000,
    height = 4320,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1421_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_1"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["3_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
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
        { row = 2757.2, column = 2734.1, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 33.0, column = 1979.2 },
        { row = 433.6, column = 2618.5 },
        { row = 330.4, column = 3011.2 },
        { row = 3351.1, column = 2750.7 },
        { row = 3354.4, column = 2784.9 },
        { row = 4121.3, column = 3163.7 },
        { row = 4253.0, column = 2890.3 },
        { row = 230.1, column = 4343.9 },
        { row = 229.8, column = 4325.3 },
        { row = 4060.4, column = 4001.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 30.8, column = 2395.0, angle = 90.8 },
        { row = 898.3, column = 2262.7, angle = 9.3 },
        { row = 2016.5, column = 3370.0, angle = -46.0 },
        { row = 2874.0, column = 3488.1, angle = 80.6 },
        { row = 3898.9, column = 3373.5, angle = -52.4 },
        { row = 3504.0, column = 4374.3, angle = -50.6 },
        { row = 2206.5, column = 4938.7, angle = -1.1 },
        { row = 2466.9, column = 4990.5, angle = 53.4 },
        { row = 2813.3, column = 5110.2, angle = 50.9 },
        { row = 1997.7, column = 5834.3, angle = -29.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
}

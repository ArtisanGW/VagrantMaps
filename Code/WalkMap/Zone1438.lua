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
        { row = 2841.9, column = 3192.8, angle = -177.7 },
        { row = 2302.8, column = 3625.1, angle = 174.8 },
        { row = 2568.8, column = 3823.8, angle = 76.5 },
        { row = 2605.6, column = 3308.1, angle = 0.8 },
        { row = 3521.0, column = 3732.0, angle = -126.7 },
        { row = 1777.3, column = 3956.1, angle = -0.4 },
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
}

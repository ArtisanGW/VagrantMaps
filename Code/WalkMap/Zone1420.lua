-- Made by DevTools terrain_map/export_wayfarermap.py 1420; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1420] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 824.99993896484, maxX = 3837.4997558594, minY = -1485.4166259766, maxY = 3033.3332519531 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 15395,
    firstColumn = 16360,
    width = 6380,
    height = 4575,
    tileSize = 1024,
    tileRows = 5,
    tileColumns = 7,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1420_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["0_1"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["0_2"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["0_3"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 1614.1, column = 5093.5, kind = "dungeon" },
        { row = 1614.3, column = 5093.5, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2469.0, column = 1223.8 },
        { row = 2414.6, column = 1228.7 },
        { row = 2376.8, column = 1334.6 },
        { row = 2638.0, column = 1479.2 },
        { row = 3038.6, column = 2118.5 },
        { row = 2935.4, column = 2511.2 },
        { row = 2835.1, column = 3843.9 },
        { row = 2834.8, column = 3825.3 },
        { row = 2048.3, column = 5202.7 },
        { row = 1623.1, column = 5911.2 },
        { row = 1579.0, column = 5882.6 },
        { row = 1535.5, column = 5900.0 },
        { row = 1548.2, column = 5986.3 },
        { row = 1636.0, column = 6021.9 },
        { row = 1727.5, column = 5922.0 },
        { row = 1523.9, column = 5938.9 },
        { row = 3930.0, column = 5834.9 },
        { row = 1744.7, column = 6049.9 },
        { row = 1807.0, column = 6099.0 },
        { row = 1784.0, column = 6119.5 },
        { row = 2322.8, column = 6358.4 },
        { row = 2456.4, column = 6249.6 },
        { row = 3796.1, column = 6273.3 },
        { row = 3791.5, column = 6295.8 },
        { row = 3756.4, column = 6259.7 },
        { row = 3746.7, column = 6279.5 },
        { row = 3866.5, column = 6309.7 },
        { row = 3874.8, column = 6282.2 },
        { row = 3828.8, column = 6275.3 },
        { row = 3824.9, column = 6295.4 },
        { row = 3903.8, column = 6265.4 },
        { row = 3882.1, column = 6343.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2629.0, column = 1927.7, angle = 101.2 },
        { row = 3534.6, column = 1774.2, angle = 19.7 },
        { row = 1450.7, column = 5985.0, angle = 0.7 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_6"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["1_6"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
        ["2_5"] = true,
        ["3_1"] = true,
        ["3_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 2541, column = 1693, size = 512, floorTop = 2571, floorLeft = 1725, floorBottom = 2687, floorRight = 1941, exits = { { row = 2629.0, column = 1927.7, angle = 101.2 }, } },
        { index = 2, row = 3305, column = 1666, size = 512, floorTop = 3337, floorLeft = 1697, floorBottom = 3548, floorRight = 1809, exits = { { row = 3534.6, column = 1774.2, angle = 19.7 }, } },
        { index = 3, row = 4387, column = 5276, size = 256, floorTop = 4419, floorLeft = 5341, floorBottom = 4571, floorRight = 5434, exits = { { row = 4595.3, column = 5333.4, angle = 329.0 }, } },
        { index = 4, row = 1311, column = 5912, size = 256, floorTop = 1341, floorLeft = 5943, floorBottom = 1464, floorRight = 5998, exits = { { row = 1450.7, column = 5985.0, angle = 0.7 }, } },
    },
}

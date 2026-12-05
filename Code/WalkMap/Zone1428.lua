-- Made by DevTools terrain_map/export_wayfarermap.py 1428; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1428] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -8983.3330078125, maxX = -7031.2495117188, minY = -3195.8332519531, maxY = -266.66665649414 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 28435,
    firstColumn = 20315,
    width = 4475,
    height = 3305,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1428_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 3,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 1224.0, column = 1705.0, kind = "dungeon" },
        { row = 781.0, column = 1121.0, kind = "dungeon" },
        { row = 1057.7, column = 1409.0, kind = "raid" },
        { row = 1227.0, column = 1704.0, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2730.5, column = 323.6 },
        { row = 2752.2, column = 332.5 },
        { row = 1226.2, column = 933.3 },
        { row = 2366.4, column = 1644.8 },
        { row = 1043.5, column = 2713.8 },
        { row = 1440.6, column = 2385.8 },
        { row = 1432.3, column = 2391.1 },
        { row = 212.2, column = 2889.3 },
        { row = 209.3, column = 2894.8 },
        { row = 209.2, column = 2899.7 },
        { row = 735.8, column = 2951.8 },
        { row = 1584.0, column = 3319.6 },
        { row = 1112.7, column = 2777.9 },
        { row = 1106.9, column = 2765.8 },
        { row = 1252.8, column = 2815.0 },
        { row = 1064.5, column = 2736.9 },
        { row = 1418.3, column = 3961.0 },
        { row = 1411.1, column = 3963.5 },
        { row = 2140.3, column = 3489.8 },
        { row = 2136.6, column = 3497.5 },
        { row = 2505.1, column = 3619.9 },
        { row = 2343.1, column = 3600.3 },
        { row = 2541.4, column = 3607.1 },
        { row = 2519.0, column = 3520.8 },
        { row = 2314.7, column = 3659.9 },
        { row = 2551.9, column = 3505.9 },
        { row = 2603.9, column = 3606.7 },
        { row = 1686.4, column = 4111.9 },
        { row = 1672.7, column = 4127.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 783.0, column = 1119.5, angle = 99.1 },
        { row = 2420.5, column = 323.1, angle = -29.4 },
        { row = 3030.6, column = 878.3, angle = 10.3 },
        { row = 12.6, column = 1143.6, angle = 106.2 },
        { row = 313.5, column = 1657.0, angle = -13.7 },
        { row = 314.7, column = 1520.0, angle = 55.2 },
        { row = 1226.6, column = 1706.4, angle = 144.4 },
        { row = 2137.1, column = 1584.7, angle = 96.4 },
        { row = 2359.1, column = 1580.4, angle = 52.4 },
        { row = 794.3, column = 2507.3, angle = -161.1 },
        { row = 2438.8, column = 2866.5, angle = 151.0 },
        { row = 2821.0, column = 2584.9, angle = 11.1 },
        { row = 1029.4, column = 2780.9, angle = -33.6 },
        { row = 1407.2, column = 3342.4, angle = -175.5 },
        { row = 2061.8, column = 3072.4, angle = 136.8 },
        { row = 2623.4, column = 3403.7, angle = 128.8 },
        { row = 1229.0, column = 3788.5, angle = -79.1 },
        { row = 2286.6, column = 3688.3, angle = 13.8 },
        { row = 2672.5, column = 3730.4, angle = 142.2 },
        { row = 2898.7, column = 4019.9, angle = -3.6 },
        { row = 2555.3, column = 3642.4, angle = -129.2 },
        { row = 2479.4, column = 4200.3, angle = 174.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_3"] = true,
    },
}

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
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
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
        { row = 2893.3, column = 581.6, angle = -15.4 },
        { row = 2755.3, column = 2092.8, angle = -58.2 },
        { row = 1330.5, column = 2483.1, angle = -29.4 },
        { row = 1940.6, column = 3038.3, angle = 10.3 },
        { row = 136.6, column = 3866.4, angle = 144.4 },
        { row = 1047.1, column = 3744.7, angle = 96.4 },
        { row = 1269.1, column = 3740.4, angle = 52.4 },
        { row = 3681.3, column = 4127.3, angle = 7.5 },
        { row = 1348.8, column = 5026.5, angle = 151.0 },
        { row = 1731.0, column = 4744.9, angle = 11.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_3"] = true,
        ["1_4"] = true,
        ["2_3"] = true,
        ["2_4"] = true,
    },
}

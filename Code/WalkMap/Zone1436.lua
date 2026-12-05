-- Made by DevTools terrain_map/export_wayfarermap.py 1436; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1436] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11733.333007812, maxX = -9400.0, minY = -483.33331298828, maxY = 3016.6665039062 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31280,
    firstColumn = 16380,
    width = 5160,
    height = 3760,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 6,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1436_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
        ["0_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["1_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
        ["2_0"] = { 0.5137, 0.6941, 0.7059, 1.0 },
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
        { row = 2830.0, column = 2188.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1865.5, column = 1749.1 },
        { row = 2395.9, column = 1849.6 },
        { row = 2501.4, column = 1798.8 },
        { row = 3307.4, column = 2508.9 },
        { row = 3262.1, column = 3830.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1766.8, column = 1751.3, angle = 163.6 },
        { row = 2518.5, column = 2266.1, angle = 165.0 },
        { row = 2833.0, column = 2189.2, angle = -109.4 },
        { row = 1138.3, column = 2356.6, angle = -15.4 },
        { row = 1000.3, column = 3867.8, angle = -58.2 },
        { row = 185.6, column = 4813.3, angle = 10.3 },
        { row = 2638.3, column = 5132.0, angle = -140.1 },
        { row = 3042.7, column = 4951.1, angle = -62.7 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
}

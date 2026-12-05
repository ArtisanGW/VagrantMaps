-- Made by DevTools terrain_map/export_wayfarermap.py 1427; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1427] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -7587.4995117188, maxX = -6100.0, minY = -2554.1665039062, maxY = -322.91665649414 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 27320,
    firstColumn = 20385,
    width = 3635,
    height = 2745,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1427_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The free map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 2,
    outlineTileColumns = 2,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 2339.0, column = 1635.0, kind = "dungeon" },
        { row = 1896.0, column = 1051.0, kind = "dungeon" },
        { row = 2172.7, column = 1339.0, kind = "raid" },
        { row = 2342.0, column = 1634.0, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2341.2, column = 863.3 },
        { row = 888.5, column = 1419.1 },
        { row = 2158.5, column = 2643.8 },
        { row = 2555.6, column = 2315.8 },
        { row = 2547.3, column = 2321.1 },
        { row = 1327.2, column = 2819.3 },
        { row = 1324.3, column = 2824.8 },
        { row = 1324.2, column = 2829.7 },
        { row = 1850.8, column = 2881.8 },
        { row = 2699.0, column = 3249.6 },
        { row = 2227.7, column = 2707.9 },
        { row = 2221.9, column = 2695.8 },
        { row = 2367.8, column = 2745.0 },
        { row = 2179.5, column = 2666.9 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1898.0, column = 1049.5, angle = 99.1 },
        { row = 1428.5, column = 1587.0, angle = -13.7 },
        { row = 1127.6, column = 1073.6, angle = 106.2 },
        { row = 43.2, column = 2111.2, angle = -15.7 },
        { row = 1429.7, column = 1450.0, angle = 55.2 },
        { row = 2341.6, column = 1636.4, angle = 144.4 },
        { row = 1909.3, column = 2437.3, angle = -161.1 },
        { row = 934.2, column = 3033.0, angle = -68.2 },
        { row = 2144.4, column = 2710.9, angle = -33.6 },
        { row = 2522.2, column = 3272.4, angle = -175.5 },
        { row = 426.0, column = 3608.7, angle = -160.0 },
        { row = 490.3, column = 3577.9, angle = 44.6 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
    },
}

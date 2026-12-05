-- Made by DevTools terrain_map/export_wayfarermap.py 1433; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1433] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -10022.916015625, maxX = -8575.0, minY = -3852.083984375, maxY = -1681.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 30290,
    firstColumn = 22015,
    width = 3565,
    height = 2695,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1433_",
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
        { row = 2394.1, column = 3260.2, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2497.1, column = 169.1 },
        { row = 2492.3, column = 163.1 },
        { row = 2466.2, column = 117.7 },
        { row = 2374.5, column = 168.3 },
        { row = 2466.8, column = 108.8 },
        { row = 2628.8, column = 642.3 },
        { row = 1713.6, column = 1481.0 },
        { row = 1940.2, column = 1112.6 },
        { row = 285.3, column = 1789.8 },
        { row = 281.6, column = 1797.5 },
        { row = 650.1, column = 1919.9 },
        { row = 488.1, column = 1900.3 },
        { row = 686.4, column = 1907.1 },
        { row = 664.0, column = 1820.8 },
        { row = 459.7, column = 1959.9 },
        { row = 696.9, column = 1805.9 },
        { row = 748.9, column = 1906.7 },
        { row = 71.0, column = 3398.8 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 583.8, column = 1166.5, angle = 151.0 },
        { row = 966.0, column = 884.9, angle = 11.1 },
        { row = 206.8, column = 1372.4, angle = 136.8 },
        { row = 768.4, column = 1703.7, angle = 128.8 },
        { row = 431.6, column = 1988.3, angle = 13.8 },
        { row = 817.5, column = 2030.4, angle = 142.2 },
        { row = 1043.7, column = 2319.9, angle = -3.6 },
        { row = 700.3, column = 1942.4, angle = -129.2 },
        { row = 624.4, column = 2500.3, angle = 174.0 },
        { row = 1942.2, column = 2345.9, angle = -138.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["1_0"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
}

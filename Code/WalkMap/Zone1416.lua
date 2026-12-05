-- Made by DevTools terrain_map/export_wayfarermap.py 1416; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1416] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -366.66665649414, maxX = 1500.0, minY = -2016.6666259766, maxY = 783.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 18200,
    firstColumn = 19060,
    width = 4320,
    height = 3200,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1416_",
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 30.1, column = 1143.9 },
        { row = 29.8, column = 1125.3 },
        { row = 1125.0, column = 3134.9 },
        { row = 1894.8, column = 3165.5 },
        { row = 1891.1, column = 3216.5 },
        { row = 1940.1, column = 3241.8 },
        { row = 1962.3, column = 3235.4 },
        { row = 1974.1, column = 3215.9 },
        { row = 1906.1, column = 3194.3 },
        { row = 991.1, column = 3573.3 },
        { row = 986.5, column = 3595.8 },
        { row = 951.4, column = 3559.7 },
        { row = 941.7, column = 3579.5 },
        { row = 1061.5, column = 3609.7 },
        { row = 1069.8, column = 3582.2 },
        { row = 1023.8, column = 3575.3 },
        { row = 1019.9, column = 3595.4 },
        { row = 1098.8, column = 3565.4 },
        { row = 1077.1, column = 3643.1 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1816.5, column = 170.0, angle = -46.0 },
        { row = 2674.0, column = 288.1, angle = 80.6 },
        { row = 2006.5, column = 1738.7, angle = -1.1 },
        { row = 2266.9, column = 1790.5, angle = 53.4 },
        { row = 2613.3, column = 1910.2, angle = 50.9 },
        { row = 1797.7, column = 2634.3, angle = -29.1 },
        { row = 2294.6, column = 3123.9, angle = -56.1 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
    },
}

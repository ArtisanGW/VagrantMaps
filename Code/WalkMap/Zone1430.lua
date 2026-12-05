-- Made by DevTools terrain_map/export_wayfarermap.py 1430; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1430] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11533.333007812, maxX = -9866.666015625, minY = -3333.3332519531, maxY = -833.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31835,
    firstColumn = 20995,
    width = 3960,
    height = 2960,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1430_",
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
        { row = 2944.3, column = 954.5, kind = "raid" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 952.1, column = 1189.1 },
        { row = 947.3, column = 1183.1 },
        { row = 921.2, column = 1137.7 },
        { row = 829.5, column = 1188.3 },
        { row = 921.8, column = 1128.8 },
        { row = 2611.6, column = 1164.9 },
        { row = 1083.8, column = 1662.3 },
        { row = 168.6, column = 2501.0 },
        { row = 395.2, column = 2132.6 },
        { row = 2634.7, column = 2323.7 },
        { row = 2678.5, column = 2397.3 },
        { row = 2664.5, column = 2325.7 },
        { row = 2653.7, column = 2357.9 },
        { row = 2647.4, column = 2353.1 },
        { row = 2669.5, column = 2329.5 },
        { row = 2687.8, column = 2365.4 },
        { row = 2706.2, column = 2327.7 },
        { row = 2665.3, column = 2347.7 },
        { row = 2635.5, column = 2328.6 },
        { row = 2628.2, column = 3034.3 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 2083.3, column = 517.0, angle = -140.1 },
        { row = 2487.7, column = 336.1, angle = -62.7 },
        { row = 1371.3, column = 1287.3, angle = 7.5 },
        { row = 1966.7, column = 858.4, angle = -139.5 },
        { row = 1460.4, column = 2527.4, angle = -179.6 },
        { row = 1702.6, column = 3311.3, angle = -41.1 },
        { row = 397.2, column = 3365.9, angle = -138.1 },
        { row = 2201.5, column = 3598.4, angle = -56.4 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
    },
}

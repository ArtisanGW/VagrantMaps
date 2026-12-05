-- Made by DevTools terrain_map/export_wayfarermap.py 1432; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1432] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -6327.0830078125, maxX = -4487.5, minY = -4752.0830078125, maxY = -1993.7498779297 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 25385,
    firstColumn = 22390,
    width = 4270,
    height = 3165,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1432_",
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
        { row = 2362.0, column = 1605.0, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1139.9, column = 1324.2 },
        { row = 1435.2, column = 1330.3 },
        { row = 911.2, column = 1865.9 },
        { row = 1067.9, column = 2286.9 },
        { row = 934.2, column = 2939.4 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1978.2, column = 106.2, angle = -15.7 },
        { row = 1508.9, column = 1121.1, angle = 25.2 },
        { row = 2869.2, column = 1028.0, angle = -68.2 },
        { row = 228.7, column = 1698.0, angle = -141.1 },
        { row = 174.6, column = 1805.1, angle = -146.5 },
        { row = 936.2, column = 1662.0, angle = -179.9 },
        { row = 1148.8, column = 1321.5, angle = -137.6 },
        { row = 1859.2, column = 1724.5, angle = 41.9 },
        { row = 2361.0, column = 1603.7, angle = -160.0 },
        { row = 2379.3, column = 1723.7, angle = -147.6 },
        { row = 2425.3, column = 1572.9, angle = 44.6 },
        { row = 2098.2, column = 2518.2, angle = -166.6 },
        { row = 1616.1, column = 3100.6, angle = -109.6 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_2"] = true,
        ["0_3"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
        ["2_3"] = true,
    },
}

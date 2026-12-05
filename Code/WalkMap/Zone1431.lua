-- Made by DevTools terrain_map/export_wayfarermap.py 1431; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1431] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -11516.666015625, maxX = -9716.666015625, minY = -1866.6666259766, maxY = 833.33331298828 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 31655,
    firstColumn = 19000,
    width = 4200,
    height = 3120,
    tileSize = 1024,
    tileRows = 4,
    tileColumns = 5,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1431_",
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
        { row = 2887.1, column = 1210.1 },
        { row = 1132.1, column = 3184.1 },
        { row = 1127.3, column = 3178.1 },
        { row = 1101.2, column = 3132.7 },
        { row = 1009.5, column = 3183.3 },
        { row = 1101.8, column = 3123.8 },
        { row = 2791.6, column = 3159.9 },
        { row = 1263.8, column = 3657.3 },
        { row = 575.2, column = 4127.6 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 625.3, column = 1247.8, angle = -58.2 },
        { row = 2263.3, column = 2512.0, angle = -140.1 },
        { row = 2667.7, column = 2331.1, angle = -62.7 },
        { row = 1551.3, column = 3282.3, angle = 7.5 },
        { row = 2146.7, column = 2853.4, angle = -139.5 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_1"] = true,
        ["1_2"] = true,
        ["1_3"] = true,
        ["2_1"] = true,
        ["2_2"] = true,
    },
}

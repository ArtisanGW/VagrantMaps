-- Made by DevTools terrain_map/export_wayfarermap.py 2521; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[2521] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 1247.9169921875, maxX = 4956.25, minY = -1331.25, maxY = 4231.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 14050,
    firstColumn = 14920,
    width = 7635,
    height = 5410,
    tileSize = 1024,
    tileRows = 6,
    tileColumns = 8,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone2521_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 3,
    outlineTileColumns = 4,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 2011.8, column = 2981.3 },
        { row = 3811.8, column = 3398.8 },
        { row = 2920.5, column = 3779.8 },
        { row = 2768.4, column = 4354.3 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1692.7, column = 3022.4, angle = 39.5 },
        { row = 2090.0, column = 3758.8, angle = -44.5 },
        { row = 3525.9, column = 3911.5, angle = 11.0 },
        { row = 3401.8, column = 4097.3, angle = -116.0 },
        { row = 2082.0, column = 4738.8, angle = -17.0 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["1_2"] = true,
        ["1_4"] = true,
        ["1_5"] = true,
        ["2_2"] = true,
        ["2_5"] = true,
        ["3_2"] = true,
        ["3_3"] = true,
        ["4_3"] = true,
        ["4_4"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1439, column = 2775, size = 512, floorTop = 1471, floorLeft = 2806, floorBottom = 1716, floorRight = 3046, exits = { { row = 1692.7, column = 3022.4, angle = 39.5 }, } },
        { index = 2, row = 1910, column = 3714, size = 256, floorTop = 1939, floorLeft = 3746, floorBottom = 2105, floorRight = 3885, exits = { { row = 2090.0, column = 3758.8, angle = 315.5 }, } },
        { index = 3, row = 3277, column = 3751, size = 512, floorTop = 3353, floorLeft = 3781, floorBottom = 3537, floorRight = 4046, exits = { { row = 3525.9, column = 3911.5, angle = 11.0 }, } },
        { index = 4, row = 3359, column = 4051, size = 128, floorTop = 3389, floorLeft = 4082, floorBottom = 3432, floorRight = 4128, exits = { { row = 3401.8, column = 4097.3, angle = 244.0 }, } },
        { index = 5, row = 1783, column = 4686, size = 512, floorTop = 1813, floorLeft = 4716, floorBottom = 2095, floorRight = 4906, exits = { { row = 2082.0, column = 4738.8, angle = 343.0 }, } },
    },
}

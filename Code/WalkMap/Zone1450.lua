-- Made by DevTools terrain_map/export_wayfarermap.py 1450; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1450] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = 6952.0830078125, maxX = 8491.666015625, minY = -3689.5832519531, maxY = -1381.25 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 9810,
    firstColumn = 21655,
    width = 3730,
    height = 2805,
    tileSize = 1024,
    tileRows = 3,
    tileColumns = 4,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1450_",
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
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
        { row = 1667.4, column = 677.2 },
        { row = 1749.2, column = 739.3 },
        { row = 1717.8, column = 720.7 },
        { row = 1807.6, column = 723.1 },
        { row = 1851.6, column = 669.6 },
        { row = 1886.8, column = 649.6 },
        { row = 1883.7, column = 685.6 },
        { row = 1863.8, column = 721.2 },
        { row = 1780.9, column = 819.5 },
        { row = 1770.8, column = 814.6 },
        { row = 1773.0, column = 780.8 },
        { row = 994.3, column = 3435.4 },
        { row = 972.9, column = 3437.2 },
        { row = 845.5, column = 3606.0 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1762.8, column = 826.6, angle = -46.7 },
        { row = 1620.7, column = 2467.2, angle = -135.6 },
        { row = 1517.0, column = 2454.4, angle = -3.2 },
        { row = 1447.5, column = 2381.0, angle = 12.9 },
        { row = 2095.1, column = 3486.0, angle = 154.3 },
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_1"] = true,
        ["0_2"] = true,
        ["1_1"] = true,
        ["1_2"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exit (the mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1688, column = 800, size = 128, floorTop = 1719, floorLeft = 832, floorBottom = 1762, floorRight = 875, exitRow = 1762.8, exitColumn = 826.6, exitAngle = 313.3 },
        { index = 2, row = 1575, column = 2426, size = 256, floorTop = 1605, floorLeft = 2456, floorBottom = 1745, floorRight = 2591, exitRow = 1620.7, exitColumn = 2467.2, exitAngle = 224.4 },
        { index = 3, row = 1288, column = 2305, size = 512, floorTop = 1319, floorLeft = 2334, floorBottom = 1562, floorRight = 2569, exitRow = 1517.0, exitColumn = 2454.4, exitAngle = 356.8 },
        { index = 4, row = 1269, column = 2264, size = 256, floorTop = 1299, floorLeft = 2295, floorBottom = 1455, floorRight = 2414, exitRow = 1447.5, exitColumn = 2381.0, exitAngle = 12.9 },
        { index = 5, row = 2015, column = 3300, size = 512, floorTop = 2045, floorLeft = 3330, floorBottom = 2275, floorRight = 3596, exitRow = 2095.1, exitColumn = 3486.0, exitAngle = 154.3 },
    },
}

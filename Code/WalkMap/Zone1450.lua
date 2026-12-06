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
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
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
        { row = 845.5, column = 3606.0 },
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
        { row = 1747.0, column = 843.5, angle = -33.5 },
        { row = 1621.9, column = 2467.8, angle = -120.0 },
        { row = 1516.9, column = 2455.7, angle = -49.0 },
        { row = 1446.2, column = 2381.2, angle = 28.5 },
        { row = 2094.7, column = 3484.8, angle = 108.5 },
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
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
        { index = 1, row = 1688, column = 800, size = 128, floorTop = 1719, floorLeft = 832, floorBottom = 1762, floorRight = 875, exits = { { row = 1747.0, column = 843.5, angle = 326.5 }, } },
        { index = 2, row = 1575, column = 2426, size = 256, floorTop = 1605, floorLeft = 2456, floorBottom = 1745, floorRight = 2591, exits = { { row = 1621.9, column = 2467.8, angle = 240.0 }, } },
        { index = 3, row = 1288, column = 2305, size = 512, floorTop = 1319, floorLeft = 2334, floorBottom = 1562, floorRight = 2569, exits = { { row = 1516.9, column = 2455.7, angle = 311.0 }, } },
        { index = 4, row = 1269, column = 2264, size = 256, floorTop = 1299, floorLeft = 2295, floorBottom = 1455, floorRight = 2414, exits = { { row = 1446.2, column = 2381.2, angle = 28.5 }, } },
        { index = 5, row = 2015, column = 3300, size = 512, floorTop = 2045, floorLeft = 3330, floorBottom = 2275, floorRight = 3596, exits = { { row = 2094.7, column = 3484.8, angle = 108.5 }, } },
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 1590, column = 626, size = 85.33333333333333, floorTop = 1598, floorLeft = 634, floorBottom = 1643, floorRight = 676, rooms = { }, nodes = { } },
        { index = 2, row = 1330, column = 1724, size = 42.666666666666664, floorTop = 1338, floorLeft = 1732, floorBottom = 1360, floorRight = 1756, rooms = { }, nodes = { } },
        { index = 3, row = 1959, column = 3674, size = 42.666666666666664, floorTop = 1967, floorLeft = 3682, floorBottom = 1989, floorRight = 3702, rooms = { }, nodes = { } },
    },
}

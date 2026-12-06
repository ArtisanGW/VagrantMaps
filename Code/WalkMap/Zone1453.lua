-- Made by DevTools terrain_map/export_wayfarermap.py 1453; don't edit.
local _, addon = ...
addon.walkMapZones = addon.walkMapZones or {}
addon.walkMapZones[1453] = {
    -- The zone map's world rectangle (UiMapAssignment): map position 0-1 to world yards.
    region = { minX = -9154.169921875, maxX = -7995.830078125, minY = -14.58399963379, maxY = 1722.9200439453 },
    -- The picture: one pixel per cell (a cell is cellSize yards); its top left cell on the world grid.
    cellSize = 0.8333333333333334,
    worldTop = 17066.666666666668,
    firstRow = 30010,
    firstColumn = 18350,
    width = 2205,
    height = 1510,
    tileSize = 1024,
    tileRows = 2,
    tileColumns = 3,
    tilePath = "Interface\\AddOns\\WayfarerMap\\Code\\Media\\WalkMap\\Zone1453_",
    -- Tiles of one flat color, not shipped: the addon draws the color (red, green, blue, alpha).
    flatTiles = {
    },
    -- The wireframe map's outline tiles (tilePath .. "outline_" .. key): a grid of their own, each tile
    -- outlineTileSize cells wide; the flat ones (one color) not shipped.
    outlineTileSize = 2048,
    outlineTileRows = 1,
    outlineTileColumns = 2,
    outlineFlatTiles = {
    },
    -- Dungeon and raid entrances: where their pins go, in cells from the picture's top left.
    dungeons = {
        { row = 984.9, column = 1112.4, kind = "dungeon" },
    },
    -- Campfires, bonfires, pyres and ground braziers: where their pins go, in cells from the picture's top left.
    fires = {
    },
    -- Cave mouths: where their pins go, and the way each cave opens (degrees, counter-clockwise from down).
    caves = {
    },
    -- The climb path tiles (tilePath .. "climb_" .. key), over the picture's tiles of the same key.
    climbTiles = {
        ["0_0"] = true,
        ["0_1"] = true,
    },
    -- Cave insides (tilePath .. "cave" .. index .. "_" .. look), shown while the player is in the cave: the
    -- picture's top left cell, its side in cells (a square), the cave floor's box (where the player is inside),
    -- its exits (each mouth's cell and the cave pin's angle: the addon draws cave_exit there, the pin inverted).
    caveInsides = {
    },
    -- Building insides (tilePath .. "building" .. index .. "_" .. floor .. "_" .. look; floor "ground" or a number),
    -- shown while the player is in the building: the picture's top left cell, its side in cells (a square), the
    -- floors' box (where the player is inside). With more floors: rooms (each one's floor number, floor height in
    -- world yards and floor box in cells: the floor of the highest room under the player's feet shows) and the
    -- flight masters whose distance tells the player's height (TaxiNodes ID, world x, y, z; best first).
    buildingInsides = {
        { index = 1, row = 662, column = 516, size = 85.33333333333333, floorTop = 670, floorLeft = 524, floorBottom = 701, floorRight = 573, rooms = { }, nodes = { } },
        { index = 2, row = 110, column = 1126, size = 42.666666666666664, floorTop = 118, floorLeft = 1134, floorBottom = 139, floorRight = 1155, rooms = { }, nodes = { } },
        { index = 3, row = 105, column = 1245, size = 85.33333333333333, floorTop = 113, floorLeft = 1253, floorBottom = 148, floorRight = 1294, rooms = { { floor = 1, height = 70.3, top = 116.2, left = 1253.2, bottom = 135.1, right = 1271.5 }, { floor = 1, height = 70.3, top = 125.4, left = 1262.6, bottom = 143.4, right = 1281.2 }, { floor = 1, height = 70.6, top = 115.5, left = 1268.9, bottom = 133.6, right = 1290.3 }, { floor = 2, height = 75.0, top = 125.4, left = 1261.2, bottom = 147.5, right = 1283.4 }, { floor = 2, height = 75.0, top = 113.7, left = 1270.3, bottom = 135.6, right = 1293.7 }, }, nodes = { horde = { { id = 75, x = -6554.93, y = -1100.05, z = 309.57 }, { id = 21, x = -6633.99, y = -2180.05, z = 244.14 }, { id = 70, x = -7504.03, y = -2187.54, z = 165.53 }, }, alliance = { { id = 6, x = -4821.78, y = -1155.44, z = 502.21 }, { id = 74, x = -6552.59, y = -1168.27, z = 309.31 }, { id = 8, x = -5421.91, y = -2930.01, z = 347.25 }, }, } },
        { index = 4, row = 1323, column = 1931, size = 42.666666666666664, floorTop = 1331, floorLeft = 1939, floorBottom = 1349, floorRight = 1955, rooms = { }, nodes = { } },
        { index = 5, row = 1460, column = 2109, size = 42.666666666666664, floorTop = 1468, floorLeft = 2117, floorBottom = 1488, floorRight = 2138, rooms = { }, nodes = { } },
    },
}

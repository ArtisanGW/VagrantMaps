-- Vagrant Maps, with stand-ins for the game.
-- From the repo root: tests/run_both.sh (or luajit tests/run.lua)
local harness = dofile("tests/stub.lua")
local failures = 0
local function check(condition, message)
    if condition then print("ok   " .. message) else failures = failures + 1; print("FAIL " .. message) end
end

-- Saved before the free map became the wireframe map: its choices carry over, the old keys go.
VagrantMapsDB = { freeMap = false, freeMapArrowSize = 52, freeMapIcon = 11 }
harness.load()
check(VagrantMapsDB.wireframeMap == false and VagrantMapsDB.wireframeMapArrowSize == 52
    and VagrantMapsDB.freeMap == nil and VagrantMapsDB.freeMapArrowSize == nil and VagrantMapsDB.freeMapIcon == nil,
    "settings: the free map's saved choices move to the wireframe map")
VagrantMapsDB.wireframeMapArrowSize = 40

-- Shared settings off by default, each map's own settings filled from the top level ones (the choices made
-- before maps had their own).
local mapSettings = VagrantMapsDB.maps
check(VagrantMapsDB.sharedSettings == false and mapSettings.minimap.dungeonPins == VagrantMapsDB.dungeonPins
    and mapSettings.zoneMap.iconStyle == VagrantMapsDB.iconStyle and mapSettings.wireframeMap.caveSize == VagrantMapsDB.caveSize
    and mapSettings.wireframeMap.climbPaths == nil,
    "map settings: Shared off by default, each map starts from the top level settings")
-- The tests below set the pins, icons and lines at the top level: every map uses those with Shared on.
VagrantMapsDB.sharedSettings = true

-- Walk map: off by default, nothing over the minimap.
local function minimapChildren()
    local children = {}
    for _, frame in ipairs(harness.frames) do
        if frame.parent == Minimap then children[#children + 1] = frame end
    end
    return children
end
check(VagrantMapsDB.walkMap == false and VagrantMapsDB.zoneMapZoomOut == 3, "walk map: off by default, zone map 3x")
check(#minimapChildren() == 0, "walk map: off, nothing over the minimap")

-- On, in The Barrens: the picture over the minimap, the 9x13 tiles from our folder.
harness.mapID, harness.mapPosition = 1413, { 0.5, 0.5 }
VagrantMapsDB.walkMap = true
harness.addon.RefreshWalkMap()
local walkOverlay = minimapChildren()[1]
local walkView
for _, frame in ipairs(harness.frames) do
    if frame.parent == walkOverlay and frame.textures[1] then walkView = frame end
end
local walkTiles, walkColors = 0, 0
for _, frame in ipairs(harness.frames) do
    for _, texture in ipairs(frame.textures) do
        local file = rawget(texture, "texture")
        if file and file:find("VagrantMaps_Data\\Media\\Zone1413_", 1, true) and texture.shown then
            walkTiles = walkTiles + 1
        elseif texture.shown and rawget(texture, "colorTexture") then
            walkColors = walkColors + 1
        end
    end
end
local barrensFlat = 0
for _ in pairs(harness.addon.walkMapZones[1413].flatTiles) do barrensFlat = barrensFlat + 1 end
check(walkOverlay and walkOverlay.shown and walkView and walkView.shown, "walk map: on The Barrens, shown over the minimap")
check(walkTiles + barrensFlat == 117 and walkColors >= barrensFlat,
    "walk map: 117 tiles (9x13), from the Data pack or drawn as their flat color")
harness.mapID = 9999  -- a map we have no walk picture for
walkOverlay.scripts.OnUpdate()
check(not walkView.shown, "walk map: off our zones, nothing drawn")
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()
check(walkView.shown, "walk map: back on The Barrens, drawn again")

-- A flat tile (open sea, empty backdrop) is not shipped: its color is drawn instead of a file.
local flatZone = setmetatable({ flatTiles = { ["0_0"] = { 0.2, 0.4, 0.6, 1 } } }, { __index = harness.addon.walkMapZones[1413] })
harness.addon.walkMapZones[9998] = flatZone
harness.mapID = 9998
walkOverlay.scripts.OnUpdate()
local flatColors, flatFiles = 0, 0
for _, frame in ipairs(harness.frames) do
    for _, texture in ipairs(frame.textures) do
        if texture.shown and rawget(texture, "colorTexture") and texture.colorTexture[3] == 0.6 then flatColors = flatColors + 1 end
        local file = rawget(texture, "texture")
        if texture.shown and file and file:find("VagrantMaps_Data\\Media\\Zone1413_", 1, true) then flatFiles = flatFiles + 1 end
    end
end
check(flatColors == 1 and flatFiles == 116, "walk map: a flat tile is drawn as its color, the other 116 from files")
harness.addon.walkMapZones[9998] = nil
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()

-- Dungeon pins: on by default, the painted mark centered on each entrance, a raid's bigger; off hides them.
local barrensZone = harness.addon.walkMapZones[1413]
local shippedDungeons = barrensZone.dungeons
barrensZone.dungeons = { { row = 100, column = 200, kind = "dungeon" }, { row = 50, column = 60, kind = "raid" } }
local function shownPins(parent)
    local pins = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and (parent == nil or frame == parent) and file
                and (file:find("WalkMap\\dungeon.png", 1, true) or file:find("WalkMap\\raid.png", 1, true)) then
                pins[#pins + 1] = texture
            end
        end
    end
    return pins
end
local function shownAtlas(atlas)
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            if texture.shown and rawget(texture, "atlas") == atlas then found[#found + 1] = texture end
        end
    end
    return found
end
check(VagrantMapsDB.dungeonPins == true, "dungeon pins: on by default")
walkOverlay.width = 140  -- the minimap: a cell gets a size
walkOverlay.scripts.OnUpdate()
-- Icons: Classic by default, the game's lit arch for a dungeon and the player's faction crest for a raid
-- (their marks as big as the painted ones). Painted for the tests after.
local gameDungeons, gameRaids = shownAtlas("Delves-Bountiful"), shownAtlas("HordeAssaultsMapBanner")
check(VagrantMapsDB.iconStyle == 1 and #gameDungeons == 1 and #gameRaids == 1 and #shownPins() == 0
    and math.abs(gameDungeons[1].width / gameRaids[1].width - (92 * 0.64) / (120 * 0.55)) < 1e-9,
    "icons: Classic by default, the game's arch for a dungeon, the Horde crest for a raid")
harness.faction = "Alliance"
walkOverlay.scripts.OnUpdate()
check(#shownAtlas("AllianceAssaultsMapBanner") == 1 and #shownAtlas("HordeAssaultsMapBanner") == 0,
    "icons: an Alliance player, the Alliance crest")
harness.faction = "Neutral"
walkOverlay.scripts.OnUpdate()
check(#shownAtlas("MajorFactions_MapIcons_Centaur64") == 1, "icons: a neutral player, the shield on spears")
harness.faction = "Horde"
VagrantMapsDB.iconStyle = 2
walkOverlay.scripts.OnUpdate()
check(#shownAtlas("Delves-Bountiful") == 0 and #shownAtlas("HordeAssaultsMapBanner") == 0,
    "icons: Painted, no game icons")
local pins = shownPins()
check(#pins == 2 and pins[1].texture:find("dungeon.png", 1, true) and pins[2].texture:find("raid.png", 1, true),
    "dungeon pins: a dungeon and a raid pin on the minimap")
-- Shared off: the minimap's own settings, its dungeon pins off while the shared ones are on.
VagrantMapsDB.sharedSettings = false
mapSettings.minimap.dungeonPins = false
walkOverlay.scripts.OnUpdate()
check(#shownPins() == 0 and #shownAtlas("Delves-Bountiful") == 0, "map settings: the minimap's own Dungeon pins off, none shown")
mapSettings.minimap.dungeonPins = true
walkOverlay.scripts.OnUpdate()
check(#shownAtlas("Delves-Bountiful") == 1 and #shownPins() == 0,
    "map settings: the minimap's own Icons (Classic) over the shared ones (Painted)")
VagrantMapsDB.sharedSettings = true
walkOverlay.scripts.OnUpdate()
check(math.abs(pins[2].width / pins[1].width - 120 / 92) < 1e-9, "dungeon pins: a raid pin is bigger")
check(pins[1].points[1][1] == "CENTER" and pins[1].points[1][3] == "TOPLEFT"
    and math.abs(pins[1].points[1][4] / -pins[1].points[1][5] - 2) < 1e-9, "dungeon pins: centered on the entrance")
VagrantMapsDB.dungeonPins = false
walkOverlay.scripts.OnUpdate()
check(#shownPins() == 0, "dungeon pins: off, none drawn")
VagrantMapsDB.dungeonPins = true

-- Fires: off by default; on, a fire pin per fire, under the dungeon pins, sized in yards.
local function shownFires()
    local fires = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and (file:find("WalkMap\\fire.png", 1, true)
                or file:find("WalkMap\\cooking_fire.png", 1, true) or file:find("WalkMap\\campfire.png", 1, true)) then
                fires[#fires + 1] = texture
            end
        end
    end
    return fires
end
local shippedFires = barrensZone.fires
barrensZone.fires = { { row = 300, column = 400 } }
check(VagrantMapsDB.firePins == false and #shownFires() == 0, "fires: off by default, none drawn")
VagrantMapsDB.firePins = true
walkOverlay.scripts.OnUpdate()
local fires = shownFires()
check(#fires == 1 and #shownPins() == 2, "fires: on, a fire pin beside the dungeon pins")
check(math.abs(fires[1].width / shownPins()[1].width - (32 / barrensZone.cellSize) / 92) < 1e-9,
    "fires: the pin is 32 yards wide")
VagrantMapsDB.firePins = false
walkOverlay.scripts.OnUpdate()
check(#shownFires() == 0 and #shownPins() == 2, "fires: off again, the dungeon pins stay")
barrensZone.fires = shippedFires

-- Cooking fires: on by default. Standing near one (the game says so) saves the spot once; the player's
-- own campfire shows while it burns and is not saved.
local function cookingFrame()
    for _, frame in ipairs(harness.frames) do
        if frame.events["UNIT_SPELLCAST_SUCCEEDED"] then return frame end
    end
end
local function tick(seconds)
    harness.now = harness.now + seconds
    cookingFrame().scripts.OnUpdate(cookingFrame(), seconds)
    walkOverlay.scripts.OnUpdate()
end
check(VagrantMapsDB.cookingFirePins == true and #shownFires() == 0, "cooking fires: on by default, none known yet")
harness.nearCookingFire = true
tick(1)
tick(1)
local learned = VagrantMapsDB.cookingFires and VagrantMapsDB.cookingFires[1413]
check(learned and #learned == 1 and #shownFires() == 1
    and shownFires()[1].texture:find("cooking_fire.png", 1, true), "cooking fires: standing near one, saved once and drawn")
local fireColumn, fireRow = harness.addon.PlayerCell(barrensZone, 1413)
local firePin = shownFires()[1]
check(math.abs(firePin.points[1][4] / -firePin.points[1][5] - fireColumn / fireRow) < 1e-6,
    "cooking fires: the pin where the player stood")
harness.nearCookingFire = false
local standingPosition = harness.mapPosition
harness.mapPosition = { standingPosition[1] + 0.01, standingPosition[2] }
harness.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 818)
harness.nearCookingFire = true
tick(1)
local campfirePins = 0
for _, pin in ipairs(shownFires()) do
    if pin.texture:find("campfire.png", 1, true) then campfirePins = campfirePins + 1 end
end
check(#VagrantMapsDB.cookingFires[1413] == 1 and #shownFires() == 2 and campfirePins == 1,
    "cooking fires: the player's campfire drawn, not saved as a cooking fire")
harness.nearCookingFire = false
harness.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", harness.secret(818))
tick(601)
check(#shownFires() == 1, "cooking fires: the campfire gone when it burns out; a secret spell ID ignored")
harness.mapPosition = standingPosition
VagrantMapsDB.cookingFirePins = false
walkOverlay.scripts.OnUpdate()
check(#shownFires() == 0, "cooking fires: off, none drawn")
VagrantMapsDB.cookingFirePins = true
VagrantMapsDB.cookingFires = nil
walkOverlay.scripts.OnUpdate()

-- Caves: always drawn, turned the way the cave opens, 35 yards wide at the Cave size default (100%).
local function shownCaves()
    local caves = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("WalkMap\\cave.png", 1, true) then caves[#caves + 1] = texture end
        end
    end
    return caves
end
local shippedCaves = barrensZone.caves
barrensZone.caves = { { row = 200, column = 300, angle = 90 } }
walkOverlay.scripts.OnUpdate()
local caves = shownCaves()
check(VagrantMapsDB.caveSize == 1 and #caves == 1 and #shownPins() == 2, "caves: a cave pin beside the dungeon pins")
check(math.abs(caves[1].rotation - math.pi / 2) < 1e-9, "caves: turned the way the cave opens")
check(math.abs(caves[1].width / shownPins()[1].width - (35 / barrensZone.cellSize) / 92) < 1e-9,
    "caves: 35 yards wide at 100%")
check(shownPins()[1].rotation == 0, "caves: a dungeon pin reusing a texture is not turned")
VagrantMapsDB.caveSize = 2
walkOverlay.scripts.OnUpdate()
check(math.abs(shownCaves()[1].width / shownPins()[1].width - (70 / barrensZone.cellSize) / 92) < 1e-9,
    "caves: the Cave size slider at 200% doubles them")
VagrantMapsDB.caveSize = 1
VagrantMapsDB.iconStyle = 1
walkOverlay.scripts.OnUpdate()
local gameCaves = shownAtlas("CaveUnderground-Up")
check(#shownCaves() == 0 and #gameCaves == 1 and gameCaves[1].rotation == 0
    and math.abs(gameCaves[1].width / shownAtlas("HordeAssaultsMapBanner")[1].width
        - (35 * 1.3 / barrensZone.cellSize) / (120 * 0.55)) < 1e-9,
    "icons: Classic, the game's cave icon, upright, 1.3x the painted picture")
VagrantMapsDB.iconStyle = 2
barrensZone.caves = shippedCaves
walkOverlay.scripts.OnUpdate()

-- Cave insides: nothing until the player is indoors over a cave's floor; then the minimap fades to the
-- in-cave view (the outdoor picture fades out), and leaving fades it back.
local function shownCaveInsides(look)
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("VagrantMaps_Caves\\Media\\Zone1413_cave7_" .. look, 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
local playerColumn, playerRow = harness.addon.PlayerCell(barrensZone, 1413)
local shippedCaveInsides = barrensZone.caveInsides
barrensZone.caveInsides = { { index = 7, row = playerRow - 50, column = playerColumn - 60, size = 256,
    floorTop = playerRow - 20, floorLeft = playerColumn - 20, floorBottom = playerRow + 20, floorRight = playerColumn + 20,
    exits = { { row = playerRow + 18, column = playerColumn, angle = 90 },
        { row = playerRow - 18, column = playerColumn, angle = 270 } } } }
local function shownCaveExits()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("WalkMap\\cave_exit.png", 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
local function firstTile()
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("VagrantMaps_Data\\Media\\Zone1413_%d") then return texture end
        end
    end
end
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
check(#shownCaveInsides("rock") == 0 and firstTile().alpha == 1 and #shownCaveExits() == 0,
    "cave insides: outdoors over a cave, nothing drawn")
harness.indoors = true
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
local caveView = shownCaveInsides("rock")[1]
check(caveView and caveView.alpha == 0 and math.abs(firstTile().alpha - 0.5) < 1e-9,
    "cave insides: indoors, first the outdoor picture fades to the cave's rock")
walkOverlay.scripts.OnUpdate(walkOverlay, 0.2)
check(math.abs(caveView.alpha - 0.5) < 1e-9 and firstTile().alpha == 0,
    "cave insides: then the in-cave view fades in from the rock")
local function shownCavePin()
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and texture.isCave and file and file:find("WalkMap\\cave.png", 1, true) then return texture end
        end
    end
end
local midFadeExit, midFadeCavePin = shownCaveExits()[1], shownCavePin()
check(midFadeCavePin and math.abs(midFadeExit.alpha - 0.75) < 1e-9 and math.abs(midFadeCavePin.alpha - (1 - 0.75 ^ 3)) < 1e-9
    and math.abs(midFadeCavePin.width - midFadeExit.width) < 1e-9,
    "cave insides: the cave pins turn into the exit pins over them, the same size, no dip")
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(caveView.alpha == 1 and firstTile().alpha == 0
    and math.abs(caveView.width / firstTile().width - 256 / barrensZone.tileSize) < 1e-9,
    "cave insides: fully in, only the in-cave view, its picture 256 cells wide")
check(VagrantMapsDB.caveViewLook == 1, "cave insides: Rock by default")
local caveExits = shownCaveExits()
check(#caveExits == 2 and caveExits[1].alpha == 1 and math.abs(caveExits[1].rotation - math.pi / 2) < 1e-9
    and caveExits[1].points[1][5] == -(barrensZone.caveInsides[1].exits[1].row * caveView.width / 256)
    and math.abs(caveExits[2].rotation - math.pi * 1.5) < 1e-9
    and caveExits[2].points[1][5] == -(barrensZone.caveInsides[1].exits[2].row * caveView.width / 256),
    "cave insides: the ways out, the inverted cave pin at each mouth, turned as the cave pin")
VagrantMapsDB.iconStyle = 1
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
local gameExits = shownAtlas("CaveUnderground-Down")
check(#shownCaveExits() == 0 and #gameExits == 2 and gameExits[1].rotation == 0,
    "icons: Classic, the ways out are the game's cave-down icon, upright")
VagrantMapsDB.iconStyle = 2
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
local caveViewWidthOut = caveView.width
Minimap.zoom = 4  -- the game zooms its minimap in indoors, at once
walkOverlay.scripts.OnUpdate(walkOverlay, 0.2)
check(math.abs(caveView.width / caveViewWidthOut - math.sqrt(466.67 / 200)) < 1e-6,
    "cave insides: the game zoomed in, ours eases there: halfway in time, halfway in scale")
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
local outdoorPinWidth = 35 * VagrantMapsDB.caveSize * walkOverlay:GetWidth() / 466.67
check(math.abs(shownCaveExits()[1].width - outdoorPinWidth) < 1e-6
    and math.abs(caveView.width / caveViewWidthOut - 466.67 / 200) < 1e-6,
    "cave insides: the minimap zoomed in, the exit pins keep the outdoor cave pin size")
Minimap.zoom = 0
VagrantMapsDB.caveViewLook = 4
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(#shownCaveInsides("lantern") == 1 and #shownCaveInsides("rock") == 0, "cave insides: the Cave inside slider picks Lantern")
VagrantMapsDB.caveViewLook = 1
Minimap.zoom = 4  -- leaving, the game says outdoors before it zooms back out
harness.indoors = false
walkOverlay.scripts.OnUpdate(walkOverlay, 0.05)
check(math.abs(shownCavePin().width - outdoorPinWidth) < 1e-6,
    "cave insides: leaving, the game still zoomed in, the cave pins keep the outdoor size")
Minimap.zoom = 0
walkOverlay.scripts.OnUpdate(walkOverlay, 0.05)
local leavingExit, leavingCavePin = shownCaveExits()[1], shownCavePin()
check(leavingCavePin and math.abs(leavingExit.alpha - 0.75) < 1e-9 and math.abs(leavingCavePin.alpha - (1 - 0.75 ^ 3)) < 1e-9
    and math.abs(leavingCavePin.width - leavingExit.width) < 1e-9,
    "cave insides: leaving, the exit pins turn back into the cave pins under them, the same size")
walkOverlay.scripts.OnUpdate(walkOverlay, 0.3)
check(math.abs(shownCavePin().width - outdoorPinWidth) < 1e-6,
    "cave insides: out, the zoom still easing back, the cave pins keep the outdoor size")
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(#shownCaveInsides("rock") == 0 and firstTile().alpha == 1 and #shownCaveExits() == 0,
    "cave insides: out again, the outdoor picture back")

-- Two caves, one just under the other, their floor boxes over the player: the one whose way out the
-- player came in through, though the other's middle is nearer; kept while walking on inside it.
local function shownCaveIndexes()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            local index = texture.shown and file and file:match("VagrantMaps_Caves\\Media\\Zone1413_cave(%d+)_rock")
            if index then found[#found + 1] = tonumber(index) end
        end
    end
    return found
end
local upperCave = { index = 7, row = playerRow - 50, column = playerColumn - 60, size = 256,
    floorTop = playerRow - 50, floorLeft = playerColumn - 50, floorBottom = playerRow + 10, floorRight = playerColumn + 10,
    exits = { { row = playerRow + 1, column = playerColumn + 1, angle = 90 } } }
local lowerCave = { index = 8, row = playerRow - 50, column = playerColumn - 60, size = 256,
    floorTop = playerRow - 10, floorLeft = playerColumn - 12, floorBottom = playerRow + 12, floorRight = playerColumn + 10,
    exits = { { row = playerRow + 60, column = playerColumn + 60, angle = 90 } } }
barrensZone.caveInsides = { lowerCave, upperCave }
harness.indoors = true
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
local entered = shownCaveIndexes()
check(#entered == 1 and entered[1] == 7, "cave insides: boxes overlap, the cave whose way out the player came in by")
lowerCave.floorTop, lowerCave.floorLeft, lowerCave.floorBottom, lowerCave.floorRight =
    playerRow - 5, playerColumn - 5, playerRow + 5, playerColumn + 5
lowerCave.exits = nil
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
entered = shownCaveIndexes()
check(#entered == 1 and entered[1] == 7, "cave insides: walking on inside it, the cave under it doesn't take its place")
harness.indoors = false
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
harness.indoors = true
upperCave.exits = { { row = playerRow + 200, column = playerColumn + 200, angle = 90 } }
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
entered = shownCaveIndexes()
check(#entered == 1 and entered[1] == 8, "cave insides: out and in again, chosen afresh")
harness.indoors = false
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
barrensZone.caveInsides = shippedCaveInsides
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)

-- Building insides: indoors over a building's floor box, the minimap fades to its in-building view, the ground
-- floor while the floor is unknown; the surround color around it.
local function shownBuildingInsides()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            local name = texture.shown and file and file:match("VagrantMaps_Buildings\\Media\\Zone1413_(building%d+_[%w]+_%a+)$")
            if name then found[#found + 1] = name end
        end
    end
    table.sort(found)
    return found
end
local function stepMinimap(seconds)
    harness.now = harness.now + seconds
    walkOverlay.scripts.OnUpdate(walkOverlay, seconds)
end
local shippedBuildingInsides = barrensZone.buildingInsides
local hut = { index = 3, row = playerRow - 40, column = playerColumn - 40, size = 85.33,
    floorTop = playerRow - 10, floorLeft = playerColumn - 10, floorBottom = playerRow + 10, floorRight = playerColumn + 10,
    rooms = {}, nodes = {} }
barrensZone.buildingInsides = { hut }
stepMinimap(1)
check(#shownBuildingInsides() == 0, "building insides: outdoors over a building, nothing drawn")
harness.indoors = true
stepMinimap(1)
local buildingShown = shownBuildingInsides()
check(#buildingShown == 1 and buildingShown[1] == "building3_ground_plan" and firstTile().alpha == 0,
    "building insides: indoors, the in-building view of its ground floor")
local aroundColor = walkView.textures[1].colorTexture
check(math.abs(aroundColor[1] - 241 / 255) < 1e-9 and math.abs(aroundColor[3] - 165 / 255) < 1e-9,
    "building insides: around the picture, the Parchment look's surround color")
VagrantMapsDB.buildingViewLook = 2
stepMinimap(1)
check(shownBuildingInsides()[1] == "building3_ground_timber", "building insides: the Building inside slider picks Timber")
VagrantMapsDB.buildingViewLook = 1
stepMinimap(1)

-- A building with floors: Building floors off by default, the ground floor and the player's tracking kept.
local playerWorldX = barrensZone.worldTop - (barrensZone.firstRow + playerRow) * barrensZone.cellSize
local playerWorldY = barrensZone.worldTop - (barrensZone.firstColumn + playerColumn) * barrensZone.cellSize
local tower = { index = 4, row = playerRow - 40, column = playerColumn - 40, size = 85.33,
    floorTop = playerRow - 10, floorLeft = playerColumn - 10, floorBottom = playerRow + 10, floorRight = playerColumn + 10,
    rooms = { { floor = 1, height = 10, top = playerRow - 10, left = playerColumn - 10, bottom = playerRow + 10, right = playerColumn + 10 },
        { floor = 2, height = 20, top = playerRow - 5, left = playerColumn - 5, bottom = playerRow + 5, right = playerColumn + 5 } },
    nodes = { horde = { { id = 559, x = playerWorldX, y = playerWorldY + 300, z = 500 },
        { id = 53, x = playerWorldX + 400, y = playerWorldY, z = 600 } },
        alliance = { { id = 1, x = 0, y = 0, z = 0 } } } }
harness.indoors = false
stepMinimap(1)
barrensZone.buildingInsides = { tower }
harness.superTrack = { questID = 840 }
harness.indoors = true
stepMinimap(1)
check(VagrantMapsDB.buildingFloors == false and shownBuildingInsides()[1] == "building4_ground_plan"
    and harness.superTrack.questID == 840, "building floors: off by default, the ground floor, nothing tracked")

-- On: the first flight master tracked, the beacon see-through; its distance gives the height (21 yards, the
-- answer under it), the highest room under the feet: floor 2.
VagrantMapsDB.buildingFloors = true
harness.navigationDistance = nil
stepMinimap(0.1)
SuperTrackedFrame:UpdateAlpha()
check(harness.superTrack.pinType == Enum.SuperTrackingMapPinType.TaxiNode and harness.superTrack.pinID == 559
    and SuperTrackedFrame.alpha == 0, "building floors: on, the first flight master tracked, the beacon hidden")
harness.navigationDistance = math.sqrt(300 ^ 2 + (500 - 21) ^ 2)
stepMinimap(0.1)
stepMinimap(1)
check(shownBuildingInsides()[1] == "building4_2_plan", "building floors: the height from the distance, floor 2")
harness.navigationDistance = math.sqrt(300 ^ 2 + (500 - 12) ^ 2)
stepMinimap(1)
check(shownBuildingInsides()[1] == "building4_1_plan", "building floors: down the stairs, floor 1")

-- No distance from a master: the next one, after a few frames.
harness.navigationDistance = nil
for _ = 1, 10 do stepMinimap(0.02) end
check(harness.superTrack.pinID == 53 and shownBuildingInsides()[1] == "building4_1_plan",
    "building floors: no distance, the next flight master; the last floor kept")

-- Leaving: the quest tracked again, the beacon back.
harness.indoors = false
stepMinimap(1)
SuperTrackedFrame:UpdateAlpha()
check(harness.superTrack.questID == 840 and harness.superTrack.pinType == nil and SuperTrackedFrame.alpha == 1
    and #shownBuildingInsides() == 0, "building floors: leaving, the player's quest tracked again, the beacon back")

-- The player tracks something else inside: theirs, nothing given back, the ground floor till they leave.
harness.indoors = true
stepMinimap(0.1)
C_SuperTrack.SetSuperTrackedQuestID(77)
stepMinimap(1)
check(harness.superTrack.questID == 77 and shownBuildingInsides()[1] == "building4_ground_plan",
    "building floors: the player tracks a quest inside, it stays, the ground floor")
harness.indoors = false
stepMinimap(1)
check(harness.superTrack.questID == 77, "building floors: leaving after that, their quest left alone")

-- No map asks for the floor any more (the player's spot unknown, the minimap view hidden): the tracking
-- goes back after half a second.
local flightFloorFrame
for _, frame in ipairs(harness.frames) do
    if frame.events and frame.events.SUPER_TRACKING_CHANGED and frame.scripts.OnUpdate then flightFloorFrame = frame end
end
harness.superTrack = { questID = 840 }
harness.indoors = false
stepMinimap(1)
harness.indoors = true
stepMinimap(0.1)
local shippedPosition = harness.mapPosition
harness.mapPosition = nil
stepMinimap(0.2)
flightFloorFrame.scripts.OnUpdate(flightFloorFrame, 0.2)
check(harness.superTrack.pinType == Enum.SuperTrackingMapPinType.TaxiNode, "building floors: unasked 0.2 s, still tracked")
stepMinimap(0.4)
flightFloorFrame.scripts.OnUpdate(flightFloorFrame, 0.4)
check(harness.superTrack.questID == 840 and harness.superTrack.pinType == nil,
    "building floors: no map asking for half a second, the quest tracked again")
harness.mapPosition = shippedPosition
harness.indoors = false
stepMinimap(1)

-- Unchecking while inside gives the tracking back at once.
harness.superTrack = { questID = 840 }
harness.indoors = true
stepMinimap(0.1)
VagrantMapsDB.buildingFloors = false
stepMinimap(0.1)
check(harness.superTrack.questID == 840 and harness.superTrack.pinType == nil,
    "building floors: unchecked inside, the quest tracked again")
harness.indoors = false
stepMinimap(1)
barrensZone.buildingInsides = shippedBuildingInsides
harness.superTrack, harness.navigationDistance = { questID = 0 }, nil

-- Climb paths: off by default; on, one faded tile per climbTiles key over the picture tile of that key.
local function shownClimbTiles()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("VagrantMaps_Climb\\Media\\Zone1413_climb_", 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
local shippedClimbTiles = barrensZone.climbTiles
barrensZone.climbTiles = { ["1_2"] = true, ["3_4"] = true }
check(VagrantMapsDB.climbPaths == false and #shownClimbTiles() == 0, "climb paths: off by default, none drawn")
VagrantMapsDB.climbPaths = true
harness.addon.RefreshWalkMap()
local climbShown = shownClimbTiles()
check(#climbShown == 2 and climbShown[1].alpha == 0.45, "climb paths: on, a tile per key at 45% opacity")
local tileSize = climbShown[1].width
check(tileSize > 0 and climbShown[1].points[1][4] == 2 * tileSize and climbShown[1].points[1][5] == -tileSize,
    "climb paths: over the picture tile of the same key")
VagrantMapsDB.climbPathsOpacity = 1
harness.addon.RefreshWalkMap()
check(shownClimbTiles()[1].alpha == 1, "climb paths: the opacity slider fades them")
VagrantMapsDB.climbPaths, VagrantMapsDB.climbPathsOpacity = false, 0.45
harness.addon.RefreshWalkMap()
check(#shownClimbTiles() == 0, "climb paths: off again, none drawn")
barrensZone.climbTiles = shippedClimbTiles

-- Zone map: opens on the player, 3x farther out than the minimap (yards per screen pixel).
local zoneMap = harness.loadZoneMap(1002)
local zoneScroll = zoneMap.ScrollContainer
local barrens = harness.addon.walkMapZones[1413]
local function zoneMapZoomOut()
    local zoneYardsPerPixel = (barrens.region.maxY - barrens.region.minY) / (zoneScroll.Child.width * zoneScroll.scale)
    return zoneYardsPerPixel / (466.67 / Minimap.width)
end
check(#zoneScroll.zoomLevels > 2 and math.abs(zoneScroll:GetScaleForMaxZoom() - 3) < 1e-9,
    "zone map: extra wheel steps on our zone, up to 10x the whole zone")
check(math.abs(zoneMapZoomOut() - 3) < 1e-6, "zone map: opens 3x farther out than the minimap")
check(zoneScroll.panTarget[1] == 0.5 and zoneScroll.panTarget[2] == 0.5, "zone map: opens on the player")

-- It pans after the player as they move; standing still leaves a drag alone.
local zoneLayer
for _, frame in ipairs(harness.frames) do
    if frame.parent == zoneMap.canvas and frame.scripts.OnUpdate then zoneLayer = frame end
end
harness.mapPosition = { 0.52, 0.47 }
zoneLayer.scripts.OnUpdate()
check(zoneScroll.panTarget[1] == 0.52 and zoneScroll.panTarget[2] == 0.47, "zone map: pans after the player")
zoneScroll.panTarget = { 0.3, 0.3 }
zoneLayer.scripts.OnUpdate()
check(zoneScroll.panTarget[1] == 0.3, "zone map: standing still, a drag stays")

-- The slider: 5x.
VagrantMapsDB.zoneMapZoomOut = 5
harness.addon.RefreshWalkMap()
check(math.abs(zoneMapZoomOut() - 5) < 1e-6, "zone map: the slider sets 5x")

check(#shownPins(zoneLayer) == 2, "dungeon pins: on the zone map too")

-- Cave insides on the zone map: only while inside, in the Cave look slider's look (Hill by default).
local zoneColumn, zoneRow = harness.addon.PlayerCell(barrensZone, 1413)
barrensZone.caveInsides = { { index = 7, row = zoneRow - 50, column = zoneColumn - 60, size = 256,
    floorTop = zoneRow - 20, floorLeft = zoneColumn - 20, floorBottom = zoneRow + 20, floorRight = zoneColumn + 20 } }
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("hill") == 0, "cave insides: zone map, outdoors, no cave drawn")
harness.indoors = true
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(VagrantMapsDB.caveLook == 3 and #shownCaveInsides("hill") == 1, "cave insides: zone map, inside, the Hill look")
VagrantMapsDB.caveLook = 1
harness.addon.RefreshWalkMap()
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("cutaway") == 1 and #shownCaveInsides("hill") == 0, "cave insides: zone map, the Cutaway look")
VagrantMapsDB.caveLook = 3
harness.indoors = false
barrensZone.caveInsides = shippedCaveInsides
harness.addon.RefreshWalkMap()

-- The building the player is inside: its floor plan on the zone map.
barrensZone.buildingInsides = { { index = 3, row = zoneRow - 40, column = zoneColumn - 40, size = 85.33,
    floorTop = zoneRow - 10, floorLeft = zoneColumn - 10, floorBottom = zoneRow + 10, floorRight = zoneColumn + 10,
    rooms = {}, nodes = {} } }
harness.indoors = true
harness.now = harness.now + 1
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
local planShown = shownBuildingInsides()
check(#planShown == 1 and planShown[1] == "building3_ground_cutaway", "building insides: zone map, inside, the Cutaway look")
VagrantMapsDB.buildingLook = 3
harness.now = harness.now + 1
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
planShown = shownBuildingInsides()
check(#planShown == 1 and planShown[1] == "building3_ground_roof", "building insides: zone map, the Building look slider picks Roof")
VagrantMapsDB.buildingLook = 1
harness.indoors = false
barrensZone.buildingInsides = shippedBuildingInsides
harness.addon.RefreshWalkMap()

-- Fog of war: on by default (Whole map off). Whole map on: every tile on the zone map, no fog.
local function zoneMapTiles()
    local plain, masked = {}, {}
    for _, texture in ipairs(zoneLayer.textures) do
        local file = rawget(texture, "texture")
        if texture.shown and (rawget(texture, "colorTexture") and texture ~= zoneLayer.textures[1]
            or file and file:find("VagrantMaps_Data\\Media\\Zone1413_", 1, true)) then
            if rawget(texture, "masks") then masked[#masked + 1] = texture else plain[#plain + 1] = texture end
        end
    end
    return plain, masked
end
local function zoneMapFog()
    for _, texture in ipairs(zoneLayer.textures) do
        local file = rawget(texture, "texture")
        if file and file:find("WalkMap\\Fog\\Zone1413_color.png", 1, true) then return texture end
    end
end
check(VagrantMapsDB.wholeMap == false, "fog of war: on by default, Whole map off")
VagrantMapsDB.wholeMap = true
harness.addon.RefreshWalkMap()
local plainTiles, maskedTiles = zoneMapTiles()
check( #plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown,
    "fog of war: Whole map on, the 117 tiles, no fog")

-- Off: fog over the zone, our picture only under the discovered art. One area 300x200 at (100, 50):
-- two pieces of the game's 256 px tiles, 256x200 and 44x200, in 256x256 and 64x256 files.
harness.explored = { [1413] = { { offsetX = 100, offsetY = 50, textureWidth = 300, textureHeight = 200, fileDataIDs = { 11, 12 } },
    { offsetX = 600, offsetY = 300, textureWidth = 100, textureHeight = 100, fileDataIDs = { 13 }, isShownByMouseOver = true } } }
VagrantMapsDB.wholeMap = false
harness.addon.RefreshWalkMap()
plainTiles, maskedTiles = zoneMapTiles()
local fog = zoneMapFog()
local explorableMask = fog and rawget(fog, "masks") and fog.masks[1]
check(fog.shown and explorableMask and explorableMask.texture:find("Fog\\Zone1413_explorable.png", 1, true),
    "fog of war: Whole map off, the zone's fog, none where no map can be discovered")
local masks, touching = {}, true
for _, tile in ipairs(maskedTiles) do
    local mask = tile.masks[1]
    masks[mask] = true
    local maskLeft, maskTop = mask.points[1][4], -mask.points[1][5]
    local tileLeft, tileTop = tile.points[1][4], -tile.points[1][5]
    local pieceWidth = mask.texture == 11 and 256 or 44
    if not (tileLeft < maskLeft + pieceWidth and maskLeft < tileLeft + tile.width
        and tileTop < maskTop + 200 and maskTop < tileTop + tile.height) then touching = false end
end
local maskList = {}
for mask in pairs(masks) do maskList[#maskList + 1] = mask end
table.sort(maskList, function(first, second) return first.texture < second.texture end)
check(#plainTiles == 117 and #maskedTiles > 0 and #maskedTiles < 117 and touching,
    "fog of war: the whole picture under the fog, copies of the tiles under the discovered art over it")
check(#maskList == 2 and maskList[1].texture == 11 and maskList[1].width == 256 and maskList[1].height == 256
    and maskList[1].points[1][4] == 100 and maskList[1].points[1][5] == -50
    and maskList[2].texture == 12 and maskList[2].width == 64 and maskList[2].points[1][4] == 356,
    "fog of war: the game's art pieces as masks, in their files' sizes; an area shown under the mouse left out")

-- Climb paths on the zone map: a tile over every picture tile with a line, under the fog, and a copy over
-- each discovered copy; the opacity slider's alpha.
local function zoneMapClimbTiles()
    local plain, masked = {}, {}
    for _, texture in ipairs(zoneLayer.textures) do
        local file = rawget(texture, "texture")
        if texture.shown and file and file:find("VagrantMaps_Climb\\Media\\Zone1413_climb_", 1, true) then
            if rawget(texture, "masks") then masked[#masked + 1] = texture else plain[#plain + 1] = texture end
        end
    end
    return plain, masked
end
local shippedZoneClimbTiles = barrensZone.climbTiles
barrensZone.climbTiles = {}
for tileRow = 0, barrensZone.tileRows - 1 do
    for tileColumn = 0, barrensZone.tileColumns - 1 do barrensZone.climbTiles[tileRow .. "_" .. tileColumn] = true end
end
harness.addon.RefreshWalkMap()
local plainClimb, maskedClimb = zoneMapClimbTiles()
check(#plainClimb == 0 and #maskedClimb == 0, "climb paths: zone map, off, none drawn")
VagrantMapsDB.climbPaths = true
harness.addon.RefreshWalkMap()
plainClimb, maskedClimb = zoneMapClimbTiles()
local fogLayer = rawget(zoneMapFog(), "layer")
check(#plainClimb == 117 and #maskedClimb == #maskedTiles and plainClimb[1].alpha == 0.45
    and plainClimb[1].layer == "BACKGROUND" and maskedClimb[1].layer == "ARTWORK" and fogLayer == "BORDER",
    "climb paths: zone map, on, under the fog with the picture, copies over each discovered copy")
VagrantMapsDB.climbPaths = false
barrensZone.climbTiles = shippedZoneClimbTiles
harness.addon.RefreshWalkMap()

-- A new area discovered while the map is open: drawn at once.
zoneMap.dataProvider:OnShow()
check(zoneMap.dataProvider.events.MAP_EXPLORATION_UPDATED,
    "fog of war: listens for new discoveries while the zone map shows")
harness.explored = nil
zoneMap.dataProvider:OnEvent("MAP_EXPLORATION_UPDATED")
plainTiles, maskedTiles = zoneMapTiles()
check(#plainTiles == 117 and #maskedTiles == 0 and zoneMapFog().shown, "fog of war: nothing discovered, all fog")

-- A neighbouring zone's discovered parts show too: its piece at its own (0, 0), on our map where its
-- rectangle starts (halfway across, a fifth down), at the scale of the two rectangles.
harness.mapInfo = { [1413] = { mapID = 1413, mapType = 3, parentMapID = 1414 }, [1414] = { mapID = 1414, mapType = 2 },
    [1411] = { mapID = 1411, mapType = 3, parentMapID = 1414 } }
harness.mapRects = { [1413] = { 0.2, 0.6, 0.2, 0.6 }, [1411] = { 0.4, 0.6, 0.28, 0.48 }, [1412] = { 0.7, 0.9, 0.2, 0.6 } }
harness.mapChildren = { [1414] = { { mapID = 1413 }, { mapID = 1411 }, { mapID = 1412 } } }
harness.explored = { [1411] = { { offsetX = 0, offsetY = 0, textureWidth = 256, textureHeight = 256, fileDataIDs = { 21 } } },
    [1412] = { { offsetX = 0, offsetY = 0, textureWidth = 256, textureHeight = 256, fileDataIDs = { 22 } } } }
zoneMap.dataProvider:OnEvent("MAP_EXPLORATION_UPDATED")
plainTiles, maskedTiles = zoneMapTiles()
local neighbourMask = maskedTiles[1] and maskedTiles[1].masks[1]
check(#maskedTiles > 0 and neighbourMask.texture == 21 and math.abs(neighbourMask.points[1][4] - 501) < 1e-6
    and math.abs(neighbourMask.points[1][5] + 133.6) < 1e-6 and math.abs(neighbourMask.width - 128) < 1e-6,
    "fog of war: a neighbour's discovered part, placed and scaled from its rectangle; a map not touching ours left out")
for _, tile in ipairs(maskedTiles) do
    if tile.masks[1].texture == 22 then check(false, "fog of war: a map not touching ours left out") end
end
harness.explored, harness.mapInfo = nil, nil

-- At login the map's canvas has no size yet: nothing placed (no texture coordinates from 0 / 0).
local fogDetail = zoneMap.dataProvider.fogDetail
fogDetail.texCoord = nil
zoneMap.canvas.width, zoneMap.canvas.height = 0, 0
harness.addon.RefreshWalkMap()
check(rawget(fogDetail, "texCoord") == nil, "fog of war: a canvas with no size yet, nothing placed")
zoneMap.canvas.width, zoneMap.canvas.height = 1002, 668
harness.addon.RefreshWalkMap()
local coordinates = rawget(fogDetail, "texCoord")
check(coordinates and coordinates[2] == coordinates[2] and math.abs(coordinates[2] - 1002 / 590) < 1e-6,
    "fog of war: sized, the fog's washes placed")
VagrantMapsDB.wholeMap = true
harness.addon.RefreshWalkMap()
plainTiles, maskedTiles = zoneMapTiles()
check(#plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown, "fog of war: Whole map back on, the whole picture")
VagrantMapsDB.wholeMap = false
barrensZone.dungeons = shippedDungeons

-- On the minimap: on by default; off hides the minimap overlay but leaves the zone map.
check(VagrantMapsDB.walkMapOnMinimap == true, "walk map: on the minimap by default")
VagrantMapsDB.walkMapOnMinimap = false
harness.addon.RefreshWalkMap()
check(not walkOverlay.shown and zoneLayer.shown,
    "walk map: on the minimap off, the game minimap shows, the zone map stays")
VagrantMapsDB.walkMapOnMinimap = true
harness.addon.RefreshWalkMap()
check(walkOverlay.shown, "walk map: on the minimap back on, drawn again")

-- Off again: nothing over the minimap or on the zone map, the game's own wheel steps.
-- Map grain: one full-strength texture, its alpha the slider's percent; hidden at 0%.
local function grainTextures()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if file and file:find("WalkMap\\grain_shade.png", 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
check(VagrantMapsDB.walkMapGrain == 45 and #grainTextures() > 0 and grainTextures()[1].alpha == 0.45,
    "map grain: 45% by default, the grain at alpha 0.45")
VagrantMapsDB.walkMapGrain = 0
harness.addon.RefreshWalkMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
local grainHidden = true
for _, grain in ipairs(grainTextures()) do grainHidden = grainHidden and not grain.shown end
check(grainHidden, "map grain: 0%, no grain")
VagrantMapsDB.walkMapGrain = 100
harness.addon.RefreshWalkMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
check(grainTextures()[1].shown and grainTextures()[1].alpha == 1, "map grain: 100%, full strength")
VagrantMapsDB.walkMapGrain = 45

VagrantMapsDB.walkMap = false
harness.addon.RefreshWalkMap()
check(not walkOverlay.shown and not zoneLayer.shown and #zoneScroll.zoomLevels == 2,
    "walk map: off again, hidden on both maps, the game's own zoom")

-- Zone map size: the slider scales the whole zone map; the drag handle does too.
VagrantMapsDB.zoneMapSize = 1.5
harness.addon.ApplyZoneMapSize()
check(math.abs(zoneMap.scale - 1.5) < 1e-9, "zone map size: the slider scales the map")

local sizeHandle
for _, frame in ipairs(harness.frames) do
    if frame.parent == zoneMap and frame.scripts.OnMouseDown and frame.scripts.OnUpdate then sizeHandle = frame end
end
-- The map's left edge at 100 px, 400 px wide: grabbing its right edge keeps the size.
zoneMap.left, zoneMap.width, zoneMap.effectiveScale = 100, 400, 1
VagrantMapsDB.zoneMapSize = 1
harness.cursorX = 500
sizeHandle.scripts.OnMouseDown()
sizeHandle.scripts.OnUpdate()
check(math.abs(VagrantMapsDB.zoneMapSize - 1) < 1e-9, "zone map size: grabbing the handle keeps the size")
-- Dragging the right edge out to 700 px makes the map 1.5x the 400 px width.
harness.cursorX = 700
sizeHandle.scripts.OnUpdate()
check(math.abs(VagrantMapsDB.zoneMapSize - 1.5) < 1e-9 and math.abs(zoneMap.scale - 1.5) < 1e-9,
    "zone map size: dragging the handle out grows the map")
-- Past the range it clamps (200% at most).
harness.cursorX = 1300
sizeHandle.scripts.OnUpdate()
check(math.abs(VagrantMapsDB.zoneMapSize - 2) < 1e-9, "zone map size: clamped to 200%")
-- Letting go stops it: later cursor moves do nothing.
sizeHandle.scripts.OnMouseUp()
harness.cursorX = 300
sizeHandle.scripts.OnUpdate()
check(math.abs(VagrantMapsDB.zoneMapSize - 2) < 1e-9, "zone map size: letting go stops resizing")

-- Zone map tab: no game drag handler (an error on the map); the lock is the game's own.
check(#BattlefieldMapTab.dragButtons == 0, "zone map tab: the game's drag (an error on the map) is off")
BattlefieldMapOptions = { locked = true }
check(harness.addon.IsZoneMapLocked() == true, "zone map tab: locked, as in the game")
harness.addon.SetZoneMapLocked(false)
check(BattlefieldMapOptions.locked == false and harness.addon.IsZoneMapLocked() == false,
    "zone map tab: unlocking sets the game's lock")

-- Wireframe map: off by default, no button on the zone map.
local wireframeMapButton
for _, frame in ipairs(harness.frames) do
    if frame.parent == zoneMap and frame.scripts.OnEnter then wireframeMapButton = frame end
end
check(VagrantMapsDB.wireframeMap == false and wireframeMapButton and not wireframeMapButton.shown,
    "wireframe map: off by default, its zone map button hidden")

-- On: the button left of the zone map's close button, the letter W by default.
VagrantMapsDB.wireframeMap = true
harness.addon.RefreshWireframeMap()
local buttonPoint, buttonRelative, buttonRelativePoint = wireframeMapButton:GetPoint(1)
local buttonLetter = wireframeMapButton.fontStrings[1]
check(wireframeMapButton.shown and buttonPoint == "RIGHT" and buttonRelative == zoneMap.BorderFrame.CloseButton
    and buttonRelativePoint == "LEFT" and wireframeMapButton.strata == "HIGH",
    "wireframe map: on, its button left of the zone map's close button, above the border")
check(buttonLetter.shown and buttonLetter.text == "W" and #wireframeMapButton.textures == 1,
    "wireframe map: the button shows only W on its dark square")

-- A drag moves the button inside the zone map; the click that ends it doesn't open the wireframe map.
zoneMap.width, zoneMap.height, zoneMap.left, zoneMap.top = 300, 200, 100, 500
wireframeMapButton.scripts.OnMouseDown(wireframeMapButton)
wireframeMapButton.scripts.OnDragStart(wireframeMapButton)
wireframeMapButton.left, wireframeMapButton.top = 150, 460
wireframeMapButton.scripts.OnDragStop(wireframeMapButton)
wireframeMapButton.scripts.OnClick(wireframeMapButton)
local movedPoint, movedRelative, movedRelativePoint, movedX, movedY = wireframeMapButton:GetPoint(1)
check(movedPoint == "TOPLEFT" and movedRelative == zoneMap and movedRelativePoint == "TOPLEFT" and movedX == 50 and movedY == -40
    and VagrantMapsDB.wireframeMapButtonX == 50 and VagrantMapsDB.wireframeMapButtonY == -40 and not VagrantMapsDB.wireframeMapOpen,
    "wireframe map: dragged, the button stays where dropped, the wireframe map not opened")
wireframeMapButton.scripts.OnMouseDown(wireframeMapButton)
wireframeMapButton.scripts.OnDragStart(wireframeMapButton)
wireframeMapButton.left, wireframeMapButton.top = 500, 900
wireframeMapButton.scripts.OnDragStop(wireframeMapButton)
local _, _, _, clampedX, clampedY = wireframeMapButton:GetPoint(1)
check(clampedX == 300 - 22 and clampedY == 0, "wireframe map: dropped outside, the button kept inside the zone map")
wireframeMapButton.scripts.OnMouseDown(wireframeMapButton)

-- A click: the wireframe map instead of the zone map, the outline tiles of The Barrens around the player.
barrens.outlineTileSize, barrens.outlineTileRows, barrens.outlineTileColumns = 2048, 5, 7
barrens.outlineFlatTiles = { ["0_0"] = { 0, 0, 0, 0 } }
zoneMap:Show()
wireframeMapButton.scripts.OnClick(wireframeMapButton)
local wireframeMapFrame
for _, frame in ipairs(harness.frames) do
    if frame.parent == UIParent and frame.strata == "BACKGROUND" then wireframeMapFrame = frame end
end
wireframeMapFrame.width = 720
wireframeMapFrame.scripts.OnUpdate()
local outlineFiles, outlineFlat = 0, 0
for _, frame in ipairs(harness.frames) do
    for _, texture in ipairs(frame.textures) do
        local file = rawget(texture, "texture")
        if texture.shown and file and file:find("VagrantMaps_Wireframe\\Media\\Zone1413_outline_", 1, true) then outlineFiles = outlineFiles + 1 end
        if texture.shown and rawget(texture, "colorTexture") and texture.colorTexture[4] == 0 then outlineFlat = outlineFlat + 1 end
    end
end
check(wireframeMapFrame.shown and not zoneMap.shown and VagrantMapsDB.wireframeMapOpen == true,
    "wireframe map: the button opens it and closes the zone map")
check(outlineFiles == 34 and outlineFlat == 1, "wireframe map: its own 5x7 outline grid, 34 tiles from files, the flat one as its color")
check(wireframeMapFrame.backButton.shown, "wireframe map: its Zone map button shows above it")
local backPoint = wireframeMapFrame.backButton.points[1]
check(backPoint[1] == "BOTTOM" and backPoint[2] == wireframeMapFrame and backPoint[3] == "TOP",
    "wireframe map: the Zone map button sits on its top edge, clear of the gamepad UI")

-- Alt + left drag, standing still: the view moves, the arrow stays on the player; walking recenters.
local function canvasTopLeft() return wireframeMapFrame.canvas.points[1][4], wireframeMapFrame.canvas.points[1][5] end
local function arrowOffset()
    local point = wireframeMapFrame.arrow.points[#wireframeMapFrame.arrow.points]
    return point[4], point[5]
end
local centeredX, centeredY = canvasTopLeft()
check(not wireframeMapFrame.mouse, "wireframe map: no Alt, the mouse goes through to the world")
harness.altDown = true
wireframeMapFrame.scripts.OnUpdate()
check(wireframeMapFrame.mouse, "wireframe map: Alt held standing still, it takes the mouse")
harness.cursorX, harness.cursorY = 100, 100
harness.mouseButtons.LeftButton = true
wireframeMapFrame.scripts.OnMouseDown(wireframeMapFrame, "LeftButton")
harness.cursorX, harness.cursorY = 160, 80
wireframeMapFrame.scripts.OnUpdate()
local pannedX, pannedY = canvasTopLeft()
local arrowX, arrowY = arrowOffset()
check(math.abs(pannedX - centeredX - 60) < 1e-6 and math.abs(pannedY - centeredY + 20) < 1e-6
    and math.abs(arrowX - 60) < 1e-6 and math.abs(arrowY + 20) < 1e-6,
    "wireframe map: Alt + left drag moves the map with the cursor, the arrow with it")
harness.mouseButtons.LeftButton = false
harness.altDown = false
wireframeMapFrame.scripts.OnUpdate()
local keptX = canvasTopLeft()
check(not wireframeMapFrame.mouse and keptX == pannedX, "wireframe map: released, the view stays, the mouse goes through again")
harness.altDown = true
local standingPosition = harness.mapPosition
harness.mapPosition = { standingPosition[1] + 0.001, standingPosition[2] }
wireframeMapFrame.scripts.OnUpdate()
local walkingArrowX, walkingArrowY = arrowOffset()
check(walkingArrowX == 0 and walkingArrowY == 0 and not wireframeMapFrame.mouse,
    "wireframe map: walking brings it back on you, and Alt no longer takes the mouse")
harness.altDown, harness.mapPosition = false, standingPosition
wireframeMapFrame.scripts.OnUpdate()

-- Zoom keys: Alt + mouse wheel bound once at login, where free; each step 1.25x, held in 350-2800 yards.
harness.bindings["ALT-MOUSEWHEELDOWN"] = "SOMETHING_ELSE"
harness.fire("PLAYER_LOGIN")
check(harness.bindings["ALT-MOUSEWHEELUP"] == "VAGRANTMAPS_WIREFRAMEMAP_ZOOMIN"
    and harness.bindings["ALT-MOUSEWHEELDOWN"] == "SOMETHING_ELSE" and harness.bindingSaves == 1
    and VagrantMapsDB.wireframeMapZoomKeysBound,
    "wireframe map: Alt + wheel up bound to zoom in; a key the game already uses left alone")
harness.bindings["ALT-MOUSEWHEELUP"] = nil
harness.fire("PLAYER_LOGIN")
check(harness.bindings["ALT-MOUSEWHEELUP"] == nil and harness.bindingSaves == 1,
    "wireframe map: bound only once; a key the player cleared stays cleared")
harness.bindings["ALT-MOUSEWHEELDOWN"] = nil
check(VagrantMapsDB.wireframeMapYards == 1400, "wireframe map: 1400 yards across by default")
VagrantMaps_ZoomWireframeMap(1)
check(math.abs(VagrantMapsDB.wireframeMapYards - 1120) < 1e-6, "wireframe map: zoom in, 1.25x closer")
for _ = 1, 20 do VagrantMaps_ZoomWireframeMap(-1) end
check(VagrantMapsDB.wireframeMapYards == 2800, "wireframe map: zoom out stops at 2800 yards")
for _ = 1, 20 do VagrantMaps_ZoomWireframeMap(1) end
check(VagrantMapsDB.wireframeMapYards == 350, "wireframe map: zoom in stops at 350 yards")
VagrantMapsDB.wireframeMapYards = 1400

-- The same pins as the minimap: a cave and a dungeon over the outlines, cut by the round view.
barrens.caves = { { row = 10, column = 20, angle = 90 } }
barrens.dungeons = { { row = 30, column = 40, kind = "dungeon" } }
wireframeMapFrame.scripts.OnUpdate()
local wireframePins = {}
for _, texture in ipairs(wireframeMapFrame.canvas.textures) do
    local file = rawget(texture, "texture")
    if texture.shown and file and (file:find("WalkMap\\cave.png", 1, true) or file:find("WalkMap\\dungeon.png", 1, true)) then
        wireframePins[#wireframePins + 1] = texture
    end
end
check(#wireframePins == 2, "wireframe map: the cave and dungeon pins show on it")
barrens.caves, barrens.dungeons = nil, nil
wireframeMapFrame.scripts.OnUpdate()

-- A zone exported before the outlines: nothing drawn.
barrens.outlineTileSize = nil
wireframeMapFrame.scripts.OnUpdate()
check(not wireframeMapFrame.view.shown, "wireframe map: no outlines for the zone, nothing drawn")
barrens.outlineTileSize = 2048
wireframeMapFrame.scripts.OnUpdate()

-- Shift+M opens the zone map: the wireframe map gives way.
BattlefieldMap_ToggleUI()
check(zoneMap.shown and not wireframeMapFrame.shown and VagrantMapsDB.wireframeMapOpen == nil and not wireframeMapFrame.backButton.shown,
    "wireframe map: Shift+M closes it")

-- Its Zone map button switches back.
wireframeMapButton.scripts.OnClick(wireframeMapButton)
wireframeMapFrame.backButton.scripts.OnClick()
check(zoneMap.shown and not wireframeMapFrame.shown, "wireframe map: its Zone map button brings the zone map back")

-- The Wireframe map arrow slider.
VagrantMapsDB.wireframeMapArrowSize = 48
harness.addon.RefreshWireframeMap()
check(wireframeMapFrame.arrow.width == 48, "wireframe map: the arrow slider sizes the arrow")

-- Off: no button, no wireframe map.
wireframeMapButton.scripts.OnClick(wireframeMapButton)
VagrantMapsDB.wireframeMap = false
harness.addon.RefreshWireframeMap()
check(not wireframeMapButton.shown and not wireframeMapFrame.shown, "wireframe map: off, button and wireframe map hidden")
barrens.outlineTileSize, barrens.outlineTileRows, barrens.outlineTileColumns, barrens.outlineFlatTiles = nil, nil, nil, nil


-- Data packs: each pack's pictures path in a field of its own; every pack installed, no "Get the addon" row.
local addon = harness.addon
local function settingsRow(label, kind)
    for _, row in ipairs(harness.settingsRows) do
        if row.label == label and row.kind == kind then return row end
    end
end
local barrensZone = addon.walkMapZones[1413]
check(barrensZone.tilePath == "Interface\\AddOns\\VagrantMaps_Data\\Media\\Zone1413_"
    and barrensZone.caveTilePath == "Interface\\AddOns\\VagrantMaps_Caves\\Media\\Zone1413_"
    and barrensZone.buildingTilePath == "Interface\\AddOns\\VagrantMaps_Buildings\\Media\\Zone1413_"
    and barrensZone.outlineTilePath == "Interface\\AddOns\\VagrantMaps_Wireframe\\Media\\Zone1413_"
    and barrensZone.climbTilePath == "Interface\\AddOns\\VagrantMaps_Climb\\Media\\Zone1413_",
    "packs: each pack's pictures path in its own zone field")
check(settingsRow("Cave inside", "slider") and settingsRow("Climb paths", "checkbox") and settingsRow("Wireframe map", "checkbox")
    and not settingsRow("Cave insides", "button"), "packs: all installed, every row and no Get the addon button")

-- Caves missing, Climb of another format: their fields and rows left out, a Get the addon and an Update button.
local installedPacks = VagrantMapsPacks
VagrantMapsPacks = { Data = installedPacks.Data, Buildings = installedPacks.Buildings, Wireframe = installedPacks.Wireframe,
    Climb = setmetatable({ formatVersion = addon.DATA_FORMAT + 1 }, { __index = installedPacks.Climb }) }
addon.LoadPacks()
harness.settingsRows, addon.category = {}, nil
addon.RegisterSettings()
local partialZone = addon.walkMapZones[1413]
check(partialZone.region and partialZone.buildingInsides and not partialZone.caveInsides and not partialZone.climbTiles
    and not addon.HasPack("Caves") and addon.PackState("Climb") == "outdated",
    "packs: a missing or outdated pack adds nothing to the zones")
local caveButton, climbButton = settingsRow("Cave insides", "button"), settingsRow("Climb paths", "button")
check(not settingsRow("Cave inside", "slider") and not settingsRow("Climb paths", "checkbox")
    and settingsRow("Building inside", "slider") and caveButton and caveButton.buttonText == "Get the addon"
    and climbButton and climbButton.buttonText == "Update",
    "packs: their rows left out, Get the addon for the missing one, Update for the outdated one")

-- No Data pack: no zones at all (the other packs only add to its zones).
VagrantMapsPacks = { Caves = installedPacks.Caves }
addon.LoadPacks()
check(next(addon.walkMapZones) == nil, "packs: without the Data pack, no zones")
VagrantMapsPacks = installedPacks
addon.LoadPacks()

-- Settings pages: with Shared off, each map's page holds its own pins, icons and lines; the Vagrant Maps page
-- none. With Shared on, once each page is drawn again: the Vagrant Maps page holds the shared ones, the maps none.
local function pageRow(pageName, label)
    for _, row in ipairs(harness.settingsPages[pageName]:GetInitializers()) do
        if row.label == label then return row end
    end
end
local function drawPage(pageName) SettingsPanel:SetCurrentLayout(harness.settingsPages[pageName]) end
VagrantMapsDB.sharedSettings = false
for _, pageName in ipairs({ "Vagrant Maps", "Minimap", "Zone map", "Wireframe map" }) do drawPage(pageName) end
-- Without QuestieDB, Quest givers is a button offering it.
local giversButton = pageRow("Zone map", "Quest givers")
check(giversButton and giversButton.kind == "button" and giversButton.buttonText == "Get the addon",
    "quest givers: without QuestieDB, a Get the addon button in place of the checkbox")

-- QuestieDB, as LibQuestieDB gives it (Types/*.t.lua): quests 1 to 8 in the area of uiMap 1411 (QuestieDB's area 14),
-- for a level 20 orc priest of the Horde.
local questieQuests = {
    [1] = { name = "Open", npcs = { 10 }, level = 18 },
    [2] = { name = "Done", npcs = { 10 }, level = 18 },
    [3] = { name = "Too high", npcs = { 10 }, level = 32, requiredLevel = 30 },
    [4] = { name = "Low level", npcs = { 12 }, level = 5 },
    [5] = { name = "Alliance giver", npcs = { 11 }, level = 18 },
    [6] = { name = "After Done or Open", npcs = { 10 }, level = 18, preQuestSingle = { 1, 99 } },
    [7] = { name = "Wanted poster", objects = { 20 }, level = 19 },
    [8] = { name = "Mages only", npcs = { 10 }, level = 18, requiredClasses = 128 },
    [9] = { name = "Fishing", npcs = { 10 }, level = 18, requiredSkill = { 356, 1 } },
}
local questieNpcs = {
    [10] = { name = "Grunt", friendlyTo = "H", spawns = { [14] = { { 50, 60 } } } },
    [11] = { name = "Guard", friendlyTo = "A", spawns = { [14] = { { 10, 10 } } } },
    [12] = { name = "Peon", friendlyTo = "AH", spawns = { [14] = { { -1, -1 }, { 30, 40 } }, [15] = { { 5, 5 } } } },
}
local function questField(field)
    return function(questID) return questieQuests[questID] and questieQuests[questID][field] end
end
local function noField() return nil end
LibQuestieDB = {
    RequireContract = function(contract) return contract <= 5 end,
    Quest = { GetAllIds = function() return { 1, 2, 3, 4, 5, 6, 7, 8, 9 } end, name = questField("name"),
        questLevel = questField("level"), requiredLevel = questField("requiredLevel"),
        requiredClasses = questField("requiredClasses"), preQuestSingle = questField("preQuestSingle"),
        requiredSkill = questField("requiredSkill"),
        startedBy = function(questID) return { questieQuests[questID].npcs, questieQuests[questID].objects } end,
        requiredMaxLevel = noField, requiredRaces = noField, requiredMinRep = noField, requiredMaxRep = noField,
        requiredSpell = noField, requiredSpecialization = noField, requiredRanks = noField, requiredSourceItems = noField,
        preQuestGroup = noField, exclusiveTo = noField, availableUntilCompleted = noField, availableStartingWith = noField,
        disabledByQuest = noField },
    Npc = { name = function(npcID) return questieNpcs[npcID].name end,
        friendlyToFaction = function(npcID) return questieNpcs[npcID].friendlyTo end,
        spawns = function(npcID) return questieNpcs[npcID].spawns end },
    Object = { name = function() return "Wanted poster" end, spawns = function() return { [14] = { { 20, 25 } } } end },
    Enum = { raceMaskById = { [2] = 2 } },
    Support = { Get = function(moduleName)
        assert(moduleName == "ZoneDB")
        return { private = { areaIdToUiMapId = "return { [14] = 1411, [15] = 0 }" } }
    end },
}
harness.questsDone[2] = true
local function giverNames(uiMapID)
    local names = {}
    for _, giver in ipairs(addon.QuestGivers.OnMap(uiMapID)) do
        local quests = {}
        for _, quest in ipairs(giver.quests) do quests[#quests + 1] = quest.name end
        names[#names + 1] = giver.name .. ": " .. table.concat(quests, ", ")
    end
    table.sort(names)
    return table.concat(names, " / ")
end
check(giverNames(1411) == "Grunt: Open / Wanted poster: Wanted poster",
    "quest givers: only the quests you can pick up, Horde givers and objects, low level ones hidden")
harness.tracksLowLevelQuests = true
local lowLevel
for _, giver in ipairs(addon.QuestGivers.OnMap(1411)) do
    if giver.name == "Peon" then lowLevel = giver end
end
check(lowLevel and lowLevel.trivial and lowLevel.x == 0.3 and lowLevel.y == 0.4,
    "quest givers: low level ones while the minimap tracks them, at the giver's first point on the map, faded")
harness.tracksLowLevelQuests = false
harness.questsDone[1] = true
check(giverNames(1411) == "Grunt: After Done or Open / Wanted poster: Wanted poster",
    "quest givers: a quest done, the next one shows")
harness.questsInLog[7] = true
check(giverNames(1411) == "Grunt: After Done or Open" and giverNames(1412) == "",
    "quest givers: a quest in the log is not shown again; none on another map")
harness.questsDone[1], harness.questsInLog[7] = nil, nil
local minimapPins, zoneMapGrain = pageRow("Minimap", "Dungeon pins"), pageRow("Zone map", "Map grain")
check(minimapPins and minimapPins.setting.variableTable == mapSettings.minimap
    and minimapPins.setting.variableName == "VagrantMaps_minimap_dungeonPins"
    and zoneMapGrain and zoneMapGrain.setting.variableTable == mapSettings.zoneMap
    and pageRow("Wireframe map", "Icons") and not pageRow("Wireframe map", "Climb paths")
    and not pageRow("Vagrant Maps", "Dungeon pins") and pageRow("Vagrant Maps", "Shared settings")
    and pageRow("Minimap", "Cave inside") and pageRow("Zone map", "Cave look") and pageRow("Zone map", "Lock"),
    "settings pages: Shared off, each map's page has its own rows")
check(addon.MapSettings("zoneMap") == mapSettings.zoneMap, "map settings: Shared off, a map reads its own")
VagrantMapsDB.sharedSettings = true
check(pageRow("Minimap", "Dungeon pins"), "settings pages: a page on screen keeps its rows until drawn again")
for _, pageName in ipairs({ "Vagrant Maps", "Minimap", "Zone map", "Wireframe map" }) do drawPage(pageName) end
local sharedPins = pageRow("Vagrant Maps", "Dungeon pins")
check(sharedPins and sharedPins.setting.variableTable == VagrantMapsDB and pageRow("Vagrant Maps", "Climb paths")
    and not pageRow("Minimap", "Dungeon pins") and not pageRow("Zone map", "Map grain")
    and not pageRow("Wireframe map", "Icons") and pageRow("Minimap", "On the minimap"),
    "settings pages: Shared on, the shared rows on the Vagrant Maps page, none on the maps' pages")
check(addon.MapSettings("zoneMap") == VagrantMapsDB, "map settings: Shared on, every map reads the shared ones")

-- Quests on the zone map: off by default, nothing added; each setting adds the game's own providers, with the
-- pin levels they need placed once.
local function zoneMapMixins()
    local names = {}
    for _, provider in ipairs(zoneMap.dataProviders) do
        if provider.mixinName then names[#names + 1] = provider.mixinName end
    end
    return table.concat(names, " ")
end
check(VagrantMapsDB.zoneMapQuests == false and VagrantMapsDB.zoneMapWaypoints == false and zoneMapMixins() == ""
    and #zoneMap.levelsManager.inserted == 0, "zone map quests: off by default, no providers added")
zoneMap:Show()
VagrantMapsDB.zoneMapQuests, VagrantMapsDB.zoneMapWaypoints = true, true
addon.RefreshZoneMapQuests()
local questProvider = zoneMap.dataProviders[#zoneMap.dataProviders - 2]
check(questProvider.mixinName == "QuestDataProviderMixin" and questProvider.shownCount == 1 and questProvider.refreshCount == 1,
    "zone map quests: added to the open zone map, shown and drawn at once")
local levels = zoneMap.levelsManager.definitions
check(zoneMapMixins() == "QuestDataProviderMixin WaypointLocationDataProviderMixin SuperTrackWaypointDataProviderMixin"
    and #zoneMap.levelsManager.inserted == 7 and levels.PIN_FRAME_LEVEL_ACTIVE_QUEST.range == 25
    and levels.PIN_FRAME_LEVEL_QUEST_OFFER.range == 10,
    "zone map quests: Quests and Waypoints on, their providers added and the quest pin levels placed")
VagrantMapsDB.zoneMapQuests, VagrantMapsDB.zoneMapQuestAreas, VagrantMapsDB.zoneMapQuestGivers = false, true, true
addon.RefreshZoneMapQuests()
check(zoneMapMixins() == "WaypointLocationDataProviderMixin SuperTrackWaypointDataProviderMixin QuestBlobDataProviderMixin"
    and zoneMap.dataProviders[#zoneMap.dataProviders].RefreshAllData == addon.QuestGiverDataProviderMixin.RefreshAllData
    and #zoneMap.levelsManager.inserted == 7,
    "zone map quests: Quests off removes its provider, Quest areas and Quest givers add theirs, the levels placed once")
VagrantMapsDB.zoneMapQuestAreas, VagrantMapsDB.zoneMapQuestGivers, VagrantMapsDB.zoneMapWaypoints = false, false, false
addon.RefreshZoneMapQuests()
check(#zoneMap.dataProviders == 1, "zone map quests: all off, none left but the walk map")
local function leftovers(callbacks)
    local count = 0
    for _, owners in pairs(callbacks) do
        for owner in pairs(owners) do if owner.mixinName then count = count + 1 end end
    end
    return count
end
check(questProvider.hiddenCount == 1 and leftovers(EventRegistry.callbacks) == 0 and leftovers(zoneMap.callbacks) == 0
    and #rawget(zoneMap, "blobPins") == 0,
    "zone map quests: removed from the open zone map, hidden, no callbacks or quest area pin left behind")
check(pageRow("Zone map", "Quests") and pageRow("Zone map", "Quest areas") and pageRow("Zone map", "Quest givers").setting
    and pageRow("Zone map", "Waypoints") and not pageRow("Minimap", "Quests"),
    "settings pages: the quest rows on the Zone map page, Quest givers a checkbox with QuestieDB")

-- Quest givers on the open zone map: a pin for each, redrawn when a quest is taken.
zoneMap.ScrollContainer.mapID = 1411
VagrantMapsDB.zoneMapQuestGivers = true
addon.RefreshZoneMapQuests()
local giverProvider = zoneMap.dataProviders[#zoneMap.dataProviders]
local firstPin = zoneMap.questGiverPins[1]
check(#zoneMap.questGiverPins == 2 and firstPin.frameLevelType == "PIN_FRAME_LEVEL_QUEST_OFFER"
    and firstPin.Icon.atlas == "QuestNormal" and firstPin.alpha == 1 and giverProvider.events.QUEST_ACCEPTED,
    "quest givers: on, a pin for each giver on the open zone map, at the quest offer level")
harness.questsInLog[7] = true
giverProvider:OnEvent("QUEST_ACCEPTED")
check(#zoneMap.questGiverPins == 1, "quest givers: a quest taken, its giver's pin goes")
firstPin = zoneMap.questGiverPins[1]
firstPin:OnMouseEnter()
check(GameTooltip.shown, "quest givers: hovering a pin shows the giver and its quests")
firstPin:OnMouseLeave()
VagrantMapsDB.zoneMapQuestGivers = false
addon.RefreshZoneMapQuests()
check(#zoneMap.dataProviders == 1 and not giverProvider.events.QUEST_ACCEPTED,
    "quest givers: off, its provider removed and its events let go")
harness.questsInLog[7] = nil

if failures > 0 then
    print(failures .. " test(s) failed")
    os.exit(1)
end
print("all tests passed")

-- Wayfarer Map, with stand-ins for the game.
-- From the repo root: tests/run_both.sh (or luajit tests/run.lua)
local harness = dofile("tests/stub.lua")
local failures = 0
local function check(condition, message)
    if condition then print("ok   " .. message) else failures = failures + 1; print("FAIL " .. message) end
end

harness.load()

-- Walk map: off by default, nothing over the minimap.
local function minimapChildren()
    local children = {}
    for _, frame in ipairs(harness.frames) do
        if frame.parent == Minimap then children[#children + 1] = frame end
    end
    return children
end
check(WayfarerMapDB.walkMap == false and WayfarerMapDB.zoneMapZoomOut == 3, "walk map: off by default, zone map 3x")
check(#minimapChildren() == 0, "walk map: off, nothing over the minimap")

-- On, in The Barrens: the picture over the minimap, the 9x13 tiles from our folder.
harness.mapID, harness.mapPosition = 1413, { 0.5, 0.5 }
WayfarerMapDB.walkMap = true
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
        if file and file:find("WayfarerMap\\Code\\Media\\WalkMap\\Zone1413_", 1, true) and texture.shown then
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
    "walk map: 117 tiles (9x13), from Code/Media/WalkMap or drawn as their flat color")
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
        if texture.shown and file and file:find("WalkMap\\Zone1413_", 1, true) then flatFiles = flatFiles + 1 end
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
check(WayfarerMapDB.dungeonPins == true, "dungeon pins: on by default")
walkOverlay.width = 140  -- the minimap: a cell gets a size
walkOverlay.scripts.OnUpdate()
local pins = shownPins()
check(#pins == 2 and pins[1].texture:find("dungeon.png", 1, true) and pins[2].texture:find("raid.png", 1, true),
    "dungeon pins: a dungeon and a raid pin on the minimap")
check(math.abs(pins[2].width / pins[1].width - 120 / 92) < 1e-9, "dungeon pins: a raid pin is bigger")
check(pins[1].points[1][1] == "CENTER" and pins[1].points[1][3] == "TOPLEFT"
    and math.abs(pins[1].points[1][4] / -pins[1].points[1][5] - 2) < 1e-9, "dungeon pins: centered on the entrance")
WayfarerMapDB.dungeonPins = false
walkOverlay.scripts.OnUpdate()
check(#shownPins() == 0, "dungeon pins: off, none drawn")
WayfarerMapDB.dungeonPins = true

-- Campfires: off by default; on, a fire pin per fire, under the dungeon pins, sized in yards.
local function shownFires()
    local fires = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("WalkMap\\fire.png", 1, true) then fires[#fires + 1] = texture end
        end
    end
    return fires
end
local shippedFires = barrensZone.fires
barrensZone.fires = { { row = 300, column = 400 } }
check(WayfarerMapDB.firePins == false and #shownFires() == 0, "campfires: off by default, none drawn")
WayfarerMapDB.firePins = true
walkOverlay.scripts.OnUpdate()
local fires = shownFires()
check(#fires == 1 and #shownPins() == 2, "campfires: on, a fire pin beside the dungeon pins")
check(math.abs(fires[1].width / shownPins()[1].width - (32 / barrensZone.cellSize) / 92) < 1e-9,
    "campfires: the pin is 32 yards wide")
WayfarerMapDB.firePins = false
walkOverlay.scripts.OnUpdate()
check(#shownFires() == 0 and #shownPins() == 2, "campfires: off again, the dungeon pins stay")
barrensZone.fires = shippedFires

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
check(WayfarerMapDB.caveSize == 1 and #caves == 1 and #shownPins() == 2, "caves: a cave pin beside the dungeon pins")
check(math.abs(caves[1].rotation - math.pi / 2) < 1e-9, "caves: turned the way the cave opens")
check(math.abs(caves[1].width / shownPins()[1].width - (35 / barrensZone.cellSize) / 92) < 1e-9,
    "caves: 35 yards wide at 100%")
check(shownPins()[1].rotation == 0, "caves: a dungeon pin reusing a texture is not turned")
WayfarerMapDB.caveSize = 2
walkOverlay.scripts.OnUpdate()
check(math.abs(shownCaves()[1].width / shownPins()[1].width - (70 / barrensZone.cellSize) / 92) < 1e-9,
    "caves: the Cave size slider at 200% doubles them")
WayfarerMapDB.caveSize = 1
barrensZone.caves = shippedCaves
walkOverlay.scripts.OnUpdate()

-- Cave insides: nothing until the player is indoors over a cave's floor; then the minimap fades to the
-- in-cave view (the outdoor picture fades out), and leaving fades it back.
local function shownCaveInsides(look)
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("WalkMap\\Zone1413_cave7_" .. look, 1, true) then found[#found + 1] = texture end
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
            if texture.shown and file and file:find("WalkMap\\Zone1413_%d") then return texture end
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
check(WayfarerMapDB.caveViewLook == 1, "cave insides: Rock by default")
local caveExits = shownCaveExits()
check(#caveExits == 2 and caveExits[1].alpha == 1 and math.abs(caveExits[1].rotation - math.pi / 2) < 1e-9
    and caveExits[1].points[1][5] == -(barrensZone.caveInsides[1].exits[1].row * caveView.width / 256)
    and math.abs(caveExits[2].rotation - math.pi * 1.5) < 1e-9
    and caveExits[2].points[1][5] == -(barrensZone.caveInsides[1].exits[2].row * caveView.width / 256),
    "cave insides: the ways out, the inverted cave pin at each mouth, turned as the cave pin")
local caveViewWidthOut = caveView.width
Minimap.zoom = 4  -- the game zooms its minimap in indoors, at once
walkOverlay.scripts.OnUpdate(walkOverlay, 0.2)
check(math.abs(caveView.width / caveViewWidthOut - math.sqrt(466.67 / 200)) < 1e-6,
    "cave insides: the game zoomed in, ours eases there: halfway in time, halfway in scale")
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
local outdoorPinWidth = 35 * WayfarerMapDB.caveSize * walkOverlay:GetWidth() / 466.67
check(math.abs(shownCaveExits()[1].width - outdoorPinWidth) < 1e-6
    and math.abs(caveView.width / caveViewWidthOut - 466.67 / 200) < 1e-6,
    "cave insides: the minimap zoomed in, the exit pins keep the outdoor cave pin size")
Minimap.zoom = 0
WayfarerMapDB.caveViewLook = 4
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(#shownCaveInsides("lantern") == 1 and #shownCaveInsides("rock") == 0, "cave insides: the Cave inside slider picks Lantern")
WayfarerMapDB.caveViewLook = 1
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
barrensZone.caveInsides = shippedCaveInsides
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)

-- Climb paths: off by default; on, one faded tile per climbTiles key over the picture tile of that key.
local function shownClimbTiles()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("WalkMap\\Zone1413_climb_", 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
local shippedClimbTiles = barrensZone.climbTiles
barrensZone.climbTiles = { ["1_2"] = true, ["3_4"] = true }
check(WayfarerMapDB.climbPaths == false and #shownClimbTiles() == 0, "climb paths: off by default, none drawn")
WayfarerMapDB.climbPaths = true
harness.addon.RefreshWalkMap()
local climbShown = shownClimbTiles()
check(#climbShown == 2 and climbShown[1].alpha == 0.45, "climb paths: on, a tile per key at 45% opacity")
local tileSize = climbShown[1].width
check(tileSize > 0 and climbShown[1].points[1][4] == 2 * tileSize and climbShown[1].points[1][5] == -tileSize,
    "climb paths: over the picture tile of the same key")
WayfarerMapDB.climbPathsOpacity = 1
harness.addon.RefreshWalkMap()
check(shownClimbTiles()[1].alpha == 1, "climb paths: the opacity slider fades them")
WayfarerMapDB.climbPaths, WayfarerMapDB.climbPathsOpacity = false, 0.45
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
WayfarerMapDB.zoneMapZoomOut = 5
harness.addon.RefreshWalkMap()
check(math.abs(zoneMapZoomOut() - 5) < 1e-6, "zone map: the slider sets 5x")

check(#shownPins(zoneLayer) == 2, "dungeon pins: on the zone map too")

-- Cave insides on the zone map: only while inside, in the Cave look slider's look (Depth by default).
local zoneColumn, zoneRow = harness.addon.PlayerCell(barrensZone, 1413)
barrensZone.caveInsides = { { index = 7, row = zoneRow - 50, column = zoneColumn - 60, size = 256,
    floorTop = zoneRow - 20, floorLeft = zoneColumn - 20, floorBottom = zoneRow + 20, floorRight = zoneColumn + 20 } }
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("hill") == 0, "cave insides: zone map, outdoors, no cave drawn")
harness.indoors = true
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(WayfarerMapDB.caveLook == 3 and #shownCaveInsides("hill") == 1, "cave insides: zone map, inside, the Hill look")
WayfarerMapDB.caveLook = 1
harness.addon.RefreshWalkMap()
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("cutaway") == 1 and #shownCaveInsides("hill") == 0, "cave insides: zone map, the Cutaway look")
WayfarerMapDB.caveLook = 3
harness.indoors = false
barrensZone.caveInsides = shippedCaveInsides
harness.addon.RefreshWalkMap()
barrensZone.dungeons = shippedDungeons

-- On the minimap: on by default; off hides the minimap overlay but leaves the zone map.
check(WayfarerMapDB.walkMapOnMinimap == true, "walk map: on the minimap by default")
WayfarerMapDB.walkMapOnMinimap = false
harness.addon.RefreshWalkMap()
check(not walkOverlay.shown and zoneLayer.shown,
    "walk map: on the minimap off, the game minimap shows, the zone map stays")
WayfarerMapDB.walkMapOnMinimap = true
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
check(WayfarerMapDB.walkMapGrain == 45 and #grainTextures() > 0 and grainTextures()[1].alpha == 0.45,
    "map grain: 45% by default, the grain at alpha 0.45")
WayfarerMapDB.walkMapGrain = 0
harness.addon.RefreshWalkMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
local grainHidden = true
for _, grain in ipairs(grainTextures()) do grainHidden = grainHidden and not grain.shown end
check(grainHidden, "map grain: 0%, no grain")
WayfarerMapDB.walkMapGrain = 100
harness.addon.RefreshWalkMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
check(grainTextures()[1].shown and grainTextures()[1].alpha == 1, "map grain: 100%, full strength")
WayfarerMapDB.walkMapGrain = 45

WayfarerMapDB.walkMap = false
harness.addon.RefreshWalkMap()
check(not walkOverlay.shown and not zoneLayer.shown and #zoneScroll.zoomLevels == 2,
    "walk map: off again, hidden on both maps, the game's own zoom")

-- Zone map size: the slider scales the whole zone map; the drag handle does too.
WayfarerMapDB.zoneMapSize = 1.5
harness.addon.ApplyZoneMapSize()
check(math.abs(zoneMap.scale - 1.5) < 1e-9, "zone map size: the slider scales the map")

local sizeHandle
for _, frame in ipairs(harness.frames) do
    if frame.parent == zoneMap and frame.scripts.OnMouseDown and frame.scripts.OnUpdate then sizeHandle = frame end
end
-- The map's left edge at 100 px, 400 px wide: grabbing its right edge keeps the size.
zoneMap.left, zoneMap.width, zoneMap.effectiveScale = 100, 400, 1
WayfarerMapDB.zoneMapSize = 1
harness.cursorX = 500
sizeHandle.scripts.OnMouseDown()
sizeHandle.scripts.OnUpdate()
check(math.abs(WayfarerMapDB.zoneMapSize - 1) < 1e-9, "zone map size: grabbing the handle keeps the size")
-- Dragging the right edge out to 700 px makes the map 1.5x the 400 px width.
harness.cursorX = 700
sizeHandle.scripts.OnUpdate()
check(math.abs(WayfarerMapDB.zoneMapSize - 1.5) < 1e-9 and math.abs(zoneMap.scale - 1.5) < 1e-9,
    "zone map size: dragging the handle out grows the map")
-- Past the range it clamps (200% at most).
harness.cursorX = 1300
sizeHandle.scripts.OnUpdate()
check(math.abs(WayfarerMapDB.zoneMapSize - 2) < 1e-9, "zone map size: clamped to 200%")
-- Letting go stops it: later cursor moves do nothing.
sizeHandle.scripts.OnMouseUp()
harness.cursorX = 300
sizeHandle.scripts.OnUpdate()
check(math.abs(WayfarerMapDB.zoneMapSize - 2) < 1e-9, "zone map size: letting go stops resizing")

-- Zone map tab: no game drag handler (an error on the map); the lock is the game's own.
check(#BattlefieldMapTab.dragButtons == 0, "zone map tab: the game's drag (an error on the map) is off")
BattlefieldMapOptions = { locked = true }
check(harness.addon.IsZoneMapLocked() == true, "zone map tab: locked, as in the game")
harness.addon.SetZoneMapLocked(false)
check(BattlefieldMapOptions.locked == false and harness.addon.IsZoneMapLocked() == false,
    "zone map tab: unlocking sets the game's lock")

-- Free map: off by default, no button on the zone map.
local freeMapButton
for _, frame in ipairs(harness.frames) do
    if frame.parent == zoneMap and frame.scripts.OnEnter then freeMapButton = frame end
end
check(WayfarerMapDB.freeMap == false and freeMapButton and not freeMapButton.shown,
    "free map: off by default, its zone map button hidden")

-- On: the button left of the zone map's close button, the letter W by default.
WayfarerMapDB.freeMap = true
harness.addon.RefreshFreeMap()
local buttonPoint, buttonRelative, buttonRelativePoint = freeMapButton:GetPoint(1)
local buttonLetter = freeMapButton.fontStrings[1]
check(freeMapButton.shown and buttonPoint == "RIGHT" and buttonRelative == zoneMap.BorderFrame.CloseButton
    and buttonRelativePoint == "LEFT" and freeMapButton.strata == "HIGH",
    "free map: on, its button left of the zone map's close button, above the border")
check(buttonLetter.shown and buttonLetter.text == "W" and #freeMapButton.textures == 1,
    "free map: the button shows only W on its dark square")

-- A drag moves the button inside the zone map; the click that ends it doesn't open the free map.
zoneMap.width, zoneMap.height, zoneMap.left, zoneMap.top = 300, 200, 100, 500
freeMapButton.scripts.OnMouseDown(freeMapButton)
freeMapButton.scripts.OnDragStart(freeMapButton)
freeMapButton.left, freeMapButton.top = 150, 460
freeMapButton.scripts.OnDragStop(freeMapButton)
freeMapButton.scripts.OnClick(freeMapButton)
local movedPoint, movedRelative, movedRelativePoint, movedX, movedY = freeMapButton:GetPoint(1)
check(movedPoint == "TOPLEFT" and movedRelative == zoneMap and movedRelativePoint == "TOPLEFT" and movedX == 50 and movedY == -40
    and WayfarerMapDB.freeMapButtonX == 50 and WayfarerMapDB.freeMapButtonY == -40 and not WayfarerMapDB.freeMapOpen,
    "free map: dragged, the button stays where dropped, the free map not opened")
freeMapButton.scripts.OnMouseDown(freeMapButton)
freeMapButton.scripts.OnDragStart(freeMapButton)
freeMapButton.left, freeMapButton.top = 500, 900
freeMapButton.scripts.OnDragStop(freeMapButton)
local _, _, _, clampedX, clampedY = freeMapButton:GetPoint(1)
check(clampedX == 300 - 22 and clampedY == 0, "free map: dropped outside, the button kept inside the zone map")
freeMapButton.scripts.OnMouseDown(freeMapButton)

-- A click: the free map instead of the zone map, the outline tiles of The Barrens around the player.
barrens.outlineTileSize, barrens.outlineTileRows, barrens.outlineTileColumns = 2048, 5, 7
barrens.outlineFlatTiles = { ["0_0"] = { 0, 0, 0, 0 } }
zoneMap:Show()
freeMapButton.scripts.OnClick(freeMapButton)
local freeMapFrame
for _, frame in ipairs(harness.frames) do
    if frame.parent == UIParent and frame.strata == "BACKGROUND" then freeMapFrame = frame end
end
freeMapFrame.width = 720
freeMapFrame.scripts.OnUpdate()
local outlineFiles, outlineFlat = 0, 0
for _, frame in ipairs(harness.frames) do
    for _, texture in ipairs(frame.textures) do
        local file = rawget(texture, "texture")
        if texture.shown and file and file:find("WalkMap\\Zone1413_outline_", 1, true) then outlineFiles = outlineFiles + 1 end
        if texture.shown and rawget(texture, "colorTexture") and texture.colorTexture[4] == 0 then outlineFlat = outlineFlat + 1 end
    end
end
check(freeMapFrame.shown and not zoneMap.shown and WayfarerMapDB.freeMapOpen == true,
    "free map: the button opens it and closes the zone map")
check(outlineFiles == 34 and outlineFlat == 1, "free map: its own 5x7 outline grid, 34 tiles from files, the flat one as its color")
check(freeMapFrame.backButton.shown, "free map: its Zone map button shows above it")
local backPoint = freeMapFrame.backButton.points[1]
check(backPoint[1] == "BOTTOM" and backPoint[2] == freeMapFrame and backPoint[3] == "TOP",
    "free map: the Zone map button sits on its top edge, clear of the gamepad UI")

-- A zone exported before the outlines: nothing drawn.
barrens.outlineTileSize = nil
freeMapFrame.scripts.OnUpdate()
check(not freeMapFrame.view.shown, "free map: no outlines for the zone, nothing drawn")
barrens.outlineTileSize = 2048
freeMapFrame.scripts.OnUpdate()

-- Shift+M opens the zone map: the free map gives way.
BattlefieldMap_ToggleUI()
check(zoneMap.shown and not freeMapFrame.shown and WayfarerMapDB.freeMapOpen == nil and not freeMapFrame.backButton.shown,
    "free map: Shift+M closes it")

-- Its Zone map button switches back.
freeMapButton.scripts.OnClick(freeMapButton)
freeMapFrame.backButton.scripts.OnClick()
check(zoneMap.shown and not freeMapFrame.shown, "free map: its Zone map button brings the zone map back")

-- The Free map arrow slider.
WayfarerMapDB.freeMapArrowSize = 48
harness.addon.RefreshFreeMap()
check(freeMapFrame.arrow.width == 48, "free map: the arrow slider sizes the arrow")

-- Off: no button, no free map.
freeMapButton.scripts.OnClick(freeMapButton)
WayfarerMapDB.freeMap = false
harness.addon.RefreshFreeMap()
check(not freeMapButton.shown and not freeMapFrame.shown, "free map: off, button and free map hidden")
barrens.outlineTileSize, barrens.outlineTileRows, barrens.outlineTileColumns, barrens.outlineFlatTiles = nil, nil, nil, nil


if failures > 0 then
    print(failures .. " test(s) failed")
    os.exit(1)
end
print("all tests passed")

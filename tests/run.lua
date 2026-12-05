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

-- Fog of war: on by default (Whole map off). Whole map on: every tile on the zone map, no fog.
local function zoneMapTiles()
    local plain, masked = {}, {}
    for _, texture in ipairs(zoneLayer.textures) do
        local file = rawget(texture, "texture")
        if texture.shown and (rawget(texture, "colorTexture") and texture ~= zoneLayer.textures[1]
            or file and file:find("WalkMap\\Zone1413_", 1, true)) then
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
check(WayfarerMapDB.wholeMap == false, "fog of war: on by default, Whole map off")
WayfarerMapDB.wholeMap = true
harness.addon.RefreshWalkMap()
local plainTiles, maskedTiles = zoneMapTiles()
check( #plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown,
    "fog of war: Whole map on, the 117 tiles, no fog")

-- Off: fog over the zone, our picture only under the discovered art. One area 300x200 at (100, 50):
-- two pieces of the game's 256 px tiles, 256x200 and 44x200, in 256x256 and 64x256 files.
harness.explored = { [1413] = { { offsetX = 100, offsetY = 50, textureWidth = 300, textureHeight = 200, fileDataIDs = { 11, 12 } },
    { offsetX = 600, offsetY = 300, textureWidth = 100, textureHeight = 100, fileDataIDs = { 13 }, isShownByMouseOver = true } } }
WayfarerMapDB.wholeMap = false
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
WayfarerMapDB.wholeMap = true
harness.addon.RefreshWalkMap()
plainTiles, maskedTiles = zoneMapTiles()
check(#plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown, "fog of war: Whole map back on, the whole picture")
WayfarerMapDB.wholeMap = false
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
check(WayfarerMapDB.freeMap == false and WayfarerMapDB.freeMapIcon == 11 and freeMapButton and not freeMapButton.shown,
    "free map: off by default, its zone map button hidden")

-- On: the button left of the zone map's close button, the letter W by default.
WayfarerMapDB.freeMap = true
harness.addon.RefreshFreeMap()
local buttonPoint, buttonRelative, buttonRelativePoint = freeMapButton:GetPoint(1)
local buttonIcon, buttonLetter = freeMapButton.textures[2], freeMapButton.fontStrings[1]
check(freeMapButton.shown and buttonPoint == "RIGHT" and buttonRelative == zoneMap.BorderFrame.CloseButton
    and buttonRelativePoint == "LEFT" and freeMapButton.strata == "HIGH",
    "free map: on, its button left of the zone map's close button, above the border")
check(buttonLetter.shown and buttonLetter.text == "W" and not buttonIcon.shown, "free map: the button shows W by default")

-- The Button icon slider: a game icon instead of the W.
WayfarerMapDB.freeMapIcon = 2
harness.addon.RefreshFreeMap()
check(buttonIcon.shown and not buttonLetter.shown and buttonIcon.texture == "Interface\\Icons\\Ability_Hunter_Pathfinding",
    "free map: Button icon 2 shows Pathfinding")
check(harness.addon.FREE_MAP_ICONS[#harness.addon.FREE_MAP_ICONS].name == "W"
    and #harness.addon.FREE_MAP_ICONS == 11,
    "free map: 11 icon choices, the last the letter W")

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

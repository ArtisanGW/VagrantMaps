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

-- Zone map tab: a top-left default spot, out from under the gamepad UI; no game drag handler.
local zoneTab = BattlefieldMapTab
check(#zoneTab.dragButtons == 0, "zone map tab: the game's drag (an error on the map) is off")
check(#zoneTab.points == 1 and zoneTab.points[1][1] == "CENTER" and zoneTab.points[1][3] == "TOPLEFT",
    "zone map tab: default spot top left")
-- A spot the player dragged it to stays.
zoneTab.points, zoneTab.userPlaced = { { "CENTER", UIParent, "BOTTOMLEFT", 500, 300 } }, true
harness.addon.PlaceZoneMapTab()
check(zoneTab.points[1][3] == "BOTTOMLEFT" and zoneTab.points[1][4] == 500, "zone map tab: a dragged spot stays")

if failures > 0 then
    print(failures .. " test(s) failed")
    os.exit(1)
end
print("all tests passed")

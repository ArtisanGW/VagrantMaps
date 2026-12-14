-- Vagrant Maps, with stand-ins for the game.
-- From the repo root: tests/run_both.sh (or luajit tests/run.lua)
local harness = dofile("tests/stub.lua")
local failures = 0
local function check(condition, message)
    if condition then print("ok   " .. message) else failures = failures + 1; print("FAIL " .. message) end
end

harness.load()
VagrantMapsDB.wireframeMapArrowSize = 40

-- A new player's settings: version 2, no look saved (the defaults show), one set of pins for every map.
check(VagrantMapsDB.settingsVersion == 2 and VagrantMapsDB.maps == nil and VagrantMapsDB.sharedSettings == nil
    and VagrantMapsDB.caveInsideLook == nil and VagrantMapsDB.buildingInsideLook == nil
    and VagrantMapsDB.fogOfWar == true,
    "settings: version 2 by default, no look saved, fog of war on")
local addon = harness.addon
check(addon.ChosenLook(addon.CAVE_VIEW_LOOKS, "caveInsideLook").file == "rock"
    and addon.ChosenLook(addon.BUILDING_VIEW_LOOKS, "buildingInsideLook").file == "open"
    and addon.ChosenLook(addon.DUNGEON_LOOKS, "dungeonInsideLook").file == "cutaway"
    and addon.ChosenLook(addon.CAVE_LOOKS, "zoneMapCaveLook").file == "hill",
    "looks: Rock, Open, Cutaway and the zone map's Hill by default")

-- Show on: the minimap, the zone map and the world map, each its own switch, all on by default.
local function showPaintedMapOn(minimap, zoneMap, worldMap)
    VagrantMapsDB.vagrantMapOnMinimap, VagrantMapsDB.vagrantMapOnZoneMap, VagrantMapsDB.worldMap = minimap, zoneMap, worldMap
end
local function minimapChildren()
    local children = {}
    for _, frame in ipairs(harness.frames) do
        if frame.parent == Minimap then children[#children + 1] = frame end
    end
    return children
end
local function shownMinimapChildren()
    local shown = 0
    for _, frame in ipairs(minimapChildren()) do
        if frame.shown then shown = shown + 1 end
    end
    return shown
end
check(VagrantMapsDB.vagrantMapOnMinimap == true and VagrantMapsDB.vagrantMapOnZoneMap == true and VagrantMapsDB.worldMap == true
    and VagrantMapsDB.walkMap == nil and VagrantMapsDB.zoneMapZoomOut == 3,
    "show on: the minimap, the zone map and the world map by default, zone map 3x")
check(addon.PaintsAnyMap() == true, "show on: every map on, a map painted")
for _, switches in ipairs({ { true, false, false }, { false, true, false }, { false, false, true } }) do
    showPaintedMapOn(switches[1], switches[2], switches[3])
    check(addon.PaintsAnyMap() == true, "show on: only " .. (switches[1] and "the minimap" or switches[2] and "the zone map"
        or "the world map") .. ", a map painted")
end
showPaintedMapOn(false, false, false)
harness.addon.RefreshVagrantMap()
check(addon.PaintsAnyMap() == false and shownMinimapChildren() == 0, "show on: every map off, nothing over the minimap")

-- On, in The Barrens: the picture over the minimap, the 9x13 tiles from our folder.
harness.mapID, harness.mapPosition = 1413, { 0.5, 0.5 }
showPaintedMapOn(true, true, true)
harness.addon.RefreshVagrantMap()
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
for _ in pairs(harness.addon.vagrantMapZones[1413].flatTiles) do barrensFlat = barrensFlat + 1 end
check(walkOverlay and walkOverlay.shown and walkView and walkView.shown, "Vagrant Map: on The Barrens, shown over the minimap")
check(walkTiles + barrensFlat == 117 and walkColors >= barrensFlat,
    "Vagrant Map: 117 tiles (9x13), from the Data pack or drawn as their flat color")
harness.mapID = 9999  -- a map we have no walk picture for
walkOverlay.scripts.OnUpdate()
check(not walkView.shown, "Vagrant Map: off our zones, nothing drawn")
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()
check(walkView.shown, "Vagrant Map: back on The Barrens, drawn again")

-- Between two zones on a flight (Moonglade to Thunder Bluff, TaxiPath 316's own spots): past the Zoram Strand the
-- player leaves every zone map's rectangle and the game names the continent. The zone whose picture lies under
-- them is drawn: the one picked last while it still holds them, else the one they are deepest in.
local function shownTilesOf(zoneID)
    local count = 0
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and not rawget(texture, "source") and file and file:find("VagrantMaps_Data\\Media\\Zone" .. zoneID .. "_", 1, true) then
                count = count + 1
            end
        end
    end
    return count
end
-- The tiles of a zone drawn as a neighbor, under the current zone's picture (VagrantMap.lua PlaceNeighbors).
local function shownNeighborTilesOf(zoneID)
    local count = 0
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and rawget(texture, "source") and file
                and file:find("VagrantMaps_Data\\Media\\Zone" .. zoneID .. "_", 1, true) then
                count = count + 1
            end
        end
    end
    return count
end
local function flyTo(worldX, worldY, worldMap)
    harness.worldPosition = worldX and { worldX, worldY, 0, worldMap }
    walkOverlay.scripts.OnUpdate()
end
harness.mapID = 1414  -- Kalimdor: no walk picture
flyTo(3419, 1919, 1)
check(walkView.shown and shownTilesOf(1440) > 0 and shownTilesOf(1442) == 0 and shownTilesOf(1420) == 0,
    "zone by place: the continent off the Zoram Strand, Ashenvale drawn (not Tirisfal Glades: the same yards on another world map)")
local ashenvaleZone = harness.addon.vagrantMapZones[1440]
local gapColumn, gapRow = harness.addon.PlayerCell(ashenvaleZone, 1440)
check(math.abs(gapColumn - ((ashenvaleZone.worldTop - 1919) / ashenvaleZone.cellSize - ashenvaleZone.firstColumn)) < 0.001
    and math.abs(gapRow - ((ashenvaleZone.worldTop - 3419) / ashenvaleZone.cellSize - ashenvaleZone.firstRow)) < 0.001,
    "zone by place: the player's cell from their world position")
flyTo(4300, 1231, 1)
check(shownTilesOf(1440) > 0 and shownTilesOf(1448) == 0, "zone by place: Ashenvale kept while its picture holds the player (Felwood is deeper)")
check(shownNeighborTilesOf(1448) > 0 and shownNeighborTilesOf(1440) == 0,
    "neighbors: Felwood's tiles lie under Ashenvale's where its picture reaches the minimap, not Ashenvale's own")
-- Just outside Orgrimmar's gate, in Durotar: the city's finer picture goes on around the player, under Durotar's,
-- or over it when it is an outdoor city's (drawnOverZone: clear outside its walls).
do
    local function orgrimmarNeighborSubLevels()
        local subLevels = {}
        for _, frame in ipairs(harness.frames) do
            for _, texture in ipairs(frame.textures) do
                local file = rawget(texture, "texture")
                if texture.shown and rawget(texture, "source") and file
                    and file:find("VagrantMaps_Data\\Media\\Zone1454_", 1, true) then
                    subLevels[rawget(texture, "subLevel")] = true
                end
            end
        end
        return subLevels
    end
    local orgrimmarZone = harness.addon.vagrantMapZones[1454]
    local drawnOverZone = orgrimmarZone.drawnOverZone
    local gameMapID, gameMapPosition = harness.mapID, harness.mapPosition
    harness.mapID, harness.mapPosition = 1411, { 0.4546, 0.1442 }  -- Durotar, world (1300, -4366)
    orgrimmarZone.drawnOverZone = nil
    flyTo(1300, -4366, 1)
    local under = orgrimmarNeighborSubLevels()
    orgrimmarZone.drawnOverZone = true
    walkOverlay.scripts.OnUpdate()
    local over = orgrimmarNeighborSubLevels()
    orgrimmarZone.drawnOverZone = drawnOverZone
    harness.mapID, harness.mapPosition = gameMapID, gameMapPosition
    check(shownTilesOf(1411) > 0 and under[-1] and not under[1] and over[1] and not over[-1],
        "neighbors: outside Orgrimmar's gate its picture lies under Durotar's, over it when drawnOverZone")
end
flyTo(3137, 2404, 1)
check(walkView.shown and shownTilesOf(1442) > 0 and shownTilesOf(1440) == 0, "zone by place: past Ashenvale's picture, Stonetalon Mountains drawn")
flyTo(3344, 2170, 1)
check(not walkView.shown, "zone by place: no picture under the player (open sea), nothing drawn")
flyTo(3419, 1919, 530)
check(not walkView.shown, "zone by place: a world map without pictures, nothing drawn")
flyTo(nil)
check(not walkView.shown, "zone by place: no world position (a dungeon), nothing drawn")
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()
check(walkView.shown and shownTilesOf(1413) > 0, "zone by place: back on a zone the game names, its picture")

-- Under the game minimap: outdoors on our zone the picture lies below the minimap (strata BACKGROUND), the game
-- stops drawing its ground and its own arrow shows in place of ours, so its blips show on the picture, indoors and
-- with Rotate minimap on too. Off our zones, with the Vagrant Map off and at logout the ground comes back.
local walkArrow
for _, frame in ipairs(harness.frames) do
    if frame.parent == walkView then
        for _, texture in ipairs(frame.textures) do
            if rawget(texture, "texture") == "Interface\\Minimap\\MinimapArrow" then walkArrow = texture end
        end
    end
end
local function underGameMinimap()
    return walkOverlay:GetFrameStrata() == "BACKGROUND" and harness.groundDrawn == false and not walkArrow.shown
end
check(walkArrow and underGameMinimap(), "under the game minimap: outdoors on our zone, the ground hidden, the game's arrow")
-- Rotate minimap on: the picture turns with the game minimap. Facing west (a quarter turn counterclockwise), a
-- tile due north of the player shows to its right, turned a quarter clockwise.
local function insideWalkOverlay(frame)
    while frame do
        if frame == walkOverlay then return true end
        frame = rawget(frame, "parent")
    end
end
-- The painted minimap tile (not a climb path tile) at that tile row and column.
local function minimapTileAt(tileRow, tileColumn)
    for _, frame in ipairs(harness.frames) do
        if insideWalkOverlay(frame) then
            for _, texture in ipairs(frame.textures) do
                local file = rawget(texture, "texture") or ""
                if texture.shown and texture.tileRow == tileRow and texture.tileColumn == tileColumn
                    and not file:find("climb_", 1, true) then
                    return texture
                end
            end
        end
    end
end
local barrensZone = harness.addon.vagrantMapZones[1413]
local barrensColumn, barrensRow = harness.addon.PlayerCell(barrensZone, 1413)
local tileRow = math.floor(barrensRow / barrensZone.tileSize) - 1
local tileColumn = math.floor(barrensColumn / barrensZone.tileSize)
-- The tile's middle from the player, in px: right and up on the map.
local function tileFromPlayer()
    local tile = minimapTileAt(tileRow, tileColumn)
    local pixelsPerCell = (tile.width - 1) / barrensZone.tileSize
    return ((tileColumn + 0.5) * barrensZone.tileSize - barrensColumn) * pixelsPerCell,
        (barrensRow - (tileRow + 0.5) * barrensZone.tileSize) * pixelsPerCell
end
-- The stub's overlay has no size (it fills the minimap): give it one, so the picture has a scale.
local overlayWidthBefore = rawget(walkOverlay, "width")
walkOverlay.width = 140
harness.cvars.rotateMinimap, harness.facing = "1", math.pi / 2
walkOverlay.scripts.OnUpdate()
local turnedTile = minimapTileAt(tileRow, tileColumn)
local northRight, northUp = tileFromPlayer()
local turnedPoint = turnedTile.points[#turnedTile.points]
check(underGameMinimap() and northUp > 0 and turnedPoint[1] == "CENTER" and turnedPoint[3] == "CENTER"
    and math.abs(turnedPoint[4] - northUp) < 1e-6 and math.abs(turnedPoint[5] + northRight) < 1e-6
    and math.abs(turnedTile.rotation + math.pi / 2) < 1e-9,
    "Rotate minimap on, facing west: under the game minimap, the north tile to the player's right, turned with it")
harness.cvars.rotateMinimap, harness.facing = "0", 0
walkOverlay.width = overlayWidthBefore
walkOverlay.scripts.OnUpdate()
local uprightTile = minimapTileAt(tileRow, tileColumn)
check(underGameMinimap() and uprightTile and uprightTile.rotation == 0,
    "under the game minimap: Rotate minimap off, north up again")
harness.indoors = true
walkOverlay.scripts.OnUpdate()
check(underGameMinimap(), "under the game minimap: indoors too (the innkeeper shows)")
harness.indoors = false
harness.mapID = 9999
walkOverlay.scripts.OnUpdate()
check(harness.groundDrawn == true and not walkView.shown, "under the game minimap: off our zones, the game's ground back")
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()
harness.fire("PLAYER_LOGOUT")
check(harness.groundDrawn == true, "under the game minimap: the ground put back at logout")
walkOverlay.scripts.OnUpdate()
VagrantMapsDB.vagrantMapOnMinimap = false
harness.addon.RefreshVagrantMap()
check(harness.groundDrawn == true and not walkOverlay.shown, "under the game minimap: minimap off, the ground back")
VagrantMapsDB.vagrantMapOnMinimap = true
harness.addon.RefreshVagrantMap()
check(underGameMinimap(), "under the game minimap: minimap on again, under it")

-- The mask follows the minimap's shape (the global GetMinimapShape a minimap reshaper sets): round, square on a
-- square minimap, round again, each picked up on the next frame and set only when the shape changed.
do
    local walkMask = walkView.textures[1].masks[1]
    local maskSets = 0
    local maskSetTexture = walkMask.SetTexture
    walkMask.SetTexture = function(self, ...)
        maskSets = maskSets + 1
        return maskSetTexture(self, ...)
    end
    walkOverlay.scripts.OnUpdate()
    check(walkMask.texture == "Interface\\CharacterFrame\\TempPortraitAlphaMask" and maskSets == 0,
        "minimap shape: no GetMinimapShape, the round mask, not set again")
    GetMinimapShape = function() return "ROUND" end
    walkOverlay.scripts.OnUpdate()
    check(walkMask.texture == "Interface\\CharacterFrame\\TempPortraitAlphaMask" and maskSets == 0,
        "minimap shape: ROUND, the round mask kept")
    GetMinimapShape = function() return "SQUARE" end
    walkOverlay.scripts.OnUpdate()
    walkOverlay.scripts.OnUpdate()
    check(walkMask.texture == "Interface\\Buttons\\WHITE8X8" and walkMask.wrap[1] == "CLAMP" and walkMask.wrap[2] == "CLAMP"
        and maskSets == 1, "minimap shape: SQUARE, a square mask, clamped (no faded edge), set once")
    -- A square minimap turned (Rotate minimap) shows its corners in any direction: the neighbors are looked for
    -- sqrt(2) times as far. North up, as far as on a round one. Ashenvale, Felwood's tiles near.
    local function neighborTilesShown(square, rotate)
        GetMinimapShape = square and function() return "SQUARE" end or nil
        harness.cvars.rotateMinimap, harness.facing = rotate and "1" or "0", rotate and 0.3 or 0
        walkOverlay.scripts.OnUpdate()
        local count = 0
        for _, frame in ipairs(harness.frames) do
            for _, texture in ipairs(frame.textures) do
                if texture.shown and rawget(texture, "source") then count = count + 1 end
            end
        end
        return count
    end
    harness.mapID, walkOverlay.width = 1414, 140
    harness.worldPosition = { 3900, 1231, 0, 1 }
    local roundTurned, squareTurned = neighborTilesShown(false, true), neighborTilesShown(true, true)
    local roundNorthUp, squareNorthUp = neighborTilesShown(false, false), neighborTilesShown(true, false)
    check(squareTurned > roundTurned and squareNorthUp == roundNorthUp,
        "minimap shape: a turned square minimap gets the neighbor tiles in its corners, north up as many as a round one")
    harness.mapID, harness.worldPosition, walkOverlay.width = 1413, nil, overlayWidthBefore
    GetMinimapShape = function() return "SQUARE" end
    walkOverlay.scripts.OnUpdate()
    maskSets = 1
    GetMinimapShape = nil
    walkOverlay.scripts.OnUpdate()
    check(walkMask.texture == "Interface\\CharacterFrame\\TempPortraitAlphaMask"
        and walkMask.wrap[1] == "CLAMPTOBLACKADDITIVE" and maskSets == 2, "minimap shape: reshaper gone, round again")
    walkMask.SetTexture = nil
end

-- A flat tile (open sea, empty backdrop) is not shipped: its color is drawn instead of a file.
local flatZone = setmetatable({ flatTiles = { ["0_0"] = { 0.2, 0.4, 0.6, 1 } } }, { __index = harness.addon.vagrantMapZones[1413] })
harness.addon.vagrantMapZones[9998] = flatZone
harness.mapID = 9998
walkOverlay.scripts.OnUpdate()
local flatColors, flatFiles = 0, 0
for _, frame in ipairs(harness.frames) do
    for _, texture in ipairs(frame.textures) do
        if texture.shown and rawget(texture, "colorTexture") and texture.colorTexture[3] == 0.6 then flatColors = flatColors + 1 end
        local file = rawget(texture, "texture")
        if texture.shown and not rawget(texture, "source") and file and file:find("VagrantMaps_Data\\Media\\Zone1413_", 1, true) then flatFiles = flatFiles + 1 end
    end
end
check(flatColors == 1 and flatFiles == 116, "Vagrant Map: a flat tile is drawn as its color, the other 116 from files")
harness.addon.vagrantMapZones[9998] = nil
harness.mapID = 1413
walkOverlay.scripts.OnUpdate()

-- Dungeons and raids: on by default, the painted mark centered on each entrance, a raid's bigger; off hides them.
local shippedDungeons = barrensZone.dungeons
barrensZone.dungeons = { { row = 100, column = 200, kind = "dungeon" }, { row = 50, column = 60, kind = "raid" } }
local function shownPins(parent)
    local pins = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and (parent == nil or frame == parent) and file
                and (file:find("VagrantMap\\dungeon.png", 1, true) or file:find("VagrantMap\\raid.png", 1, true)) then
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
-- Icons: Game by default, the game's lit arch for a dungeon and the player's faction crest for a raid
-- (their marks as big as the painted ones). Painted for the tests after.
local gameDungeons, gameRaids = shownAtlas("Delves-Bountiful"), shownAtlas("HordeAssaultsMapBanner")
check(VagrantMapsDB.iconStyle == 1 and #gameDungeons == 1 and #gameRaids == 1 and #shownPins() == 0
    and math.abs(gameDungeons[1].width / gameRaids[1].width - (92 * 0.64) / (120 * 0.55)) < 1e-9,
    "icons: Game by default, the game's arch for a dungeon, the Horde crest for a raid")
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
            if texture.shown and file and (file:find("VagrantMap\\cooking_fire.png", 1, true) or file:find("VagrantMap\\campfire.png", 1, true)) then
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
            if texture.shown and file and file:find("VagrantMap\\cave.png", 1, true) then caves[#caves + 1] = texture end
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
    "icons: Game, the game's cave icon, upright, 1.3x the painted picture")
VagrantMapsDB.iconStyle = 2
barrensZone.caves = shippedCaves
walkOverlay.scripts.OnUpdate()

-- Cave insides: nothing until the player is indoors over a cave's floor; then the minimap fades to the
-- in-cave view (the outdoor picture fades out), and leaving fades it back.
-- The shown pictures of cave 7 in a look, from its pack: Rock from the Caves pack (Data), the others from CaveLooks
-- (Extras).
local function shownCaveInsides(look)
    local found = {}
    local folder = look == "rock" and "VagrantMaps_Caves" or "VagrantMaps_CaveLooks"
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find(folder .. "\\Media\\Zone1413_cave7_" .. look, 1, true) then found[#found + 1] = texture end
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
            if texture.shown and file and file:find("VagrantMap\\cave_exit.png", 1, true) then found[#found + 1] = texture end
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
VagrantMapsDB.seamlessTransition = true
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
check(firstTile().alpha == 1 and math.abs(caveView.alpha - 0.75) < 1e-9, "seamless transition: the outdoors stays under the cave view, no dip")
VagrantMapsDB.seamlessTransition = false
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
local function shownCavePin()
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and texture.isCave and file and file:find("VagrantMap\\cave.png", 1, true) then return texture end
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
check(#shownCaveInsides("rock") == 1, "cave insides: Rock by default")
local caveExits = shownCaveExits()
check(#caveExits == 2 and caveExits[1].alpha == 1 and math.abs(caveExits[1].rotation - math.pi / 2) < 1e-9
    and caveExits[1].points[1][5] == -(barrensZone.caveInsides[1].exits[1].row * caveView.width / 256)
    and math.abs(caveExits[2].rotation - math.pi * 1.5) < 1e-9
    and caveExits[2].points[1][5] == -(barrensZone.caveInsides[1].exits[2].row * caveView.width / 256),
    "cave insides: the ways out, the inverted cave pin at each mouth, turned as the cave pin")
-- In a cave, as in a building: under the game minimap (its blips show), and with Rotate minimap on the cave view
-- and the exit pins turn with it. Facing west, a quarter turn clockwise.
harness.cvars.rotateMinimap, harness.facing = "1", math.pi / 2
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
local turnedExits = shownCaveExits()
local caveViewPoint = caveView.points[#caveView.points]
check(underGameMinimap() and caveViewPoint[2] == walkOverlay and caveViewPoint[3] == "CENTER"
    and math.abs(caveView.rotation + math.pi / 2) < 1e-9
    and math.abs(turnedExits[1].rotation) < 1e-9 and math.abs(turnedExits[2].rotation - math.pi) < 1e-9,
    "cave insides: under the game minimap, Rotate minimap turns the cave view and the exit pins")
harness.cvars.rotateMinimap, harness.facing = "0", 0
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
check(caveView.rotation == 0 and shownCaveExits()[1].points[1][3] == "TOPLEFT",
    "cave insides: Rotate minimap off, north up again")
VagrantMapsDB.iconStyle = 1
walkOverlay.scripts.OnUpdate(walkOverlay, 0)
local gameExits = shownAtlas("CaveUnderground-Down")
check(#shownCaveExits() == 0 and #gameExits == 2 and gameExits[1].rotation == 0,
    "icons: Game, the ways out are the game's cave-down icon, upright")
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
VagrantMapsDB.caveInsideLook = "lantern"
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(#shownCaveInsides("lantern") == 1 and #shownCaveInsides("rock") == 0,
    "cave insides: the Cave looks slider picks Lantern, from the CaveLooks pack")
-- A looks pack without this zone (the Data pack has it): the default look, no error.
local shippedCaveLooksPath = barrensZone.caveLooksTilePath
barrensZone.caveLooksTilePath = nil
walkOverlay.scripts.OnUpdate(walkOverlay, 1)
check(#shownCaveInsides("lantern") == 0 and #shownCaveInsides("rock") == 1,
    "cave insides: Lantern picked, the CaveLooks pack without this zone, the default Rock look")
barrensZone.caveLooksTilePath = shippedCaveLooksPath
VagrantMapsDB.caveInsideLook = nil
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
barrensZone.caveInsides = shippedCaveInsides
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)

-- Building insides: indoors over a building's floor box, the minimap fades to its in-building view, the ground
-- floor while the floor is unknown; the surround color around it.
local function shownBuildingInsides()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            local name = texture.shown and file and file:match("VagrantMaps_Building%a*\\Media\\Zone1413_(building%d+_[%w]+_%a+)$")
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
-- The Parchment look (BuildingLooks pack) for the building tests.
VagrantMapsDB.buildingInsideLook = "plan"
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
VagrantMapsDB.buildingInsideLook = "timber"
stepMinimap(1)
check(shownBuildingInsides()[1] == "building3_ground_timber", "building insides: the Building looks slider picks Timber")
VagrantMapsDB.buildingInsideLook = nil
stepMinimap(1)
check(shownBuildingInsides()[1] == "building3_ground_open", "building insides: none picked, the default Open look")
local shippedBuildingLooksPath = barrensZone.buildingLooksTilePath
barrensZone.buildingLooksTilePath = nil
VagrantMapsDB.buildingInsideLook = "timber"
stepMinimap(1)
check(shownBuildingInsides()[1] == "building3_ground_open",
    "building insides: Timber picked, the BuildingLooks pack without this zone, the default Open look")
barrensZone.buildingLooksTilePath = shippedBuildingLooksPath
VagrantMapsDB.buildingInsideLook = "plan"
stepMinimap(1)
-- Smooth entry: the outdoors and the pins on it stay around the building, the pins under its view go.
local shippedBuildingFires = barrensZone.fires
barrensZone.fires = { { row = playerRow + 2, column = playerColumn + 2 }, { row = playerRow + 30, column = playerColumn } }
VagrantMapsDB.firePins = true
stepMinimap(1)
check(#shownFires() == 2 and shownFires()[1].alpha == 0 and shownFires()[2].alpha == 0,
    "building insides: indoors, the fire pins fade with the outdoors")
VagrantMapsDB.seamlessTransition = true
stepMinimap(1)
aroundColor = walkView.textures[1].colorTexture
check(firstTile().alpha == 1 and math.abs(aroundColor[1] - 0.16) < 1e-9 and math.abs(aroundColor[3] - 0.19) < 1e-9,
    "seamless transition: in a building the outdoors stays, the background keeps its own color")
check(shownFires()[1].alpha == 0 and shownFires()[2].alpha == 1,
    "seamless transition: the pin under the building view is hidden, the one outdoors stays")
VagrantMapsDB.seamlessTransition = false
VagrantMapsDB.firePins = false
barrensZone.fires = shippedBuildingFires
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
-- The frames that watch for that (FlightFloor.lua, DungeonPosition.lua): no parent, no events, an OnUpdate.
local unaskedWatches = {}
for _, frame in ipairs(harness.frames) do
    if not rawget(frame, "parent") and not next(frame.events) and frame.scripts.OnUpdate then
        unaskedWatches[#unaskedWatches + 1] = frame
    end
end
local function watchUnasked(seconds)
    for _, watch in ipairs(unaskedWatches) do watch.scripts.OnUpdate(watch, seconds) end
end
harness.superTrack = { questID = 840 }
harness.indoors = false
stepMinimap(1)
harness.indoors = true
stepMinimap(0.1)
local shippedPosition = harness.mapPosition
harness.mapPosition = nil
stepMinimap(0.2)
watchUnasked(0.2)
check(harness.superTrack.pinType == Enum.SuperTrackingMapPinType.TaxiNode, "building floors: unasked 0.2 s, still tracked")
stepMinimap(0.4)
watchUnasked(0.4)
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
harness.addon.RefreshVagrantMap()
local climbShown = shownClimbTiles()
check(#climbShown == 2 and climbShown[1].alpha == 0.45, "climb paths: on, a tile per key at 45% opacity")
local tileSize = climbShown[1].width
check(tileSize > 0 and climbShown[1].points[1][4] == 2 * tileSize and climbShown[1].points[1][5] == -tileSize,
    "climb paths: over the picture tile of the same key")
VagrantMapsDB.climbPathsOpacity = 1
harness.addon.RefreshVagrantMap()
check(shownClimbTiles()[1].alpha == 1, "climb paths: the opacity slider fades them")
VagrantMapsDB.climbPaths, VagrantMapsDB.climbPathsOpacity = false, 0.45
harness.addon.RefreshVagrantMap()
check(#shownClimbTiles() == 0, "climb paths: off again, none drawn")
barrensZone.climbTiles = shippedClimbTiles

-- Colored trees: on by default; the Colored Trees pack's tile in place of the Data pack's where it has one.
local function shownPaintedTiles(pack)
    local count = 0
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find(pack .. "\\Media\\Zone1413_", 1, true) then count = count + 1 end
        end
    end
    return count
end
local dataTileCount = shownPaintedTiles("VagrantMaps_Data")
barrensZone.treeTilePath = "Interface\\AddOns\\VagrantMaps_Trees\\Media\\Zone1413_"
barrensZone.treeTiles = { ["1_2"] = true, ["3_4"] = true }
harness.addon.RefreshVagrantMap()
check(VagrantMapsDB.coloredTrees == true and shownPaintedTiles("VagrantMaps_Trees") == 2
    and shownPaintedTiles("VagrantMaps_Data") == dataTileCount - 2, "colored trees: on by default, 2 tiles from the pack")
VagrantMapsDB.coloredTrees = false
harness.addon.RefreshVagrantMap()
check(shownPaintedTiles("VagrantMaps_Trees") == 0 and shownPaintedTiles("VagrantMaps_Data") == dataTileCount,
    "colored trees: off, every tile from the Data pack")
VagrantMapsDB.coloredTrees = true
barrensZone.treeTiles, barrensZone.treeTilePath = nil, nil
harness.addon.RefreshVagrantMap()

-- Zone map: opens on the player, 3x farther out than the minimap (yards per screen pixel).
local zoneMap = harness.loadZoneMap(1002)
local zoneScroll = zoneMap.ScrollContainer
local barrens = harness.addon.vagrantMapZones[1413]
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
harness.addon.RefreshVagrantMap()
check(math.abs(zoneMapZoomOut() - 5) < 1e-6, "zone map: the slider sets 5x")

check(#shownPins(zoneLayer) == 2, "dungeon pins: on the zone map too")

-- Cave insides on the zone map: only while inside, in the Zone map cave look slider's look (Hill by default).
local zoneColumn, zoneRow = harness.addon.PlayerCell(barrensZone, 1413)
barrensZone.caveInsides = { { index = 7, row = zoneRow - 50, column = zoneColumn - 60, size = 256,
    floorTop = zoneRow - 20, floorLeft = zoneColumn - 20, floorBottom = zoneRow + 20, floorRight = zoneColumn + 20 } }
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("hill") == 0, "cave insides: zone map, outdoors, no cave drawn")
harness.indoors = true
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("hill") == 1, "cave insides: zone map, inside, the Hill look")
VagrantMapsDB.zoneMapCaveLook = "cutaway"
harness.addon.RefreshVagrantMap()
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("cutaway") == 1 and #shownCaveInsides("hill") == 0, "cave insides: zone map, the Cutaway look")
VagrantMapsDB.zoneMapCaveLook = nil
barrensZone.caveLooksTilePath = nil
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownCaveInsides("cutaway") == 0 and #shownCaveInsides("hill") == 0,
    "cave insides: zone map, the CaveLooks pack without this zone, no cave, no error")
barrensZone.caveLooksTilePath = shippedCaveLooksPath
harness.indoors = false
barrensZone.caveInsides = shippedCaveInsides
harness.addon.RefreshVagrantMap()

-- The building the player is inside: its floor plan on the zone map.
barrensZone.buildingInsides = { { index = 3, row = zoneRow - 40, column = zoneColumn - 40, size = 85.33,
    floorTop = zoneRow - 10, floorLeft = zoneColumn - 10, floorBottom = zoneRow + 10, floorRight = zoneColumn + 10,
    rooms = {}, nodes = {} } }
harness.indoors = true
harness.now = harness.now + 1
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
local planShown = shownBuildingInsides()
check(#planShown == 1 and planShown[1] == "building3_ground_cutaway", "building insides: zone map, inside, the Cutaway look")
barrensZone.buildingLooksTilePath = nil
harness.now = harness.now + 1
zoneLayer.scripts.OnUpdate(zoneLayer, 1)
check(#shownBuildingInsides() == 0, "building insides: zone map, the BuildingLooks pack without this zone, nothing, no error")
barrensZone.buildingLooksTilePath = shippedBuildingLooksPath
harness.indoors = false
barrensZone.buildingInsides = shippedBuildingInsides
harness.addon.RefreshVagrantMap()

-- Fog of war: on by default. Off: every tile on the zone map, no fog.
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
        if file and file:find("VagrantMap\\Fog\\Zone1413_color.png", 1, true) then return texture end
    end
end
check(VagrantMapsDB.fogOfWar == true, "fog of war: on by default")
VagrantMapsDB.fogOfWar = false
harness.addon.RefreshVagrantMap()
local plainTiles, maskedTiles = zoneMapTiles()
check( #plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown,
    "fog of war: off, the 117 tiles, no fog")

-- On: fog over the zone, our picture only under the discovered art. One area 300x200 at (100, 50):
-- two pieces of the game's 256 px tiles, 256x200 and 44x200, in 256x256 and 64x256 files.
harness.explored = { [1413] = { { offsetX = 100, offsetY = 50, textureWidth = 300, textureHeight = 200, fileDataIDs = { 11, 12 } },
    { offsetX = 600, offsetY = 300, textureWidth = 100, textureHeight = 100, fileDataIDs = { 13 }, isShownByMouseOver = true } } }
VagrantMapsDB.fogOfWar = true
harness.addon.RefreshVagrantMap()
plainTiles, maskedTiles = zoneMapTiles()
local fog = zoneMapFog()
local explorableMask = fog and rawget(fog, "masks") and fog.masks[1]
check(fog.shown and explorableMask and explorableMask.texture:find("Fog\\Zone1413_explorable.png", 1, true),
    "fog of war: on, the zone's fog, none where no map can be discovered")

-- Battlegrounds: on by default, their zones load (Warsong Gulch here: The Barrens' fields under 1460); off, they
-- don't. A battleground shows no fog: the game's maps have none there (The Barrens marked as one).
do
    -- Later tests hold the loaded zone tables: put them back after.
    local zonesBefore, instancesBefore = addon.vagrantMapZones, addon.dungeonInstances
    local dataZones = VagrantMapsPacks.Data.zones
    dataZones[1460] = dataZones[1413]
    addon.LoadPacks()
    check(VagrantMapsDB.battlegrounds == true and addon.vagrantMapZones[1460] and addon.vagrantMapZones[1460].battleground
        and not addon.vagrantMapZones[1413].battleground, "battlegrounds: on by default, Warsong Gulch loaded as one")
    VagrantMapsDB.battlegrounds = false
    addon.LoadPacks()
    check(addon.vagrantMapZones[1460] == nil and addon.vagrantMapZones[1413], "battlegrounds: off, Warsong Gulch not loaded")
    VagrantMapsDB.battlegrounds = true
    dataZones[1460] = nil
    addon.vagrantMapZones, addon.dungeonInstances = zonesBefore, instancesBefore
    zonesBefore[1413].battleground = true
    harness.addon.RefreshVagrantMap()
    check(not zoneMapFog().shown, "battlegrounds: no fog of war on their maps")
    zonesBefore[1413].battleground = nil
    harness.addon.RefreshVagrantMap()
end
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
do
    local firstCoords, secondCoords = maskList[1].texCoord, maskList[2].texCoord
    check(#maskList == 2 and maskList[1].texture == 11 and maskList[1].width == 256 and maskList[1].height == 200
        and maskList[1].points[1][4] == 100 and maskList[1].points[1][5] == -50
        and firstCoords[2] == 255.5 / 256 and firstCoords[4] == 199.5 / 256
        and maskList[2].texture == 12 and maskList[2].width == 44 and maskList[2].points[1][4] == 356
        and secondCoords[2] == 43.5 / 64,
        "fog of war: the game's art pieces as masks, cut to the art in their files; an area shown under the mouse left out")
end
-- Each copy cut to its piece and two fog mask texels around it (the mask's edge clamped, not faded: no
-- line of fog where two pieces meet, nor where the fog's own edge fades past a piece).
do
    local canvasWidth, canvasHeight = zoneMap.canvas:GetSize()
    local marginX, marginY = 2 * canvasWidth / 512, 2 * canvasHeight / 512
    local cut, reachesMargin = true, false
    for _, tile in ipairs(maskedTiles) do
        local mask = tile.masks[1]
        local pieceLeft, pieceTop = mask.points[1][4], -mask.points[1][5]
        local pieceRight, pieceBottom = pieceLeft + (mask.texture == 11 and 256 or 44), pieceTop + 200
        local left, top = tile.points[1][4], -tile.points[1][5]
        local coords = tile.texCoord
        if not (left >= pieceLeft - marginX - 1e-6 and top >= pieceTop - marginY - 1e-6
            and left + tile.width <= pieceRight + marginX + 1e-6 and top + tile.height <= pieceBottom + marginY + 1e-6
            and coords and coords[1] >= 0 and coords[2] <= 1 and coords[1] < coords[2] and coords[3] < coords[4]) then
            cut = false
        end
        if math.abs(top - (pieceTop - marginY)) < 1e-6 then reachesMargin = true end
end
check(cut and reachesMargin and maskList[1].wrap[1] == "CLAMP" and maskList[1].wrap[2] == "CLAMP",
    "fog of war: each copy cut to its piece and a margin, the piece's mask clamped at its edges")
end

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
harness.addon.RefreshVagrantMap()
local plainClimb, maskedClimb = zoneMapClimbTiles()
check(#plainClimb == 0 and #maskedClimb == 0, "climb paths: zone map, off, none drawn")
VagrantMapsDB.climbPaths = true
harness.addon.RefreshVagrantMap()
plainClimb, maskedClimb = zoneMapClimbTiles()
local fogLayer = rawget(zoneMapFog(), "layer")
check(#plainClimb == 117 and #maskedClimb == #maskedTiles and plainClimb[1].alpha == 0.45
    and plainClimb[1].layer == "BACKGROUND" and maskedClimb[1].layer == "ARTWORK" and fogLayer == "BORDER",
    "climb paths: zone map, on, under the fog with the picture, copies over each discovered copy")
VagrantMapsDB.climbPaths = false
barrensZone.climbTiles = shippedZoneClimbTiles
harness.addon.RefreshVagrantMap()

-- A new area discovered while the map is open: drawn at once.
zoneMap.dataProvider:OnShow()
check(zoneMap.dataProvider.layer.events.MAP_EXPLORATION_UPDATED and not zoneMap.events.MAP_EXPLORATION_UPDATED,
    "fog of war: listens for new discoveries while the zone map shows, on our own frame, not the map's")
harness.explored = nil
zoneMap.dataProvider.layer.onEvent(zoneMap.dataProvider.layer, "MAP_EXPLORATION_UPDATED")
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
zoneMap.dataProvider.layer.onEvent(zoneMap.dataProvider.layer, "MAP_EXPLORATION_UPDATED")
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
harness.addon.RefreshVagrantMap()
check(rawget(fogDetail, "texCoord") == nil, "fog of war: a canvas with no size yet, nothing placed")
zoneMap.canvas.width, zoneMap.canvas.height = 1002, 668
harness.addon.RefreshVagrantMap()
local coordinates = rawget(fogDetail, "texCoord")
check(coordinates and coordinates[2] == coordinates[2] and math.abs(coordinates[2] - 1002 / 590) < 1e-6,
    "fog of war: sized, the fog's washes placed")
VagrantMapsDB.fogOfWar = false
harness.addon.RefreshVagrantMap()
plainTiles, maskedTiles = zoneMapTiles()
check(#plainTiles == 117 and #maskedTiles == 0 and not zoneMapFog().shown, "fog of war: off again, the whole picture")
VagrantMapsDB.fogOfWar = true
barrensZone.dungeons = shippedDungeons

-- Show on: each switch turns only its own map. The minimap off leaves the zone map.
VagrantMapsDB.vagrantMapOnMinimap = false
harness.addon.RefreshVagrantMap()
check(not walkOverlay.shown and zoneLayer.shown and harness.groundDrawn == true,
    "show on: minimap off, the game minimap shows, the zone map stays")
VagrantMapsDB.vagrantMapOnMinimap = true
harness.addon.RefreshVagrantMap()
check(walkOverlay.shown, "show on: minimap back on, drawn again")
-- The zone map off leaves the minimap; the zone map gets the game's own wheel steps back.
VagrantMapsDB.vagrantMapOnZoneMap = false
harness.addon.RefreshVagrantMap()
check(walkOverlay.shown and not zoneLayer.shown and #zoneScroll.zoomLevels == 2,
    "show on: zone map off, the game zone map and its own zoom, the minimap stays")
VagrantMapsDB.vagrantMapOnZoneMap = true
harness.addon.RefreshVagrantMap()
check(zoneLayer.shown and #zoneScroll.zoomLevels > 2, "show on: zone map back on, drawn again with the extra wheel steps")
-- The world map (M) on The Barrens: the whole picture, no following; off, only it goes back to the game's.
do
    local worldMap = harness.loadWorldMap(1002)
    local worldScroll = worldMap.ScrollContainer
    local worldLayer
    for _, frame in ipairs(harness.frames) do
        if frame.parent == worldMap.canvas and frame.textures[1] then worldLayer = frame end
    end
    check(worldLayer and worldLayer.shown and not worldLayer.scripts.OnUpdate and #worldScroll.zoomLevels == 2,
        "show on: the world map painted, the game's own wheel steps (ours would taint it)")
    VagrantMapsDB.worldMap = false
    harness.addon.RefreshVagrantMap()
    check(not worldLayer.shown and #worldScroll.zoomLevels == 2 and walkOverlay.shown and zoneLayer.shown,
        "show on: world map off, the game world map, the minimap and the zone map stay")
    VagrantMapsDB.worldMap = true
    harness.addon.RefreshVagrantMap()
    check(worldLayer.shown, "show on: world map back on, drawn again")
    worldMap:Hide()
end

-- Off again: nothing over the minimap or on the zone map, the game's own wheel steps.
-- Map grain: one full-strength texture, its alpha the slider's percent; hidden at 0%.
local function grainTextures()
    local found = {}
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if file and file:find("VagrantMap\\grain_shade.png", 1, true) then found[#found + 1] = texture end
        end
    end
    return found
end
check(VagrantMapsDB.vagrantMapGrain == 45 and #grainTextures() > 0 and grainTextures()[1].alpha == 0.45,
    "map grain: 45% by default, the grain at alpha 0.45")
VagrantMapsDB.vagrantMapGrain = 0
harness.addon.RefreshVagrantMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
local grainHidden = true
for _, grain in ipairs(grainTextures()) do grainHidden = grainHidden and not grain.shown end
check(grainHidden, "map grain: 0%, no grain")
VagrantMapsDB.vagrantMapGrain = 100
harness.addon.RefreshVagrantMap()
walkOverlay.scripts.OnUpdate(walkOverlay, 0.1)
check(grainTextures()[1].shown and grainTextures()[1].alpha == 1, "map grain: 100%, full strength")
VagrantMapsDB.vagrantMapGrain = 45

showPaintedMapOn(false, false, false)
harness.addon.RefreshVagrantMap()
check(not walkOverlay.shown and not zoneLayer.shown and #zoneScroll.zoomLevels == 2,
    "show on: every map off, hidden on both maps, the game's own zoom")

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
barrens.groundTileSize, barrens.groundTileRows, barrens.groundTileColumns = 4096, 3, 4
barrens.groundFlatTiles = {}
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
local function wireframeTiles(kind)
    local count, alpha = 0, nil
    for _, frame in ipairs(harness.frames) do
        for _, texture in ipairs(frame.textures) do
            local file = rawget(texture, "texture")
            if texture.shown and file and file:find("VagrantMaps_Wireframe\\Media\\Zone1413_" .. kind .. "_", 1, true) then
                count, alpha = count + 1, texture.alpha
            end
        end
    end
    return count, alpha
end
local groundCount = wireframeTiles("ground")
local _, linesAlpha = wireframeTiles("outline")
check(groundCount == 0 and linesAlpha == 0.85, "wireframe map: by default no ground fill, the lines 85% strong")
VagrantMapsDB.wireframeMapGround, VagrantMapsDB.wireframeMapLines = 0.4, 0.6
harness.addon.RefreshWireframeMap()
wireframeMapFrame.scripts.OnUpdate()
local groundAlpha
groundCount, groundAlpha = wireframeTiles("ground")
_, linesAlpha = wireframeTiles("outline")
check(groundCount == 12 and groundAlpha == 0.4 and linesAlpha == 0.6,
    "wireframe map: Wireframe ground and lines sliders, its 3x4 ground grid 40% strong, the lines 60%")
VagrantMapsDB.wireframeMapGround, VagrantMapsDB.wireframeMapLines = 0, 0.85
harness.addon.RefreshWireframeMap()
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
    if texture.shown and file and (file:find("VagrantMap\\cave.png", 1, true) or file:find("VagrantMap\\dungeon.png", 1, true)) then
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


-- Data packs (format 2): each pack's pictures path in a field of its own, the looks packs' too.
do
    local barrensZone = addon.vagrantMapZones[1413]
    local packsLoaded = addon.DATA_FORMAT == 2
    for _, packName in ipairs(harness.PACKS) do packsLoaded = packsLoaded and addon.HasPack(packName) end
    check(packsLoaded, "packs: format 2, every pack of VagrantMapsData loaded")
    check(barrensZone.tilePath == "Interface\\AddOns\\VagrantMaps_Data\\Media\\Zone1413_"
        and barrensZone.caveTilePath == "Interface\\AddOns\\VagrantMaps_Caves\\Media\\Zone1413_"
        and barrensZone.buildingTilePath == "Interface\\AddOns\\VagrantMaps_Buildings\\Media\\Zone1413_"
        and barrensZone.outlineTilePath == "Interface\\AddOns\\VagrantMaps_Wireframe\\Media\\Zone1413_"
        and barrensZone.climbTilePath == "Interface\\AddOns\\VagrantMaps_Climb\\Media\\Zone1413_"
        and barrensZone.caveLooksTilePath == "Interface\\AddOns\\VagrantMaps_CaveLooks\\Media\\Zone1413_"
        and barrensZone.buildingLooksTilePath == "Interface\\AddOns\\VagrantMaps_BuildingLooks\\Media\\Zone1413_",
        "packs: each pack's pictures path in its own zone field")
    local someFloor = select(2, next(addon.dungeonInstances)).floors[1]
    check(someFloor.tilePrefix == "Interface\\AddOns\\VagrantMaps_Dungeons\\Media\\Floor" .. someFloor.id .. "_"
        and someFloor.looksTilePrefix == "Interface\\AddOns\\VagrantMaps_DungeonLooks\\Media\\Floor" .. someFloor.id .. "_",
        "packs: a dungeon floor's pictures path in the Dungeons pack and in the DungeonLooks pack")
    -- The downloads as tools/release_bundles.json of VagrantMapsData has them.
    local bundleFolders = { Data = {}, Extras = {}, DungeonLooks = {} }
    for _, info in ipairs(addon.PACKS) do
        if info.bundle then table.insert(bundleFolders[info.bundle], info.name) end
    end
    check(table.concat(bundleFolders.Data, ",") == "Data,Dungeons,Caves,Buildings,Climb"
        and table.concat(bundleFolders.Extras, ",") == "CaveLooks,BuildingLooks,CityLooks,Trees,Wireframe"
        and table.concat(bundleFolders.DungeonLooks, ",") == "DungeonLooks"
        and addon.BUNDLES.Data.link == "https://www.curseforge.com/wow/addons/vagrant-maps-data"
        and addon.BUNDLES.Extras.link == "https://www.curseforge.com/wow/addons/vagrant-maps-extras"
        and addon.BUNDLES.DungeonLooks.link == "https://www.curseforge.com/wow/addons/vagrant-dungeons-looks",
        "packs: Data, Dungeons, Caves, Buildings and Climb in Vagrant Maps Data, DungeonLooks its own, the rest in Extras, each its link")

    -- Settings pages: four, one set of rows for every map; no Minimap or Wireframe map page.
    local function pageLabels(pageName)
        local labels = {}
        for _, row in ipairs(harness.settingsPages[pageName]:GetInitializers()) do labels[#labels + 1] = row.label end
        return table.concat(labels, ", ")
    end
    local function pageRow(pageName, label)
        for _, row in ipairs(harness.settingsPages[pageName]:GetInitializers()) do
            if row.label == label then return row end
        end
    end
    local function registerSettingsAgain(packs)
        VagrantMapsPacks = packs
        addon.LoadPacks()
        addon.category = nil
        addon.RegisterSettings()
    end
    local installedPacks = VagrantMapsPacks
    local fullPacks = {}
    for name, pack in pairs(installedPacks) do fullPacks[name] = pack end
    fullPacks.Trees = { formatVersion = addon.DATA_FORMAT, mediaPath = "Interface\\AddOns\\VagrantMaps_Trees\\Media\\", zones = {} }
    registerSettingsAgain(fullPacks)
    check(pageLabels("Vagrant Maps") == "Show on, Show on minimap, Show on zone map, Show on world map, "
        .. "Looks, Colored trees, Building looks, Cave looks, City looks, "
        .. "Maps, Battlegrounds, Fog of war, City names, Map grain, OpenMap",
        "settings pages: Vagrant Maps, every pack installed, no Data row")
    check(pageLabels("Insides") == "Tunnels, Smooth entry, Building floors, Zone map cave look"
        and pageLabels("Pins and paths") == "Dungeons and raids, Cooking fires, Map campfires, Cave size, Icons, Climb paths, Paths opacity"
        and pageLabels("Zone map") == "Zoom out, Size, Lock, Wireframe map, Wireframe arrow, Wireframe lines, Wireframe ground",
        "settings pages: Insides, Pins and paths, Zone map")
    check(not harness.settingsPages.Minimap and not harness.settingsPages["Wireframe map"],
        "settings pages: no Minimap or Wireframe map page")
    local function isGreyed(row) return row.modifyPredicate ~= nil and row.modifyPredicate() == false end
    -- DungeonLooks is its own download, with no settings row yet: without it Extras counts as installed, no row asks for it.
    local withoutDungeonLooks = {}
    for name, pack in pairs(fullPacks) do withoutDungeonLooks[name] = pack end
    withoutDungeonLooks.DungeonLooks = nil
    registerSettingsAgain(withoutDungeonLooks)
    local asksForADownload = false
    for _, pageName in ipairs({ "Vagrant Maps", "Insides", "Pins and paths", "Zone map" }) do
        for _, row in ipairs(harness.settingsPages[pageName]:GetInitializers()) do
            if row.buttonText == "Get the addon" or row.buttonText == "Update" or isGreyed(row) and row.label ~= "OpenMap" then
                asksForADownload = true
            end
        end
    end
    check(addon.BundleState("Extras") == "loaded" and addon.BundleState("Data") == "loaded"
        and addon.BundleState("DungeonLooks") == nil and not asksForADownload,
        "packs: Extras without DungeonLooks counts as loaded, no Get the addon row, nothing greyed")
    local dungeonLooksPopup
    local showPopup = addon.Popup.Show
    addon.Popup.Show = function(options) dungeonLooksPopup = options end
    addon.ShowBundleLink("DungeonLooks")
    addon.Popup.Show = showPopup
    check(dungeonLooksPopup and dungeonLooksPopup.copyText == "https://www.curseforge.com/wow/addons/vagrant-dungeons-looks"
        and dungeonLooksPopup.text:find("To get Vagrant Maps Dungeon Looks:\n• ", 1, true),
        "packs: the Dungeon Looks popup gives its own link")
    registerSettingsAgain(fullPacks)
    check(pageRow("Vagrant Maps", "Colored trees").kind == "checkbox" and pageRow("Vagrant Maps", "Cave looks").kind == "slider"
        and not isGreyed(pageRow("Insides", "Zone map cave look")) and not isGreyed(pageRow("Zone map", "Wireframe map"))
        and pageRow("Pins and paths", "Dungeons and raids").setting.variableTable == VagrantMapsDB
        and pageRow("Pins and paths", "Dungeons and raids").setting.variableName == "VagrantMaps_dungeonPins",
        "settings pages: with Extras, the looks sliders and Colored trees, nothing greyed, one saved value per setting")
    local openMapRow = pageRow("Vagrant Maps", "OpenMap")
    check(openMapRow.kind == "button" and openMapRow.buttonText == "Addon not compatible" and isGreyed(openMapRow),
        "settings pages: OpenMap last, a button that can't be clicked")
    -- A tooltip's list follows a colon: every colon in a tooltip ends a line followed by bullets.
    local colonsRight = true
    for _, pageName in ipairs({ "Vagrant Maps", "Insides", "Pins and paths", "Zone map" }) do
        for _, row in ipairs(harness.settingsPages[pageName]:GetInitializers()) do
            for colon in (row.tooltip or ""):gmatch(":[^\n]?") do
                if colon ~= ":" or not row.tooltip:find(":\n• ") then colonsRight = false end
            end
            if (row.tooltip or ""):find("...", 1, true) then colonsRight = false end
        end
    end
    check(colonsRight, "settings pages: a colon in a tooltip only before a bullet list, no \"...\"")

    -- The look sliders: the look in use among every look, saved by its name.
    local buildingLooks = pageRow("Vagrant Maps", "Building looks")
    VagrantMapsDB.buildingInsideLook = "plan"
    check(buildingLooks.setting.getValue() == 2 and buildingLooks.options.maximum == 5
        and buildingLooks.options.formatter(3) == "Timber" and buildingLooks.tooltip:find("\n• Open (default)\n• Parchment\n", 1, true),
        "look sliders: Building looks, Parchment in use, five looks, Open the default")
    buildingLooks.setting.setValue(3)
    check(VagrantMapsDB.buildingInsideLook == "timber", "look sliders: the slider saves the look's name")
    check(not pageRow("Vagrant Maps", "Dungeon insides") and not pageRow("Vagrant Maps", "Dungeon looks"),
        "settings pages: no Dungeon insides or Dungeon looks row (on hold)")

    -- Without Vagrant Maps Extras: on the Vagrant Maps page a Get the addon button in place of each Extras row; on the
    -- other pages the rows greyed out. The looks fall back to the defaults, the choice kept.
    local dataPacks = {}
    for _, name in ipairs({ "Data", "Dungeons", "Caves", "Buildings", "Climb" }) do dataPacks[name] = installedPacks[name] end
    VagrantMapsDB.buildingInsideLook, VagrantMapsDB.dungeonInsideLook, VagrantMapsDB.caveInsideLook = "plan", "lamplit", "washes"
    registerSettingsAgain(dataPacks)
    local buttonsRight = true
    for _, label in ipairs({ "Colored trees", "Building looks", "Cave looks" }) do
        local row = pageRow("Vagrant Maps", label)
        if not (row.kind == "button" and row.buttonText == "Get the addon" and row.tooltip:find("Needs Vagrant Maps Extras", 1, true)) then
            buttonsRight = false
        end
    end
    check(buttonsRight and not pageRow("Vagrant Maps", "Data"),
        "without Extras: Get the addon in place of Colored trees and the looks sliders")
    local shownPopup
    local popupShow = addon.Popup.Show
    addon.Popup.Show = function(options) shownPopup = options end
    pageRow("Vagrant Maps", "Cave looks").onClick()
    addon.Popup.Show = popupShow
    check(shownPopup and shownPopup.copyText == "https://www.curseforge.com/wow/addons/vagrant-maps-extras"
        and shownPopup.text:find("To get Vagrant Maps Extras:\n• ", 1, true),
        "without Extras: the button's popup gives the Extras link")
    local zoneMapCaveLook, wireframeRow = pageRow("Insides", "Zone map cave look"), pageRow("Zone map", "Wireframe map")
    check(isGreyed(zoneMapCaveLook) and zoneMapCaveLook.tooltip:find("Needs Vagrant Maps Extras\nWithout it the zone map shows no cave.", 1, true)
        and zoneMapCaveLook.setting.getValue() == 3
        and isGreyed(wireframeRow) and isGreyed(pageRow("Zone map", "Wireframe arrow"))
        and isGreyed(pageRow("Zone map", "Wireframe lines")) and isGreyed(pageRow("Zone map", "Wireframe ground"))
        and not isGreyed(pageRow("Zone map", "Lock")),
        "without Extras: Zone map cave look and the Wireframe rows greyed out")
    VagrantMapsDB.wireframeMap = true
    check(wireframeRow.setting.getValue() == false and VagrantMapsDB.wireframeMap == true,
        "without Extras: the Wireframe map checkbox shows off and keeps the saved choice")
    VagrantMapsDB.wireframeMap = false
    check(addon.ChosenLook(addon.BUILDING_VIEW_LOOKS, "buildingInsideLook").file == "open"
        and addon.ChosenLook(addon.DUNGEON_LOOKS, "dungeonInsideLook").file == "cutaway"
        and addon.ChosenLook(addon.CAVE_VIEW_LOOKS, "caveInsideLook").file == "rock"
        and addon.ChosenLook(addon.CAVE_LOOKS, "zoneMapCaveLook") == nil
        and VagrantMapsDB.buildingInsideLook == "plan" and VagrantMapsDB.dungeonInsideLook == "lamplit",
        "without Extras: the default looks in use, the zone map's cave look none, the choices kept")
    registerSettingsAgain(installedPacks)
    check(addon.ChosenLook(addon.BUILDING_VIEW_LOOKS, "buildingInsideLook").file == "plan"
        and addon.ChosenLook(addon.DUNGEON_LOOKS, "dungeonInsideLook").file == "lamplit",
        "with Extras again: the chosen looks come back")
    VagrantMapsDB.buildingInsideLook, VagrantMapsDB.dungeonInsideLook, VagrantMapsDB.caveInsideLook = nil, nil, nil

    -- A pack of another format: Update in place of its row; a Data pack's, an Update row at the top.
    local outdatedPacks = {}
    for name, pack in pairs(installedPacks) do outdatedPacks[name] = pack end
    outdatedPacks.CaveLooks = setmetatable({ formatVersion = addon.DATA_FORMAT - 1 }, { __index = installedPacks.CaveLooks })
    outdatedPacks.Climb = setmetatable({ formatVersion = addon.DATA_FORMAT - 1 }, { __index = installedPacks.Climb })
    registerSettingsAgain(outdatedPacks)
    local partialZone = addon.vagrantMapZones[1413]
    local dataRow = harness.settingsPages["Vagrant Maps"]:GetInitializers()[1]
    check(partialZone.region and not partialZone.caveLooksTilePath and not partialZone.climbTiles
        and addon.PackState("CaveLooks") == "outdated" and addon.BundleState("Data") == "outdated",
        "packs: an outdated pack adds nothing to the zones")
    check(pageRow("Vagrant Maps", "Cave looks").buttonText == "Update" and dataRow.label == "Data" and dataRow.buttonText == "Update"
        and pageRow("Insides", "Zone map cave look").tooltip:find("Needs the new Vagrant Maps Extras", 1, true),
        "packs: Update for an outdated Extras pack, an Update row for an outdated Data pack")
    -- A Data-bundle pack missing (Caves): a Get the addon row for Vagrant Maps Data at the top.
    local withoutCaves = {}
    for name, pack in pairs(installedPacks) do withoutCaves[name] = pack end
    withoutCaves.Caves = nil
    registerSettingsAgain(withoutCaves)
    dataRow = harness.settingsPages["Vagrant Maps"]:GetInitializers()[1]
    check(addon.BundleState("Data") == nil and dataRow.label == "Data" and dataRow.buttonText == "Get the addon"
        and not dataRow.tooltip:find("out of date", 1, true),
        "packs: without the Caves pack, a Get the addon row for Vagrant Maps Data")
    -- Format 1 packs (Vagrant Maps 1.x): all outdated.
    local oldPacks = {}
    for name, pack in pairs(installedPacks) do oldPacks[name] = setmetatable({ formatVersion = 1 }, { __index = pack }) end
    VagrantMapsPacks = oldPacks
    addon.LoadPacks()
    check(addon.PackState("Data") == "outdated" and next(addon.vagrantMapZones) == nil, "packs: format 1 packs are outdated")

    -- No Data pack: no zones at all (the other packs only add to its zones).
    VagrantMapsPacks = { Caves = installedPacks.Caves }
    addon.LoadPacks()
    check(next(addon.vagrantMapZones) == nil, "packs: without the Data pack, no zones")

    -- At login, no zone to paint: one chat line naming the Data download and where its link is.
    local function loginLines()
        local lines = {}
        local testPrint = print
        print = function(line) lines[#lines + 1] = line end
        addon.category = nil
        harness.fire("PLAYER_LOGIN")
        print = testPrint
        return lines
    end
    local lines = loginLines()
    check(#lines == 1 and lines[1] == "Vagrant Maps: Vagrant Maps Data is missing. Its link is in Options > AddOns > Map > Vagrant Maps.",
        "login: without the Data pack, one chat line")
    VagrantMapsPacks = oldPacks
    addon.LoadPacks()
    lines = loginLines()
    check(#lines == 1 and lines[1]:find("Vagrant Maps Data is out of date.", 1, true), "login: format 1 packs, the line says out of date")
    VagrantMapsPacks = withoutCaves
    addon.LoadPacks()
    check(#loginLines() == 0, "login: zones to paint (only Caves missing), no chat line")
    registerSettingsAgain(installedPacks)
    check(#loginLines() == 0, "login: every pack installed, no chat line")
end

-- The zone map between two zones on a flight (probe, 2026-12-09): the game keeps the zone left behind while it
-- names the continent, then sets the continent when the zone name changes there. Ours shows the zone by place.
showPaintedMapOn(true, true, true)
harness.addon.RefreshVagrantMap()
local function zoneMapLayer()
    for _, frame in ipairs(harness.frames) do
        if frame.parent == zoneMap.canvas and frame.scripts.OnUpdate then return frame end
    end
end
harness.mapID, harness.mapPosition = 1440, { 0.9, 0.5 }
zoneMap:SetMapID(1440)
harness.mapID, harness.worldPosition = 1414, { 3419, 1919, 0, 1 }
zoneMapLayer().scripts.OnUpdate(zoneMapLayer(), 1)
local ashenvaleRegion = harness.addon.vagrantMapZones[1440].region
check(zoneMap:GetMapID() == 1440 and zoneMapLayer().shown
    and math.abs(zoneMap.ScrollContainer.panTarget[2] - (ashenvaleRegion.maxX - 3419) / (ashenvaleRegion.maxX - ashenvaleRegion.minX)) < 1e-9,
    "zone map by place: off the Zoram Strand, Ashenvale stays and follows the player's world position")
harness.worldPosition = { 3137, 2404, 0, 1 }
zoneMapLayer().scripts.OnUpdate(zoneMapLayer(), 1)
check(zoneMap:GetMapID() == 1442 and zoneMapLayer().shown, "zone map by place: past Ashenvale's picture, Stonetalon Mountains")
zoneMap:SetMapID(1414)
check(zoneMap:GetMapID() == 1442 and zoneMapLayer().shown, "zone map by place: the game sets the continent, back to the zone by place")
harness.worldPosition = { 3344, 2170, 0, 1 }
zoneMap:SetMapID(1414)
check(zoneMap:GetMapID() == 1414 and not zoneMapLayer().shown, "zone map by place: no picture under the player, the game's map stays")
harness.worldPosition = { 3137, 2404, 0, 1 }
VagrantMapsDB.vagrantMapOnZoneMap = false
zoneMap:SetMapID(1440)
zoneMap:SetMapID(1414)
check(zoneMap:GetMapID() == 1414, "zone map by place: zone map off, the game's map stays")
VagrantMapsDB.vagrantMapOnZoneMap = true
harness.mapID, harness.mapPosition, harness.worldPosition = 1413, { 0.5, 0.5 }, nil
zoneMap:SetMapID(1413)
zoneMapLayer().scripts.OnUpdate(zoneMapLayer(), 1)
check(zoneMap:GetMapID() == 1413 and zoneMapLayer().shown, "zone map by place: a zone the game names, its own map")

-- Preload: the files of every zone whose picture holds the player are held by textures nobody sees, so the
-- maps have them loaded when they turn to the next zone (the first time, the game drew nothing until loaded).
local function preloadFrame()
    for _, frame in ipairs(harness.frames) do
        if frame.parent == UIParent and frame.alpha == 0 and frame.scripts.OnUpdate and frame.width == 1 then return frame end
    end
end
local function preloadedFiles(pattern)
    local count = 0
    for _, texture in ipairs(preloadFrame().textures) do
        local file = rawget(texture, "texture")
        if file and file:find(pattern, 1, true) then count = count + 1 end
    end
    return count
end
local function tilesWithFile(zoneID)
    local zone, flat = harness.addon.vagrantMapZones[zoneID], 0
    for _ in pairs(zone.flatTiles or {}) do flat = flat + 1 end
    return zone.tileRows * zone.tileColumns - flat
end
showPaintedMapOn(true, true, true)
VagrantMapsDB.fogOfWar, VagrantMapsDB.coloredTrees = false, false
harness.addon.RefreshVagrantMap()
harness.mapID, harness.mapPosition, harness.worldPosition = 1442, { 0.3, 0.1 }, { 2728, 1917, 0, 1 }
preloadFrame().scripts.OnUpdate(preloadFrame(), 1)
check(preloadFrame().shown and preloadedFiles("Media\\Zone1442_") >= tilesWithFile(1442)
    and preloadedFiles("VagrantMaps_Data\\Media\\Zone1440_") == tilesWithFile(1440) and preloadedFiles("Zone1413_") == 0,
    "preload: at Stonetalon Peak, the tiles of Stonetalon Mountains and Ashenvale (its picture holds the player), not The Barrens")
check(preloadedFiles("_explorable.png") == 0, "preload: Fog of war off, no fog files")
VagrantMapsDB.fogOfWar = true
harness.addon.RefreshVagrantMap()
preloadFrame().scripts.OnUpdate(preloadFrame(), 1)
check(preloadedFiles("Zone1440_explorable.png") == 1 and preloadedFiles("Zone1442_color.png") == 1, "preload: Fog of war on, each zone fog files too")
harness.worldPosition = { 2000, 2800, 0, 1 }
preloadFrame().scripts.OnUpdate(preloadFrame(), 0.5)
check(preloadedFiles("VagrantMaps_Data\\Media\\Zone1440_") == tilesWithFile(1440), "preload: once a second, not every frame")
preloadFrame().scripts.OnUpdate(preloadFrame(), 0.5)
check(preloadedFiles("VagrantMaps_Data\\Media\\Zone1440_") == 0 and preloadedFiles("Media\\Zone1442_") >= tilesWithFile(1442),
    "preload: west in Stonetalon Mountains, Ashenvale let go")
harness.worldPosition = nil
showPaintedMapOn(false, false, true)
harness.addon.RefreshVagrantMap()
check(preloadFrame().shown, "preload: only the world map on, still preloaded")
showPaintedMapOn(false, false, false)
harness.addon.RefreshVagrantMap()
check(not preloadFrame().shown, "preload: every map off, nothing preloaded any more")
showPaintedMapOn(true, true, true)
VagrantMapsDB.fogOfWar = false
harness.mapID, harness.mapPosition = 1413, { 0.5, 0.5 }
harness.addon.RefreshVagrantMap()

-- A passage (Orgrimmar's gate tunnel) shows its view over the floor though the game says outdoors; a cave does not.
harness.indoors = false
VagrantMapsDB.tunnelViews = true
local passageZone, passageZoneID = harness.addon.CurrentZone()
local passageColumn, passageRow = harness.addon.PlayerCell(passageZone, passageZoneID)
local passageShipped = passageZone.caveInsides
for _, passage in ipairs({ false, true }) do
    passageZone.caveInsides = { { index = 7, row = passageRow - 50, column = passageColumn - 60, size = 256,
        floorTop = passageRow - 20, floorLeft = passageColumn - 20, floorBottom = passageRow + 20,
        floorRight = passageColumn + 20, passage = passage,
        exits = { { row = passageRow + 18, column = passageColumn, angle = 90 } } } }
    for _ = 1, 5 do walkOverlay.scripts.OnUpdate(walkOverlay, 0.2) end
    local views = {}
    for _, frame in ipairs(harness.frames) do
        if insideWalkOverlay(frame) then
            for _, texture in ipairs(frame.textures) do
                local file = rawget(texture, "texture")
                if texture.shown and file and file:find("Zone1413_cave7_", 1, true) then views[#views + 1] = texture end
            end
        end
    end
    check(passage == (#views == 1 and views[1].alpha > 0),
        "passage: outdoors to the game, its view " .. (passage and "shows" or "stays off for a cave"))
    if passage then check(#shownCaveExits() == 0, "passage: a tunnel shows no cave exit pin") end
end
-- A passage the game announces by name shows without the Tunnels setting while that name is the subzone.
VagrantMapsDB.tunnelViews = false
for _, announced in ipairs({ false, true }) do
    harness.subZone = announced and "Cleft of Shadow" or "Valley of Strength"
    passageZone.caveInsides = {}
    for _ = 1, 3 do walkOverlay.scripts.OnUpdate(walkOverlay, 0.2) end
    passageZone.caveInsides = { { index = 7, row = passageRow - 50, column = passageColumn - 60, size = 256,
        floorTop = passageRow - 20, floorLeft = passageColumn - 20, floorBottom = passageRow + 20,
        floorRight = passageColumn + 20, passage = true, subZone = "Cleft of Shadow", exits = {} } }
    for _ = 1, 5 do walkOverlay.scripts.OnUpdate(walkOverlay, 0.2) end
    local shown = false
    for _, frame in ipairs(harness.frames) do
        if insideWalkOverlay(frame) then
            for _, texture in ipairs(frame.textures) do
                local file = rawget(texture, "texture")
                if texture.shown and file and file:find("Zone1413_cave7_", 1, true) then shown = true end
            end
        end
    end
    check(shown == announced, "passage: " .. (announced and "the subzone is its name, it shows without Tunnels" or "another subzone, Tunnels off, it stays off"))
end
harness.subZone = nil
passageZone.caveInsides = passageShipped

-- Dungeon insides, on hold: the Dungeons pack's instances still load, but nothing finds the player's floor. Inside,
-- no floor, no flight master tracked, the game minimap.
local ragefire = harness.addon.dungeonInstances[389]
check(ragefire and ragefire.floors[1].id == 213 and #ragefire.floors[1].boxes > 0
    and ragefire.floors[1].tilePrefix == "Interface\\AddOns\\VagrantMaps_Dungeons\\Media\\Floor213_",
    "dungeon insides: the Dungeons pack's Ragefire Chasm, its floor's boxes and pictures path")
harness.superTrack, harness.navigationDistance = { questID = 840 }, 500
harness.mapID, harness.instanceID = nil, 389
for _ = 1, 30 do stepMinimap(0.02) end
check(harness.addon.DungeonZone() == nil and harness.addon.DungeonPlayerWorld() == nil
    and harness.superTrack.questID == 840 and harness.superTrack.pinType == nil and not walkView.shown,
    "dungeon insides: inside, no floor, nothing tracked, the game minimap")
harness.instanceID = nil
harness.superTrack, harness.navigationDistance, harness.mapID = { questID = 0 }, nil, 1413

-- Two holders: the distance goes only to the one holding, for its master.
local firstHolder, secondHolder = { OnRefused = function() end }, { OnRefused = function() end }
harness.navigationDistance = 500
harness.addon.HoldTracking(firstHolder, 6)
harness.addon.HoldTracking(secondHolder, 61)
check(harness.addon.HeldDistance(firstHolder) == nil and harness.addon.HeldDistance(secondHolder) == 500,
    "tracking hold: a holder that lost the tracking gets no distance")
harness.addon.ReleaseTracking(firstHolder)
check(harness.superTrack.pinID == 61, "tracking hold: the other holder releasing changes nothing")
harness.addon.ReleaseTracking(secondHolder)
check(harness.superTrack.questID == 0 and harness.superTrack.pinType == nil, "tracking hold: released")
harness.superTrack, harness.navigationDistance = { questID = 0 }, nil

-- Settings of Vagrant Maps 1.x (version 1): looks by slider step, Whole map, each map's own pins (VagrantMaps.lua
-- MigrateSettings), moved once to version 2.
do
    local savedSettings = VagrantMapsDB
    local function migrated(oldSettings)
        VagrantMapsDB = oldSettings
        return harness.addon.Settings()
    end
    local settings = migrated({ caveViewLook = 4, buildingViewLook = 2, dungeonLook = 2, caveLook = 1, wholeMap = true,
        dungeonPins = true, walkMapGrain = 45, sharedSettings = false,
        maps = { minimap = { dungeonPins = false, walkMapGrain = 70 }, zoneMap = { dungeonPins = true, walkMapGrain = 10 } } })
    check(settings.settingsVersion == 2 and settings.caveInsideLook == "lantern" and settings.buildingInsideLook == "timber"
        and settings.dungeonInsideLook == "lamplit" and settings.zoneMapCaveLook == "cutaway" and settings.fogOfWar == false,
        "migration: the looks by name, Whole map on is Fog of war off")
    check(settings.dungeonPins == false and settings.vagrantMapGrain == 70 and settings.maps == nil
        and settings.sharedSettings == nil and settings.caveViewLook == nil and settings.buildingViewLook == nil
        and settings.dungeonLook == nil and settings.caveLook == nil and settings.wholeMap == nil,
        "migration: Shared off, the minimap's own pins for every map, the old keys gone")
    settings = migrated({ buildingViewLook = 1, dungeonLook = 1, caveViewLook = 1, caveLook = 3, wholeMap = false,
        dungeonPins = true, sharedSettings = true, maps = { minimap = { dungeonPins = false } } })
    check(settings.buildingInsideLook == nil and settings.dungeonInsideLook == nil and settings.caveInsideLook == "rock"
        and settings.zoneMapCaveLook == "hill" and settings.fogOfWar == true and settings.dungeonPins == true,
        "migration: the old Parchment defaults leave the new defaults in use, Shared on keeps the shared pins")
    -- Out of range (a hand-edited or broken file): a look step past the list, an icon style past PIN_ICONS.
    settings = migrated({ caveViewLook = 6, dungeonLook = 9, maps = { minimap = { iconStyle = #harness.addon.PIN_ICONS + 1 } } })
    local drawn = pcall(harness.addon.RefreshVagrantMap)
    check(drawn and settings.caveInsideLook == nil and settings.dungeonInsideLook == nil and settings.iconStyle == 1
        and harness.addon.ChosenLook(harness.addon.CAVE_VIEW_LOOKS, "caveInsideLook").file == "rock",
        "migration: an old look step or icon style out of range, the defaults, no error")
    settings.buildingInsideLook, settings.fogOfWar = "washes", false
    settings = migrated(settings)
    check(settings.buildingInsideLook == "washes" and settings.fogOfWar == false and settings.settingsVersion == 2,
        "migration: once only, version 2 settings stay as they are")
    -- Redraw textures (walkMap) off: every map off, the world map too (in 1.x it needed both).
    settings = migrated({ walkMap = false, walkMapOnMinimap = true, worldMap = false })
    check(settings.walkMap == nil and settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == false
        and settings.worldMap == false and harness.addon.PaintsAnyMap() == false,
        "migration: Redraw textures off, the minimap, zone map and world map off")
    settings = migrated({ walkMap = false, walkMapOnMinimap = false, worldMap = true })
    check(settings.walkMap == nil and settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == false
        and settings.worldMap == false, "migration: Redraw textures off, World map on, the world map off")
    settings = migrated({ walkMap = true, walkMapOnMinimap = true, worldMap = false })
    check(settings.walkMap == nil and settings.vagrantMapOnMinimap == true and settings.vagrantMapOnZoneMap == true
        and settings.worldMap == false, "migration: Redraw textures on, the minimap and zone map on, World map off stays off")
    settings = migrated({ walkMap = true, walkMapOnMinimap = false })
    check(settings.walkMap == nil and settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == true
        and settings.worldMap == true, "migration: Redraw textures on, On the minimap off, only the zone map")
    -- A table already at version 2 that still has walkMap (moved by an earlier 2.0.0 build): moved all the same.
    settings = migrated({ settingsVersion = 2, walkMap = false, walkMapOnMinimap = true, worldMap = false, fogOfWar = false })
    check(settings.walkMap == nil and settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == false
        and settings.worldMap == false and settings.fogOfWar == false and settings.settingsVersion == 2,
        "migration: version 2 with Redraw textures, moved too, the rest kept")
    settings.vagrantMapOnZoneMap = true
    settings = migrated(settings)
    check(settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == true and settings.worldMap == false,
        "migration: once only, the Show on switches stay as set")
    -- Earlier releases saved the Vagrant Map keys as walkMap*: moved to the new keys, a new key already set kept.
    settings = migrated({ settingsVersion = 2, walkMapOnMinimap = false, walkMapOnZoneMap = false, walkMapGrain = 70,
        vagrantMapGrain = 20 })
    check(settings.vagrantMapOnMinimap == false and settings.vagrantMapOnZoneMap == false and settings.vagrantMapGrain == 20
        and settings.walkMapOnMinimap == nil and settings.walkMapOnZoneMap == nil and settings.walkMapGrain == nil,
        "migration: the walkMap keys moved to the Vagrant Map keys, the old keys gone, a set new key kept")
    VagrantMapsDB = savedSettings
end

-- Underground cities: Undercity's lowest level in the Cutaway look by default; up the lifts (the subzone Ruins of
-- Lordaeron) its ruins level; another City looks pick from City Looks. The zone map writes the quarters' names
-- (City names, on by default), the ruins level only its own; Ironforge's Commons at its hand-set spot.
do
    local function shownFiles(part)
        local count = 0
        for _, frame in ipairs(harness.frames) do
            for _, texture in ipairs(frame.textures) do
                local file = rawget(texture, "texture")
                if texture.shown and file and file:find(part, 1, true) then count = count + 1 end
            end
        end
        return count
    end
    local function shownNames()
        local names = {}
        for _, label in ipairs(zoneLayer.fontStrings) do
            if label.shown and label.text then names[label.text] = label end
        end
        return names
    end
    local before = { harness.mapID, harness.mapPosition, harness.worldPosition, harness.indoors, zoneScroll.mapID }
    harness.mapID, harness.mapPosition, harness.worldPosition = 1458, { 0.5236, 0.2383 }, { 1725.4, 370.9, 0, 0 }
    harness.indoors = true
    stepMinimap(1)
    check(shownFiles("VagrantMaps_Data\\Media\\Zone1458_") > 0 and shownFiles("Zone1458_city") == 0,
        "cities: Undercity, the lowest level in the Cutaway look")
    zoneMap:SetMapID(1458)
    local names = shownNames()
    check(VagrantMapsDB.cityNames == true and names["WAR\nQUARTER"] and names["SEWERS"] and names["WAR\nQUARTER"].fontSize == 10
        and not names["RUINS\nOF\nLORDAERON"], "cities: City names on by default, the quarters' names on the zone map")
    check(not names["THE"] and names["SEWERS"].fontSize == 9, "cities: side parts smaller, no \"the\"")
    WorldMapFrame:Show()
    WorldMapFrame:SetMapID(1458)
    local worldNames = {}
    for _, frame in ipairs(harness.frames) do
        if frame.parent == WorldMapFrame.canvas then
            for _, label in ipairs(frame.fontStrings) do
                if label.shown and label.text then worldNames[label.text] = label end
            end
        end
    end
    check(worldNames["WAR\nQUARTER"] and worldNames["WAR\nQUARTER"].fontSize == 28,
        "cities: on the world map the names bigger than on the zone map")
    WorldMapFrame:Hide()
    WorldMapFrame.ScrollContainer.width = UIParent.width / 2
    WorldMapFrame:Show()
    WorldMapFrame:SetMapID(1455)  -- redrawn (in game: the map's OnCanvasSizeChanged when its window resizes)
    WorldMapFrame:SetMapID(1458)
    check(worldNames["WAR\nQUARTER"].fontSize == 14,
        "cities: in a map window half the screen wide (the Gamepad UI's), the names half as big")
    WorldMapFrame:Hide()
    WorldMapFrame.ScrollContainer.width = UIParent.width
    harness.subZone = "Ruins of Lordaeron"
    stepMinimap(1)
    zoneLayer.scripts.OnUpdate(zoneLayer, 0.1)
    names = shownNames()
    check(shownFiles("VagrantMaps_Data\\Media\\Zone1458_cityruins_cutaway_") > 0 and names["RUINS\nOF\nLORDAERON"]
        and names["RUINS\nOF\nLORDAERON"].fontSize == 9 and not names["WAR\nQUARTER"],
        "cities: up the lifts, the ruins level and only its name, smaller")
    VagrantMapsDB.cityLook = "plan"
    stepMinimap(1)
    check(shownFiles("VagrantMaps_CityLooks\\Media\\Zone1458_cityruins_plan_") > 0, "cities: Parchment plan picked, from City Looks")
    VagrantMapsDB.cityNames = false
    harness.addon.RefreshVagrantMap()
    check(next(shownNames()) == nil, "cities: City names off, no names")
    VagrantMapsDB.cityNames, VagrantMapsDB.cityLook, harness.subZone = true, nil, nil
    harness.mapID, harness.mapPosition, harness.worldPosition = 1455, { 0.5, 0.5 }, { -4900, -960, 0, 0 }
    zoneMap:SetMapID(1455)
    check(shownNames()["COMMONS"] and shownNames()["HALL\nOF\nEXPLORERS"], "cities: Ironforge, The Commons named too")
    harness.mapID, harness.mapPosition, harness.worldPosition, harness.indoors = before[1], before[2], before[3], before[4]
    zoneMap:SetMapID(before[5])
    stepMinimap(1)
end

if failures > 0 then
    print(failures .. " test(s) failed")
    os.exit(1)
end
print("all tests passed")

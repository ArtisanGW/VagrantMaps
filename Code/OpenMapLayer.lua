-- The painted map over OpenMap's stitched world map (OpenMap, a map addon: its public OpenMapAPI, docs/api.md
-- there). A layer on the world map's canvas, above OpenMap's art, holds the picture tiles of the zones in view,
-- each placed by its corners in world yards (OpenMapAPI.CanvasFromWorldPos), so the same tiles serve as on our own
-- maps. Shown with the Show on world map setting (worldMap), once the view is zoomed in far enough for the
-- picture's detail to show; flat sea tiles are left out, OpenMap's own sea shows there. Needs OpenMap's API
-- version 2.
-- Each picture reaches past its zone's map (400 yards; a city's ends at its map), so the pictures of neighbours
-- overlap: each fades out over that ramp (four masks per zone, RAMP_PATH), and the smaller picture is drawn over the
-- larger. Climb paths and colored trees follow their settings; fog of war, caves, buildings and pins are not drawn
-- here.
local _, addon = ...

local MIN_API_VERSION = 2
-- Every picture fades out over at least this many yards at its edge (a city's picture ends at its map: no fade
-- otherwise). Not more: a longer one on a city (Ironforge, 660 yards across) puts all four edges on one tile.
local MIN_RAMP_YARDS = 200
local MAX_MASKS = 3  -- the game's limit of mask textures on one texture
-- Zoom of the OpenMap view (1: the whole world fits): the picture fades in from FADE_START_ZOOM to FADE_END_ZOOM.
local FADE_START_ZOOM, FADE_END_ZOOM = 6, 10

-- One ramp file per edge, alpha 0 at the picture's edge to 1 inside: the game ignores a mask's texture
-- coordinates (no turning or repeating it by SetTexCoord), so each edge needs its own file.
local RAMP_PATH = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\VagrantMap\\ramp_"
-- The draw layers the zones' pictures take, lowest first, 16 sublevels each: the game draws textures of one layer and
-- sublevel in no set order, so each zone in view gets its own two (picture, then climb paths), the larger zone lower.
local DRAW_LAYERS = { "BACKGROUND", "BORDER", "ARTWORK", "OVERLAY" }

local layer
local zoneMasks = {}  -- zone map ID -> { left, right, top, bottom } mask textures
local textures = {}      -- shown textures, reused: { picture tile, climb tile } pairs by index
local used = 0

local function OpenMap()
    local api = _G.OpenMapAPI
    if api and api.major == 1 and api.version >= MIN_API_VERSION then return api end
end

-- Whether OpenMap's stitched map is the world map now (VagrantMap.lua's own world map stands aside then).
function addon.OpenMapStitched()
    local api = OpenMap()
    return api ~= nil and api.IsStitched() == true
end

local function Layer()
    if layer then return layer end
    local canvas = WorldMapFrame and WorldMapFrame:GetCanvas()
    if not canvas then return end
    layer = CreateFrame("Frame", nil, canvas)
    layer:SetAllPoints(canvas)
    layer:Hide()
    return layer
end

-- A draw slot's layer and sublevel (slot 0: the lowest); past the last, the last.
local function DrawLayer(slot)
    slot = math.min(slot, #DRAW_LAYERS * 16 - 1)
    return DRAW_LAYERS[math.floor(slot / 16) + 1], slot % 16 - 8
end

-- The texture at index (kind 0: the picture tile, 1: the climb tile), in draw slot (DrawLayer).
local function Texture(index, kind, slot)
    local list = textures[index]
    if not list then
        list = {}
        textures[index] = list
    end
    local texture = list[kind]
    if not texture then
        texture = layer:CreateTexture()
        list[kind] = texture
    end
    texture:SetDrawLayer(DrawLayer(slot))
    return texture
end

-- The zone's picture on the canvas: its top left corner and size per cell, in canvas fractions (0-1, past it where
-- the view shows more); nil where OpenMap has no place for it.
local function PictureOnCanvas(api, zone, continent)
    local top = zone.worldTop
    local x1, y1 = top - zone.firstRow * zone.cellSize, top - zone.firstColumn * zone.cellSize
    local x2, y2 = x1 - zone.height * zone.cellSize, y1 - zone.width * zone.cellSize
    local left, upper = api.CanvasFromWorldPos(continent, x1, y1)
    local right, lower = api.CanvasFromWorldPos(continent, x2, y2)
    if not (left and right) then return end
    return left, upper, (right - left) / zone.width, (lower - upper) / zone.height
end

-- How long the fade at each side of the zone's picture is, in cells: how far the picture reaches past its map, at
-- least MIN_RAMP_YARDS (north is the top of the picture).
local function Ramps(zone)
    local region, top, size = zone.region, zone.worldTop, zone.cellSize
    local x1, y1 = top - zone.firstRow * size, top - zone.firstColumn * size
    local x2, y2 = x1 - zone.height * size, y1 - zone.width * size
    local least = MIN_RAMP_YARDS / size
    return {
        left = math.max((y1 - region.maxY) / size, least), right = math.max((region.minY - y2) / size, least),
        top = math.max((x1 - region.maxX) / size, least), bottom = math.max((region.minX - x2) / size, least),
    }
end

-- The four edge masks of a zone's picture, each a ramp from 0 at the picture's edge to 1 where its map starts,
-- then 1: past its own rectangle a mask goes on with its file's edge pixel (CLAMP).
local function MasksOf(mapID)
    local masks = zoneMasks[mapID]
    if not masks then
        masks = {}
        for _, edge in ipairs({ "left", "right", "top", "bottom" }) do
            masks[edge] = layer:CreateMaskTexture()
            masks[edge]:SetTexture(RAMP_PATH .. edge .. ".png", "CLAMP", "CLAMP")
        end
        zoneMasks[mapID] = masks
    end
    return masks
end

-- Puts each mask over its ramp: a strip along its edge of the zone's picture, ramp cells deep (x, y: the picture's
-- top left on the layer, width, height in pixels; cellWidth, cellHeight: a cell in pixels).
local function PlaceMasks(masks, ramp, x, y, width, height, cellWidth, cellHeight)
    local left, right = ramp.left * cellWidth, ramp.right * cellWidth
    local top, bottom = ramp.top * cellHeight, ramp.bottom * cellHeight
    local strips = {
        left = { x, y, left, height },
        right = { x + width - right, y, right, height },
        top = { x, y, width, top },
        bottom = { x, y + height - bottom, width, bottom },
    }
    for edge, mask in pairs(masks) do
        local strip = strips[edge]
        mask:ClearAllPoints()
        mask:SetPoint("TOPLEFT", layer, "TOPLEFT", strip[1], -strip[2])
        mask:SetSize(strip[3], strip[4])
    end
end

-- A tile gives up the masks of the zone it showed before.
local function ClearMasks(tile)
    for mask in pairs(tile.masks or {}) do tile:RemoveMaskTexture(mask) end
    tile.masks, tile.maskOwner = nil, nil
end

-- The tile's masks: the edges of the picture it reaches into the ramp of.
local function MaskTile(tile, masks, zone, ramp, tileRow, tileColumn)
    local first = { column = tileColumn * zone.tileSize, row = tileRow * zone.tileSize }
    local wanted = {
        left = ramp.left > 0 and first.column < ramp.left,
        right = ramp.right > 0 and first.column + zone.tileSize > zone.width - ramp.right,
        top = ramp.top > 0 and first.row < ramp.top,
        bottom = ramp.bottom > 0 and first.row + zone.tileSize > zone.height - ramp.bottom,
    }
    if tile.maskOwner ~= masks then ClearMasks(tile) end
    tile.maskOwner, tile.masks = masks, tile.masks or {}
    -- A tile reaching all four edges of a small picture gives up the last one (MAX_MASKS).
    local count = 0
    for _, edge in ipairs({ "left", "top", "right", "bottom" }) do
        if wanted[edge] then
            count = count + 1
            if count > MAX_MASKS then wanted[edge] = false end
        end
    end
    -- Removed first: the one that goes must be off before the one that comes is on, or the tile holds 4 for a moment.
    for edge, mask in pairs(masks) do
        if tile.masks[mask] and not wanted[edge] then
            tile:RemoveMaskTexture(mask)
            tile.masks[mask] = nil
        end
    end
    for edge, mask in pairs(masks) do
        if wanted[edge] and not tile.masks[mask] then
            tile:AddMaskTexture(mask)
            tile.masks[mask] = true
        end
    end
end

-- The zones, the largest picture first: a smaller one (a city) is drawn over the one it lies in.
local function ZonesBySize()
    local list = {}
    for mapID, zone in pairs(addon.vagrantMapZones or {}) do list[#list + 1] = { mapID = mapID, zone = zone } end
    table.sort(list, function(a, b)
        local sizeA, sizeB = a.zone.width * a.zone.height, b.zone.width * b.zone.height
        if sizeA ~= sizeB then return sizeA > sizeB end
        return a.mapID < b.mapID
    end)
    return list
end

local function Hide()
    for index = 1, #textures do
        for _, texture in pairs(textures[index]) do texture:Hide() end
    end
    used = 0
    if layer then layer:Hide() end
end

-- Fraction of the painted map to show at this zoom, 0-1.
local function FadeAt(zoom)
    return Clamp((zoom - FADE_START_ZOOM) / (FADE_END_ZOOM - FADE_START_ZOOM), 0, 1)
end

function addon.RefreshOpenMapLayer()
    local api = OpenMap()
    local settings = addon.Settings()
    local scroll = WorldMapFrame and WorldMapFrame.ScrollContainer
    if not (api and settings.worldMap and scroll and WorldMapFrame:IsShown() and api.IsStitched() and Layer()) then
        Hide()
        return
    end
    local _, _, zoom = api.GetView()
    local fade = zoom and FadeAt(zoom) or 0
    local canvasWidth, canvasHeight = layer:GetSize()
    local scrollLeft, scrollBottom, scrollWidth, scrollHeight = scroll:GetRect()
    if fade == 0 or canvasWidth == 0 or not scrollLeft then
        Hide()
        return
    end
    -- The scroll area in the layer's own pixels (from its left and top), for leaving out the tiles nobody sees.
    local scrollScale, layerScale = scroll:GetEffectiveScale(), layer:GetEffectiveScale()
    local layerLeft, layerTop = layer:GetLeft() * layerScale, layer:GetTop() * layerScale
    local viewLeft = (scrollLeft * scrollScale - layerLeft) / layerScale
    local viewRight = ((scrollLeft + scrollWidth) * scrollScale - layerLeft) / layerScale
    local viewTop = (layerTop - (scrollBottom + scrollHeight) * scrollScale) / layerScale
    local viewBottom = (layerTop - scrollBottom * scrollScale) / layerScale

    layer:SetFrameLevel((api.ArtTopLevel() or layer:GetFrameLevel()) + 1)
    layer:SetAlpha(fade)
    local climb = addon.Settings().climbPaths
    local climbOpacity = addon.Settings().climbPathsOpacity
    local index = 0
    local zonesShown = 0  -- the zones with a tile in view so far: each the next draw slots (DrawLayer)
    for _, entry in ipairs(ZonesBySize()) do
        local mapID, zone = entry.mapID, entry.zone
        local slot
        local continent = addon.ZoneWorldMap(mapID)
        local left, upper, cellWidth, cellHeight
        if continent then left, upper, cellWidth, cellHeight = PictureOnCanvas(api, zone, continent) end
        if left then
            local tileWidth = zone.tileSize * cellWidth * canvasWidth
            local tileHeight = zone.tileSize * cellHeight * canvasHeight
            local ramp, masks = Ramps(zone), MasksOf(mapID)
            PlaceMasks(masks, ramp, left * canvasWidth, upper * canvasHeight,
                zone.width * cellWidth * canvasWidth, zone.height * cellHeight * canvasHeight,
                cellWidth * canvasWidth, cellHeight * canvasHeight)
            for tileRow = 0, zone.tileRows - 1 do
                for tileColumn = 0, zone.tileColumns - 1 do
                    local key = tileRow .. "_" .. tileColumn
                    local x = left * canvasWidth + tileColumn * tileWidth
                    local y = upper * canvasHeight + tileRow * tileHeight
                    if not (zone.flatTiles and zone.flatTiles[key]) and x < viewRight and x + tileWidth > viewLeft
                        and y < viewBottom and y + tileHeight > viewTop then
                        index = index + 1
                        if not slot then
                            slot = 2 * zonesShown
                            zonesShown = zonesShown + 1
                        end
                        local tile = Texture(index, 0, slot)
                        addon.ShowPaintedTile(tile, zone, tileRow, tileColumn)
                        tile:ClearAllPoints()
                        tile:SetPoint("TOPLEFT", layer, "TOPLEFT", x, -y)
                        tile:SetSize(tileWidth, tileHeight)
                        tile:Show()
                        MaskTile(tile, masks, zone, ramp, tileRow, tileColumn)
                        local climbTile = Texture(index, 1, slot + 1)
                        if climb and zone.climbTiles and zone.climbTiles[key] then
                            climbTile:SetTexture(zone.climbTilePath .. "climb_" .. key)
                            climbTile:SetAlpha(climbOpacity)
                            climbTile:ClearAllPoints()
                            climbTile:SetPoint("TOPLEFT", layer, "TOPLEFT", x, -y)
                            climbTile:SetSize(tileWidth, tileHeight)
                            climbTile:Show()
                            MaskTile(climbTile, masks, zone, ramp, tileRow, tileColumn)
                        else
                            climbTile:Hide()
                            ClearMasks(climbTile)
                        end
                    end
                end
            end
        end
    end
    for slot = index + 1, used do
        for _, texture in pairs(textures[slot]) do
            texture:Hide()
            ClearMasks(texture)
        end
    end
    used = index
    layer:Show()
end

-- OpenMap's view moved or its map switched; Show on world map or the zone data changed (RefreshVagrantMap).
local function Register()
    local api = OpenMap()
    if not api then return end
    api.RegisterCallback(addon, "OpenMap_ViewChanged", addon.RefreshOpenMapLayer)
    api.RegisterCallback(addon, "OpenMap_StitchedChanged", addon.RefreshVagrantMap)
    api.RegisterMenuToggle("VagrantMaps", {
        id = "paintedGround",
        label = "Painted ground",
        section = "Vagrant Maps",
        tab = "look",
        get = function() return addon.Settings().worldMap end,
        set = function(on)
            addon.Settings().worldMap = on
            addon.RefreshVagrantMap()
        end,
    })
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", Register)

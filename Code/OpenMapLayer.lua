-- The painted map over OpenMap's stitched world map (OpenMap, a map addon: its public OpenMapAPI, docs/api.md
-- there). A layer on the world map's canvas, above OpenMap's art, holds the picture tiles of the zones in view,
-- each placed by its corners in world yards (OpenMapAPI.CanvasFromWorldPos), so the same tiles serve as on our own
-- maps. Shown with the Redraw map setting (Walk map), once the view is zoomed in far enough for the picture's detail
-- to show; flat sea tiles are left out, OpenMap's own sea shows there. Needs OpenMap's API version 2.
-- Each picture reaches past its zone's map (400 yards, a city's 50), so the pictures of neighbours overlap: each fades
-- out over that ramp (four masks per zone, RAMP_TEXTURE), and the smaller picture is drawn over the larger. Climb
-- paths and colored trees follow their settings; fog of war, caves, buildings and pins are not drawn here.
local _, addon = ...

local MIN_API_VERSION = 2
-- Every picture fades out over at least this many yards at its edge (a city's picture reaches only 50 past its map,
-- too short to hide the rectangle).
local MIN_RAMP_YARDS = 400
local MAX_MASKS = 3  -- the game's limit of mask textures on one texture
-- Zoom of the OpenMap view (1: the whole world fits): the picture fades in from FADE_START_ZOOM to FADE_END_ZOOM.
local FADE_START_ZOOM, FADE_END_ZOOM = 6, 10

local RAMP_TEXTURE = "Interface\\AddOns\\VagrantMaps\\Code\\Media\\WalkMap\\ramp.png"

local layer
local zoneMasks = {}  -- zone map ID -> { left, right, top, bottom } mask textures
local textures = {}      -- shown textures, reused: { picture tile, climb tile } pairs by index
local used = 0

local function OpenMap()
    local api = _G.OpenMapAPI
    if api and api.major == 1 and api.version >= MIN_API_VERSION then return api end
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

local function Texture(index, sublevel)
    local list = textures[index]
    if not list then
        list = {}
        textures[index] = list
    end
    local texture = list[sublevel]
    if not texture then
        texture = layer:CreateTexture(nil, "ARTWORK", nil, sublevel)
        list[sublevel] = texture
    end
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
-- then 1 (the ramp file's last pixel, its texture coordinates running past the file's end).
local function MasksOf(mapID)
    local masks = zoneMasks[mapID]
    if not masks then
        masks = {}
        for _, edge in ipairs({ "left", "right", "top", "bottom" }) do
            masks[edge] = layer:CreateMaskTexture()
            masks[edge]:SetTexture(RAMP_TEXTURE, "CLAMP", "CLAMP")
        end
        zoneMasks[mapID] = masks
    end
    return masks
end

-- Puts the masks over the zone's picture (x, y: its top left on the layer, width, height in pixels); the ramp is
-- ramp cells long, the picture cells long: the texture runs 0 to cells / ramp.
local function PlaceMasks(masks, zone, ramp, x, y, width, height)
    for edge, mask in pairs(masks) do
        mask:ClearAllPoints()
        mask:SetPoint("TOPLEFT", layer, "TOPLEFT", x, -y)
        mask:SetSize(width, height)
    end
    local down = zone.height / math.max(ramp.top, 1)
    masks.left:SetTexCoord(0, zone.width / math.max(ramp.left, 1), 0, 1)
    masks.right:SetTexCoord(zone.width / math.max(ramp.right, 1), 0, 0, 1)
    -- Vertical ramps: the file's left-to-right runs down the picture (the corners: upper left, lower left, upper right, lower right).
    masks.top:SetTexCoord(0, 0, down, 0, 0, 1, down, 1)
    local up = zone.height / math.max(ramp.bottom, 1)
    masks.bottom:SetTexCoord(up, 0, 0, 0, up, 1, 0, 1)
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
    for mapID, zone in pairs(addon.walkMapZones or {}) do list[#list + 1] = { mapID = mapID, zone = zone } end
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
    if not (api and settings.walkMap and scroll and WorldMapFrame:IsShown() and api.IsStitched() and Layer()) then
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
    local climb = addon.MapSettings("zoneMap").climbPaths
    local climbOpacity = addon.MapSettings("zoneMap").climbPathsOpacity
    local index = 0
    for _, entry in ipairs(ZonesBySize()) do
        local mapID, zone = entry.mapID, entry.zone
        local continent = addon.ZoneWorldMap(mapID)
        local left, upper, cellWidth, cellHeight
        if continent then left, upper, cellWidth, cellHeight = PictureOnCanvas(api, zone, continent) end
        if left then
            local tileWidth, tileHeight = zone.tileSize * cellWidth * canvasWidth, zone.tileSize * cellHeight * canvasHeight
            local ramp, masks = Ramps(zone), MasksOf(mapID)
            PlaceMasks(masks, zone, ramp, left * canvasWidth, upper * canvasHeight,
                zone.width * cellWidth * canvasWidth, zone.height * cellHeight * canvasHeight)
            for tileRow = 0, zone.tileRows - 1 do
                for tileColumn = 0, zone.tileColumns - 1 do
                    local key = tileRow .. "_" .. tileColumn
                    local x, y = (left * canvasWidth) + tileColumn * tileWidth, upper * canvasHeight + tileRow * tileHeight
                    if not (zone.flatTiles and zone.flatTiles[key]) and x < viewRight and x + tileWidth > viewLeft
                        and y < viewBottom and y + tileHeight > viewTop then
                        index = index + 1
                        local tile = Texture(index, 0)
                        addon.ShowPaintedTile(tile, zone, tileRow, tileColumn)
                        tile:ClearAllPoints()
                        tile:SetPoint("TOPLEFT", layer, "TOPLEFT", x, -y)
                        -- A pixel bigger, so no hairline shows between tiles (as WalkMap.lua's zone map tiles).
                        tile:SetSize(tileWidth + 1, tileHeight + 1)
                        tile:Show()
                        MaskTile(tile, masks, zone, ramp, tileRow, tileColumn)
                        local climbTile = Texture(index, 1)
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

-- OpenMap's view moved or its map switched; Redraw map or the zone data changed (RefreshWalkMap).
local function Register()
    local api = OpenMap()
    if not api then return end
    api.RegisterCallback(addon, "OpenMap_ViewChanged", addon.RefreshOpenMapLayer)
    api.RegisterCallback(addon, "OpenMap_StitchedChanged", addon.RefreshOpenMapLayer)
    api.RegisterMenuToggle("VagrantMaps", {
        id = "paintedGround",
        label = "Painted ground",
        section = "Vagrant Maps",
        tab = "look",
        get = function() return addon.Settings().walkMap end,
        set = function(on)
            addon.Settings().walkMap = on
            addon.RefreshWalkMap()
        end,
    })
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", Register)

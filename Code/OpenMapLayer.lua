-- The painted map over OpenMap's stitched world map (OpenMap, a map addon: its public OpenMapAPI, docs/api.md
-- there). A layer on the world map's canvas, above OpenMap's art, holds the picture tiles of the zones in view,
-- each placed by its corners in world yards (OpenMapAPI.CanvasFromWorldPos), so the same tiles serve as on our own
-- maps. Shown with the Redraw map setting (Walk map), once the view is zoomed in far enough for the picture's detail
-- to show; flat sea tiles are left out, OpenMap's own sea shows there. Needs OpenMap's API version 2.
-- Climb paths and colored trees follow their settings; fog of war, caves, buildings and pins are not drawn here.
local _, addon = ...

local MIN_API_VERSION = 2
-- Zoom of the OpenMap view (1: the whole world fits): the picture fades in from FADE_START_ZOOM to FADE_END_ZOOM.
local FADE_START_ZOOM, FADE_END_ZOOM = 6, 10

local layer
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
    for mapID, zone in pairs(addon.walkMapZones or {}) do
        local continent = addon.ZoneWorldMap(mapID)
        local left, upper, cellWidth, cellHeight
        if continent then left, upper, cellWidth, cellHeight = PictureOnCanvas(api, zone, continent) end
        if left then
            local tileWidth, tileHeight = zone.tileSize * cellWidth * canvasWidth, zone.tileSize * cellHeight * canvasHeight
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
                        tile:SetSize(tileWidth, tileHeight)
                        tile:Show()
                        local climbTile = Texture(index, 1)
                        if climb and zone.climbTiles and zone.climbTiles[key] then
                            climbTile:SetTexture(zone.climbTilePath .. "climb_" .. key)
                            climbTile:SetAlpha(climbOpacity)
                            climbTile:ClearAllPoints()
                            climbTile:SetPoint("TOPLEFT", layer, "TOPLEFT", x, -y)
                            climbTile:SetSize(tileWidth, tileHeight)
                            climbTile:Show()
                        else
                            climbTile:Hide()
                        end
                    end
                end
            end
        end
    end
    for slot = index + 1, used do
        for _, texture in pairs(textures[slot]) do texture:Hide() end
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

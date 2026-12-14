-- Zone map size (slider and a corner drag handle): SetScale on the whole game
-- zone map, cosmetic and reversible; its placement and our layer scale along.
-- Both write settings.zoneMapSize.
local _, addon = ...

local GRABBER = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-"
local HANDLE_SIZE = 16
addon.ZONE_MAP_SIZE_MIN = 0.5
addon.ZONE_MAP_SIZE_MAX = 2

local function ClampedSize(scale)
    return Clamp(scale, addon.ZONE_MAP_SIZE_MIN, addon.ZONE_MAP_SIZE_MAX)
end

-- Not protected, so safe in a fight; still skipped if the frame is forbidden.
function addon.ApplyZoneMapSize()
    if not BattlefieldMapFrame or BattlefieldMapFrame:IsForbidden() then return end
    BattlefieldMapFrame:SetScale(ClampedSize(addon.Settings().zoneMapSize))
end

-- The handle keeps the left edge still; the right edge follows the cursor: new
-- width / start width = new scale / start scale. GetCursorPosition and
-- GetLeft * GetEffectiveScale are both screen pixels.
local function BuildHandle()
    local handle = CreateFrame("Button", nil, BattlefieldMapFrame)
    handle:SetSize(HANDLE_SIZE, HANDLE_SIZE)
    handle:SetPoint("BOTTOMRIGHT")
    handle:SetFrameLevel(BattlefieldMapFrame:GetFrameLevel() + 10)
    handle:SetNormalTexture(GRABBER .. "Up")
    handle:SetPushedTexture(GRABBER .. "Down")
    handle:SetHighlightTexture(GRABBER .. "Highlight")

    local startValue, startLeftPixels, startWidthPixels
    handle:SetScript("OnUpdate", function()
        if not startWidthPixels then return end
        local cursorX = GetCursorPosition()
        addon.Settings().zoneMapSize = ClampedSize(startValue * (cursorX - startLeftPixels) / startWidthPixels)
        addon.ApplyZoneMapSize()
    end)
    handle:SetScript("OnMouseDown", function()
        local effectiveScale = BattlefieldMapFrame:GetEffectiveScale()
        startValue = addon.Settings().zoneMapSize
        startLeftPixels = BattlefieldMapFrame:GetLeft() * effectiveScale
        startWidthPixels = BattlefieldMapFrame:GetWidth() * effectiveScale
    end)
    handle:SetScript("OnMouseUp", function() startWidthPixels = nil end)
end

-- The zone map loads on first open (or at login when kept open from before).
EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
    BuildHandle()
    addon.ApplyZoneMapSize()
end)

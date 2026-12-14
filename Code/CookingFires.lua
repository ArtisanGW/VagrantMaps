-- Cooking fires on the Vagrant Map (Cooking fires checkbox): the ones the player has stood near, learned as
-- they play (the game says when a cooking fire is in range; where the fires are is only known to the
-- server), and the player's own campfire while it burns. Saved per zone in world yards
-- (VagrantMapsDB.cookingFires[uiMapID]), so a new render of the zone keeps them.
local _, addon = ...

-- How often the game is asked whether a cooking fire is in range.
local CHECK_SECONDS = 1
-- A fire found this close to a saved one is the same fire (the game's range is about 10 yards).
local SAME_FIRE_YARDS = 12
-- The player's own campfire spells (Basic Campfire) and how long their fire burns, in seconds.
local CAMPFIRE_SECONDS = { [818] = 600, [1307227] = 900 }

local ownCampfire -- { mapID, x, y, ends }

local function NearCookingFire()
    if not (C_TradeSkillUI and C_TradeSkillUI.IsNearProfessionSpellFocus and Enum.Profession) then return false end
    local near = C_TradeSkillUI.IsNearProfessionSpellFocus(Enum.Profession.Cooking)
    return not issecretvalue(near) and near == true
end

local function Distance(x1, y1, x2, y2)
    return math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2)
end

local function OwnCampfireBurning()
    if ownCampfire and GetTime() >= ownCampfire.ends then
        ownCampfire = nil
        addon.RefreshVagrantMap()
    end
    return ownCampfire
end

-- Saves the spot the player stands on as a cooking fire, unless one is saved there already or it is
-- their own campfire.
local function LearnFire()
    local zone, mapID = addon.CurrentZone()
    if not zone then return end
    local x, y = addon.PlayerWorld(zone, mapID)
    if not x then return end
    local campfire = OwnCampfireBurning()
    if campfire and campfire.mapID == mapID and Distance(x, y, campfire.x, campfire.y) < SAME_FIRE_YARDS then return end
    local saved = VagrantMapsDB.cookingFires or {}
    VagrantMapsDB.cookingFires = saved
    saved[mapID] = saved[mapID] or {}
    for _, fire in ipairs(saved[mapID]) do
        if Distance(x, y, fire.x, fire.y) < SAME_FIRE_YARDS then return end
    end
    table.insert(saved[mapID], { x = x, y = y })
    addon.RefreshVagrantMap()
end

local function OnCast(spellID)
    if issecretvalue(spellID) or not CAMPFIRE_SECONDS[spellID] then return end
    local zone, mapID = addon.CurrentZone()
    if not zone then return end
    local x, y = addon.PlayerWorld(zone, mapID)
    if not x then return end
    ownCampfire = { mapID = mapID, x = x, y = y, ends = GetTime() + CAMPFIRE_SECONDS[spellID] }
    addon.RefreshVagrantMap()
end

-- The zone's cooking fires as pin spots ({ row, column, kind }): kind "cookingFire" for the saved
-- ones, "campfire" for the player's own.
function addon.CookingFireSpots(zone, mapID)
    local spots = {}
    local function Add(x, y, kind)
        spots[#spots + 1] = { kind = kind, column = (zone.worldTop - y) / zone.cellSize - zone.firstColumn,
            row = (zone.worldTop - x) / zone.cellSize - zone.firstRow }
    end
    for _, fire in ipairs((VagrantMapsDB.cookingFires or {})[mapID] or {}) do Add(fire.x, fire.y, "cookingFire") end
    local campfire = OwnCampfireBurning()
    if campfire and campfire.mapID == mapID then Add(campfire.x, campfire.y, "campfire") end
    return spots
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
eventFrame:SetScript("OnEvent", function(_, _, _, _, spellID) OnCast(spellID) end)
local sinceCheck = 0
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    sinceCheck = sinceCheck + elapsed
    if sinceCheck < CHECK_SECONDS then return end
    sinceCheck = 0
    OwnCampfireBurning()
    if NearCookingFire() then LearnFire() end
end)

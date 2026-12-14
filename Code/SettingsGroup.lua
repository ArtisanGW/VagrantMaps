-- Settings group: our addons of one system (.toc Category minus "Unreleased")
-- share one Options > AddOns row (global ArtisanSettingsGroups); the first to
-- load makes it. SettingsGroup.Register(group, page) returns category, layout.

local _, addonTable = ...

local SettingsGroup = {}
addonTable.SettingsGroup = SettingsGroup

function SettingsGroup.Register(groupName, pageName)
    ArtisanSettingsGroups = ArtisanSettingsGroups or {}
    local group = ArtisanSettingsGroups[groupName]
    local isNewGroup = group == nil
    if isNewGroup then
        group = { category = Settings.RegisterVerticalLayoutCategory(groupName) }
        ArtisanSettingsGroups[groupName] = group
    end

    local category, layout = Settings.RegisterVerticalLayoutSubcategory(group.category, pageName)
    local categoryID = category:GetID()
    Settings.RegisterInitializer(group.category, CreateSettingsButtonInitializer(pageName, "Open",
        function() Settings.OpenToCategory(categoryID) end, nil, false))

    -- Registered once it has a page, so the list draws the row with its +.
    if isNewGroup then Settings.RegisterAddOnCategory(group.category) end
    return category, layout
end

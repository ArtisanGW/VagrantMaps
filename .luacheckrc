-- luacheck Code: the game's API the addon reads, and the globals it sets.
std = "lua51"
max_line_length = 120
exclude_files = { "tests", "tools" }
globals = {
    "VagrantMapsDB", "ArtisanSettingsGroups", "SlashCmdList", "SLASH_VAGRANTMAPS1", "SLASH_VAGRANTMAPS2",
    "BINDING_HEADER_VAGRANTMAPS", "BINDING_NAME_VAGRANTMAPS_WIREFRAMEMAP_ZOOMIN",
    "BINDING_NAME_VAGRANTMAPS_WIREFRAMEMAP_ZOOMOUT", "VagrantMaps_OnAddonCompartmentClick",
    "VagrantMaps_ZoomWireframeMap",
}
read_globals = {
    "VagrantMapsPacks",
    "BattlefieldMapFrame", "BattlefieldMapOptions", "BattlefieldMapTab", "BattlefieldMap_ToggleUI",
    "C_AddOns", "C_Map", "C_MapExplorationInfo", "C_Minimap", "C_Navigation", "C_SuperTrack", "C_TradeSkillUI",
    "Clamp", "ClearOverrideBindings", "CLOSE", "CreateFrame", "CreateFromMixins", "CreateSettingsButtonInitializer",
    "CreateSettingsListSectionHeaderInitializer", "CreateVector2D", "Enum", "EventUtil", "GameFontNormal",
    "GAMEPAD_FACE_BOTTOM", "GAMEPAD_FACE_RIGHT", "GameTooltip", "GetBindingAction", "GetBindingKey",
    "GetBindingText", "GetCurrentBindingSet", "GetCursorPosition", "GetCVar", "geterrorhandler", "GetInstanceInfo",
    "GetMinimapShape", "GetPlayerFacing", "GetSubZoneText", "GetTime", "hooksecurefunc", "InCombatLockdown",
    "InputUtil", "IsAltKeyDown", "IsIndoors", "IsMouseButtonDown", "issecretvalue", "Lerp",
    "MapCanvasDataProviderMixin", "MinimalSliderWithSteppersMixin", "Minimap", "SaveBindings",
    "SecureHandlerWrapScript", "SetBinding", "SetOverrideBindingClick", "Settings", "SuperTrackedFrame", "UIParent",
    "UnitFactionGroup", "UnitPosition", "WorldMapFrame",
}

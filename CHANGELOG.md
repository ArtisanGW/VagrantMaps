# Vagrant Maps

## Unreleased

- Dungeon insides (checkbox, off by default): inside a dungeon or raid, the minimap and the zone map show its painted floor you are on, in five looks (Dungeon look: Parchment plan, Lamplit, Cutaway, Treasure map, Lantern). While inside it tracks far flight masters to know where you are; your own tracking comes back when you leave. The pictures come with Vagrant Maps Data

## 1.2.0

- Minimap: on a square minimap the painted map is square too, filling the corners; it follows the minimap's shape on its own, no reload needed

## 1.1.0

- World map (M, checkbox World map (experimental), off by default): the painted map shows on a zone's page of the game's own world map too, the whole picture or painted fog (as the zone map), with the continent pages left as the game draws them
- Fog of war: no more thin light lines across the discovered map in Orgrimmar (zone map and world map)

## 1.0.1

- Flights: the minimap and the zone map keep the painted map between two zones, where the game shows the continent (Nighthaven to Thunder Bluff, past Ashenvale)
- Minimap: where a zone's painted map ends inside the minimap (Orgrimmar), the next zone's shows under it, no empty edge going in or out
- Tunnels (checkbox, off by default): in a city's tunnels the game counts as outdoors (the gate of Orgrimmar), the minimap shows the inside instead of you running over the roof
- Orgrimmar's Cleft of Shadow: the minimap shows its inside while the game announces it (English client; other languages need the Tunnels checkbox)
- Zone borders: no more flash of an empty map the first time you enter a zone; the next zone's pictures load before you cross

## 1.0.0

- First release: a painted watercolor map over the minimap and the zone map, in place of the game's ground textures
- Vagrant Maps Data (the painted textures) installs with it as a required dependency; Caves, Buildings, Wireframe, Climb Paths and Colored Trees are optional, strongly recommended, and come together in Vagrant Maps Extras (the settings page links to it for the missing ones)
- Minimap: the painted map lies under the game minimap, so your blips, tracked herbs and ore, group members and quests still show; it turns with Rotate minimap
- Zone map (Shift+M): the whole painted map, or painted fog over what you have not discovered; zoom out, size and lock
- Caves and buildings: the minimap and the zone map paint the inside you are in, with the floor of a building shown
- Seamless transition (checkbox, off by default): going into a cave or building, the outdoors stays visible around the inside while it fades in
- Pins: dungeon and raid entrances, cooking fires, campfires, cave entrances, with Classic or Painted icons
- Trees: green by default; the Colored Trees pack paints each tree in its own colors (autumn, gold, pine, dead and burnt), with a Colored trees checkbox. Tell me which look you want to keep, in the poll on GitHub Discussions
- Climb paths, map grain, and a wireframe map of the ground you can walk on
- Settings in Options > AddOns > Map > Vagrant Maps, or /vmap

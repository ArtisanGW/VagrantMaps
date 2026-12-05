# Wayfarer Map

A hand-painted watercolor map of the ground you can walk on, over the minimap and the zone map
(Shift+M), with dungeon and raid pins. Split out of Wayfarer UI (its walk map).

## Settings (Options > AddOns > Map > Wayfarer Map, `/wfmp`)

- Walk map: the painted map over the minimap and the zone map (off by default)
- On the minimap: off leaves the game minimap, the zone map keeps the painted map
- Dungeon pins: the dungeon and raid entrances
- Campfires: the campfires, bonfires and braziers (off by default)
- Cave size: how big the cave entrances show (50-200%, 100% by default)
- Cave look: how the cave you are in shows on the zone map: Cutaway, Plan, Depth (default) or Hill.
- Cave inside: how the minimap paints a cave while you are in it (the game's own indoor picture, painted):
  Rock (default), Parchment, Strata, Lantern or Washes
- Climb paths: thin brown lines on the minimap, the ways up the mountains you can walk (off by default)
- Climb path opacity: how strongly they show (30-100%, 45% by default)
- Map grain: paper grain over the map (none, 20, 50, 70%)
- Zone map zoom out: how far out the zone map opens, centered on you (2-7x the minimap)
- Zone map size: the zone map size, also by the drag handle in its bottom right corner
- Free map: a button on the zone map, left of its close button, switches to Diablo / Path of Exile style
  outlines of the ground you can walk on, over the world around you; its Zone map button or Shift+M switches back (off by default)
- Button icon: the free map button's picture: the letter W (default) or a game icon
- Free map arrow: the size of your arrow on the free map (16-64 px, 40 by default)

## Where the pictures come from

DevTools `terrain_map`: `walkable_mask.py <uiMapID>` paints a zone, `export_wayfarermap.py <uiMapID>`
cuts it into `Code/Media/WalkMap` tiles (.blp only) and writes `Code/WalkMap/Zone<uiMapID>.lua`
(where the picture lies in the world, its dungeon, fire and cave pins, its climb path tiles, its cave insides:
`Zone<uiMapID>_cave<n>_<look>`, painted_cave_insides.py), and the free
map's outline tiles (`Zone<uiMapID>_outline_*`, from `zone_<uiMapID>_outline.png` at half size). `dev/export_all.py` does every zone.

## Tests

`tests/run_both.sh` (LuaJIT and elune, the game in `tests/stub.lua`); `tools/tests/run.sh` for the
offline WMO floor tool.

# Wayfarer Map

A hand-painted watercolor map of the ground you can walk on, over the minimap and the zone map
(Shift+M), with dungeon and raid pins. Split out of Hearts & Rupees (its walk map).

## Settings (Options > AddOns > Map > Wayfarer Map, `/wfmp`)

- Walk map: the painted map over the minimap and the zone map (off by default)
- On the minimap: off leaves the game minimap, the zone map keeps the painted map
- Dungeon pins: the dungeon and raid entrances
- Campfires: the campfires, bonfires and braziers (off by default)
- Cave size: how big the cave entrances show (50-200%, 100% by default)
- Climb paths: thin brown lines on the minimap, the ways up the mountains you can walk (off by default)
- Climb path opacity: how strongly they show (30-100%, 45% by default)
- Map grain: paper grain over the map (none, 20, 50, 70%)
- Zone map zoom out: how far out the zone map opens, centered on you (2-7x the minimap)
- Zone map size: the zone map size, also by the drag handle in its bottom right corner

## Where the pictures come from

DevTools `terrain_map`: `walkable_mask.py <uiMapID>` paints a zone, `export_wayfarermap.py <uiMapID>`
cuts it into `Code/Media/WalkMap` tiles (.blp only) and writes `Code/WalkMap/Zone<uiMapID>.lua`
(where the picture lies in the world, its dungeon, fire and cave pins, its climb path tiles). `dev/export_all.py` does every zone.

## Tests

`tests/run_both.sh` (LuaJIT and elune, the game in `tests/stub.lua`); `tools/tests/run.sh` for the
offline WMO floor tool.

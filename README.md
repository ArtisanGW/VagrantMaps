# Vagrant Maps

A painted watercolor map of the ground you can walk on, over the minimap and the zone map
(Shift+M), with dungeon and raid pins.

## Download

| | CurseForge | Wago | GitHub |
|---|---|---|---|
| Vagrant Maps | [project 1863043](https://www.curseforge.com/projects/1863043) | [RNL4yDNo](https://addons.wago.io/addons/RNL4yDNo) | [releases](https://github.com/ArtisanGW/VagrantMaps/releases) |
| Vagrant Maps Data (needed; zones, climb paths, and the insides of caves, buildings and dungeons in their default look) | [CurseForge](https://www.curseforge.com/projects/1863070) | [v63QmLGb](https://addons.wago.io/addons/v63QmLGb) | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): one zip per pack |
| Vagrant Maps Extras (the caves', buildings' and cities' other looks, wireframe) | [CurseForge](https://www.curseforge.com/projects/1863108) | [n6VY53Nd](https://addons.wago.io/addons/n6VY53Nd) | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): one zip per pack |
| Vagrant Maps Trees (optional; colored trees) | [CurseForge](https://www.curseforge.com/projects/1876591) | none yet | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): one zip per pack |
| Vagrant Maps Dungeon Looks (optional; the dungeons' other looks) | [CurseForge](https://www.curseforge.com/wow/addons/vagrant-dungeons-looks) | none | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): one zip per pack |

From GitHub: unzip each zip into `Interface/AddOns`.

## Settings (Options > AddOns > Map > Vagrant Maps, `/vmap`)

One set of settings for every map. A row that needs Vagrant Maps Extras shows a "Get the addon" button in its place
on the Vagrant Maps page, and is greyed out on the other pages, until Extras is installed. A look picked from Extras
is kept: without Extras the default look shows, and the picked one comes back with it.

Vagrant Maps page:
- Data: only while Vagrant Maps Data is missing or out of date, a "Get the addon" button (one of its packs missing)
  or an "Update" button (one of another format)
- Show on (each on by default, each switches only its own map):
  - Show on minimap: the painted map under the game minimap, which stops drawing its own ground: the game's dots
    (herbs and ore you track, group members, quests, tracked vendors and innkeepers, your arrow) show on it, indoors
    too. With Rotate minimap on, the painted map turns with the minimap. On a square minimap it is square too,
    following the minimap's shape on its own. Off: the game minimap.
  - Show on zone map: the painted map over the zone map (Shift+M), centered on you. Off: the game zone map.
  - Show on world map: the painted map over a zone's page of the world map (M) (experimental). Off: the game
    world map.
- Looks:
  - Colored trees (Trees): every tree in its own colors: autumn, gold, pine, dead and burnt trees (on by default;
    off: every tree green)
  - Building looks: how the minimap paints a building while you are in it (the game's own indoor picture, painted):
    Open (default, in Data), Parchment, Timber, Lamplit or Washes (Extras)
  - Cave looks: how the minimap paints a cave while you are in it: Rock (default, in Data), Parchment, Strata,
    Lantern or Washes (Extras)
- Maps:
  - Battlegrounds: paints Warsong Gulch, Arathi Basin and Alterac Valley, with no fog of war, as in the game (on by
    default; off, the game maps show there)
  - Fog of war: painted fog over the parts of the zone map and world map you have not discovered yet (on by default)
  - Map grain: paper grain over the map, 0-100% (default 45%; not on the wireframe map)
- OpenMap: "Addon compatible". The painted map shows over OpenMap's world map when you zoom in (Show on world map)

Insides page:
- Tunnels: in a city's tunnels the game counts as outdoors (the gate of Orgrimmar, the Cleft of Shadow), the minimap
  shows the inside (off by default)
- Smooth entry: going in or out of a cave or building, the outdoors stays visible around the inside while it fades
  in, with no dip through the inside's color (off by default)
- Building floors: inside a building with floors, the maps show the floor you are on (off by default: the ground
  floor). The game tells addons no height, so while you are inside it tracks a far flight master of your side and
  reads your height from its distance; its beacon is hidden, and your own tracking comes back when you leave.
  Tracking something else while inside is yours to do: the ground floor shows until you leave.
- Zone map cave look (Extras): how the zone map shows the cave you are in: Cutaway, Depth or Hill (default). Without
  Extras the zone map shows no cave or building inside.

Pins and paths page (every map; the wireframe map has no climb paths):
- Dungeons and raids: the dungeon and raid entrances
- Cooking fires: the cooking fires you have stood near (learned as you play: the game only says when one
  is in range), and your own campfire while it burns
- Map campfires: the campfires, bonfires and cooking spits drawn in the game world; some are only for show
  (off by default)
- Cave size: how big the cave entrances show (50-200%, 100% by default)
- Icons: the cave entrance, cave exit, dungeon and raid pins (raids: your faction crest):
  Game (the familiar map icons, default) or Painted (caves turned the way they open)
- Climb paths: thin brown lines, the ways up the mountains you can walk (off by default)
- Paths opacity: how strongly they show (30-100%, 45% by default)

Zone map page (Shift+M):
- Zoom out: how far out the zone map opens, centered on you (2-7x the minimap)
- Size: the zone map size, also by the drag handle in its bottom right corner
- Lock: off, hold left click on the Zone Map tab and drag to move the zone map
- Wireframe map (Extras): a button on the zone map, left of its close button, switches to Diablo / Path of Exile
  style outlines of the ground you can walk on, over the world around you; its Zone map button or Shift+M switches
  back (off by default)
- Wireframe arrow (Extras): the size of your arrow on the wireframe map (16-64 px, 40 by default)
- Wireframe map keys: Alt + mouse wheel zooms it (Key Bindings > AddOns > Vagrant Maps, set once where the
  game leaves those keys free); standing still, Alt + left drag moves around the zone, walking recenters

Settings saved by Vagrant Maps 1.x move over on the first login with 2.0.0 (`settingsVersion` 2): the looks by
name, Whole map as Fog of war (its opposite), and each map's own pins, icons and lines as the minimap's (the shared
ones with Shared settings on). The old default building and dungeon look (Parchment) moves to the new defaults.
Redraw map (`walkMap`) off turns Show on minimap, Show on zone map and Show on world map off; on, the zone map shows,
the minimap follows On the minimap and the world map follows World map.
Settings saved under `walkMapOnMinimap`, `walkMapOnZoneMap` and `walkMapGrain` move to their `vagrantMap` keys
on the next login.

## Where the pictures come from

The pictures ship apart from the code, in data packs: one addon folder per feature, so a code update does not mean
downloading the pictures again. They come in three downloads:
- Vagrant Maps Data (required: it installs with Vagrant Maps):
  - `VagrantMaps_Data`: the painted map of each zone and its dungeon, fire and cave pins
  - `VagrantMaps_Dungeons`, `_Caves`, `_Buildings`: the insides of dungeons, caves and buildings in their default
    look (Cutaway, Rock, Open)
  - `VagrantMaps_Climb`: climb paths
- Vagrant Maps Extras (optional dependencies, strongly recommended):
  - `VagrantMaps_CaveLooks`, `_BuildingLooks`: the caves' and buildings' other looks, and the zone map's cave and
    building pictures
  - `VagrantMaps_CityLooks`, `_Wireframe`: the cities' other looks and the wireframe map's outlines
- Vagrant Maps Trees (optional dependency, its own project):
  - `VagrantMaps_Trees`: colored trees
- Vagrant Maps Dungeon Looks (optional dependency, its own project):
  - `VagrantMaps_DungeonLooks`: the dungeons' other looks (no settings row asks for it yet)

The packs live in the repo `ArtisanGW/VagrantMapsData` (their Lua only: the .blp pictures are never in git).
Its `tools/release_packs.sh` builds and uploads their zips from the computer that has the pictures; this
repository's workflow releases the code only.
Each pack's `Pack.lua` registers it in `VagrantMapsPacks` (pack format 2: `Packs.lua` `DATA_FORMAT`; a pack of
another format counts as out of date); `Code/Packs.lua` merges them at login, and a missing optional pack only
leaves its feature out (its settings row shows "Get the addon" or greyed out). A looks pack holds pictures only: its
empty zone files get its pictures path (`caveLooksTilePath`, `buildingLooksTilePath`; a dungeon floor's
`looksTilePrefix`).

The pictures come from the DevTools repo (`terrain_map`):
- `walkable_mask.py <uiMapID>` paints a zone
- `export_vagrantmaps.py <uiMapID>` cuts it into .blp tiles in the packs' `Media` folders and writes each pack's
  `Zones/Zone<uiMapID>.lua` (`vagrantmaps_packs.py` sorts the fields and pictures into the packs); `dev/export_all.py`
  does every zone

What each pack gets from the export:
- Data: where the picture lies in the world, and its dungeon, fire and cave pins
- Caves and CaveLooks: the cave insides, `Zone<uiMapID>_cave<n>_<look>` (`painted_cave_insides.py`)
- Buildings and BuildingLooks: the building insides, each floor a player can reach (stairs, ramps, jumps, drops: `building_reach.py`;
  closed buildings get none) and its flight masters, `Zone<uiMapID>_building<n>_<floor>_<look>`
  (`painted_building_insides.py`)
- Dungeons and DungeonLooks: each dungeon's floors, `Floor<floorID>_<look>_<row>_<column>` (`painted_dungeons.py`,
  `export_dungeons.py`); the floors' Lua stays in Dungeons
- Wireframe: the outline tiles, `Zone<uiMapID>_outline_*`, from `zone_<uiMapID>_outline.png` at half size
- Climb: the climb path tiles
- Trees: the Data pack's tiles with each tree in its own colors, `trees_<row>_<column>` (`export_vagrantmaps.py --trees`)

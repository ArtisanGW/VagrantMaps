# Vagrant Maps

A painted watercolor map of the ground you can walk on, over the minimap and the zone map
(Shift+M), with dungeon and raid pins.

## Download

| | CurseForge | Wago | GitHub |
|---|---|---|---|
| Vagrant Maps | [project 1863043](https://www.curseforge.com/projects/1863043) | [RNL4yDNo](https://addons.wago.io/addons/RNL4yDNo) | [releases](https://github.com/ArtisanGW/VagrantMaps/releases) |
| Vagrant Maps Data (needed; zones and dungeon insides) | [CurseForge](https://www.curseforge.com/projects/1863070) | [v63QmLGb](https://addons.wago.io/addons/v63QmLGb) | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): `VagrantMaps_Data.zip`, `VagrantMaps_Dungeons.zip` |
| Vagrant Maps Extras (caves, buildings, climb paths, colored trees, wireframe) | [CurseForge](https://www.curseforge.com/projects/1863108) | [n6VY53Nd](https://addons.wago.io/addons/n6VY53Nd) | [releases](https://github.com/ArtisanGW/VagrantMapsData/releases): one zip per pack |

From GitHub: unzip each zip into `Interface/AddOns`.

## Settings (Options > AddOns > Map > Vagrant Maps, `/vmap`)

Vagrant Maps page:
- Redraw map: the painted map over the minimap and the zone map (Shift+M) (off by default)
- World map (experimental): also over a zone's page of the world map (M), with Redraw map on (off by default)
- Building floors: inside a building with floors, the maps show the floor you are on (off by default: the ground
  floor). The game tells addons no height, so while you are inside it tracks a far flight master of your side and
  reads your height from its distance; its beacon is hidden, and your own tracking comes back when you leave.
  Tracking something else while inside is yours to do: the ground floor shows until you leave.
- Dungeon insides: inside a dungeon or raid, the minimap and the zone map show its painted floor you are on
  (off by default: the game minimap). The game tells addons nothing of where you are inside, so while you are
  in it tracks far flight masters in turn and works out your spot from their distances; their beacon is
  hidden, and your own tracking comes back when you leave. Tracking something else inside is yours to do:
  the game minimap shows until you leave. The zone map shows the whole floor with a dot for you.
- Dungeon look: Parchment plan (default), Lamplit, Cutaway, Treasure map or Lantern
- Shared settings: one set of pins, icons and lines for every map, on this page (off by default: each map
  sets its own on its page, starting from the same values). The pages change once Options is opened again.

Each map's pins, icons and lines (on its own page, or on the Vagrant Maps page with Shared settings on):
- Dungeon pins: the dungeon and raid entrances
- Cooking fires: the cooking fires you have stood near (learned as you play: the game only says when one
  is in range), and your own campfire while it burns
- Map campfires: the campfires, bonfires and cooking spits drawn in the game world; some are only for show
  (off by default)
- Cave size: how big the cave entrances show (50-200%, 100% by default)
- Icons: the cave entrance, cave exit, dungeon and raid pins (raids: your faction crest):
  Classic (the familiar map icons, default) or Painted (caves turned the way they open)
- Climb paths: thin brown lines, the ways up the mountains you can walk (off by default; not on the wireframe map)
- Climb path opacity: how strongly they show (30-100%, 45% by default)
- Map grain: paper grain over the map, 0-100% (default 45%; not on the wireframe map)

Minimap page:
- On the minimap: off leaves the game minimap, the zone map keeps the painted map. The painted map lies under the
  game minimap, which stops drawing its own ground: the game's dots (herbs and ore you track, group members,
  quests, tracked vendors and innkeepers, your arrow) show on it, indoors too. With Rotate minimap on, the painted
  map turns with the minimap. On a square minimap it is square too, following the minimap's shape on its own.
- Seamless transition: going in or out of a cave or building, the outdoors stays visible around the inside while it
  fades in, with no dip through the inside's color (off by default)
- Cave inside: how the minimap paints a cave while you are in it (the game's own indoor picture, painted):
  Rock (default), Parchment, Strata, Lantern or Washes
- Building inside: how the minimap paints a building while you are in it (the game's own indoor picture, painted):
  Parchment (default) or Timber

Colored trees (main page, with the Colored Trees pack): every tree in its own colors: autumn, gold, pine,
dead and burnt trees (on when the pack is installed; off: every tree green)

OpenMap: not working at the moment. Vagrant Maps does not paint over OpenMap's world map yet.

Zone map page (Shift+M):
- Whole map: the whole walk map; off, painted fog over the parts you have not discovered yet
- Zoom out: how far out the zone map opens, centered on you (2-7x the minimap)
- Size: the zone map size, also by the drag handle in its bottom right corner
- Lock: off, hold left click on the Zone Map tab and drag to move the zone map
- Cave look: how the cave you are in shows: Cutaway, Depth or Hill (default)

Wireframe map page:
- Wireframe map: a button on the zone map, left of its close button, switches to Diablo / Path of Exile style
  outlines of the ground you can walk on, over the world around you; its Zone map button or Shift+M switches back (off by default)
- Arrow size: the size of your arrow on the wireframe map (16-64 px, 40 by default)
- Wireframe map keys: Alt + mouse wheel zooms it (Key Bindings > AddOns > Vagrant Maps, set once where the
  game leaves those keys free); standing still, Alt + left drag moves around the zone, walking recenters

## Where the pictures come from

The pictures ship apart from the code, in data packs: one addon folder per feature, so a code update does not mean
downloading the pictures again:
- `VagrantMaps_Data`: the painted map of each zone and its dungeon, fire and cave pins (required: it installs with
  Vagrant Maps)
- `VagrantMaps_Caves`, `_Buildings`, `_Wireframe`, `_Climb`, `_Trees`: cave insides, building insides and floors,
  the wireframe map's outlines, climb paths and colored trees (optional dependencies, strongly recommended)

The packs live in the repo `ArtisanGW/VagrantMapsData` (their Lua only: the .blp pictures are never in git).
Its `tools/release_packs.sh` builds and uploads their zips from the computer that has the pictures; this
repository's workflow releases the code only.
Each pack's `Pack.lua` registers it in `VagrantMapsPacks`; `Code/Packs.lua` merges them at login, and a missing
optional pack only leaves its feature out (its settings row shows "Get the addon").

The pictures come from the DevTools repo (`terrain_map`):
- `walkable_mask.py <uiMapID>` paints a zone
- `export_vagrantmaps.py <uiMapID>` cuts it into .blp tiles in the packs' `Media` folders and writes each pack's
  `Zones/Zone<uiMapID>.lua` (`vagrantmaps_packs.py` sorts the fields and pictures into the packs); `dev/export_all.py`
  does every zone

What each pack gets from the export:
- Data: where the picture lies in the world, and its dungeon, fire and cave pins
- Caves: the cave insides, `Zone<uiMapID>_cave<n>_<look>` (`painted_cave_insides.py`)
- Buildings: the building insides, each floor a player can reach (stairs, ramps, jumps, drops: `building_reach.py`;
  closed buildings get none) and its flight masters, `Zone<uiMapID>_building<n>_<floor>_<look>`
  (`painted_building_insides.py`)
- Wireframe: the outline tiles, `Zone<uiMapID>_outline_*`, from `zone_<uiMapID>_outline.png` at half size
- Climb: the climb path tiles
- Trees: the Data pack's tiles with each tree in its own colors, `trees_<row>_<column>` (`export_vagrantmaps.py --trees`)

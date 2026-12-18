Super Normal Doctor's Office
Godot Video Game

## Building levels with GridMap

Open `gridmap_sandbox.tscn` for an example clinic (lobby, exam room, hallway).
It uses three GridMap nodes that share the tile library `tiles/office_tiles.res`:

- **Floor**: floor tiles
- **Walls**: walls, doorways, windows, counters, steps
- **Ceiling**: ceiling tiles (hide this node with its eye icon while painting)

Each cell is 2m x 3m x 2m. To paint, select a GridMap node and pick a tile in the
palette at the bottom of the editor. Then:

- Left click to paint, right click to erase
- **S** rotates the tile (walls sit on the cell's north edge, so rotate them onto other edges)
- **Q / E** move the editing floor down and up a level

To add or change tiles, edit `_tile_defs()` in `tools/build_office_tiles.gd` and run:

```
Godot_v4.6.2-stable_win64_console.exe --path . --script res://tools/build_office_tiles.gd
```

This rebuilds the library and **overwrites `gridmap_sandbox.tscn`**, so save any
level you paint under a different name.

## Levels

- **Level 0** (`level_0.tscn`, the start scene): hospital reception. The
  receptionist greets you when you first reach the desk (click to talk again); the door marked EXAM ROOMS leads to level 1.
- **Level 1** (`level_1.tscn`): the "hallway". The last jump is impossible on
  purpose: you fall, get teleported back up, and an invisible floor lets you
  walk to the goal. The room around it is `level_1_room.tscn`; its floor is
  below the teleport trigger, so you never land on it. Landing on the goal
  floor loads level 2.
- **Level 2** (`level_2.tscn`): a big hospital room with a door high on the far
  wall. The second flight of stairs only exists while you look back the way
  you came. The room around it is `level_2_room.tscn`. The door loads level 3.
- **Level 3** (`level_3.tscn`): rows of doors to choose between. Every door in
  a row leads to the same next room. The last door loads level 4.
- **Level 4** (`level_4.tscn`): the psych ward. Nobody talks yet: to give
  someone a story, pick them under `People` and set their `dialogue_file` to a
  JSON file like the ones in `dialogue/`. "Click to talk" then appears.
- **Doctor's exam room** (`doctor_room.tscn`): not connected to anything for
  now. Click the doctor to talk (`dialogue/doctor_dialogue1.json`).

People use `scripts/person.gd`: add a Node3D, attach the script, then pick a
body, skin and pose (standing, sitting, arms forward, arms up) in the
Inspector. Doors use `scripts/door_to_scene.gd`; `level_door.tscn` is a
ready-made one: set its sign text, and a target scene if it changes level.

The characters (`characters/kenney/`) are Kenney's "Animated Characters
Protagonists", CC0, and are in git. The other art (`assets/`: the VNB Low Poly
Office Set) is not in git; it's backed up in OneDrive.

## Web build (levels 0-4)

The "Web Demo" export preset builds a browser version containing level 0 and
level 1. The Cyclops add-on can't run in a browser, so level 1's platforms are
first baked into plain meshes (`web_export/level_1_web.tscn`). After changing
level 1, run:

```
Godot_v4.6.2-stable_win64_console.exe --headless --path . --script res://tools/bake_level1_web.gd
Godot_v4.6.2-stable_win64_console.exe --headless --path . --export-release "Web Demo" build/web/index.html
```

Upload the contents of `build/web/` to any static host (itch.io, GitHub Pages, Netlify).
It is single-threaded, so no special server headers are needed. The preset points at
web templates in `C:/Users/johnm/ccode/godot_export_templates/4.6.2.stable/`.

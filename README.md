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

extends SceneTree
## Builds the office tile MeshLibrary (with preview icons) and a sample
## GridMap level. Re-run any time you change the tile definitions below:
##
##   Godot_v4.6.2-stable_win64_console.exe --path . --script res://tools/build_office_tiles.gd
##
## Tiles are authored on a 2m x 3m x 2m grid. Each tile's origin is the
## centre of the cell's floor, and edge walls sit on the cell's north (-Z)
## edge. Rotate them in the GridMap editor to put them on other edges.

const CELL_SIZE := Vector3(2, 3, 2)
const H := 3.0        # wall height
const T := 0.2        # wall thickness
const DOOR_W := 1.2
const DOOR_H := 2.4
const LIB_PATH := "res://tiles/office_tiles.res"
const SANDBOX_PATH := "res://gridmap_sandbox.tscn"
const PREVIEW_SIZE := 96

var mats := {}


func _initialize() -> void:
	_run()


func _run() -> void:
	mats = {
		"floor": _mat(Color(0.86, 0.87, 0.85)),      # pale grey linoleum
		"floor_alt": _mat(Color(0.72, 0.86, 0.80)),  # mint
		"wall": _mat(Color(0.95, 0.96, 0.94)),       # clinic white
		"trim": _mat(Color(0.55, 0.70, 0.78)),       # hospital blue
		"ceiling": _mat(Color(0.97, 0.97, 0.96)),
		"wood": _mat(Color(0.62, 0.48, 0.34)),
		"glass": _glass_mat(),
	}

	var lib := MeshLibrary.new()
	var defs := _tile_defs()
	for id in defs.size():
		var def: Dictionary = defs[id]
		lib.create_item(id)
		lib.set_item_name(id, def.name)
		lib.set_item_mesh(id, _build_mesh(def.parts))
		lib.set_item_shapes(id, _build_shapes(def.parts))

	await _make_previews(lib)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tiles"))
	var err := ResourceSaver.save(lib, LIB_PATH)
	print("Saved %s (%d tiles): %s" % [LIB_PATH, defs.size(), error_string(err)])

	# Reload so the sandbox references the saved file instead of embedding it.
	var saved_lib: MeshLibrary = load(LIB_PATH)
	err = ResourceSaver.save(_build_sandbox(saved_lib), SANDBOX_PATH)
	print("Saved %s: %s" % [SANDBOX_PATH, error_string(err)])
	quit()


# --- Tile definitions --------------------------------------------------------
# Each part: [size, centre, material, collides]

func _tile_defs() -> Array:
	var z := -CELL_SIZE.z / 2 + T / 2  # north edge
	var x := -CELL_SIZE.x / 2 + T / 2  # west edge
	var post_w := (CELL_SIZE.x - DOOR_W) / 2
	var base := [Vector3(2, 0.12, T + 0.02), Vector3(0, 0.06, z), "trim", false]
	return [
		{"name": "Floor", "parts": [
			[Vector3(2, 0.1, 2), Vector3(0, -0.05, 0), "floor", true]]},
		{"name": "Floor Alt", "parts": [
			[Vector3(2, 0.1, 2), Vector3(0, -0.05, 0), "floor_alt", true]]},
		{"name": "Ceiling", "parts": [
			[Vector3(2, 0.1, 2), Vector3(0, H + 0.05, 0), "ceiling", true]]},
		{"name": "Wall", "parts": [
			[Vector3(2, H, T), Vector3(0, H / 2, z), "wall", true], base]},
		{"name": "Wall Corner", "parts": [
			[Vector3(2, H, T), Vector3(0, H / 2, z), "wall", true],
			[Vector3(T, H, 2 - T), Vector3(x, H / 2, T / 2), "wall", true], base,
			[Vector3(T + 0.02, 0.12, 2 - T), Vector3(x, 0.06, T / 2), "trim", false]]},
		{"name": "Doorway", "parts": [
			[Vector3(post_w, H, T), Vector3(-1 + post_w / 2, H / 2, z), "wall", true],
			[Vector3(post_w, H, T), Vector3(1 - post_w / 2, H / 2, z), "wall", true],
			[Vector3(DOOR_W, H - DOOR_H, T), Vector3(0, (H + DOOR_H) / 2, z), "wall", true],
			[Vector3(DOOR_W + 0.1, 0.08, T + 0.04), Vector3(0, DOOR_H + 0.04, z), "trim", false]]},
		{"name": "Window Wall", "parts": [
			[Vector3(2, 1.0, T), Vector3(0, 0.5, z), "wall", true],
			[Vector3(2, 0.8, T), Vector3(0, 2.6, z), "wall", true],
			[Vector3(2, 1.2, 0.05), Vector3(0, 1.6, z), "glass", true],
			[Vector3(2, 0.05, T + 0.1), Vector3(0, 1.025, z), "trim", false]]},
		{"name": "Wall Block", "parts": [
			[Vector3(2, H, 2), Vector3(0, H / 2, 0), "wall", true]]},
		{"name": "Counter", "parts": [
			[Vector3(1.9, 1.0, 0.6), Vector3(0, 0.5, 0), "wood", true],
			[Vector3(2.0, 0.05, 0.8), Vector3(0, 1.025, 0), "trim", false]]},
		{"name": "Step", "parts": [
			[Vector3(2, 0.5, 2), Vector3(0, 0.25, 0), "floor_alt", true]]},
	]


# --- Mesh / collision building ----------------------------------------------

func _build_mesh(parts: Array) -> ArrayMesh:
	var by_mat := {}
	for p in parts:
		by_mat.get_or_add(p[2], []).append(p)
	var mesh := ArrayMesh.new()
	for key in by_mat:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p in by_mat[key]:
			var box := BoxMesh.new()
			box.size = p[0]
			st.append_from(box, 0, Transform3D(Basis(), p[1]))
		st.set_material(mats[key])
		st.commit(mesh)
	return mesh


func _build_shapes(parts: Array) -> Array:
	var shapes := []
	for p in parts:
		if p[3]:
			var shape := BoxShape3D.new()
			shape.size = p[0]
			shapes.append(shape)
			shapes.append(Transform3D(Basis(), p[1]))
	return shapes


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


func _glass_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.7, 0.85, 0.95, 0.35)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.1
	return m


# --- Preview icons for the GridMap palette -----------------------------------

func _make_previews(lib: MeshLibrary) -> void:
	if DisplayServer.get_name() == "headless":
		print("Headless: skipping preview icons (palette will show names only).")
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(PREVIEW_SIZE, PREVIEW_SIZE)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)

	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(3.2, 3.6, 3.2), Vector3(0, 1.0, 0))
	cam.fov = 55

	var light := DirectionalLight3D.new()
	vp.add_child(light)
	light.rotation_degrees = Vector3(-50, 30, 0)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.5
	vp.add_child(env)

	var mi := MeshInstance3D.new()
	vp.add_child(mi)
	for id in lib.get_item_list():
		mi.mesh = lib.get_item_mesh(id)
		for i in 3:
			await RenderingServer.frame_post_draw
		lib.set_item_preview(id, ImageTexture.create_from_image(vp.get_texture().get_image()))
	vp.queue_free()


# --- Sample level ------------------------------------------------------------

const N := 0
const W := 90
const S := 180
const E := 270


func _build_sandbox(lib: MeshLibrary) -> PackedScene:
	var root_node := Node3D.new()
	root_node.name = "GridMapSandbox"

	var env := WorldEnvironment.new()
	env.name = "WorldEnvironment"
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(1, 1, 0.97)
	env.environment.ambient_light_energy = 0.35
	_add(root_node, env)

	var floors := _gridmap("Floor", lib)
	var walls := _gridmap("Walls", lib)
	var ceiling := _gridmap("Ceiling", lib)
	for gm in [floors, walls, ceiling]:
		_add(root_node, gm)

	var ids := {}
	for id in lib.get_item_list():
		ids[lib.get_item_name(id)] = id
	var ctx := {"floors": floors, "walls": walls, "ceiling": ceiling, "ids": ids}

	# Lobby 6x6, exam room 3x3 to the east, hallway 3x4 to the south-east.
	# Doors and windows can't go on corner cells (one tile per cell).
	_room(ctx, Rect2i(0, 0, 6, 6), "Floor",
		{Vector2i(5, 1): E, Vector2i(5, 4): E},
		{Vector2i(1, 5): S, Vector2i(2, 5): S, Vector2i(3, 5): S, Vector2i(4, 5): S})
	_room(ctx, Rect2i(6, 0, 3, 3), "Floor Alt", {Vector2i(6, 1): W}, {Vector2i(8, 1): E})
	_room(ctx, Rect2i(6, 3, 3, 4), "Floor", {Vector2i(6, 4): W}, {})

	# Reception counter and a couple of steps to hop on.
	for cx in range(1, 4):
		walls.set_cell_item(Vector3i(cx, 0, 2), ids["Counter"], _orient(walls, N))
	walls.set_cell_item(Vector3i(7, 0, 5), ids["Step"], 0)

	# One ceiling light per room.
	for p in [Vector3(6, 2.7, 6), Vector3(15, 2.7, 3), Vector3(15, 2.7, 10)]:
		var l := OmniLight3D.new()
		l.name = "CeilingLight"
		l.position = p
		l.omni_range = 9.0
		l.light_energy = 1.2
		l.light_color = Color(1, 0.98, 0.92)
		_add(root_node, l)

	var player: Node3D = load("res://player.tscn").instantiate()
	player.name = "player"
	player.position = Vector3(3, 1.3, 1)
	player.rotation_degrees.y = 180
	root_node.add_child(player)
	player.owner = root_node
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.position = Vector3(0, 0.6, 0)
	cam.fov = 85
	cam.current = true
	player.add_child(cam)
	cam.owner = root_node

	var scene := PackedScene.new()
	scene.pack(root_node)
	root_node.free()
	return scene


func _gridmap(node_name: String, lib: MeshLibrary) -> GridMap:
	var gm := GridMap.new()
	gm.name = node_name
	gm.mesh_library = lib
	gm.cell_size = CELL_SIZE
	gm.cell_center_y = false
	return gm


func _add(parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = parent


func _orient(gm: GridMap, degrees: int) -> int:
	return gm.get_orthogonal_index_from_basis(Basis(Vector3.UP, deg_to_rad(degrees)))


## Fills a rectangular room with floor + ceiling and puts walls on its
## perimeter. `doors` / `windows` map a perimeter cell to the edge (N/W/S/E)
## that gets a doorway / window instead of a plain wall.
func _room(ctx: Dictionary, r: Rect2i, floor_tile: String, doors: Dictionary, windows: Dictionary) -> void:
	var ids: Dictionary = ctx.ids
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var c := Vector3i(x, 0, z)
			ctx.floors.set_cell_item(c, ids[floor_tile], 0)
			ctx.ceiling.set_cell_item(c, ids["Ceiling"], 0)

			var edges := []
			if z == r.position.y: edges.append(N)
			if x == r.position.x: edges.append(W)
			if z == r.end.y - 1: edges.append(S)
			if x == r.end.x - 1: edges.append(E)

			var key := Vector2i(x, z)
			var gm: GridMap = ctx.walls
			if key in doors:
				gm.set_cell_item(c, ids["Doorway"], _orient(gm, doors[key]))
			elif key in windows:
				gm.set_cell_item(c, ids["Window Wall"], _orient(gm, windows[key]))
			elif edges.size() == 1:
				gm.set_cell_item(c, ids["Wall"], _orient(gm, edges[0]))
			elif edges.size() == 2:
				# Corner tile covers N+W; rotating 90 deg steps it W+S, S+E, E+N.
				var rot := {[N, W]: N, [W, S]: W, [S, E]: S, [N, E]: E}
				edges.sort()
				gm.set_cell_item(c, ids["Wall Corner"], _orient(gm, rot[edges]))

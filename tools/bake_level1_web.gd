extends SceneTree
## Makes a browser-ready copy of level 1: res://web_export/level_1_web.tscn.
##
## The Cyclops add-on builds its platform meshes at runtime and depends on
## editor-only classes, so it can't run in a web export. This bakes the
## generated meshes and collision shapes into plain Godot nodes. Re-run after
## editing level 1, then export the "Web - Level 1" preset:
##
##   Godot_v4.6.2-stable_win64_console.exe --headless --path . --script res://tools/bake_level1_web.gd
##   Godot_v4.6.2-stable_win64_console.exe --headless --path . --export-release "Web - Level 1" build/web/index.html

const SOURCE := "res://level_1.tscn"
const PLATFORM_NODE := "Level1PlatformNode3D"
const OUT := "res://web_export/level_1_web.tscn"


func _initialize() -> void:
	_run()


func _run() -> void:
	var level: Node3D = load(SOURCE).instantiate()
	var old_platform: Node3D = level.get_node(PLATFORM_NODE)

	# Let the Cyclops blocks build their meshes inside the tree.
	var live: Node3D = load(old_platform.scene_file_path).instantiate()
	root.add_child(live)
	await process_frame
	await process_frame

	var baked := _bake(live)
	baked.name = PLATFORM_NODE
	baked.transform = old_platform.transform
	live.queue_free()

	var index := old_platform.get_index()
	level.remove_child(old_platform)
	old_platform.free()
	level.add_child(baked)
	level.move_child(baked, index)
	baked.owner = level
	_set_owner(baked, level)

	var scene := PackedScene.new()
	scene.pack(level)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	var err := ResourceSaver.save(scene, OUT)
	print("Saved %s: %s" % [OUT, error_string(err)])
	level.free()
	quit()


## Copies a node tree as plain nodes: Node3D, MeshInstance3D, StaticBody3D and
## CollisionShape3D, keeping transforms, meshes and shapes but no scripts.
func _bake(src: Node) -> Node3D:
	var dst: Node3D
	if src is MeshInstance3D:
		dst = MeshInstance3D.new()
		dst.mesh = src.mesh
		dst.material_override = src.material_override
		for i in src.get_surface_override_material_count():
			dst.set_surface_override_material(i, src.get_surface_override_material(i))
	elif src is StaticBody3D:
		dst = StaticBody3D.new()
		dst.collision_layer = src.collision_layer
		dst.collision_mask = src.collision_mask
	elif src is CollisionShape3D:
		dst = CollisionShape3D.new()
		dst.shape = src.shape
		dst.disabled = src.disabled
	else:
		dst = Node3D.new()
	dst.name = String(src.name).replace("@", "_")
	if src is Node3D:
		dst.transform = src.transform
		dst.visible = src.visible
	for child in src.get_children(true):
		if child is Node3D:
			dst.add_child(_bake(child))
	return dst


func _set_owner(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		child.owner = owner_node
		_set_owner(child, owner_node)

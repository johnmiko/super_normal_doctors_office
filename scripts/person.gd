@tool
extends Node3D
## A Kenney "Animated Characters" person (CC0, kenney.nl). Pick a body, a skin
## and a pose in the Inspector; the model is created by this script, so the
## node has no children of its own. Put the node's origin on the floor; for
## sitting poses put it on the chair's origin (the hips land on the seat).

enum Body { MEDIUM, FEMININE, LARGE, SMALL }
enum Outfit { ADVENTURER, CRIMINAL, CYBORG, SKATER_FEMININE, SKATER_MASCULINE }
enum Pose { STANDING, SITTING, SITTING_ARMS_FORWARD, SITTING_ARMS_UP }

const BODY_FILES := ["character-medium", "character-feminine", "character-large", "character-small"]
const SKIN_FILES := ["adventurer", "criminal-masculine", "cyborg-feminine", "skater-feminine", "skater-masculine"]
const DIR := "res://characters/kenney/"
const MODEL_SCALE := 0.5   # the models are about 3.2 units tall
const SEAT_HEIGHT := 0.72  # metres: Chair_A seat top is 0.66, hips sit a bit above
const SEAT_BACK := -0.12   # how far behind the node's origin the hips sit

@export var body: Body = Body.MEDIUM:
	set(v):
		body = v
		_rebuild()
@export var skin: Outfit = Outfit.ADVENTURER:
	set(v):
		skin = v
		_rebuild()
@export var pose: Pose = Pose.STANDING:
	set(v):
		pose = v
		_rebuild()

var _model: Node3D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _model:
		_model.queue_free()
		_model = null
	_model = load(DIR + "models/%s.glb" % BODY_FILES[body]).instantiate()
	_model.scale = Vector3.ONE * MODEL_SCALE
	# Internal children aren't saved into the scene file.
	add_child(_model, false, Node.INTERNAL_MODE_FRONT)

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(DIR + "skins/%s.png" % SKIN_FILES[skin])
	mat.roughness = 0.9
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = mat

	var sk: Skeleton3D = _model.find_children("*", "Skeleton3D", true, false)[0]
	if pose == Pose.STANDING:
		if not Engine.is_editor_hint():
			_play_idle()
		return
	_sit(sk)


func _play_idle() -> void:
	var src: Node = load(DIR + "animations/idle.glb").instantiate()
	var src_player: AnimationPlayer = src.find_children("*", "AnimationPlayer", true, false)[0]
	var anim: Animation = src_player.get_animation("Idle").duplicate()
	src.free()
	anim.loop_mode = Animation.LOOP_LINEAR
	var lib := AnimationLibrary.new()
	lib.add_animation("idle", anim)
	var ap := AnimationPlayer.new()
	_model.add_child(ap)
	ap.add_animation_library("", lib)
	ap.play("idle")
	# Start at a random point so people don't breathe in sync.
	ap.seek(randf() * anim.length, true)


## Bends the bind (T) pose into a seated pose. Rotations are given around
## model-space axes (the model faces +Z, its left is +X).
func _sit(sk: Skeleton3D) -> void:
	for side in ["Left", "Right"]:
		var s := 1.0 if side == "Left" else -1.0
		_rot(sk, side + "UpLeg", Vector3.RIGHT, -90)   # thighs forward
		_rot(sk, side + "Leg", Vector3.RIGHT, 90)      # shins back down
		match pose:
			Pose.SITTING:
				_rot(sk, side + "Arm", Vector3.BACK, s * -78)       # arms down
				_rot(sk, side + "ForeArm", Vector3.UP, s * -60)     # hands on lap
			Pose.SITTING_ARMS_FORWARD:
				_rot(sk, side + "Arm", Vector3.UP, s * -90)          # zombie arms
			Pose.SITTING_ARMS_UP:
				_rot(sk, side + "Arm", Vector3.BACK, s * 80)        # arms in the air

	# Put the hips on the seat.
	var hips := sk.get_bone_global_pose(sk.find_bone("Hips")).origin * MODEL_SCALE
	_model.position = Vector3(0, SEAT_HEIGHT - hips.y, SEAT_BACK - hips.z)


## Rotates a bone by `degrees` around a model-space axis, relative to its rest.
func _rot(sk: Skeleton3D, bone: String, axis: Vector3, degrees: float) -> void:
	var i := sk.find_bone(bone)
	if i < 0:
		return
	var rest_local := sk.get_bone_rest(i).basis.get_rotation_quaternion()
	var rest_global := sk.get_bone_global_rest(i).basis.get_rotation_quaternion()
	var r := Quaternion(axis, deg_to_rad(degrees))
	sk.set_bone_pose_rotation(i, rest_local * rest_global.inverse() * r * rest_global)

@tool
extends Node3D
## A stickman NPC. Put the stickman model as a child of this node and pick a
## pose. Sitting poses also show in the editor; standing plays the idle
## animation in game. The node's origin goes on the floor (for sitting, place
## it where the chair is: the hips are lowered onto the seat automatically).

enum Pose { STANDING, SITTING, SITTING_ARMS_FORWARD, SITTING_ARMS_UP }

@export var pose: Pose = Pose.STANDING:
	set(value):
		pose = value
		if is_inside_tree():
			_apply_pose()

const SEAT_DROP := -0.24  # model-space units (before this node's scale)


func _ready() -> void:
	_apply_pose()


func _apply_pose() -> void:
	var skeletons := find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var sk: Skeleton3D = skeletons[0]
	var model: Node3D = get_child(0) if get_child_count() > 0 else null
	sk.reset_bone_poses()
	if model:
		model.position.y = 0.0

	if pose == Pose.STANDING:
		if not Engine.is_editor_hint():
			var players := find_children("*", "AnimationPlayer", true, false)
			if not players.is_empty():
				var ap: AnimationPlayer = players[0]
				var anim_name: StringName = ap.get_animation_list()[0]
				ap.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
				ap.play(anim_name)
				# Start at a random point so several stickmen don't move in sync.
				ap.seek(randf() * ap.current_animation_length, true)
		return

	if model:
		model.position.y = SEAT_DROP
	for side in [["Left", "024", "025", "09"], ["Right", "00", "029", "017"]]:
		_rot(sk, "mixamorig_%sUpLeg_%s" % [side[0], side[1]], Vector3.RIGHT, 90)
		_rot(sk, "mixamorig_%sLeg_%s" % [side[0], side[2]], Vector3.RIGHT, -90)
		var arm := "mixamorig_%sArm_%s" % [side[0], side[3]]
		match pose:
			Pose.SITTING:
				_rot(sk, arm, Vector3.RIGHT, 70)
			Pose.SITTING_ARMS_FORWARD:
				_rot(sk, arm, Vector3.BACK, 70)
			Pose.SITTING_ARMS_UP:
				_rot(sk, arm, Vector3.RIGHT, -70)


func _rot(sk: Skeleton3D, bone: String, axis: Vector3, degrees: float) -> void:
	var i := sk.find_bone(bone)
	if i < 0:
		return
	var rest := sk.get_bone_rest(i).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(i, rest * Quaternion(axis, deg_to_rad(degrees)))

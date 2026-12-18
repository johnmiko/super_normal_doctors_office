extends CharacterBody3D


@export var  SPEED = 5.0
const JUMP_VELOCITY = 4.5
@export var sensivity = 0.3
var fov = false
var lerp_speed= 1

func _ready():

	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")


func _input(event):
	# Esc frees the mouse; clicking in the game window captures it again.
	# (Browsers also only allow mouse capture after a click.)
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_viewport().set_input_as_handled()  # don't also count as a click
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		$Camera.rotation_degrees.x -= event.relative.y * sensivity
		$Camera.rotation_degrees.x = clamp($Camera.rotation_degrees.x, -90, 90)
		rotation_degrees.y -= event.relative.x * sensivity

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Handle Jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if Input.is_action_pressed("RUN"):
		$Camera.fov +=2
		$Camera.fov = clamp($Camera.fov,85,110)
		SPEED = 7.0
	if  Input.is_action_just_released("RUN"):
		$Camera.fov = 85
		SPEED = 5.0

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()


func _on_fall_area_area_3d_body_entered(body):
	# Load the fall area
	if body.name=="player":
		get_tree().change_scene_to_file("res://node_3d.tscn")



func _on_to_level_2_area_3d_2_body_entered(body):
	# This is not working, need to copy over the code from the receptionist
	if body.name=="player":
		# The web demo ships only level 1, so end there if level 2 isn't packed.
		if ResourceLoader.exists("res://level_2.tscn"):
			get_tree().change_scene_to_file.call_deferred("res://level_2.tscn")
		else:
			_show_end_message()


func _show_end_message():
	if has_node("EndMessage"):
		return
	var layer = CanvasLayer.new()
	layer.name = "EndMessage"
	var label = Label.new()
	label.text = "Thanks for playing Level 1!"
	label.add_theme_font_size_override("font_size", 48)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	layer.add_child(label)
	add_child(layer)




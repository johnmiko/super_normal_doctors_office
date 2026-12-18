extends Node3D
## A door that swings open when the player walks up to it and loads another
## scene once they step through. Expects these children:
##   Hinge (Node3D)       - rotates to open; put the door model under it
##   Proximity (Area3D)   - in front of the door; opens it
##   Threshold (Area3D)   - just past the doorway; loads target_scene
##   Sign (Label3D)       - optional; shows sign_text
## With an empty target_scene it is just a door that opens.

@export_file("*.tscn") var target_scene := "res://level_1.tscn"
## Used instead of target_scene in the web demo build (feature tag "web_demo").
@export_file("*.tscn") var web_target_scene := "res://web_export/level_1_web.tscn"
@export var sign_text := ""
@export var open_degrees := 95.0
@export var open_time := 0.6

var _open := false


func _ready() -> void:
	$Proximity.body_entered.connect(_on_proximity_entered)
	$Threshold.body_entered.connect(_on_threshold_entered)
	if sign_text != "":
		$Sign.text = sign_text


func _on_proximity_entered(body: Node3D) -> void:
	if _open or not body is CharacterBody3D:
		return
	_open = true
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property($Hinge, "rotation_degrees:y", open_degrees, open_time)


func _on_threshold_entered(body: Node3D) -> void:
	if target_scene == "" or not body is CharacterBody3D:
		return
	var path := target_scene
	if OS.has_feature("web_demo") and web_target_scene != "":
		path = web_target_scene
	if not ResourceLoader.exists(path):
		_show_unfinished_message()
		return
	get_tree().call_deferred("change_scene_to_file", path)


## The next level hasn't been made yet (or isn't in this build).
func _show_unfinished_message() -> void:
	if has_node("Unfinished"):
		return
	var layer := CanvasLayer.new()
	layer.name = "Unfinished"
	var label := Label.new()
	label.text = "The next room is still under construction.\nThanks for playing!"
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", Color(0.12, 0.27, 0.42))
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 12)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	layer.add_child(label)
	add_child(layer)

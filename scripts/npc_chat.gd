extends Node3D
## Lets the player talk to an NPC: walk into the TalkZone (Area3D child) and
## press the "chat" action (left click). Shows the Hint (Label3D child) while
## the player is close enough.

@export_file("*.json") var dialogue_file := "res://dialogue/reception_dialogue1.json"
@export var dialogue_path: NodePath

var _player_near := false
var _talking := false


func _ready() -> void:
	$TalkZone.body_entered.connect(func(b): if b is CharacterBody3D: _set_near(true))
	$TalkZone.body_exited.connect(func(b): if b is CharacterBody3D: _set_near(false))
	get_node(dialogue_path).dialogue_finished.connect(func(): _talking = false; _set_near(_player_near))
	_set_near(false)


func _set_near(near: bool) -> void:
	_player_near = near
	$Hint.visible = near and not _talking


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and not _talking and event.is_action_pressed("chat"):
		_talking = true
		$Hint.visible = false
		get_node(dialogue_path).start(dialogue_file)

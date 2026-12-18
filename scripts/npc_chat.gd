extends Node3D
## Lets the player talk to an NPC: walk into the TalkZone (Area3D child) and
## press the "chat" action (left click). Shows the Hint (Label3D child) while
## the player is close enough.

## Leave empty for someone who has nothing to say yet.
@export_file("*.json") var dialogue_file := "res://dialogue/reception_dialogue1.json"
@export var dialogue_path: NodePath
## Start talking by itself the first time the player walks up, without a click.
@export var greet_on_first_approach := false

var _player_near := false
var _talking := false
var _greeted := false


func _ready() -> void:
	$TalkZone.body_entered.connect(func(b): if b is CharacterBody3D: _set_near(true))
	$TalkZone.body_exited.connect(func(b): if b is CharacterBody3D: _set_near(false))
	get_node(dialogue_path).dialogue_finished.connect(func(): _talking = false; _set_near(_player_near))
	_set_near(false)


func _set_near(near: bool) -> void:
	_player_near = near and dialogue_file != ""
	near = _player_near
	$Hint.visible = near and not _talking
	if near and greet_on_first_approach and not _greeted:
		_start_talking()


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and not _talking and event.is_action_pressed("chat"):
		get_viewport().set_input_as_handled()  # only one person answers a click
		_start_talking()


func _start_talking() -> void:
	_greeted = true
	_talking = true
	$Hint.visible = false
	get_node(dialogue_path).start(dialogue_file)

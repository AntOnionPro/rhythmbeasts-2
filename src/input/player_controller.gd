class_name PlayerController
extends Node
## Turns the keyboard into commands.

const ATTACKS: Array[StringName] = [&"attack_1", &"attack_2", &"attack_3"]

@export var conductor: Conductor

## Milliseconds that the player hears the song late, or negative if they press early.
var calibration_ms := 0

var _next := FighterCommand.new()


## The moment of an attack is taken as soon as the key arrives, not in the next step.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"jump"):
		_next.jump = true
	if event.is_action_pressed(&"move_down"):
		_next.drop = true
	for i in ATTACKS.size():
		if event.is_action_pressed(ATTACKS[i]) and not _next.attack:
			_next.attack = i + 1
			_next.attack_song_ms = roundi(conductor.get_song_position() * 1000.0) - calibration_ms


## Returns what was pressed since the last time it was called.
func take_command() -> FighterCommand:
	var command := _next
	command.move = roundi(Input.get_axis(&"move_left", &"move_right"))
	command.block = Input.is_action_pressed(&"block")
	_next = FighterCommand.new()
	return command

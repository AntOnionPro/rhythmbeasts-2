class_name PlayerController
extends Node
## Turns the keyboard into commands.

const ATTACKS: Array[StringName] = [&"attack_1", &"attack_2"]
## One for each [enum SpecialMove.Hand].
const SPECIALS: Array[StringName] = [&"attack_3", &"attack_3_other"]

@export var conductor: Conductor

var _next := FighterCommand.new()
## Keys of the special move that have not been taken yet. Two can arrive in the same step.
var _specials: Array[SpecialMove.Hand] = []


## The moment of an attack is taken as soon as the key arrives, not in the next step.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"jump"):
		_next.jump = true
	if event.is_action_pressed(&"move_down"):
		_next.drop = true
	for i in SPECIALS.size():
		if event.is_action_pressed(SPECIALS[i]) and _specials.size() < SPECIALS.size():
			_specials.append(i + 1 as SpecialMove.Hand)
	for i in ATTACKS.size():
		if event.is_action_pressed(ATTACKS[i]) and not _next.attack:
			_next.attack = i + 1
			var heard_ms := roundi(conductor.get_song_position() * 1000.0)
			_next.attack_song_ms = heard_ms - Settings.calibration_ms


## Returns what was pressed since the last time it was called.
func take_command() -> FighterCommand:
	var command := _next
	command.move = roundi(Input.get_axis(&"move_left", &"move_right"))
	command.glide = Input.is_action_pressed(&"jump")
	command.block = Input.is_action_pressed(&"block")
	command.charge = SPECIALS.all(
		func(action: StringName) -> bool: return Input.is_action_pressed(action)
	)
	if _specials:
		command.special = _specials.pop_front()
	_next = FighterCommand.new()
	return command

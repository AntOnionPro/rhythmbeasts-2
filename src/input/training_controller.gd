class_name TrainingController
extends Node
## Controls a rival that always does the same thing, to practice against it.

enum Mode { STILL, BLOCK, ATTACK }

@export var conductor: Conductor

var mode := Mode.STILL

var _attack_pending := false


func _ready() -> void:
	conductor.beat.connect(_on_beat)


func change_mode() -> void:
	mode = wrapi(mode + 1, 0, Mode.size()) as Mode
	_attack_pending = false


func take_command() -> FighterCommand:
	var command := FighterCommand.new()
	command.block = mode == Mode.BLOCK
	if _attack_pending:
		_attack_pending = false
		command.attack = 1
		command.attack_song_ms = roundi(conductor.get_song_position() * 1000.0)
	return command


func _on_beat(_index: int) -> void:
	_attack_pending = mode == Mode.ATTACK

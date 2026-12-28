class_name CpuClash
extends RefCounted
## How the CPU plays a clash. It fails by itself, as much as its difficulty says.

## Steps between its hits when there is no beat to follow, and how much its error adds to them.
const PRESS_STEPS := 12
const ERROR_DIVISOR := 8.0
const HEAVY_CHANCE := 0.3

var data: CpuData
var random: RandomNumberGenerator

var _target_beat := -1
var _press_beat := 0.0
var _wait := 0


## [param beat] is the one of the song and [param beat_ms] is how long it lasts.
func take_command(is_musical: bool, beat: float, beat_ms: float) -> FighterCommand:
	var command := FighterCommand.new()
	if is_musical:
		if roundi(beat) != _target_beat:
			_target_beat = roundi(beat)
			var error := random.randfn(0.0, data.timing_error_ms) / beat_ms
			var limit := CpuController.MAX_ERROR_BEATS
			_press_beat = _target_beat + clampf(error, -limit, limit)
		elif _press_beat >= 0.0 and beat >= _press_beat:
			_press_beat = -1.0
			_press(command)
		return command
	_wait -= 1
	if _wait <= 0:
		_wait = PRESS_STEPS + roundi(absf(random.randfn(0.0, data.timing_error_ms / ERROR_DIVISOR)))
		_press(command)
	return command


func _press(command: FighterCommand) -> void:
	command.attack = 2 if random.randf() < HEAVY_CHANCE else 1

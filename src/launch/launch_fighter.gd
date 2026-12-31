class_name LaunchFighter
extends RefCounted
## Everything about a fighter that changes during a launch fight. Distances are in hundredths of a
## pixel, speeds in the same per step, and times in steps.

enum Status {
	FREE,
	ATTACKING,
	BLOCKING,
	## Held by a hit, close to the rival.
	HIT,
	## Flying after the last hit of a combo.
	LAUNCHED,
	## Out of the stage, with a life less.
	OUT,
}

const LIVES := 3
const BASE_FLOOR := 0
const NO_FLOOR := -1
const NO_BEAT := -1_000_000

var index := 0
## Middle of the feet.
var x := 0
var y := 0
var velocity_x := 0
var velocity_y := 0
var facing := 1
## Which floor it is on: the base, [constant NO_FLOOR] or one of the ones that turn.
var floor_id := BASE_FLOOR
var has_air_jumped := false
var is_fast_falling := false
## Steps in which it goes through the floors that turn.
var drop_steps := 0
var running := false
var last_move := 0
var tap_direction := 0
var tap_steps := 0

## The more it has, the farther it flies.
var damage := 0
var lives := LIVES
var status := Status.FREE
var status_steps := 0
## Steps that a hit stops it in its place.
var freeze_steps := 0
## Steps without being hit after coming back.
var safe_steps := 0

var attack := 0
var attack_step := 0
var attack_on_time := false
var has_connected := false
var buffered_attack := 0
var buffered_on_time := false
var buffer_steps := 0
var pressed_beat := NO_BEAT
## Hits in a row on the beat, and steps since the last one.
var combo := 0
var combo_steps := 0

var guard_hits := 0
var guard_memory_steps := 0
var guard_lock_steps := 0


func is_on_floor() -> bool:
	return floor_id != NO_FLOOR


func copy() -> LaunchFighter:
	var other := LaunchFighter.new()
	for value in _get_names():
		other.set(value, get(value))
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	return _get_names().map(func(value: StringName) -> Variant: return get(value))


func _get_names() -> Array[StringName]:
	var names: Array[StringName] = []
	for property in get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			names.append(property.name)
	return names

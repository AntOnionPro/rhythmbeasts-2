class_name LaunchSounds
extends SoundPlayer
## Chooses the sounds of each step of a launch fight.

@export var swings: Array[SoundData] = []
@export var hits: Array[SoundData] = []
@export var on_time: SoundData
@export var weak_hit: SoundData
@export var block: SoundData
@export var guard_break: SoundData
@export var launch: SoundData
@export var knockout: SoundData
@export var final_knockout: SoundData
@export var jump: SoundData
@export var warning: SoundData
@export var pull: SoundData
@export var visit: SoundData
@export var merge: SoundData


## Only the rhythm of [param listener] is heard.
func play_step(
	previous: LaunchState, current: LaunchState, events: Array[LaunchEvent], listener: int
) -> void:
	for i in current.fighters.size():
		var before := previous.fighters[i]
		var after := current.fighters[i]
		if after.attack and after.attack_step == 1 and before.attack_step != 1:
			play(swings[after.attack - 1])
			if after.attack_on_time and i == listener:
				play(on_time)
		if after.has_air_jumped and not before.has_air_jumped:
			play(jump)
	if LaunchStage.is_warning(current.clock) and not LaunchStage.is_warning(previous.clock):
		play(warning)
	for event in events:
		play(_get_sound(event, current))


func _get_sound(event: LaunchEvent, state: LaunchState) -> SoundData:
	var sound: SoundData
	match event.type:
		LaunchEvent.Type.HIT:
			sound = weak_hit if event.is_weak else hits[event.attack - 1]
		LaunchEvent.Type.LAUNCH:
			sound = launch
		LaunchEvent.Type.BLOCK:
			sound = block
		LaunchEvent.Type.GUARD_BREAK:
			sound = guard_break
		LaunchEvent.Type.PULL:
			sound = pull
		LaunchEvent.Type.VISIT:
			sound = visit
		LaunchEvent.Type.MERGE:
			sound = merge
		LaunchEvent.Type.OUT:
			sound = knockout if state.fighters[event.fighter].lives else final_knockout
	return sound

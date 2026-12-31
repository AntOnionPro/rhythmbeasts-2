class_name FightSounds
extends SoundPlayer
## Chooses the sounds of each step of the fight. It only reads the fight.

## One for each attack. The third one is of each swipe of the wolf, the fourth one of the fire
## of the pig, the fifth one of the fans of the panda the sixth one of the wind of the
## eagle and the seventh one of the water of the turtle.
@export var swings: Array[SoundData] = []
@export var hits: Array[SoundData] = []
## Over the swing of an attack on the beat. It is heard when the attack starts, because when it
## connects the beat has already passed.
@export var on_time: SoundData
## Instead of the one of the attack, when it was off the beat in a musical fight.
@export var weak_hit: SoundData
@export var block: SoundData
@export var guard_break: SoundData
@export var knockout: SoundData
@export var final_knockout: SoundData
@export var lava_warning: SoundData
@export var lava_fall: SoundData
@export var burn: SoundData
## Each time that the fire left by a combo hurts again.
@export var scorch: SoundData
@export var hay_take: SoundData
@export var hay_break: SoundData
@export var charge: SoundData
@export var flames: SoundData
@export var mud: SoundData
@export var fan_pick: SoundData
@export var petals: SoundData
@export var flap: SoundData
@export var dive: SoundData
@export var splash: SoundData
@export var acid_rain: SoundData

## Fighter whose rhythm is heard: the one of the player, or nobody in a free fight.
var listener := 0
## The ones of always the same keys, of each fighter.
var combos: Array[Array] = [[], []]


func play_step(
	previous: FightState, current: FightState, events: Array[FightEvent], stage: StageView
) -> void:
	for sound in get_sounds(previous, current, events, stage):
		play(sound)


## Returns each sound only once, even if both fighters cause it.
func get_sounds(
	previous: FightState, current: FightState, events: Array[FightEvent], stage: StageView
) -> Array[SoundData]:
	var found: Array[SoundData] = []
	for i in current.fighters.size():
		_add_fighter(found, i, previous.fighters[i], current.fighters[i])
	for i in current.fall_beats.size():
		var phase := LavaFalls.get_phase(current, i)
		if phase != LavaFalls.get_phase(previous, i):
			match phase:
				LavaFalls.Phase.WARNING:
					_add(found, lava_warning)
				LavaFalls.Phase.FALLING:
					_add(found, lava_fall)
	var floor_index := FloorFlames.get_burning(current)
	if floor_index >= 0 and floor_index != FloorFlames.get_burning(previous):
		_add(found, flames)
	if current.gusts.size() > previous.gusts.size():
		_add(found, petals)
	if current.hunt_steps == 1:
		_add(found, dive)
	if current.rain_steps == 1:
		_add(found, acid_rain)
	if FightSimulation.SPRING_STEPS in current.spring_steps:
		_add(found, stage.spring_sound)
	for event in events:
		_add(found, _get_event_sound(event, current, stage))
	return found


func _add_fighter(
	found: Array[SoundData], index: int, before: FighterState, after: FighterState
) -> void:
	if after.attack and after.attack_step == 1 and before.attack_step != 1:
		var combo: ComboData = combos[index][after.finisher - 1] if after.finisher else null
		_add(found, _get_of_attack(swings, combo.sound if combo else after.attack))
		if after.attack_on_time and index == listener:
			_add(found, on_time)
	if after.special_swipes > before.special_swipes:
		_add(found, _get_of_attack(swings, SpecialMove.ATTACK))
	if after.charge_steps == 1 and not before.charge_steps:
		_add(found, charge)
	if after.ball_speed and not before.ball_speed:
		_add(found, _get_of_attack(swings, FireballMove.ATTACK))
	for i in after.fans.size():
		_add_fan(found, before.fans[i].status, after.fans[i].status)
	if after.has_air_jumped and not before.has_air_jumped:
		_add(found, flap)
	if (after.wind.whirl_steps == 1) or (after.wind.gust_speed and not before.wind.gust_speed):
		_add(found, _get_of_attack(swings, WindMove.ATTACK))
	var has_wave := after.water.wave_speed and not before.water.wave_speed
	if has_wave or (after.water.bubble_speed and not before.water.bubble_speed):
		_add(found, _get_of_attack(swings, WaterMove.ATTACK))
	if after.is_in_water and not before.is_in_water:
		_add(found, splash)
	if after.status != before.status:
		if after.status in [FighterState.Status.DIVING, FighterState.Status.EMERGING]:
			_add(found, mud)
	if after.has_hay and not before.has_hay:
		_add(found, hay_take)


func _add_fan(found: Array[SoundData], before: FanState.Status, after: FanState.Status) -> void:
	if after == before:
		return
	if after == FanState.Status.FLYING:
		_add(found, _get_of_attack(swings, FanMove.ATTACK))
	elif after == FanState.Status.HELD:
		_add(found, fan_pick)


func _get_event_sound(event: FightEvent, state: FightState, stage: StageView) -> SoundData:
	var sound: SoundData
	match event.type:
		FightEvent.Type.CLASH_END:
			sound = guard_break
		FightEvent.Type.FIXED_COMBO:
			sound = _get_of_attack(hits, event.combo.sound)
		FightEvent.Type.HIT, FightEvent.Type.CLASH_HIT:
			sound = weak_hit if event.is_weak else _get_of_attack(hits, event.attack)
		FightEvent.Type.PETALS:
			sound = _get_of_attack(hits, FanMove.ATTACK)
		FightEvent.Type.HUNT:
			sound = _get_of_attack(hits, WindMove.ATTACK)
		FightEvent.Type.ACID:
			sound = _get_of_attack(hits, WaterMove.ATTACK)
		FightEvent.Type.BLOCK:
			sound = block
		FightEvent.Type.HAY:
			sound = hay_break
		FightEvent.Type.GUARD_BREAK:
			sound = guard_break
		FightEvent.Type.BURN:
			sound = burn
		FightEvent.Type.SCORCH:
			sound = scorch
		FightEvent.Type.DRUM:
			sound = stage.drum_sound
		FightEvent.Type.SONG_COMBO:
			sound = stage.burst_sound
		FightEvent.Type.KNOCKOUT:
			sound = final_knockout if MatchRules.has_winner(state) else knockout
	return sound


func _get_of_attack(sounds: Array[SoundData], attack: int) -> SoundData:
	return sounds[attack - 1] if attack <= sounds.size() else null


func _add(found: Array[SoundData], sound: SoundData) -> void:
	if sound and sound not in found:
		found.append(sound)

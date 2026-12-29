class_name FightState
extends RefCounted
## Everything needed to continue a fight from a given step.

## Training has no rounds nor time, and nobody loses.
enum Phase { TRAINING, INTRO, FIGHT, ROUND_END, MATCH_END }

const NOBODY := -1
const NO_BEAT := -1

var step := 0
var phase := Phase.TRAINING
## Steps left of the phase, if it ends by itself.
var phase_steps := 0
var round_number := 1
## Index of the fighter that won the round that has just ended, or [constant NOBODY].
var round_winner := NOBODY
var fighters: Array[FighterState] = []

## Last beat of the song and steps since it started.
var beat := NO_BEAT
var beat_steps := 0
## Beats left of each lava fall, counting its wait and its warning.
var fall_beats: Array[int] = []
## Beats left until the drum can sound again.
var drum_beats := 0
## Steps since the drum sounded, or 0 if its wave has ended, and who hit it.
var wave_steps := 0
var wave_owner := NOBODY
var wave_has_pushed := false
## Steps left of the movement of each spring.
var spring_steps: Array[int] = []
## Beats left until each pile of hay can be taken again.
var hay_beats: Array[int] = []
## Steps since the stage burst with a combo of the song, or 0, and where, in units of the
## simulation.
var burst_steps := 0
var burst_x := 0
var burst_y := 0
## Steps since some flames started, or 0, who did it, and the floors that they burn, one after
## another. See [FloorFlames].
var flame_steps := 0
var flame_owner := NOBODY
var flame_floors: Array[int] = []
var flame_has_hit := false
var flame_damage := 0
## Beats left of the dance of the petals, or 0, who does it, and its gusts. See [PetalDance].
var dance_beats := 0
var dance_owner := NOBODY
var dance_damage := 0
var gusts: Array[PetalGust] = []
## Beats left of the hunt from the sky, or 0, who does it, and steps since its last dive started,
## or 0. See [SkyHunt].
var hunt_beats := 0
var hunt_owner := NOBODY
var hunt_damage := 0
var hunt_steps := 0
var hunt_has_hit := false
## Beats left of the storm of acid, or 0, who does it, where its cloud is, steps since it appeared
## and steps since the last rain started, or 0. See [AcidStorm].
var storm_beats := 0
var storm_owner := NOBODY
var storm_damage := 0
var storm_x := 0
var storm_steps := 0
var rain_steps := 0
var rain_has_hit := false
var clash := ClashState.new()
## The same seed always gives the same luck.
var random_seed := 1


## Returns whether the fighters can act.
func is_fighting() -> bool:
	return phase == Phase.TRAINING or phase == Phase.FIGHT


## Returns a number from 0 to [param limit], without including it.
func next_random(limit: int) -> int:
	random_seed = (random_seed * 1_103_515_245 + 12_345) & 0x7fffffff
	# The lowest bits repeat too soon.
	return (random_seed >> 8) % limit


func copy() -> FightState:
	var other := FightState.new()
	other.step = step
	other.phase = phase
	other.phase_steps = phase_steps
	other.round_number = round_number
	other.round_winner = round_winner
	other.beat = beat
	other.beat_steps = beat_steps
	other.fall_beats = fall_beats.duplicate()
	other.drum_beats = drum_beats
	other.wave_steps = wave_steps
	other.wave_owner = wave_owner
	other.wave_has_pushed = wave_has_pushed
	other.spring_steps = spring_steps.duplicate()
	other.hay_beats = hay_beats.duplicate()
	other.burst_steps = burst_steps
	other.burst_x = burst_x
	other.burst_y = burst_y
	other.flame_steps = flame_steps
	other.flame_owner = flame_owner
	other.flame_floors = flame_floors.duplicate()
	other.flame_has_hit = flame_has_hit
	other.flame_damage = flame_damage
	other.dance_beats = dance_beats
	other.dance_owner = dance_owner
	other.dance_damage = dance_damage
	for gust in gusts:
		other.gusts.append(gust.copy())
	other.hunt_beats = hunt_beats
	other.hunt_owner = hunt_owner
	other.hunt_damage = hunt_damage
	other.hunt_steps = hunt_steps
	other.hunt_has_hit = hunt_has_hit
	other.storm_beats = storm_beats
	other.storm_owner = storm_owner
	other.storm_damage = storm_damage
	other.storm_x = storm_x
	other.storm_steps = storm_steps
	other.rain_steps = rain_steps
	other.rain_has_hit = rain_has_hit
	other.clash = clash.copy()
	other.random_seed = random_seed
	for fighter in fighters:
		other.fighters.append(fighter.copy())
	return other


## Returns every value, to compare or send states.
func to_array() -> Array:
	var values: Array = [step, phase, phase_steps, round_number, round_winner]
	values.append_array([beat, beat_steps, fall_beats.duplicate(), random_seed])
	values.append_array([drum_beats, wave_steps, wave_owner, wave_has_pushed])
	values.append(spring_steps.duplicate())
	values.append(hay_beats.duplicate())
	values.append_array([burst_steps, burst_x, burst_y])
	values.append_array([flame_steps, flame_owner, flame_floors.duplicate()])
	values.append_array([flame_has_hit, flame_damage])
	values.append_array([dance_beats, dance_owner, dance_damage])
	values.append(gusts.map(func(gust: PetalGust) -> Array: return gust.to_array()))
	values.append_array([hunt_beats, hunt_owner, hunt_damage, hunt_steps, hunt_has_hit])
	values.append_array([storm_beats, storm_owner, storm_damage, storm_x, storm_steps])
	values.append_array([rain_steps, rain_has_hit])
	values.append(clash.to_array())
	for fighter in fighters:
		values.append(fighter.to_array())
	return values

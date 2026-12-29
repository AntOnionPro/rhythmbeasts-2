class_name CpuReflexes
extends RefCounted
## What the CPU does about the fire, the fans, the petals, the wind, the water and the mud. It
## decides once for each danger whether it notices it, so that the easy ones fall for it more
## often.

const PX := FightSimulation.UNITS_PER_PIXEL
## How close the fire has to be to cover itself.
const BALL_DISTANCE := 460 * PX
## Closer than this, it is better to hit than to charge the fire.
const BALL_GAP := 230 * PX
const BALL_FLOOR_GAP := 100 * PX
const DODGE_BONUS := 0.25
const BURROW_CHANCE := 0.3
## Beats left under the ground with which it comes out.
const EMERGE_BEATS := 2
const SWITCH_CHANCE := 0.3
## It goes for its fans on this part of the beats.
const FETCH_CHANCE := 0.6
## Distance to the front of the petals with which it jumps them.
const GUST_NEAR := 370 * PX
const GUST_FAR := 620 * PX
## Farther than this from a whirl or a shadow, it is safe.
const DANGER_DISTANCE := 150 * PX
## Part of the times that it lifts the rival instead of stunning them.
const LIFT_CHANCE := 0.5
## Farther than this from the middle of the cloud, it does not get wet.
const RAIN_DISTANCE := 220 * PX
const WAVE_DISTANCE := 330 * PX
const WAVE_GAP := 420 * PX

var random: RandomNumberGenerator
var data: CpuData

var _blocks_ball := false
var _had_ball := false
var _dodges_flames := false
var _flame_count := 0
var _dodges_gust := false
var _gust_count := 0
var _dodges_whirl := false
var _had_whirl := false
var _dodges_hunt := false
var _hunt_beats := 0
var _dodges_rain := false
var _storm_beats := 0
var _fetches := false
var _charge_goal := 0
var _last_beats := 0


## Must be called on each step.
func update(state: FightState, me: FighterState, rival: FighterState) -> void:
	var has_ball := not _get_thrown(rival).is_empty()
	if has_ball and not _had_ball:
		_blocks_ball = random.randf() < data.defense
	_had_ball = has_ball
	var count := state.flame_floors.size() if state.flame_owner == rival.index else 0
	if count > _flame_count:
		_dodges_flames = random.randf() < data.defense + DODGE_BONUS
	_flame_count = count
	var gusts := state.gusts.size() if state.dance_owner == rival.index else 0
	if gusts > _gust_count:
		_dodges_gust = random.randf() < data.defense + DODGE_BONUS
	_gust_count = gusts
	var has_whirl := rival.wind.whirl_steps > 0
	if has_whirl and not _had_whirl:
		_dodges_whirl = random.randf() < data.defense
	_had_whirl = has_whirl
	var beats := state.hunt_beats if state.hunt_owner == rival.index else 0
	if beats != _hunt_beats and beats % 2:
		_dodges_hunt = random.randf() < data.defense + DODGE_BONUS
	_hunt_beats = beats
	var storm := state.storm_beats if state.storm_owner == rival.index else 0
	if storm != _storm_beats and storm % 2:
		_dodges_rain = random.randf() < data.defense + DODGE_BONUS
	_storm_beats = storm
	if not SpecialMove.is_active(me):
		_charge_goal = 0


func wants_to_block(me: FighterState, rival: FighterState) -> bool:
	if not _blocks_ball:
		return false
	return _get_thrown(rival).any(
		func(thrown: Vector2i) -> bool:
			var distance := me.x - thrown.x
			return signi(distance) == signi(thrown.y) and absi(distance) < BALL_DISTANCE
	)


func wants_to_jump_gust(state: FightState, me: FighterState) -> bool:
	if not _gust_count or not _dodges_gust or not me.on_floor:
		return false
	return state.gusts.any(
		func(gust: PetalGust) -> bool:
			var distance := (me.x - gust.x) * gust.side
			return gust.y == me.y and distance > GUST_NEAR and distance < GUST_FAR
	)


## Returns the direction in which it leaves the cloud of acid, if it is not under a roof, or 0.
func get_rain_side(state: FightState, me: FighterState, stage: StageData) -> int:
	if not _storm_beats or not _dodges_rain:
		return 0
	var distance := me.x - state.storm_x
	if absi(distance) > RAIN_DISTANCE:
		return 0
	if stage.has_roof(me.x, me.y - FightSimulation.BODY_HEIGHT):
		return 0
	var side := 1 if distance >= 0 else -1
	var beside := state.storm_x + side * RAIN_DISTANCE
	return side if beside == stage.clamp_x(beside) else -side


## Whether a wave is about to reach it over its floor.
func wants_to_jump_wave(me: FighterState, rival: FighterState) -> bool:
	var water := rival.water
	if not _blocks_ball or not me.on_floor or not water.wave_speed or water.wave_y != me.y:
		return false
	var distance := (me.x - water.wave_x) * signi(water.wave_speed)
	return distance > 0 and distance < WAVE_DISTANCE


## Returns the key of the water to use now, if any. The wave is for who is close.
func choose_water(me: FighterState, rival: FighterState, water: WaterData) -> SpecialMove.Hand:
	var gap := absi(rival.x - me.x)
	var is_level := absi(rival.y - me.y) < BALL_FLOOR_GAP
	if not is_level or not me.on_floor or Burrow.is_hidden(rival):
		return SpecialMove.Hand.NONE
	if gap > water.bubble_distance * PX:
		return SpecialMove.Hand.NONE
	var key := WaterMove.WAVE_KEY if gap < WAVE_GAP else WaterMove.BUBBLE_KEY
	return key if WaterMove.can_start(me, key, water) else SpecialMove.Hand.NONE


## Returns the direction in which it leaves a whirl or the shadow of a hunter, or 0.
func get_escape_side(me: FighterState, rival: FighterState, stage: StageData) -> int:
	var danger := rival.x
	if rival.status == FighterState.Status.HUNTING:
		if not _dodges_hunt:
			return 0
	elif _had_whirl and _dodges_whirl and rival.wind.whirl_y == me.y:
		danger = rival.wind.whirl_x
	else:
		return 0
	if absi(me.x - danger) > DANGER_DISTANCE:
		return 0
	var side := 1 if me.x >= danger else -1
	# It does not stay between the danger and the edge.
	var beside := danger + side * DANGER_DISTANCE
	return side if beside == stage.clamp_x(beside) else -side


## Returns the key of the wind to use now, if any.
func choose_wind(me: FighterState, rival: FighterState, wind: WindData) -> SpecialMove.Hand:
	var gap := absi(rival.x - me.x)
	var is_away := Burrow.is_hidden(rival) or WindMove.is_caught(rival)
	if is_away or not me.on_floor or gap > wind.whirl_distance * PX:
		return SpecialMove.Hand.NONE
	var can_stun := absi(rival.y - me.y) < BALL_FLOOR_GAP
	var prefers_lift := not can_stun or random.randf() < LIFT_CHANCE
	var key := WindMove.LIFT_KEY if prefers_lift else WindMove.STUN_KEY
	return key if WindMove.can_start(me, key, wind) else SpecialMove.Hand.NONE


## Whether who can fly jumps again to reach a rival who is higher.
func wants_to_fly(me: FighterState, rival: FighterState) -> bool:
	if me.on_floor or me.has_air_jumped or me.velocity_y <= 0:
		return false
	return me.y - rival.y > BALL_FLOOR_GAP


## Must be called once per beat.
func choose_to_fetch() -> void:
	_fetches = random.randf() < FETCH_CHANCE


## Returns the direction of a fan that it wants to pick up from its floor, or 0.
func get_fan_side(me: FighterState) -> int:
	if not _fetches:
		return 0
	for fan in me.fans:
		if fan.status == FanState.Status.LANDED and fan.y == me.y:
			return signi(fan.x - me.x)
	return 0


## Returns the key of the fan to throw now, if any.
func choose_fan(me: FighterState, rival: FighterState, fans: FanData) -> SpecialMove.Hand:
	var gap := absi(rival.x - me.x)
	var is_out := gap < BALL_GAP or gap > fans.fan_distance * PX
	if is_out or not me.on_floor or Burrow.is_hidden(rival):
		return SpecialMove.Hand.NONE
	if absi(rival.y - me.y) >= BALL_FLOOR_GAP:
		return SpecialMove.Hand.NONE
	for key: SpecialMove.Hand in [SpecialMove.Hand.FIRST, SpecialMove.Hand.SECOND]:
		if FanMove.can_start(me, key, fans):
			return key
	return SpecialMove.Hand.NONE


## Returns the place and the speed of each fire or fan that is in the air.
func _get_thrown(rival: FighterState) -> Array[Vector2i]:
	var thrown: Array[Vector2i] = []
	if rival.ball_speed:
		thrown.append(Vector2i(rival.ball_x, rival.ball_speed))
	for fan in rival.fans:
		if fan.status == FanState.Status.FLYING:
			thrown.append(Vector2i(fan.x, fan.speed))
	if rival.water.bubble_speed:
		thrown.append(Vector2i(rival.water.bubble_x, rival.water.bubble_speed))
	if rival.water.wave_speed:
		thrown.append(Vector2i(rival.water.wave_x, rival.water.wave_speed))
	if rival.wind.gust_speed:
		thrown.append(Vector2i(rival.wind.gust_x, rival.wind.gust_speed))
	return thrown


## Returns the floors that it does not want to step on now.
func get_burning_floors(state: FightState) -> Array[int]:
	var floors: Array[int] = []
	if not _flame_count or not _dodges_flames:
		return floors
	for i in state.flame_floors.size():
		if FloorFlames.get_phase(state, i) != FloorFlames.Phase.NONE:
			floors.append(state.flame_floors[i])
	return floors


func can_throw(me: FighterState, rival: FighterState, fireball: FireballData) -> bool:
	return (
		me.on_floor
		and FireballMove.can_start(me, fireball)
		and not Burrow.is_hidden(rival)
		and absi(rival.x - me.x) > BALL_GAP
		and absi(rival.y - me.y) < BALL_FLOOR_GAP
	)


## Returns whether it keeps charging. It throws it before if the rival gets close.
func keeps_charging(me: FighterState, rival: FighterState, fireball: FireballData) -> bool:
	if me.special_rest:
		return false
	if not _charge_goal:
		_charge_goal = random.randi_range(fireball.min_charge_steps, fireball.max_charge_steps)
	return me.charge_steps < _charge_goal and absi(rival.x - me.x) > BALL_GAP


## Goes under the ground to get away from a rival who is close.
func wants_to_burrow(state: FightState, me: FighterState, rival: FighterState) -> bool:
	var is_close := absi(rival.x - me.x) < BALL_GAP
	return is_close and state.is_fighting() and random.randf() < BURROW_CHANCE


## It may change its mind about the puddle once per beat.
func take_hidden_command(me: FighterState) -> FighterCommand:
	var command := FighterCommand.new()
	if me.burrow_beats != _last_beats:
		_last_beats = me.burrow_beats
		if random.randf() < SWITCH_CHANCE:
			command.move = random.randi_range(0, 1) * 2 - 1
	command.jump = me.burrow_beats <= EMERGE_BEATS
	return command

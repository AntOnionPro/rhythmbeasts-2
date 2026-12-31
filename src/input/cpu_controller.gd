class_name CpuController
extends Node
## Plays like a person: chooses what to do on each beat and presses buttons, sometimes
## off the beat. It does not see what the rival has pressed.

enum Plan { WAIT, ATTACK, BLOCK, RETREAT, JUMP, SPECIAL }

## Steps after which who cannot swim wants to leave the water.
const WET_STEPS := 180
const RUN_GAP := 400 * FightSimulation.UNITS_PER_PIXEL
const HEAVY_ATTACK_CHANCE := 0.4
const JUMP_CHANCE := 0.15
const RETREAT_CHANCE := 0.4
## The one of who has fire or fans to throw from far.
const THROWER_RETREAT_CHANCE := 0.8
## Beats around the target one in which it keeps blocking.
const BLOCK_BEFORE := 0.25
const BLOCK_AFTER := 0.4
## It never misses the beat by more than this, or it would hit on the next one.
const MAX_ERROR_BEATS := 0.45
## It gets this much closer than its first hit reaches, and no more.
const REACH_MARGIN := 45 * FightSimulation.UNITS_PER_PIXEL
const NEAR_DISTANCE := 400 * FightSimulation.UNITS_PER_PIXEL
## Difference of height in which its hits do not reach.
const FLOOR_GAP := 60 * FightSimulation.UNITS_PER_PIXEL
## Distance to the rival to jump next to it.
const SIDE_DISTANCE := FightSimulation.BODY_WIDTH + 15 * FightSimulation.UNITS_PER_PIXEL
## Beats in which it does not repeat a jump that has failed.
const AVOID_BEATS := 12
## How close it has to be to the place from which it jumps or drops.
const START_MARGIN := 12 * FightSimulation.UNITS_PER_PIXEL
const LAVA_MARGIN := 60 * FightSimulation.UNITS_PER_PIXEL
## It saves the bar until it has this much.
@warning_ignore("integer_division") const SPECIAL_METER := SpecialMove.FULL / 2

@export var conductor: Conductor
@export var data: CpuData
@export var attacks: Array[AttackData] = []
@export var combos: Array[ComboData] = []
## It may be empty.
@export var special: SpecialData
## Whether its character can go under the ground.
@export var can_burrow := false
## Whether its character can jump again in the air.
@export var can_fly := false
@export var stage := StageData.new():
	set(value):
		stage = value
		_map = FloorMap.new(stage)
## Which fighter of the state it controls.
@export var fighter_index := 1
## Whether the clashes follow the beat.
@export var is_musical := true

## Whether its fighter is fast in the water, so that it stays there.
var can_swim := false
var random := RandomNumberGenerator.new()

## Steps that it has been in the water since the last time it left it.
var _wet_steps := 0
var _reflexes := CpuReflexes.new()
var _clash := CpuClash.new()
var _plan := Plan.WAIT
var _target_beat := 0
var _press_beat := 0.0
var _attack := 1
## Whether it can still change floors on this beat.
var _can_climb := false
## Step to another floor that it is doing, kept while it is in the air.
var _link: FloorMap.Link
var _map := FloorMap.new(stage)
var _has_jumped := false
## Jumps that did not reach their floor, and the beat in which each one can be repeated.
var _failed: Dictionary[FloorMap.Link, int] = {}


func take_command(state: FightState) -> FighterCommand:
	var me := state.fighters[fighter_index]
	var rival := state.fighters[1 - fighter_index]
	_reflexes.random = random
	_reflexes.data = data
	_reflexes.update(state, me, rival)
	if state.clash.is_active:
		return _take_clash_command()
	if special and SpecialMove.is_active(me):
		_plan = Plan.WAIT
		return _continue_special(me, rival)
	if Burrow.is_hidden(me):
		_plan = Plan.WAIT
		return _reflexes.take_hidden_command(me)
	var beat := conductor.get_beat_position()
	# Halfway between two beats it chooses what to do on the next one.
	var is_new_beat := roundi(beat) != _target_beat
	if is_new_beat:
		_target_beat = roundi(beat)
		_can_climb = true
		_reflexes.choose_to_fetch()
		if _wants_special(me, rival):
			_plan = Plan.SPECIAL
		else:
			_choose_plan(me, rival)

	var command := FighterCommand.new()
	command.move = _get_move(me, rival)
	if _plan != Plan.ATTACK and _reflexes.get_fan_side(me):
		command.move = _reflexes.get_fan_side(me)
	match _plan:
		Plan.ATTACK:
			if beat >= _press_beat:
				_plan = Plan.WAIT
				_press_attack(command, state)
		Plan.BLOCK:
			var from_target := beat - _target_beat
			command.block = from_target > -BLOCK_BEFORE and from_target < BLOCK_AFTER
		Plan.JUMP:
			_plan = Plan.WAIT
			command.jump = true
		Plan.SPECIAL:
			_start_special(command, me, rival)
	_change_floor(command, state)
	command.move = _avoid_lava(command.move, me, state)
	if _reflexes.wants_to_block(me, rival):
		command.block = true
		command.attack = 0
	var escape := _reflexes.get_escape_side(me, rival, stage)
	if not escape:
		escape = _reflexes.get_rain_side(state, me, stage)
	if escape:
		command.move = escape
		command.block = false
		command.attack = 0
	if can_fly and _reflexes.wants_to_fly(me, rival):
		command.jump = true
	_wet_steps = 0 if me.on_floor and not me.is_in_water else _wet_steps + int(me.is_in_water)
	if me.is_in_water or _is_tired():
		_swim(command, me, rival)
	if _reflexes.wants_to_jump_gust(state, me) or _reflexes.wants_to_jump_wave(me, rival):
		command.block = false
		command.jump = true
	if is_new_beat and can_burrow and Burrow.can_start(state, me, stage):
		command.drop = command.drop or _reflexes.wants_to_burrow(state, me, rival)
	return command


## It lasts until it is on another floor, so that it does not fall again.
func _is_tired() -> bool:
	return not can_swim and _wet_steps > WET_STEPS


## It leaves the water to follow the rival. Who cannot swim also does it after some time.
func _swim(command: FighterCommand, me: FighterState, rival: FighterState) -> void:
	var is_tired := _is_tired()
	if not is_tired and (rival.is_in_water or me.y - rival.y < FLOOR_GAP):
		return
	command.jump = me.is_in_water and me.velocity_y >= 0
	command.block = false
	@warning_ignore("integer_division")
	var middle := (stage.water.position.x + stage.water.end.x) / 2 * FightSimulation.UNITS_PER_PIXEL
	var is_right := me.x > middle if is_tired else rival.x > me.x
	command.move = 1 if is_right else -1


func _take_clash_command() -> FighterCommand:
	_plan = Plan.WAIT
	_clash.random = random
	_clash.data = data
	var beat_ms := BeatClock.seconds_per_beat(conductor.bpm) * 1000.0
	var command := _clash.take_command(is_musical, conductor.get_beat_position(), beat_ms)
	command.attack_song_ms = roundi(conductor.get_song_position() * 1000.0)
	return command


func _start_special(command: FighterCommand, me: FighterState, rival: FighterState) -> void:
	var fireball := special as FireballData
	if _has_thrown_keys():
		command.special = _choose_key(me, rival)
	elif fireball:
		command.charge = _reflexes.can_throw(me, rival, fireball)
	elif _can_scratch(me, rival, special.reach):
		command.special = SpecialMove.Hand.FIRST


## Whether each key of its special move throws a thing.
func _has_thrown_keys() -> bool:
	return special is FanData or special is WindData or special is WaterData


func _choose_key(me: FighterState, rival: FighterState) -> SpecialMove.Hand:
	if special is WindData:
		return _reflexes.choose_wind(me, rival, special as WindData)
	if special is WaterData:
		return _reflexes.choose_water(me, rival, special as WaterData)
	return _reflexes.choose_fan(me, rival, special as FanData)


## Decides with the rival a bit farther than its claws reach, since it gets closer meanwhile.
func _wants_special(me: FighterState, rival: FighterState) -> bool:
	if not special or me.status == FighterState.Status.HIT:
		return false
	var fireball := special as FireballData
	if _has_thrown_keys():
		if not _choose_key(me, rival):
			return false
	elif fireball:
		if not _reflexes.can_throw(me, rival, fireball):
			return false
	elif me.meter < SPECIAL_METER or not _can_scratch(me, rival, special.reach * 2):
		return false
	return random.randf() < data.special_chance


func _can_scratch(me: FighterState, rival: FighterState, reach: int) -> bool:
	var is_close := _get_gap(me, rival) <= reach * FightSimulation.UNITS_PER_PIXEL
	return is_close and me.on_floor and absi(rival.y - me.y) < FLOOR_GAP


## Presses the other key at its own speed. It does not waste the bar on the air nor on a guard.
func _continue_special(me: FighterState, rival: FighterState) -> FighterCommand:
	var command := FighterCommand.new()
	if _has_thrown_keys():
		return command
	var fireball := special as FireballData
	if fireball:
		command.charge = _reflexes.keeps_charging(me, rival, fireball)
		return command
	var is_useful := not me.special_swipes or me.special_contact == FighterState.Contact.HIT
	if is_useful and me.special_gap <= special.max_gap_steps - data.special_press_steps:
		var is_first := me.special_key == SpecialMove.Hand.FIRST
		command.special = SpecialMove.Hand.SECOND if is_first else SpecialMove.Hand.FIRST
	return command


func _choose_plan(me: FighterState, rival: FighterState) -> void:
	# Who is held by the wind cannot answer.
	var is_safe := WindMove.is_caught(rival)
	var attacks_now := random.randf() < data.aggression or is_safe
	var blocks_now := random.randf() < data.defense and not me.guard_lock_steps and not is_safe
	# After being hit, defending comes first.
	if blocks_now and (me.status == FighterState.Status.HIT or not attacks_now):
		_plan = Plan.BLOCK
	elif attacks_now:
		_plan = Plan.ATTACK
		_attack = _follow_combo(me, 2 if random.randf() < HEAVY_ATTACK_CHANCE else 1)
		var error := random.randfn(0.0, data.timing_error_ms / 1000.0)
		error /= BeatClock.seconds_per_beat(conductor.bpm)
		_press_beat = _target_beat + clampf(error, -MAX_ERROR_BEATS, MAX_ERROR_BEATS)
	elif random.randf() < (THROWER_RETREAT_CHANCE if _can_throw(me) else RETREAT_CHANCE):
		_plan = Plan.RETREAT
	elif random.randf() < JUMP_CHANCE:
		_plan = Plan.JUMP
	else:
		_plan = Plan.WAIT


## Pressing at random would complete them too often.
func _follow_combo(me: FighterState, attack: int) -> int:
	if combos.is_empty():
		return attack
	if random.randf() < data.combo_chance:
		return FixedCombos.get_next_key(me, combos)
	return 3 - attack if FixedCombos.find(me, attack, combos) else attack


func _can_throw(me: FighterState) -> bool:
	var water := special as WaterData
	if water:
		return WaterMove.can_start(me, WaterMove.BUBBLE_KEY, water)
	var wind := special as WindData
	if wind:
		return WindMove.can_start(me, WindMove.STUN_KEY, wind)
	var fans := special as FanData
	if fans:
		return (
			FanMove.can_start(me, SpecialMove.Hand.FIRST, fans)
			or FanMove.can_start(me, SpecialMove.Hand.SECOND, fans)
		)
	var fireball := special as FireballData
	return fireball and FireballMove.can_start(me, fireball)


func _press_attack(command: FighterCommand, state: FightState) -> void:
	var me := state.fighters[fighter_index]
	var rival := state.fighters[1 - fighter_index]
	var reach := attacks[_attack - 1].reach * FightSimulation.UNITS_PER_PIXEL
	var is_far := _get_gap(me, rival) > reach or absi(rival.y - me.y) >= FightSimulation.BODY_HEIGHT
	if is_far and not _can_use_drum(state, me, rival):
		return
	command.attack = _attack
	command.attack_song_ms = roundi(conductor.get_song_position() * 1000.0)


func _can_use_drum(state: FightState, me: FighterState, rival: FighterState) -> bool:
	if not Drum.can_sound(state, stage):
		return false
	var attack_area := FightSimulation.get_attack_rect(me, attacks[_attack - 1])
	return (
		attack_area.intersects(Drum.get_area(stage))
		and Drum.can_reach(stage, FightSimulation.get_body_rect(rival).get_center())
	)


func _get_move(me: FighterState, rival: FighterState) -> int:
	var side := signi(rival.x - me.x)
	if _plan == Plan.RETREAT:
		return -side
	var gap := _get_gap(me, rival)
	if gap <= attacks[0].reach * FightSimulation.UNITS_PER_PIXEL - REACH_MARGIN:
		return 0
	# To run it has to release the key and press it again.
	if gap > RUN_GAP and not me.running and me.last_move == side:
		return 0
	return side


func _get_gap(me: FighterState, rival: FighterState) -> int:
	return absi(rival.x - me.x) - FightSimulation.BODY_WIDTH


## Follows the rival to another floor, or leaves the one that burns. It jumps and drops once per
## beat at most.
func _change_floor(command: FighterCommand, state: FightState) -> void:
	var me := state.fighters[fighter_index]
	var rival := state.fighters[1 - fighter_index]
	var burning := _reflexes.get_burning_floors(state)
	if me.on_floor and (rival.on_floor or not _link):
		var from := _map.find_floor(me)
		var to := _map.find_floor(rival)
		_check_jump(from)
		_link = null
		if from in burning:
			_link = _map.find_escape(from, burning, me.x)
		elif to in burning:
			# It waits for the rival outside of the fire.
			command.move = 0
		elif from >= 0 and to >= 0 and from != to:
			if not _is_beside_small_floor(to, me, rival):
				_link = _find_free_link(from, to, rival)
			if not _link:
				_approach(command, me, rival)
	if not _link:
		return
	if not me.on_floor:
		_go_to(command, me, _get_landing_x(me, rival) if _link.kind != FloorMap.Kind.DROP else me.x)
		return
	var start := _choose_start(me, rival)
	_go_to(command, me, start)
	if absi(start - me.x) > START_MARGIN or not _can_climb or _link.kind == FloorMap.Kind.WALK:
		return
	_can_climb = false
	command.block = false
	command.jump = _link.kind == FloorMap.Kind.JUMP
	_has_jumped = command.jump
	command.drop = _link.kind == FloorMap.Kind.DROP


## Returns whether the rival is close, on a floor without room for both.
func _is_beside_small_floor(floor_index: int, me: FighterState, rival: FighterState) -> bool:
	for side: int in [-1, 1]:
		var beside := rival.x + side * SIDE_DISTANCE
		if absi(_map.get_landing_x(floor_index, beside) - beside) <= FloorMap.LANDING_MARGIN:
			return false
	return absi(me.x - rival.x) <= NEAR_DISTANCE and absi(me.y - rival.y) <= FloorMap.JUMP_HEIGHT


## Skips the ways down in which the rival leaves no room.
func _find_free_link(from: int, to: int, rival: FighterState) -> FloorMap.Link:
	while true:
		var link := _map.find_link(from, to, _failed.keys())
		if not link or link.kind != FloorMap.Kind.DROP:
			return link
		for start in link.starts:
			if absi(start - rival.x) >= SIDE_DISTANCE:
				return link
		_failed[link] = _target_beat + AVOID_BEATS
	return null


## Without a way to its floor, it goes up or down beside the rival to hit in the air.
func _approach(command: FighterCommand, me: FighterState, rival: FighterState) -> void:
	if not _can_climb or absi(me.y - rival.y) < FLOOR_GAP:
		return
	if rival.y > me.y:
		# First it moves aside, or it would fall over the rival.
		var side := 1 if me.x >= rival.x else -1
		if absi(me.x - rival.x) < SIDE_DISTANCE:
			command.move = side
			return
		if absi(me.x - rival.x) > SIDE_DISTANCE * 2:
			command.move = -side
			return
		_can_climb = false
		command.drop = true
	elif absi(me.x - rival.x) <= 2 * SIDE_DISTANCE:
		_can_climb = false
		command.block = false
		command.jump = true


## Remembers the jumps that end where they started, like when the rival is in the way.
func _check_jump(from: int) -> void:
	for link: FloorMap.Link in _failed.keys():
		if _target_beat >= _failed[link]:
			_failed.erase(link)
	if _has_jumped and _link and from >= 0:
		if from != _link.to:
			_failed[_link] = _target_beat + AVOID_BEATS
	_has_jumped = false


func _go_to(command: FighterCommand, me: FighterState, x: int) -> void:
	command.move = signi(x - me.x) if absi(x - me.x) > FightSimulation.WALK_SPEED else 0


## Returns the closest place to leave the floor, better if it does not end over the rival.
func _choose_start(me: FighterState, rival: FighterState) -> int:
	var best := me.x
	var best_distance := -1
	for start in _link.starts:
		var distance := absi(start - me.x)
		if _link.kind == FloorMap.Kind.DROP and absi(start - rival.x) < SIDE_DISTANCE:
			distance += stage.width * FightSimulation.UNITS_PER_PIXEL
		if best_distance < 0 or distance < best_distance:
			best = start
			best_distance = distance
	return best


## Returns where to land. The rival cannot be right over it, or it would stop the jump.
func _get_landing_x(me: FighterState, rival: FighterState) -> int:
	var target := _map.floors[_link.to]
	var landing := _map.get_landing_x(_link.to, me.x)
	if rival.y != target.position.y * FightSimulation.UNITS_PER_PIXEL:
		return landing
	if absi(landing - rival.x) >= SIDE_DISTANCE:
		return landing
	var side := 1 if landing >= rival.x else -1
	var beside := rival.x + side * SIDE_DISTANCE
	if _map.get_landing_x(_link.to, beside) != beside:
		# There is more room on the side of the middle of the floor.
		side = 1 if rival.x < target.get_center().x * FightSimulation.UNITS_PER_PIXEL else -1
	return rival.x + side * SIDE_DISTANCE


## Does not enter where the lava falls or is about to, and leaves if it is there.
func _avoid_lava(move: int, me: FighterState, state: FightState) -> int:
	for i in stage.lava_falls.size():
		if LavaFalls.get_phase(state, i) == LavaFalls.Phase.WAITING:
			continue
		var body := FightSimulation.get_body_rect(me)
		var area := LavaFalls.get_area(stage, i)
		if body.end.y <= area.position.y or body.position.y >= area.end.y:
			continue
		if area.grow(LAVA_MARGIN / 2).intersects(body):
			return 1 if me.x >= area.get_center().x else -1
		if move and area.grow(LAVA_MARGIN).intersects(body):
			return 0 if signi(area.get_center().x - me.x) == move else move
	return move

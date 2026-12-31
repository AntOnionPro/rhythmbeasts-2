class_name LaunchSimulation
extends RefCounted
## Rules of the fights in which the rival has to be sent out of the stage. The first attack on the
## beat keeps the rival close and the second one launches them, farther the more damage they have.
##
## It shares nothing with [FightSimulation] but the data of the attacks. The same commands always
## produce the same result: it only uses integers, and no nodes, audio, input nor clocks.

const STEPS_PER_SECOND := 60
const UNITS := LaunchStage.UNITS
const BODY_WIDTH := 110 * UNITS
const BODY_HEIGHT := 180 * UNITS

const WALK_SPEED := 720
const RUN_SPEED := 1300
const AIR_SPEED := 960
const ATTACK_SPEED := 420
const FLOOR_PICKUP := 240
const AIR_PICKUP := 70
const FLOOR_FRICTION := 70
const AIR_FRICTION := 18
const JUMP_SPEED := 2800
const AIR_JUMP_SPEED := 2600
const GRAVITY := 130
const FALL_LIMIT := 2400
const FAST_FALL := 3300
## Whoever comes back a little under the edge of the base still climbs to it.
const LEDGE := Vector2i(16 * LaunchStage.ART, 26 * LaunchStage.ART)
const DROP_STEPS := 14
const DOUBLE_TAP_STEPS := 15
## How fast two bodies in the same place move apart.
const APART_SPEED := 650

const BUFFER_STEPS := 6
const COMBO_STEPS := 50
const FIRST_ATTACK := 1
## Part of the damage of [AttackData] that is added, in percent.
const DAMAGE_PERCENT := 140
const COMBO_PERCENT := 10
const MAX_COMBO_BONUS := 5
const WEAK_DIVISOR := 2
const BLOCK_DIVISOR := 3
const WEAK_PUSH := 260

## The first attack: it lasts just enough to reach the next beat.
const HOLD_STEPS := 27
const HOLD_PUSH := 420
const HOLD_PUSH_DAMAGE := 2
const HOLD_PUSH_COMBO := 60
const HOLD_FREEZE := 4
## Whoever is held in the air hardly falls, so that it can still come back.
const HOLD_GRAVITY := 30
## The second one.
const LAUNCH_SPEED := 1000
const LAUNCH_DAMAGE := 18
const LAUNCH_COMBO := 90
const LAUNCH_FREEZE := 9
## Direction of the launch, in hundredths.
const LAUNCH_WAY := Vector2i(82, -66)
const LAUNCH_GRAVITY := 48
## Thousandths of the speed that the air takes in each step.
const LAUNCH_DRAG := 12
const LAUNCH_STEPS := 16
const LAUNCH_STEP_SPEED := 75

const GUARD_HITS := 5
const GUARD_MEMORY_STEPS := 180
const GUARD_BREAK_STEPS := 55
const GUARD_LOCK_STEPS := 175

const PULL_FLOOR := 260
const PULL_AIR := 22

## The small hole only pulls who is close, and always less than what a fighter walks.
const VISIT_REACH := 190 * LaunchStage.ART
const VISIT_FLOOR := 260
const VISIT_AIR := 52
## Percent of the times that the small hole comes.
const VISIT_CHANCE := 65

const OUT_STEPS := 130
const SAFE_STEPS := 110
const RETURN_Y := -20 * LaunchStage.ART
const RETURN_DISTANCE := 60 * LaunchStage.ART
const START_DISTANCE := 90 * LaunchStage.ART

## One of each for every fighter.
var _judges: Array[BeatJudge]
var _attacks: Array[Array]
var _intro_beats: int
## Tenths of BPM.
var _bpm: int


func _init(
	bpm: float, intro_beats: int, judges: Array[BeatJudge], characters: Array[CharacterData]
) -> void:
	_bpm = roundi(bpm * 10.0)
	_intro_beats = intro_beats
	_judges = judges
	for character in characters:
		_attacks.append(character.attacks)


func create_state(random_seed := 1) -> LaunchState:
	var state := LaunchState.new()
	state.random_seed = random_seed
	state.clock = _get_clock(0)
	state.pull_side = state.next_random(2) * 2 - 1
	for side: int in [-1, 1]:
		var fighter := LaunchFighter.new()
		fighter.index = state.fighters.size()
		fighter.x = LaunchStage.MIDDLE + side * START_DISTANCE
		fighter.y = LaunchStage.BASE_Y
		fighter.facing = -side
		state.fighters.append(fighter)
	return state


static func get_body_rect(fighter: LaunchFighter) -> Rect2i:
	@warning_ignore("integer_division")
	var left := fighter.x - BODY_WIDTH / 2
	return Rect2i(left, fighter.y - BODY_HEIGHT, BODY_WIDTH, BODY_HEIGHT)


## It starts in the middle of the body.
static func get_attack_rect(fighter: LaunchFighter, data: AttackData) -> Rect2i:
	@warning_ignore("integer_division")
	var width := BODY_WIDTH / 2 + data.reach * UNITS
	var height := data.height * UNITS
	var left := fighter.x if fighter.facing > 0 else fighter.x - width
	@warning_ignore("integer_division")
	return Rect2i(left, fighter.y - data.altitude * UNITS - height / 2, width, height)


## Speed at which a hit sends a fighter flying.
static func get_launch_speed(damage: int, combo: int) -> int:
	return LAUNCH_SPEED + damage * LAUNCH_DAMAGE + mini(combo, MAX_COMBO_BONUS) * LAUNCH_COMBO


## Advances the fight one step. There must be one command per fighter.
func advance(state: LaunchState, commands: Array[FighterCommand]) -> Array[LaunchEvent]:
	var events: Array[LaunchEvent] = []
	var before := state.clock
	state.step += 1
	state.clock = _get_clock(state.step)
	_advance_stage(state, before, events)
	if state.phase != LaunchState.Phase.FIGHT:
		commands = [FighterCommand.new(), FighterCommand.new()]
	for i in state.fighters.size():
		var fighter := state.fighters[i]
		if commands[i].attack:
			events.append(_press_attack(fighter, commands[i]))
		if fighter.status == LaunchFighter.Status.OUT:
			_wait_outside(state, fighter, events)
			continue
		if fighter.freeze_steps:
			fighter.freeze_steps -= 1
			_carry(fighter, before, state.clock)
			continue
		_update_timers(fighter)
		_command(fighter, commands[i])
		_pull(fighter, state)
		_attract(fighter, state)
		_move(fighter, before, state.clock)
	_keep_apart(state.fighters[0], state.fighters[1])
	if state.phase == LaunchState.Phase.FIGHT:
		_resolve_attacks(state, events)
		_find_out(state, events)
	return events


func _get_clock(step: int) -> int:
	@warning_ignore("integer_division")
	return step * _bpm / 36 - _intro_beats * LaunchStage.BEAT


func _advance_stage(state: LaunchState, before: int, events: Array[LaunchEvent]) -> void:
	if state.phase == LaunchState.Phase.INTRO and state.clock >= 0:
		state.phase = LaunchState.Phase.FIGHT
		events.append(LaunchEvent.new(LaunchEvent.Type.FIGHT_START, LaunchState.NOBODY))
	_advance_visit(state, before, events)
	if LaunchStage.is_warning(state.clock) and not LaunchStage.is_warning(before):
		state.pull_side = state.next_random(2) * 2 - 1
	if LaunchStage.get_pull(state.clock) and not LaunchStage.get_pull(before):
		events.append(LaunchEvent.new(LaunchEvent.Type.PULL, LaunchState.NOBODY))
	elif LaunchStage.get_era(state.clock) > LaunchStage.get_era(before):
		events.append(LaunchEvent.new(LaunchEvent.Type.CALM, LaunchState.NOBODY))


## It does not always come, but never misses two times in a row.
func _advance_visit(state: LaunchState, before: int, events: Array[LaunchEvent]) -> void:
	var time := LaunchStage.get_visit_time(state.clock)
	var last := LaunchStage.get_visit_time(before)
	if last < 0 and time >= 0:
		var comes := not state.had_visit or state.next_random(100) < VISIT_CHANCE
		state.had_visit = comes
		state.visit_side = state.next_random(2) * 2 - 1 if comes else 0
		if comes:
			events.append(LaunchEvent.new(LaunchEvent.Type.VISIT, LaunchState.NOBODY))
	elif state.visit_side and time >= LaunchStage.VISIT_TIME:
		state.visit_side = 0
		events.append(LaunchEvent.new(LaunchEvent.Type.MERGE, LaunchState.NOBODY))


## The attack is judged now, even if it has to wait. Only one for each beat can be on it.
func _press_attack(fighter: LaunchFighter, command: FighterCommand) -> LaunchEvent:
	var judge := _judges[fighter.index]
	var beat := judge.get_beat(command.attack_song_ms)
	var event := LaunchEvent.new(LaunchEvent.Type.PRESS, fighter.index)
	event.attack = command.attack
	event.timing = judge.judge(command.attack_song_ms)
	event.offset_ms = judge.get_offset_ms(command.attack_song_ms)
	if beat == fighter.pressed_beat and event.timing == BeatJudge.Timing.ON_TIME:
		event.timing = BeatJudge.Timing.LATE
	fighter.pressed_beat = beat
	fighter.buffered_attack = command.attack
	fighter.buffered_on_time = event.timing == BeatJudge.Timing.ON_TIME
	fighter.buffer_steps = BUFFER_STEPS
	return event


func _update_timers(fighter: LaunchFighter) -> void:
	fighter.tap_steps = maxi(fighter.tap_steps - 1, 0)
	fighter.buffer_steps = maxi(fighter.buffer_steps - 1, 0)
	fighter.drop_steps = maxi(fighter.drop_steps - 1, 0)
	fighter.safe_steps = maxi(fighter.safe_steps - 1, 0)
	fighter.guard_lock_steps = maxi(fighter.guard_lock_steps - 1, 0)
	fighter.guard_memory_steps = maxi(fighter.guard_memory_steps - 1, 0)
	if not fighter.guard_memory_steps:
		fighter.guard_hits = 0
	fighter.combo_steps += 1
	if fighter.combo_steps > COMBO_STEPS:
		fighter.combo = 0
	match fighter.status:
		LaunchFighter.Status.HIT, LaunchFighter.Status.LAUNCHED:
			fighter.status_steps -= 1
			if fighter.status_steps <= 0:
				fighter.status = LaunchFighter.Status.FREE
		LaunchFighter.Status.ATTACKING:
			fighter.attack_step += 1
			if _get_attack(fighter).is_finished(fighter.attack_step):
				_end_attack(fighter)


func _command(fighter: LaunchFighter, command: FighterCommand) -> void:
	_read_taps(fighter, command)
	if fighter.status == LaunchFighter.Status.BLOCKING and not command.block:
		fighter.status = LaunchFighter.Status.FREE
	if fighter.status == LaunchFighter.Status.FREE:
		if command.move:
			fighter.facing = command.move
		if command.block and fighter.is_on_floor() and not fighter.guard_lock_steps:
			fighter.status = LaunchFighter.Status.BLOCKING
		elif command.jump:
			_jump(fighter)
		elif command.drop:
			_go_down(fighter)
	if fighter.buffer_steps and _can_attack(fighter):
		if command.move:
			fighter.facing = command.move
		_start_attack(fighter)
	_steer(fighter, command)


func _read_taps(fighter: LaunchFighter, command: FighterCommand) -> void:
	if command.move == fighter.last_move:
		return
	fighter.last_move = command.move
	fighter.running = false
	if command.move:
		fighter.running = command.move == fighter.tap_direction and fighter.tap_steps > 0
		fighter.tap_direction = command.move
		fighter.tap_steps = DOUBLE_TAP_STEPS


func _jump(fighter: LaunchFighter) -> void:
	if fighter.is_on_floor():
		fighter.velocity_y = -JUMP_SPEED
	elif not fighter.has_air_jumped:
		fighter.has_air_jumped = true
		fighter.velocity_y = -AIR_JUMP_SPEED
	else:
		return
	fighter.floor_id = LaunchFighter.NO_FLOOR
	fighter.is_fast_falling = false


## Leaves a floor that turns, or falls faster. Nothing goes down through the base.
func _go_down(fighter: LaunchFighter) -> void:
	if fighter.floor_id > LaunchFighter.BASE_FLOOR:
		fighter.floor_id = LaunchFighter.NO_FLOOR
		fighter.drop_steps = DROP_STEPS
	elif not fighter.is_on_floor():
		fighter.is_fast_falling = true
		fighter.velocity_y = maxi(fighter.velocity_y, FAST_FALL)


func _steer(fighter: LaunchFighter, command: FighterCommand) -> void:
	if fighter.status == LaunchFighter.Status.LAUNCHED:
		@warning_ignore("integer_division")
		fighter.velocity_x -= fighter.velocity_x * LAUNCH_DRAG / 1000
		return
	var is_free := fighter.status in [LaunchFighter.Status.FREE, LaunchFighter.Status.ATTACKING]
	if not is_free or not command.move:
		var friction := FLOOR_FRICTION if fighter.is_on_floor() else AIR_FRICTION
		if is_free and fighter.is_on_floor():
			friction = FLOOR_PICKUP
		fighter.velocity_x = move_toward(fighter.velocity_x, 0, friction) as int
		return
	var walk := WALK_SPEED if fighter.is_on_floor() else AIR_SPEED
	var speed := RUN_SPEED if fighter.running else walk
	if fighter.attack and fighter.is_on_floor():
		speed = ATTACK_SPEED
	var pickup := FLOOR_PICKUP if fighter.is_on_floor() else AIR_PICKUP
	fighter.velocity_x = move_toward(fighter.velocity_x, command.move * speed, pickup) as int


## Whoever is on a floor is dragged, and whoever is in the air goes faster and faster.
func _pull(fighter: LaunchFighter, state: LaunchState) -> void:
	var pull := LaunchStage.get_pull(state.clock)
	if not pull or fighter.safe_steps:
		return
	if fighter.is_on_floor():
		@warning_ignore("integer_division")
		fighter.x += state.pull_side * PULL_FLOOR * pull / LaunchStage.FULL_PULL
	else:
		@warning_ignore("integer_division")
		fighter.velocity_x += state.pull_side * PULL_AIR * pull / LaunchStage.FULL_PULL


## The small hole takes whoever is close towards it. Even who flies turns a little.
func _attract(fighter: LaunchFighter, state: LaunchState) -> void:
	var strength := LaunchStage.get_visit_strength(state.clock, state.visit_side)
	if not strength or fighter.safe_steps:
		return
	var way := LaunchStage.get_visit_place(state.clock, state.visit_side)
	@warning_ignore("integer_division")
	way -= Vector2i(fighter.x, fighter.y - BODY_HEIGHT / 2)
	var far := maxi(absi(way.x), absi(way.y))
	var near := mini(absi(way.x), absi(way.y))
	# The length without roots, with an error of less than a twentieth.
	@warning_ignore("integer_division")
	var distance := maxi((far * 123 + near * 51) / 128, 1)
	if distance >= VISIT_REACH:
		return
	@warning_ignore("integer_division")
	strength = strength * (VISIT_REACH - distance) / VISIT_REACH
	if fighter.is_on_floor():
		@warning_ignore("integer_division")
		fighter.x += VISIT_FLOOR * strength / LaunchStage.FULL_VISIT * way.x / distance
		return
	@warning_ignore("integer_division")
	fighter.velocity_x += VISIT_AIR * strength / LaunchStage.FULL_VISIT * way.x / distance
	@warning_ignore("integer_division")
	fighter.velocity_y += VISIT_AIR * strength / LaunchStage.FULL_VISIT * way.y / distance


func _can_attack(fighter: LaunchFighter) -> bool:
	if fighter.status == LaunchFighter.Status.ATTACKING:
		return fighter.attack_on_time and fighter.has_connected
	return fighter.status == LaunchFighter.Status.FREE


func _start_attack(fighter: LaunchFighter) -> void:
	fighter.status = LaunchFighter.Status.ATTACKING
	fighter.attack = fighter.buffered_attack
	fighter.attack_step = 1
	fighter.attack_on_time = fighter.buffered_on_time
	fighter.has_connected = false
	fighter.buffer_steps = 0
	if not fighter.attack_on_time:
		fighter.combo = 0


func _end_attack(fighter: LaunchFighter) -> void:
	fighter.attack = 0
	fighter.attack_step = 0
	if fighter.status == LaunchFighter.Status.ATTACKING:
		fighter.status = LaunchFighter.Status.FREE


func _get_attack(fighter: LaunchFighter) -> AttackData:
	return _attacks[fighter.index][fighter.attack - 1]


func _move(fighter: LaunchFighter, before: int, clock: int) -> void:
	_carry(fighter, before, clock)
	fighter.x += fighter.velocity_x
	if fighter.is_on_floor():
		if LaunchStage.is_over(fighter.floor_id, fighter.x, clock):
			return
		fighter.floor_id = LaunchFighter.NO_FLOOR
	fighter.velocity_y += _get_gravity(fighter)
	var limit := FAST_FALL if fighter.is_fast_falling else FALL_LIMIT
	fighter.velocity_y = mini(fighter.velocity_y, limit)
	var feet := fighter.y
	fighter.y += fighter.velocity_y
	if fighter.velocity_y > 0:
		if _is_at_ledge(fighter):
			_stand(fighter, LaunchFighter.BASE_FLOOR, LaunchStage.BASE_Y)
		else:
			_land(fighter, feet, before, clock)


func _get_gravity(fighter: LaunchFighter) -> int:
	match fighter.status:
		LaunchFighter.Status.LAUNCHED:
			return LAUNCH_GRAVITY
		LaunchFighter.Status.HIT:
			return HOLD_GRAVITY
	return GRAVITY


## The floor takes it along, until it breaks.
func _carry(fighter: LaunchFighter, before: int, clock: int) -> void:
	if fighter.floor_id <= LaunchFighter.BASE_FLOOR:
		return
	if not LaunchStage.is_solid(fighter.floor_id, clock):
		fighter.floor_id = LaunchFighter.NO_FLOOR
		return
	var place := LaunchStage.get_place(fighter.floor_id, clock)
	fighter.x += place.x - LaunchStage.get_place(fighter.floor_id, before).x
	fighter.y = place.y
	fighter.velocity_y = 0


## Stops in the first floor that its feet have crossed. All of them are crossed from below.
func _land(fighter: LaunchFighter, feet: int, before: int, clock: int) -> void:
	var floors: Array[int] = [LaunchFighter.BASE_FLOOR]
	if not fighter.drop_steps:
		floors.append_array(LaunchStage.get_floors(clock))
	var found := LaunchFighter.NO_FLOOR
	var top := fighter.y
	for id in floors:
		if id and not LaunchStage.is_solid(id, clock):
			continue
		var height := LaunchStage.get_top(id, clock)
		var has_crossed := feet <= LaunchStage.get_top(id, before) and fighter.y >= height
		if has_crossed and height <= top and LaunchStage.is_over(id, fighter.x, clock):
			found = id
			top = height
	if found == LaunchFighter.NO_FLOOR:
		return
	_stand(fighter, found, top)


func _stand(fighter: LaunchFighter, id: int, top: int) -> void:
	fighter.floor_id = id
	fighter.y = top
	fighter.velocity_y = 0
	fighter.has_air_jumped = false
	fighter.is_fast_falling = false


## Only if it is free and goes towards the base.
func _is_at_ledge(fighter: LaunchFighter) -> bool:
	var depth := fighter.y - LaunchStage.BASE_Y
	if fighter.status != LaunchFighter.Status.FREE or depth <= 0 or depth > LEDGE.y:
		return false
	var side := 1 if fighter.x > LaunchStage.MIDDLE else -1
	var edge := LaunchStage.BASE_RIGHT if side > 0 else LaunchStage.BASE_LEFT
	return fighter.velocity_x * side < 0 and absi(fighter.x - edge) <= LEDGE.x


## They can cross each other, but do not stay in the same place.
func _keep_apart(a: LaunchFighter, b: LaunchFighter) -> void:
	if not a.is_on_floor() or a.floor_id != b.floor_id:
		return
	var gap := BODY_WIDTH - absi(a.x - b.x)
	if gap <= 0 or LaunchFighter.Status.OUT in [a.status, b.status]:
		return
	@warning_ignore("integer_division")
	var move := mini(APART_SPEED, (gap + 1) / 2)
	var side := 1 if a.x < b.x or (a.x == b.x and a.index < b.index) else -1
	a.x -= side * move
	b.x += side * move


## Finds every contact before applying any, so that both fighters can hit each other.
func _resolve_attacks(state: LaunchState, events: Array[LaunchEvent]) -> void:
	var attackers: Array[LaunchFighter] = []
	for fighter in state.fighters:
		if fighter.attack and not fighter.has_connected and not fighter.freeze_steps:
			var data := _get_attack(fighter)
			var victim := state.fighters[1 - fighter.index]
			var is_safe := victim.status == LaunchFighter.Status.OUT or victim.safe_steps
			if not is_safe and data.is_active(fighter.attack_step):
				if get_attack_rect(fighter, data).intersects(get_body_rect(victim)):
					attackers.append(fighter)
	var attacks := attackers.map(func(one: LaunchFighter) -> int: return one.attack)
	for i in attackers.size():
		var victim := state.fighters[1 - attackers[i].index]
		_connect(attackers[i], victim, attacks[i], events)


func _connect(
	attacker: LaunchFighter, victim: LaunchFighter, attack: int, events: Array[LaunchEvent]
) -> void:
	var data := _attacks[attacker.index][attack - 1] as AttackData
	var is_blocked := victim.status == LaunchFighter.Status.BLOCKING
	var event := LaunchEvent.new(LaunchEvent.Type.HIT, attacker.index)
	attacker.has_connected = true
	event.attack = attack
	event.is_weak = not attacker.attack_on_time
	event.damage = _get_damage(data.damage, attacker.combo, event.is_weak, is_blocked)
	victim.damage += event.damage
	events.append(event)
	if is_blocked:
		event.type = LaunchEvent.Type.BLOCK
		_wear_guard(attacker, victim, events)
	elif event.is_weak:
		victim.velocity_x += attacker.facing * WEAK_PUSH
	else:
		attacker.combo += 1
		attacker.combo_steps = 0
		if attack == FIRST_ATTACK:
			_hold(attacker, victim)
		else:
			event.type = LaunchEvent.Type.LAUNCH
			_launch(attacker, victim)


func _get_damage(base: int, combo: int, is_weak: bool, is_blocked: bool) -> int:
	var percent := DAMAGE_PERCENT + COMBO_PERCENT * mini(combo, MAX_COMBO_BONUS)
	var divisor := 100 * (WEAK_DIVISOR if is_weak else 1) * (BLOCK_DIVISOR if is_blocked else 1)
	@warning_ignore("integer_division")
	return base * percent / divisor


func _hold(attacker: LaunchFighter, victim: LaunchFighter) -> void:
	_interrupt(victim, LaunchFighter.Status.HIT, HOLD_STEPS)
	var push := HOLD_PUSH + victim.damage * HOLD_PUSH_DAMAGE + attacker.combo * HOLD_PUSH_COMBO
	victim.velocity_x = attacker.facing * push
	victim.velocity_y = mini(victim.velocity_y, 0)
	attacker.freeze_steps = HOLD_FREEZE
	victim.freeze_steps = HOLD_FREEZE


func _launch(attacker: LaunchFighter, victim: LaunchFighter) -> void:
	var speed := get_launch_speed(victim.damage, attacker.combo - 1)
	@warning_ignore("integer_division")
	_interrupt(victim, LaunchFighter.Status.LAUNCHED, LAUNCH_STEPS + speed / LAUNCH_STEP_SPEED)
	@warning_ignore("integer_division")
	victim.velocity_x = attacker.facing * speed * LAUNCH_WAY.x / 100
	@warning_ignore("integer_division")
	victim.velocity_y = speed * LAUNCH_WAY.y / 100
	victim.floor_id = LaunchFighter.NO_FLOOR
	# It can always try to come back.
	victim.has_air_jumped = false
	attacker.freeze_steps = LAUNCH_FREEZE
	victim.freeze_steps = LAUNCH_FREEZE


func _interrupt(fighter: LaunchFighter, status: LaunchFighter.Status, steps: int) -> void:
	fighter.status = status
	fighter.status_steps = steps
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.buffer_steps = 0
	fighter.combo = 0
	fighter.is_fast_falling = false


func _wear_guard(
	attacker: LaunchFighter, victim: LaunchFighter, events: Array[LaunchEvent]
) -> void:
	victim.guard_hits += 1
	victim.guard_memory_steps = GUARD_MEMORY_STEPS
	victim.velocity_x = attacker.facing * HOLD_PUSH
	if victim.guard_hits < GUARD_HITS:
		return
	victim.guard_hits = 0
	victim.guard_lock_steps = GUARD_LOCK_STEPS
	_interrupt(victim, LaunchFighter.Status.HIT, GUARD_BREAK_STEPS)
	events.append(LaunchEvent.new(LaunchEvent.Type.GUARD_BREAK, attacker.index))


func _find_out(state: LaunchState, events: Array[LaunchEvent]) -> void:
	for fighter in state.fighters:
		var is_playing := fighter.status != LaunchFighter.Status.OUT
		if not is_playing or not LaunchStage.is_out(fighter.x, fighter.y):
			continue
		_interrupt(fighter, LaunchFighter.Status.OUT, OUT_STEPS)
		fighter.floor_id = LaunchFighter.NO_FLOOR
		fighter.lives -= 1
		events.append(LaunchEvent.new(LaunchEvent.Type.OUT, fighter.index))
	var alive := state.fighters.filter(func(one: LaunchFighter) -> bool: return one.lives > 0)
	if alive.size() == state.fighters.size():
		return
	state.phase = LaunchState.Phase.END
	# If both leave in the same step, nobody wins.
	state.winner = (alive[0] as LaunchFighter).index if alive else LaunchState.NOBODY
	events.append(LaunchEvent.new(LaunchEvent.Type.END, state.winner))


## Comes back from over the base, on its own side of the rival.
func _wait_outside(state: LaunchState, fighter: LaunchFighter, events: Array[LaunchEvent]) -> void:
	fighter.status_steps = maxi(fighter.status_steps - 1, 0)
	if fighter.status_steps or not fighter.lives:
		return
	var rival := state.fighters[1 - fighter.index]
	var side := -1 if rival.x > LaunchStage.MIDDLE else 1
	fighter.status = LaunchFighter.Status.FREE
	fighter.x = LaunchStage.MIDDLE + side * RETURN_DISTANCE
	fighter.y = RETURN_Y
	fighter.facing = -side
	fighter.velocity_x = 0
	fighter.velocity_y = 0
	fighter.damage = 0
	fighter.has_air_jumped = false
	fighter.freeze_steps = 0
	fighter.safe_steps = SAFE_STEPS
	events.append(LaunchEvent.new(LaunchEvent.Type.COME_BACK, fighter.index))

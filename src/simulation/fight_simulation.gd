class_name FightSimulation
extends RefCounted
## Rules of the fight. The same commands always produce the same result.
##
## Only uses integers: distances in hundredths of a pixel and times in steps. It must not
## use nodes, physics, audio, input nor the clock of the computer.

const STEPS_PER_SECOND := 60
const UNITS_PER_PIXEL := 100

const ARENA_WIDTH := 1920 * UNITS_PER_PIXEL
const FLOOR_Y := 860 * UNITS_PER_PIXEL
const BODY_WIDTH := 110 * UNITS_PER_PIXEL
const BODY_HEIGHT := 220 * UNITS_PER_PIXEL

const WALK_SPEED := 720
const RUN_SPEED := 1440
const JUMP_SPEED := 2800
const GRAVITY := 130
## Steps to tap a direction again and run.
const DOUBLE_TAP_STEPS := 15

## Speed on the floor while attacking, to follow a rival who is pushed back.
const ATTACK_SPEED := 360
## Steps that an attack pressed too soon waits for the fighter to be free.
const BUFFER_STEPS := 6
const PUSH_STEPS := 10
## Steps without attacking to lose the combo. They start when the attack ends and not when
## it connects, because two hits on the beat can be more than half a second apart.
@warning_ignore("integer_division") const COMBO_IDLE_STEPS := STEPS_PER_SECOND / 2

const GUARD_HITS := 5
const GUARD_MEMORY_STEPS := 3 * STEPS_PER_SECOND
const GUARD_LOCK_STEPS := 2 * STEPS_PER_SECOND
const LAUNCH_DISTANCE := 400 * UNITS_PER_PIXEL
const LAUNCH_STEPS := 24
## Enough to be back on the floor when the launch ends.
@warning_ignore("integer_division") const LAUNCH_JUMP_SPEED := GRAVITY * LAUNCH_STEPS / 2

var _judge: BeatJudge
var _attacks: Array[AttackData]
var _rules: MatchRules


## Attacks without data are judged, but do nothing.
func _init(judge: BeatJudge, attacks: Array[AttackData], rules: MatchRules) -> void:
	_judge = judge
	_attacks = attacks
	_rules = rules


## Returns a state for training. [MatchRules] creates the ones with rounds.
static func create_state() -> FightState:
	var state := FightState.new()
	for side: int in [-1, 1]:
		var fighter := FighterState.new()
		@warning_ignore("integer_division")
		fighter.x = ARENA_WIDTH / 2 + side * ARENA_WIDTH / 5
		fighter.y = FLOOR_Y
		fighter.facing = -side
		state.fighters.append(fighter)
	return state


static func get_body_rect(fighter: FighterState) -> Rect2i:
	@warning_ignore("integer_division")
	var left := fighter.x - BODY_WIDTH / 2
	return Rect2i(left, fighter.y - BODY_HEIGHT, BODY_WIDTH, BODY_HEIGHT)


## Returns the area that an attack can reach. It starts in the middle of the body.
static func get_attack_rect(fighter: FighterState, data: AttackData) -> Rect2i:
	@warning_ignore("integer_division")
	var width := BODY_WIDTH / 2 + data.reach * UNITS_PER_PIXEL
	var height := data.height * UNITS_PER_PIXEL
	var left := fighter.x if fighter.facing > 0 else fighter.x - width
	@warning_ignore("integer_division")
	var top := fighter.y - data.altitude * UNITS_PER_PIXEL - height / 2
	return Rect2i(left, top, width, height)


## Advances the fight one step. There must be one command per fighter.
func advance(state: FightState, commands: Array[FighterCommand]) -> Array[FightEvent]:
	var events: Array[FightEvent] = []
	state.step += 1
	var fighting := state.is_fighting()
	if not fighting:
		commands = [FighterCommand.new(), FighterCommand.new()]
	for i in state.fighters.size():
		_update_timers(state.fighters[i])
		if commands[i].attack:
			events.append(_press_attack(i, state.fighters[i], commands[i]))
		_apply_command(state.fighters[i], commands[i])
	_move(state.fighters[0], state.fighters[1], commands)
	_face_each_other(state.fighters[0], state.fighters[1])
	if fighting:
		_resolve_attacks(state.fighters, events)
	events.append_array(_rules.advance(state))
	return events


func _update_timers(fighter: FighterState) -> void:
	fighter.tap_steps = maxi(fighter.tap_steps - 1, 0)
	fighter.buffer_steps = maxi(fighter.buffer_steps - 1, 0)
	fighter.guard_lock_steps = maxi(fighter.guard_lock_steps - 1, 0)
	fighter.guard_memory_steps = maxi(fighter.guard_memory_steps - 1, 0)
	if not fighter.guard_memory_steps:
		fighter.guard_hits = 0

	match fighter.status:
		FighterState.Status.HIT, FighterState.Status.LAUNCHED:
			if fighter.status_steps:
				fighter.status_steps -= 1
			else:
				fighter.status = FighterState.Status.FREE
		FighterState.Status.ATTACKING:
			if _attacks[fighter.attack - 1].is_finished(fighter.attack_step):
				_end_attack(fighter, FighterState.Status.FREE)
			else:
				fighter.attack_step += 1
	_update_combo(fighter)


func _update_combo(fighter: FighterState) -> void:
	if fighter.attack or not fighter.combo:
		fighter.combo_idle_steps = 0
		return
	fighter.combo_idle_steps += 1
	if fighter.combo_idle_steps > COMBO_IDLE_STEPS:
		fighter.combo = 0
		fighter.combo_idle_steps = 0


## The attack is judged now, even if it has to wait for the fighter to be free.
func _press_attack(index: int, fighter: FighterState, command: FighterCommand) -> FightEvent:
	var event := FightEvent.new(FightEvent.Type.PRESS, index)
	event.attack = command.attack
	event.timing = _judge.judge(command.attack_song_ms)
	event.offset_ms = _judge.get_offset_ms(command.attack_song_ms)
	if command.attack <= _attacks.size():
		fighter.buffered_attack = command.attack
		fighter.buffered_on_time = event.timing == BeatJudge.Timing.ON_TIME
		fighter.buffer_steps = BUFFER_STEPS
	return event


func _apply_command(fighter: FighterState, command: FighterCommand) -> void:
	if command.move != fighter.last_move:
		fighter.running = false
		if command.move:
			var repeated := command.move == fighter.tap_direction and fighter.tap_steps > 0
			fighter.running = repeated
			fighter.tap_direction = command.move
			fighter.tap_steps = DOUBLE_TAP_STEPS
	fighter.last_move = command.move

	fighter.velocity_y += GRAVITY
	if fighter.status == FighterState.Status.BLOCKING and not command.block:
		fighter.status = FighterState.Status.FREE
	if fighter.status == FighterState.Status.FREE and fighter.on_floor:
		if command.block and not fighter.guard_lock_steps:
			fighter.status = FighterState.Status.BLOCKING
		elif command.jump:
			fighter.velocity_y = -JUMP_SPEED
	if fighter.buffer_steps and _can_attack(fighter):
		_start_attack(fighter)


func _can_attack(fighter: FighterState) -> bool:
	if fighter.status == FighterState.Status.ATTACKING:
		return fighter.attack_contact == FighterState.Contact.HIT
	return fighter.status == FighterState.Status.FREE


func _start_attack(fighter: FighterState) -> void:
	fighter.status = FighterState.Status.ATTACKING
	fighter.attack = fighter.buffered_attack
	fighter.attack_step = 1
	fighter.attack_on_time = fighter.buffered_on_time
	fighter.attack_contact = FighterState.Contact.NONE
	fighter.buffer_steps = 0
	fighter.combo = ComboTracker.after_start(fighter.combo, fighter.attack_on_time)


func _end_attack(fighter: FighterState, status: FighterState.Status) -> void:
	fighter.status = status
	fighter.attack = 0
	fighter.attack_step = 0


## Finds every contact before applying any, so that both fighters can hit each other.
func _resolve_attacks(fighters: Array[FighterState], events: Array[FightEvent]) -> void:
	var hits: Array[FightEvent] = []
	for i in fighters.size():
		var attacker := fighters[i]
		var victim := fighters[1 - i]
		if not attacker.attack or attacker.attack_contact != FighterState.Contact.NONE:
			continue
		var data := _attacks[attacker.attack - 1]
		if _reaches(attacker, victim, data):
			hits.append(_connect_attack(i, attacker, victim, data))
		elif data.is_last_active(attacker.attack_step):
			attacker.combo = 0

	for hit in hits:
		var attacker := fighters[hit.fighter]
		var victim := fighters[1 - hit.fighter]
		var data := _attacks[hit.attack - 1]
		events.append(hit)
		victim.health = maxi(victim.health - hit.damage, 0)
		if hit.type == FightEvent.Type.HIT:
			_stun(attacker, victim, data)
		elif _wear_guard(attacker, victim, data):
			events.append(FightEvent.new(FightEvent.Type.GUARD_BREAK, hit.fighter))


func _reaches(attacker: FighterState, victim: FighterState, data: AttackData) -> bool:
	if not data.is_active(attacker.attack_step):
		return false
	if victim.status == FighterState.Status.LAUNCHED:
		return false
	return get_attack_rect(attacker, data).intersects(get_body_rect(victim))


func _connect_attack(
	index: int, attacker: FighterState, victim: FighterState, data: AttackData
) -> FightEvent:
	var blocked := victim.status == FighterState.Status.BLOCKING
	attacker.attack_contact = (
		FighterState.Contact.BLOCKED if blocked else FighterState.Contact.HIT
	)
	attacker.combo = ComboTracker.after_contact(attacker.combo, attacker.attack_on_time, blocked)
	var hit := FightEvent.new(FightEvent.Type.BLOCK if blocked else FightEvent.Type.HIT, index)
	hit.attack = attacker.attack
	hit.damage = DamageCalculator.get_damage(data.damage, attacker.combo, blocked)
	return hit


func _stun(attacker: FighterState, victim: FighterState, data: AttackData) -> void:
	_end_attack(victim, FighterState.Status.HIT)
	victim.status_steps = data.stun_steps
	victim.combo = 0
	_push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL, PUSH_STEPS)


## Counts a blocked hit. Returns whether it broke the guard.
func _wear_guard(attacker: FighterState, victim: FighterState, data: AttackData) -> bool:
	victim.guard_hits += 1
	victim.guard_memory_steps = GUARD_MEMORY_STEPS
	if victim.guard_hits < GUARD_HITS:
		@warning_ignore("integer_division")
		_push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL / 2, PUSH_STEPS)
		return false

	victim.guard_hits = 0
	victim.guard_lock_steps = LAUNCH_STEPS + GUARD_LOCK_STEPS
	victim.status = FighterState.Status.LAUNCHED
	victim.status_steps = LAUNCH_STEPS
	victim.velocity_y = -LAUNCH_JUMP_SPEED
	# The wall may leave no room: the attacker moves back what is missing.
	var room := absi(_clamp_to_arena(victim.x + attacker.facing * LAUNCH_DISTANCE) - victim.x)
	_push(victim, attacker.facing * room, LAUNCH_STEPS)
	_push(attacker, -attacker.facing * (LAUNCH_DISTANCE - room), LAUNCH_STEPS)
	return true


func _push(fighter: FighterState, distance: int, steps: int) -> void:
	@warning_ignore("integer_division")
	fighter.push_speed = distance / steps
	fighter.push_steps = steps


## Moves both fighters at once, so that neither of them has priority over the other.
func _move(a: FighterState, b: FighterState, commands: Array[FighterCommand]) -> void:
	# Horizontal: only matters if they are at the same height.
	var moves := [_get_move_x(a, commands[0]), _get_move_x(b, commands[1])]
	if absi(a.y - b.y) < BODY_HEIGHT:
		moves = _keep_apart(a.x, b.x, moves, BODY_WIDTH)
	a.x += moves[0]
	b.x += moves[1]

	# Vertical: a fighter can land on the other one or hit it from below.
	var falls := [_get_move_y(a), _get_move_y(b)]
	var free_falls := falls
	if absi(a.x - b.x) < BODY_WIDTH:
		falls = _keep_apart(a.y, b.y, falls, BODY_HEIGHT)
	_finish_fall(a, falls[0], free_falls[0])
	_finish_fall(b, falls[1], free_falls[1])


func _get_move_x(fighter: FighterState, command: FighterCommand) -> int:
	var move := command.move * _get_speed(fighter)
	if fighter.push_steps:
		fighter.push_steps -= 1
		move += fighter.push_speed
	return _clamp_to_arena(fighter.x + move) - fighter.x


func _get_speed(fighter: FighterState) -> int:
	match fighter.status:
		FighterState.Status.FREE:
			return RUN_SPEED if fighter.running else WALK_SPEED
		FighterState.Status.ATTACKING:
			return ATTACK_SPEED if fighter.on_floor else WALK_SPEED
	return 0


func _clamp_to_arena(x: int) -> int:
	@warning_ignore("integer_division")
	var margin := BODY_WIDTH / 2
	return clampi(x, margin, ARENA_WIDTH - margin)


func _get_move_y(fighter: FighterState) -> int:
	return mini(fighter.y + fighter.velocity_y, FLOOR_Y) - fighter.y


func _finish_fall(fighter: FighterState, fall: int, free_fall: int) -> void:
	var stopped := fall != fighter.velocity_y or fall != free_fall
	fighter.on_floor = stopped and fighter.velocity_y >= 0
	fighter.y += fall
	if stopped:
		fighter.velocity_y = 0


## Shortens the moves of two bodies along one axis so that their centers do not get closer
## than [param distance]. If both approach, both give way; if only one does, only that one.
func _keep_apart(a: int, b: int, moves: Array, distance: int) -> Array:
	var side := 1 if a <= b else -1
	var approach_a: int = moves[0] * side
	var approach_b: int = -moves[1] * side
	var excess := approach_a + approach_b - (absi(b - a) - distance)
	if excess <= 0:
		return moves
	var cut_a := excess
	var cut_b := excess
	if approach_a > 0 and approach_b > 0:
		@warning_ignore("integer_division")
		var half := (excess + 1) / 2
		cut_a = maxi(half, excess - approach_b)
		cut_b = maxi(half, excess - approach_a)
	cut_a = clampi(cut_a, 0, maxi(approach_a, 0))
	cut_b = clampi(cut_b, 0, maxi(approach_b, 0))
	return [moves[0] - cut_a * side, moves[1] + cut_b * side]


## An attack keeps its direction until it ends.
func _face_each_other(a: FighterState, b: FighterState) -> void:
	if a.x == b.x:
		return
	if not a.attack:
		a.facing = signi(b.x - a.x)
	if not b.attack:
		b.facing = signi(a.x - b.x)

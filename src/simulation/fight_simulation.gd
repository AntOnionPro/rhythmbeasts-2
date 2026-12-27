class_name FightSimulation
extends RefCounted
## Rules of the fight. The same commands always produce the same result.
##
## Only uses integers: distances in hundredths of a pixel and times in steps. It must not
## use nodes, physics, audio, input nor the clock of the computer.

const STEPS_PER_SECOND := 60
const UNITS_PER_PIXEL := 100

const BODY_WIDTH := 110 * UNITS_PER_PIXEL
## Up to the head, without the ears: whoever lands on it does not float.
const BODY_HEIGHT := 180 * UNITS_PER_PIXEL
## How far from the edge of a floor it can still stand.
const FEET_MARGIN := 25 * UNITS_PER_PIXEL

## Difference of height between two floors that is climbed by walking.
const STEP_HEIGHT := 40 * UNITS_PER_PIXEL

const WALK_SPEED := 720
const MUD_SPEED := 360
const RUN_SPEED := 1440
const JUMP_SPEED := 2800
const GRAVITY := 130
## Jump from a spring, enough to go up two floors.
const SPRING_SPEED := 3800
const SPRING_STEPS := 24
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

## Beats that the hay takes to be back.
const HAY_BEATS := 24

## The loser of a round flies away from the stage. First they stop to feel the impact.
const KO_STOP_STEPS := 12
const KO_SPEED := 3600
const KO_JUMP_SPEED := 3000
const KO_GRAVITY := 55
## How far out of the stage nobody can be seen.
const KO_MARGIN := 350 * UNITS_PER_PIXEL

## One for each fighter: the difficulty only changes the one of the player.
var _judges: Array[BeatJudge]
## The next ones also have one for each fighter.
var _attacks: Array[Array]
var _rules: MatchRules
var _stage: StageData
var _specials: Array[SpecialData]
var _block_delays: Array[int] = [0, 0]
var _can_burrow: Array[bool] = [false, false]
var _speed_percents: Array[int] = [100, 100]
## Combos of the song that each fighter can do.
var _patterns: Array[Array] = [[] as Array[SongPattern], [] as Array[SongPattern]]


## Attacks without data are judged, but do nothing. Without [param rival_judge], both fighters
## have the same one. Without [param special], nobody has a special move nor its bar.
## [method set_characters] changes what each fighter can do.
func _init(
	judge: BeatJudge,
	attacks: Array[AttackData],
	rules: MatchRules,
	stage := StageData.new(),
	rival_judge: BeatJudge = null,
	special: SpecialData = null
) -> void:
	_judges = [judge, rival_judge if rival_judge else judge]
	_attacks = [attacks, attacks]
	_rules = rules
	_stage = stage
	_specials = [special, special]


## Gives each fighter the moves of its character. Without this, both have the ones of the
## constructor and nobody has combos of the song.
func set_characters(characters: Array[CharacterData]) -> void:
	for i in characters.size():
		_patterns[i] = _stage.get_patterns(characters[i])
		_block_delays[i] = characters[i].block_delay_steps
		_can_burrow[i] = characters[i].can_burrow
		_speed_percents[i] = characters[i].speed_percent
		if characters[i].attacks:
			_attacks[i] = characters[i].attacks
			_specials[i] = characters[i].special


## Returns a state for training. [MatchRules] creates the ones with rounds.
static func create_state(stage := StageData.new()) -> FightState:
	var state := FightState.new()
	var width := stage.width * UNITS_PER_PIXEL
	for side: int in [-1, 1]:
		var fighter := FighterState.new()
		fighter.index = state.fighters.size()
		@warning_ignore("integer_division")
		var distance := width / 5
		if stage.start_distance:
			distance = stage.start_distance * UNITS_PER_PIXEL
		@warning_ignore("integer_division")
		fighter.x = width / 2 + side * distance
		fighter.y = stage.floor_y * UNITS_PER_PIXEL
		fighter.facing = -side
		state.fighters.append(fighter)
	return state


static func get_body_rect(fighter: FighterState) -> Rect2i:
	@warning_ignore("integer_division")
	var left := fighter.x - BODY_WIDTH / 2
	return Rect2i(left, fighter.y - BODY_HEIGHT, BODY_WIDTH, BODY_HEIGHT)


## Sends the fighter flying in the direction of the last push, or backwards.
static func knock_out(fighter: FighterState) -> void:
	var side := signi(fighter.push_speed) if fighter.push_steps else -fighter.facing
	fighter.status = FighterState.Status.KO
	fighter.status_steps = KO_STOP_STEPS
	fighter.attack = 0
	fighter.attack_step = 0
	fighter.on_floor = false
	fighter.push_speed = side * KO_SPEED
	fighter.push_steps = 0
	fighter.drag_speed = 0
	fighter.charge_steps = 0
	fighter.velocity_y = -KO_JUMP_SPEED


static func get_attack_rect(fighter: FighterState, data: AttackData) -> Rect2i:
	return get_hit_rect(fighter, data.reach, data.height, data.altitude)


## Returns the area that a hit can reach, from pixels. It starts in the middle of the body.
static func get_hit_rect(fighter: FighterState, reach: int, tall: int, altitude: int) -> Rect2i:
	@warning_ignore("integer_division")
	var width := BODY_WIDTH / 2 + reach * UNITS_PER_PIXEL
	var height := tall * UNITS_PER_PIXEL
	var left := fighter.x if fighter.facing > 0 else fighter.x - width
	@warning_ignore("integer_division")
	var top := fighter.y - altitude * UNITS_PER_PIXEL - height / 2
	return Rect2i(left, top, width, height)


## Advances the fight one step. There must be one command per fighter. [param beat] is the
## one of the song that is being heard.
func advance(
	state: FightState, commands: Array[FighterCommand], beat := FightState.NO_BEAT
) -> Array[FightEvent]:
	var events: Array[FightEvent] = []
	state.step += 1
	var fighting := state.is_fighting()
	if not fighting:
		commands = [FighterCommand.new(), FighterCommand.new()]
	if state.burst_steps:
		state.burst_steps = (state.burst_steps + 1) % (PatternTracker.BURST_STEPS + 1)
	for i in state.spring_steps.size():
		state.spring_steps[i] = maxi(state.spring_steps[i] - 1, 0)
	for i in state.fighters.size():
		_update_timers(state.fighters[i])
		if commands[i].attack:
			events.append(_press_attack(i, state.fighters[i], commands[i]))
		_command_special(state.fighters[i], commands[i])
		_command_burrow(state, state.fighters[i], commands[i])
		_apply_command(state.fighters[i], commands[i])
		_use_spring(state, state.fighters[i])
	_move(state.fighters[0], state.fighters[1], commands)
	_face_each_other(state.fighters[0], state.fighters[1])
	if not fighting:
		_stop_specials(state)
	if fighting:
		if beat != state.beat:
			_advance_dance(state, events)
			state.drum_beats = maxi(state.drum_beats - 1, 0)
			for fighter in state.fighters:
				fighter.burrow_beats = maxi(fighter.burrow_beats - 1, 0)
			for i in state.hay_beats.size():
				state.hay_beats[i] = maxi(state.hay_beats[i] - 1, 0)
		LavaFalls.advance_beat(state, _stage.lava_falls.size(), beat)
		_take_hay(state)
		_play_drum(state, events)
		_resolve_attacks(state, events)
		_resolve_specials(state.fighters, events)
		_resolve_balls(state.fighters, events)
		_resolve_flames(state, events)
		_resolve_gusts(state, events)
		_burn_fighters(state, events)
	_resolve_fans(state, events)
	events.append_array(_rules.advance(state))
	return events


func _update_timers(fighter: FighterState) -> void:
	fighter.tap_steps = maxi(fighter.tap_steps - 1, 0)
	fighter.buffer_steps = maxi(fighter.buffer_steps - 1, 0)
	fighter.guard_lock_steps = maxi(fighter.guard_lock_steps - 1, 0)
	fighter.guard_memory_steps = maxi(fighter.guard_memory_steps - 1, 0)
	fighter.burn_steps = maxi(fighter.burn_steps - 1, 0)
	if not fighter.guard_memory_steps:
		fighter.guard_hits = 0

	match fighter.status:
		FighterState.Status.KO:
			fighter.status_steps = maxi(fighter.status_steps - 1, 0)
		FighterState.Status.HIT, FighterState.Status.LAUNCHED:
			if fighter.status_steps:
				fighter.status_steps -= 1
			else:
				fighter.status = FighterState.Status.FREE
		FighterState.Status.CASTING, FighterState.Status.DANCING:
			_advance_wait(fighter)
		FighterState.Status.EMERGING, FighterState.Status.DIVING:
			_advance_wait(fighter)
		FighterState.Status.ATTACKING:
			if _get_attack(fighter).is_finished(fighter.attack_step):
				_end_attack(fighter, FighterState.Status.FREE)
			else:
				fighter.attack_step += 1
		FighterState.Status.SPECIAL:
			_advance_special(fighter)
	_update_combo(fighter)


## Then it is free, unless it was going under the ground.
func _advance_wait(fighter: FighterState) -> void:
	fighter.status_steps -= 1
	if fighter.status_steps > 0:
		return
	if fighter.status == FighterState.Status.DIVING:
		Burrow.hide(fighter, _stage)
	else:
		fighter.status = FighterState.Status.FREE


func _get_attack(fighter: FighterState) -> AttackData:
	return _attacks[fighter.index][fighter.attack - 1]


## Returns null if its special move is not a ball.
func _get_fireball(fighter: FighterState) -> FireballData:
	return _specials[fighter.index] as FireballData


## Returns null if its special move is not throwing fans.
func _get_fans(fighter: FighterState) -> FanData:
	return _specials[fighter.index] as FanData


## The end is the same in all of them.
func _advance_special(fighter: FighterState) -> void:
	if fighter.special_rest or _has_swipes(fighter.index):
		SpecialMove.advance(fighter, _specials[fighter.index])


func _update_combo(fighter: FighterState) -> void:
	if not fighter.combo:
		fighter.pattern_hits.clear()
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
	var judge := _judges[index]
	var half_beat := judge.get_half_beat(command.attack_song_ms)
	var on_half := PatternTracker.expects(fighter, half_beat, _patterns[index])
	on_half = on_half and posmod(half_beat, 2) == 1
	if not on_half:
		half_beat = judge.get_beat(command.attack_song_ms) * 2
	event.timing = judge.judge(command.attack_song_ms, on_half)
	event.offset_ms = judge.get_offset_ms(command.attack_song_ms, on_half)
	if command.attack <= _attacks[index].size():
		fighter.buffered_attack = command.attack
		fighter.buffered_on_time = event.timing == BeatJudge.Timing.ON_TIME
		fighter.buffered_half_beat = half_beat
		fighter.buffer_steps = BUFFER_STEPS
	return event


func _command_special(fighter: FighterState, command: FighterCommand) -> void:
	var fans := _get_fans(fighter)
	if fans:
		if fighter.on_floor and _can_attack(fighter):
			if FanMove.can_start(fighter, command.special, fans):
				FanMove.start(fighter, command.special)
		FanMove.advance(fighter, fans)
		return
	var fireball := _get_fireball(fighter)
	if not fireball:
		if command.special:
			_press_special(fighter, command.special)
		return
	if command.charge and fighter.on_floor and _can_attack(fighter):
		if FireballMove.can_start(fighter, fireball):
			FireballMove.start(fighter)
	FireballMove.advance(fighter, command.charge, fireball)


func _command_burrow(state: FightState, fighter: FighterState, command: FighterCommand) -> void:
	if not _can_burrow[fighter.index]:
		return
	var rival := state.fighters[1 - fighter.index]
	if Burrow.is_hidden(fighter):
		if state.is_fighting():
			Burrow.advance(fighter, command, _stage, rival)
		else:
			Burrow.emerge(fighter, rival)
	elif command.drop and Burrow.can_start(state, fighter, _stage):
		Burrow.start(fighter)


func _press_special(fighter: FighterState, key: SpecialMove.Hand) -> void:
	var special := _specials[fighter.index]
	if not special:
		return
	if SpecialMove.is_active(fighter):
		SpecialMove.press(fighter, key, special)
	elif fighter.meter and fighter.on_floor and _can_attack(fighter):
		SpecialMove.start(fighter, key, special)


func _apply_command(fighter: FighterState, command: FighterCommand) -> void:
	if command.move != fighter.last_move:
		fighter.running = false
		if command.move:
			var repeated := command.move == fighter.tap_direction and fighter.tap_steps > 0
			fighter.running = repeated
			fighter.tap_direction = command.move
			fighter.tap_steps = DOUBLE_TAP_STEPS
	fighter.last_move = command.move

	if fighter.status == FighterState.Status.KO:
		return
	fighter.velocity_y += GRAVITY
	fighter.guard_wait = fighter.guard_wait + 1 if command.block else 0
	if fighter.status == FighterState.Status.BLOCKING and not command.block:
		fighter.status = FighterState.Status.FREE
	if fighter.status == FighterState.Status.FREE and fighter.on_floor:
		if command.block and not fighter.guard_lock_steps:
			if fighter.guard_wait >= _block_delays[fighter.index]:
				fighter.status = FighterState.Status.BLOCKING
		elif command.jump:
			fighter.velocity_y = -JUMP_SPEED
	if fighter.buffer_steps and _can_attack(fighter):
		_start_attack(fighter)


## Makes higher a jump that has just started over a spring.
func _use_spring(state: FightState, fighter: FighterState) -> void:
	if not fighter.on_floor or fighter.velocity_y != -JUMP_SPEED:
		return
	var spring := _stage.find_spring(fighter.x, fighter.y)
	if spring < 0:
		return
	fighter.velocity_y = -SPRING_SPEED
	state.spring_steps.resize(_stage.springs.size())
	state.spring_steps[spring] = SPRING_STEPS


func _can_attack(fighter: FighterState) -> bool:
	if fighter.status == FighterState.Status.ATTACKING:
		return fighter.attack_contact == FighterState.Contact.HIT
	return fighter.status == FighterState.Status.FREE


func _start_attack(fighter: FighterState) -> void:
	fighter.status = FighterState.Status.ATTACKING
	fighter.attack = fighter.buffered_attack
	fighter.attack_step = 1
	fighter.attack_on_time = fighter.buffered_on_time
	fighter.attack_half_beat = fighter.buffered_half_beat
	fighter.attack_contact = FighterState.Contact.NONE
	fighter.buffer_steps = 0
	fighter.combo = ComboTracker.after_start(fighter.combo, fighter.attack_on_time)


func _end_attack(fighter: FighterState, status: FighterState.Status) -> void:
	fighter.status = status
	fighter.attack = 0
	fighter.attack_step = 0


## Finds every contact before applying any, so that both fighters can hit each other.
func _resolve_attacks(state: FightState, events: Array[FightEvent]) -> void:
	var fighters := state.fighters
	var hits: Array[FightEvent] = []
	for i in fighters.size():
		var attacker := fighters[i]
		var victim := fighters[1 - i]
		if not attacker.attack or attacker.attack_contact != FighterState.Contact.NONE:
			continue
		var data := _get_attack(attacker)
		if _reaches(attacker, victim, data):
			hits.append(_connect_attack(i, attacker, victim, data))
		elif data.is_last_active(attacker.attack_step):
			attacker.combo = 0

	for hit in hits:
		var attacker := fighters[hit.fighter]
		var victim := fighters[1 - hit.fighter]
		var data := _attacks[hit.fighter][hit.attack - 1] as AttackData
		events.append(hit)
		if hit.type == FightEvent.Type.HAY:
			victim.has_hay = false
			continue
		victim.health = maxi(victim.health - hit.damage, 0)
		if hit.type == FightEvent.Type.HIT:
			_stun(attacker, victim, data)
			if hit.pattern:
				events.append(_complete_pattern(state, hit))
		elif _wear_guard(attacker, victim, data):
			events.append(FightEvent.new(FightEvent.Type.GUARD_BREAK, hit.fighter))


func _reaches(attacker: FighterState, victim: FighterState, data: AttackData) -> bool:
	if not data.is_active(attacker.attack_step):
		return false
	if not _can_be_hit(victim):
		return false
	return get_attack_rect(attacker, data).intersects(get_body_rect(victim))


func _can_be_hit(fighter: FighterState) -> bool:
	if fighter.status in [FighterState.Status.LAUNCHED, FighterState.Status.DANCING]:
		return false
	return not Burrow.is_hidden(fighter)


func _connect_attack(
	index: int, attacker: FighterState, victim: FighterState, data: AttackData
) -> FightEvent:
	var is_hay := victim.has_hay
	var blocked := is_hay or victim.status == FighterState.Status.BLOCKING
	attacker.attack_contact = (
		FighterState.Contact.BLOCKED if blocked else FighterState.Contact.HIT
	)
	attacker.combo = ComboTracker.after_contact(attacker.combo, attacker.attack_on_time, blocked)
	var hit := FightEvent.new(FightEvent.Type.BLOCK if blocked else FightEvent.Type.HIT, index)
	if not blocked and attacker.attack_on_time:
		hit.pattern = PatternTracker.add_hit(attacker, _patterns[index])
		if _specials[index]:
			SpecialMove.add_hit(attacker, _specials[index])
	hit.attack = attacker.attack
	hit.damage = DamageCalculator.get_damage(data.damage, attacker.combo, blocked)
	if is_hay:
		hit.type = FightEvent.Type.HAY
		hit.damage = 0
	return hit


## Like the attacks, both fighters can reach each other in the same step.
func _resolve_specials(fighters: Array[FighterState], events: Array[FightEvent]) -> void:
	var hits: Array[FightEvent] = []
	for i in fighters.size():
		if not _has_swipes(i):
			continue
		if SpecialMove.is_active(fighters[i]) and _is_over_a_hole(fighters[i]):
			SpecialMove.stop(fighters[i], _specials[i])
		elif SpecialMove.take_swipe(fighters[i], _specials[i]) and _swipe_reaches(fighters, i):
			hits.append(_connect_swipe(i, fighters[i], fighters[1 - i]))
	for hit in hits:
		var victim := fighters[1 - hit.fighter]
		events.append(hit)
		victim.health = maxi(victim.health - hit.damage, 0)
		if hit.type == FightEvent.Type.HAY:
			victim.has_hay = false
		elif hit.type == FightEvent.Type.HIT:
			_interrupt(victim, SpecialMove.HOLD_STEPS)
			victim.push_steps = 0
	for i in fighters.size():
		if _has_swipes(i):
			_drag(fighters[i], fighters[1 - i], _swipe_reaches(fighters, i))


func _has_swipes(index: int) -> bool:
	return _specials[index] and _specials[index].has_swipes()


func _swipe_reaches(fighters: Array[FighterState], index: int) -> bool:
	var victim := fighters[1 - index]
	if not _can_be_hit(victim):
		return false
	return SpecialMove.get_area(fighters[index], _specials[index]).intersects(get_body_rect(victim))


func _connect_swipe(index: int, attacker: FighterState, victim: FighterState) -> FightEvent:
	var blocked := victim.status == FighterState.Status.BLOCKING
	var hit := FightEvent.new(FightEvent.Type.BLOCK if blocked else FightEvent.Type.HIT, index)
	hit.attack = SpecialMove.ATTACK
	if victim.has_hay:
		hit.type = FightEvent.Type.HAY
		return hit
	attacker.special_contact = (
		FighterState.Contact.BLOCKED if blocked else FighterState.Contact.HIT
	)
	hit.damage = DamageCalculator.get_damage(_specials[index].damage, 0, blocked)
	return hit


## Takes the rival along while the move lasts, and throws them at the end.
func _drag(attacker: FighterState, victim: FighterState, is_close: bool) -> void:
	var was_dragged := victim.drag_speed != 0
	var is_hit := attacker.special_contact == FighterState.Contact.HIT
	victim.drag_speed = 0
	if attacker.status != FighterState.Status.SPECIAL or not is_close:
		return
	if SpecialMove.is_active(attacker):
		if not attacker.special_contact or (is_hit and not _is_held(victim)):
			return
		victim.drag_speed = SpecialMove.get_speed(attacker, _specials[attacker.index])
		if is_hit:
			victim.status_steps = SpecialMove.HOLD_STEPS
	elif was_dragged and is_hit and _is_held(victim):
		var data := _specials[attacker.index]
		victim.status_steps = data.stun_steps
		_push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL, PUSH_STEPS)


func _is_held(fighter: FighterState) -> bool:
	return fighter.status == FighterState.Status.HIT


## A step of the floor is not a hole.
func _is_over_a_hole(fighter: FighterState) -> bool:
	if fighter.on_floor:
		return false
	return _stage.get_floor_y(fighter.x, fighter.y) - fighter.y > STEP_HEIGHT


## What is left of the bar is kept for the next round.
func _stop_specials(state: FightState) -> void:
	FloorFlames.stop(state)
	PetalDance.stop(state)
	for fighter in state.fighters:
		fighter.drag_speed = 0
		fighter.ball_speed = 0
		if fighter.status == FighterState.Status.DANCING:
			fighter.status = FighterState.Status.FREE
		for fan in fighter.fans:
			if fan.status == FanState.Status.FLYING:
				FanMove.drop(fan)
		if not SpecialMove.is_active(fighter):
			continue
		var fireball := _get_fireball(fighter)
		if fireball:
			FireballMove.stop(fighter, fireball)
		elif _get_fans(fighter):
			FanMove.stop(fighter, _get_fans(fighter))
		else:
			SpecialMove.stop(fighter, _specials[fighter.index])


## The ones that are thrown do not stop each other.
func _resolve_balls(fighters: Array[FighterState], events: Array[FightEvent]) -> void:
	for i in fighters.size():
		var owner := fighters[i]
		var victim := fighters[1 - i]
		if not owner.ball_speed:
			continue
		var data := _get_fireball(owner)
		owner.ball_x += owner.ball_speed
		if owner.ball_x < 0 or owner.ball_x > _stage.width * UNITS_PER_PIXEL:
			owner.ball_speed = 0
		elif _can_be_hit(victim):
			if FireballMove.get_area(owner, data).intersects(get_body_rect(victim)):
				events.append(_connect_ball(i, owner, victim, data))


func _connect_ball(
	index: int, owner: FighterState, victim: FighterState, data: FireballData
) -> FightEvent:
	var side := signi(owner.ball_speed)
	owner.ball_speed = 0
	owner.ball_burst_steps = 1
	var damage := data.get_damage(owner.ball_power)
	return _connect_throw(index, victim, data, FireballMove.ATTACK, damage, side)


## What a thrown fire or fan does to who receives it.
func _connect_throw(
	index: int, victim: FighterState, data: SpecialData, attack: int, damage: int, side: int
) -> FightEvent:
	var blocked := victim.status == FighterState.Status.BLOCKING
	var hit := FightEvent.new(FightEvent.Type.BLOCK if blocked else FightEvent.Type.HIT, index)
	hit.attack = attack
	if victim.has_hay:
		hit.type = FightEvent.Type.HAY
		victim.has_hay = false
		return hit
	hit.damage = DamageCalculator.get_damage(damage, 0, blocked)
	victim.health = maxi(victim.health - hit.damage, 0)
	var distance := side * data.knockback * UNITS_PER_PIXEL
	if blocked:
		@warning_ignore("integer_division")
		_push(victim, distance / 2, PUSH_STEPS)
	else:
		_interrupt(victim, data.stun_steps)
		_push(victim, distance, PUSH_STEPS)
	return hit


## They also move between rounds, but only hurt during them.
func _resolve_fans(state: FightState, events: Array[FightEvent]) -> void:
	for i in state.fighters.size():
		var owner := state.fighters[i]
		var data := _get_fans(owner)
		if not data:
			continue
		FanMove.move(owner, data, _stage)
		var victim := state.fighters[1 - i]
		for fan in owner.fans:
			if fan.status != FanState.Status.FLYING or not _can_be_hit(victim):
				continue
			if FanMove.get_area(fan, data).intersects(get_body_rect(victim)):
				var side := signi(fan.speed)
				FanMove.hit(fan)
				events.append(_connect_throw(i, victim, data, FanMove.ATTACK, data.damage, side))


## The drum sounds alone, without its wave pushing anybody.
func _advance_dance(state: FightState, events: Array[FightEvent]) -> void:
	if not PetalDance.advance_beat(state, _stage):
		return
	Drum.sound(state, state.dance_owner)
	state.wave_has_pushed = true
	events.append(FightEvent.new(FightEvent.Type.DRUM, state.dance_owner))


## They cannot be blocked. The dance ends a bit after the last one.
func _resolve_gusts(state: FightState, events: Array[FightEvent]) -> void:
	if state.dance_owner == FightState.NOBODY:
		return
	var dancer := state.fighters[state.dance_owner]
	if state.dance_beats and dancer.status == FighterState.Status.DANCING:
		dancer.status_steps = PetalDance.END_STEPS
	var victim := state.fighters[1 - state.dance_owner]
	var body := get_body_rect(victim) if _can_be_hit(victim) else Rect2i()
	if not PetalDance.move(state, _stage, body):
		return
	var event := FightEvent.new(FightEvent.Type.PETALS, state.dance_owner)
	event.damage = state.dance_damage
	victim.health = maxi(victim.health - event.damage, 0)
	_interrupt(victim, PetalDance.STUN_STEPS)
	_push(victim, -victim.facing * PetalDance.PUSH_DISTANCE, PUSH_STEPS)
	events.append(event)


## They cannot be blocked and do not hurt who started them.
func _resolve_flames(state: FightState, events: Array[FightEvent]) -> void:
	FloorFlames.advance(state, _stage)
	if not state.flame_steps:
		return
	var victim := state.fighters[1 - state.flame_owner]
	if not _can_be_hit(victim) or not FloorFlames.reaches(state, _stage, victim):
		return
	state.flame_has_hit = true
	var event := FightEvent.new(FightEvent.Type.BURN, victim.index)
	event.damage = state.flame_damage
	victim.health = maxi(victim.health - event.damage, 0)
	_interrupt(victim, FloorFlames.STUN_STEPS)
	victim.velocity_y = -FloorFlames.LIFT
	events.append(event)


func _complete_pattern(state: FightState, hit: FightEvent) -> FightEvent:
	if hit.pattern.effect == SongPattern.Effect.BURST:
		return _burst(state, hit)
	var attacker := state.fighters[hit.fighter]
	if hit.pattern.effect == SongPattern.Effect.PETALS:
		_end_attack(attacker, FighterState.Status.DANCING)
		attacker.status_steps = PetalDance.END_STEPS
		PetalDance.start(state, hit.fighter, hit.pattern.bonus_damage)
	else:
		_end_attack(attacker, FighterState.Status.CASTING)
		attacker.status_steps = FloorFlames.CAST_STEPS
		FloorFlames.start(state, hit.fighter, _stage)
		state.flame_damage = hit.pattern.bonus_damage
	var event := FightEvent.new(FightEvent.Type.SONG_COMBO, hit.fighter)
	event.pattern = hit.pattern
	return event


## The stage throws the rival up. Its damage is not multiplied.
func _burst(state: FightState, hit: FightEvent) -> FightEvent:
	var victim := state.fighters[1 - hit.fighter]
	var event := FightEvent.new(FightEvent.Type.SONG_COMBO, hit.fighter)
	event.pattern = hit.pattern
	event.damage = hit.pattern.bonus_damage
	victim.health = maxi(victim.health - event.damage, 0)
	victim.status_steps = PatternTracker.BURST_STUN_STEPS
	victim.velocity_y = -PatternTracker.BURST_LIFT
	state.burst_steps = 1
	# The hit is pushing them: it comes out where they will be.
	state.burst_x = _clamp_to_arena(victim.x + victim.push_speed * victim.push_steps)
	state.burst_y = _stage.get_floor_y(state.burst_x, victim.y)
	return event


func _take_hay(state: FightState) -> void:
	if _stage.hay.is_empty():
		return
	state.hay_beats.resize(_stage.hay.size())
	for fighter in state.fighters:
		var pile := _stage.find_hay(fighter.x, fighter.y)
		if pile >= 0 and fighter.on_floor and not fighter.has_hay and not state.hay_beats[pile]:
			fighter.has_hay = true
			state.hay_beats[pile] = HAY_BEATS


## Only sounds with attacks on the beat. Its wave moves the rival away, without damage.
func _play_drum(state: FightState, events: Array[FightEvent]) -> void:
	for i in state.fighters.size():
		var fighter := state.fighters[i]
		if not Drum.can_sound(state, _stage) or not fighter.attack or not fighter.attack_on_time:
			continue
		var data := _get_attack(fighter)
		if not data.is_active(fighter.attack_step):
			continue
		if get_attack_rect(fighter, data).intersects(Drum.get_area(_stage)):
			Drum.sound(state, i)
			events.append(FightEvent.new(FightEvent.Type.DRUM, i))
	if not state.wave_steps:
		return
	var rival := state.fighters[1 - state.wave_owner]
	if Drum.advance_wave(state, _stage, get_body_rect(rival).get_center()):
		if _can_be_hit(rival):
			var side := signi(rival.x - Drum.get_area(_stage).get_center().x)
			_push(rival, (side if side else -rival.facing) * Drum.PUSH_DISTANCE, Drum.PUSH_STEPS)


## The lava cannot be blocked and throws them out of it.
func _burn_fighters(state: FightState, events: Array[FightEvent]) -> void:
	for i in _stage.lava_falls.size():
		if not LavaFalls.is_burning(state, i):
			continue
		var area := LavaFalls.get_area(_stage, i)
		for j in state.fighters.size():
			var fighter := state.fighters[j]
			if fighter.burn_steps or fighter.status == FighterState.Status.LAUNCHED:
				continue
			if not area.intersects(get_body_rect(fighter)):
				continue
			var event := FightEvent.new(FightEvent.Type.BURN, j)
			event.damage = LavaFalls.DAMAGE
			events.append(event)
			fighter.health = maxi(fighter.health - LavaFalls.DAMAGE, 0)
			fighter.burn_steps = LavaFalls.IMMUNE_STEPS
			_interrupt(fighter, LavaFalls.STUN_STEPS)
			if _specials[j]:
				SpecialMove.add_burn(fighter, _specials[j])
			var side := signi(fighter.x - area.get_center().x)
			_push(
				fighter,
				(side if side else -fighter.facing) * LavaFalls.PUSH_DISTANCE,
				LavaFalls.PUSH_STEPS
			)


func _interrupt(fighter: FighterState, steps: int) -> void:
	_end_attack(fighter, FighterState.Status.HIT)
	fighter.status_steps = steps
	fighter.combo = 0
	fighter.special_rest = 0
	fighter.charge_steps = 0
	fighter.drag_speed = 0


func _stun(attacker: FighterState, victim: FighterState, data: AttackData) -> void:
	_interrupt(victim, data.stun_steps)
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
	for fighter: FighterState in [a, b]:
		if fighter.status == FighterState.Status.KO:
			_fly_away(fighter)
	var are_solid := _is_solid(a) and _is_solid(b)

	# Horizontal: only matters if they are at the same height.
	var moves := [_get_move_x(a, commands[0]), _get_move_x(b, commands[1])]
	if are_solid and absi(a.y - b.y) < BODY_HEIGHT:
		moves = _keep_apart(a.x, b.x, moves, BODY_WIDTH)
	a.x += moves[0]
	b.x += moves[1]

	# Vertical: a fighter can land on the other one or hit it from below.
	var falls := [_get_move_y(a, commands[0]), _get_move_y(b, commands[1])]
	var free_falls := falls.duplicate()
	_hold_over_edge(a, b, falls, 1)
	_hold_over_edge(b, a, falls, 0)
	if are_solid and absi(a.x - b.x) < BODY_WIDTH:
		falls = _keep_apart(a.y, b.y, falls, BODY_HEIGHT)
	_finish_fall(a, falls[0], free_falls[0])
	_finish_fall(b, falls[1], free_falls[1])


## Nobody stops a fighter who flies away or who is under the ground.
func _is_solid(fighter: FighterState) -> bool:
	return fighter.status != FighterState.Status.KO and not Burrow.is_hidden(fighter)


## A held rival does not fall before the attacker also leaves the floor.
func _hold_over_edge(
	attacker: FighterState, victim: FighterState, falls: Array, index: int
) -> void:
	if victim.drag_speed and _is_held(victim) and victim.y <= attacker.y:
		falls[index] = mini(falls[index], attacker.y - victim.y)


## Crosses the floors and the walls until it cannot be seen.
func _fly_away(fighter: FighterState) -> void:
	if fighter.status_steps or is_out(fighter):
		return
	fighter.x += fighter.push_speed
	fighter.y += fighter.velocity_y
	fighter.velocity_y += KO_GRAVITY


func is_out(fighter: FighterState) -> bool:
	var right := _stage.width * UNITS_PER_PIXEL + KO_MARGIN
	var bottom := _stage.floor_y * UNITS_PER_PIXEL + KO_MARGIN
	return fighter.x < -KO_MARGIN or fighter.x > right or fighter.y > bottom


func _get_move_x(fighter: FighterState, command: FighterCommand) -> int:
	if fighter.status == FighterState.Status.KO:
		return 0
	var move := command.move * _get_speed(fighter)
	if fighter.drag_speed:
		move = fighter.drag_speed
	elif fighter.status == FighterState.Status.SPECIAL and _has_swipes(fighter.index):
		move = SpecialMove.get_speed(fighter, _specials[fighter.index])
	if fighter.push_steps:
		fighter.push_steps -= 1
		move += fighter.push_speed
	return _clamp_to_arena(fighter.x + move) - fighter.x


## Attacking on the floor is the same for all of them.
func _get_speed(fighter: FighterState) -> int:
	if fighter.status == FighterState.Status.ATTACKING and fighter.on_floor:
		return ATTACK_SPEED
	@warning_ignore("integer_division")
	return _get_usual_speed(fighter) * _speed_percents[fighter.index] / 100


## Without counting how fast its character is.
func _get_usual_speed(fighter: FighterState) -> int:
	match fighter.status:
		FighterState.Status.FREE:
			if fighter.on_floor and _stage.is_mud(fighter.x, fighter.y):
				return MUD_SPEED
			return RUN_SPEED if fighter.running else WALK_SPEED
		FighterState.Status.ATTACKING:
			return WALK_SPEED
	return 0


func _clamp_to_arena(x: int) -> int:
	@warning_ignore("integer_division")
	var margin := BODY_WIDTH / 2
	return clampi(x, margin, _stage.width * UNITS_PER_PIXEL - margin)


func _get_move_y(fighter: FighterState, command: FighterCommand) -> int:
	if fighter.status == FighterState.Status.KO:
		return 0
	if fighter.velocity_y < 0:
		return fighter.velocity_y
	# To go down, the floor that is being stepped on stops counting.
	var drops := command.drop and fighter.on_floor and fighter.status == FighterState.Status.FREE
	if fighter.on_floor and not drops:
		var step_y := _stage.get_step_y(fighter.x, fighter.y)
		if step_y < fighter.y:
			return step_y - fighter.y
	var feet := fighter.y + 1 if drops else fighter.y
	var closest := _stage.get_floor_y(fighter.x, feet)
	return mini(fighter.y + fighter.velocity_y, closest) - fighter.y


func _finish_fall(fighter: FighterState, fall: int, free_fall: int) -> void:
	if fighter.status == FighterState.Status.KO:
		return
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


## An attack keeps its direction until it ends. A ball is aimed until it is thrown.
func _can_turn(fighter: FighterState) -> bool:
	if fighter.charge_steps:
		return true
	var is_special := fighter.status == FighterState.Status.SPECIAL
	return not fighter.attack and not is_special and fighter.status != FighterState.Status.KO


func _face_each_other(a: FighterState, b: FighterState) -> void:
	if a.x == b.x:
		return
	if _can_turn(a):
		a.facing = signi(b.x - a.x)
	if _can_turn(b):
		b.facing = signi(a.x - b.x)

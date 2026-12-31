class_name FightSimulation
extends RefCounted
## Rules of the fight. The same commands always produce the same result.
##
## Only uses integers: distances in hundredths of a pixel and times in steps. It must not
## use nodes, physics, audio, input nor the clock of the computer.

## In a musical fight only the hits on the beat are strong. In a free one the beat changes nothing.
enum Mode { MUSICAL, FREE }

const STEPS_PER_SECOND := 60
const UNITS_PER_PIXEL := 100

const BODY_WIDTH := 110 * UNITS_PER_PIXEL
## Up to the head, without the ears: whoever lands on it does not float.
const BODY_HEIGHT := 180 * UNITS_PER_PIXEL
## How far from the edge of a floor it can still stand.
const FEET_MARGIN := 25 * UNITS_PER_PIXEL

## Difference of height between two floors that is climbed by walking.
const STEP_HEIGHT := 40 * UNITS_PER_PIXEL
## The most that the main floor can go down in a step without leaving it.
const SLOPE_HEIGHT := 25 * UNITS_PER_PIXEL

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

## It can only change between fights. In a game online, both computers must have the same one.
var mode := Mode.MUSICAL

## One for each fighter: the difficulty only changes the one of the player.
var _judges: Array[BeatJudge]
## The next ones also have one for each fighter.
var _attacks: Array[Array]
var _air_attacks: Array[Array] = [[] as Array[AttackData], [] as Array[AttackData]]
var _combos: Array[Array] = [[] as Array[ComboData], [] as Array[ComboData]]
var _rules: MatchRules
var _stage: StageData
var _specials: Array[SpecialData]
var _block_delays: Array[int] = [0, 0]
var _can_burrow: Array[bool] = [false, false]
var _can_fly: Array[bool] = [false, false]
var _can_swim: Array[bool] = [false, false]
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
		_can_fly[i] = characters[i].can_fly
		_can_swim[i] = characters[i].can_swim
		_speed_percents[i] = characters[i].speed_percent
		if characters[i].attacks:
			_attacks[i] = characters[i].attacks
			_air_attacks[i] = characters[i].air_attacks
			_combos[i] = characters[i].combos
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
		fighter.y = stage.get_bed_y(fighter.x)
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
	HitEffects.end_attack(fighter, FighterState.Status.KO)
	fighter.status_steps = KO_STOP_STEPS
	fighter.on_floor = false
	fighter.push_speed = side * KO_SPEED
	fighter.push_steps = 0
	fighter.drag_speed = 0
	fighter.charge_steps = 0
	fighter.velocity_y = -KO_JUMP_SPEED


static func get_attack_rect(fighter: FighterState, data: AttackData) -> Rect2i:
	var reach := data.get_reach(fighter.attack_step)
	return get_hit_rect(fighter, reach, data.height, data.altitude)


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
	var clash_commands := commands
	var is_clashing := state.clash.is_active
	if not fighting or is_clashing:
		commands = [FighterCommand.new(), FighterCommand.new()]
	if state.burst_steps:
		state.burst_steps = (state.burst_steps + 1) % (PatternTracker.BURST_STEPS + 1)
	for i in state.spring_steps.size():
		state.spring_steps[i] = maxi(state.spring_steps[i] - 1, 0)
	for i in state.fighters.size():
		_update_timers(state.fighters[i])
		if commands[i].attack:
			events.append(_press_attack(i, state.fighters[i], commands[i]))
		if is_clashing and clash_commands[i].attack:
			_press_clash(state, state.fighters[i], clash_commands[i], events)
		_command_special(state, state.fighters[i], commands[i])
		_command_burrow(state, state.fighters[i], commands[i])
		_apply_command(state.fighters[i], commands[i])
		_advance_finisher(state, state.fighters[i])
		_use_spring(state, state.fighters[i])
	_move(state.fighters[0], state.fighters[1], commands)
	for fighter in state.fighters:
		AirFight.land(fighter, get_attack(fighter))
	_face_each_other(state.fighters[0], state.fighters[1])
	if not fighting:
		_stop_specials(state)
	if fighting:
		var is_new_beat := beat != state.beat
		if is_new_beat:
			SongEffects.advance_beat(state, _stage, events)
			state.drum_beats = maxi(state.drum_beats - 1, 0)
			for fighter in state.fighters:
				fighter.burrow_beats = maxi(fighter.burrow_beats - 1, 0)
			for i in state.hay_beats.size():
				state.hay_beats[i] = maxi(state.hay_beats[i] - 1, 0)
		LavaFalls.advance_beat(state, _stage.lava_falls.size(), beat)
		if is_clashing:
			var is_musical := mode == Mode.MUSICAL
			events.append_array(Clash.advance(state, clash_commands, is_musical, is_new_beat))
		else:
			Clash.rest(state, is_new_beat)
			_resolve_contacts(state, events)
	for i in state.fighters.size():
		if _get_fans(state.fighters[i]):
			FanMove.resolve(state.fighters, i, _get_fans(state.fighters[i]), _stage, events)
	for i in state.fighters.size():
		if _get_wind(state.fighters[i]):
			WindMove.resolve(state, i, _get_wind(state.fighters[i]), _stage, events)
		if _get_water(state.fighters[i]):
			WaterMove.resolve(state, i, _get_water(state.fighters[i]), _stage, events)
	events.append_array(_rules.advance(state))
	return events


func _resolve_contacts(state: FightState, events: Array[FightEvent]) -> void:
	_take_hay(state)
	_play_drum(state, events)
	_resolve_attacks(state, events)
	_resolve_specials(state.fighters, events)
	for i in state.fighters.size():
		FireballMove.resolve(state.fighters, i, _get_fireball(state.fighters[i]), _stage, events)
	SongEffects.resolve(state, _stage, events)
	_burn_fighters(state, events)
	Burning.advance(state.fighters, events)
	if Clash.try_start(state):
		events.append(FightEvent.new(FightEvent.Type.CLASH_START, FightState.NOBODY))


func _press_clash(
	state: FightState, fighter: FighterState, command: FighterCommand, events: Array[FightEvent]
) -> void:
	events.append(_press_attack(fighter.index, fighter, command))
	if command.attack > _attacks[fighter.index].size():
		return
	var data := _attacks[fighter.index][command.attack - 1] as AttackData
	var hit := FightEvent.new(FightEvent.Type.CLASH_HIT, fighter.index)
	hit.attack = command.attack
	hit.is_weak = not fighter.buffered_on_time
	Clash.press(state, fighter, data.damage, fighter.buffered_on_time)
	events.append(hit)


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
		FighterState.Status.HIT, FighterState.Status.LAUNCHED, FighterState.Status.STUNNED:
			if fighter.status_steps:
				fighter.status_steps -= 1
			else:
				fighter.status = FighterState.Status.FREE
		FighterState.Status.CASTING, FighterState.Status.DANCING:
			_advance_wait(fighter)
		FighterState.Status.EMERGING, FighterState.Status.DIVING:
			_advance_wait(fighter)
		FighterState.Status.ATTACKING:
			if get_attack(fighter).is_finished(fighter.attack_step):
				HitEffects.end_attack(fighter, FighterState.Status.FREE)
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


## There are no combos of the song in a free fight.
func _get_patterns(index: int) -> Array[SongPattern]:
	if mode == Mode.FREE:
		return []
	return _patterns[index]


## Returns the data of what a fighter is doing, or null.
func get_attack(fighter: FighterState) -> AttackData:
	if not fighter.attack:
		return null
	if fighter.finisher:
		return _get_finisher(fighter)
	var in_air := _air_attacks[fighter.index]
	var attacks := in_air if fighter.attack_in_air and in_air else _attacks[fighter.index]
	return attacks[fighter.attack - 1]


## Returns the combo whose last hit is being done, or null.
func _get_finisher(fighter: FighterState) -> ComboData:
	return _combos[fighter.index][fighter.finisher - 1] if fighter.finisher else null


func _advance_finisher(state: FightState, fighter: FighterState) -> void:
	var combo := _get_finisher(fighter)
	if combo:
		FixedCombos.advance(fighter, state.fighters[1 - fighter.index], combo, _stage)


## Returns null if its special move is not a ball.
func _get_fireball(fighter: FighterState) -> FireballData:
	return _specials[fighter.index] as FireballData


## Returns null if its special move is not throwing fans.
func _get_fans(fighter: FighterState) -> FanData:
	return _specials[fighter.index] as FanData


## Returns null if its special move is not the wind.
func _get_wind(fighter: FighterState) -> WindData:
	return _specials[fighter.index] as WindData


## Returns null if its special move is not the water.
func _get_water(fighter: FighterState) -> WaterData:
	return _specials[fighter.index] as WaterData


## The end is the same in all of them.
func _advance_special(fighter: FighterState) -> void:
	if fighter.special_rest or _has_swipes(fighter.index):
		SpecialMove.advance(fighter, _specials[fighter.index])


func _update_combo(fighter: FighterState) -> void:
	if not fighter.combo:
		fighter.pattern_hits.clear()
		fighter.combo_keys.clear()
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
	var on_half := PatternTracker.expects(fighter, half_beat, _get_patterns(index))
	on_half = on_half and posmod(half_beat, 2) == 1
	if not on_half:
		half_beat = judge.get_beat(command.attack_song_ms) * 2
	event.timing = judge.judge(command.attack_song_ms, on_half)
	event.offset_ms = judge.get_offset_ms(command.attack_song_ms, on_half)
	if command.attack <= _attacks[index].size():
		# Only the first attack of each beat can be on it, or pressing without stopping would be.
		if half_beat == fighter.pressed_half_beat and event.timing == BeatJudge.Timing.ON_TIME:
			event.timing = BeatJudge.Timing.LATE
		fighter.pressed_half_beat = half_beat
		fighter.buffered_attack = command.attack
		fighter.buffered_on_time = mode == Mode.FREE or event.timing == BeatJudge.Timing.ON_TIME
		fighter.buffered_half_beat = half_beat
		fighter.buffer_steps = BUFFER_STEPS
	return event


func _command_special(state: FightState, fighter: FighterState, command: FighterCommand) -> void:
	var wind := _get_wind(fighter)
	if wind:
		if fighter.on_floor and _can_attack(fighter):
			if WindMove.can_start(fighter, command.special, wind):
				WindMove.start(fighter, command.special)
		WindMove.advance(fighter, state.fighters[1 - fighter.index], wind, _stage)
		return
	var water := _get_water(fighter)
	if water:
		if fighter.on_floor and _can_attack(fighter):
			if WaterMove.can_start(fighter, command.special, water):
				WaterMove.start(fighter, command.special)
		WaterMove.advance(fighter, water, _stage)
		return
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
			Burrow.emerge(fighter, rival, _stage)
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
	if fighter.status == FighterState.Status.LIFTED:
		WindMove.hold(fighter)
		return
	fighter.is_in_water = Swim.is_in(fighter, _stage)
	if fighter.is_in_water:
		Swim.advance(fighter, command, _stage, _can_swim[fighter.index])
	else:
		fighter.velocity_y += FixedCombos.get_gravity(fighter, _get_finisher(fighter))
	fighter.guard_wait = fighter.guard_wait + 1 if command.block else 0
	if fighter.status == FighterState.Status.BLOCKING and not command.block:
		fighter.status = FighterState.Status.FREE
	if fighter.status == FighterState.Status.FREE and fighter.on_floor:
		if command.block and not fighter.guard_lock_steps:
			if fighter.guard_wait >= _block_delays[fighter.index]:
				fighter.status = FighterState.Status.BLOCKING
		elif command.jump and not fighter.is_in_water:
			fighter.velocity_y = -JUMP_SPEED
	if command.jump and AirFight.can_jump(fighter, _get_finisher(fighter)):
		AirFight.jump(fighter)
	elif _can_fly[fighter.index] and not fighter.is_in_water:
		Flight.advance(fighter, command, _stage)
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
	if _can_fly[fighter.index] and not Flight.can_attack(fighter):
		return false
	if fighter.status == FighterState.Status.ATTACKING:
		# Without the beat to limit them, the hits in a row would never let the rival go.
		if mode == Mode.FREE or not fighter.attack_on_time:
			return false
		return FixedCombos.can_chain(fighter, _get_finisher(fighter))
	return fighter.status == FighterState.Status.FREE


func _start_attack(fighter: FighterState) -> void:
	fighter.status = FighterState.Status.ATTACKING
	fighter.attack = fighter.buffered_attack
	fighter.attack_in_air = not fighter.on_floor or fighter.velocity_y < 0
	fighter.finisher = 0
	if _can_finish_combo(fighter):
		fighter.finisher = FixedCombos.find(fighter, fighter.attack, _combos[fighter.index])
	fighter.attack_step = 1
	fighter.attack_on_time = fighter.buffered_on_time
	fighter.attack_half_beat = fighter.buffered_half_beat
	fighter.attack_contact = FighterState.Contact.NONE
	fighter.buffer_steps = 0
	fighter.combo = ComboTracker.after_start(fighter.combo, fighter.attack_on_time)


## The combos of the song come first.
func _can_finish_combo(fighter: FighterState) -> bool:
	if not fighter.buffered_on_time or fighter.attack_in_air or fighter.is_in_water:
		return false
	var patterns := _get_patterns(fighter.index)
	return not PatternTracker.is_near_the_end(fighter, fighter.buffered_half_beat, patterns)


## Finds every contact before applying any, so that both fighters can hit each other.
func _resolve_attacks(state: FightState, events: Array[FightEvent]) -> void:
	var fighters := state.fighters
	var hits: Array[FightEvent] = []
	# As they were when they connected, because being hit at once ends their attacks.
	var moves: Array[FighterState] = []
	for i in fighters.size():
		var attacker := fighters[i]
		var victim := fighters[1 - i]
		if not attacker.attack or attacker.attack_contact != FighterState.Contact.NONE:
			continue
		var data := get_attack(attacker)
		if _reaches(attacker, victim, data):
			hits.append(_connect_attack(i, attacker, victim, data))
			moves.append(attacker.copy())
		elif data.is_last_active(attacker.attack_step):
			attacker.combo = 0

	var traded: Array[bool] = []
	for hit in hits:
		if hit.type == FightEvent.Type.HIT and not hit.is_weak:
			traded.append(_is_trade(fighters[hit.fighter], fighters[1 - hit.fighter]))
	Clash.add_hits(state, traded)

	for i in hits.size():
		var hit := hits[i]
		var attacker := fighters[hit.fighter]
		var victim := fighters[1 - hit.fighter]
		var data := get_attack(moves[i])
		events.append(hit)
		if hit.type == FightEvent.Type.HAY:
			victim.has_hay = false
			continue
		victim.health = maxi(victim.health - hit.damage, 0)
		if hit.is_weak:
			continue
		if hit.type == FightEvent.Type.HIT:
			_stun(moves[i], victim, data)
			if hit.pattern:
				events.append(SongEffects.complete(state, hit, _stage))
			elif moves[i].finisher:
				var combo := data as ComboData
				events.append(FixedCombos.complete(attacker, victim, moves[i], combo, _stage))
			else:
				AirFight.bounce(attacker, victim, data)
		elif _wear_guard(attacker, victim, data):
			events.append(FightEvent.new(FightEvent.Type.GUARD_BREAK, hit.fighter))


## Returns whether the one who receives a hit had also attacked almost at once and close enough.
func _is_trade(attacker: FighterState, victim: FighterState) -> bool:
	if not victim.attack or not victim.attack_on_time:
		return false
	if absi(attacker.attack_step - victim.attack_step) > Clash.TRADE_GAP:
		return false
	return get_attack_rect(victim, get_attack(victim)).intersects(get_body_rect(attacker))


func _reaches(attacker: FighterState, victim: FighterState, data: AttackData) -> bool:
	if not data.is_active(attacker.attack_step):
		return false
	if not can_be_hit(victim):
		return false
	return get_attack_rect(attacker, data).intersects(get_body_rect(victim))


static func can_be_hit(fighter: FighterState) -> bool:
	if fighter.status in [FighterState.Status.LAUNCHED, FighterState.Status.DANCING]:
		return false
	return not Burrow.is_hidden(fighter) and not SkyHunt.is_hunting(fighter)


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
	if blocked:
		attacker.combo_keys.clear()
	elif attacker.attack_on_time:
		FixedCombos.add_hit(attacker)
		hit.pattern = PatternTracker.add_hit(attacker, _get_patterns(index))
		if _specials[index] and mode == Mode.FREE:
			SpecialMove.add_free_hit(attacker, _specials[index])
		elif _specials[index]:
			SpecialMove.add_hit(attacker, _specials[index])
	hit.attack = attacker.attack
	hit.is_weak = not attacker.attack_on_time
	var combo := attacker.combo if mode == Mode.MUSICAL else 0
	hit.damage = DamageCalculator.get_damage(data.damage, combo, blocked, hit.is_weak)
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
			HitEffects.interrupt(victim, SpecialMove.HOLD_STEPS)
			victim.push_steps = 0
	for i in fighters.size():
		if _has_swipes(i):
			_drag(fighters[i], fighters[1 - i], _swipe_reaches(fighters, i))


func _has_swipes(index: int) -> bool:
	return _specials[index] and _specials[index].has_swipes()


func _swipe_reaches(fighters: Array[FighterState], index: int) -> bool:
	var victim := fighters[1 - index]
	if not can_be_hit(victim):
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
		HitEffects.push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL, PUSH_STEPS)


func _is_held(fighter: FighterState) -> bool:
	return fighter.status == FighterState.Status.HIT


## A step of the floor is not a hole.
func _is_over_a_hole(fighter: FighterState) -> bool:
	if fighter.on_floor:
		return false
	return _stage.get_floor_y(fighter.x, fighter.y) - fighter.y > STEP_HEIGHT


## What is left of the bar is kept for the next round.
func _stop_specials(state: FightState) -> void:
	SongEffects.stop(state, _stage)
	for fighter in state.fighters:
		fighter.drag_speed = 0
		fighter.fire_steps = 0
		fighter.ball_speed = 0
		WindMove.calm(fighter.wind)
		WaterMove.calm(fighter.water)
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
		elif _get_wind(fighter):
			WindMove.stop(fighter, _get_wind(fighter))
		elif _get_water(fighter):
			WaterMove.stop(fighter, _get_water(fighter))
		else:
			SpecialMove.stop(fighter, _specials[fighter.index])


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
		var data := get_attack(fighter)
		if not data.is_active(fighter.attack_step):
			continue
		if get_attack_rect(fighter, data).intersects(Drum.get_area(_stage)):
			Drum.sound(state, i)
			events.append(FightEvent.new(FightEvent.Type.DRUM, i))
	if not state.wave_steps:
		return
	var rival := state.fighters[1 - state.wave_owner]
	if Drum.advance_wave(state, _stage, get_body_rect(rival).get_center()):
		if can_be_hit(rival):
			var side := signi(rival.x - Drum.get_area(_stage).get_center().x)
			HitEffects.push(
				rival, (side if side else -rival.facing) * Drum.PUSH_DISTANCE, Drum.PUSH_STEPS
			)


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
			HitEffects.interrupt(fighter, LavaFalls.STUN_STEPS)
			if _specials[j]:
				SpecialMove.add_burn(fighter, _specials[j])
			var side := signi(fighter.x - area.get_center().x)
			HitEffects.push(
				fighter,
				(side if side else -fighter.facing) * LavaFalls.PUSH_DISTANCE,
				LavaFalls.PUSH_STEPS
			)


func _stun(attacker: FighterState, victim: FighterState, data: AttackData) -> void:
	HitEffects.interrupt(victim, data.stun_steps)
	HitEffects.push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL, PUSH_STEPS)


## Counts a blocked hit. Returns whether it broke the guard.
func _wear_guard(attacker: FighterState, victim: FighterState, data: AttackData) -> bool:
	victim.guard_hits += 1
	victim.guard_memory_steps = GUARD_MEMORY_STEPS
	if victim.guard_hits < GUARD_HITS:
		@warning_ignore("integer_division")
		HitEffects.push(victim, attacker.facing * data.knockback * UNITS_PER_PIXEL / 2, PUSH_STEPS)
		return false

	victim.guard_hits = 0
	victim.guard_lock_steps = LAUNCH_STEPS + GUARD_LOCK_STEPS
	victim.status = FighterState.Status.LAUNCHED
	victim.status_steps = LAUNCH_STEPS
	victim.velocity_y = -LAUNCH_JUMP_SPEED
	# The wall may leave no room: the attacker moves back what is missing.
	var room := absi(_stage.clamp_x(victim.x + attacker.facing * LAUNCH_DISTANCE) - victim.x)
	HitEffects.push(victim, attacker.facing * room, LAUNCH_STEPS)
	HitEffects.push(attacker, -attacker.facing * (LAUNCH_DISTANCE - room), LAUNCH_STEPS)
	return true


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


## Nobody stops a fighter who flies away or who is under the ground or in the sky.
func _is_solid(fighter: FighterState) -> bool:
	var is_away := Burrow.is_hidden(fighter) or SkyHunt.is_hunting(fighter)
	var combo := _get_finisher(fighter)
	is_away = is_away or (combo != null and FixedCombos.is_over(fighter, combo))
	return fighter.status != FighterState.Status.KO and not is_away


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
	return _stage.clamp_x(fighter.x + move) - fighter.x


## Attacking on the floor is the same for all of them.
func _get_speed(fighter: FighterState) -> int:
	if fighter.finisher:
		return 0
	if fighter.status == FighterState.Status.ATTACKING and fighter.on_floor:
		return ATTACK_SPEED
	@warning_ignore("integer_division")
	return _get_usual_speed(fighter) * _speed_percents[fighter.index] / 100


## Without counting how fast its character is.
func _get_usual_speed(fighter: FighterState) -> int:
	var is_free := fighter.status in [FighterState.Status.FREE, FighterState.Status.ATTACKING]
	if is_free and fighter.is_in_water:
		return Swim.SWIMMER_SPEED if _can_swim[fighter.index] else Swim.SPEED
	match fighter.status:
		FighterState.Status.FREE:
			if fighter.on_floor and _stage.is_mud(fighter.x, fighter.y):
				return MUD_SPEED
			return RUN_SPEED if fighter.running else WALK_SPEED
		FighterState.Status.ATTACKING:
			return WALK_SPEED
	return 0


func _get_move_y(fighter: FighterState, command: FighterCommand) -> int:
	if fighter.status == FighterState.Status.KO:
		return 0
	var bed_y := _stage.get_bed_y(fighter.x)
	if fighter.velocity_y < 0:
		# The floor can go up faster than it.
		return mini(fighter.velocity_y, bed_y - fighter.y)
	# To go down, the floor that is being stepped on stops counting.
	var drops := command.drop and fighter.on_floor and fighter.status == FighterState.Status.FREE
	if fighter.on_floor and not drops:
		var step_y := _stage.get_step_y(fighter.x, fighter.y)
		if step_y < fighter.y:
			return step_y - fighter.y
		# It does not leave the floor where it goes down.
		var is_near := bed_y > fighter.y and bed_y - fighter.y <= SLOPE_HEIGHT
		if is_near and _stage.get_floor_y(fighter.x, fighter.y) == bed_y:
			return bed_y - fighter.y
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

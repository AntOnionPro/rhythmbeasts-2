class_name Clash
extends RefCounted
## Rules of the clash: both fighters hit without stopping and the damage grows until one of them
## fails, or until its music ends.

## Beats of its music, a whole number of them.
const BEATS := 16
## Beats to get ready, in which nobody can fail.
const LEAD_BEATS := 2
## Hits in a row in which both have to attack at once.
const TRADES := 2
## Steps between the two attacks of a trade, and steps to forget a trade.
const TRADE_GAP := 8
const TRADE_MEMORY := 90
## Beats without another clash.
const REST_BEATS := 48
const MAX_DAMAGE := 120
## Each hit adds this part of its damage.
const DAMAGE_DIVISOR := 3
## Without the beat to follow, steps that a fighter can be without hitting.
@warning_ignore("integer_division") const IDLE_STEPS := FightSimulation.STEPS_PER_SECOND / 2
## Steps after a beat in which a hit is already for the next one.
const NEXT_BEAT_STEPS := 8
## Steps after a beat to look for the hit of the one before. The calibration can delay it.
const CHECK_STEPS := 2
const LAUNCH_DISTANCE := 900 * FightSimulation.UNITS_PER_PIXEL
const LAUNCH_STEPS := 36
@warning_ignore("integer_division")
const LAUNCH_JUMP_SPEED := FightSimulation.GRAVITY * LAUNCH_STEPS / 2


## Counts the strong hits of a step. A hit is a trade if the rival was also about to connect:
## [param traded] says it for each one.
static func add_hits(state: FightState, traded: Array[bool]) -> void:
	var clash := state.clash
	if not traded:
		return
	clash.trades = clash.trades + 1 if traded.has(true) else 0
	clash.trade_steps = TRADE_MEMORY


## Returns whether it has started.
static func try_start(state: FightState) -> bool:
	var clash := state.clash
	if clash.trades < TRADES or clash.rest_beats or not _can_start(state):
		return false
	state.clash = ClashState.new()
	state.clash.is_active = true
	for fighter in state.fighters:
		HitEffects.interrupt(fighter, 0)
		fighter.status = FighterState.Status.FREE
		fighter.buffer_steps = 0
		fighter.push_steps = 0
		fighter.pattern_hits.clear()
	return true


## Forgets the old trades and counts the rest. [param is_new_beat] is whether one starts now.
static func rest(state: FightState, is_new_beat: bool) -> void:
	var clash := state.clash
	clash.trade_steps = maxi(clash.trade_steps - 1, 0)
	if not clash.trade_steps:
		clash.trades = 0
	if is_new_beat:
		clash.rest_beats = maxi(clash.rest_beats - 1, 0)


## Hits at once, even in the middle of another attack. [param damage] is the one of the attack
## and [param on_time] is whether it is right, always in a free fight.
static func press(state: FightState, fighter: FighterState, damage: int, on_time: bool) -> void:
	var clash := state.clash
	var index := fighter.index
	fighter.status = FighterState.Status.ATTACKING
	fighter.attack = fighter.buffered_attack
	fighter.attack_step = 1
	fighter.attack_on_time = on_time
	fighter.attack_contact = FighterState.Contact.HIT
	fighter.buffer_steps = 0
	clash.idle_steps[index] = 0
	if not on_time:
		clash.has_failed[index] = clash.beats > LEAD_BEATS
		return
	var beat := clash.beats + (1 if state.beat_steps >= NEXT_BEAT_STEPS else 0)
	if beat > LEAD_BEATS:
		clash.hits[index] += 1
	@warning_ignore("integer_division")
	clash.damage = mini(clash.damage + damage / DAMAGE_DIVISOR, MAX_DAMAGE)


## Must be called after the beat of the state has been updated.
static func advance(
	state: FightState, commands: Array[FighterCommand], is_musical: bool, is_new_beat: bool
) -> Array[FightEvent]:
	var clash := state.clash
	if is_new_beat:
		clash.beats += 1
	for i in state.fighters.size():
		clash.idle_steps[i] = clash.idle_steps[i] + 1 if clash.beats >= LEAD_BEATS else 0
		if commands[i].block and clash.beats > LEAD_BEATS:
			clash.has_failed[i] = true
		if not is_musical and clash.idle_steps[i] > IDLE_STEPS:
			clash.has_failed[i] = true
	var is_checked := state.beat_steps == CHECK_STEPS
	if is_musical and is_checked:
		for i in state.fighters.size():
			if clash.hits[i] < clash.beats - 1 - LEAD_BEATS:
				clash.has_failed[i] = true
	if clash.has_failed.has(true) or (is_checked and clash.beats > BEATS):
		return [_finish(state)]
	return []


## If both or nobody failed, each one takes half.
static func _finish(state: FightState) -> FightEvent:
	var clash := state.clash
	var event := FightEvent.new(FightEvent.Type.CLASH_END, FightState.NOBODY)
	event.damage = clash.damage
	if clash.has_failed[0] == clash.has_failed[1]:
		@warning_ignore("integer_division")
		event.damage = clash.damage / 2
	else:
		event.fighter = clash.has_failed.find(false)
	for fighter in state.fighters:
		if fighter.index != event.fighter:
			fighter.health = maxi(fighter.health - event.damage, 0)
			_launch(fighter, state.fighters[1 - fighter.index])
	state.clash = ClashState.new()
	state.clash.rest_beats = REST_BEATS
	return event


static func _launch(fighter: FighterState, rival: FighterState) -> void:
	var side := signi(fighter.x - rival.x)
	HitEffects.interrupt(fighter, 0)
	fighter.status = FighterState.Status.LAUNCHED
	fighter.status_steps = LAUNCH_STEPS
	fighter.velocity_y = -LAUNCH_JUMP_SPEED
	HitEffects.push(fighter, (side if side else -fighter.facing) * LAUNCH_DISTANCE, LAUNCH_STEPS)


## Nothing else can be happening, like a dance or something in the air.
static func _can_start(state: FightState) -> bool:
	var is_busy := state.dance_beats or state.hunt_beats or state.flame_steps
	if state.phase != FightState.Phase.FIGHT or state.beat == FightState.NO_BEAT or is_busy:
		return false
	return state.fighters.all(_is_ready)


static func _is_ready(fighter: FighterState) -> bool:
	var is_throwing := fighter.ball_speed or fighter.wind.whirl_steps or fighter.wind.gust_speed
	for fan in fighter.fans:
		is_throwing = is_throwing or fan.status == FanState.Status.FLYING
	var statuses: Array[FighterState.Status] = [
		FighterState.Status.FREE, FighterState.Status.ATTACKING, FighterState.Status.HIT
	]
	return (
		fighter.health > 0 and fighter.on_floor and fighter.status in statuses and not is_throwing
	)

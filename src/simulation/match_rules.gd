class_name MatchRules
extends RefCounted
## Rounds, time and victory.

const ROUND_STEPS := 120 * FightSimulation.STEPS_PER_SECOND
const ROUND_END_STEPS := 150
const ROUNDS_TO_WIN := 2
## How much the bar fills by itself in each step of the training.
const TRAINING_METER := 20

var _intro_steps: int
var _stage: StageData


func _init(intro_steps: int, stage := StageData.new()) -> void:
	_intro_steps = intro_steps
	_stage = stage


## Returns a state ready for the first round.
func create_match() -> FightState:
	var state := FightSimulation.create_state(_stage)
	_start_round(state)
	return state


## Must be called after the fighters have been updated in this step.
func advance(state: FightState) -> Array[FightEvent]:
	if state.phase == FightState.Phase.TRAINING:
		for fighter in state.fighters:
			if not fighter.health:
				fighter.health = FighterState.MAX_HEALTH
			if fighter.status != FighterState.Status.SPECIAL:
				fighter.meter = mini(fighter.meter + TRAINING_METER, SpecialMove.FULL)
		return []

	if state.clash.is_active:
		# The time waits.
		return []
	state.phase_steps = maxi(state.phase_steps - 1, 0)
	match state.phase:
		FightState.Phase.INTRO:
			if not state.phase_steps:
				state.phase = FightState.Phase.FIGHT
				state.phase_steps = ROUND_STEPS
		FightState.Phase.FIGHT:
			if _is_round_over(state):
				return _end_round(state)
		FightState.Phase.ROUND_END:
			if not state.phase_steps:
				return _continue_match(state)
	return []


static func has_winner(state: FightState) -> bool:
	return state.fighters.any(
		func(fighter: FighterState) -> bool: return fighter.rounds_won == ROUNDS_TO_WIN
	)


func _is_round_over(state: FightState) -> bool:
	return (
		not state.phase_steps
		or state.fighters.any(func(fighter: FighterState) -> bool: return not fighter.health)
	)


func _end_round(state: FightState) -> Array[FightEvent]:
	state.phase = FightState.Phase.ROUND_END
	state.phase_steps = ROUND_END_STEPS
	var difference := state.fighters[0].health - state.fighters[1].health
	state.round_winner = FightState.NOBODY
	if difference:
		state.round_winner = 0 if difference > 0 else 1
		state.fighters[state.round_winner].rounds_won += 1
	var events: Array[FightEvent] = []
	for i in state.fighters.size():
		if not state.fighters[i].health:
			FightSimulation.knock_out(state.fighters[i])
			events.append(FightEvent.new(FightEvent.Type.KNOCKOUT, i))
	return events


func _continue_match(state: FightState) -> Array[FightEvent]:
	for fighter in state.fighters:
		if fighter.rounds_won == ROUNDS_TO_WIN:
			state.phase = FightState.Phase.MATCH_END
			return [FightEvent.new(FightEvent.Type.MATCH_END, state.round_winner)]
	# A draw is repeated.
	if state.round_winner != FightState.NOBODY:
		state.round_number += 1
	_start_round(state)
	return [FightEvent.new(FightEvent.Type.ROUND_START, FightState.NOBODY)]


func _start_round(state: FightState) -> void:
	var fighters := FightSimulation.create_state(_stage).fighters
	for i in fighters.size():
		fighters[i].rounds_won = state.fighters[i].rounds_won
		fighters[i].meter = state.fighters[i].meter
		fighters[i].hot_meter = state.fighters[i].hot_meter
	state.fighters = fighters
	state.phase = FightState.Phase.INTRO
	state.phase_steps = _intro_steps
	state.round_winner = FightState.NOBODY
	# The lava waits again.
	state.beat = FightState.NO_BEAT
	state.fall_beats.clear()
	state.drum_beats = 0
	state.wave_steps = 0
	state.spring_steps.clear()
	state.hay_beats.clear()
	state.burst_steps = 0
	state.clash = ClashState.new()
	FloorFlames.stop(state)
	PetalDance.stop(state)
	AcidStorm.stop(state)

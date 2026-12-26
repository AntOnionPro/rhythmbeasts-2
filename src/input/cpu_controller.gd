class_name CpuController
extends Node
## Plays like a person: chooses what to do on each beat and presses buttons, sometimes
## off the beat. It does not see what the rival has pressed.

enum Plan { WAIT, ATTACK, BLOCK, RETREAT, JUMP }

const RUN_GAP := 400 * FightSimulation.UNITS_PER_PIXEL
const HEAVY_ATTACK_CHANCE := 0.4
const JUMP_CHANCE := 0.15
const RETREAT_CHANCE := 0.4
## Beats around the target one in which it keeps blocking.
const BLOCK_BEFORE := 0.25
const BLOCK_AFTER := 0.4
## It never misses the beat by more than this, or it would hit on the next one.
const MAX_ERROR_BEATS := 0.45

@export var conductor: Conductor
@export var data: CpuData
@export var attacks: Array[AttackData] = []
## Which fighter of the state it controls.
@export var fighter_index := 1

var random := RandomNumberGenerator.new()

var _plan := Plan.WAIT
var _target_beat := 0
var _press_beat := 0.0
var _attack := 1


func take_command(state: FightState) -> FighterCommand:
	var me := state.fighters[fighter_index]
	var rival := state.fighters[1 - fighter_index]
	var beat := conductor.get_beat_position()
	# Halfway between two beats it chooses what to do on the next one.
	if roundi(beat) != _target_beat:
		_target_beat = roundi(beat)
		_choose_plan(me)

	var command := FighterCommand.new()
	command.move = _get_move(me, rival)
	match _plan:
		Plan.ATTACK:
			if beat >= _press_beat:
				_plan = Plan.WAIT
				_press_attack(command, me, rival)
		Plan.BLOCK:
			var from_target := beat - _target_beat
			command.block = from_target > -BLOCK_BEFORE and from_target < BLOCK_AFTER
		Plan.JUMP:
			_plan = Plan.WAIT
			command.jump = true
	return command


func _choose_plan(me: FighterState) -> void:
	var attacks_now := random.randf() < data.aggression
	var blocks_now := random.randf() < data.defense and not me.guard_lock_steps
	# After being hit, defending comes first.
	if blocks_now and (me.status == FighterState.Status.HIT or not attacks_now):
		_plan = Plan.BLOCK
	elif attacks_now:
		_plan = Plan.ATTACK
		_attack = 2 if random.randf() < HEAVY_ATTACK_CHANCE else 1
		var error := random.randfn(0.0, data.timing_error_ms / 1000.0)
		error /= BeatClock.seconds_per_beat(conductor.bpm)
		_press_beat = _target_beat + clampf(error, -MAX_ERROR_BEATS, MAX_ERROR_BEATS)
	elif random.randf() < RETREAT_CHANCE:
		_plan = Plan.RETREAT
	elif random.randf() < JUMP_CHANCE:
		_plan = Plan.JUMP
	else:
		_plan = Plan.WAIT


func _press_attack(command: FighterCommand, me: FighterState, rival: FighterState) -> void:
	var reach := attacks[_attack - 1].reach * FightSimulation.UNITS_PER_PIXEL
	if _get_gap(me, rival) > reach:
		return
	command.attack = _attack
	command.attack_song_ms = roundi(conductor.get_song_position() * 1000.0)


func _get_move(me: FighterState, rival: FighterState) -> int:
	var side := signi(rival.x - me.x)
	if _plan == Plan.RETREAT:
		return -side
	var gap := _get_gap(me, rival)
	@warning_ignore("integer_division")
	if gap <= attacks[0].reach * FightSimulation.UNITS_PER_PIXEL / 2:
		return 0
	# To run it has to release the key and press it again.
	if gap > RUN_GAP and not me.running and me.last_move == side:
		return 0
	return side


func _get_gap(me: FighterState, rival: FighterState) -> int:
	return absi(rival.x - me.x) - FightSimulation.BODY_WIDTH

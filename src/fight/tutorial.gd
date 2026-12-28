class_name Tutorial
extends RefCounted
## Steps that teach how to play. It only looks at what happens in the fight, without changing it.

signal step_started
## The goal of the step was reached.
signal step_completed
signal finished

enum Step { MOVE, ATTACK, ON_TIME, COMBO, BLOCK, SPECIAL }

const TEXTS: Dictionary[Step, String] = {
	Step.MOVE: "CAMINA, CORRE Y SALTA",
	Step.ATTACK: "ACÉRCATE Y CONECTA TUS DOS GOLPES",
	Step.ON_TIME: "GOLPEA CUANDO LAS MARCAS LLEGUEN A LA HUELLA",
	Step.COMBO: "CONECTA 3 GOLPES SEGUIDOS A TIEMPO",
	Step.BLOCK: "ACÉRCATE Y BLOQUEA SU GOLPE",
	Step.SPECIAL: "TU BARRA ESTÁ LLENA: HAZ TU GOLPE ESPECIAL",
}
## [method Controls.fill] writes the keys.
const KEYS: Dictionary[Step, String] = {
	Step.MOVE: "CAMINAR: {move_left} {move_right}    CORRER: DOBLE TOQUE    SALTAR: {jump}",
	Step.ATTACK: "GOLPES: {attack_1} {attack_2}",
	Step.ON_TIME: "UN GOLPE POR MARCA: {attack_1} {attack_2}",
	Step.COMBO: "UN GOLPE POR MARCA: {attack_1} {attack_2}",
	Step.BLOCK: "MANTÉN: {block}",
	Step.SPECIAL: "CERCA DEL RIVAL, ALTERNA RÁPIDO: {attack_3} {attack_3_other}",
}
const GOALS: Dictionary[Step, int] = {
	Step.MOVE: 3,
	Step.ATTACK: 2,
	Step.ON_TIME: 4,
	Step.COMBO: 3,
	Step.BLOCK: 1,
	Step.SPECIAL: 4,
}
const PLAYER := 0
const RIVAL := 1
## Steps of the fight in which the completed goal is seen, before the next one.
const REST_STEPS := 60

var step := Step.MOVE
var progress := 0
var is_finished := false

## Different things that were already done, in the steps that ask for several.
var _done := {}
var _rest_steps := 0


func start() -> void:
	is_finished = false
	_start_step(Step.MOVE)


## Whether the goal was just reached and the next step has not started.
func is_resting() -> bool:
	return _rest_steps > 0


## The rhythm is not taught until then.
func shows_rhythm() -> bool:
	return step >= Step.ON_TIME


func advance(previous: FightState, state: FightState, events: Array[FightEvent]) -> void:
	if is_finished:
		return
	if _rest_steps:
		_rest_steps -= 1
		if not _rest_steps:
			_start_next()
		return
	if step == Step.MOVE:
		_check_moves(previous.fighters[PLAYER], state.fighters[PLAYER])
	elif step == Step.COMBO and not state.fighters[PLAYER].combo:
		progress = 0
	for event in events:
		_check_event(event)
	progress = mini(progress, GOALS[step])
	if progress == GOALS[step]:
		_rest_steps = REST_STEPS
		step_completed.emit()


func skip() -> void:
	if not is_finished:
		_start_next()


func _start_next() -> void:
	if step == Step.SPECIAL:
		_rest_steps = 0
		is_finished = true
		finished.emit()
	else:
		_start_step((step + 1) as Step)


func _start_step(next: Step) -> void:
	step = next
	progress = 0
	_rest_steps = 0
	_done.clear()
	step_started.emit()


func _check_moves(before: FighterState, now: FighterState) -> void:
	if now.on_floor and now.x != before.x:
		_add_done(&"run" if now.running else &"walk")
	# Falling from an edge is not a jump.
	if before.on_floor and not now.on_floor and now.velocity_y < 0:
		_add_done(&"jump")


func _check_event(event: FightEvent) -> void:
	var is_hit := event.type == FightEvent.Type.HIT and event.fighter == PLAYER
	match step:
		Step.ATTACK:
			if is_hit and event.attack < SpecialMove.ATTACK:
				_add_done(event.attack)
		Step.ON_TIME:
			var is_press := event.type == FightEvent.Type.PRESS and event.fighter == PLAYER
			if is_press and event.timing == BeatJudge.Timing.ON_TIME:
				progress += 1
		Step.COMBO:
			if is_hit and event.attack < SpecialMove.ATTACK and not event.is_weak:
				progress += 1
		Step.BLOCK:
			if event.type == FightEvent.Type.BLOCK and event.fighter == RIVAL:
				progress += 1
		Step.SPECIAL:
			if is_hit and event.attack == SpecialMove.ATTACK:
				progress += 1


func _add_done(what: Variant) -> void:
	_done[what] = true
	progress = _done.size()

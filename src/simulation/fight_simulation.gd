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

var _judge: BeatJudge


func _init(judge: BeatJudge) -> void:
	_judge = judge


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


## Advances the fight one step. There must be one command per fighter.
func advance(state: FightState, commands: Array[FighterCommand]) -> Array[FightEvent]:
	var events: Array[FightEvent] = []
	state.step += 1
	for i in state.fighters.size():
		_apply_command(state.fighters[i], commands[i])
		if commands[i].attack:
			events.append(_judge_attack(i, commands[i]))
	_move(state.fighters[0], state.fighters[1], commands)
	_face_each_other(state.fighters[0], state.fighters[1])
	return events


func _judge_attack(fighter: int, command: FighterCommand) -> FightEvent:
	var event := FightEvent.new()
	event.type = FightEvent.Type.ATTACK
	event.fighter = fighter
	event.attack = command.attack
	event.timing = _judge.judge(command.attack_song_ms)
	event.offset_ms = _judge.get_offset_ms(command.attack_song_ms)
	return event


func _apply_command(fighter: FighterState, command: FighterCommand) -> void:
	fighter.tap_steps = maxi(fighter.tap_steps - 1, 0)
	if command.move != fighter.last_move:
		fighter.running = false
		if command.move:
			var repeated := command.move == fighter.tap_direction and fighter.tap_steps > 0
			fighter.running = repeated
			fighter.tap_direction = command.move
			fighter.tap_steps = DOUBLE_TAP_STEPS
	fighter.last_move = command.move

	fighter.velocity_y += GRAVITY
	if command.jump and fighter.on_floor:
		fighter.velocity_y = -JUMP_SPEED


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
	var speed := RUN_SPEED if fighter.running else WALK_SPEED
	@warning_ignore("integer_division")
	var margin := BODY_WIDTH / 2
	return clampi(fighter.x + command.move * speed, margin, ARENA_WIDTH - margin) - fighter.x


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


func _face_each_other(a: FighterState, b: FighterState) -> void:
	if a.x != b.x:
		a.facing = signi(b.x - a.x)
		b.facing = -a.facing

class_name MoveDemo
extends Control
## Shows a move again and again, with the rules of the fight: a small one between two fighters
## that only do what the move needs.

## With it, each pixel of the art takes four of the screen.
const WORLD_SCALE := 4.0 / StageView.PIXEL_SIZE
const STAGE_WIDTH := 3000
const STAGE_FLOOR := 1200
const FLOOR_BOTTOM := 84.0
## Any one works, because the song is not heard.
const BPM := 60.0 * FightSimulation.STEPS_PER_SECOND / MoveBook.BEAT_STEPS
const WINDOW_MS := 80
## Between the middle of both bodies when they are together, and when the fighter gets closer.
const CLOSE_DISTANCE := 125
const FAR_DISTANCE := 150
## Steps that are still shown after the last press.
const REST_STEPS := 75
const CAMERA_SPEED := 6.0
## How high the feet can be before the camera goes up with them.
const HEADROOM := 170.0
const BACK_COLORS: Array[Color] = [
	Color("1b1030"), Color("21143a"), Color("281845"), Color("311d50"), Color("3b235c")
]
const FLOOR_COLOR := Color("140b22")
const FLOOR_EDGE := Color("7a5aa8")
const MARK_COLOR := Color("2a1a42")
const MARK_DISTANCE := 120.0
const BORDER := 4.0
const PLAYER_COLOR := Color("ff7a5a")
const RIVAL_COLOR := Color("6ab8ff")

var _characters: Array[CharacterData] = []
var _move: MoveInfo
var _simulation: FightSimulation
var _state: FightState
var _previous: FightState
var _step := 0
var _last_step := 0
var _camera_x := 0.0
## How far over the floor it is, in pixels of the stage.
var _camera_rise := 0.0
## Steps in which each action starts and ends.
var _presses: Array[Dictionary] = []
var _views: Array[FighterView] = []
var _effects: Array[FighterEffects] = []

@onready var _world: Node2D = %DemoWorld
@onready var _rings: ImpactRings = %DemoRings


func _physics_process(_delta: float) -> void:
	if not _state or not is_visible_in_tree():
		return
	if _step > _last_step + REST_STEPS:
		_restart()
	_step += 1
	_previous = _state.copy()
	for fighter in _state.fighters:
		fighter.health = FighterState.MAX_HEALTH
	var rival := FighterCommand.new()
	rival.jump = _presses.any(
		func(press: Dictionary) -> bool:
			return press.action == "rival_jump" and press.start == _step
	)
	var commands: Array[FighterCommand] = [_create_command(), rival]
	for event in _simulation.advance(_state, commands):
		_show_event(event)


func _process(delta: float) -> void:
	if not _state or not is_visible_in_tree():
		return
	var part := 1.0 - exp(-CAMERA_SPEED * delta)
	_camera_x = lerpf(_camera_x, _get_middle(), part)
	_camera_rise = lerpf(_camera_rise, _get_rise(), part)
	_show_state()


func _show_state() -> void:
	var weight := Engine.get_physics_interpolation_fraction()
	for i in _views.size():
		var fighter := _state.fighters[i]
		_views[i].beat = _step / MoveBook.BEAT_STEPS
		if _effects[i]:
			_effects[i].show_state(_previous, _state, i, weight)
		var attack := _simulation.get_attack(fighter)
		_views[i].show_state(_previous.fighters[i], fighter, weight, attack)
	_place_world()


## The rival is only there to be hit.
func set_characters(character: CharacterData, rival: CharacterData) -> void:
	for view in _views:
		view.queue_free()
	for effects in _effects:
		if effects:
			effects.queue_free()
	_views.clear()
	_effects.clear()
	_characters = [character, rival]
	for i: int in [1, 0]:
		var view := FighterView.new()
		_world.add_child(view)
		view.set_character(
			_characters[i], i == 1 and character == rival, [PLAYER_COLOR, RIVAL_COLOR][i]
		)
		_views.push_front(view)
	for i in _characters.size():
		var effects: FighterEffects
		if _characters[i].effects:
			effects = _characters[i].effects.instantiate()
			effects.stage = _create_stage(null)
			_world.add_child(effects)
			effects.set_look(_characters[i], i == 1 and character == rival)
		_effects.append(effects)
	_world.move_child(_rings, -1)


func show_move(move: MoveInfo) -> void:
	_move = move
	_presses = read_presses(move.demo)
	_last_step = 0
	for press in _presses:
		_last_step = maxi(_last_step, press.end)
	var stage := _create_stage(move.pattern)
	var judge := BeatJudge.new(BPM, 0, WINDOW_MS)
	_simulation = FightSimulation.new(judge, _characters[0].attacks, MatchRules.new(0), stage)
	_simulation.set_characters(_characters)
	_restart()
	_camera_x = _get_middle()
	_camera_rise = 0.0
	# Without waiting for the next frame, that would show nobody.
	_show_state()


## Returns the action of each press, with its first step and its last one.
static func read_presses(demo: String) -> Array[Dictionary]:
	var presses: Array[Dictionary] = []
	for text in demo.split(",", false):
		var parts := text.strip_edges().split(" ")
		var steps := parts[0].split("-")
		presses.append({"start": int(steps[0]), "end": int(steps[-1]), "action": parts[1]})
	return presses


func _restart() -> void:
	_step = 0
	_state = FightSimulation.create_state(_create_stage(null))
	var distance := _move.distance if _move.distance else CLOSE_DISTANCE
	@warning_ignore("integer_division")
	var left := (STAGE_WIDTH - distance) / 2
	for i in _state.fighters.size():
		_state.fighters[i].x = (left + i * distance) * FightSimulation.UNITS_PER_PIXEL
	_state.fighters[0].meter = SpecialMove.FULL
	_previous = _state.copy()
	_rings.hide()


func _create_stage(pattern: SongPattern) -> StageData:
	var stage := StageData.new()
	stage.width = STAGE_WIDTH
	stage.floor_y = STAGE_FLOOR
	if pattern:
		stage.patterns = [pattern] as Array[SongPattern]
	return stage


func _create_command() -> FighterCommand:
	var command := FighterCommand.new()
	for press in _presses:
		var is_held: bool = _step >= press.start and _step <= press.end
		var is_first: bool = _step == press.start
		match press.action:
			"attack_1", "attack_2":
				if is_first:
					command.attack = int(press.action.right(1))
					# Always exact, although the steps are not.
					var beats := (_step - MoveBook.FIRST_STEP) * 2.0 / MoveBook.BEAT_STEPS
					command.attack_song_ms = roundi(roundf(beats) * 30_000.0 / BPM)
			"attack_3", "attack_3_other":
				if is_first:
					var is_other: bool = press.action == "attack_3_other"
					command.special = (
						SpecialMove.Hand.SECOND if is_other else SpecialMove.Hand.FIRST
					)
			"charge":
				command.charge = command.charge or is_held
			"jump":
				command.jump = command.jump or is_first
				command.glide = command.glide or is_held
			"move_right":
				command.move = 1 if is_held else command.move
	if not _move.distance and _step < _last_step:
		_follow_rival(command)
	return command


## Goes back to the rival who was pushed away, to reach them with the next hit.
func _follow_rival(command: FighterCommand) -> void:
	var gap := _state.fighters[1].x - _state.fighters[0].x
	if absi(gap) > FAR_DISTANCE * FightSimulation.UNITS_PER_PIXEL:
		command.move = signi(gap)


func _show_event(event: FightEvent) -> void:
	var victim := _views[1 - maxi(event.fighter, 0)]
	match event.type:
		FightEvent.Type.HIT:
			victim.flash(Color.WHITE)
		FightEvent.Type.FIXED_COMBO:
			_rings.open_for(event, _state, _characters[event.fighter])


func _get_middle() -> float:
	var sum := _state.fighters[0].x + _state.fighters[1].x
	return sum / 2.0 / FightSimulation.UNITS_PER_PIXEL


func _get_rise() -> float:
	var top := mini(_state.fighters[0].y, _state.fighters[1].y)
	return maxf(STAGE_FLOOR - float(top) / FightSimulation.UNITS_PER_PIXEL - HEADROOM, 0.0)


func _get_floor_y() -> float:
	return size.y - FLOOR_BOTTOM + roundf(_camera_rise * WORLD_SCALE)


func _place_world() -> void:
	_world.scale = Vector2.ONE * WORLD_SCALE
	var feet := Vector2(_camera_x, STAGE_FLOOR) * WORLD_SCALE
	_world.position = (Vector2(size.x / 2.0, _get_floor_y()) - feet).round()
	queue_redraw()


func _draw() -> void:
	var band := (size.y - FLOOR_BOTTOM) / BACK_COLORS.size()
	for i in BACK_COLORS.size():
		draw_rect(Rect2(0, i * band, size.x, size.y - i * band), BACK_COLORS[i])
	var floor_y := _get_floor_y()
	# The marks of the floor tell how much the camera moves.
	var first := fposmod(-_camera_x * WORLD_SCALE, MARK_DISTANCE)
	for i in ceili(size.x / MARK_DISTANCE) + 1:
		var x := roundf(first + (i - 1) * MARK_DISTANCE)
		draw_rect(Rect2(x, 0, BORDER, floor_y), MARK_COLOR)
	draw_rect(Rect2(0, floor_y, size.x, FLOOR_BOTTOM), FLOOR_COLOR)
	draw_rect(Rect2(0, floor_y, size.x, BORDER), FLOOR_EDGE)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-BORDER / 2.0), FLOOR_EDGE, false, BORDER)

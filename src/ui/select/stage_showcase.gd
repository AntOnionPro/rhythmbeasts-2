class_name StageShowcase
extends Node2D
## Shows the real stages while one of them is chosen. The chosen one is then given to the
## fight as it is.

const SLIDE_TIME := 0.45
const NEW_Z := -20
const OLD_Z := -40
## Pixels and seconds of the slow movement while nothing is chosen.
const DRIFT_DISTANCE := 96.0
const DRIFT_TIME := 16.0

## Each style goes around the stage like this, in parts of its size and seconds per turn.
const PATH_SIZE := Vector2(0.4, 0.3)
const PATH_TIMES := Vector2(9.0, 5.5)
const BRUSH_SIZE := 0.9

var _brushes: Array[StyleBrush] = []
var _views: Dictionary[StageData, StageView] = {}
var _states: Dictionary[StageData, FightState] = {}
var _current: StageData
var _tween: Tween
var _zoom := 1.0
var _drift_time := 0.0
var _drift_strength := 1.0


func _process(delta: float) -> void:
	_drift_time += delta
	var drift := (0.5 - 0.5 * cos(_drift_time * TAU / DRIFT_TIME)) * _drift_strength
	StageCamera.place(self, _zoom, Vector2(-roundf(drift * DRIFT_DISTANCE), 0))
	_paint(delta)


## Creates every stage at once, to not stop when each one is seen for the first time.
func prepare(stages: Array[StageData]) -> void:
	for data in stages:
		if data.scene and not _views.has(data):
			var view: StageView = data.scene.instantiate()
			view.hide()
			add_child(view)
			_views[data] = view
			_states[data] = FightSimulation.create_state(data)


## Shows how the fighters will paint the stages.
func set_styles(characters: Array[CharacterData]) -> void:
	_brushes.clear()
	for character in characters:
		if character:
			var brush := StyleBrush.new()
			brush.kind = character.art_style as ArtStyle.Kind
			_brushes.append(brush)


## The new one pushes the other one. [param direction] is 1 if it comes from the right, -1
## from the left, or 0 to appear at once.
func show_stage(data: StageData, direction: int) -> void:
	if data == _current:
		return
	if _tween:
		_tween.kill()
	var old := _views.get(_current) as StageView
	var new := _views.get(data) as StageView
	_current = data
	for view: StageView in _views.values():
		view.visible = view == new or view == old and direction != 0
	if new:
		new.z_index = NEW_Z
		new.position.x = 0.0
	if not old or not direction:
		return
	old.z_index = OLD_Z
	var distance := direction * get_viewport_rect().size.x / StageCamera.WORLD_SCALE
	var start := old.position.x
	if new:
		new.position.x = distance
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(old, "position:x", start - distance, SLIDE_TIME)
	if new:
		_tween.tween_property(new, "position:x", 0.0, SLIDE_TIME)
	_tween.chain().tween_callback(old.hide)


func show_beat(beat: float) -> void:
	for data in _views:
		if _views[data].visible:
			_views[data].show_state(_states[data], beat)


func _paint(delta: float) -> void:
	var view := _views.get(_current) as StageView
	if not view:
		return
	for i in _brushes.size():
		var turn := Vector2(_drift_time, _drift_time) / PATH_TIMES * TAU + Vector2.ONE * PI * i
		var place := Vector2(0.5, 0.5) + Vector2(cos(turn.x), sin(turn.y)) * PATH_SIZE
		_brushes[i].advance(delta, view.canvas, place * view.get_art_size(), BRUSH_SIZE)


## The camera stops moving to the sides and gets closer.
func approach(time: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "_zoom", StageCamera.CLOSE_ZOOM, time)
	tween.tween_property(self, "_drift_strength", 0.0, time)


## Takes the stage out of the screen, without stopping it.
func take_view() -> StageView:
	var view := _views[_current]
	if _tween:
		_tween.kill()
	_views.erase(_current)
	remove_child(view)
	view.position = Vector2.ZERO
	view.z_index = 0
	return view

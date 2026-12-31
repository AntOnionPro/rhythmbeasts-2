class_name PauseMenu
extends CanvasLayer
## Stops the fight and its music. Everything turns gray and moves away, as if the lights of the
## main menu went out, and comes back after a count that follows the beat.

signal restart_requested
signal practice_requested
signal selection_requested
signal menu_requested
## The world has to be placed again, with [member zoom].
signal zoom_changed

enum Step { CLOSED, OPEN, COUNTDOWN }

const AWAY_ZOOM := 0.9
const MOVE_TIME := 0.35
const COUNT := 3
## The count ends in the part of the beat where the music stopped. This is the least part of a
## beat that its last number stays.
const MIN_LAST_BEAT := 0.6
const NUMBER_SCALE := 18.0
const NUMBER_POP := 1.5
const NUMBER_TIME := 0.18
const PRACTICE_TEXT := "PRÁCTICA"
const FIGHT_TEXT := "COMBATE"

var step := Step.CLOSED
var zoom := 1.0

var _characters: Array[CharacterData] = []
var _is_practice := false
var _beat_length := 0.5
var _beat_part := 0.0
var _tween: Tween
var _move_tween: Tween
var _number_tween: Tween

@onready var _shade: ColorRect = %Shade
@onready var _menu: Control = %Menu
@onready var _options: OptionList = %PauseOptions
@onready var _practice: MenuOption = %PracticeOption
@onready var _number: Label = %Number
@onready var _difficulty: Label = %DifficultyLabel
@onready var _settings_option: MenuOption = %SettingsOption
@onready var _settings: SettingsMenu = %SettingsMenu
@onready var _moves_option: MenuOption = %MovesOption
@onready var _moves: MovesScreen = %MovesScreen


func _ready() -> void:
	(%ContinueOption as Button).pressed.connect(resume)
	(%RestartOption as Button).pressed.connect(_leave.bind(restart_requested))
	_practice.pressed.connect(_leave.bind(practice_requested))
	_settings_option.pressed.connect(_open_settings)
	_settings.closed.connect(_close_screen.bind(_settings_option))
	_moves_option.pressed.connect(_open_moves)
	_moves.closed.connect(_close_screen.bind(_moves_option))
	(%SelectOption as Button).pressed.connect(selection_requested.emit)
	(%MenuOption as Button).pressed.connect(menu_requested.emit)
	_show_amount(0.0)
	_menu.hide()
	_number.hide()


func _unhandled_input(event: InputEvent) -> void:
	var is_back := event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")
	if step == Step.CLOSED or not is_back or _has_screen():
		return
	get_viewport().set_input_as_handled()
	if step == Step.OPEN:
		UiSounds.play(UiSounds.back)
		resume()
	else:
		_open_options()


## The player and the rival, for the list of moves.
func set_characters(characters: Array[CharacterData]) -> void:
	_characters = characters


## [param beat] is where the music is, and [param is_practice] what is being played.
func open(beat: float, beat_length: float, is_practice: bool) -> void:
	# Leaving the window must not close what is open over it.
	if _has_screen():
		return
	_is_practice = is_practice
	if step == Step.CLOSED:
		_beat_part = fposmod(beat, 1.0)
		_beat_length = beat_length
	_practice.text = FIGHT_TEXT if is_practice else PRACTICE_TEXT
	_difficulty.text = "DIFICULTAD: %s" % Settings.get_difficulty().title
	_difficulty.modulate = Settings.get_difficulty().color
	get_tree().paused = true
	_open_options()


## Counts, and then the color, the camera and the music come back.
func resume() -> void:
	if step != Step.OPEN:
		return
	step = Step.COUNTDOWN
	_menu.hide()
	var last := _beat_part + (0.0 if _beat_part >= MIN_LAST_BEAT else 1.0)
	_restart_tween()
	for i in COUNT:
		_tween.tween_callback(_show_number.bind(COUNT - i))
		_tween.tween_interval(_beat_length * (1.0 if i < COUNT - 1 else last))
	# The camera arrives when the fight goes on.
	var wait := maxf(_beat_length * (COUNT - 1 + last) - MOVE_TIME, 0.0)
	_tween.tween_callback(_close)
	_move_tween = create_tween()
	_move_tween.tween_interval(wait)
	_move_tween.tween_method(_show_amount, _get_amount(), 0.0, MOVE_TIME)


func _open_settings() -> void:
	_menu.hide()
	_settings.open()


func _open_moves() -> void:
	_menu.hide()
	_moves.open(_characters[0], _characters[1], _is_practice)


## Goes back to the option that opened it.
func _close_screen(option: MenuOption) -> void:
	_menu.show()
	option.grab_focus_quietly()


func _has_screen() -> bool:
	return _settings.visible or _moves.visible


func _open_options() -> void:
	step = Step.OPEN
	UiSounds.play(UiSounds.pause)
	_number.hide()
	_menu.show()
	_restart_tween()
	_tween.tween_method(_show_amount, _get_amount(), 1.0, MOVE_TIME)
	_options.open()


## Something else starts, so there is nothing to count.
func _leave(request: Signal) -> void:
	if step != Step.OPEN:
		return
	_close()
	request.emit()
	_restart_tween()
	_tween.tween_method(_show_amount, _get_amount(), 0.0, MOVE_TIME)


func _close() -> void:
	step = Step.CLOSED
	_menu.hide()
	_number.hide()
	get_tree().paused = false


func _show_number(number: int) -> void:
	UiSounds.play(UiSounds.count)
	_number.text = str(number)
	_number.show()
	if _number_tween:
		_number_tween.kill()
	_number_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var rest := Vector2.ONE * NUMBER_SCALE
	_number_tween.tween_property(_number, "scale", rest, NUMBER_TIME).from(rest * NUMBER_POP)


func _get_amount() -> float:
	return (1.0 - zoom) / (1.0 - AWAY_ZOOM)


func _show_amount(amount: float) -> void:
	zoom = lerpf(1.0, AWAY_ZOOM, amount)
	_shade.visible = amount > 0.0
	(_shade.material as ShaderMaterial).set_shader_parameter("amount", amount)
	zoom_changed.emit()


func _restart_tween() -> void:
	if _tween:
		_tween.kill()
	if _move_tween:
		_move_tween.kill()
	_tween = create_tween()

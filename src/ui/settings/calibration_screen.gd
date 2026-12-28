class_name CalibrationScreen
extends Control
## Plays a beat, listens to the player and proposes the calibration. Nothing moves with the beat,
## so that it is followed only by ear.

signal closed

enum Step { CLOSED, START, LISTENING, RESULT }

const MUSIC_BUS := &"Music"
const KEYS: Array[StringName] = [&"attack_1", &"attack_2", &"ui_accept"]
const PAW_PIXEL := 9.0
const PAW_STEP := 75.0
## Part of the last beat that is still waited for.
const LAST_PART := 0.6

var step := Step.CLOSED

var _test: CalibrationTest

@onready var _beat: Conductor = %Beat
@onready var _text: Label = %CalibrationText
@onready var _detail: Label = %CalibrationDetail
@onready var _result: Label = %CalibrationResult
@onready var _start_options: OptionList = %StartOptions
@onready var _start_option: MenuOption = %StartOption
@onready var _save_options: OptionList = %SaveOptions


func _ready() -> void:
	_start_option.pressed.connect(_listen)
	(%SaveOption as Button).pressed.connect(_save_result)
	(%RepeatOption as Button).pressed.connect(_listen)
	for option: Button in [%StartBackOption, %SaveBackOption]:
		option.pressed.connect(close)
	hide()


func _exit_tree() -> void:
	_silence_music(false)


func _process(_delta: float) -> void:
	if step != Step.LISTENING:
		return
	var beat := _beat.get_beat_position()
	if beat > CalibrationTest.LEAD_BEATS - 1:
		_text.text = Controls.fill("¡PRESIONA {attack_1} CON CADA PULSO!")
	var last := CalibrationTest.LEAD_BEATS + CalibrationTest.BEATS - 1
	if beat >= last + LAST_PART or not _beat.playing:
		_show_result()


func _unhandled_input(event: InputEvent) -> void:
	if step == Step.CLOSED:
		return
	# First, because the button to go back can also be the one of an attack.
	if step == Step.LISTENING and _is_key(event):
		get_viewport().set_input_as_handled()
		if _test.add_press(_beat.get_song_position() * 1000.0):
			queue_redraw()
	elif event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		UiSounds.play(UiSounds.back)
		close()


func open() -> void:
	show()
	_ask("ESCUCHA EL PULSO Y SÍGUELO", "LOS PRIMEROS 4 SOLO SE ESCUCHAN", "EMPEZAR")


func close() -> void:
	step = Step.CLOSED
	_beat.stop()
	_silence_music(false)
	hide()
	closed.emit()


func _is_key(event: InputEvent) -> bool:
	return KEYS.any(func(key: StringName) -> bool: return event.is_action_pressed(key))


func _ask(text: String, detail: String, option: String) -> void:
	step = Step.START
	_show_texts(text, detail, "")
	_start_option.text = option
	_save_options.hide()
	_start_options.open()


func _listen() -> void:
	step = Step.LISTENING
	_test = CalibrationTest.new()
	_show_texts("ESCUCHA...", "", "")
	_start_options.hide()
	_save_options.hide()
	_silence_music(true)
	_beat.bpm = CalibrationTest.BPM
	_beat.first_beat = CalibrationTest.FIRST_BEAT_MS / 1000.0
	_beat.play_from_start()


func _show_result() -> void:
	_beat.stop()
	_silence_music(false)
	if not _test.is_clear():
		_ask("NO SE ENCONTRÓ UN RITMO CLARO", "INTENTA SEGUIR CADA PULSO", "REPETIR")
		return
	step = Step.RESULT
	_show_texts(
		"TU AJUSTE",
		"ASÍ TUS GOLPES CAEN EN EL PULSO",
		SettingsMenu.get_calibration_text(_test.get_result())
	)
	_save_options.open()


func _save_result() -> void:
	Settings.set_calibration(_test.get_result())
	close()


func _show_texts(text: String, detail: String, result: String) -> void:
	_text.text = text
	_detail.text = detail
	_result.text = result
	queue_redraw()


## The song goes on, but it cannot be heard over the beat.
func _silence_music(is_silent: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(MUSIC_BUS), is_silent)


func _draw() -> void:
	if step != Step.LISTENING:
		return
	var width := PAW_STEP * (CalibrationTest.BEATS - 1) + Paw.SIZE.x * PAW_PIXEL
	var corner := ((size - Vector2(width, Paw.SIZE.y * PAW_PIXEL)) / 2.0).round()
	for i in CalibrationTest.BEATS:
		var is_lit := i < _test.get_count()
		var color := SettingOption.PAW_COLOR if is_lit else SettingOption.EMPTY_COLOR
		Paw.draw(self, corner + Vector2(PAW_STEP * i, 0), PAW_PIXEL, color)

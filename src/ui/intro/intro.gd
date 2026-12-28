extends Control
## The logo of BlackFlow, before the menu. Any key or button skips it.

const MENU_SCENE := "res://src/ui/main_menu.tscn"
const SECONDS_PER_BEAT := 3.0 / 7.0
const GROW_BEATS := 1.5
## Beat in which the name appears.
const NAME_BEAT := 2.0
const NAME_TIME := 0.12
const NAME_SCALE := 1.45
const END_BEAT := 7.0
const FADE_TIME := 0.35
const SILENCE_DB := -40.0
## Drawings per second of the flame.
const FLAME_RATE := 15.0

var _time := 0.0
var _is_leaving := false

@onready var _sound: AudioStreamPlayer = %Sound
@onready var _logo: Control = %Logo
@onready var _flame: TextureRect = %Flame
@onready var _name: TextureRect = %Name


func _ready() -> void:
	# It loads behind the logo.
	ResourceLoader.load_threaded_request(MENU_SCENE)
	_show_logo()
	_sound.play()


func _process(delta: float) -> void:
	_time += delta
	_show_logo()
	if _time >= END_BEAT * SECONDS_PER_BEAT:
		_leave()


func _input(event: InputEvent) -> void:
	var is_button := (
		event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	)
	if is_button and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_leave()


func _show_logo() -> void:
	var grown := clampf(_time / (GROW_BEATS * SECONDS_PER_BEAT), 0.0, 1.0)
	var flame_time := floorf(_time * FLAME_RATE) / FLAME_RATE
	var flame_material: ShaderMaterial = _flame.material
	flame_material.set_shader_parameter("grown", 1.01 * (1.0 - pow(1.0 - grown, 3.0)))
	flame_material.set_shader_parameter("beat", flame_time / SECONDS_PER_BEAT)
	var name_time := _time - NAME_BEAT * SECONDS_PER_BEAT
	_name.visible = name_time >= 0.0
	var hit := pow(clampf(1.0 - name_time / NAME_TIME, 0.0, 1.0), 2.0)
	_name.scale = Vector2.ONE * lerpf(1.0, NAME_SCALE, hit)


func _leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	var tween := create_tween()
	tween.tween_property(_logo, "modulate:a", 0.0, FADE_TIME)
	tween.parallel().tween_property(_sound, "volume_db", SILENCE_DB, FADE_TIME)
	tween.tween_callback(Transition.change_scene.bind(MENU_SCENE))

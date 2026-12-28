extends Node
## What the player prefers. It is applied and saved as soon as it changes.

const MAX_VOLUME := 10
const MAX_CALIBRATION_MS := 300
## From the easiest to the hardest.
const DIFFICULTIES: Array[DifficultyData] = [
	preload("res://data/difficulties/easy.tres"),
	preload("res://data/difficulties/normal.tres"),
	preload("res://data/difficulties/hard.tres"),
]
const NORMAL := 1
## How much each choice of [member flashes] leaves of them.
const FLASH_STRENGTHS: Array[float] = [1.0, 0.4, 0.0]
const DEFAULT_PATH := "user://settings.json"

## The tests use another one.
var path := DEFAULT_PATH

## From 0 to [constant MAX_VOLUME], by audio bus.
var volumes: Dictionary[StringName, int] = {}
var is_fullscreen := false
## Milliseconds that the player hears the song late, or negative if they press early.
var calibration_ms := 0
## Index of the last one that was chosen.
var difficulty := NORMAL
## Titles of the combos of the songs that the player has done.
var known_patterns: Array[String] = []
var has_vibration := true
## Index of [constant FLASH_STRENGTHS].
var flashes := 0
var has_shake := true
## Colors that can be told apart with color blindness.
var has_safe_colors := false
var has_big_rhythm := false
var has_menu_movement := true


func _ready() -> void:
	restore()


func set_volume(bus: StringName, volume: int) -> void:
	volumes[bus] = clampi(volume, 0, MAX_VOLUME)
	_apply_volume(bus)
	_save()


func set_fullscreen(is_full: bool) -> void:
	is_fullscreen = is_full
	get_window().mode = Window.MODE_FULLSCREEN if is_full else Window.MODE_WINDOWED
	_save()


func set_calibration(milliseconds: int) -> void:
	calibration_ms = clampi(milliseconds, -MAX_CALIBRATION_MS, MAX_CALIBRATION_MS)
	_save()


func set_difficulty(index: int) -> void:
	difficulty = clampi(index, 0, DIFFICULTIES.size() - 1)
	_save()


func add_known_pattern(title: String) -> void:
	if title not in known_patterns:
		known_patterns.append(title)
		_save()


## For the ones that nothing else has to know when they change.
func change(setting: StringName, value: Variant) -> void:
	set(setting, value)
	_save()


## Returns the action that had that key or button before, if there was one.
func set_control(action: StringName, code: int, for_pad: bool) -> StringName:
	var other := Controls.bind(action, code, for_pad)
	_save()
	return other


func reset_controls() -> void:
	Controls.reset()
	_save()


func get_flash_strength() -> float:
	return FLASH_STRENGTHS[flashes]


func get_difficulty() -> DifficultyData:
	return DIFFICULTIES[difficulty]


## Reads what was saved. Whatever is missing or broken has its first value.
func restore() -> void:
	var saved := _read()
	for bus: StringName in [&"Master", &"Music", &"Effects"]:
		var volume := _get_number(saved, bus.to_lower() + "_volume", MAX_VOLUME)
		volumes[bus] = clampi(volume, 0, MAX_VOLUME)
		_apply_volume(bus)
	var calibration := _get_number(saved, "calibration_ms", 0)
	calibration_ms = clampi(calibration, -MAX_CALIBRATION_MS, MAX_CALIBRATION_MS)
	difficulty = clampi(_get_number(saved, "difficulty", NORMAL), 0, DIFFICULTIES.size() - 1)
	known_patterns.clear()
	if saved.get("known_patterns") is Array:
		for title: Variant in saved["known_patterns"]:
			known_patterns.append(str(title))
	has_vibration = _get_switch(saved, "vibration", true)
	has_shake = _get_switch(saved, "shake", true)
	has_safe_colors = _get_switch(saved, "safe_colors", false)
	has_big_rhythm = _get_switch(saved, "big_rhythm", false)
	has_menu_movement = _get_switch(saved, "menu_movement", true)
	flashes = clampi(_get_number(saved, "flashes", 0), 0, FLASH_STRENGTHS.size() - 1)
	Controls.restore(saved.get("controls"))
	is_fullscreen = _get_switch(saved, "fullscreen", false)
	if is_fullscreen:
		get_window().mode = Window.MODE_FULLSCREEN


## Half of the volume has to sound like a half, so it does not go down evenly.
func _apply_volume(bus: StringName) -> void:
	var index := AudioServer.get_bus_index(bus)
	var part := float(volumes[bus]) / MAX_VOLUME
	AudioServer.set_bus_volume_linear(index, part * part)


func _save() -> void:
	var values := {
		"calibration_ms": calibration_ms,
		"fullscreen": is_fullscreen,
		"difficulty": difficulty,
		"known_patterns": known_patterns,
		"vibration": has_vibration,
		"flashes": flashes,
		"shake": has_shake,
		"safe_colors": has_safe_colors,
		"big_rhythm": has_big_rhythm,
		"menu_movement": has_menu_movement,
		"controls": Controls.save(),
	}
	for bus in volumes:
		values[bus.to_lower() + "_volume"] = volumes[bus]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(values, "\t"))


func _read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	return json.data


## Every number of a JSON is a float.
func _get_number(saved: Dictionary, key: String, default: int) -> int:
	return roundi(saved[key]) if saved.get(key) is float else default


func _get_switch(saved: Dictionary, key: String, default: bool) -> bool:
	return saved[key] if saved.get(key) is bool else default

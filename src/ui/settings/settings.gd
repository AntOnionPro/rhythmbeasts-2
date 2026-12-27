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
	is_fullscreen = saved.get("fullscreen") is bool and saved["fullscreen"]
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

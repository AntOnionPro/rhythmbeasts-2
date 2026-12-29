extends Node
## What the player has unlocked. It is saved as soon as it changes, apart from the settings.

signal unlocked(stamp: StringName)

const DEFAULT_PATH := "user://progress.json"
## The combos were saved with the settings, by title, before there was an album.
const OLD_PATTERNS: Dictionary[String, StringName] = {
	"ERUPCIÓN": &"combo/eruption",
	"CAZA DEL ALBA": &"combo/hunt",
	"OINC INFERNAL": &"combo/oink",
	"DANZA DE PÉTALOS": &"combo/petals",
}

## The tests use another one.
var path := DEFAULT_PATH

## Whether each unlocked stamp has already been seen in the album.
var _stamps: Dictionary[StringName, bool] = {}


func _ready() -> void:
	restore()


## Returns whether it was still locked.
func unlock(stamp: StringName) -> bool:
	if not stamp or is_unlocked(stamp):
		return false
	_stamps[stamp] = false
	_save()
	unlocked.emit(stamp)
	return true


func is_unlocked(stamp: StringName) -> bool:
	return stamp in _stamps


## Whether it is unlocked but has not been seen in the album.
func is_new(stamp: StringName) -> bool:
	return is_unlocked(stamp) and not _stamps[stamp]


func mark_seen(stamp: StringName) -> void:
	if is_new(stamp):
		_stamps[stamp] = true
		_save()


## Reads what was saved. Whatever is broken is ignored.
func restore() -> void:
	_stamps.clear()
	if not FileAccess.file_exists(path):
		_bring_old_patterns()
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return
	var saved: Variant = json.data.get("stamps")
	if saved is Dictionary:
		for stamp: String in saved:
			_stamps[StringName(stamp)] = saved[stamp] is bool and saved[stamp]


func _bring_old_patterns() -> void:
	for title in Settings.read_old_patterns():
		if title in OLD_PATTERNS:
			_stamps[OLD_PATTERNS[title]] = false
	if _stamps:
		_save()


## The file is replaced once the new one is complete, so that closing the game halfway does not
## lose everything.
func _save() -> void:
	var new_path := path + ".new"
	var file := FileAccess.open(new_path, FileAccess.WRITE)
	if not file:
		return
	var is_complete := file.store_string(JSON.stringify({"stamps": _stamps}, "\t"))
	file.close()
	if is_complete:
		DirAccess.rename_absolute(new_path, path)

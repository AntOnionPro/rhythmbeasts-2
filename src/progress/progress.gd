extends Node
## What the player has unlocked. It is saved as soon as it changes, apart from the settings.

signal unlocked(stamp: StringName)
## The coins or the rubies are others.
signal treasure_changed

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
## What is found in the story: how many coins and rubies there are, and which chests are open.
var _coins := 0
var _rubies := 0
var _chests: Array[String] = []
var _found_keys: Array[String] = []
var _used_keys := 0
## Parts of the story that are over.
var _done: Array[String] = []
## What has been seen of each town, as text.
var _explored: Dictionary[String, String] = {}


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


func get_coins() -> int:
	return _coins


func get_rubies() -> int:
	return _rubies


func is_chest_open(chest: String) -> bool:
	return chest in _chests


## Keeps what a chest has. Returns whether it was still closed.
func open_chest(chest: String, coins: int, rubies := 0) -> bool:
	if is_chest_open(chest):
		return false
	_chests.append(chest)
	_coins += coins
	_rubies += rubies
	_save()
	treasure_changed.emit()
	return true


## How many keys have not been used yet.
func get_keys() -> int:
	return maxi(_found_keys.size() - _used_keys, 0)


func has_found_key(key: String) -> bool:
	return key in _found_keys


func find_key(key: String) -> bool:
	if has_found_key(key):
		return false
	_found_keys.append(key)
	_save()
	treasure_changed.emit()
	return true


## The same as [method open_chest], but it spends a key. Without one it does nothing.
func unlock_chest(chest: String, coins: int, rubies: int) -> bool:
	if get_keys() == 0 or is_chest_open(chest):
		return false
	_used_keys += 1
	return open_chest(chest, coins, rubies)


func is_done(part: String) -> bool:
	return part in _done


func finish(part: String) -> void:
	if not is_done(part):
		_done.append(part)
		_save()


func get_explored(town: String) -> String:
	return _explored.get(town, "")


func set_explored(town: String, seen: String) -> void:
	if get_explored(town) != seen:
		_explored[town] = seen
		_save()


## Reads what was saved. Whatever is broken is ignored.
func restore() -> void:
	_stamps.clear()
	_restore_story({})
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
	var story: Variant = json.data.get("story")
	if story is Dictionary:
		_restore_story(story)


func _restore_story(saved: Dictionary) -> void:
	_coins = _read_count(saved.get("coins"))
	_rubies = _read_count(saved.get("rubies"))
	_chests.clear()
	_found_keys.clear()
	_done.clear()
	_used_keys = _read_count(saved.get("used_keys"))
	_explored.clear()
	var chests: Variant = saved.get("chests")
	if chests is Array:
		for chest: Variant in chests:
			if chest is String:
				_chests.append(chest)
	var found: Variant = saved.get("keys")
	if found is Array:
		for key: Variant in found:
			if key is String:
				_found_keys.append(key)
	var done: Variant = saved.get("done")
	if done is Array:
		for part: Variant in done:
			if part is String:
				_done.append(part)
	var explored: Variant = saved.get("explored")
	if explored is Dictionary:
		for town: Variant in explored:
			if town is String and explored[town] is String:
				_explored[town] = explored[town]


static func _read_count(saved: Variant) -> int:
	return maxi(int(saved), 0) if saved is float or saved is int else 0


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
	var story := {
		"coins": _coins,
		"rubies": _rubies,
		"chests": _chests,
		"keys": _found_keys,
		"used_keys": _used_keys,
		"done": _done,
		"explored": _explored,
	}
	var saved := {"stamps": _stamps, "story": story}
	var is_complete := file.store_string(JSON.stringify(saved, "\t"))
	file.close()
	if is_complete:
		DirAccess.rename_absolute(new_path, path)

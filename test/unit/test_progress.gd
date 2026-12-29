extends GutTest

const PATTERNS: Array[SongPattern] = [
	preload("res://data/patterns/eruption.tres"),
	preload("res://data/patterns/hunt.tres"),
	preload("res://data/patterns/oink.tres"),
	preload("res://data/patterns/petals.tres"),
]
const STAMP := &"test/one"
const OTHER := &"test/other"


func before_each() -> void:
	_clean()


func after_all() -> void:
	_clean()


func test_the_tests_do_not_touch_the_real_progress() -> void:
	assert_ne(Progress.path, Progress.DEFAULT_PATH)
	assert_ne(Progress.path, Settings.path)


func test_it_starts_empty_and_without_a_file() -> void:
	assert_false(Progress.is_unlocked(STAMP))
	assert_false(Progress.is_new(STAMP))
	assert_false(FileAccess.file_exists(Progress.path))


func test_what_is_unlocked_is_kept() -> void:
	Progress.unlock(STAMP)
	Progress.unlock(OTHER)
	Progress.mark_seen(OTHER)
	Progress.restore()
	assert_true(Progress.is_unlocked(STAMP))
	assert_true(Progress.is_new(STAMP))
	assert_true(Progress.is_unlocked(OTHER))
	assert_false(Progress.is_new(OTHER))
	assert_false(FileAccess.file_exists(Progress.path + ".new"))


func test_it_is_only_unlocked_once() -> void:
	watch_signals(Progress)
	assert_true(Progress.unlock(STAMP))
	Progress.mark_seen(STAMP)
	assert_false(Progress.unlock(STAMP))
	assert_false(Progress.is_new(STAMP), "it is not new again")
	assert_signal_emit_count(Progress, "unlocked", 1)
	assert_signal_emitted_with_parameters(Progress, "unlocked", [STAMP])


func test_nothing_is_unlocked_without_a_name_or_by_looking() -> void:
	assert_false(Progress.unlock(&""))
	Progress.mark_seen(STAMP)
	assert_false(Progress.is_unlocked(STAMP))
	assert_false(FileAccess.file_exists(Progress.path))


func test_a_broken_file_is_ignored() -> void:
	for text: String in ["", "{{{", "[1, 2]", "null", '{"stamps": 7}', '{"other": {}}']:
		_write(Progress.path, text)
		Progress.restore()
		assert_false(Progress.is_unlocked(STAMP), text)
		assert_true(Progress.unlock(STAMP), text)
		Progress.restore()
		assert_true(Progress.is_unlocked(STAMP), text)


func test_a_broken_value_does_not_lose_the_stamp() -> void:
	_write(Progress.path, '{"stamps": {"test/one": "yes", "test/other": true}}')
	Progress.restore()
	assert_true(Progress.is_new(STAMP))
	assert_true(Progress.is_unlocked(OTHER))
	assert_false(Progress.is_new(OTHER))


func test_the_combos_of_older_versions_are_brought() -> void:
	var titles: Array[String] = ["UNKNOWN"]
	for pattern in PATTERNS:
		titles.append(pattern.title)
	_write(Settings.path, JSON.stringify({"known_patterns": titles, "difficulty": 2}))
	Settings.restore()
	Progress.restore()
	# This removes them from the settings.
	Settings.set_calibration(10)
	assert_eq(Settings.read_old_patterns(), [] as Array[String])
	assert_eq(Settings.difficulty, 2)
	Progress.restore()
	for pattern in PATTERNS:
		assert_true(Progress.is_unlocked(pattern.stamp), pattern.title)


func test_the_old_combos_do_not_replace_a_newer_progress() -> void:
	Progress.unlock(STAMP)
	_write(Settings.path, JSON.stringify({"known_patterns": [PATTERNS[0].title]}))
	Progress.restore()
	assert_true(Progress.is_unlocked(STAMP))
	assert_false(Progress.is_unlocked(PATTERNS[0].stamp))


func test_broken_old_combos_are_ignored() -> void:
	for text: String in ['{"known_patterns": 3}', '{"known_patterns": [null, 4]}']:
		_write(Settings.path, text)
		Progress.restore()
		assert_false(FileAccess.file_exists(Progress.path), text)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)


func _clean() -> void:
	for path: String in [Settings.path, Progress.path]:
		DirAccess.remove_absolute(path)
	Settings.restore()
	Progress.restore()

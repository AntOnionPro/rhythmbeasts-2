extends GutTest

const MENU_SCENE := preload("res://src/ui/main_menu.tscn")
const PAUSE_SCENE := preload("res://src/fight/pause_menu.tscn")


func before_each() -> void:
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func after_all() -> void:
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func after_each() -> void:
	get_tree().paused = false


func test_the_tests_do_not_touch_the_real_settings() -> void:
	assert_ne(Settings.path, Settings.DEFAULT_PATH)


func test_everything_is_kept() -> void:
	Settings.set_volume(&"Music", 4)
	Settings.set_volume(&"Effects", 0)
	Settings.set_calibration(-35)
	Settings.volumes[&"Music"] = 10
	Settings.calibration_ms = 0
	Settings.restore()
	assert_eq(Settings.volumes[&"Music"], 4)
	assert_eq(Settings.volumes[&"Effects"], 0)
	assert_eq(Settings.volumes[&"Master"], Settings.MAX_VOLUME)
	assert_eq(Settings.calibration_ms, -35)


func test_the_volume_is_applied() -> void:
	var bus := AudioServer.get_bus_index(&"Music")
	assert_almost_eq(AudioServer.get_bus_volume_linear(bus), 1.0, 0.001, "at first")
	Settings.set_volume(&"Music", 5)
	assert_almost_eq(AudioServer.get_bus_volume_linear(bus), 0.25, 0.001)
	Settings.set_volume(&"Music", -3)
	assert_almost_eq(AudioServer.get_bus_volume_linear(bus), 0.0, 0.001)
	assert_eq(Settings.volumes[&"Music"], 0)


func test_a_broken_file_gives_the_first_values() -> void:
	var broken: Array[String] = ["", "{{{", "[1, 2]", '{"music_volume": "loud"}', "null"]
	broken.append('{"music_volume": 900, "calibration_ms": null, "fullscreen": 7}')
	for text in broken:
		var file := FileAccess.open(Settings.path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		Settings.restore()
		assert_eq(Settings.volumes[&"Music"], Settings.MAX_VOLUME, text)
		assert_eq(Settings.calibration_ms, 0, text)
		assert_false(Settings.is_fullscreen, text)


func test_the_calibration_finds_how_late_the_player_is() -> void:
	for late: int in [-40, 0, 120]:
		var test := CalibrationTest.new()
		for beat in CalibrationTest.LEAD_BEATS + CalibrationTest.BEATS:
			# Two presses are very far from the others.
			var wrong := 200 if beat in [6, 11] else 0
			var at := CalibrationTest.FIRST_BEAT_MS + beat * CalibrationTest.BEAT_MS
			var counts := test.add_press(at + late + beat % 3 * 4 - 4 + wrong)
			assert_eq(counts, beat >= CalibrationTest.LEAD_BEATS)
		assert_true(test.is_clear())
		assert_almost_eq(test.get_result(), late, 5)


func test_the_calibration_needs_a_rhythm() -> void:
	var few := CalibrationTest.new()
	assert_false(few.is_clear())
	var random := CalibrationTest.new()
	for beat in CalibrationTest.BEATS:
		var at := CalibrationTest.FIRST_BEAT_MS + (beat + 4) * CalibrationTest.BEAT_MS
		random.add_press(at + (beat % 4 - 1.5) * 140.0)
	assert_eq(random.get_count(), CalibrationTest.BEATS)
	assert_false(random.is_clear())


func test_opens_from_the_main_menu_and_goes_back() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var settings: SettingsMenu = menu.get_node("%SettingsMenu")
	(menu.get_node("%SettingsOption") as Button).pressed.emit()
	assert_true(settings.visible)
	assert_false(menu.get_node("%Options").visible)
	var volume: SettingOption = settings.get_node("%MasterOption")
	assert_true(volume.has_focus())
	await _press(&"ui_left")
	assert_eq(Settings.volumes[&"Master"], Settings.MAX_VOLUME - 1)
	assert_eq(volume.level, Settings.MAX_VOLUME - 1)
	await _press(&"ui_cancel")
	assert_false(settings.visible)
	assert_true((menu.get_node("%SettingsOption") as Button).has_focus())


func test_the_pause_waits_for_the_settings() -> void:
	var pause: PauseMenu = add_child_autofree(PAUSE_SCENE.instantiate())
	pause.open(0.0, 0.5, false)
	(pause.get_node("%SettingsOption") as Button).pressed.emit()
	pause.open(0.0, 0.5, false)
	assert_false(pause.get_node("%Menu").visible, "also after leaving the window")
	await _press(&"ui_cancel")
	assert_eq(pause.step, PauseMenu.Step.OPEN, "only the settings were closed")
	assert_true(pause.get_node("%Menu").visible)


func test_the_test_silences_the_song_only_while_it_lasts() -> void:
	var bus := AudioServer.get_bus_index(&"Music")
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var settings: SettingsMenu = menu.get_node("%SettingsMenu")
	settings.open()
	(settings.get_node("%CalibrationOption") as Button).pressed.emit()
	(settings.get_node("%StartOption") as Button).pressed.emit()
	assert_true(AudioServer.is_bus_mute(bus))
	var screen: CalibrationScreen = settings.get_node("%Calibration")
	for i in 10:
		screen._test.add_press(
			CalibrationTest.FIRST_BEAT_MS + (i + 4) * CalibrationTest.BEAT_MS + 50
		)
	screen._show_result()
	assert_false(AudioServer.is_bus_mute(bus))
	(settings.get_node("%SaveOption") as Button).pressed.emit()
	assert_eq(Settings.calibration_ms, 50)
	assert_true(settings.get_node("%SettingsMain").visible)
	(settings.get_node("%CalibrationOption") as Button).pressed.emit()
	(settings.get_node("%StartOption") as Button).pressed.emit()
	await _press(&"ui_cancel")
	assert_false(AudioServer.is_bus_mute(bus))


func test_the_calibration_can_be_repeated() -> void:
	var settings: SettingsMenu = add_child_autofree(
		(load("res://src/ui/settings/settings_menu.tscn") as PackedScene).instantiate()
	)
	settings.open()
	var screen: CalibrationScreen = settings.get_node("%Calibration")
	var beat: Conductor = screen.get_node("%Beat")
	for i in 3:
		(settings.get_node("%CalibrationOption") as Button).pressed.emit()
		(settings.get_node("%StartOption") as Button).pressed.emit()
		await wait_seconds(0.4)
		assert_eq(screen.step, CalibrationScreen.Step.LISTENING, "time %d" % i)
		assert_lt(beat.get_beat_position(), 1.0, "it starts again")
		# It is left to finish by itself, but without waiting for all the beats.
		beat.seek(beat.stream.get_length() - 0.6)
		await wait_until(
			func() -> bool: return screen.step != CalibrationScreen.Step.LISTENING, 3.0
		)
		assert_eq(screen.step, CalibrationScreen.Step.START, "nothing was pressed")
		screen.close()


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		get_viewport().push_input(event)
	await wait_process_frames(2)

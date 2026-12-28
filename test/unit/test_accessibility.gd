extends GutTest

const SETTINGS_SCENE := preload("res://src/ui/settings/settings_menu.tscn")
const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")


func before_each() -> void:
	MatchSetup.clear()
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func after_each() -> void:
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func test_every_choice_is_kept() -> void:
	var settings: SettingsMenu = add_child_autofree(SETTINGS_SCENE.instantiate())
	settings.open()
	(settings.get_node("%AccessibilityOption") as Button).pressed.emit()
	assert_true(settings.get_node("%Accessibility").visible)
	for option: String in ["Flashes", "Shake", "Colors", "Rhythm", "Movement"]:
		(settings.get_node("%%%sOption" % option) as SettingOption).stepped.emit(1)
	Settings.restore()
	assert_eq(Settings.flashes, 1)
	assert_false(Settings.has_shake)
	assert_true(Settings.has_safe_colors)
	assert_true(Settings.has_big_rhythm)
	assert_false(Settings.has_menu_movement)
	assert_eq(settings.get_node("%FlashesOption").value, "REDUCIDOS")
	(settings.get_node("%FlashesOption") as SettingOption).stepped.emit(-1)
	(settings.get_node("%FlashesOption") as SettingOption).stepped.emit(-1)
	assert_eq(Settings.flashes, 2, "it goes around")


func test_the_texts_fit_before_their_values() -> void:
	var settings: SettingsMenu = add_child_autofree(SETTINGS_SCENE.instantiate())
	for child in settings.get_node("%AccessibilityList").get_children():
		var option := child as SettingOption
		if option:
			var font := option.get_theme_font(&"font")
			var font_size := option.get_theme_font_size(&"font_size")
			var width := font.get_string_size(option.text, 0, -1, font_size).x
			assert_lt(width, option.value_x, option.text)


func test_the_flashes_get_weaker_and_disappear() -> void:
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	var view: FighterView = fight.get_node("%RivalView")
	var strengths: Array[float] = []
	for choice in Settings.FLASH_STRENGTHS.size():
		Settings.change(&"flashes", choice)
		view._set_flash(Color.WHITE)
		strengths.append(view._flash_color.a)
	assert_eq(strengths[0], 1.0)
	assert_between(strengths[1], 0.1, 0.9)
	assert_eq(strengths[2], 0.0)


func test_the_camera_can_stay_still() -> void:
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	fight.set_process(false)
	Settings.change(&"has_shake", false)
	for i in 10:
		fight._shake = 1.0
		fight._shake_world(0.0)
		assert_eq(fight._shake_offset, Vector2.ZERO)


func test_the_safe_colors_are_different_also_in_light() -> void:
	Settings.change(&"has_safe_colors", true)
	var lights: Array[float] = []
	for timing: BeatJudge.Timing in TimingMeter.SAFE_COLORS:
		assert_eq(TimingMeter.get_color(timing), TimingMeter.SAFE_COLORS[timing])
		lights.append(TimingMeter.SAFE_COLORS[timing].get_luminance())
	lights.sort()
	for i in lights.size() - 1:
		assert_gt(lights[i + 1] - lights[i], 0.1)


func test_the_big_rhythm_is_only_seen_when_there_is_one() -> void:
	Settings.change(&"has_big_rhythm", true)
	for mode: FightSimulation.Mode in FightSimulation.Mode.values():
		MatchSetup.mode = mode
		var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		await wait_process_frames(2)
		var is_musical := mode == FightSimulation.Mode.MUSICAL
		assert_eq(fight.get_node("%BeatPulse").visible, is_musical)
	Settings.change(&"has_big_rhythm", false)
	var normal: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	await wait_process_frames(2)
	assert_false(normal.get_node("%BeatPulse").visible)
	assert_eq(normal.get_node("%TimingMeter").scale, Vector2.ONE)


func test_the_lines_of_the_clash_slow_down_and_stop() -> void:
	var lines := ComicClash.new()
	autofree(lines)
	var changes: Array[int] = []
	for choice in Settings.FLASH_STRENGTHS.size():
		Settings.change(&"flashes", choice)
		var count := 0
		var last := 0
		for i in 60:
			lines._time = i / 60.0
			count += int(lines.get_frame() != last)
			last = lines.get_frame()
		changes.append(count)
	assert_gt(changes[0], changes[1])
	assert_between(changes[1], 1, 3, "in a second")
	assert_eq(changes[2], 0)

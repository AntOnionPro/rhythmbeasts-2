extends GutTest

const MENU_SCENE := preload("res://src/ui/main_menu.tscn")
const TEXTS: Array[String] = [
	"COMBATE 1VS1",
	"CÓMO JUGAR",
	"ONLINE",
	"HISTORIA",
	"ÁLBUM",
	"PERSONALIZAR",
	"CONFIGURACIÓN",
	"SALIR",
]
const AVAILABLE: Array[String] = [
	"COMBATE 1VS1", "CÓMO JUGAR", "HISTORIA", "ÁLBUM", "CONFIGURACIÓN", "SALIR"
]
const MODES: Array[String] = ["MUSICAL", "LIBRE", "LANZAMIENTO", "PRÁCTICA"]
const ANIMATION_WAIT := MenuOption.ANIMATION_TIME + 0.1

var _viewport: SubViewport
## Only the ones that are seen.
var _options: Array[MenuOption]
var _menu: Control


func before_each() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1920, 1080)
	add_child_autofree(_viewport)
	_menu = MENU_SCENE.instantiate()
	_viewport.add_child(_menu)
	_find_options()
	await wait_process_frames(2)


func after_each() -> void:
	MatchSetup.clear()


func test_options_are_in_order() -> void:
	assert_eq(_options.map(func(option: MenuOption) -> String: return option.text), TEXTS)


func test_only_available_options_do_something() -> void:
	for option: MenuOption in _menu.get_node("%Options").get_children():
		var available: bool = option.material.get_shader_parameter("available")
		assert_eq(available, option.text in AVAILABLE + MODES, option.text)
		var expected := 1 if available else 0
		assert_eq(option.pressed.get_connections().size(), expected, option.text)


func test_option_grows_under_the_cursor_and_shrinks_back() -> void:
	for option in _options:
		_move_mouse(option.get_global_rect().get_center())
		await wait_seconds(ANIMATION_WAIT)
		assert_almost_eq(option.scale.x, MenuOption.SELECTED_SCALE, 0.001, option.text)
	_move_mouse(Vector2(100, 700))
	await wait_seconds(ANIMATION_WAIT)
	for option in _options:
		assert_almost_eq(option.scale.x, MenuOption.REST_SCALE, 0.001, option.text)


func test_options_fit_without_overlapping() -> void:
	await _check_places()


func test_the_kinds_of_fight_fit_without_overlapping() -> void:
	_open_modes()
	await _check_places()


func test_the_fight_opens_its_kinds_and_closes_them() -> void:
	var versus := _options[0]
	assert_false(_menu.get_node("%MusicalOption").visible)
	_open_modes()
	var expected := TEXTS.duplicate()
	for i in MODES.size():
		expected.insert(i + 1, MODES[i])
	assert_eq(_options.map(func(option: MenuOption) -> String: return option.text), expected)
	assert_true(_options[1].has_focus(), "the musical one is selected")
	versus.pressed.emit()
	await wait_seconds(ANIMATION_WAIT)
	_find_options()
	assert_eq(_options.size(), TEXTS.size(), "pressing it again")
	assert_true(versus.has_focus())
	_open_modes()
	_press_key(&"ui_cancel")
	await wait_seconds(ANIMATION_WAIT)
	_find_options()
	assert_eq(_options.size(), TEXTS.size(), "going back")


func test_the_kinds_of_fight_slide_out_and_back() -> void:
	var versus := _options[0]
	var next := _options[1]
	var free: MenuOption = _menu.get_node("%FreeOption")
	var start := next.position
	_open_modes()
	assert_eq(next.position, start, "it does not jump")
	assert_eq(free.modulate.a, 0.0)
	await wait_seconds(ANIMATION_WAIT)
	assert_gt(next.position.y, start.y)
	assert_eq(free.modulate.a, 1.0)
	versus.pressed.emit()
	assert_true(free.visible, "it leaves little by little")
	assert_eq(free.focus_mode, Control.FOCUS_NONE)
	# Opening them again before they have left.
	versus.pressed.emit()
	await wait_seconds(ANIMATION_WAIT)
	assert_true(free.visible)
	assert_eq(free.modulate.a, 1.0)
	versus.pressed.emit()
	await wait_seconds(ANIMATION_WAIT)
	assert_false(free.visible)
	assert_almost_eq(next.position, start, Vector2.ONE * 0.01)


func test_the_kinds_of_fight_are_chosen_with_the_keyboard() -> void:
	_open_modes()
	for text: String in ["LIBRE", "LANZAMIENTO", "PRÁCTICA", "CÓMO JUGAR"]:
		_press_key(&"ui_down")
		assert_eq((_viewport.gui_get_focus_owner() as MenuOption).text, text)
	for text: String in ["PRÁCTICA", "LANZAMIENTO", "LIBRE", "MUSICAL", "COMBATE 1VS1"]:
		_press_key(&"ui_up")
		assert_eq((_viewport.gui_get_focus_owner() as MenuOption).text, text)


func test_only_the_kinds_of_fight_are_red() -> void:
	_open_modes()
	for option in _options:
		var is_red: bool = option.material.get_shader_parameter("red") == true
		assert_eq(is_red, option.text in MODES, option.text)


func test_each_option_starts_its_kind_of_fight() -> void:
	var musical := FightSimulation.Mode.MUSICAL
	for case: Array in [
		["%MusicalOption", musical, false],
		["%FreeOption", FightSimulation.Mode.FREE, false],
		["%PracticeOption", musical, true],
	]:
		var option: MenuOption = _menu.get_node(case[0])
		var arguments: Array = option.pressed.get_connections()[0].callable.get_bound_arguments()
		assert_eq(arguments, case.slice(1), option.text)


func _find_options() -> void:
	_options.assign(
		_menu.get_node("%Options").get_children().filter(
			func(option: MenuOption) -> bool: return option.visible
		)
	)


func _open_modes() -> void:
	(_menu.get_node("%VersusOption") as MenuOption).pressed.emit()
	_find_options()


func _press_key(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		_viewport.push_input(event)


func _check_places() -> void:
	for selected in _options:
		selected.grab_focus()
		await wait_seconds(ANIMATION_WAIT)
		for i in _options.size():
			var rect := _options[i].get_global_rect()
			assert_true(_menu.get_global_rect().encloses(rect), "%s fits" % _options[i].text)
			if i > 0:
				var previous := _options[i - 1].get_global_rect()
				assert_false(rect.intersects(previous), "%s overlaps" % _options[i].text)


func test_plays_another_song_when_one_ends() -> void:
	var music: Conductor = _menu.get_node("Music")
	for i in 6:
		assert_true(music.playing)
		assert_false((music.stream as AudioStreamOggVorbis).loop, "it has to end")
		var previous := music.bpm
		music.finished.emit()
		assert_ne(music.bpm, previous, "a different song")


func test_picks_every_one_but_the_previous_one() -> void:
	for from: Array in [_menu.songs, _menu.backgrounds]:
		var picked := {}
		for i in 200:
			picked[_menu.pick_other(from, from[0])] = true
		assert_eq(picked.size(), from.size() - 1)
		assert_does_not_have(picked, from[0])
		assert_eq(_menu.pick_other([from[0]], from[0]), from[0], "there is no other")


func test_shows_another_background_with_each_song() -> void:
	var background: MenuBackground = _menu.get_node("%Background")
	for i in 6:
		var previous := background.data
		_menu.get_node("Music").finished.emit()
		assert_ne(background.data, previous)
		assert_false(background.data.layers.is_empty())


func test_opens_with_another_background() -> void:
	var previous: MenuBackgroundData = _menu.get_node("%Background").data
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	assert_ne(menu.get_node("%Background").data, previous)


func test_the_change_of_background_is_hidden() -> void:
	_menu.set_process(false)
	var shade: ColorRect = _menu.get_node("%Shade")
	var length: float = _menu.get_node("Music").stream.get_length()
	_menu._light_up(0.0, 0.0)
	assert_eq(shade.color.a, 0.0, "the first one is already there")
	_menu._light_up(length, 0.0)
	assert_eq(shade.color.a, 1.0)
	_menu._change_scenery()
	_menu._light_up(0.0, 0.0)
	assert_eq(shade.color.a, 1.0)
	_menu._light_up(MenuTimeline.PRESENCE_TIME, 0.0)
	assert_eq(shade.color.a, 0.0)


func test_a_single_background_stays() -> void:
	_menu.set_process(false)
	var background: MenuBackground = _menu.get_node("%Background")
	var data := background.data
	var only: Array[String] = [_menu._last_background]
	_menu.backgrounds = only
	_menu._change_scenery()
	assert_eq(background.data, data)
	_menu._light_up(0.0, 0.0)
	assert_eq((_menu.get_node("%Shade") as ColorRect).color.a, 0.0)


func _move_mouse(to: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	_viewport.push_input(event)


func test_the_options_go_from_blue_to_green() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var last := -1.0
	for option: MenuOption in menu.get_node("%Options").get_children():
		if not option.visible:
			continue
		var tint: float = (option.material as ShaderMaterial).get_shader_parameter("tint")
		assert_gt(tint, last)
		last = tint
	assert_eq(last, 1.0)


func test_only_the_launch_fights_are_launch_fights() -> void:
	MatchSetup.prepare(FightSimulation.Mode.MUSICAL, false, true)
	assert_true(MatchSetup.is_launch)
	assert_false(MatchSetup.is_practice)
	MatchSetup.prepare(FightSimulation.Mode.FREE)
	assert_false(MatchSetup.is_launch)

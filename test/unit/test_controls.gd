extends GutTest

const SETTINGS_SCENE := preload("res://src/ui/settings/settings_menu.tscn")
const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const SELECT_SCENE := preload("res://src/ui/select/select_screen.tscn")


func before_each() -> void:
	MatchSetup.clear()
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()
	Controls.is_pad = false


func after_each() -> void:
	get_tree().paused = false
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()
	Controls.is_pad = false


func test_the_first_controls_are_the_usual_ones() -> void:
	for action: StringName in Controls.TITLES:
		assert_true(_matches(_key(Controls.KEYS[action]), action), action)
		assert_true(_matches(_button(Controls.BUTTONS[action]), action), action)
	for case: Array in [[KEY_LEFT, "move_left"], [KEY_SPACE, "jump"], [KEY_UP, "jump"]]:
		assert_true(_matches(_key(case[0]), case[1]))


func test_the_menus_can_be_used_with_the_pad() -> void:
	assert_true(_matches(_button(JOY_BUTTON_A), &"ui_accept"))
	assert_true(_matches(_button(JOY_BUTTON_B), &"ui_cancel"))
	assert_true(_matches(_button(JOY_BUTTON_DPAD_DOWN), &"ui_down"))
	assert_true(_matches(_button(JOY_BUTTON_START), &"pause"))
	assert_false(_matches(_button(JOY_BUTTON_B), &"pause"), "it blocks in the fight")


func test_a_control_can_be_changed_and_is_kept() -> void:
	assert_eq(Settings.set_control(&"block", KEY_L, false), &"")
	assert_eq(Settings.set_control(&"block", Controls.TRIGGER + 5, true), &"")
	Controls.reset()
	Settings.restore()
	assert_true(_matches(_key(KEY_L), &"block"))
	assert_false(_matches(_key(KEY_P), &"block"))
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 0.9
	assert_true(_matches(trigger, &"block"))
	Settings.reset_controls()
	Settings.restore()
	assert_true(_matches(_key(KEY_P), &"block"))


func test_a_repeated_control_is_exchanged() -> void:
	assert_eq(Settings.set_control(&"attack_1", KEY_P, false), &"block")
	assert_eq(Controls.keys[&"attack_1"], KEY_P)
	assert_eq(Controls.keys[&"block"], KEY_J)
	assert_eq(Settings.set_control(&"attack_1", KEY_P, false), &"", "it already had it")
	var used := Controls.keys.values()
	for code: int in used:
		assert_eq(used.count(code), 1)


func test_an_arrow_given_to_another_action_stops_moving() -> void:
	Settings.set_control(&"attack_1", KEY_LEFT, false)
	assert_false(_matches(_key(KEY_LEFT), &"move_left"))
	assert_true(_matches(_key(KEY_LEFT), &"attack_1"))
	assert_true(_matches(_key(KEY_LEFT), &"ui_left"), "the menus still use it")


func test_the_menus_do_not_change_with_the_controls() -> void:
	Settings.set_control(&"attack_1", KEY_DOWN, false)
	Settings.set_control(&"attack_1", JOY_BUTTON_B, true)
	for event: InputEvent in [_key(KEY_DOWN), _button(JOY_BUTTON_B)]:
		assert_true(_matches(event, &"attack_1"))
		assert_false(Controls.is_menu_pressed(event, &"ui_accept", &"attack_1"))
	assert_true(Controls.is_menu_pressed(_key(KEY_DOWN), &"ui_down", &"move_down"))
	assert_true(Controls.is_menu_pressed(_key(KEY_A), &"ui_left", &"move_left"))


func test_the_keys_of_the_menus_cannot_be_given() -> void:
	for code: Key in [KEY_ESCAPE, KEY_ENTER, KEY_F4]:
		assert_eq(Controls.get_key_code(_key(code)), -1)
	assert_eq(Controls.get_button_code(_button(JOY_BUTTON_START)), -1)
	assert_eq(Controls.get_key_code(_key(KEY_L)), KEY_L)


func test_broken_controls_give_the_first_ones() -> void:
	var repeated: Dictionary = {}
	for action: StringName in Controls.KEYS:
		repeated[String(action)] = 65.0
	for saved: Variant in [null, 7, [], {"keys": 3}, {"keys": {"jump": "W"}}, {"keys": repeated}]:
		Controls.restore(saved)
		assert_eq(Controls.keys, Controls.KEYS)
		assert_eq(Controls.buttons, Controls.BUTTONS)


func test_the_texts_show_what_was_used_last() -> void:
	assert_eq(Controls.fill("{attack_1} {block} {cancel}"), "J P ESC")
	Controls._input(_button(JOY_BUTTON_A))
	assert_true(Controls.is_pad)
	assert_eq(Controls.fill("{attack_1} {block} {cancel}"), "X B B")
	assert_eq(Controls._get_pad_kind("PS5 Controller"), "PS")
	assert_eq(Controls._get_pad_kind("Nintendo Switch Pro Controller"), "NINTENDO")
	assert_eq(Controls._get_pad_kind("Xbox Series Controller"), "")
	Controls._input(_key(KEY_A))
	assert_eq(Controls.fill("{attack_1}"), "J")


func test_no_text_keeps_a_key_written_by_hand() -> void:
	Settings.set_control(&"attack_1", KEY_Q, false)
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	assert_string_contains(fight.get_node("%AttacksLabel").text, "GOLPES: Q I")
	Settings.set_control(&"attack_1", KEY_Z, false)
	assert_string_contains(fight.get_node("%AttacksLabel").text, "GOLPES: Z I", "at once")
	Controls._input(_button(JOY_BUTTON_A))
	assert_string_contains(fight.get_node("%AttacksLabel").text, "GOLPES: X Y")
	assert_false("F4" in fight.get_node("%AttacksLabel").text)
	var select: Control = add_child_autofree(SELECT_SCENE.instantiate())
	assert_string_contains(select.get_node("%Hint").text, "ELEGIR: A")


func test_every_name_has_its_signs_in_the_font() -> void:
	for names: Dictionary in Controls.PAD_NAMES.values() + [Controls.KEY_NAMES]:
		for text: String in names.values():
			for sign in text:
				assert_true(MenuText.FONT.has_char(sign.unicode_at(0)), text)


func test_the_stick_works_like_the_pad() -> void:
	for step: Array in [[0.2, false], [-0.8, true], [-0.45, true], [-0.1, false]]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_LEFT_X
		motion.axis_value = step[0]
		Input.parse_input_event(motion)
		Input.flush_buffered_events()
		await wait_process_frames(2)
		assert_eq(Input.is_action_pressed(&"move_left"), step[1], "at %s" % step[0])


func test_losing_the_pad_stops_the_fight() -> void:
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	fight._change_pad(0, true)
	assert_false(get_tree().paused)
	fight._change_pad(0, false)
	assert_true(get_tree().paused)


func test_an_attack_with_the_pad_is_judged_when_it_is_pressed() -> void:
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	fight.set_physics_process(false)
	await wait_seconds(0.2)
	var player: PlayerController = fight.get_node("%Player")
	var before := roundi(fight.get_node("%Music").get_song_position() * 1000.0)
	player._unhandled_input(_button(JOY_BUTTON_X))
	var command := player.take_command()
	assert_eq(command.attack, 1)
	assert_between(command.attack_song_ms, before, before + 30)


func test_the_screen_takes_the_next_key_or_button() -> void:
	var settings: SettingsMenu = add_child_autofree(SETTINGS_SCENE.instantiate())
	settings.open()
	(settings.get_node("%ControlsOption") as Button).pressed.emit()
	var screen: ControlsScreen = settings.get_node("%Controls")
	assert_true(screen.visible)
	assert_false(settings.get_node("%SettingsMain").visible)
	var block: ControlOption = settings.get_node("%BlockOption")
	block.pressed.emit()
	assert_true(block.is_waiting)
	screen._input(_key(KEY_J))
	assert_false(block.is_waiting)
	assert_eq(Controls.keys[&"block"], KEY_J)
	assert_string_contains(settings.get_node("%ControlsHint").text, "GOLPE 1")
	block.pressed.emit()
	screen._input(_button(JOY_BUTTON_B))
	assert_eq(Controls.buttons[&"block"], JOY_BUTTON_B, "it is not to go back")
	assert_true(screen.visible)
	block.pressed.emit()
	screen._input(_key(KEY_ESCAPE))
	assert_false(block.is_waiting)
	assert_eq(Controls.keys[&"block"], KEY_J)
	(settings.get_node("%ControlsResetOption") as Button).pressed.emit()
	assert_eq(Controls.keys, Controls.KEYS)
	(settings.get_node("%ControlsBackOption") as Button).pressed.emit()
	assert_true(settings.get_node("%SettingsMain").visible)
	assert_true((settings.get_node("%ControlsOption") as Button).has_focus())


func _matches(event: InputEvent, action: StringName) -> bool:
	return event.is_action_pressed(action)


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	return event


func _button(index: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = true
	return event

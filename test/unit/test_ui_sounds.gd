extends GutTest

const MENU_SCENE := preload("res://src/ui/main_menu.tscn")
const SELECT_SCENE := preload("res://src/ui/select/select_screen.tscn")
const PAUSE_SCENE := preload("res://src/fight/pause_menu.tscn")

var _heard: Array[SoundData] = []


func before_each() -> void:
	MatchSetup.clear()
	_heard.clear()
	UiSounds.played.connect(_hear)


func after_each() -> void:
	UiSounds.played.disconnect(_hear)
	get_tree().paused = false


func test_the_options_sound_when_moving_and_choosing() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var option: MenuOption = menu.get_node("%QuitOption")
	option.pressed.disconnect(get_tree().quit)
	var expected: Array[SoundData] = [UiSounds.move, UiSounds.choose]
	expected.append_array([UiSounds.move, UiSounds.locked])
	for each: MenuOption in [option, menu.get_node("%Options").get_child(2)]:
		each.grab_focus()
		for is_pressed: bool in [true, false]:
			var event := InputEventAction.new()
			event.action = &"ui_accept"
			event.pressed = is_pressed
			each.get_viewport().push_input(event)
	assert_eq(_heard, expected)


func test_the_pause_sounds_once_when_it_opens_and_then_counts() -> void:
	var pause: PauseMenu = add_child_autofree(PAUSE_SCENE.instantiate())
	pause.open(0.0, 0.1, false)
	assert_eq(_heard, [UiSounds.pause] as Array[SoundData], "the first option is quiet")
	_heard.clear()
	pause.resume()
	await wait_seconds(0.6)
	assert_eq(_heard, [UiSounds.count, UiSounds.count, UiSounds.count] as Array[SoundData])


func test_fighters_and_stages_have_their_own_sound() -> void:
	var screen: Control = add_child_autofree(SELECT_SCENE.instantiate())
	assert_eq(_heard.size(), 0, "nothing sounds when it opens")
	screen._character_slots[-1] = CharacterData.new()
	screen._step(-1)
	screen._choose()
	assert_eq(_heard, [UiSounds.move, UiSounds.locked] as Array[SoundData])
	_heard.clear()
	screen._step(1)
	screen._choose()
	screen._go_back()
	var expected: Array[SoundData] = [UiSounds.move, UiSounds.fighter, UiSounds.back]
	assert_eq(_heard, expected)
	_heard.clear()
	screen._open_stages()
	screen._choose()
	assert_eq(_heard, [UiSounds.stage] as Array[SoundData])


func test_it_is_heard_during_the_pause() -> void:
	assert_eq(UiSounds.process_mode, Node.PROCESS_MODE_ALWAYS)


func _hear(sound: SoundData) -> void:
	_heard.append(sound)

extends GutTest

const SCENE := preload("res://src/ui/moves/moves_screen.tscn")
const PAUSE_SCENE := preload("res://src/fight/pause_menu.tscn")
const OTHER_ACTIONS: Array[String] = ["charge", "rival_jump", "wait"]

var _screen: MovesScreen


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_screen = add_child_autofree(SCENE.instantiate())


func after_each() -> void:
	Controls.is_pad = false
	get_tree().paused = false


func test_the_pause_opens_it_and_it_goes_back() -> void:
	var pause: PauseMenu = add_child_autofree(PAUSE_SCENE.instantiate())
	pause.set_characters([_screen.characters[2], _screen.characters[0]])
	pause.open(0.0, 0.5, false)
	var option: MenuOption = pause.get_node("%MovesOption")
	option.pressed.emit()
	var moves: MovesScreen = pause.get_node("%MovesScreen")
	assert_true(moves.visible)
	assert_false(pause.get_node("%Menu").visible)
	assert_eq(moves.get_node("%MovesName").text, "PANDA", "it starts with the player")
	pause.open(0.0, 0.5, false)
	assert_true(moves.visible, "leaving the window does not close it")
	_press(&"ui_cancel")
	assert_false(moves.visible)
	assert_true(pause.get_node("%Menu").visible)
	assert_eq(pause.step, PauseMenu.Step.OPEN)
	assert_true(option.has_focus())


func test_it_moves_between_the_characters_and_their_moves() -> void:
	_screen.open(_screen.characters[0], _screen.characters[1], false)
	var list: MoveList = _screen.get_node("%MoveList")
	_press(&"ui_up")
	assert_eq(list.index, list.moves.size() - 1, "it goes around")
	_press(&"ui_right")
	assert_eq(_screen.get_node("%MovesName").text, _screen.characters[1].title)
	assert_lt(list.index, list.moves.size(), "the other has less moves")
	_press(&"ui_left")
	_press(&"ui_left")
	assert_eq(_screen.get_node("%MovesName").text, _screen.characters[-1].title)


func test_everything_is_explained() -> void:
	for character in _screen.characters:
		var sections := {}
		for move in MoveBook.get_moves(character, _screen.stages, true):
			sections[move.section] = true
			assert_ne(move.title, "", character.title)
			assert_ne(move.summary, "", move.title)
			for press in MoveDemo.read_presses(move.demo):
				var action: String = press.action
				assert_true(
					StringName(action) in Controls.TITLES or action in OTHER_ACTIONS, action
				)
				assert_lte(press.start, press.end, move.title)
		assert_eq(sections.has(MoveInfo.Section.COMBOS), not character.combos.is_empty())
		for section: MoveInfo.Section in MoveInfo.Section.values():
			if section != MoveInfo.Section.COMBOS:
				assert_true(sections.has(section), "%s %d" % [character.title, section])


func test_the_combo_of_the_song_is_a_secret_until_it_is_discovered() -> void:
	var wolf := _screen.characters[0]
	var move: MoveInfo = MoveBook.get_moves(wolf, _screen.stages, false).back()
	assert_true(move.is_secret)
	assert_eq(move.title, MoveBook.SECRET_TITLE)
	assert_null(move.pattern)
	move = MoveBook.get_moves(wolf, _screen.stages, true).back()
	assert_eq(move.title, "ERUPCIÓN", "in the practice")
	Progress.unlock(move.pattern.stamp)
	move = MoveBook.get_moves(wolf, _screen.stages, false).back()
	assert_false(move.is_secret)


func test_the_keys_are_the_ones_of_what_is_used() -> void:
	assert_eq(KeyCaps.get_width(""), 0.0)
	var keyboard := KeyCaps.get_width("attack_3 attack_3_other")
	Controls.is_pad = true
	assert_gt(KeyCaps.get_width("attack_3 attack_3_other"), keyboard, "LB and RB are longer")


## The rules of the fight could change and leave some of them hitting the air.
func test_the_attacks_that_are_shown_reach_the_rival() -> void:
	_screen.open(_screen.characters[0], _screen.characters[2], true)
	var demo: MoveDemo = _screen.get_node("%MoveDemo")
	demo.set_physics_process(false)
	for character in _screen.characters:
		demo.set_characters(character, _screen.characters[2])
		for move in MoveBook.get_moves(character, _screen.stages, true):
			if move.section == MoveInfo.Section.OWN:
				continue
			demo.show_move(move)
			var hits := 0
			var finished := false
			for i in demo._last_step + MoveDemo.REST_STEPS:
				demo._physics_process(0.0)
				hits += int(demo._state.fighters[1].health < demo._previous.fighters[1].health)
				finished = finished or demo._state.fighters[0].finisher > 0
			var text := "%s: %s" % [character.title, move.title]
			assert_gt(hits, 0, text)
			assert_eq(finished, move.section == MoveInfo.Section.COMBOS, text)
			if move.pattern:
				assert_gte(hits, move.pattern.notes.size(), text)


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)


func test_the_demo_shows_everything() -> void:
	var demo: MoveDemo = _screen.get_node("%MoveDemo")
	demo.set_physics_process(false)
	demo.set_process(false)
	var turtle := _screen.characters[-1]
	_screen.open(turtle, _screen.characters[0], false)
	demo.set_characters(turtle, _screen.characters[0])
	demo.show_move(MoveBook.get_moves(turtle, _screen.stages, true)[0])
	var world: Node2D = demo.get_node("%DemoWorld")
	var on_floor := world.position.y
	for fighter in demo._state.fighters:
		fighter.y -= 500 * FightSimulation.UNITS_PER_PIXEL
	demo._process(10.0)
	assert_gt(world.position.y, on_floor + 200.0, "the camera goes up with them")
	for fighter in demo._state.fighters:
		fighter.y += 500 * FightSimulation.UNITS_PER_PIXEL
	demo._process(10.0)
	assert_eq(world.position.y, on_floor)
	var geyser: Sprite2D = demo._effects[0].get_node("Geyser")
	assert_gte(world.z_index + demo._effects[0].z_index + geyser.z_index, 0, "over the background")

extends GutTest

const SELECT_SCENE := preload("res://src/ui/select/select_screen.tscn")
const LAVA := 0
## Between two pictures at each side.
const PANDA := 1
const RANDOM := 2
const PIG := 3
const EAGLE := 4

var _screen: Control


func before_each() -> void:
	MatchSetup.clear()
	_screen = SELECT_SCENE.instantiate()
	add_child_autofree(_screen)
	await wait_process_frames(2)


func after_all() -> void:
	MatchSetup.clear()


func test_the_menu_opens_it() -> void:
	var menu_script: Script = load("res://src/ui/main_menu.gd")
	var path: String = menu_script.get_script_constant_map()["SELECT_SCENE"]
	assert_eq(path, SELECT_SCENE.resource_path)


func test_chooses_fighter_rival_and_stage() -> void:
	assert_eq(_screen.phase, _screen.Phase.PLAYER)
	_press("ui_accept")
	assert_eq(MatchSetup.player.title, "LOBO")
	assert_eq(_screen.phase, _screen.Phase.RIVAL)
	_press("attack_1")
	assert_eq(MatchSetup.rival.title, "LOBO")
	assert_eq(_screen.phase, _screen.Phase.VERSUS)
	_screen._open_stages()
	_screen._tween.kill()
	assert_eq(_screen.phase, _screen.Phase.STAGE)
	_press("ui_accept")
	_screen._tween.kill()
	assert_eq(MatchSetup.stage, _screen.stages[LAVA])
	assert_eq(_screen.phase, _screen.Phase.READY)


func test_what_is_locked_cannot_be_chosen() -> void:
	# Now all of them can be chosen, so one is locked for this.
	_screen._character_slots[EAGLE] = CharacterData.new()
	for i in range(1, 6):
		_press("ui_right")
		if i != EAGLE:
			continue
		_press("ui_accept")
		assert_null(MatchSetup.player)
		assert_eq(_screen.phase, _screen.Phase.PLAYER)
		for label: String in ["%PlayerName", "%InfoName", "%Style", "%Genre"]:
			assert_eq(_screen.get_node(label).text, "?", label)
	_press("ui_right")
	assert_eq(_screen.get_node("%PlayerName").text, "LOBO", "it goes around")


func test_each_player_can_choose_a_different_fighter() -> void:
	for i in PIG:
		_press("ui_right")
	assert_eq(_screen.get_node("%PlayerName").text, "CERDO")
	_press("ui_accept")
	assert_eq(MatchSetup.player.title, "CERDO")
	for i in 6:
		if _screen.get_node("%RivalName").text != "LOBO":
			_press("ui_right")
	_press("ui_accept")
	assert_eq(MatchSetup.rival.title, "LOBO")


func test_goes_back_one_step() -> void:
	_press("ui_accept")
	_press("ui_accept")
	_press("ui_cancel")
	assert_eq(_screen.phase, _screen.Phase.RIVAL)
	_press("ui_cancel")
	assert_eq(_screen.phase, _screen.Phase.PLAYER)
	assert_eq(_screen.get_node("%RivalName").text, "")


func test_everything_available_can_be_used_in_a_fight() -> void:
	for data: CharacterData in _screen.characters:
		assert_eq(data.is_available, data.skin != null and data.attacks.size() > 1, data.title)
	for data: StageData in _screen.stages:
		assert_eq(data.is_available, data.scene != null, data.title)
		assert_ne(data.tip, "", "%s has its advice" % data.title)
		if data.is_available:
			var view: Node = autofree(data.scene.instantiate())
			assert_true(view is StageView, "%s has its script" % data.title)


func test_the_mouse_chooses() -> void:
	var row: SelectRow = _screen.get_node("%CharactersRow")
	row.hovered.emit(1)
	assert_eq(_screen.get_node("%PlayerName").text, "PANDA")
	row.chosen.emit(0)
	assert_eq(_screen.phase, _screen.Phase.RIVAL)


func test_the_random_one_is_in_the_middle_and_chooses() -> void:
	for slots: Array in [_screen._character_slots, _screen._stage_slots]:
		assert_eq(slots.size(), 6)
		assert_null(slots[RANDOM])
	_press("ui_right")
	_press("ui_right")
	assert_eq(_screen.get_node("%PlayerName").text, "ALEATORIO")
	_press("ui_accept")
	_press("ui_cancel")
	_press("ui_right")
	assert_eq(_screen.phase, _screen.Phase.PLAYER, "nothing can be pressed meanwhile")
	await wait_until(func() -> bool: return MatchSetup.player != null, 4.0)
	assert_true(MatchSetup.player.is_available)
	assert_eq(_screen.phase, _screen.Phase.RIVAL)


func test_the_random_stage_can_be_any_of_them() -> void:
	_screen._open_stages()
	var found := {}
	for i in 80:
		_screen._index = RANDOM
		_screen._roll()
		_screen._tween.custom_step(1.2)
		found[_screen._stage_slots[_screen._index]] = true
		_screen._stop_animation()
		_screen._is_rolling = false
	assert_eq(found.size(), _screen.stages.size())
	assert_false(found.has(null))


func test_the_fight_starts_over_the_chosen_stage() -> void:
	_screen._open_stages()
	_press("ui_accept")
	_screen._tween.kill()
	var view: StageView = _screen.get_node("%Showcase").take_view()
	MatchSetup.give_stage_view(view)
	var fight: Node = load("res://src/fight/fight_test.tscn").instantiate()
	add_child_autofree(fight)
	assert_eq(view.get_parent(), fight.get_node("%World"))
	assert_eq(fight.get_node("%Hud").modulate.a, 0.0)
	assert_eq(fight.get_node("%Bars").amount, 1.0)
	assert_gt(fight.get_node("%Bars").size.x, 0.0)
	assert_lt(fight.get_node("%PlayerView").position.x, 0.0, "it comes from outside")
	await wait_seconds(MatchEntrance.TIME + 0.1)
	fight.get_node("%Comic").skip_taunts()
	await wait_process_frames(2)
	assert_eq(fight.get_node("%Hud").modulate.a, 1.0)
	assert_eq(fight.get_node("%World").scale, Vector2.ONE * StageCamera.WORLD_SCALE)
	assert_string_starts_with(fight.get_node("%Banner").text, "ROUND 1")


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	_screen._unhandled_input(event)

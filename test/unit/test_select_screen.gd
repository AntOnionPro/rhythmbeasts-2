extends GutTest

const SELECT_SCENE := preload("res://src/ui/select/select_screen.tscn")
const LAVA := 0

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
	for i in range(1, 4):
		_press("ui_right")
		_press("ui_accept")
		assert_null(MatchSetup.player)
		assert_eq(_screen.phase, _screen.Phase.PLAYER)
		assert_eq(_screen.get_node("%Locked").text, "PRÓXIMAMENTE")
	_press("ui_right")
	assert_eq(_screen.get_node("%PlayerName").text, "LOBO", "it goes around")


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
		assert_not_null(data.preview)
		if data.is_available:
			var view: Node = autofree(data.scene.instantiate())
			assert_true(view is StageView, "%s has its script" % data.title)


func test_the_mouse_chooses() -> void:
	var row: SelectRow = _screen.get_node("%CharactersRow")
	row.hovered.emit(2)
	assert_eq(_screen.get_node("%PlayerName").text, "CERDO")
	row.chosen.emit(0)
	assert_eq(_screen.phase, _screen.Phase.RIVAL)


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	_screen._unhandled_input(event)

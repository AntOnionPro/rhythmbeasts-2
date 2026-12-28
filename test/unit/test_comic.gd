extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const STAGE: StageData = preload("res://data/stages/farm.tres")


func before_each() -> void:
	MatchSetup.clear()


func after_all() -> void:
	MatchSetup.clear()


func test_every_phrase_can_be_written_and_fits() -> void:
	var bubble := _load_looks("taunt_1", "taunt_small")
	var finish := _load_looks("finish", "finish")
	var winner := _load_looks("winner", "winner_small")
	for file in DirAccess.get_files_at("res://data/characters"):
		var character: CharacterData = load("res://data/characters/" + file.trim_suffix(".remap"))
		if not character.is_available:
			continue
		assert_not_null(character.comic)
		assert_gt(character.intro_phrases.size(), 1, "to fight against itself")
		for phrase in character.intro_phrases:
			_check_phrase(phrase, bubble, Vector2(780, 330))
		_check_phrase(character.finish_phrase, finish, Vector2(1800, 420))
		_check_phrase(character.win_phrase, winner, Vector2(780, 300))
	_check_phrase(ComicStart.TEXT, _load_looks("start", "start"), Vector2(1400, 220))


func test_two_equal_fighters_do_not_say_the_same() -> void:
	for i in 30:
		var phrases := ComicEffects.choose_taunts([WOLF, WOLF])
		assert_ne(phrases[0], phrases[1])


func test_they_challenge_each_other_before_the_first_round() -> void:
	var scene := await _open_after_entrance()
	var comic: ComicEffects = scene.get_node("%Comic")
	var music: Conductor = scene.get_node("%Music")
	assert_true(comic.is_taunting())
	assert_true(scene.get_node("%Comic/PlayerBubble").visible)
	assert_false(scene.get_node("%Comic/RivalBubble").visible, "it waits for its turn")
	assert_false(scene.get_node("%Banner").visible)
	assert_false(music.playing)
	await wait_seconds(ComicEffects.TAUNT_TIME)
	assert_true(scene.get_node("%Comic/RivalBubble").visible)
	await wait_seconds(ComicEffects.TAUNT_TIME + 0.1)
	assert_false(comic.is_taunting())
	assert_false(scene.get_node("%Comic/PlayerBubble").visible)
	assert_true(scene.get_node("%Banner").visible)
	assert_true(music.playing)
	assert_eq(scene._state.phase, FightState.Phase.INTRO)


func test_any_button_skips_the_challenges_once() -> void:
	var scene := await _open_after_entrance()
	var event := InputEventKey.new()
	event.keycode = KEY_X
	event.pressed = true
	scene._unhandled_input(event)
	assert_false((scene.get_node("%Comic") as ComicEffects).is_taunting())
	assert_true((scene.get_node("%Music") as Conductor).playing)
	await wait_process_frames(3)
	assert_false((scene.get_node("%Comic") as ComicEffects).is_taunting())


func test_a_restart_or_practice_also_ends_the_challenges() -> void:
	for method: StringName in [&"_reset", &"_switch_practice"]:
		var scene := await _open_after_entrance()
		scene.call(method)
		assert_false((scene.get_node("%Comic") as ComicEffects).is_taunting())
		await wait_process_frames(3)
		assert_eq(scene._is_training(), method == &"_switch_practice")
		assert_false(scene.get_node("%Comic/PlayerBubble").visible)


func test_the_burst_starts_every_round() -> void:
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	var start: ComicStart = scene.get_node("%Comic/Start")
	var state := FightSimulation.create_state()
	for round_number: int in [1, 2, 3]:
		state.round_number = round_number
		state.phase = FightState.Phase.INTRO
		start.show_state(state)
		assert_false(start.visible)
		state.phase = FightState.Phase.FIGHT
		state.phase_steps = MatchRules.ROUND_STEPS
		start.show_state(state)
		assert_true(start.visible)
		state.phase_steps -= ComicStart.STEPS
		start.show_state(state)
		assert_false(start.visible)


func test_only_the_hit_that_wins_the_match_stops_the_fight() -> void:
	for case: Array in [[0, 2, false], [1, 0, false], [1, 2, true]]:
		var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		await wait_physics_frames(2)
		var state: FightState = scene._state
		state.phase = FightState.Phase.FIGHT
		state.phase_steps = 1000
		state.fighters[0].rounds_won = case[0]
		state.fighters[0].attack = case[1]
		state.fighters[1].health = 0
		await wait_physics_frames(3)
		var comic: ComicEffects = scene.get_node("%Comic")
		assert_eq(comic.is_finish_open(), case[2], str(case))
		if not case[2]:
			continue
		var before := state.to_array()
		await wait_seconds(ComicFinish.TIME * 0.6)
		assert_eq(state.to_array(), before, "nothing moves meanwhile")
		await wait_seconds(ComicFinish.TIME * 0.6)
		assert_false(comic.is_finish_open())
		assert_not_null(scene._finish, "then the slow motion")


func test_the_winner_has_its_colors() -> void:
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	var comic: ComicEffects = scene.get_node("%Comic")
	var figure: Sprite2D = scene.get_node("%Comic/WinnerSide/WinnerPanel/WinnerFigure")
	for winner in 2:
		comic.open_winner(winner)
		assert_eq((figure.get_parent() as Sprite2D).frame, winner)
		var is_alternate: bool = figure.material.get_shader_parameter("alternate")
		assert_eq(is_alternate, winner == 1)
	comic.clear()
	assert_false(scene.get_node("%Comic/WinnerSide").visible)


func _open_after_entrance() -> Node2D:
	MatchSetup.stage = STAGE
	MatchSetup.give_stage_view(STAGE.scene.instantiate())
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	scene._entrance.advance(MatchEntrance.TIME)
	await wait_process_frames(2)
	return scene


func _load_looks(big: String, small: String) -> Array[ComicLook]:
	return [load("res://data/comic/%s.tres" % big), load("res://data/comic/%s.tres" % small)]


func _check_phrase(phrase: String, looks: Array[ComicLook], room: Vector2) -> void:
	assert_ne(phrase, "")
	assert_lt(ComicText.get_phrase_height(phrase, looks[0], looks[1]), room.y, phrase)
	for line in phrase.split("\n"):
		var is_big := line.begins_with(ComicText.BIG_MARK)
		var look := looks[0] if is_big else looks[1]
		var text := line.trim_prefix(ComicText.BIG_MARK)
		assert_lt(ComicText.get_width(text, look), room.x, text)
		for letter in text:
			assert_true(look.font.has_letter(letter), letter)

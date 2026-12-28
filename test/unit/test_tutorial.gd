extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const PIG: CharacterData = preload("res://data/characters/pig.tres")
const FARM: StageData = preload("res://data/stages/farm.tres")
const ON_TIME := BeatJudge.Timing.ON_TIME
const HIT := FightEvent.Type.HIT

var _tutorial: Tutorial
var _before: FightState
var _after: FightState


func before_each() -> void:
	MatchSetup.clear()
	_tutorial = Tutorial.new()
	_tutorial.start()
	_before = FightSimulation.create_state()
	_after = _before.copy()


func after_each() -> void:
	MatchSetup.clear()
	get_tree().paused = false


func test_moving_asks_for_walking_running_and_jumping() -> void:
	_advance()
	assert_eq(_tutorial.progress, 0)
	_after.fighters[0].x += 500
	_advance()
	_advance()
	assert_eq(_tutorial.progress, 1, "walking counts once")
	_after.fighters[0].running = true
	_advance()
	assert_eq(_tutorial.progress, 2)
	_after = _before.copy()
	_after.fighters[0].on_floor = false
	_after.fighters[0].velocity_y = 100
	_advance()
	assert_eq(_tutorial.progress, 2, "falling is not a jump")
	_after.fighters[0].velocity_y = -100
	_advance()
	assert_true(_tutorial.is_resting())


func test_both_attacks_have_to_connect() -> void:
	_go_to(Tutorial.Step.ATTACK)
	_advance([_event(HIT, 0, 1), _event(HIT, 0, 1), _event(HIT, 1, 2)])
	assert_eq(_tutorial.progress, 1, "the same one, and the one of the rival")
	_advance([_event(HIT, 0, 2)])
	assert_true(_tutorial.is_resting())


func test_four_attacks_on_time() -> void:
	_go_to(Tutorial.Step.ON_TIME)
	var late := _event(FightEvent.Type.PRESS, 0, 1)
	late.timing = BeatJudge.Timing.LATE
	var rival := _event(FightEvent.Type.PRESS, 1, 1)
	rival.timing = ON_TIME
	_advance([late, rival])
	assert_eq(_tutorial.progress, 0)
	for i in 4:
		assert_false(_tutorial.is_resting())
		var press := _event(FightEvent.Type.PRESS, 0, 1)
		press.timing = ON_TIME
		_advance([press, late])
	assert_true(_tutorial.is_resting())


func test_the_hits_of_the_combo_have_to_be_in_a_row() -> void:
	_go_to(Tutorial.Step.COMBO)
	for i in 2:
		_after.fighters[0].combo = i + 1
		_advance([_event(HIT, 0, 1)])
	assert_eq(_tutorial.progress, 2)
	_after.fighters[0].combo = 0
	var weak := _event(HIT, 0, 1)
	weak.is_weak = true
	_advance([weak])
	assert_eq(_tutorial.progress, 0, "it starts again")
	for i in 3:
		_after.fighters[0].combo = i + 1
		_advance([_event(HIT, 0, 1)])
	assert_true(_tutorial.is_resting())


func test_blocking_and_the_special_move() -> void:
	_go_to(Tutorial.Step.BLOCK)
	_advance([_event(FightEvent.Type.BLOCK, 0, 1), _event(HIT, 1, 1)])
	assert_eq(_tutorial.progress, 0)
	_advance([_event(FightEvent.Type.BLOCK, 1, 1)])
	assert_true(_tutorial.is_resting())
	watch_signals(_tutorial)
	for i in Tutorial.REST_STEPS:
		_advance()
	assert_eq(_tutorial.step, Tutorial.Step.SPECIAL, "the next one starts by itself")
	for i in 4:
		_advance([_event(HIT, 0, SpecialMove.ATTACK)])
	for i in Tutorial.REST_STEPS:
		_advance()
	assert_true(_tutorial.is_finished)
	assert_signal_emit_count(_tutorial, "finished", 1)
	_tutorial.skip()
	assert_signal_emit_count(_tutorial, "finished", 1)


func test_the_texts_fit() -> void:
	for step: Tutorial.Step in Tutorial.GOALS:
		for text: String in [Tutorial.TEXTS[step], Controls.fill(Tutorial.KEYS[step])]:
			assert_eq(TutorialPanel.get_fitting_scale(text), TutorialPanel.TEXT_SCALE, text)
			var width := MenuText.get_width(text, TutorialPanel.TEXT_SCALE)
			assert_lt(width, TutorialPanel.SIZE.x - TutorialPanel.COUNT_WIDTH * 2.0, text)
			for letter in text:
				assert_true(MenuText.FONT.has_char(letter.unicode_at(0)), letter)


func test_it_ignores_what_was_chosen_before() -> void:
	MatchSetup.player = PIG
	MatchSetup.stage = FARM
	MatchSetup.mode = FightSimulation.Mode.FREE
	var scene := _open()
	assert_eq(
		scene._characters.map(func(data: CharacterData) -> String: return data.title),
		["LOBO", "LOBO"]
	)
	assert_eq(scene.stage.resource_path, "res://data/stages/lava.tres")
	assert_eq(scene._simulation.mode, FightSimulation.Mode.MUSICAL)
	assert_eq(MatchSetup.player, PIG, "but it is kept for the next fight")


func test_each_step_prepares_the_fight() -> void:
	var scene := _open()
	var trainer: TrainingController = scene.get_node("%Trainer")
	assert_true(scene.get_node("%TutorialPanel").visible)
	assert_false(scene.get_node("%Practice").visible)
	for step: Tutorial.Step in Tutorial.GOALS:
		assert_eq(scene._tutorial.step, step)
		var attacks := trainer.mode == TrainingController.Mode.ATTACK
		assert_eq(attacks, step == Tutorial.Step.BLOCK)
		assert_eq(scene.get_node("%TimingMeter").visible, step >= Tutorial.Step.ON_TIME)
		if step == Tutorial.Step.SPECIAL:
			assert_eq(scene._state.fighters[0].meter, SpecialMove.FULL)
		_skip(scene)
	assert_true(scene._tutorial.is_finished)
	await wait_seconds(TutorialPanel.POP_TIME + TutorialPanel.END_DELAY + 0.2)
	var button: Button = scene.get_node("%TutorialFightButton")
	assert_true(button.is_visible_in_tree() and button.has_focus())


func test_it_can_be_played_with_the_keys() -> void:
	var scene := _open()
	var sender: GutInputSender = InputSender.new(Input)
	sender.action_down("move_right")
	await wait_physics_frames(5)
	sender.action_up("move_right")
	await wait_physics_frames(2)
	sender.action_down("move_right")
	await wait_physics_frames(5)
	sender.action_down("jump")
	await wait_physics_frames(3)
	sender.release_all()
	sender.clear()
	assert_true(scene._tutorial.is_resting())


func test_blocking_and_the_claws_can_be_done_with_the_keys() -> void:
	var scene := _open()
	var sender: GutInputSender = InputSender.new(Input)
	while scene._tutorial.step != Tutorial.Step.BLOCK:
		_skip(scene)
	_get_close(scene)
	sender.action_down("block")
	await wait_until(func() -> bool: return scene._tutorial.is_resting(), 3.0)
	assert_true(scene._tutorial.is_resting(), "blocked")
	sender.action_up("block")
	await wait_physics_frames(30)
	_skip(scene)
	_get_close(scene)
	for i in 14:
		var action := "attack_3" if i % 2 == 0 else "attack_3_other"
		sender.action_down(action)
		await wait_physics_frames(3)
		sender.action_up(action)
		await wait_physics_frames(3)
		if scene._tutorial.is_resting():
			break
	assert_true(scene._tutorial.is_resting(), "four scratches")
	assert_eq(scene._tutorial.step, Tutorial.Step.SPECIAL)
	sender.release_all()
	sender.clear()


func test_restarting_and_leaving_it() -> void:
	var scene := _open()
	_skip(scene)
	scene._reset()
	assert_eq(scene._tutorial.step, Tutorial.Step.MOVE)
	scene._switch_practice()
	assert_null(scene._tutorial)
	assert_false(scene.get_node("%TutorialPanel").visible)
	assert_false(scene._is_training())
	assert_true(scene.get_node("%TimingMeter").visible)
	scene._switch_practice()
	assert_true(scene.get_node("%Practice").visible, "a normal practice")
	assert_false(MatchSetup.is_tutorial)


func _open() -> Node2D:
	MatchSetup.is_practice = true
	MatchSetup.is_tutorial = true
	return add_child_autofree(FIGHT_SCENE.instantiate())


func _get_close(scene: Node2D) -> void:
	var fighters: Array[FighterState] = scene._state.fighters
	fighters[0].x = fighters[1].x - FightSimulation.BODY_WIDTH - 500


func _skip(scene: Node2D) -> void:
	var event := InputEventAction.new()
	event.action = &"tutorial_skip"
	event.pressed = true
	scene._unhandled_input(event)


func _go_to(step: Tutorial.Step) -> void:
	while _tutorial.step != step:
		_tutorial.skip()


func _event(type: FightEvent.Type, fighter: int, attack: int) -> FightEvent:
	var event := FightEvent.new(type, fighter)
	event.attack = attack
	return event


func _advance(events: Array[FightEvent] = []) -> void:
	_tutorial.advance(_before, _after, events)

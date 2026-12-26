extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")

var _scene: Node2D
var _sender: GutInputSender = InputSender.new(Input)


func before_each() -> void:
	_scene = FIGHT_SCENE.instantiate()
	add_child_autofree(_scene)
	await _press("training_rival")
	await wait_physics_frames(2)


func after_each() -> void:
	_sender.release_all()
	_sender.clear()


func test_the_menu_opens_it() -> void:
	var menu_script: Script = load("res://src/ui/main_menu.gd")
	var path: String = menu_script.get_script_constant_map()["FIGHT_SCENE"]
	assert_eq(path, FIGHT_SCENE.resource_path)


func test_moves_the_player_and_not_the_rival() -> void:
	var player: Node2D = _scene.get_node("%PlayerView")
	var rival: Node2D = _scene.get_node("%RivalView")
	var start := player.position.x
	var rival_start := rival.position.x
	_sender.action_down("move_right")
	await wait_physics_frames(10)
	assert_gt(player.position.x, start)
	assert_eq(rival.position.x, rival_start)


func test_shows_the_timing_of_each_attack() -> void:
	for i in 3:
		_sender.action_down("attack_%d" % (i + 1))
		await wait_physics_frames(3)
		assert_string_starts_with(_scene.get_node("%HitLabel").text, "GOLPE %d" % (i + 1))
	assert_eq(_scene.get_node("%TimingMeter").get_hit_count(), 3)


func test_calibration_changes_the_measure() -> void:
	_sender.action_down("calibration_up")
	await wait_process_frames(2)
	assert_eq(_scene.get_node("%Player").calibration_ms, 5)
	for i in 2:
		_sender.action_down("calibration_down").action_up("calibration_down")
		await wait_process_frames(2)
	assert_eq(_scene.get_node("%Player").calibration_ms, -5)


func test_changes_what_the_rival_does() -> void:
	var trainer: TrainingController = _scene.get_node("%Trainer")
	assert_false(trainer.take_command().block)
	await _press("training_rival")
	assert_true(trainer.take_command().block)
	await _press("training_rival")
	trainer.conductor.beat.emit(1)
	assert_eq(trainer.take_command().attack, 1)
	assert_eq(trainer.take_command().attack, 0, "once per beat")
	await _press("training_rival")
	assert_string_starts_with(_scene.get_node("%Banner").text, "ROUND 1", "back to the CPU")


func test_the_music_enters_each_round_at_its_moment() -> void:
	var music: Conductor = _scene.get_node("%Music")
	await _press("training_rival", 3)
	assert_almost_eq(music.get_beat_position(), 0.0, 0.7, "first round")
	var start := FightEvent.new(FightEvent.Type.ROUND_START, FightState.NOBODY)
	_scene._show_event(start)
	await wait_process_frames(2)
	assert_almost_eq(music.get_beat_position(), 60.0, 0.7, "a bar before the drop")


func test_the_end_menu_starts_a_rematch() -> void:
	await _press("training_rival", 3)
	var state: FightState = _scene._state
	state.phase = FightState.Phase.MATCH_END
	state.round_winner = 0
	await wait_process_frames(2)
	assert_eq(_scene.get_node("%Banner").text, "GANA JUGADOR")
	var button: Button = _scene.get_node("%RematchButton")
	assert_true(button.is_visible_in_tree() and button.has_focus())
	button.pressed.emit()
	await wait_process_frames(2)
	assert_false(button.is_visible_in_tree())
	assert_string_starts_with(_scene.get_node("%Banner").text, "ROUND 1")


func test_blocks_while_the_key_is_held() -> void:
	var player: PlayerController = _scene.get_node("%Player")
	_sender.action_down("block")
	await wait_process_frames(2)
	assert_true(player.take_command().block)
	_sender.action_up("block")
	await wait_process_frames(2)
	assert_false(player.take_command().block)


func test_reset_puts_everybody_back() -> void:
	var player: Node2D = _scene.get_node("%PlayerView")
	var start := player.position.x
	_sender.action_down("move_right")
	await wait_physics_frames(10)
	_sender.action_up("move_right")
	await _press("training_reset")
	await wait_physics_frames(3)
	assert_eq(player.position.x, start)


func _press(action: String, times := 1) -> void:
	for i in times:
		_sender.action_down(action).action_up(action)
		await wait_process_frames(2)

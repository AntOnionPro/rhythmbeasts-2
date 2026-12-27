extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
## Enough for the count, that takes up to 3.6 beats.
const COUNT_WAIT := 4.0

var _scene: Node2D
var _pause: PauseMenu


func before_each() -> void:
	MatchSetup.clear()
	_scene = FIGHT_SCENE.instantiate()
	add_child_autofree(_scene)
	_pause = _scene.get_node("%PauseMenu")
	await wait_physics_frames(3)


func after_each() -> void:
	get_tree().paused = false


func test_escape_stops_the_fight_and_the_music() -> void:
	await _press_escape()
	assert_true(get_tree().paused)
	assert_eq(_pause.step, PauseMenu.Step.OPEN)
	assert_true(_pause.get_node("%ContinueOption").has_focus())
	assert_false(_scene.get_node("%Banner").visible)
	var steps: int = _scene._state.phase_steps
	var music: Conductor = _scene.get_node("%Music")
	var position := music.get_playback_position()
	await _wait(0.4)
	assert_eq(_scene._state.phase_steps, steps)
	assert_almost_eq(music.get_playback_position(), position, 0.05)
	assert_almost_eq(_pause.zoom, PauseMenu.AWAY_ZOOM, 0.001)


func test_goes_on_from_the_same_place_after_the_count() -> void:
	await _press_escape()
	await _wait(0.4)
	var music: Conductor = _scene.get_node("%Music")
	var position := music.get_playback_position()
	var steps: int = _scene._state.phase_steps
	_pause.resume()
	await _wait(0.1)
	assert_true(get_tree().paused, "it counts first")
	assert_eq(_pause.get_node("%Number").text, "3")
	var seen := {}
	var waited := 0.0
	while get_tree().paused and waited < COUNT_WAIT:
		seen[_pause.get_node("%Number").text] = true
		position = music.get_playback_position()
		await get_tree().process_frame
		waited += get_process_delta_time()
	assert_eq(seen.keys(), ["3", "2", "1"])
	assert_false(get_tree().paused)
	assert_almost_eq(_pause.zoom, 1.0, 0.02)
	assert_almost_eq(music.get_playback_position(), position, 0.1)
	assert_almost_eq(float(_scene._state.phase_steps), float(steps), 3.0)


func test_escape_during_the_count_opens_it_again() -> void:
	await _press_escape()
	_pause.resume()
	await _wait(0.1)
	await _press_escape()
	assert_eq(_pause.step, PauseMenu.Step.OPEN)
	await _wait(2.5)
	assert_true(get_tree().paused, "the count was forgotten")


func test_the_options_start_something_else() -> void:
	await _press_escape()
	_pause.get_node("%PracticeOption").pressed.emit()
	assert_false(get_tree().paused)
	assert_eq(_scene._state.phase, FightState.Phase.TRAINING)
	await _press_escape()
	assert_eq(_pause.get_node("%PracticeOption").text, PauseMenu.FIGHT_TEXT)
	_pause.get_node("%PracticeOption").pressed.emit()
	assert_eq(_scene._state.phase, FightState.Phase.INTRO)
	_scene._state.fighters[0].health = 10
	await _press_escape()
	_pause.get_node("%RestartOption").pressed.emit()
	assert_eq(_scene._state.fighters[0].health, FighterState.MAX_HEALTH)


func test_the_keys_of_the_pause_are_not_attacks() -> void:
	await _press_escape()
	for action: StringName in [&"attack_1", &"jump", &"ui_accept"]:
		_send(action)
	await get_tree().process_frame
	var command: FighterCommand = _scene.get_node("%Player").take_command()
	assert_eq(command.attack, 0)
	assert_false(command.jump)


func test_leaving_the_window_stops_the_fight() -> void:
	_scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(get_tree().paused)
	assert_eq(_pause.step, PauseMenu.Step.OPEN)


func test_the_stage_covers_what_the_pause_shows() -> void:
	var base: Sprite2D = _scene._stage_view.get_node("%Base")
	await _press_escape()
	await _wait(0.5)
	var seen := base.get_global_transform() * base.get_rect()
	for size: Vector2 in [Vector2(1920, 1080), Vector2(1920, 1200), Vector2(2520, 1080)]:
		assert_true(seen.encloses(Rect2(Vector2.ZERO, size)), "%s in %s" % [size, seen])


func _press_escape() -> void:
	_send(&"ui_cancel")
	await get_tree().process_frame
	await get_tree().process_frame


func _send(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()


## The timers of GUT stop with the pause.
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout

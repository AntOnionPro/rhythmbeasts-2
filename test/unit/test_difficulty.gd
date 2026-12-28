extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const SELECT_SCENE := preload("res://src/ui/select/select_screen.tscn")
const EASY := 0
const HARD := 2


func before_each() -> void:
	MatchSetup.clear()
	Settings.set_difficulty(Settings.NORMAL)


func after_all() -> void:
	MatchSetup.clear()
	Settings.set_difficulty(Settings.NORMAL)


func test_they_go_from_the_easiest_to_the_hardest() -> void:
	var windows: Array = []
	for i in Settings.DIFFICULTIES.size():
		var data := Settings.DIFFICULTIES[i]
		windows.append(data.window_ms)
		if i:
			var easier := Settings.DIFFICULTIES[i - 1].cpu
			assert_gt(data.cpu.aggression, easier.aggression)
			assert_gt(data.cpu.defense, easier.defense)
			assert_lt(data.cpu.timing_error_ms, easier.timing_error_ms)
	assert_eq(windows, [120, 80, 50])


func test_only_the_window_of_the_player_changes() -> void:
	for difficulty in Settings.DIFFICULTIES.size():
		Settings.set_difficulty(difficulty)
		var window := Settings.get_difficulty().window_ms
		var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
		scene.set_physics_process(false)
		assert_eq(scene.get_node("%TimingMeter").window_ms, window)
		assert_eq(scene.get_node("%Cpu").data, Settings.get_difficulty().cpu)
		var beat_ms := roundi(scene.song.get_beat_time(0) * 1000.0)
		for late: int in [49, 52, 79, 82, 118, 122]:
			var timings := _press_both(scene._simulation, beat_ms + late)
			assert_eq(timings[0] == BeatJudge.Timing.ON_TIME, late <= window, "player %d" % late)
			assert_eq(timings[1] == BeatJudge.Timing.ON_TIME, late <= 80, "cpu %d" % late)


func test_it_is_chosen_with_the_rival() -> void:
	var screen: Control = add_child_autofree(SELECT_SCENE.instantiate())
	var picker: DifficultyPicker = screen.get_node("%Difficulty")
	_press(screen, "jump")
	assert_eq(Settings.difficulty, Settings.NORMAL, "only with the rival")
	assert_false(picker.visible)
	_press(screen, "ui_accept")
	assert_true(picker.visible)
	for step: Array in [["jump", HARD], ["ui_up", HARD], ["move_down", 1], ["ui_down", EASY]]:
		_press(screen, step[0])
		assert_eq(Settings.difficulty, step[1], step[0])
	picker.picked.emit(HARD)
	assert_eq(Settings.difficulty, HARD)
	_press(screen, "ui_accept")
	assert_eq(screen.phase, screen.Phase.VERSUS)
	assert_eq(screen.get_node("%RivalTag").text, "CPU: DIFÍCIL")


func test_the_mouse_finds_each_one() -> void:
	var picker: DifficultyPicker = autofree(DifficultyPicker.new())
	picker.size = Vector2(600, 44)
	add_child(picker)
	watch_signals(picker)
	for i in Settings.DIFFICULTIES.size():
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = Vector2(picker._get_middle(i), 20)
		picker._gui_input(click)
		assert_signal_emitted_with_parameters(picker, "picked", [i])


func test_it_is_remembered() -> void:
	Settings.set_difficulty(HARD)
	Settings.difficulty = EASY
	Settings.restore()
	assert_eq(Settings.difficulty, HARD)
	Settings.set_difficulty(99)
	assert_eq(Settings.difficulty, HARD)


func test_the_pause_shows_it() -> void:
	Settings.set_difficulty(EASY)
	var pause: PauseMenu = add_child_autofree(load("res://src/fight/pause_menu.tscn").instantiate())
	pause.open(0.0, 0.5, false)
	get_tree().paused = false
	assert_eq(pause.get_node("%DifficultyLabel").text, "DIFICULTAD: FÁCIL")


func _press_both(simulation: FightSimulation, song_ms: int) -> Array:
	var state := FightSimulation.create_state()
	var commands: Array[FighterCommand] = []
	for i in 2:
		var command := FighterCommand.new()
		command.attack = 1
		command.attack_song_ms = song_ms
		commands.append(command)
	return simulation.advance(state, commands).map(
		func(event: FightEvent) -> BeatJudge.Timing: return event.timing
	)


func _press(screen: Control, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	screen._unhandled_input(event)

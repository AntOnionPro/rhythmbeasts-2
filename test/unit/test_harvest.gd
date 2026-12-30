extends GutTest

const HARVEST_SCENE := preload("res://src/story/harvest/harvest_screen.tscn")
const STORY_SCENE := preload("res://src/ui/story/story_screen.tscn")
const BPM := 150.0

var _game: HarvestGame


func before_each() -> void:
	_game = HarvestGame.new(BPM)


func test_the_notes_go_forward_and_start_one_kick_at_a_time() -> void:
	var seen: Array[int] = []
	var previous := 0
	for i in HarvestChart.NOTES.size():
		var note := HarvestChart.NOTES[i]
		assert_gt(note.x, previous)
		if note.y not in seen:
			assert_gte(note.x - previous, 4, "there is time to see a new kick")
			seen.append(note.y)
		previous = note.x
	assert_eq(seen, [0, 1, 2, 3] as Array[int])
	assert_lt(previous, HarvestChart.FALL_BEAT)


func test_kim_never_goes_back_and_arrives_in_time() -> void:
	var last := HarvestChart.START
	for i in 1100:
		var walk := HarvestChart.get_walk(i / 10.0)
		assert_gte(walk, last - 0.001)
		last = walk
	for i in HarvestChart.NOTES.size():
		var beat := float(HarvestChart.NOTES[i].x)
		assert_almost_eq(HarvestChart.get_walk(beat), HarvestChart.get_station(i), 0.01)


func test_each_moment_has_its_result() -> void:
	var note := HarvestChart.NOTES[0]
	var cases: Dictionary[float, HarvestGame.Result] = {
		0.0: HarvestGame.Result.PERFECT,
		-0.05: HarvestGame.Result.PERFECT,
		0.1: HarvestGame.Result.GOOD,
		-0.1: HarvestGame.Result.GOOD,
		-0.2: HarvestGame.Result.EARLY,
	}
	for seconds in cases:
		var game := HarvestGame.new(BPM)
		assert_eq(game.press(note.y, note.x + seconds * BPM / 60.0), 0)
		assert_eq(game.results[0], cases[seconds], str(seconds))


func test_a_kick_far_from_any_cane_does_nothing() -> void:
	assert_eq(_game.press(HarvestChart.Kick.LOW, 2.0), -1)
	assert_eq(_game.get_next(), 0)


func test_the_wrong_kick_fails_and_ends_the_streak() -> void:
	_game.press(HarvestChart.Kick.LOW, HarvestChart.NOTES[0].x)
	assert_eq(_game.streak, 1)
	_game.press(HarvestChart.Kick.SPIN, HarvestChart.NOTES[1].x)
	assert_eq(_game.results[1], HarvestGame.Result.WRONG)
	assert_eq(_game.streak, 0)
	assert_eq(_game.best_streak, 1)


func test_a_cane_that_nobody_kicks_is_missed() -> void:
	assert_eq(_game.pass_time(HarvestChart.NOTES[0].x + 0.2), -1)
	assert_eq(_game.pass_time(HarvestChart.NOTES[0].x + 0.4), 0)
	assert_eq(_game.results[0], HarvestGame.Result.LATE)


func test_somebody_speaks_at_the_end_however_it_went() -> void:
	var worst := HarvestResults.get_words(_game)
	for note in HarvestChart.NOTES:
		_game.press(note.y, note.x)
	assert_eq(_game.count_perfect(), HarvestChart.NOTES.size())
	assert_ne(HarvestResults.get_words(_game), worst)
	assert_ne(worst, "")


func test_the_whole_harvest_with_and_without_kicks() -> void:
	for plays: bool in [true, false]:
		var screen: HarvestScreen = HARVEST_SCENE.instantiate()
		add_child_autofree(screen)
		screen.set_process(false)
		for i in 440:
			var beat := i / 4.0
			var next := screen.game.get_next()
			if plays and next >= 0 and beat >= HarvestChart.NOTES[next].x:
				screen.press(HarvestChart.NOTES[next].y, beat)
			screen.show_beat(beat)
			if i % 8 == 0:
				await wait_process_frames(1)
		assert_eq(screen.game.count_cut(), HarvestChart.NOTES.size() if plays else 0)
		assert_eq(screen.game.get_next(), -1)
		assert_true(screen.get_node("%Results").visible)


func test_the_keys_of_the_fights_kick() -> void:
	var screen: HarvestScreen = HARVEST_SCENE.instantiate()
	add_child_autofree(screen)
	screen.set_process(false)
	var sounds: SoundPlayer = screen.get_node("%Sounds")
	watch_signals(sounds)
	for action in HarvestChart.ACTIONS:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = true
		screen._unhandled_input(event)
	assert_signal_emit_count(sounds, "played", 4, "there is no cane yet, so they hit the air")


func test_coming_back_starts_in_the_map() -> void:
	StoryScreen.starts_in_map = true
	var screen: StoryScreen = STORY_SCENE.instantiate()
	add_child_autofree(screen)
	assert_true(screen.is_skipped)
	assert_gte(screen.time, StoryIntro.END_TIME)
	assert_false(StoryScreen.starts_in_map, "only once")


func test_only_nohara_has_something_to_play() -> void:
	var screen: StoryScreen = STORY_SCENE.instantiate()
	add_child_autofree(screen)
	var map: StoryMap = screen.get_node("%Map")
	for zone in map.zones:
		assert_eq(zone.scene != "", zone.title == "NOHARA", zone.title)
		if zone.scene:
			assert_true(ResourceLoader.exists(zone.scene))

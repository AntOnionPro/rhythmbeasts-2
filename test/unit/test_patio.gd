extends GutTest

const PATIO_SCENE := preload("res://src/story/patio/patio_screen.tscn")

var _screen: PatioScreen


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_screen = PATIO_SCENE.instantiate()
	add_child_autofree(_screen)
	_screen.set_process(false)


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func test_each_new_key_comes_alone_and_it_lasts_twenty_seconds() -> void:
	var seen: Array[int] = []
	var previous := PatioChart.START_BEAT
	for note in PatioChart.NOTES:
		assert_gt(note.x, previous)
		if note.y not in seen:
			assert_gte(note.x - previous, 3, "there is time to see it")
			seen.append(note.y)
		previous = note.x
	assert_eq(seen, [0, 1, 2, 3] as Array[int])
	var seconds := (PatioChart.END_BEAT - PatioChart.START_BEAT) * 60.0 / _screen.song.bpm
	assert_between(seconds, 18.0, 22.0)
	assert_almost_eq(PatioView.SECONDS, 60.0 / _screen.song.bpm, 0.001)


func test_bo_never_claps_on_time() -> void:
	for clap in PatioChart.CLAPS:
		assert_between(fmod(clap, 1.0), 0.29, 0.81, str(clap))


func test_a_bamboo_goes_from_the_hand_to_the_staff() -> void:
	for key in PatioView.HITS.size():
		assert_eq(PatioView.get_flight(key, PatioChart.FLIGHT), PatioView.HAND)
		assert_eq(PatioView.get_flight(key, 0.0), PatioView.HITS[key])


func test_the_practice_ends_with_and_without_hits() -> void:
	for plays: bool in [true, false]:
		_screen.start()
		var beat := float(PatioChart.START_BEAT)
		while not _screen._has_ended:
			beat += 0.125
			var next := _screen.game.get_next()
			if plays and next >= 0 and beat >= PatioChart.NOTES[next].x:
				_screen.press(PatioChart.NOTES[next].y as HarvestChart.Kick, beat)
			_screen.show_beat(beat)
			if int(beat * 8.0) % 8 == 0:
				await wait_process_frames(1)
		assert_eq(_screen.game.count_cut(), PatioChart.NOTES.size() if plays else 0)
		assert_true(Progress.is_done(PatioScreen.PART))

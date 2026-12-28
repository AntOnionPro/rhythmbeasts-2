extends GutTest

const LENGTH := 10.0
const LOOP_START := 0.5
const FIRST_BEAT := 0.25
const BPM := 120.0

var _clock: SongClock


func before_each() -> void:
	_clock = SongClock.new(LENGTH, LOOP_START, FIRST_BEAT, BPM)


func test_subtracts_the_delay() -> void:
	_clock.update(2.0, 0.25)
	assert_almost_eq(_clock.get_position(), 1.75, 0.0001)
	assert_almost_eq(_clock.get_beat(), 3.0, 0.0001)


func test_never_goes_backwards() -> void:
	_clock.update(2.0, 0.0)
	_clock.update(1.99, 0.0)
	assert_almost_eq(_clock.get_position(), 2.0, 0.0001)


func test_beats_continue_when_the_song_repeats() -> void:
	_clock.update(9.95, 0.0)
	var before := _clock.get_beat()
	_clock.update(0.75, 0.0)
	assert_almost_eq(_clock.get_position(), 0.75, 0.0001)
	assert_gt(_clock.get_beat(), before)
	assert_almost_eq(fposmod(_clock.get_beat(), 1.0), 0.0, 0.0001, "keeps the beat of the audio")


func test_the_end_is_still_heard_after_the_loop() -> void:
	_clock.update(9.9, 0.1)
	_clock.update(0.55, 0.1)
	assert_almost_eq(_clock.get_position(), 9.95, 0.0001)


func test_counts_several_repetitions() -> void:
	var last := -INF
	for i in 3:
		for playback: float in [0.75, 5.0, 9.9]:
			_clock.update(playback, 0.0)
			assert_almost_eq(_clock.get_position(), playback, 0.0001)
			assert_gt(_clock.get_beat(), last)
			last = _clock.get_beat()


func test_seeking_back_is_not_a_repetition() -> void:
	_clock.update(6.0, 0.0)
	_clock.update(2.25, 0.0)
	assert_almost_eq(_clock.get_position(), 2.25, 0.0001)
	assert_almost_eq(_clock.get_beat(), 4.0, 0.0001)

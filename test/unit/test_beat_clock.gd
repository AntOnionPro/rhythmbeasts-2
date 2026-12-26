extends GutTest


func test_seconds_per_beat() -> void:
	assert_almost_eq(BeatClock.seconds_per_beat(120.0), 0.5, 0.0001)
	assert_almost_eq(BeatClock.seconds_per_beat(60.0), 1.0, 0.0001)


func test_seconds_per_beat_with_invalid_bpm() -> void:
	assert_eq(BeatClock.seconds_per_beat(0.0), 0.0)
	assert_eq(BeatClock.seconds_per_beat(-10.0), 0.0)

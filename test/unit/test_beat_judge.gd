extends GutTest

const FIRST_BEAT_MS := 410
const WINDOW_MS := 80

var _judge: BeatJudge


func before_each() -> void:
	_judge = BeatJudge.new(120, FIRST_BEAT_MS, WINDOW_MS)


func test_window_limits_are_on_time() -> void:
	for beat_ms: int in [FIRST_BEAT_MS, FIRST_BEAT_MS + 500, FIRST_BEAT_MS + 60_000]:
		assert_eq(_judge.judge(beat_ms), BeatJudge.Timing.ON_TIME)
		assert_eq(_judge.judge(beat_ms - WINDOW_MS), BeatJudge.Timing.ON_TIME)
		assert_eq(_judge.judge(beat_ms + WINDOW_MS), BeatJudge.Timing.ON_TIME)


func test_outside_the_window() -> void:
	assert_eq(_judge.judge(FIRST_BEAT_MS + 500 - WINDOW_MS - 1), BeatJudge.Timing.EARLY)
	assert_eq(_judge.judge(FIRST_BEAT_MS + 500 + WINDOW_MS + 1), BeatJudge.Timing.LATE)


func test_offset_to_the_closest_beat() -> void:
	assert_eq(_judge.get_offset_ms(FIRST_BEAT_MS + 500), 0)
	assert_eq(_judge.get_offset_ms(FIRST_BEAT_MS + 530), 30)
	assert_eq(_judge.get_offset_ms(FIRST_BEAT_MS + 470), -30)
	assert_eq(_judge.get_offset_ms(FIRST_BEAT_MS - 100), -100)


func test_beats_with_decimals_do_not_drift() -> void:
	# At 140 BPM a beat lasts 428.57 ms: 280 beats are exactly two minutes.
	var judge := BeatJudge.new(140, FIRST_BEAT_MS, WINDOW_MS)
	assert_eq(judge.get_offset_ms(FIRST_BEAT_MS + 120_000), 0)
	assert_eq(judge.judge(FIRST_BEAT_MS + 120_000 + WINDOW_MS), BeatJudge.Timing.ON_TIME)
	assert_eq(judge.judge(FIRST_BEAT_MS + 120_000 + WINDOW_MS + 1), BeatJudge.Timing.LATE)


func test_songs_with_half_a_bpm_do_not_drift() -> void:
	# 301 beats at 150.5 BPM are exactly two minutes.
	var judge := BeatJudge.new(150.5, FIRST_BEAT_MS, WINDOW_MS)
	assert_eq(judge.get_offset_ms(FIRST_BEAT_MS + 120_000), 0)
	assert_eq(judge.get_beat(FIRST_BEAT_MS + 120_000), 301)

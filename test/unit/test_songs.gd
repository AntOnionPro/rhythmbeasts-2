extends GutTest

const FOLDER := "res://data/songs"
## Faster songs would flash more than three times per second.
const MAX_BPM := 180.0


func test_every_song_has_valid_data() -> void:
	var files := DirAccess.get_files_at(FOLDER)
	assert_gt(files.size(), 0)
	for file in files:
		var song := load(FOLDER.path_join(file)) as SongData
		assert_not_null(song.stream, file)
		assert_between(song.bpm, 60.0, MAX_BPM, file)
		assert_between(song.first_beat, 0.0, BeatClock.seconds_per_beat(song.bpm), file)
		assert_gt(song.intense_parts.size(), 0, file)
		var previous_end := 0
		for part in song.intense_parts:
			assert_gt(part.x, previous_end, file)
			assert_gt(part.y, part.x, file)
			previous_end = part.y
		# It must be dark again before the next song.
		var dark_at := song.get_beat_time(previous_end) + MenuTimeline.FADE_OUT_TIME
		assert_lt(dark_at, song.stream.get_length(), file)
		for beat: int in [song.first_round_beat, song.next_rounds_beat]:
			assert_between(song.get_beat_time(beat), 0.0, song.stream.get_length(), file)

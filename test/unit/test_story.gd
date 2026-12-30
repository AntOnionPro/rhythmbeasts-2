extends GutTest

const STORY_SCENE := preload("res://src/ui/story/story_screen.tscn")
const TOWNS: Array[String] = ["ATENAS", "NOHARA", "CATANIA", "CORN VALLEY"]

var _screen: StoryScreen
var _map: StoryMap
var _pause: StoryPause


func before_each() -> void:
	_screen = STORY_SCENE.instantiate()
	add_child_autofree(_screen)
	_screen.set_process(false)
	_map = _screen.get_node("%Map")
	_pause = _screen.get_node("%StoryPause")
	await wait_process_frames(2)


func after_each() -> void:
	get_tree().paused = false


func test_the_introduction_ends_in_the_map() -> void:
	assert_true(_screen.get_node("%Intro").visible)
	for i in 100:
		_screen.show_time((StoryIntro.END_TIME - StoryIntro.FALL_TIME) * i / 100.0)
		await wait_process_frames(1)
		assert_false(_map.visible)
	var last := _map.size.y
	for i in 10:
		_screen.show_time(StoryIntro.END_TIME - StoryIntro.FALL_TIME * (0.95 - i * 0.1))
		await wait_process_frames(1)
		assert_true(_map.visible, "the camera goes down to it")
		assert_lte(_map.position.y, last)
		last = _map.position.y
	_screen.show_time(StoryIntro.END_TIME)
	assert_eq(_map.position, Vector2.ZERO)
	assert_false(_screen.get_node("%Intro").visible)
	assert_true(_map.visible)
	assert_false(_map.is_open, "the narrator goes on")
	_screen.show_time(StoryScreen.CHOICE_TIME)
	assert_true(_map.is_open)


func test_the_sentences_follow_each_other() -> void:
	var previous := 0.0
	for one in StoryNarration.SENTENCES:
		assert_gte(one[0], previous)
		var letters: float = (one[2] as String).length() / StoryNarration.LETTERS_PER_SECOND
		assert_gt(one[1] - one[0], letters + 0.5, "there is time to read it")
		assert_lte(AlbumText.wrap(one[2], StoryNarration.WIDTH).size(), 2)
		previous = one[1]
	assert_lt(previous, StoryScreen.CHOICE_TIME)


func test_there_are_twelve_lands_and_four_towns() -> void:
	assert_eq(_map.zones.size(), 12)
	var free := _map.zones.filter(func(zone: StoryZone) -> bool: return not zone.is_locked)
	var titles := free.map(func(zone: StoryZone) -> String: return zone.title)
	for town in TOWNS:
		assert_has(titles, town)
	assert_eq(titles.size(), TOWNS.size() + 1, "and the park")
	assert_eq(_map.get_node("%Padlocks").get_child_count(), 7)
	for zone: StoryZone in free:
		assert_ne(zone.text, "", zone.title)


func test_every_land_can_be_reached_with_the_keyboard() -> void:
	_open_map()
	var seen: Array[StoryZone] = [_map.get_next(Vector2.RIGHT)]
	assert_eq(seen[0].title, "ATENAS")
	var i := 0
	while i < seen.size():
		_map.selected = seen[i]
		for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var next := _map.get_next(direction)
			if next not in seen:
				seen.append(next)
		i += 1
	assert_eq(seen.size(), _map.zones.size())


func test_the_mouse_finds_each_land() -> void:
	for case: Array in [
		[Vector2(140, 115), "ATENAS"],
		[Vector2(510, 100), "NOHARA"],
		[Vector2(110, 215), "CATANIA"],
		[Vector2(500, 230), "CORN VALLEY"],
		[Vector2(320, 175), "PARQUE CENTRAL"],
	]:
		assert_eq(_map.get_zone_at(case[0]).title, case[1])
	assert_null(_map.get_zone_at(Vector2(5, 355)), "the sea")
	assert_null(_map.get_zone_at(Vector2(-5, 700)), "out of the map")


func test_shows_the_sentence_of_the_selected_town() -> void:
	var name_label: Label = _map.get_node("%ZoneName")
	_map.select(_map.zones[1])
	assert_null(_map.selected, "it is not open yet")
	_open_map()
	assert_eq(name_label.text, StoryMap.ASK_TEXT)
	for zone in _map.zones:
		_map.select(zone)
		assert_eq(name_label.text, StoryMap.LOCKED_TITLE if zone.is_locked else zone.title)
		assert_true(_map.get_node("%Box").visible)
	_map.select(null)
	assert_eq(name_label.text, StoryMap.ASK_TEXT)


func test_choosing_does_nothing_where_there_is_nothing_to_play() -> void:
	_open_map()
	_map.select(_map.zones[1])
	assert_eq(_map.zones[1].scene, "")
	_press(&"ui_accept")
	assert_false(Transition.is_covering)
	assert_eq(_map.selected, _map.zones[1])


func test_skipping_goes_to_the_map_without_the_narrator() -> void:
	_screen.show_time(5.0)
	_press(&"ui_accept")
	await wait_seconds(Transition.COVER_TIME + 0.2)
	assert_true(_map.visible)
	assert_true(_screen.is_skipped)
	assert_false(_map.is_open, "the lands come out first")
	_screen.show_time(StoryIntro.END_TIME + StoryScreen.SKIPPED_CHOICE_TIME)
	assert_true(_map.is_open)
	assert_eq(_screen.get_node("%Narration")._sentence, "")
	await wait_seconds(Transition.OPEN_TIME)


func test_skips_only_the_narrator_over_the_map() -> void:
	_screen.show_time(StoryIntro.END_TIME + 6.0)
	_press(&"ui_accept")
	assert_false(Transition.is_covering)
	_screen.show_time(StoryIntro.END_TIME + 6.1)
	assert_true(_map.is_open)


func test_the_pause_stops_everything_and_goes_on() -> void:
	_screen.show_time(20.0)
	_press(&"ui_cancel")
	assert_true(get_tree().paused)
	assert_true(_pause.get_node("%Menu").visible)
	assert_true(_pause.get_node("%ContinueOption").has_focus())
	_press(&"ui_cancel")
	assert_false(get_tree().paused)
	assert_false(_pause.get_node("%Menu").visible)
	assert_eq(_screen.time, 20.0)
	assert_connected(_pause, _screen, "menu_requested")


func _open_map() -> void:
	_screen.show_time(StoryScreen.CHOICE_TIME)


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		get_viewport().push_input(event)


func test_the_name_turns_off_with_a_lightning_and_stays_over_the_map() -> void:
	var title: StoryTitle = _screen.get_node("%StoryTitle")
	for start in StoryTitle.BLACKOUTS:
		assert_eq(StoryTitle.get_light(start - 0.01), 1.0)
		assert_eq(StoryTitle.get_light(start + 0.5), 0.0)
		assert_eq(StoryTitle.get_light(start + StoryTitle.BLACKOUT_LENGTH), 1.0)
		var strikes := StoryIntro.LIGHTNINGS.map(func(one: Vector3) -> float: return one.x)
		assert_true(strikes.any(func(strike: float) -> bool: return is_equal_approx(strike, start)))
	_screen.show_time(StoryIntro.TITLE_TIME)
	assert_false(title.visible)
	_screen.show_time(StoryScreen.CHOICE_TIME)
	assert_true(_map.is_open)
	assert_true(title.visible)
	var bottom := title.position.y + title.size.y * title.scale.y
	for zone in _map.zones:
		if zone.is_locked:
			assert_lt(bottom, zone.lock_place.y - StoryMap.LOCK_CORNER.y + 6.0, zone.title)


func test_the_song_starts_with_the_earth_and_the_map_has_its_own() -> void:
	var intro: AudioStreamPlayer = _screen.get_node("%IntroMusic")
	var music: Conductor = _screen.get_node("%Music")
	_screen.set_process(true)
	assert_false(intro.playing, "only the heart is heard")
	_screen.show_time(StoryScreen.INTRO_SONG_TIME - 0.05)
	await wait_seconds(0.4)
	assert_true(intro.playing)
	assert_false(music.playing)
	var song_time := StoryScreen.INTRO_SONG_TIME + intro.get_playback_position()
	assert_almost_eq(_screen.time, song_time, 0.12)
	_screen.skip()
	await wait_seconds(Transition.COVER_TIME + 0.2)
	assert_false(intro.playing)
	assert_true(music.playing)
	await wait_seconds(Transition.OPEN_TIME)


func test_the_song_of_the_map_starts_by_itself() -> void:
	var music: Conductor = _screen.get_node("%Music")
	_screen.set_process(true)
	_screen.show_time(StoryScreen.MAP_SONG_TIME - 0.05)
	assert_false(music.playing)
	await wait_seconds(0.3)
	assert_true(music.playing)


func test_the_heart_beats_until_the_song_and_stops_when_skipping() -> void:
	var heart: AudioStreamPlayer = _screen.get_node("%Heartbeat")
	_screen.time = 0.0
	_screen.set_process(true)
	await wait_seconds(0.4)
	assert_true(heart.playing)
	assert_almost_eq(_screen.time, heart.get_playback_position(), 0.12)
	_screen.skip()
	await wait_seconds(Transition.COVER_TIME + 0.2)
	assert_false(heart.playing)
	await wait_seconds(Transition.OPEN_TIME)


func test_each_beat_paints_more_sky_before_the_earth() -> void:
	assert_eq(StoryNight.get_front(StoryNight.get_beat_time(StoryNight.WAVES[0])), 0.0)
	var last := 0.0
	for beat in StoryNight.WAVES:
		var time := StoryNight.get_beat_time(beat)
		assert_almost_eq(StoryNight.get_pulse(time + 0.001), 1.0, 0.01)
		var front := StoryNight.get_front(time + StoryNight.WAVE_TIME)
		assert_gt(front, last)
		last = front
	assert_gt(last, StoryNight.MIDDLE.length(), "all the sky")
	assert_lt(StoryNight.get_beat_time(StoryNight.PANDA_BEAT), StoryIntro.EARTH_TIME)


func test_the_beasts_are_only_in_the_sky_and_in_the_hill() -> void:
	var night: StoryNight = _screen.get_node("%Night")
	var hill: StoryHill = _screen.get_node("%Hill")
	var viewport: SubViewport = _screen.get_node("%NightViewport")
	for case: Array in [
		[5.0, true, false],
		[StoryIntro.FLIGHT_TIME, false, false],
		[StoryIntro.HILL_TIME, false, true],
		[StoryIntro.TITLE_TIME, false, false],
	]:
		_screen.show_time(case[0])
		await wait_process_frames(1)
		assert_eq(night.visible, case[1], str(case[0]))
		assert_eq(hill.visible, case[2], str(case[0]))
		var mode := SubViewport.UPDATE_ALWAYS if case[1] else SubViewport.UPDATE_DISABLED
		assert_eq(viewport.render_target_update_mode, mode, "it is not drawn when it is not seen")


func test_the_sword_stays_on_since_the_strike() -> void:
	assert_eq(StoryHill.get_glow(StoryHill.STRIKE_TIME), 0.0)
	assert_almost_eq(StoryHill.FLASHES[-1].x, StoryHill.STRIKE_TIME, 0.001)
	for time: float in [StoryHill.STRIKE_TIME + 0.3, StoryHill.RISE_END]:
		assert_gt(StoryHill.get_glow(time), 0.5)
	for flash in StoryHill.FLASHES:
		assert_gt(StoryHill.get_flash(flash.x), 0.5)
		assert_eq(StoryHill.get_flash(flash.x - 0.01), 0.0)
	assert_lt(StoryHill.RISE_END, StoryIntro.TITLE_TIME, "the name arrives in the sky")


func test_the_song_of_the_lands_ends_before_the_name() -> void:
	var intro: AudioStreamPlayer = _screen.get_node("%IntroMusic")
	# Its last second is only the echo.
	var last_note := StoryScreen.INTRO_SONG_TIME + intro.stream.get_length() - 1.2
	assert_lt(last_note, StoryIntro.TITLE_TIME)
	assert_almost_eq(StoryScreen.MAP_SONG_TIME, last_note, 0.2)

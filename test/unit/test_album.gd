extends GutTest

const ALBUM_SCENE := preload("res://src/ui/album/album_screen.tscn")
const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const PIG: CharacterData = preload("res://data/characters/pig.tres")
const FARM: StageData = preload("res://data/stages/farm.tres")
const CHARACTERS := 0
const ITEMS := 2
const SONGS := 4
const SECRETS := 6

var _viewport: SubViewport
var _album: AlbumScreen
var _grid: AlbumGrid
var _sheet: AlbumSheet


func before_each() -> void:
	_forget()
	_open()


func after_each() -> void:
	MatchSetup.clear()
	_forget()


func test_every_stamp_is_complete_and_its_texts_fit() -> void:
	var ids := {}
	for section in _album.sections:
		assert_true(section.stamps.size() <= section.slots, section.title)
		for stamp in section.stamps:
			assert_false(stamp.id in ids, "%s is repeated" % stamp.id)
			ids[stamp.id] = true
			assert_true(stamp.picture and stamp.photo, stamp.id)
			assert_eq(stamp.photo.get_size(), Vector2(190, 108), stamp.id)
			assert_ne(stamp.hint, "", stamp.id)
			_check_letters(stamp)
			var width := AlbumText.get_width(stamp.short_title)
			assert_lt(width, AlbumGrid.PLACES[section.layout].size.x, stamp.short_title)
			assert_lt(MenuText.get_width(stamp.title, 1.0), 240.0, stamp.title)
			var lines := AlbumText.wrap(stamp.description, AlbumSheet.TEXT_WIDTH)
			assert_true(lines.size() <= 3, stamp.description)
			for fact in stamp.facts:
				var end := AlbumSheet.VALUES_X + AlbumText.get_width(stamp.facts[fact])
				assert_lt(end, 590.0, stamp.facts[fact])


func test_everything_that_unlocks_has_its_stamp() -> void:
	var ids: Array[StringName] = []
	for section in _album.sections:
		for stamp in section.stamps:
			ids.append(stamp.id)
	var fight_songs: Array[SongData] = []
	for file in DirAccess.get_files_at("res://data/stages"):
		fight_songs.append((load("res://data/stages".path_join(file)) as StageData).song)
	var found := 0
	for folder: String in ["characters", "stages", "songs", "patterns"]:
		for file in DirAccess.get_files_at("res://data/%s" % folder):
			var data: Resource = load("res://data/%s/%s" % [folder, file])
			if data is SongData and not data.stamp:
				assert_does_not_have(fight_songs, data, "%s is heard in a fight" % file)
				continue
			assert_has(ids, data.get(&"stamp"), file)
			found += 1
	assert_eq(found, ids.size())


func test_the_places_are_the_ones_of_the_design() -> void:
	var slots := _album.sections.map(func(section: AlbumSection) -> int: return section.slots)
	assert_eq(slots, [12, 12, 60, 12, 12, 12, 4])
	_album._open_section(ITEMS)
	assert_eq(_grid.get_page_count(), 5)


func test_the_stamps_do_not_overlap_and_are_inside_the_page() -> void:
	for i in _album.sections.size():
		_album._open_section(i)
		for slot in _grid.get_page_size():
			var rect := _grid.get_slot_rect(slot)
			assert_true(Rect2(44, 71, 276, 250).encloses(rect), "%d %d" % [i, slot])
			for other in slot:
				assert_false(rect.intersects(_grid.get_slot_rect(other)), "%d %d" % [i, slot])


func test_it_only_tells_about_the_unlocked_ones() -> void:
	assert_false(_sheet.is_unlocked())
	assert_eq(_get_text("%StampName"), AlbumScreen.UNKNOWN)
	assert_eq(_get_text("%Total"), "0/15")
	Progress.unlock(WOLF.stamp)
	_open()
	assert_true(_sheet.is_unlocked())
	assert_eq(_get_text("%StampName"), "LOBO")
	assert_eq(_get_text("%Total"), "1/15")


func test_the_places_without_a_stamp_can_be_visited() -> void:
	_album._move_to(11)
	assert_null(_sheet.stamp)
	_album._open_section(SECRETS)
	assert_null(_sheet.stamp)
	assert_eq(_get_text("%StampName"), AlbumScreen.UNKNOWN)


func test_a_stamp_is_new_until_the_player_goes_on() -> void:
	Progress.unlock(WOLF.stamp)
	Progress.unlock(PIG.stamp)
	_open()
	assert_true(Progress.is_new(WOLF.stamp))
	_press(&"ui_right")
	assert_false(Progress.is_new(WOLF.stamp))
	assert_true(Progress.is_new(PIG.stamp))
	_album._open_section(SONGS)
	assert_false(Progress.is_new(PIG.stamp))


func test_the_cursor_moves_and_turns_the_pages() -> void:
	_album._open_section(ITEMS)
	for step: Array in [
		[&"ui_right", 1], [&"ui_down", 5], [&"ui_left", 4], [&"ui_left", 55], [&"ui_right", 4]
	]:
		_press(step[0])
		assert_eq(_grid.index, step[1])
	_press(&"ui_up")
	_press(&"ui_up")
	assert_eq(_grid.index, 8, "from the first row to the last one")
	for i in 4:
		_press(&"ui_right")
	assert_eq(_grid.index, 20)
	assert_eq(_grid.get_page(), 1)


func test_the_sections_change_with_the_keyboard_and_the_pad() -> void:
	for key: Key in [KEY_E, KEY_Q, KEY_Q]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		_viewport.push_input(event)
	assert_eq(_album.section, SECRETS, "it goes around")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
	button.pressed = true
	_viewport.push_input(button)
	assert_eq(_album.section, CHARACTERS)
	button.pressed = false
	_viewport.push_input(button)
	assert_eq(_album.section, CHARACTERS)


func test_it_is_used_with_the_mouse() -> void:
	_click(Vector2(50 + AlbumTabs.STEP * ITEMS + 30, 30))
	assert_eq(_album.section, ITEMS)
	_click(_grid.get_slot_rect(6).get_center())
	assert_eq(_grid.index, 6)
	_click(_grid._get_arrow_rect(1).get_center())
	assert_eq(_grid.get_page(), 1)
	_click(_grid._get_arrow_rect(-1).get_center())
	assert_eq(_grid.get_page(), 0)
	_click(Vector2(450, 100))
	assert_eq(_grid.index, 0, "the right page does nothing")


func test_only_the_unlocked_songs_are_heard() -> void:
	var music: Conductor = _album.get_node("%Music")
	_album._open_section(SONGS)
	var before := music.stream
	_press(&"ui_accept")
	assert_eq(music.stream, before)
	var song := _sheet.stamp.song
	Progress.unlock(song.stamp)
	_press(&"ui_accept")
	assert_eq(music.bpm, song.bpm)
	assert_ne(music.stream, before)
	assert_true(music.playing)


func test_a_match_unlocks_what_was_in_it() -> void:
	var scene := _open_fight(false)
	scene._state.round_winner = 1
	assert_eq(scene._unlock_stamps(), 2, "losing gives the stage and the song")
	assert_true(Progress.is_unlocked(FARM.stamp))
	assert_true(Progress.is_unlocked(FARM.song.stamp))
	assert_false(Progress.is_unlocked(WOLF.stamp))
	scene._state.round_winner = 0
	assert_eq(scene._unlock_stamps(), 2, "winning also gives both fighters")
	assert_true(Progress.is_unlocked(WOLF.stamp))
	assert_true(Progress.is_unlocked(PIG.stamp))
	assert_eq(scene._unlock_stamps(), 0, "nothing is new again")


func test_the_results_tell_how_many_are_new() -> void:
	var scene := _open_fight(false)
	var results: MatchResults = scene.get_node("%Results")
	scene._state.round_winner = 0
	results.open(scene._state, MatchStats.new(), true, 3)
	assert_eq(results._rows[-1], ["ÁLBUM", "+3"])
	results.close()
	results.open(scene._state, MatchStats.new(), true, 0)
	assert_ne(results._rows[-1][0], "ÁLBUM")


func test_the_practice_does_not_unlock_anything() -> void:
	var scene := _open_fight(true)
	for i in 30:
		scene._physics_process(1.0 / 60.0)
		scene._process(1.0 / 60.0)
	assert_false(Progress.is_unlocked(FARM.stamp))


func _open_fight(is_practice: bool) -> Node2D:
	MatchSetup.player = WOLF
	MatchSetup.rival = PIG
	MatchSetup.stage = FARM
	MatchSetup.is_practice = is_practice
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	scene.set_physics_process(false)
	scene.set_process(false)
	return scene


func _open() -> void:
	if is_instance_valid(_viewport):
		_viewport.free()
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1920, 1080)
	add_child_autofree(_viewport)
	_album = ALBUM_SCENE.instantiate()
	_viewport.add_child(_album)
	_grid = _album.get_node("%Grid")
	_sheet = _album.get_node("%Sheet")


func _forget() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func _get_text(path: String) -> String:
	return (_album.get_node(path) as Label).text


func _check_letters(stamp: StampData) -> void:
	var texts: Array = [stamp.short_title, stamp.description, stamp.hint]
	texts.append_array(stamp.facts.keys())
	texts.append_array(stamp.facts.values())
	for text: String in texts:
		for i in text.length():
			assert_true(AlbumText.FONT.has_char(text.unicode_at(i)), "%s in %s" % [text[i], text])


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		_viewport.push_input(event)


## [param at] is in pixels of the art.
func _click(at: Vector2) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = is_pressed
		event.position = at * 3.0
		event.global_position = event.position
		_viewport.push_input(event)

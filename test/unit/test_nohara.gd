extends GutTest

const NOHARA_SCENE := preload("res://src/story/nohara/nohara_screen.tscn")
const CELL := 6.0

var _screen: NoharaScreen
var _town: NoharaTown
var _dialogue: DialogueBox


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_screen = NOHARA_SCENE.instantiate()
	add_child_autofree(_screen)
	_town = _screen.get_node("%Town")
	_dialogue = _screen.get_node("%Dialogue")


func test_kim_can_reach_everything() -> void:
	var walkable := NoharaLayout.get_walkable()
	var start := (NoharaLayout.HOME_DOOR + Vector2(0, 8)) / CELL
	var open: Array[Vector2i] = [Vector2i(start.round())]
	var seen: Dictionary[Vector2i, bool] = {open[0]: true}
	assert_true(NoharaLayout.can_stand(open[0] * CELL, walkable), "the door is free")
	while open:
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + step
			if seen.has(next) or _is_on_somebody(next * CELL):
				continue
			if NoharaLayout.can_stand(next * CELL, walkable):
				seen[next] = true
				open.append(next)
	for i in range(1, NoharaTown.PEOPLE.size()):
		assert_true(_is_close(seen, NoharaTown.PEOPLE[i], NoharaTown.TALK_DISTANCE), str(i))
	assert_true(_is_close(seen, NoharaLayout.FIELD, NoharaTown.FIELD_DISTANCE), "the field")
	assert_true(_is_close(seen, NoharaLayout.DOJO_DOOR, 12.0), "the dojo")
	assert_true(_is_close(seen, NoharaLayout.COUNCIL_DOOR, 12.0), "the council")
	assert_true(_is_close(seen, NoharaLayout.PIER, 8.0), "the pier")
	assert_true(_is_close(seen, _town.sign_place, NoharaTown.SIGN_DISTANCE), "the sign")
	for chest in _town.chests:
		assert_true(_is_close(seen, chest.position, NoharaTown.CHEST_DISTANCE - 4.0), chest.id)
	for key in _town.keys:
		assert_true(_is_close(seen, key.position, LostKey.REACH - 4.0), key.id)
	assert_false(_is_close(seen, NoharaLayout.TORII_PLACE + Vector2(0, 150), 20.0), "the bridge")


func test_each_chest_gives_its_coins_only_once() -> void:
	_screen._start_walking()
	var coins := _town.chests.map(func(chest: TreasureChest) -> int: return chest.coins)
	assert_eq(coins, [20, 25, 30, 100, 100])
	for key in _town.keys:
		assert_true(Progress.find_key(key.id))
		assert_false(Progress.find_key(key.id), "it was already found")
	assert_eq(Progress.get_keys(), 2)
	for chest in _town.chests:
		_town.kim.position = chest.position + Vector2(0, 16)
		assert_eq(_town.get_chest(), chest)
		if chest.is_locked:
			assert_true(Progress.unlock_chest(chest.id, chest.coins, chest.rubies))
		else:
			assert_true(Progress.open_chest(chest.id, chest.coins))
		assert_false(Progress.open_chest(chest.id, chest.coins), "it is already open")
	assert_eq(Progress.get_coins(), 275)
	Progress.restore()
	assert_eq(Progress.get_coins(), 275, "they are kept")
	assert_eq(Progress.get_rubies(), 2)
	assert_eq(Progress.get_keys(), 0, "each chest spends one")
	var again: NoharaScreen = NOHARA_SCENE.instantiate()
	add_child_autofree(again)
	for chest in (again.get_node("%Town") as NoharaTown).chests:
		assert_true(chest.is_open)
	for key in (again.get_node("%Town") as NoharaTown).keys:
		assert_false(key.visible)


func test_a_locked_chest_needs_a_key() -> void:
	_screen._start_walking()
	var chest: TreasureChest = _town.chests.back()
	assert_true(chest.is_locked)
	_town.kim.position = chest.position + Vector2(0, 16)
	_screen.act()
	await wait_until(func() -> bool: return _dialogue.is_open, 6.0)
	assert_eq(_dialogue._text, NoharaScreen.LOCKED_TEXT)
	assert_false(chest.is_open)
	assert_eq(Progress.get_coins(), 0)
	await _close_dialogue()
	_town.kim.position = _town.keys[0].position + Vector2(0, 6)
	await wait_until(func() -> bool: return _dialogue.is_open, 2.0)
	assert_eq(_dialogue._text, NoharaScreen.KEY_TEXT)
	assert_eq(Progress.get_keys(), 1)
	assert_false(_town.keys[0].visible)
	await _close_dialogue()
	_town.kim.position = chest.position + Vector2(0, 16)
	_screen.act()
	await wait_until(func() -> bool: return _town.can_walk, 8.0)
	assert_true(chest.is_open)
	assert_eq(Progress.get_keys(), 0)
	assert_eq(Progress.get_coins(), 100)
	assert_eq((_screen.get_node("%Hud") as StoryHud)._shown_rubies, 1)


func test_what_hides_kim_becomes_transparent() -> void:
	_screen._start_walking()
	var map := NoharaLayout.MAP
	var places: Array[Vector3] = []
	places.append_array(map.houses)
	places.append_array(map.pagodas)
	for thing in map.things:
		if NoharaLayout.THINGS[int(thing.z)].size.y > NoharaTown.TALL:
			places.append(thing)
	for one in places:
		var base := Vector2(one.x, one.y)
		_town.kim.position = base - Vector2(0, 45)
		await wait_physics_frames(20)
		var hidden := _town._covers.filter(
			func(cover: Sprite2D) -> bool:
				return cover.position == base and cover.modulate.a <= NoharaTown.HIDDEN_ALPHA + 0.01
		)
		assert_eq(hidden.size(), 1, str(one))


func test_footprints_disappear() -> void:
	_screen._start_walking()
	for i in 40:
		_town.walk(Vector2.DOWN, 1.0 / 60.0)
		await wait_physics_frames(1)
	assert_gt(_town.life.count_prints(), 0)
	await wait_seconds(TownLife.PRINT_TIME + 0.3)
	assert_eq(_town.life.count_prints(), 0)


func test_the_pandas_train_with_the_song() -> void:
	var master := _town.training[0]
	assert_true(master.is_master)
	_town.follow_beat(1.0)
	assert_eq(master.frame_coords.x, TrainingPanda.Pose.PUNCH_RIGHT)
	_town.follow_beat(TrainingPanda.ROUTINE.size() / 2.0 + 1.0)
	assert_eq(master.frame_coords.x, TrainingPanda.Pose.PUNCH_RIGHT, "it starts again")


func test_opening_a_chest_counts_its_coins() -> void:
	_screen._start_walking()
	var hud: StoryHud = _screen.get_node("%Hud")
	assert_eq(hud._coins_slide, 0.0, "the counter is not there yet")
	_town.kim.position = _town.chests[0].position + Vector2(0, 16)
	_screen.act()
	assert_false(_town.can_walk)
	await wait_until(func() -> bool: return _town.can_walk, 6.0)
	assert_eq(hud._shown_coins, 20)
	assert_eq(hud._coins_slide, 1.0)
	assert_null(_town.get_chest())


func test_the_map_keeps_what_was_seen() -> void:
	_screen._start_walking()
	await wait_physics_frames(2)
	assert_true(_screen._explored.has_seen(_town.kim.position))
	assert_false(_screen._explored.has_seen(_town.chests[1].position))
	_screen._explored.save()
	Progress.restore()
	var again := ExploredArea.new("nohara", NoharaLayout.SIZE)
	assert_true(again.has_seen(_town.kim.position))
	assert_false(again.has_seen(_town.chests[1].position))


func test_the_map_stops_kim_until_it_is_closed() -> void:
	_screen._start_walking()
	var map: QuickMap = _screen.get_node("%QuickMap")
	_press(&"map")
	assert_true(map.is_open)
	assert_false(_town.can_walk)
	_press(&"attack_1")
	assert_true(map.shows_world)
	_press(&"ui_cancel")
	assert_false(map.is_open)
	assert_true(_town.can_walk)


func test_it_starts_with_kim_asleep() -> void:
	var home: KimHome = _screen.get_node("%Home")
	assert_true(home.is_asleep)
	assert_false(_town.kim.visible, "he is in his house")
	assert_false(_town.can_walk)


func test_the_field_waits_until_every_rumor_is_heard() -> void:
	_screen._start_walking()
	assert_true(_town.can_walk)
	assert_true(_town.kim.visible)
	_town.kim.position = NoharaLayout.FIELD + Vector2(0, 30)
	_town.field_reached.emit()
	assert_true(_dialogue.is_open)
	assert_false(Transition.is_covering)
	for index in NoharaScreen.RUMORS:
		assert_false(_screen.has_heard_everything())
		_screen.heard.append(index)
	assert_true(_screen.has_heard_everything())


func test_talking_shows_every_sentence_and_only_once() -> void:
	_screen._start_walking()
	_screen.talk(NoharaScreen.OLD_ONE)
	for sentence: String in NoharaScreen.TALKS[NoharaScreen.OLD_ONE]:
		assert_eq(_dialogue._text, sentence)
		_dialogue.advance()
		assert_true(_dialogue.is_open, "first it shows the whole sentence")
		_dialogue.advance()
	assert_false(_dialogue.is_open)
	assert_has(_screen.heard, NoharaScreen.OLD_ONE)
	assert_true(_town.can_walk)
	_screen.talk(NoharaScreen.OLD_ONE)
	assert_eq(_dialogue._text, NoharaScreen.LATER[NoharaScreen.OLD_ONE])


func test_every_sentence_fits_in_its_box() -> void:
	var width := DialogueBox.BOX.end.x - DialogueBox.FACE.end.x - 30.0
	var sentences: Array = NoharaScreen.LATER.values()
	for talk: Array in NoharaScreen.TALKS.values():
		sentences.append_array(talk)
	for sentence: String in sentences:
		assert_lte(AlbumText.wrap(sentence, width).size(), 3, sentence)


func test_kim_does_not_go_through_walls() -> void:
	_screen._start_walking()
	for i in 200:
		_town.walk(Vector2.UP, 1.0 / 60.0)
	assert_gt(_town.kim.position.y, NoharaLayout.HOME_DOOR.y - 20.0, "his house is there")


func test_corners_do_not_stop_kim() -> void:
	_screen._start_walking()
	# Along the main street and over the bridge, with only one key, from different heights.
	for height: float in [1056.0, 1064.0, 1072.0, 1080.0, 1088.0]:
		_town.kim.position = Vector2(1400, height)
		for i in 100:
			_town.walk(Vector2.RIGHT, 1.0 / 60.0)
		assert_gt(_town.kim.position.x, 1500.0, "to the right from %d" % height)
		_town.kim.position = Vector2(1520, height)
		for i in 100:
			_town.walk(Vector2.LEFT, 1.0 / 60.0)
		assert_lt(_town.kim.position.x, 1410.0, "to the left from %d" % height)


func test_every_moment_of_the_meal_has_a_drawing() -> void:
	var size := KimHome.FACE.get_size() / KimHome.FACE_FRAME
	assert_eq(int(size.x), KimHome.FACE_COLUMNS)
	var frames: Array[int] = []
	for step: Vector2 in NoharaScreen.STARTLE + NoharaScreen.LOOK_AT_BAMBOO + NoharaScreen.SWALLOW:
		frames.append(int(step.x))
	for first in NoharaScreen.BITES:
		for step in NoharaScreen.BITE:
			frames.append(first + int(step.x))
	for frame in frames:
		assert_lt(frame, int(size.x * size.y))
	for frame: int in NoharaScreen.CRUNCHES + NoharaScreen.CHEWS + [NoharaScreen.GULP]:
		assert_has(frames, frame, "its sound is heard")


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func _close_dialogue() -> void:
	_dialogue.advance()
	_dialogue.advance()
	await wait_until(func() -> bool: return _town.can_walk, 2.0)


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	_screen._unhandled_input(event)


func _is_on_somebody(place: Vector2) -> bool:
	for one: Townsperson in _town.people.slice(1) + _town._busy:
		if ((place - one.position) / NoharaTown.PERSON_SIZE).length() < 1.0:
			return true
	return false


func _is_close(seen: Dictionary[Vector2i, bool], place: Vector2, distance: float) -> bool:
	for cell in seen:
		if (cell * CELL as Vector2).distance_to(place) < distance:
			return true
	return false

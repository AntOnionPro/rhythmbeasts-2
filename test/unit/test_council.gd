extends GutTest

const COUNCIL_SCENE := preload("res://src/story/council/council_screen.tscn")

var _screen: CouncilScreen
var _house: CouncilHouse
var _dialogue: DialogueBox


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_screen = COUNCIL_SCENE.instantiate()
	add_child_autofree(_screen)
	_house = _screen.get_node("%House")
	_dialogue = _screen.get_node("%Dialogue")


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func test_every_pose_has_a_drawing() -> void:
	var size := CouncilHouse.PEOPLE.get_size() / CouncilHouse.FRAME
	for pose in CouncilHouse.POSES:
		for frame: int in CouncilHouse.POSES[pose]:
			assert_lt(frame, int(size.x * size.y), pose)


func test_the_light_flashes_three_times_and_rests() -> void:
	var count := 0
	var was_on := false
	for i in 500:
		var is_on := CouncilHouse.is_flashing(i / 100.0)
		if is_on and not was_on:
			count += 1
		was_on = is_on
	assert_eq(count, 3)
	assert_false(CouncilHouse.is_flashing(3.5), "darkness")


func test_an_item_stays_for_a_moment() -> void:
	_screen._show_item(CouncilHouse.Item.CANE)
	_press()
	assert_eq(_house.item, CouncilHouse.Item.CANE, "too soon")
	_screen._item_age = CouncilScreen.ITEM_TIME + 0.1
	_press()
	assert_eq(_house.item, CouncilHouse.Item.NONE)


## The parts are played without the way out, which would leave the tests.
func test_kim_gets_both_items() -> void:
	_screen._is_leaving = true
	_house.kim_x = CouncilHouse.KIM_PLACE
	var items: Array[CouncilHouse.Item] = []
	var speakers: Array[String] = []
	var start := Time.get_ticks_msec()
	while _house.kim != &"kim_cane" or items.size() < 2 or _house.bo != &"bo_accepts":
		if Time.get_ticks_msec() - start > 20000:
			break
		if _house.item != CouncilHouse.Item.NONE and _house.item not in items:
			items.append(_house.item)
		if _dialogue.is_open and _dialogue._speaker not in speakers:
			speakers.append(_dialogue._speaker)
		_screen._item_age = 1.0
		_press()
		await wait_process_frames(1)
	assert_eq(items, [CouncilHouse.Item.CANE, CouncilHouse.Item.FANS] as Array[CouncilHouse.Item])
	assert_eq(speakers, ["HANA", "BO", "MEI"] as Array[String])
	assert_eq(_house.bo, &"bo_accepts")
	assert_eq(_house.drama, 0.0)


func _press() -> void:
	var event := InputEventAction.new()
	event.action = &"attack_1"
	event.pressed = true
	_screen._unhandled_input(event)

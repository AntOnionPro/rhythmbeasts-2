extends GutTest
## What changes in the town after each part of the first chapter.

const NOHARA_SCENE := preload("res://src/story/nohara/nohara_screen.tscn")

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


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func test_the_dojo_opens_after_the_harvest() -> void:
	_screen._start_walking()
	_town.kim.position = NoharaLayout.DOJO_DOOR
	assert_true(_town.is_at_dojo())
	_screen.act()
	await wait_until(func() -> bool: return _dialogue.is_open, 2.0)
	assert_eq(_dialogue._text, NoharaScreen.DOJO_CLOSED)
	Progress.finish(HarvestScreen.PART)
	var again := _open_again()
	var town: NoharaTown = again.get_node("%Town")
	assert_true(town.can_walk, "there is no opening")
	assert_true(NoharaLayout.can_stand(town.kim.position, town._walkable))
	assert_gt(town.kim.position.distance_to(NoharaLayout.FIELD), NoharaTown.FIELD_DISTANCE)
	assert_false(town.training[0].visible, "Sugi is inside")
	assert_true(NoharaLayout.can_stand(NoharaLayout.MASTER, town._walkable))
	assert_eq(again._marks.goals, [NoharaLayout.DOJO_DOOR] as Array[Vector2])
	assert_eq(again._get_later(NoharaScreen.NEIGHBOR), NoharaScreen.TO_THE_DOJO)


func test_kim_comes_out_of_the_dojo() -> void:
	Progress.finish(HarvestScreen.PART)
	Progress.finish(DojoScreen.PART)
	Progress.restore()
	var again := _open_again()
	var town: NoharaTown = again.get_node("%Town")
	assert_true(town.is_at_dojo())
	assert_true(NoharaLayout.can_stand(town.kim.position, town._walkable))
	assert_true(town.training[0].visible)
	assert_eq(town.modulate, TownLights.NIGHT)
	assert_eq(again._marks.goals, [NoharaLayout.COUNCIL_DOOR] as Array[Vector2])


func test_after_the_council_comes_the_practice() -> void:
	for part: String in [HarvestScreen.PART, DojoScreen.PART, CouncilScreen.PART]:
		Progress.finish(part)
	var again := _open_again()
	assert_true((again.get_node("%Town") as NoharaTown).is_at_council())
	assert_eq(again._marks.goals, [NoharaLayout.COUNCIL_DOOR] as Array[Vector2])


func test_after_the_practice_the_raft_waits() -> void:
	var parts := [HarvestScreen.PART, DojoScreen.PART, CouncilScreen.PART, PatioScreen.PART]
	for part: String in parts:
		Progress.finish(part)
	var again := _open_again()
	var town: NoharaTown = again.get_node("%Town")
	assert_true(town.is_at_council())
	assert_true(NoharaLayout.can_stand(town.kim.position, town._walkable))
	assert_eq(again._marks.goals, [NoharaLayout.PIER] as Array[Vector2])
	again.act()
	var box: DialogueBox = again.get_node("%Dialogue")
	assert_eq(box._text, NoharaScreen.COUNCIL_OVER)


func test_when_the_chapter_ends_he_is_at_the_pier() -> void:
	_screen._start_walking()
	_town.kim.position = NoharaLayout.PIER
	_screen.act()
	assert_eq(_dialogue._text, NoharaScreen.NO_RAFT)
	var parts := [HarvestScreen.PART, DojoScreen.PART, CouncilScreen.PART, PatioScreen.PART]
	for part: String in parts + [RiverScreen.PART]:
		Progress.finish(part)
	var again := _open_again()
	var town: NoharaTown = again.get_node("%Town")
	assert_true(town.is_at_pier())
	assert_true(NoharaLayout.can_stand(town.kim.position, town._walkable))
	assert_eq(again._marks.goals.size(), 0)


func test_the_council_is_closed_by_day() -> void:
	_screen._start_walking()
	_town.kim.position = NoharaLayout.COUNCIL_DOOR
	_screen.act()
	assert_eq(_dialogue._text, NoharaScreen.COUNCIL_CLOSED)


func _open_again() -> NoharaScreen:
	var again: NoharaScreen = NOHARA_SCENE.instantiate()
	add_child_autofree(again)
	return again

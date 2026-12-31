extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const LAUNCH_SCENE := preload("res://src/launch/launch_fight.tscn")
const FRAME := 1.0 / 60.0


func before_each() -> void:
	MatchSetup.clear()
	Settings.change(&"has_shake", true)


func after_each() -> void:
	Settings.change(&"has_shake", true)


func test_it_starts_with_the_hit_and_bounces_until_it_stops() -> void:
	for side: int in [-1, 1]:
		var shake := HitShake.new()
		assert_eq(shake.advance(FRAME), Vector2.ZERO, "nobody was hit")
		shake.start(side, false)
		var places := _play(shake, HitShake.TIME)
		assert_eq(places[0].x, side * HitShake.DISTANCE, "to where the hit goes")
		assert_true(places.any(func(at: Vector2) -> bool: return at.x * side < 0.0), "back")
		for at in places:
			assert_lte(absf(at.x), HitShake.DISTANCE)
			assert_lte(at.y, 0.0, "there is nothing over the stages")
			assert_eq(at, at.round(), "whole pixels")
		assert_eq(shake.advance(FRAME), Vector2.ZERO)


func test_the_weak_hits_shake_less() -> void:
	var strong := HitShake.new()
	var weak := HitShake.new()
	strong.start(1, false)
	weak.start(1, true)
	assert_lt(_get_sum(weak), _get_sum(strong))


func test_it_ends_before_the_next_beat() -> void:
	for file in ResourceLoader.list_directory("res://data/songs"):
		var song := load("res://data/songs".path_join(file)) as SongData
		if song:
			assert_lt(HitShake.TIME, BeatClock.seconds_per_beat(song.bpm), file)


func test_the_camera_can_stay_still() -> void:
	Settings.change(&"has_shake", false)
	var shake := HitShake.new()
	shake.start(1, false)
	for at in _play(shake, HitShake.TIME):
		assert_eq(at, Vector2.ZERO)


func test_only_the_hits_that_connect_move_the_fight() -> void:
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	fight.set_process(false)
	fight.set_physics_process(false)
	for fighter in 2:
		fight._show_event(_create_event(FightEvent.Type.BLOCK, fighter))
		fight._shake_world(FRAME)
		assert_eq(fight._shake_offset, Vector2.ZERO, "blocked")
		fight._show_event(_create_event(FightEvent.Type.HIT, fighter))
		fight._shake_world(FRAME)
		var side := 1 if fighter == 0 else -1
		assert_eq(signf(fight._shake_offset.x), float(side), "away from who hits")
		fight._shake_world(HitShake.TIME)
		fight._shake_world(FRAME)
		assert_eq(fight._shake_offset, Vector2.ZERO)


func test_the_hits_move_the_black_hole() -> void:
	var fight: LaunchFight = add_child_autofree(LAUNCH_SCENE.instantiate())
	fight.set_process(false)
	fight.set_physics_process(false)
	fight._process(FRAME)
	var view: BlackHoleView = fight.get_node("%Stage")
	assert_eq(view.shake, Vector2.ZERO)
	fight._show_event(LaunchEvent.new(LaunchEvent.Type.HIT, LaunchFight.PLAYER))
	fight._process(FRAME)
	assert_eq(view.shake.x, -HitShake.DISTANCE, "the stage goes with the hit")


func _create_event(type: FightEvent.Type, fighter: int) -> FightEvent:
	var event := FightEvent.new(type, fighter)
	event.attack = 1
	return event


func _play(shake: HitShake, seconds: float) -> Array[Vector2]:
	var places: Array[Vector2] = []
	for i in ceili(seconds / FRAME):
		places.append(shake.advance(FRAME))
	return places


func _get_sum(shake: HitShake) -> float:
	var sum := 0.0
	for at in _play(shake, HitShake.TIME):
		sum += at.length()
	return sum

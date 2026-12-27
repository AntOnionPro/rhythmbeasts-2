extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")

var _scene: Node2D
var _state: FightState


func before_each() -> void:
	MatchSetup.clear()
	_scene = FIGHT_SCENE.instantiate()
	add_child_autofree(_scene)
	await wait_physics_frames(2)
	_state = _scene._state
	_state.phase = FightState.Phase.FIGHT
	_state.phase_steps = 1000


func test_the_last_hit_is_shown_slowly_and_then_the_loser_flies() -> void:
	_state.fighters[1].health = 0
	await wait_physics_frames(2)
	assert_not_null(_scene._finish)
	assert_false(_scene._finish.is_final)
	var start := _state.fighters[1].x
	await wait_seconds(RoundFinish.SLOW_TIME * 0.7)
	assert_eq(_state.phase, FightState.Phase.ROUND_END)
	assert_eq(_state.fighters[1].x, start, "it stays where it was hit")
	assert_gt(_scene.get_node("%World").scale.x, StageCamera.WORLD_SCALE)
	assert_true(_scene.get_node("%Shade").visible)
	assert_false(_scene.get_node("%Banner").visible)
	await wait_seconds(RoundFinish.SLOW_TIME * 0.3 + RoundFinish.LEAVE_TIME + 0.2)
	assert_ne(_state.fighters[1].x, start)
	assert_null(_scene._finish)
	assert_almost_eq(_scene.get_node("%World").scale.x, StageCamera.WORLD_SCALE, 0.001)
	assert_false(_scene.get_node("%Shade").visible)
	assert_true(_scene.get_node("%Banner").visible)
	assert_eq(_scene.get_node("%Hud").modulate.a, 1.0)


func test_the_hit_that_wins_the_match_is_stronger() -> void:
	_state.fighters[0].rounds_won = MatchRules.ROUNDS_TO_WIN - 1
	_state.fighters[0].x = _state.fighters[1].x - 12000
	_state.fighters[1].health = 0
	await wait_physics_frames(2)
	assert_true(_scene._finish.is_final)
	assert_almost_eq(_scene._finish.zoom, RoundFinish.FINAL_ZOOM, 0.001)
	assert_gt(RoundFinish.FINAL_SLOW_TIME, RoundFinish.SLOW_TIME)


func test_there_is_no_effect_when_the_time_ends() -> void:
	_state.fighters[1].health = 100
	_state.phase_steps = 1
	await wait_physics_frames(3)
	assert_eq(_state.phase, FightState.Phase.ROUND_END)
	assert_null(_scene._finish)


func test_both_fighters_fit_and_the_stage_covers_the_screen() -> void:
	var view := Vector2(1920, 1080)
	var screen: SubViewport = add_child_autofree(SubViewport.new())
	screen.size = view
	var world := Node2D.new()
	screen.add_child(world)
	var size := Vector2(_scene.stage.width, StageView.HEIGHT * StageView.PIXEL_SIZE)
	for places: Array in [[60, 180], [1200, 1330], [2250, 2360], [60, 2340]]:
		for y: int in [300, 1245]:
			_state.fighters[0].x = places[0] * FightSimulation.UNITS_PER_PIXEL
			_state.fighters[1].x = places[1] * FightSimulation.UNITS_PER_PIXEL
			_state.fighters[0].y = y * FightSimulation.UNITS_PER_PIXEL
			_state.fighters[1].y = y * FightSimulation.UNITS_PER_PIXEL
			var area := Rect2(Vector2.ZERO, size)
			var finish := RoundFinish.new(_state, view.x)
			StageCamera.place(world, 1.0)
			StageCamera.move_closer(world, finish.focus, view / 2.0, finish.zoom, 1.0, area)
			var seen := world.transform * Rect2(Vector2.ZERO, size)
			assert_true(
				seen.grow(0.1).encloses(Rect2(Vector2.ZERO, view)), "%s in %s" % [view, seen]
			)
			for x: int in places:
				var at := world.transform * Vector2(x, y - 100)
				assert_true(Rect2(Vector2.ZERO, view).has_point(at), "%d in %s" % [x, at])


func test_a_restart_forgets_it() -> void:
	_state.fighters[1].health = 0
	await wait_physics_frames(5)
	_scene._reset()
	assert_null(_scene._finish)
	assert_false(_scene.get_node("%Shade").visible)

extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")

var _stats: MatchStats
var _before: FightState
var _after: FightState


func before_each() -> void:
	MatchSetup.clear()
	_stats = MatchStats.new()
	_before = FightSimulation.create_state()
	_before.phase = FightState.Phase.FIGHT
	_after = _before.copy()


func test_counts_the_damage_and_the_best_combo() -> void:
	for step: Array in [[270, 2], [270, 5], [255, 0]]:
		_after.fighters[1].health = step[0]
		_after.fighters[0].combo = step[1]
		_stats.add_step(_before, _after, [])
		_before = _after.copy()
	assert_eq(_stats.damage_received, [0, 45] as Array[int])
	assert_eq(_stats.best_combos, [5, 0] as Array[int])


func test_only_the_fight_counts() -> void:
	_before.fighters[1].health = 0
	_before.phase = FightState.Phase.ROUND_END
	_stats.add_step(_before, _after, [])
	assert_eq(_stats.steps, 0)
	_before.phase = FightState.Phase.FIGHT
	for i in 75 * FightSimulation.STEPS_PER_SECOND:
		_stats.add_step(_before, _before, [])
	assert_eq(_stats.get_time_text(), "1:15")


func test_counts_the_attacks_on_time() -> void:
	assert_eq(_stats.get_on_time_percent(0), 0, "without attacks")
	var events: Array[FightEvent] = []
	for i in 4:
		var event := FightEvent.new(FightEvent.Type.PRESS, 0)
		event.timing = BeatJudge.Timing.ON_TIME if i else BeatJudge.Timing.EARLY
		events.append(event)
	_stats.add_step(_before, _after, events)
	assert_eq(_stats.get_on_time_percent(0), 75)
	assert_eq(_stats.get_on_time_percent(1), 0)


func test_the_winner_is_on_the_left_wherever_it_won() -> void:
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	await wait_physics_frames(2)
	var results: MatchResults = scene.get_node("%Results")
	var view := scene.get_viewport_rect().size
	for winner in 2:
		for x: int in [60, 1200, 2340]:
			scene._start_match()
			assert_false(results.is_open())
			var state: FightState = scene._state
			state.fighters[winner].x = x * FightSimulation.UNITS_PER_PIXEL
			state.round_winner = winner
			state.phase = FightState.Phase.MATCH_END
			await wait_seconds(MatchResults.CAMERA_TIME + 0.15)
			var world: Node2D = scene.get_node("%World")
			var shown: FighterView = scene._views[winner]
			var at := world.transform * shown.position
			assert_between(at.x, view.x * 0.15, view.x * 0.35, "from %d" % x)
			var area := world.transform * (scene._stage_view.get_drawn_area() as Rect2)
			assert_lt(area.position.x, 0.1)
			assert_gt(area.end.x, view.x - 0.1)
			assert_eq(shown._fighter.facing, 1)
			var side := signi(state.fighters[1 - winner].x - state.fighters[winner].x)
			assert_eq(state.fighters[winner].facing, side, "the fight does not change")
			assert_eq(scene._views[1 - winner].modulate.a, 0.0)

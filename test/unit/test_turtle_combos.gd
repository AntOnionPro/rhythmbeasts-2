extends "res://test/combo_test.gd"

const PX := FightSimulation.UNITS_PER_PIXEL


func before_each() -> void:
	_start(FightSimulation.Mode.MUSICAL, TURTLE, WOLF)


func test_the_surf_carries_the_rival_in_front() -> void:
	var combo := TURTLE.combos[SURF - 1]
	for distance: int in [5, 60, 160]:
		before_each()
		_press_keys([1, 2])
		_wolf.x = 500 * PX
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		var start := _wolf.x
		var rival_start := _rival.x
		_press(2)
		assert_eq(_wolf.finisher, SURF)
		var farthest := 0
		for i in combo.move_step + combo.move_steps + 1:
			_wait(1)
			if _find_combos():
				farthest = maxi(farthest, _rival.x - _wolf.x)
				assert_eq(_rival.status, FighterState.Status.HIT, "it cannot leave the wave")
		assert_eq(_find_combos(), ["SURF"], "%d pixels" % distance)
		assert_gt(_wolf.x - start, 220 * PX, "both go away")
		assert_gt(_rival.x - rival_start, 220 * PX)
		assert_lt(farthest, 420 * PX, "always close to the wave")


func test_the_wall_stops_the_surf() -> void:
	_press_keys([1, 2])
	var right := FightSimulation.create_state().fighters[1].x + 400 * PX
	_rival.x = right
	_get_close()
	_press(2)
	_wait(40)
	assert_eq(_find_combos(), ["SURF"])
	assert_gte(_rival.x - _wolf.x, FightSimulation.BODY_WIDTH, "they do not cross")


func test_the_geyser_reaches_who_is_far_a_bit_later() -> void:
	var last := 0
	for distance: int in [5, 120, 240]:
		before_each()
		_press_keys([2, 2])
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		_press(1)
		assert_eq(_wolf.finisher, GEYSER)
		while _find_combos().is_empty() and _wolf.finisher:
			_wait(1)
		assert_eq(_find_combos(), ["GÉISER"], "%d pixels" % distance)
		assert_gt(_wolf.attack_step, last, "the water has to get there")
		last = _wolf.attack_step
		assert_lt(_rival.velocity_y, 0)


func test_the_geyser_can_be_followed_in_the_air() -> void:
	_press_keys([2, 2])
	_get_close()
	_press(1)
	_wait(20)
	var jump := FighterCommand.new()
	jump.jump = true
	_advance(jump)
	assert_eq(_wolf.velocity_y, -FightSimulation.JUMP_SPEED)
	_wait(BEAT_STEPS - 22)
	for i in 2:
		_press(1)
		_wait(BEAT_STEPS - 1)
		assert_eq(_rival.air_hits, i + 1)
	_press(2)
	_wait(26)
	assert_true(_rival.on_floor, "sent down")


func test_the_top_pulls_the_rival_beside_it() -> void:
	var gap := FightSimulation.BODY_WIDTH + FixedCombos.BEHIND_GAP
	for side: int in [1, -1]:
		for distance: int in [40, 140, 240]:
			before_each()
			_press_keys([2, 1, 1])
			_wolf.x = 1000 * PX
			_rival.x = _wolf.x + side * (FightSimulation.BODY_WIDTH + distance * PX)
			_wait(1)
			_press(2)
			assert_eq(_wolf.finisher, TOP)
			_wait(BEAT_STEPS - 1)
			assert_eq(_find_combos(), ["TROMPO"], "%d pixels" % distance)
			assert_almost_eq((_rival.x - _wolf.x) * side, gap, PX)


func test_the_top_leaves_the_rival_ready_for_the_next_hit() -> void:
	_press_keys([2, 1, 1])
	_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + 200 * PX
	_press(2)
	_wait(BEAT_STEPS - 1)
	var health := _rival.health
	_press(1)
	_wait(TURTLE.attacks[0].startup_steps)
	assert_eq(_rival.status, FighterState.Status.HIT)
	_wait(2)
	assert_lt(_rival.health, health, "without moving")


func test_the_top_can_be_blocked() -> void:
	_press_keys([2, 1, 1])
	_wolf.x = 1000 * PX
	_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + 150 * PX
	var start := _rival.x
	var guard := FighterCommand.new()
	guard.block = true
	_wait(20, guard)
	_press(2, guard)
	_wait(20, guard)
	assert_eq(_find_combos(), [])
	assert_gte(_rival.x, start, "it is not pulled")


func test_the_shell_sends_down_who_is_in_the_air() -> void:
	for fighter: FighterState in [_wolf, _rival]:
		fighter.y -= 260 * PX
		fighter.on_floor = false
	_get_close()
	_press(2)
	assert_true(_wolf.attack_in_air)
	_wait(TURTLE.air_attacks[1].startup_steps + 1)
	assert_gt(_rival.velocity_y, TURTLE.air_attacks[1].slam_speed - 1)


func test_it_rolls_in_its_shell_out_of_the_water() -> void:
	_wolf.running = true
	_wolf.on_floor = false
	_wolf.velocity_y = 0
	var skin: FighterSkin = add_child_autofree(TURTLE.skin.instantiate())
	var sprite: Sprite2D = skin.get_node("%Sprite")
	for speed: int in [-FightSimulation.JUMP_SPEED, 0]:
		_wolf.velocity_y = speed
		skin.show_state(_wolf, null, 20.0, 0.0)
	assert_eq(sprite.frame, TurtleFrames.TURN + 2)
	assert_true(skin.get_node("%MoveBack").visible)
	_wolf.is_in_water = true
	skin.show_state(_wolf, null, 20.0, 0.0)
	assert_between(sprite.frame, TurtleFrames.SWIM, TurtleFrames.CAST - 1)

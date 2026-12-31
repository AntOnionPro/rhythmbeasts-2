extends "res://test/combo_test.gd"

const PX := FightSimulation.UNITS_PER_PIXEL


func before_each() -> void:
	_start(FightSimulation.Mode.MUSICAL, PIG, WOLF)


func test_the_fist_gets_there_a_little_later_the_farther_the_rival_is() -> void:
	var steps: Array[int] = []
	for distance: int in [20, 180, 290]:
		before_each()
		_press_keys([1, 1])
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		_press(2)
		assert_eq(_wolf.finisher, ROCKET)
		while _find_combos().is_empty() and _wolf.finisher:
			_wait(1)
		assert_eq(_find_combos(), ["PUÑO COHETE"], "%d pixels" % distance)
		steps.append(_wolf.attack_step)
	assert_true(steps[0] < steps[1] and steps[1] < steps[2], str(steps))


func test_the_fist_takes_the_rival_with_it() -> void:
	var rocket := PIG.combos[ROCKET - 1]
	for has_wall: bool in [false, true]:
		before_each()
		_press_keys([1, 1])
		if has_wall:
			_rival.x = _simulation._stage.clamp_x(1_000_000)
		_get_close()
		_press(2)
		_wait(rocket.return_step - 1)
		assert_almost_eq(_wolf.thrown_distance, _rival.x - _wolf.x, 30 * PX)
		var far := _wolf.thrown_distance
		assert_eq(far > 300 * PX, not has_wall, "the wall stops both")
		_wait(3)
		assert_eq(_wolf.thrown_distance, far, "it comes back from there")


func test_the_fire_hurts_little_by_little_and_goes_out() -> void:
	_burn_rival()
	var health := _rival.health
	_events.clear()
	_wait(Burning.HIT_STEPS * 4)
	var burns := _events.filter(_is_scorch)
	assert_eq(burns.size(), PIG.combos[ROCKET - 1].burn_hits)
	assert_eq(burns[0].fighter, 0, "of who did it")
	assert_eq(health - _rival.health, burns.size() * Burning.DAMAGE)
	assert_eq(_rival.fire_steps, 0)
	assert_eq(_rival.status, FighterState.Status.FREE)


func test_the_fire_does_not_stop_the_rival() -> void:
	_burn_rival()
	_wait(30)
	assert_gt(_rival.fire_steps, 0)
	var walk := FighterCommand.new()
	walk.move = 1
	var start := _rival.x
	_wait(Burning.HIT_STEPS, walk)
	assert_gt(_rival.x, start)


func test_the_fire_never_takes_the_last_of_the_health() -> void:
	_burn_rival()
	_rival.health = 2
	_wait(Burning.HIT_STEPS * 4)
	assert_eq(_rival.health, 1)


func test_the_water_and_the_mud_put_it_out() -> void:
	var fighters: Array[FighterState] = [_wolf, _rival]
	Burning.start(_rival, 3)
	_rival.is_in_water = true
	Burning.advance(fighters, _events)
	assert_eq(_rival.fire_steps, 0)
	_rival.is_in_water = false
	Burning.start(_rival, 3)
	_rival.status = FighterState.Status.BURROWED
	Burning.advance(fighters, _events)
	assert_eq(_rival.fire_steps, 0)


func test_the_blaze_throws_up_and_can_be_followed() -> void:
	_press_keys([2, 2])
	_get_close()
	_press(1)
	assert_eq(_wolf.finisher, BLAZE)
	_wait(20)
	assert_false(_rival.on_floor)
	assert_eq(_rival.fire_steps, 0)
	var jump := FighterCommand.new()
	jump.jump = true
	_advance(jump)
	_wait(BEAT_STEPS - 22)
	for i in 2:
		_press(1)
		_wait(BEAT_STEPS - 1)
		assert_eq(_rival.air_hits, i + 1)
	_press(2)
	_wait(20)
	assert_true(_rival.on_floor, "sent down")


func test_the_meteor_falls_beside_the_rival_and_not_over_them() -> void:
	var combo := PIG.combos[METEOR - 1]
	for distance: int in [10, 90, 200]:
		before_each()
		_press_keys([1, 2, 1])
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		var start := _wolf.x
		_press(1)
		assert_eq(_wolf.finisher, METEOR)
		_wait(combo.startup_steps - 1)
		assert_eq(_find_combos(), [])
		var moved := (_wolf.x - start) / float(PX)
		assert_almost_eq(moved, float(mini(distance, combo.move_distance)), 1.0)
		_wait(2)
		assert_true(_wolf.on_floor, "it hits when it falls")
		assert_eq(_find_combos(), ["METEORO"], "%d pixels" % distance)
		assert_gt(_rival.fire_steps, 0)


func test_a_copy_keeps_the_fire() -> void:
	Burning.start(_rival, 2)
	assert_eq(_rival.copy().fire_steps, 2 * Burning.HIT_STEPS)
	assert_eq(_rival.copy().to_array(), _rival.to_array())


func _burn_rival() -> void:
	_press_keys([1, 1])
	_get_close()
	_press(2)
	while not _rival.fire_steps and _wolf.finisher:
		_wait(1)
	assert_gt(_rival.fire_steps, 0)


func _is_scorch(event: FightEvent) -> bool:
	return event.type == FightEvent.Type.SCORCH

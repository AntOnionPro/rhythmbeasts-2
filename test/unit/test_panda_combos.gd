extends "res://test/combo_test.gd"

const PX := FightSimulation.UNITS_PER_PIXEL


func before_each() -> void:
	_start(FightSimulation.Mode.MUSICAL, PANDA, WOLF)


func test_the_catapult_throws_the_rival_over_its_head() -> void:
	var combo := PANDA.combos[CATAPULT - 1]
	for distance: int in [0, 60, 125]:
		before_each()
		_press_keys([1, 1])
		_wolf.x = 1200 * PX
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		var start := _wolf.x
		_press(2)
		assert_eq(_wolf.finisher, CATAPULT)
		var over := 0
		for i in combo.startup_steps + combo.active_steps + combo.recovery_steps:
			_wait(1)
			if absi(_rival.x - _wolf.x) < FightSimulation.BODY_WIDTH / 4:
				over = maxi(over, _wolf.y - _rival.y)
		assert_eq(_find_combos(), ["CATAPULTA"], "%d pixels" % distance)
		assert_gt(over, FightSimulation.BODY_HEIGHT, "over its head and not through it")
		_wait(12)
		assert_eq(_wolf.x, start)
		assert_true(_rival.on_floor)
		var behind := FightSimulation.BODY_WIDTH + combo.knockback * PX
		assert_almost_eq(_wolf.x - _rival.x, behind, PX)
		assert_eq(_wolf.facing, -1, "it turns to them")


func test_the_catapult_needs_room_behind() -> void:
	_press_keys([1, 1])
	_wolf.x = _simulation._stage.clamp_x(0)
	_rival.x = _wolf.x + FightSimulation.BODY_WIDTH
	_press(2)
	_wait(60)
	assert_eq(_find_combos(), ["CATAPULTA"])
	assert_gt(_rival.x, _wolf.x + FightSimulation.BODY_WIDTH, "they go forward")
	assert_true(_rival.on_floor)


func test_the_vault_reaches_who_is_far() -> void:
	var combo := PANDA.combos[VAULT - 1]
	for distance: int in [10, 120, 230]:
		before_each()
		_press_keys([2, 2])
		_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + distance * PX
		_press(1)
		assert_eq(_wolf.finisher, VAULT)
		_wait(combo.startup_steps - 1)
		assert_eq(_find_combos(), [])
		assert_false(_wolf.on_floor)
		_wait(2)
		assert_eq(_find_combos(), ["PÉRTIGA"], "%d pixels" % distance)
		_wait(BEAT_STEPS)
		assert_true(_wolf.on_floor)
		assert_gt(_rival.x, _wolf.x)


func test_the_flower_throws_up_and_can_be_followed() -> void:
	_press_keys([2, 1, 2])
	_get_close()
	_press(2)
	assert_eq(_wolf.finisher, FLOWER)
	_wait(20)
	assert_eq(_find_combos(), ["FLOR DE CEREZO"])
	assert_false(_rival.on_floor)
	var jump := FighterCommand.new()
	jump.jump = true
	_advance(jump)
	_wait(BEAT_STEPS - 22)
	for i in 2:
		_press(1)
		_wait(BEAT_STEPS - 1)
		assert_eq(_rival.air_hits, i + 1)
	_press(2)
	_wait(22)
	assert_true(_rival.on_floor, "sent down")


func test_the_flower_brings_its_fans_back() -> void:
	var fan := _wolf.fans[0]
	fan.x = _wolf.x - 500 * PX
	fan.y = _wolf.y
	fan.change(FanState.Status.LANDED)
	_press_keys([2, 1, 2])
	assert_eq(fan.status, FanState.Status.LANDED)
	_get_close()
	_press(2)
	_wait(14)
	assert_eq(fan.status, FanState.Status.RETURNING)
	assert_eq(_wolf.fans[1].status, FanState.Status.HELD, "it was in its hand")
	_wait(FanMove.RETURN_STEPS)
	assert_eq(fan.status, FanState.Status.HELD)

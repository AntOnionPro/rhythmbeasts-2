extends "res://test/combo_test.gd"


func test_the_keys_leave_room_for_the_combos_of_the_song() -> void:
	for character in CHARACTERS:
		for combo in character.combos:
			var has_pair := false
			var has_change := false
			for i in combo.keys.size() - 1:
				has_pair = has_pair or combo.keys[i] == combo.keys[i + 1]
				has_change = has_change or combo.keys[i] != combo.keys[i + 1]
			assert_true(has_pair and has_change, combo.title)
			assert_lte(combo.keys.size(), ComboData.MAX_KEYS, combo.title)
			assert_gt(combo.chain_step, combo.startup_steps, combo.title)
			assert_ne(combo.summary, "", combo.title)
			for other in character.combos:
				if other != combo:
					assert_eq(_find_inside(combo.keys, other.keys), -1, combo.title)


func test_the_keys_in_order_end_in_another_move() -> void:
	_press_keys([1, 1])
	assert_eq(_wolf.finisher, 0)
	_get_close()
	_press(2)
	assert_eq(_wolf.finisher, FANG)
	_wait(BEAT_STEPS)
	assert_eq(_find_combos(), ["COLMILLO"])
	assert_eq(_wolf.combo, 3, "it also counts")
	assert_eq(_wolf.combo_keys, [] as Array[int], "it starts again")


func test_the_song_comes_first_when_it_is_past_its_half() -> void:
	var patterns: Array[SongPattern] = [preload("res://data/patterns/eruption.tres")]
	_wolf.pattern_hits = [0, 2, 4] as Array[int]
	assert_false(PatternTracker.is_near_the_end(_wolf, 6, patterns), "too soon")
	_wolf.pattern_hits = [0, 2, 4, 6] as Array[int]
	assert_true(PatternTracker.is_near_the_end(_wolf, 7, patterns))
	assert_false(PatternTracker.is_near_the_end(_wolf, 8, patterns), "another rhythm")


func test_a_blocked_or_missed_hit_cuts_it() -> void:
	_press_keys([1])
	_get_close()
	var block := FighterCommand.new()
	block.block = true
	# The pig is slow to do it.
	_wait(PIG.block_delay_steps + 1, block)
	_press(1, block)
	_wait(BEAT_STEPS, block)
	_get_close()
	_press(2)
	assert_eq(_wolf.finisher, 0, "blocked")

	before_each()
	_press_keys([1])
	_rival.x += 900 * FightSimulation.UNITS_PER_PIXEL
	_press(1)
	_wait(BEAT_STEPS)
	_get_close()
	_press(2)
	assert_eq(_wolf.finisher, 0, "missed")


func test_off_the_beat_it_is_the_usual_attack() -> void:
	_press_keys([1, 1])
	_get_close()
	_press(2, null, 200)
	assert_eq(_wolf.finisher, 0)


func test_in_a_free_fight_only_the_order_counts() -> void:
	_start(FightSimulation.Mode.FREE)
	_press_keys([1, 1], 130)
	_get_close()
	_press(2, null, 170)
	assert_eq(_wolf.finisher, FANG)
	_wait(BEAT_STEPS)
	assert_eq(_find_combos(), ["COLMILLO"])


func test_the_extra_damage_needs_another_combo_first() -> void:
	var bonus: Array[int] = []
	for keys: Array in [[1, 1, 2], [1, 1, 2], [1, 2, 2, 1], [1, 1, 2]]:
		_events.clear()
		_rival.health = FighterState.MAX_HEALTH
		_press_keys(keys)
		_wait(80)
		var found := _events.filter(_is_combo)
		assert_eq(found.size(), 1)
		bonus.append(found[0].damage)
	assert_eq(bonus, [10, 0, 18, 10] as Array[int])


func test_the_fang_moves_forward_and_pushes_far() -> void:
	_press_keys([1, 1])
	_rival.x = _wolf.x + FightSimulation.BODY_WIDTH + 230 * FightSimulation.UNITS_PER_PIXEL
	var start := _wolf.x
	var rival_start := _rival.x
	_press(2)
	_wait(BEAT_STEPS)
	assert_gt(_wolf.x - start, 100 * FightSimulation.UNITS_PER_PIXEL)
	assert_gt(_rival.x - rival_start, 250 * FightSimulation.UNITS_PER_PIXEL)


func test_the_stalk_goes_over_the_rival_and_hits_from_behind() -> void:
	_press_keys([2, 1])
	_get_close()
	var combo := WOLF.combos[STALK - 1]
	_press(1)
	assert_eq(_wolf.finisher, STALK)
	var highest := _wolf.y
	var floor_y := _wolf.y
	for i in combo.move_step + combo.move_steps:
		_wait(1)
		highest = mini(highest, _wolf.y)
	assert_almost_eq(floor_y - highest, combo.move_height * FightSimulation.UNITS_PER_PIXEL, 2500)
	assert_gt(_wolf.x, _rival.x + FightSimulation.BODY_WIDTH - 1)
	assert_eq(_wolf.facing, -1)
	assert_true(_wolf.on_floor)
	_wait(8)
	assert_eq(_find_combos(), ["ACECHO"])


func test_without_room_behind_it_falls_on_its_side() -> void:
	_rival.x = _simulation._stage.clamp_x(1_000_000)
	_press_keys([2, 1])
	_rival.x = _simulation._stage.clamp_x(1_000_000)
	_get_close()
	_press(1)
	_wait(BEAT_STEPS)
	assert_lt(_wolf.x, _rival.x)
	assert_eq(_wolf.facing, 1)
	assert_eq(_find_combos(), ["ACECHO"])


func test_being_hit_while_jumping_does_not_send_it_higher() -> void:
	_press_keys([2, 1])
	_get_close()
	_press(1)
	_wait(8)
	assert_lt(_wolf.velocity_y, 0)
	HitEffects.interrupt(_wolf, 12)
	assert_eq(_wolf.velocity_y, 0)
	assert_eq(_wolf.finisher, 0)


func test_the_next_key_is_the_one_of_the_closest_combo() -> void:
	for one: Array in [[[], 1], [[1], 1], [[1, 1], 2], [[1, 2], 2], [[1, 2, 2], 1], [[2, 1], 1]]:
		_wolf.combo_keys.assign(one[0])
		assert_eq(FixedCombos.get_next_key(_wolf, WOLF.combos), one[1], str(one[0]))


func test_a_copy_has_the_same_values() -> void:
	_press_keys([1, 1])
	_get_close()
	_press(2)
	_wolf.last_combo = 2
	_wolf.air_hits = 1
	_wolf.attack_in_air = true
	assert_eq(_wolf.copy().to_array(), _wolf.to_array())


func _find_inside(keys: Array[int], other: Array[int]) -> int:
	for i in keys.size() - other.size() + 1:
		if keys.slice(i, i + other.size()) == other:
			return i
	return -1

extends GutTest

const WOLF := preload("res://data/characters/wolf.tres")
const PIG := preload("res://data/characters/pig.tres")
const PANDA := preload("res://data/characters/panda.tres")
const EAGLE := preload("res://data/characters/eagle.tres")
const TURTLE := preload("res://data/characters/turtle.tres")
const EASY := preload("res://data/cpu/easy.tres")
const HARD := preload("res://data/cpu/hard.tres")
const ROUNDS := 200

var _skin: FighterSkin
var _fighter: FighterState


func before_each() -> void:
	_open(WOLF)


func test_each_move_goes_through_all_its_frames() -> void:
	_check_moves(
		WOLF, WolfFrames.COMBOS, WolfFrames.COMBO_ENDS, WolfFrames.AIR_ATTACKS, WolfFrames.AIR_ENDS
	)
	_check_moves(
		PIG, PigFrames.COMBOS, PigFrames.COMBO_ENDS, PigFrames.AIR_ATTACKS, PigFrames.AIR_ENDS
	)
	_check_moves(
		PANDA,
		PandaFrames.COMBOS,
		PandaFrames.COMBO_ENDS,
		PandaFrames.AIR_ATTACKS,
		PandaFrames.AIR_ENDS
	)
	_check_moves(
		EAGLE,
		EagleFrames.COMBOS,
		EagleFrames.COMBO_ENDS,
		EagleFrames.AIR_ATTACKS,
		EagleFrames.AIR_ENDS
	)
	_check_moves(
		TURTLE,
		TurtleFrames.COMBOS,
		TurtleFrames.COMBO_ENDS,
		TurtleFrames.AIR_ATTACKS,
		TurtleFrames.AIR_ENDS
	)
	var body: Sprite2D = _skin.get_node("%Sprite")
	assert_lt(TurtleFrames.AIR_ATTACKS[1] + 4, body.hframes * body.vframes)


func test_the_air_goes_with_the_body() -> void:
	_fighter.status = FighterState.Status.ATTACKING
	_fighter.attack = 1
	_fighter.finisher = 1
	_fighter.attack_step = 12
	_skin.show_state(_fighter, WOLF.combos[0], 0.0, 0.0)
	for layer: Sprite2D in [_skin.get_node("%MoveBack"), _skin.get_node("%MoveFront")]:
		assert_true(layer.visible)
		assert_eq(layer.frame, _get_frame() - WolfFrames.MOVES)
	_fighter.finisher = 0
	_skin.show_state(_fighter, WOLF.attacks[0], 0.0, 0.0)
	assert_false(_skin.get_node("%MoveBack").visible)


func test_it_only_turns_when_it_jumps_while_running() -> void:
	_fighter.running = true
	_fighter.on_floor = false
	_fighter.velocity_y = 100
	_skin.show_state(_fighter, null, 20.0, 0.0)
	assert_lt(_get_frame(), WolfFrames.MOVES, "it went off a ledge")
	for speed: int in [-FightSimulation.JUMP_SPEED, 0]:
		_fighter.velocity_y = speed
		_skin.show_state(_fighter, null, 20.0, 0.0)
	assert_eq(_get_frame(), WolfFrames.TURN + 2)
	_fighter.running = false
	_skin.show_state(_fighter, null, 5.0, 0.0)
	assert_lt(_get_frame(), WolfFrames.MOVES, "a usual jump")


func test_the_pig_turns_without_its_fire() -> void:
	_open(PIG)
	_fighter.running = true
	_fighter.on_floor = false
	for speed: int in [-FightSimulation.JUMP_SPEED, 0]:
		_fighter.velocity_y = speed
		_skin.show_state(_fighter, null, 20.0, 0.0)
	assert_eq(_get_frame(), PigFrames.TURN + 2)
	assert_false(_skin.get_node("%MoveFront").visible)


func test_the_fist_flies_as_far_as_it_hits_and_comes_back() -> void:
	_open(PIG)
	var rocket := PIG.combos[PigFrames.ROCKET - 1]
	var fist: Sprite2D = _skin.get_node("%Fist")
	_fighter.status = FighterState.Status.ATTACKING
	_fighter.attack = 2
	_fighter.finisher = PigFrames.ROCKET
	_fighter.thrown_distance = 300 * FightSimulation.UNITS_PER_PIXEL
	var places: Array[float] = []
	for step in range(1, rocket.startup_steps + rocket.active_steps + rocket.recovery_steps):
		_fighter.attack_step = step
		_skin.show_state(_fighter, rocket, 0.0, 0.0)
		assert_eq(fist.visible, step >= PigSkin.FIST_FIRST and step <= PigSkin.FIST_LAST)
		if fist.visible:
			places.append(fist.position.x)
	assert_almost_eq(places.max() * StageView.PIXEL_SIZE, 300.0, 1.0)
	assert_lt(places[-1], places[0] + 10.0, "it is back")


func test_the_geyser_bursts_under_the_rival_and_goes_on_alone() -> void:
	var state := FightSimulation.create_state()
	var stage := StageData.new()
	var turtle := state.fighters[0]
	var combo := TURTLE.combos[TurtleFrames.GEYSER - 1]
	var effects: TurtleEffects = add_child_autofree(TURTLE.effects.instantiate())
	effects.stage = stage
	effects.set_look(TURTLE, false)
	var geyser: Sprite2D = effects.get_node("Geyser")
	var units := float(FightSimulation.UNITS_PER_PIXEL)
	turtle.status = FighterState.Status.ATTACKING
	turtle.attack = 1
	turtle.finisher = TurtleFrames.GEYSER
	for step in range(1, combo.startup_steps + 4):
		state.step = step
		turtle.attack_step = step
		turtle.thrown_distance = roundi((55 + combo.get_reach(step)) * units)
		state.fighters[1].x = turtle.x + roundi(210 * units)
		effects.show_state(state, state, 0, 0.0)
		assert_eq(geyser.visible, step >= TurtleEffects.GEYSER_STEP)
		assert_lt(geyser.frame, TurtleEffects.SWELL_FRAMES, "it still runs under the floor")
	turtle.attack_contact = FighterState.Contact.HIT
	effects.show_state(state, state, 0, 0.0)
	assert_eq(geyser.frame, TurtleEffects.SWELL_FRAMES, "it bursts")
	var place := geyser.position
	assert_almost_eq(place.x, turtle.x / units + 210.0, 1.0)
	turtle.finisher = 0
	turtle.x += 5000
	var frames: Array[int] = []
	for i in TurtleEffects.GEYSER_STEPS + 1:
		effects.show_state(state, state, 0, 0.0)
		assert_true(geyser.visible, "the turtle has already jumped")
		assert_eq(geyser.position, place)
		if geyser.frame not in frames:
			frames.append(geyser.frame)
		state.step += 1
	assert_eq(frames, range(TurtleEffects.SWELL_FRAMES, geyser.hframes) as Array[int])
	effects.show_state(state, state, 0, 0.0)
	assert_false(geyser.visible)


func test_the_geyser_of_a_miss_bursts_at_the_end() -> void:
	var state := FightSimulation.create_state()
	var combo := TURTLE.combos[TurtleFrames.GEYSER - 1]
	var effects: TurtleEffects = add_child_autofree(TURTLE.effects.instantiate())
	effects.stage = StageData.new()
	effects.set_look(TURTLE, false)
	state.fighters[0].finisher = TurtleFrames.GEYSER
	state.fighters[0].attack_step = combo.startup_steps + combo.flight_steps + 1
	effects.show_state(state, state, 0, 0.0)
	assert_eq((effects.get_node("Geyser") as Sprite2D).frame, TurtleEffects.SWELL_FRAMES)
	state.fighters[0].finisher = 0
	state.step = 0
	effects._burst_step = 500
	effects.show_state(state, state, 0, 0.0)
	assert_false((effects.get_node("Geyser") as Sprite2D).visible, "another round")


func test_who_is_on_fire_has_flames() -> void:
	var fire: BodyFire = add_child_autofree(BodyFire.new())
	fire.show_state(_fighter)
	assert_false(fire.visible)
	for steps: int in [90, 3]:
		_fighter.fire_steps = steps
		fire.show_state(_fighter)
		assert_true(fire.visible)
	assert_lt(fire.modulate.a, 0.6, "about to go out")


func test_the_lines_are_only_for_who_is_fast() -> void:
	var before := Settings.style_strength
	Settings.style_strength = Settings.NORMAL_STYLE
	var lines: SpeedLines = add_child_autofree(SpeedLines.new())
	var walk := float(FightSimulation.WALK_SPEED) / FightSimulation.UNITS_PER_PIXEL
	var run := float(FightSimulation.RUN_SPEED) / FightSimulation.UNITS_PER_PIXEL
	lines.show_speed(walk, 0.1)
	assert_false(lines.visible, "walking")
	lines.show_speed(-run, 0.1)
	assert_true(lines.visible, "running")
	Settings.style_strength = 0
	lines.show_speed(-run, 0.1)
	assert_false(lines.visible, "without effects")
	Settings.style_strength = before


func test_each_one_leaves_something_of_its_own() -> void:
	var before := Settings.style_strength
	Settings.style_strength = Settings.NORMAL_STYLE
	var lines: SpeedLines = add_child_autofree(SpeedLines.new())
	var rings: ImpactRings = add_child_autofree(ImpactRings.new())
	var sheets: Array[Texture2D] = []
	for character: CharacterData in [WOLF, PIG, PANDA, EAGLE, TURTLE]:
		lines.set_character(character)
		lines.show_speed(20.0, 0.1)
		assert_true(lines.visible)
		assert_eq(lines._marks != null, character != WOLF, "the wolf leaves air")
		rings.open(Vector2.ZERO, Vector2.UP, character)
		assert_does_not_have(sheets, rings._sheet)
		sheets.append(rings._sheet)
		if character.rings:
			assert_eq(character.rings.get_size(), ImpactRings.AIR.get_size())
	Settings.style_strength = before


func test_only_the_good_rivals_look_for_the_combos() -> void:
	assert_eq(_count_completed(EASY), 0)
	assert_gt(_count_completed(HARD), ROUNDS / 2)


func _open(character: CharacterData) -> void:
	_skin = add_child_autofree(character.skin.instantiate())
	_fighter = FightSimulation.create_state().fighters[0]


func _check_moves(
	character: CharacterData,
	combos: Array[int],
	combo_ends: Array[Array],
	airs: Array[int],
	air_ends: Array[Array]
) -> void:
	_open(character)
	_fighter.status = FighterState.Status.ATTACKING
	_fighter.attack = 1
	for i in character.combos.size():
		_fighter.finisher = i + 1
		_check_frames(character.combos[i], combos[i], combo_ends[i])
	_fighter.finisher = 0
	_fighter.attack_in_air = true
	for i in character.air_attacks.size():
		_fighter.attack = i + 1
		_check_frames(character.air_attacks[i], airs[i], air_ends[i])


func _check_frames(data: AttackData, first: int, ends: Array) -> void:
	var combo := data as ComboData
	if not combo or not combo.flight_steps:
		assert_has(ends, data.startup_steps, "the hit starts with a frame")
	var seen: Array[int] = []
	for step in range(1, data.startup_steps + data.active_steps + data.recovery_steps + 1):
		_fighter.attack_step = step
		_skin.show_state(_fighter, data, 0.0, 0.0)
		if not _get_frame() in seen:
			seen.append(_get_frame())
	assert_eq(seen, range(first, first + ends.size() + 1) as Array[int])


func _get_frame() -> int:
	return (_skin.get_node("%Sprite") as Sprite2D).frame


## How many times it would end a combo that is one attack away.
func _count_completed(data: CpuData) -> int:
	var cpu: CpuController = autofree(CpuController.new())
	cpu.data = data
	cpu.combos = WOLF.combos
	_fighter.combo_keys = [1, 1] as Array[int]
	var count := 0
	for i in ROUNDS:
		var attack := cpu._follow_combo(_fighter, i % 2 + 1)
		if FixedCombos.find(_fighter, attack, WOLF.combos):
			count += 1
	return count

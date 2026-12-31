extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const SOUNDS_DIR := "res://data/sounds"

var _scene: Node2D
var _sounds: FightSounds
var _stage: StageView
var _before: FightState
var _after: FightState


func before_each() -> void:
	MatchSetup.clear()
	_scene = add_child_autofree(FIGHT_SCENE.instantiate())
	_scene.set_physics_process(false)
	_sounds = _scene.get_node("%Sounds")
	_stage = _scene._stage_view
	_before = FightSimulation.create_state()
	_after = _before.copy()


func test_every_sound_has_a_file_and_does_not_repeat() -> void:
	for file in ResourceLoader.list_directory(SOUNDS_DIR):
		var sound: SoundData = load(SOUNDS_DIR.path_join(file))
		assert_not_null(sound.stream, file)
		assert_between(sound.stream.get_length(), 0.02, 2.5, file)
		var wav := sound.stream as AudioStreamWAV
		assert_true(not wav or wav.loop_mode == AudioStreamWAV.LOOP_DISABLED, file)


func test_each_event_has_its_sound() -> void:
	var expected: Dictionary[FightEvent.Type, SoundData] = {
		FightEvent.Type.BLOCK: _sounds.block,
		FightEvent.Type.HAY: _sounds.hay_break,
		FightEvent.Type.GUARD_BREAK: _sounds.guard_break,
		FightEvent.Type.BURN: _sounds.burn,
		FightEvent.Type.SCORCH: _sounds.scorch,
		FightEvent.Type.KNOCKOUT: _sounds.knockout,
	}
	for type in expected:
		assert_not_null(expected[type])
		assert_eq(_get_sounds([FightEvent.new(type, 0)]), [expected[type]] as Array[SoundData])
	for attack: int in [1, 2, SpecialMove.ATTACK]:
		var hit := FightEvent.new(FightEvent.Type.HIT, 0)
		hit.attack = attack
		assert_eq(_get_sounds([hit]), [_sounds.hits[attack - 1]] as Array[SoundData])
		hit.is_weak = true
		assert_eq(_get_sounds([hit]), [_sounds.weak_hit] as Array[SoundData])


func test_each_swipe_of_the_special_move_sounds() -> void:
	_after.fighters[0].special_swipes = 1
	assert_eq(_get_sounds([]), [_sounds.swings[SpecialMove.ATTACK - 1]] as Array[SoundData])
	_before = _after.copy()
	assert_eq(_get_sounds([]).size(), 0, "only when it starts")


func test_the_hit_that_wins_the_match_has_its_own_sound() -> void:
	_after.fighters[0].rounds_won = MatchRules.ROUNDS_TO_WIN
	var events: Array[FightEvent] = [FightEvent.new(FightEvent.Type.KNOCKOUT, 1)]
	assert_eq(_get_sounds(events), [_sounds.final_knockout] as Array[SoundData])


func test_only_the_attacks_of_the_player_on_time_shine() -> void:
	for fighter in 2:
		for on_time: bool in [false, true]:
			_after = _before.copy()
			_after.fighters[fighter].attack = 2
			_after.fighters[fighter].attack_step = 1
			_after.fighters[fighter].attack_on_time = on_time
			var expected: Array[SoundData] = [_sounds.swings[1]]
			if on_time and fighter == 0:
				expected.append(_sounds.on_time)
			assert_eq(_get_sounds([]), expected)
	_before = _after.copy()
	_after.fighters[1].attack_step = 2
	assert_eq(_get_sounds([]).size(), 0, "only when it starts")


func test_the_objects_of_the_stages_sound() -> void:
	_after.fighters[0].has_hay = true
	assert_eq(_get_sounds([]), [_sounds.hay_take] as Array[SoundData])
	_after = _before.copy()
	_before.fall_beats = [LavaFalls.WARNING_BEATS + LavaFalls.FALLING_BEATS + 1]
	_after.fall_beats = [LavaFalls.WARNING_BEATS + LavaFalls.FALLING_BEATS]
	assert_eq(_get_sounds([]), [_sounds.lava_warning] as Array[SoundData])
	_before.fall_beats = [LavaFalls.FALLING_BEATS + 1]
	_after.fall_beats = [LavaFalls.FALLING_BEATS]
	assert_eq(_get_sounds([]), [_sounds.lava_fall] as Array[SoundData])
	_before = _after.copy()
	_after.spring_steps = [0, FightSimulation.SPRING_STEPS]
	var drum: Array[FightEvent] = [FightEvent.new(FightEvent.Type.DRUM, 0)]
	for path: String in ["cherry", "sky"]:
		var data: StageData = load("res://data/stages/%s.tres" % path)
		_stage = autofree(data.scene.instantiate())
		assert_not_null(_stage.spring_sound)
		assert_not_null(_stage.drum_sound)
		var expected: Array[SoundData] = [_stage.spring_sound, _stage.drum_sound]
		assert_eq(_get_sounds(drum), expected)


func test_a_sound_can_be_missing_and_the_same_one_uses_one_player() -> void:
	var player: SoundPlayer = add_child_autofree(SoundPlayer.new())
	player.play(null)
	player.play(SoundData.new())
	assert_eq(player.get_child_count(), 0)
	for i in 5:
		player.play(_sounds.block)
	assert_eq(player.get_child_count(), 1)
	assert_eq((player.get_child(0) as AudioStreamPlayer).bus, SoundPlayer.BUS)
	assert_ne(AudioServer.get_bus_index(SoundPlayer.BUS), -1)


func _get_sounds(events: Array[FightEvent]) -> Array[SoundData]:
	return _sounds.get_sounds(_before, _after, events, _stage)

extends GutTest

const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const STAGE: StageData = preload("res://data/stages/farm.tres")


func before_each() -> void:
	MatchSetup.clear()


func after_each() -> void:
	MatchSetup.clear()
	get_tree().paused = false


func test_the_menu_practice_starts_with_a_song_after_the_entrance() -> void:
	MatchSetup.stage = STAGE
	MatchSetup.is_practice = true
	MatchSetup.give_stage_view(STAGE.scene.instantiate())
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	assert_true(scene._is_training())
	await wait_seconds(MatchEntrance.TIME + 0.4)
	assert_true(scene._is_training())
	assert_true((scene.get_node("%Music") as Conductor).playing)


func test_the_song_is_heard_when_leaving_the_entrance_to_practice() -> void:
	MatchSetup.stage = STAGE
	MatchSetup.give_stage_view(STAGE.scene.instantiate())
	var scene: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	var music: Conductor = scene.get_node("%Music")
	assert_false(music.playing)
	scene._switch_practice()
	assert_true(music.playing)
	assert_true(scene._is_training())


func test_landing_on_a_rival_leaves_the_feet_on_its_head() -> void:
	var state := FightSimulation.create_state()
	var judge := BeatJudge.new(120, 0, 80)
	var simulation := FightSimulation.new(judge, [], MatchRules.new(0))
	var above := state.fighters[0]
	var below := state.fighters[1]
	above.x = below.x
	above.y = below.y - 400 * FightSimulation.UNITS_PER_PIXEL
	above.on_floor = false
	for i in 60:
		simulation.advance(state, [FighterCommand.new(), FighterCommand.new()])
	assert_eq(below.y - above.y, FightSimulation.BODY_HEIGHT)

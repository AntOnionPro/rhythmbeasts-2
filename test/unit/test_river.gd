extends GutTest

const RIVER_SCENE := preload("res://src/story/river/river_screen.tscn")
const FAST := 12.0

var _screen: RiverScreen
var _view: RiverView
var _dialogue: DialogueBox


func before_each() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()
	_screen = RIVER_SCENE.instantiate()
	add_child_autofree(_screen)
	_view = _screen.get_node("%River")
	_dialogue = _screen.get_node("%Dialogue")


func after_each() -> void:
	Engine.time_scale = 1.0


func after_all() -> void:
	DirAccess.remove_absolute(Progress.path)
	Progress.restore()


func test_every_pose_has_a_drawing() -> void:
	for pose in RiverView.POSES:
		var look := RiverView.POSES[pose]
		var size: Vector2 = (look[0] as Texture2D).get_size() / CouncilHouse.FRAME
		for frame: int in look[1]:
			assert_lt(frame, int(size.x * size.y), pose)


func test_kim_answers_the_light_and_the_chapter_ends() -> void:
	Engine.time_scale = FAST
	var texts: Array[String] = []
	var knocks := 0
	var flashes := 0
	var was_kim := &""
	var was_flashing := false
	var start := Time.get_ticks_msec()
	while not _view.can_leave and Time.get_ticks_msec() - start < 20000:
		if _dialogue.is_open:
			texts.append("%s: %s" % [_dialogue._speaker, _dialogue._text])
			_dialogue.advance()
			_dialogue.advance()
		if _view.kim == &"kim_knocks" and was_kim != _view.kim:
			knocks += 1
		if _view.is_flashing and not was_flashing:
			flashes += 1
		was_kim = _view.kim
		was_flashing = _view.is_flashing
		await get_tree().process_frame
	assert_true(_view.can_leave)
	assert_eq(knocks, 3)
	assert_eq(flashes, 9, "three times three")
	var expected: Array[String] = [
		"MEI: Ahí está. La señal de ataque.", "BO: ¿Qué pasa, Kim?", "KIM: ...Suena triste."
	]
	assert_eq(texts, expected)
	assert_true(Progress.is_done(RiverScreen.PART))


func test_the_light_goes_on_when_nothing_else_is_seen() -> void:
	_view.travel = 700.0
	assert_between(_view.get_light().x, 300.0, 460.0, "the lighthouse is always seen")

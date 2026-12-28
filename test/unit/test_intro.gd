extends GutTest

const INTRO_SCENE := preload("res://src/ui/intro/intro.tscn")

var _intro: Control


func before_each() -> void:
	_intro = INTRO_SCENE.instantiate()
	add_child_autofree(_intro)
	_intro.set_process(false)


func test_is_the_first_scene() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_eq(ResourceUID.ensure_path(main_scene), INTRO_SCENE.resource_path)
	assert_true(ResourceLoader.exists(_intro.MENU_SCENE))


func test_the_logo_is_centered_and_not_so_big() -> void:
	_intro._process(2.0)
	var flame: Rect2 = _intro.get_node("%Flame").get_global_rect()
	var logo := flame.merge(_intro.get_node("%Name").get_global_rect())
	var screen := _intro.get_global_rect()
	assert_almost_eq(logo.get_center(), screen.get_center(), Vector2.ONE * 2.0)
	assert_lt(logo.size.y, screen.size.y * 0.4)


func test_the_flame_sounds_and_follows_the_volume_of_the_effects() -> void:
	var sound: AudioStreamPlayer = _intro.get_node("%Sound")
	assert_true(sound.playing)
	assert_eq(sound.bus, &"Effects")
	assert_gt(sound.stream.get_length(), _intro.NAME_BEAT * _intro.SECONDS_PER_BEAT)


func test_the_flame_grows_before_the_name() -> void:
	var flame: ShaderMaterial = _intro.get_node("%Flame").material
	assert_eq(flame.get_shader_parameter("grown"), 0.0)
	assert_false(_intro.get_node("%Name").visible)
	_intro._process(_intro.NAME_BEAT * _intro.SECONDS_PER_BEAT + 0.001)
	assert_gt(flame.get_shader_parameter("grown") as float, 1.0)
	assert_true(_intro.get_node("%Name").visible)
	assert_false(_intro._is_leaving)


func test_it_can_be_skipped_but_not_by_moving_the_mouse() -> void:
	_intro._input(InputEventMouseMotion.new())
	assert_false(_intro._is_leaving)
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	_intro._input(key)
	assert_false(_intro._is_leaving, "only when it is pressed")
	key.pressed = true
	_intro._input(key)
	# It is freed before it changes the scene, that would take the tests away.
	assert_true(_intro._is_leaving)

extends GutTest

const MENU_SCENE := preload("res://src/ui/main_menu.tscn")
const TEXTS: Array[String] = [
	"COMBATE 1VS1", "PRÁCTICA", "ONLINE", "HISTORIA", "PERSONALIZAR", "CONFIGURACIÓN", "SALIR"
]
const ANIMATION_WAIT := MenuOption.ANIMATION_TIME + 0.1

var _viewport: SubViewport
var _options: Array[MenuOption]
var _menu: Control


func before_each() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1920, 1080)
	add_child_autofree(_viewport)
	_menu = MENU_SCENE.instantiate()
	_viewport.add_child(_menu)
	_options.assign(_menu.get_node("%Options").get_children())
	await wait_process_frames(2)


func test_is_the_first_scene() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_eq(ResourceUID.ensure_path(main_scene), MENU_SCENE.resource_path)


func test_options_are_in_order() -> void:
	assert_eq(_options.map(func(option: MenuOption) -> String: return option.text), TEXTS)


func test_only_available_options_do_something() -> void:
	for option in _options:
		var available: bool = option.material.get_shader_parameter("available")
		assert_eq(
			available,
			option.text in ["COMBATE 1VS1", "PRÁCTICA", "CONFIGURACIÓN", "SALIR"],
			option.text
		)
		var expected := 1 if available else 0
		assert_eq(option.pressed.get_connections().size(), expected, option.text)


func test_option_grows_under_the_cursor_and_shrinks_back() -> void:
	for option in _options:
		_move_mouse(option.get_global_rect().get_center())
		await wait_seconds(ANIMATION_WAIT)
		assert_almost_eq(option.scale.x, MenuOption.SELECTED_SCALE, 0.001, option.text)
	_move_mouse(Vector2(100, 700))
	await wait_seconds(ANIMATION_WAIT)
	for option in _options:
		assert_almost_eq(option.scale.x, MenuOption.REST_SCALE, 0.001, option.text)


func test_options_fit_without_overlapping() -> void:
	for selected in _options:
		selected.grab_focus()
		await wait_seconds(ANIMATION_WAIT)
		for i in _options.size():
			var rect := _options[i].get_global_rect()
			assert_true(_menu.get_global_rect().encloses(rect), "%s fits" % _options[i].text)
			if i > 0:
				var previous := _options[i - 1].get_global_rect()
				assert_false(rect.intersects(previous), "%s overlaps" % _options[i].text)


func test_plays_another_song_when_one_ends() -> void:
	var music: Conductor = _menu.get_node("Music")
	for i in 6:
		assert_true(music.playing)
		assert_false((music.stream as AudioStreamOggVorbis).loop, "it has to end")
		var previous := music.bpm
		music.finished.emit()
		assert_ne(music.bpm, previous, "a different song")


func test_picks_every_song_but_the_previous_one() -> void:
	var songs: Array[SongData] = _menu.songs
	var picked := {}
	for i in 100:
		var song: SongData = _menu.pick_song(songs, songs[0])
		picked[song] = true
	assert_eq(picked.size(), songs.size() - 1)
	assert_does_not_have(picked, songs[0])
	var only: Array[SongData] = [songs[0]]
	assert_eq(_menu.pick_song(only, songs[0]), songs[0], "there is no other")


func _move_mouse(to: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	_viewport.push_input(event)


func test_the_options_go_from_blue_to_green() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var last := -1.0
	for option: MenuOption in menu.get_node("%Options").get_children():
		var tint: float = (option.material as ShaderMaterial).get_shader_parameter("tint")
		assert_gt(tint, last)
		last = tint
	assert_eq(last, 1.0)

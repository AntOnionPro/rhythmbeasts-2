extends GutTest

const MENU_SCENE := preload("res://src/ui/main_menu.tscn")
const ART_SIZE := Vector2(640, 360)
## A beat on which nothing blinks nor strikes.
const BEAT := 5.0

var _background: MenuBackground


func before_each() -> void:
	_reset_settings()
	_background = add_child_autofree(MenuBackground.new())


func after_each() -> void:
	_reset_settings()


func test_every_background_has_all_of_its_layers() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	assert_eq(menu.backgrounds.size(), 6)
	var files := Array(ResourceLoader.list_directory("res://data/menu_backgrounds"))
	assert_eq(files.size(), menu.backgrounds.size(), "none is left out of the menu")
	for path: String in menu.backgrounds:
		var data := load(path) as MenuBackgroundData
		assert_not_null(data, path)
		assert_eq(data.layers[0].kind, MenuLayerData.Kind.ART, "%s covers everything" % path)
		var kinds := data.layers.map(func(layer: MenuLayerData) -> int: return layer.kind)
		assert_has(kinds, MenuLayerData.Kind.GLOW, "%s shines in the dark" % path)
		for layer in data.layers:
			assert_false(layer.textures.is_empty(), path)
			for texture in layer.textures:
				assert_not_null(texture, path)
				if texture:
					assert_eq(texture.get_size(), ART_SIZE, texture.resource_path)
			if layer.beat == MenuLayerData.Beat.BLINK and layer.kind != MenuLayerData.Kind.GLOW:
				assert_eq(layer.textures.size(), 2, "open and closed eyes")


func test_every_layer_is_drawn_behind_the_title() -> void:
	var menu: Control = add_child_autofree(MENU_SCENE.instantiate())
	var background: MenuBackground = menu.get_node("%Background")
	assert_lt(background.get_index(), menu.get_node("%Title").get_index())
	for path: String in menu.backgrounds:
		background.set_data(load(path))
		await wait_process_frames(1)
		assert_eq(background.get_child_count(), background.data.layers.size(), path)


func test_the_glow_and_the_night_leave_with_the_light() -> void:
	_show([_create_layer(), _create_layer(MenuLayerData.Kind.NIGHT_ART), _create_glow()])
	_light_up(0.0)
	assert_eq(_get_visible(), [true, true, true])
	assert_eq(_get_parameter(0, &"light"), 0.0)
	_light_up(1.0)
	assert_eq(_get_visible(), [true, false, false])
	assert_eq(_get_parameter(0, &"light"), 1.0)


func test_only_the_glow_and_the_lit_ones_go_out_between_songs() -> void:
	_show([_create_layer(), _create_layer(MenuLayerData.Kind.LIT), _create_glow()])
	_light_up(0.0)
	assert_eq(_get_parameter(1, &"light"), 1.0, "it has color in the dark")
	_background.light_up(0.0, 0.0, 0.0, 0.0, 0.0, BEAT)
	assert_eq(_get_visible(), [true, true, false])
	assert_eq(_get_parameter(1, &"light"), 0.0)


func test_it_moves_slower_in_the_dark() -> void:
	var layer := _create_layer()
	layer.scroll = Vector2(10, 0)
	var moved: Array[float] = []
	for light: float in [0.0, 1.0]:
		_show([layer])
		_light_up(light)
		moved.append((_get_parameter(0, &"offset") as Vector2).x)
	assert_eq(moved[1], 10.0 * BEAT)
	assert_between(moved[0], 0.1, moved[1] * 0.5)


func test_it_can_stay_still() -> void:
	var animated := _create_glow()
	animated.textures.append(PlaceholderTexture2D.new())
	animated.scroll = Vector2(10, 0)
	var rain := _create_glow()
	rain.needs_movement = true
	Settings.change(&"has_menu_movement", false)
	_show([animated, rain])
	_light_up(0.0)
	assert_eq(_get_parameter(0, &"offset"), Vector2.ZERO)
	assert_eq(_get_texture(0), animated.textures[0])
	assert_eq(_get_visible(), [true, false])


func test_the_flashes_follow_their_option() -> void:
	var party := _create_glow()
	party.textures.append(PlaceholderTexture2D.new())
	party.has_flashes = true
	var lightning := _create_glow()
	lightning.beat = MenuLayerData.Beat.STRIKE
	var seen: Array[bool] = []
	var frames: Array[Texture2D] = []
	var boosts: Array[float] = []
	for choice in Settings.FLASH_STRENGTHS.size():
		Settings.change(&"flashes", choice)
		_show([party, lightning, _create_layer()])
		_background.light_up(0.0, 0.0, 0.4, 1.0, 0.0, MenuBackground.STRIKE_CYCLE * 0.5 + 1.0)
		seen.append(_get_visible()[1])
		frames.append(_get_texture(0))
		boosts.append(_get_parameter(2, &"boost"))
	assert_eq(seen, [true, true, false])
	assert_eq(frames[0], party.textures[1])
	assert_eq(frames[2], party.textures[0], "always the same color")
	assert_gt(boosts[0], boosts[1])
	assert_eq(boosts[2], 0.0)


func test_a_bright_background_flashes_less() -> void:
	_show([_create_layer()])
	_background.light_up(1.0, 0.0, 0.4, 1.0, 0.0, BEAT)
	var normal: float = _get_parameter(0, &"boost")
	_background.data.flash = 0.5
	_background.light_up(1.0, 0.0, 0.4, 1.0, 0.0, BEAT)
	assert_almost_eq(_get_parameter(0, &"boost") as float, normal * 0.5, 0.001)


func test_blinks_and_gathers() -> void:
	var eyes := _create_glow()
	eyes.beat = MenuLayerData.Beat.BLINK
	var stars := _create_glow()
	stars.beat = MenuLayerData.Beat.GATHER
	_show([eyes, stars])
	_light_up(0.0, 1.0)
	assert_eq(_get_visible(), [true, false])
	_light_up(0.0, MenuBackground.BLINK_CYCLE - 0.1)
	assert_eq(_get_visible(), [false, true])
	_light_up(1.0, 20.0)
	_light_up(0.0, 21.0)
	assert_eq(_get_visible(), [true, false], "it starts again after the light")


func _reset_settings() -> void:
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func _create_layer(kind := MenuLayerData.Kind.ART) -> MenuLayerData:
	var layer := MenuLayerData.new()
	layer.kind = kind
	layer.textures.append(PlaceholderTexture2D.new())
	return layer


func _create_glow() -> MenuLayerData:
	return _create_layer(MenuLayerData.Kind.GLOW)


func _show(layers: Array[MenuLayerData]) -> void:
	for child in _background.get_children():
		_background.remove_child(child)
		child.queue_free()
	_background._rects.clear()
	var data := MenuBackgroundData.new()
	data.layers = layers
	_background.set_data(data)


func _light_up(light: float, beat := BEAT) -> void:
	_background.light_up(light, 0.0, 0.0, 1.0, 0.0, beat)


func _get_visible() -> Array:
	return _background.get_children().map(func(rect: TextureRect) -> bool: return rect.visible)


func _get_texture(index: int) -> Texture2D:
	return (_background.get_child(index) as TextureRect).texture


func _get_parameter(index: int, parameter: StringName) -> Variant:
	var rect: TextureRect = _background.get_child(index)
	return (rect.material as ShaderMaterial).get_shader_parameter(parameter)

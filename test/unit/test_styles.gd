extends GutTest

const SETTINGS_SCENE := preload("res://src/ui/settings/settings_menu.tscn")
const FIGHT_SCENE := preload("res://src/fight/fight_test.tscn")
const WOLF: CharacterData = preload("res://data/characters/wolf.tres")
const EAGLE: CharacterData = preload("res://data/characters/eagle.tres")
const PANDA: CharacterData = preload("res://data/characters/panda.tres")
const TURTLE: CharacterData = preload("res://data/characters/turtle.tres")
const LAVA: StageData = preload("res://data/stages/lava.tres")
const CHERRY: StageData = preload("res://data/stages/cherry.tres")
const STAGES: Array[String] = ["lava", "cherry", "farm", "sky", "beach"]
const PAINTED: Array[ArtStyle.Kind] = [
	ArtStyle.Kind.WATERCOLOR, ArtStyle.Kind.FLAT, ArtStyle.Kind.JELLY
]


func before_each() -> void:
	MatchSetup.clear()
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func after_each() -> void:
	MatchSetup.clear()
	DirAccess.remove_absolute(Settings.path)
	Settings.restore()


func test_every_choice_is_kept() -> void:
	var settings: SettingsMenu = add_child_autofree(SETTINGS_SCENE.instantiate())
	settings.open()
	(settings.get_node("%GraphicsOption") as Button).pressed.emit()
	assert_true(settings.get_node("%Graphics").visible)
	for option: String in ["Resolution", "Fps", "Vsync", "Strength", "Outline", "Style"]:
		(settings.get_node("%%%sOption" % option) as SettingOption).stepped.emit(1)
	Settings.restore()
	assert_eq(Settings.resolution, 1)
	assert_eq(Settings.fps_limit, 1)
	assert_eq(Engine.max_fps, 60)
	assert_false(Settings.has_vsync)
	assert_eq(Settings.style_strength, Settings.NORMAL_STYLE + 1)
	assert_eq(Settings.outline, 1)
	assert_false(Settings.has_styles)
	assert_eq(settings.get_node("%StyleOption").value, "SOLO PIXEL ART")
	(settings.get_node("%StrengthOption") as SettingOption).stepped.emit(1)
	assert_eq(Settings.style_strength, Settings.NORMAL_STYLE + 1, "it does nothing in pixel art")


func test_the_first_values() -> void:
	assert_true(Settings.has_styles)
	assert_eq(Settings.style_strength, Settings.NORMAL_STYLE)
	assert_eq(Settings.outline, 0)
	assert_eq(Settings.RESOLUTIONS[Settings.resolution], 0)
	assert_eq(Engine.max_fps, 0)
	assert_true(Settings.has_vsync)


func test_a_broken_choice_gives_the_first_value() -> void:
	var file := FileAccess.open(Settings.path, FileAccess.WRITE)
	file.store_string('{"style_strength": 9, "outline": -1, "fps_limit": "60", "styles": 3}')
	file.close()
	Settings.restore()
	assert_eq(Settings.style_strength, Settings.NORMAL_STYLE)
	assert_eq(Settings.outline, 0)
	assert_eq(Settings.fps_limit, 0)
	assert_true(Settings.has_styles)


func test_each_strength_has_its_values() -> void:
	for values: Array[float] in [ArtStyle.TRAIL_SIZES, ArtStyle.TRAIL_TIMES, ArtStyle.DROP_AMOUNTS]:
		assert_eq(values.size(), Settings.STYLE_STRENGTHS)
		assert_eq(values[0], 0.0)
		for i in values.size() - 1:
			assert_gt(values[i + 1], values[i])
	assert_eq(GraphicsScreen.STRENGTH_TEXTS.size(), Settings.STYLE_STRENGTHS)
	assert_eq(FighterLook.OUTLINES.size(), Settings.OUTLINES)
	assert_eq(GraphicsScreen.OUTLINE_TEXTS.size(), Settings.OUTLINES)


func test_the_texts_fit_before_their_values() -> void:
	var settings: SettingsMenu = add_child_autofree(SETTINGS_SCENE.instantiate())
	for child in settings.get_node("%GraphicsList").get_children():
		var option := child as SettingOption
		if option:
			var font := option.get_theme_font(&"font")
			var font_size := option.get_theme_font_size(&"font_size")
			var width := font.get_string_size(option.text, 0, -1, font_size).x
			assert_lt(width, option.value_x, option.text)


func test_every_stage_is_drawn_in_every_style() -> void:
	for stage in STAGES:
		for file in DirAccess.get_files_at("res://assets/styles/watercolor/stages/" + stage):
			if file.get_extension() != "import":
				continue
			var art: Texture2D = load(
				"res://assets/stages/%s/%s.png" % [stage, file.get_slice(".", 0)]
			)
			for kind in PAINTED:
				_check_size(art, kind)
		var ground: Texture2D = load("res://assets/stages/%s/stage.png" % stage)
		assert_true(ArtStyle.has(ground, ArtStyle.Kind.WATERCOLOR), stage)


func test_every_character_is_drawn_in_its_style() -> void:
	for character: CharacterData in [EAGLE, PANDA, TURTLE]:
		_check_size(character.portrait, character.art_style as ArtStyle.Kind)
		assert_eq(character.painted_colors.size(), character.alternate_colors.size())
		assert_between(character.painted_colors.size(), 1, FighterLook.MAX_COLORS)


func test_only_what_exists_is_loaded_ahead() -> void:
	var characters: Array[CharacterData] = [WOLF, EAGLE, PANDA, TURTLE]
	var stages: Array[StageData] = [LAVA, CHERRY]
	var loader := StyleLoader.new()
	loader.load_characters(characters)
	loader.load_stages(stages)
	assert_eq(loader._paths.size(), 16, "characters, what goes around them and stages")
	for path in loader._paths:
		assert_true(ResourceLoader.exists(path), path)
	Settings.change_graphics(&"has_styles", false)
	var other := StyleLoader.new()
	other.load_characters(characters)
	other.load_stages(stages)
	assert_true(other._paths.is_empty(), "pixel art does not need them")


func test_a_dressed_sprite_keeps_its_size() -> void:
	var skin: FighterSkin = add_child_autofree(EAGLE.skin.instantiate())
	var sprite: Sprite2D = skin.get_node("%Sprite")
	var before := sprite.get_rect().size * sprite.scale
	var start := sprite.get_rect().position * sprite.scale
	var pixel_art := sprite.texture
	skin.set_look(EAGLE, false, Color.RED)
	assert_ne(sprite.texture, pixel_art)
	for i in 3:
		assert_eq(sprite.get_rect().size * sprite.scale, before)
		assert_eq(sprite.get_rect().position * sprite.scale, start)
		Settings.change_graphics(&"has_styles", not Settings.has_styles)
	assert_eq(sprite.texture, pixel_art, "it changes back at once")
	assert_eq((sprite.material as ShaderMaterial).shader, FighterLook.PIXEL_SHADER)


func test_what_goes_around_each_one_has_its_style() -> void:
	_check_around(PANDA, "panda/panda_petals")
	_check_around(EAGLE, "eagle/eagle_wind")
	_check_around(TURTLE, "turtle/turtle_water")


func test_only_pixel_art_is_the_same_game_as_before() -> void:
	Settings.change_graphics(&"has_styles", false)
	var fight := _open_fight(EAGLE, PANDA, CHERRY)
	var stage: StageView = fight._stage_view
	assert_null(stage.canvas.trail)
	for path: String in ["%Base", "%Drum", "%LeftSpring"]:
		var sprite: Sprite2D = stage.get_node(path)
		var material := sprite.material as ShaderMaterial
		assert_true(not material or material.shader != StageView.STYLED_OBJECT)
		assert_true(not material or material.shader != StageView.STYLED_STAGE)
	assert_eq(fight.get_node("%PlayerHud").get_node("%Face").texture, EAGLE.portrait)
	fight._trails.advance(0.1, fight._state, fight._get_feet())
	assert_true(fight._trails._drops._drops.is_empty())


func test_the_fighters_paint_the_stage() -> void:
	var fight := _open_fight(EAGLE, WOLF, LAVA)
	var trail: StyleTrail = fight._stage_view.canvas.trail
	assert_not_null(trail)
	fight._trails.advance(0.1, fight._state, fight._get_feet())
	assert_false(trail.is_empty())
	var time := ArtStyle.TRAIL_TIMES[Settings.style_strength]
	trail.advance(time + StyleTrail.DRY_TIME + StyleTrail.APPEAR_TIME + 0.1)
	assert_true(trail.is_empty(), "it dries")
	Settings.change_graphics(&"style_strength", 0)
	assert_null(fight._stage_view.canvas.trail, "it stops at once")


func test_the_effects_do_not_change_the_fight() -> void:
	var results: Array[Array] = []
	for has_styles: bool in [true, false]:
		Settings.change_graphics(&"has_styles", has_styles)
		var fight := _open_fight(EAGLE, PANDA, LAVA)
		fight.set_physics_process(false)
		var simulation: FightSimulation = fight._simulation
		var state: FightState = fight._state.copy()
		var command := FighterCommand.new()
		command.move = 1
		for step in 400:
			command.attack = 1 if step % 40 == 0 else 0
			var commands: Array[FighterCommand] = [command, FighterCommand.new()]
			@warning_ignore("integer_division")
			simulation.advance(state, commands, step / 30)
			fight._trails.advance(1.0 / 60.0, state, fight._get_feet())
		var places: Array[int] = []
		for fighter in state.fighters:
			places.append_array([fighter.x, fighter.y, fighter.health, fighter.combo])
		results.append(places)
	assert_eq(results[0], results[1])


func test_the_outline_has_the_color_of_each_player() -> void:
	Settings.change_graphics(&"outline", 2)
	var fight := _open_fight(WOLF, EAGLE, LAVA)
	for i in 2:
		var sprite: Sprite2D = fight._views[i].skin.get_node("%Sprite")
		var material: ShaderMaterial = sprite.material
		assert_eq(material.get_shader_parameter("outline"), fight._huds[i].color)
		# The painted art has more pixels for the same line.
		assert_eq(material.get_shader_parameter("outline_width"), 2.0 if i == 0 else 8.0)


func test_the_resolution_changes_the_image_and_not_the_interface() -> void:
	var window := get_window()
	var room := window.get_visible_rect().size
	Settings.is_fullscreen = true
	for i in range(1, Settings.RESOLUTIONS.size()):
		Settings.change_graphics(&"resolution", i)
		await wait_process_frames(2)
		var wide := window.get_visible_rect().size.aspect()
		var lines := Settings.get_drawn_size()
		assert_almost_eq(float(lines.x) / lines.y, wide, 0.01)
		assert_gte(lines.y, Settings.RESOLUTIONS[i])
		assert_eq(window.get_visible_rect().size, room)
	Settings.is_fullscreen = false
	Settings.change_graphics(&"resolution", 0)
	assert_eq(window.content_scale_mode, Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	assert_eq(Settings.get_drawn_size(), window.size)


func _open_fight(player: CharacterData, rival: CharacterData, stage: StageData) -> Node2D:
	MatchSetup.player = player
	MatchSetup.rival = rival
	MatchSetup.stage = stage
	var fight: Node2D = add_child_autofree(FIGHT_SCENE.instantiate())
	fight.set_process(false)
	return fight


func _check_size(art: Texture2D, kind: ArtStyle.Kind, detail := ArtStyle.DETAIL) -> void:
	var painted := ArtStyle.find(art, kind)
	assert_not_null(painted, art.resource_path)
	if painted:
		assert_eq(painted.get_size(), art.get_size() * detail, art.resource_path)


func _check_around(character: CharacterData, sheets: String) -> void:
	Settings.change_graphics(&"has_styles", true)
	var kind := character.art_style as ArtStyle.Kind
	for part: String in ["back", "front"]:
		_check_size(load("res://assets/characters/%s_%s.png" % [sheets, part]), kind, 3.0)
	_check_size(character.rings, kind)
	_check_size(character.run_marks, kind)
	var skin: FighterSkin = add_child_autofree(character.skin.instantiate())
	var around: Sprite2D = skin.get_node("%MoveBack")
	var before := around.get_rect().size * around.scale
	skin.set_look(character, false, Color.RED)
	assert_true(around.texture.resource_path.begins_with(ArtStyle.STYLES_FOLDER))
	assert_eq(around.get_rect().size * around.scale, before)
	Settings.change_graphics(&"has_styles", false)
	assert_eq(around.get_rect().size * around.scale, before)
	assert_false(around.texture.resource_path.begins_with(ArtStyle.STYLES_FOLDER))

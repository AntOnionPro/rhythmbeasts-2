extends Node
## What the player prefers. It is applied and saved as soon as it changes.

## Something of the screen of the graphics was changed.
signal graphics_changed

const MAX_VOLUME := 10
const MAX_CALIBRATION_MS := 300
## From the easiest to the hardest.
const DIFFICULTIES: Array[DifficultyData] = [
	preload("res://data/difficulties/easy.tres"),
	preload("res://data/difficulties/normal.tres"),
	preload("res://data/difficulties/hard.tres"),
]
const NORMAL := 1
## How much each choice of [member flashes] leaves of them.
const FLASH_STRENGTHS: Array[float] = [1.0, 0.4, 0.0]
## Lines of the image, or 0 to use the ones of the screen.
const RESOLUTIONS: Array[int] = [0, 720, 1080, 1440]
## Frames per second at most, or 0 without a limit.
const FPS_LIMITS: Array[int] = [0, 60, 120, 144, 240, 360]
const STYLE_STRENGTHS := 4
const NORMAL_STYLE := 2
const OUTLINES := 3
## Size of the interface in the code, whatever the resolution is.
const BASE_SIZE := Vector2i(1920, 1080)
const DEFAULT_PATH := "user://settings.json"

## The tests use another one.
var path := DEFAULT_PATH

## From 0 to [constant MAX_VOLUME], by audio bus.
var volumes: Dictionary[StringName, int] = {}
var is_fullscreen := false
## Milliseconds that the player hears the song late, or negative if they press early.
var calibration_ms := 0
## Index of the last one that was chosen.
var difficulty := NORMAL
var has_vibration := true
## Index of [constant FLASH_STRENGTHS].
var flashes := 0
var has_shake := true
## Colors that can be told apart with color blindness.
var has_safe_colors := false
var has_big_rhythm := false
var has_menu_movement := true
## Whether each character and stage has its own style, or everything is pixel art.
var has_styles := true
## Index of [constant ArtStyle.TRAIL_SIZES] and the ones after it.
var style_strength := NORMAL_STYLE
## Index of [constant FighterLook.OUTLINES].
var outline := 0
## Index of [constant RESOLUTIONS].
var resolution := 0
## Index of [constant FPS_LIMITS].
var fps_limit := 0
var has_vsync := true


func _ready() -> void:
	get_window().size_changed.connect(_apply_lines.call_deferred)
	restore()


func set_volume(bus: StringName, volume: int) -> void:
	volumes[bus] = clampi(volume, 0, MAX_VOLUME)
	_apply_volume(bus)
	_save()


func set_fullscreen(is_full: bool) -> void:
	is_fullscreen = is_full
	get_window().mode = Window.MODE_FULLSCREEN if is_full else Window.MODE_WINDOWED
	_apply_resolution()
	_save()


func set_calibration(milliseconds: int) -> void:
	calibration_ms = clampi(milliseconds, -MAX_CALIBRATION_MS, MAX_CALIBRATION_MS)
	_save()


func set_difficulty(index: int) -> void:
	difficulty = clampi(index, 0, DIFFICULTIES.size() - 1)
	_save()


## For the ones that nothing else has to know when they change.
func change(setting: StringName, value: Variant) -> void:
	set(setting, value)
	_save()


## For the ones of the screen of the graphics, that are seen at once.
func change_graphics(setting: StringName, value: Variant) -> void:
	change(setting, value)
	if setting == &"resolution":
		_apply_resolution()
	_apply_speed()
	graphics_changed.emit()


## Returns the action that had that key or button before, if there was one.
func set_control(action: StringName, code: int, for_pad: bool) -> StringName:
	var other := Controls.bind(action, code, for_pad)
	_save()
	return other


func reset_controls() -> void:
	Controls.reset()
	_save()


func get_flash_strength() -> float:
	return FLASH_STRENGTHS[flashes]


func get_difficulty() -> DifficultyData:
	return DIFFICULTIES[difficulty]


## Reads what was saved. Whatever is missing or broken has its first value.
func restore() -> void:
	var saved := _read()
	for bus: StringName in [&"Master", &"Music", &"Effects"]:
		var volume := _get_number(saved, bus.to_lower() + "_volume", MAX_VOLUME)
		volumes[bus] = clampi(volume, 0, MAX_VOLUME)
		_apply_volume(bus)
	var calibration := _get_number(saved, "calibration_ms", 0)
	calibration_ms = clampi(calibration, -MAX_CALIBRATION_MS, MAX_CALIBRATION_MS)
	difficulty = clampi(_get_number(saved, "difficulty", NORMAL), 0, DIFFICULTIES.size() - 1)
	has_vibration = _get_switch(saved, "vibration", true)
	has_shake = _get_switch(saved, "shake", true)
	has_safe_colors = _get_switch(saved, "safe_colors", false)
	has_big_rhythm = _get_switch(saved, "big_rhythm", false)
	has_menu_movement = _get_switch(saved, "menu_movement", true)
	flashes = clampi(_get_number(saved, "flashes", 0), 0, FLASH_STRENGTHS.size() - 1)
	has_styles = _get_switch(saved, "styles", true)
	style_strength = _get_choice(saved, "style_strength", NORMAL_STYLE, STYLE_STRENGTHS)
	outline = _get_choice(saved, "outline", 0, OUTLINES)
	resolution = _get_choice(saved, "resolution", 0, RESOLUTIONS.size())
	fps_limit = _get_choice(saved, "fps_limit", 0, FPS_LIMITS.size())
	has_vsync = _get_switch(saved, "vsync", true)
	Controls.restore(saved.get("controls"))
	is_fullscreen = _get_switch(saved, "fullscreen", false)
	if is_fullscreen:
		get_window().mode = Window.MODE_FULLSCREEN
	_apply_resolution()
	_apply_speed()


## Titles of the combos that were saved here before [Progress]. The next change removes them.
func read_old_patterns() -> Array[String]:
	var titles: Array[String] = []
	var saved: Variant = _read().get("known_patterns")
	if saved is Array:
		for title: Variant in saved:
			titles.append(str(title))
	return titles


## Half of the volume has to sound like a half, so it does not go down evenly.
func _apply_volume(bus: StringName) -> void:
	var index := AudioServer.get_bus_index(bus)
	var part := float(volumes[bus]) / MAX_VOLUME
	AudioServer.set_bus_volume_linear(index, part * part)


## In full screen the image is drawn with those lines and then it fills the screen. In a window
## it is the size of the window.
func _apply_resolution() -> void:
	var window := get_window()
	var lines := RESOLUTIONS[resolution]
	var is_scaled := is_fullscreen and lines > 0
	window.content_scale_mode = (
		Window.CONTENT_SCALE_MODE_VIEWPORT if is_scaled else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	)
	if not is_fullscreen and lines:
		_resize_window(Vector2i(Vector2(BASE_SIZE) * lines / BASE_SIZE.y))
	_apply_lines.call_deferred()


## The window always draws as many lines as the interface has, so it is changed under it. The
## window does not know it: the interface and the mouse stay in their places. It has to be done
## again whenever the window changes.
func _apply_lines() -> void:
	var window := get_window()
	var size := get_drawn_size()
	var place := window.get_stretch_transform()
	if window.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT:
		place = place.scaled(Vector2(size) / window.get_visible_rect().size)
	RenderingServer.viewport_set_size(window.get_viewport_rid(), size.x, size.y)
	RenderingServer.viewport_set_global_canvas_transform(window.get_viewport_rid(), place)


## Returns the size of the image, before it fills the window.
func get_drawn_size() -> Vector2i:
	var window := get_window()
	if window.content_scale_mode != Window.CONTENT_SCALE_MODE_VIEWPORT:
		return window.size
	var part := float(RESOLUTIONS[resolution]) / BASE_SIZE.y
	return Vector2i((window.get_visible_rect().size * part).round())


## It never gets bigger than what fits in the screen.
func _resize_window(size: Vector2i) -> void:
	var window := get_window()
	var room := DisplayServer.screen_get_usable_rect(window.current_screen)
	if room.has_area():
		var part := minf(float(room.size.x) / size.x, float(room.size.y) / size.y)
		size = Vector2i(Vector2(size) * minf(part, 1.0))
	window.size = size
	if room.has_area():
		window.position = room.position + (room.size - size) / 2


func _apply_speed() -> void:
	Engine.max_fps = FPS_LIMITS[fps_limit]
	var mode := DisplayServer.VSYNC_ENABLED if has_vsync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode() != mode:
		DisplayServer.window_set_vsync_mode(mode)


func _save() -> void:
	var values := {
		"calibration_ms": calibration_ms,
		"fullscreen": is_fullscreen,
		"difficulty": difficulty,
		"vibration": has_vibration,
		"flashes": flashes,
		"shake": has_shake,
		"safe_colors": has_safe_colors,
		"big_rhythm": has_big_rhythm,
		"menu_movement": has_menu_movement,
		"styles": has_styles,
		"style_strength": style_strength,
		"outline": outline,
		"resolution": resolution,
		"fps_limit": fps_limit,
		"vsync": has_vsync,
		"controls": Controls.save(),
	}
	for bus in volumes:
		values[bus.to_lower() + "_volume"] = volumes[bus]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(values, "\t"))


func _read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	return json.data


## Every number of a JSON is a float.
func _get_number(saved: Dictionary, key: String, default: int) -> int:
	return roundi(saved[key]) if saved.get(key) is float else default


## Returns the index of one of some choices.
func _get_choice(saved: Dictionary, key: String, default: int, count: int) -> int:
	var choice := _get_number(saved, key, default)
	return choice if choice >= 0 and choice < count else default


func _get_switch(saved: Dictionary, key: String, default: bool) -> bool:
	return saved[key] if saved.get(key) is bool else default

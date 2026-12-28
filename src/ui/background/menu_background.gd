class_name MenuBackground
extends Control
## Draws one of the backgrounds of the menu. It moves and shines with the song.

const LAYER_SHADER := preload("res://src/ui/background/menu_layer.gdshader")
## How fast the art moves while the menu is dark. The lights always go at their own speed.
const DARK_SPEED := 0.35
## Beats that the glow takes to fade in and out.
const GLOW_CYCLE := 8.0
const BLINK_CYCLE := 14.0
const BLINK_BEATS := 0.4
const STRIKE_CYCLE := 24.0
const STRIKE_BEATS := 1.5
## Beats in the dark between which a layer gathers.
const GATHER_BEATS := Vector2(4.0, 16.0)
## How much slower the frames with flashes go when they are reduced.
const REDUCED_FLASHES_SLOWNESS := 4.0

var data: MenuBackgroundData

var _rects: Array[TextureRect] = []
var _last_beat := 0.0
## Beats that the art and the lights have been moving.
var _art_clock := 0.0
var _light_clock := 0.0
var _dark_beats := 0.0


func set_data(new_data: MenuBackgroundData) -> void:
	for rect in _rects:
		rect.queue_free()
	_rects.clear()
	data = new_data
	_last_beat = 0.0
	_art_clock = 0.0
	_light_clock = 0.0
	_dark_beats = 0.0
	for layer in data.layers:
		_rects.append(_create_rect(layer))


## [param pulse] is strongest on the beat, [param flash] opens each intense part and
## [param presence] is 0.0 between songs, when even the glow goes out.
func light_up(
	light: float, pulse: float, flash: float, presence: float, build_up: float, beat: float
) -> void:
	_advance(light, beat)
	var boost := (pulse + flash * data.flash) * Settings.get_flash_strength()
	var glow_count := data.layers.filter(_is_breathing).size()
	var glow_index := 0
	var beat_pulse := get_pulse(beat)
	for i in _rects.size():
		var layer := data.layers[i]
		var opacity := 1.0
		var layer_light := light
		match layer.kind:
			MenuLayerData.Kind.LIT:
				layer_light = maxf(light, presence)
				opacity = lerpf(layer.opacity, 1.0, light)
			MenuLayerData.Kind.NIGHT_ART:
				opacity = 1.0 - light
			MenuLayerData.Kind.GLOW:
				var phase := float(glow_index) / maxi(glow_count, 1)
				layer_light = 1.0
				opacity = (1.0 - light) * presence * layer.opacity
				opacity *= _get_shine(layer.beat, beat, phase, beat_pulse, build_up)
				if layer.beats_in_light:
					opacity = maxf(opacity, light * beat_pulse)
		if _is_breathing(layer):
			glow_index += 1
		_draw_layer(_rects[i], layer, layer_light, opacity, beat)
		_set_parameter(_rects[i], &"boost", boost if layer.kind != layer.Kind.GLOW else 0.0)


## Strongest on the beat, gone before the next one.
static func get_pulse(beat: float) -> float:
	return pow(1.0 - fposmod(beat, 1.0), 3.0)


## Slow breathing that turns into a pulse on each beat when the song is about to break.
static func get_glow(beat: float, phase: float, build_up: float) -> float:
	var breath := 0.7 + 0.3 * cos(TAU * (beat / GLOW_CYCLE + phase))
	return lerpf(breath, 0.4 + 0.6 * get_pulse(beat), build_up)


func _advance(light: float, beat: float) -> void:
	# The position of the song can go a bit back.
	var step := maxf(beat - _last_beat, 0.0)
	_last_beat = beat
	_dark_beats = _dark_beats + step if light < 0.5 else 0.0
	if Settings.has_menu_movement:
		_light_clock += step
		_art_clock += step * lerpf(DARK_SPEED, 1.0, light)


func _create_rect(layer: MenuLayerData) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = layer.textures[0]
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer_material := ShaderMaterial.new()
	layer_material.shader = LAYER_SHADER
	rect.material = layer_material
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for parameter: StringName in [&"wave", &"wave_top", &"bend", &"gust_top", &"twinkle"]:
		_set_parameter(rect, parameter, layer.get(parameter))
	_set_parameter(rect, &"wraps", layer.scroll != Vector2.ZERO)
	return rect


func _draw_layer(
	rect: TextureRect, layer: MenuLayerData, light: float, opacity: float, beat: float
) -> void:
	rect.visible = opacity > 0.0 and (Settings.has_menu_movement or not layer.needs_movement)
	if not rect.visible:
		return
	var is_art := layer.kind in [MenuLayerData.Kind.ART, MenuLayerData.Kind.NIGHT_ART]
	var clock := _art_clock if is_art else _light_clock
	var turn := TAU * clock / layer.sway_beats
	var offset := layer.sway * Vector2(sin(turn), sin(turn * 2.0)) + layer.scroll * clock
	rect.texture = layer.textures[_get_frame(layer, clock, beat)]
	_set_parameter(rect, &"light", light)
	_set_parameter(rect, &"opacity", opacity)
	_set_parameter(rect, &"clock", clock)
	_set_parameter(rect, &"offset", offset)


func _get_frame(layer: MenuLayerData, clock: float, beat: float) -> int:
	var count := layer.textures.size()
	if count == 1:
		return 0
	if layer.beat == MenuLayerData.Beat.BLINK:
		return int(_is_blinking(beat))
	var duration := layer.beats_per_frame
	if layer.has_flashes and Settings.get_flash_strength() < 1.0:
		if Settings.get_flash_strength() == 0.0:
			return 0
		duration *= REDUCED_FLASHES_SLOWNESS
	return posmod(floori(clock / duration), count)


func _get_shine(
	kind: MenuLayerData.Beat, beat: float, phase: float, pulse: float, build_up: float
) -> float:
	match kind:
		MenuLayerData.Beat.BREATH:
			return get_glow(beat, phase, build_up)
		MenuLayerData.Beat.PULSE:
			return lerpf(1.0, 0.6 + 0.4 * pulse, Settings.get_flash_strength())
		MenuLayerData.Beat.BLINK:
			return float(not _is_blinking(beat))
		MenuLayerData.Beat.STRIKE:
			var time := fposmod(beat + STRIKE_CYCLE * 0.5, STRIKE_CYCLE)
			return maxf(1.0 - time / STRIKE_BEATS, 0.0) * Settings.get_flash_strength()
		MenuLayerData.Beat.GATHER:
			return smoothstep(GATHER_BEATS.x, GATHER_BEATS.y, _dark_beats)
	return 1.0


func _is_blinking(beat: float) -> bool:
	return fposmod(beat, BLINK_CYCLE) > BLINK_CYCLE - BLINK_BEATS


func _is_breathing(layer: MenuLayerData) -> bool:
	return layer.beat == MenuLayerData.Beat.BREATH


func _set_parameter(rect: TextureRect, parameter: StringName, value: Variant) -> void:
	(rect.material as ShaderMaterial).set_shader_parameter(parameter, value)

class_name StoryHud
extends Node2D
## What is at the bottom while walking: the coins and the rubies on the left, who is playing in the
## middle, and a small map on the right. It has the pixels of the story.

const SHEET := preload("res://assets/story/nohara/treasure.png")
const COIN_SIZE := Vector2(14, 14)
const COIN_CORNER := Vector2(0, 51)
const COIN_FRAMES := 6
const RUBY := Rect2(84, 51, 16, 14)
const DARK := Color("120c1c")
const GOLD := Color("dcb478")
const LIGHT := Color("fff4dc")
const COIN_PLACE := Vector2(10, 243)
## The rubies are in the same box as the coins, which grows when the first one is found.
const RUBY_LEFT := 50.0
const RUBY_WIDTH := 42.0
const KEY_GAP := 10.0
const COUNTER_SIZE := Vector2(54, 18)
const FACE := Rect2(222, 222, 36, 34)
const FACE_PART := Rect2(490, 31, 36, 34)
const PORTRAITS := preload("res://assets/story/nohara/portraits.png")
const MAP_PLACE := Rect2(374, 191, 96, 70)
const FLIGHT_TIME := 0.55
## Between a coin and the next one.
const FLIGHT_STEP := 0.045
const SLIDE_SPEED := 5.0

@export var character := "KIM"
@export var map_texture: Texture2D
@export var map_shader: Shader
@export var coin_sound: SoundData
@export var sounds: SoundPlayer

## Where Kim is in the map, from 0 to 1.
var kim_place := Vector2.ZERO
## Places of the map that have something to do.
var goals: Array[Vector2] = []

var _time := 0.0
## What the counter says. It waits for the coins that are still flying.
var _shown_coins := 0
var _coins_slide := 0.0
var _rubies_slide := 0.0
## The rubies are counted when they are out of the chest.
var _shown_rubies := 0
var _jump := 0.0
var _flights: Array[Dictionary] = []
var _map := Sprite2D.new()
var _over := Node2D.new()


func _ready() -> void:
	_shown_coins = Progress.get_coins()
	_coins_slide = 1.0 if _shown_coins else 0.0
	_shown_rubies = Progress.get_rubies()
	_rubies_slide = 1.0 if _shown_rubies else 0.0
	_map.texture = map_texture
	_map.centered = false
	_map.position = MAP_PLACE.position
	var look := ShaderMaterial.new()
	look.shader = map_shader
	_map.material = look
	add_child(_map)
	_over.draw.connect(_draw_over)
	add_child(_over)


func _process(delta: float) -> void:
	_time += delta
	_jump = move_toward(_jump, 0.0, delta * 8.0)
	if _shown_coins or _flights:
		_coins_slide = move_toward(_coins_slide, 1.0, delta * SLIDE_SPEED)
	if _shown_rubies:
		_rubies_slide = move_toward(_rubies_slide, 1.0, delta * SLIDE_SPEED)
	for flight in _flights:
		flight.time += delta
	while _flights and _flights[0].time >= FLIGHT_TIME:
		_flights.pop_front()
		_shown_coins += 1
		_jump = 1.0
		sounds.play(coin_sound)
	queue_redraw()
	_over.queue_redraw()


func set_explored(texture: Texture2D) -> void:
	(_map.material as ShaderMaterial).set_shader_parameter(&"explored", texture)


## The coins fly from a place of the screen to the counter, one by one.
func collect(coins: int, from: Vector2) -> void:
	for i in coins:
		_flights.append({"time": -i * FLIGHT_STEP, "from": from, "side": (i % 5 - 2) * 14.0})


func is_collecting() -> bool:
	return not _flights.is_empty()


## The coins that were flying are counted at once.
func finish() -> void:
	_flights.clear()
	_shown_coins = Progress.get_coins()
	count_rubies()


func count_rubies() -> void:
	_shown_rubies = Progress.get_rubies()


func has_map_at(place: Vector2) -> bool:
	return visible and MAP_PLACE.grow(3.0).has_point(place)


func _draw() -> void:
	if _coins_slide > 0.0:
		var place := _slide(COIN_PLACE, _coins_slide)
		_draw_frame(Rect2(place, _get_purse_size()), DARK)
		_draw_count(place, _shown_coins)
		var frame := floori(_time * 9.0) % COIN_FRAMES
		_draw_coin(place + Vector2(3, 2 - roundf(_jump * 3.0)), frame)
		if _rubies_slide >= 1.0:
			var ruby := place + Vector2(RUBY_LEFT, 0)
			_draw_count(ruby, _shown_rubies)
			draw_texture_rect_region(SHEET, Rect2(ruby + Vector2(2, 2), RUBY.size), RUBY)
	if Progress.get_keys():
		var place := COIN_PLACE
		if _coins_slide > 0.0:
			place.x += _get_purse_size().x + KEY_GAP
		_draw_frame(Rect2(place, COUNTER_SIZE), DARK)
		_draw_count(place, Progress.get_keys())
		var part := LostKey.PART
		var size := (part.size * 0.6).round()
		draw_texture_rect_region(LostKey.SHEET, Rect2(place + Vector2(5, 1), size), part)
	_draw_frame(FACE, Color("7fae8e"))
	draw_texture_rect_region(PORTRAITS, FACE, FACE_PART)
	var width := AlbumText.get_width(character) + 10.0
	var plate := Rect2(FACE.get_center().x - roundf(width / 2.0), FACE.end.y - 3.0, width, 11)
	_draw_frame(plate, DARK)
	var top := Vector2(FACE.get_center().x, plate.position.y + 2.0)
	AlbumText.draw_centered(self, character, top, LIGHT)
	_draw_frame(MAP_PLACE, DARK)


## Over the map, and the coins over everything.
func _draw_over() -> void:
	for goal in goals:
		var place := (MAP_PLACE.position + goal * MAP_PLACE.size).round()
		_over.draw_rect(Rect2(place - Vector2(2, 2), Vector2(4, 4)), DARK)
		_over.draw_rect(Rect2(place - Vector2.ONE, Vector2(2, 2)), Color("ffd25a"))
	var kim := (MAP_PLACE.position + kim_place * MAP_PLACE.size).round()
	_over.draw_rect(Rect2(kim - Vector2(3, 3), Vector2(6, 6)), DARK)
	var color := Color.WHITE if fmod(_time, 0.8) < 0.5 else Color("ff7a6a")
	_over.draw_rect(Rect2(kim - Vector2(2, 2), Vector2(4, 4)), color)
	var key := Controls.get_button_text(JOY_BUTTON_BACK) if Controls.is_pad else "M"
	var size := Vector2(AlbumText.get_width(key) + 7.0, 13)
	var corner := MAP_PLACE.position + Vector2(-4, -6)
	_over.draw_rect(Rect2(corner, size), DARK)
	_over.draw_rect(Rect2(corner, size).grow(-1.0), Color("d8c8b8"))
	AlbumText.draw(_over, key, corner + Vector2(4, 3))
	for flight in _flights:
		if flight.time < 0.0:
			continue
		var part: float = flight.time / FLIGHT_TIME
		var from: Vector2 = flight.from
		var middle := from + Vector2(flight.side, -46)
		var to := COIN_PLACE + Vector2(3, 2)
		var place := from.lerp(middle, part).lerp(middle.lerp(to, part), part)
		_draw_coin_on(_over, place.round(), floori(flight.time * 16.0) % COIN_FRAMES)


func _get_purse_size() -> Vector2:
	return COUNTER_SIZE + Vector2(roundf(ease(_rubies_slide, 0.3) * RUBY_WIDTH), 0)


func _draw_count(place: Vector2, count: int) -> void:
	AlbumText.draw(self, "x%d" % count, place + Vector2(22, 6), LIGHT)


func _draw_frame(rect: Rect2, color: Color) -> void:
	draw_rect(rect.grow(3.0), DARK)
	draw_rect(rect.grow(2.0), GOLD)
	draw_rect(rect.grow(1.0), DARK)
	draw_rect(rect, color)


func _draw_coin(place: Vector2, frame: int) -> void:
	_draw_coin_on(self, place, frame)


func _draw_coin_on(canvas: CanvasItem, place: Vector2, frame: int) -> void:
	var part := Rect2(COIN_CORNER + Vector2(COIN_SIZE.x * frame, 0), COIN_SIZE)
	canvas.draw_texture_rect_region(SHEET, Rect2(place, COIN_SIZE), part)


## It comes from the left.
func _slide(place: Vector2, part: float) -> Vector2:
	return place - Vector2(roundf((1.0 - ease(part, 0.3)) * 80.0), 0)

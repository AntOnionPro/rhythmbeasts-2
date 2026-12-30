class_name CouncilHouse
extends Node2D
## The house of the council, at night. The scene changes what each one does, and this draws them.

enum Item { NONE, CANE, FANS }

const ROOM := preload("res://assets/story/council/room.png")
const TABLE := preload("res://assets/story/council/table.png")
const PEOPLE := preload("res://assets/story/council/people.png")
const WALKER := preload("res://assets/story/nohara/home.png")
const ITEMS := preload("res://assets/story/council/items.png")
const SIZE := Vector2(480, 270)
const FRAME := Vector2(112, 96)
const FEET := Vector2(55, 86)
const ITEM_SIZE := 130.0
const FLOOR := 186.0
const BO_PLACE := Vector2(112, 192)
const HANA_PLACE := Vector2(310, FLOOR)
const MEI_PLACE := Vector2(392, 190)
const KIM_PLACE := 184.0
const DOOR := -40.0
const TABLE_PLACE := Vector2(190, 148)
const CANDLE := Vector2(283, 146)
const LAMPS: Array[Vector2] = [Vector2(118, 56), Vector2(362, 56)]
const LIGHTHOUSE := Vector2(264, 70)
## Three flashes and darkness: when each one starts, in seconds.
const FLASHES: Array[float] = [0.0, 0.7, 1.4]
const FLASH_TIME := 0.42
const FLASH_PERIOD := 5.0
const STRIDE := 6.0
const DARK := Color("120c1c")
const GOLD := Color("dcb478")
const PAPER := Color("fff4dc")
const TITLE := Color("ffd25a")
const TITLES: Dictionary[Item, String] = {Item.CANE: "BASTÓN DE BAMBÚ", Item.FANS: "ABANICOS"}
const ITEM_MIDDLE := Vector2(240, 92)
## Frames of each pose, and how many are shown per second.
const POSES: Dictionary[StringName, Array] = {
	&"kim": [0, 0, 0, 1],
	&"kim_nod": [2],
	&"kim_takes": [3],
	&"kim_cane": [4, 4, 4, 5],
	&"kim_fan": [6, 7],
	&"hana": [8, 8, 8, 9],
	&"hana_talks": [10, 11],
	&"hana_serious": [12],
	&"hana_cane": [13],
	&"hana_fans": [14],
	&"bo": [15, 16, 17, 16, 17],
	&"bo_asks": [18],
	&"bo_accepts": [19],
	&"bo_freezes": [20],
	&"mei": [21, 21, 21, 22],
	&"mei_talks": [23, 24],
	&"mei_doubts": [25],
}
const POSE_SPEED := 2.4
const FAN_SPEED := 6.0

var kim := &"kim"
var hana := &"hana"
var bo := &"bo"
var mei := &"mei"
var kim_x := DOOR
var is_walking := false
var item := Item.NONE
## From 0 to 1, how dark it is around Hana.
var drama := 0.0
var has_flashes := false

var _time := 0.0
var _flash_time := 0.0
var _item_time := 0.0


static func is_flashing(time: float) -> bool:
	var moment := fmod(time, FLASH_PERIOD)
	return FLASHES.any(
		func(start: float) -> bool: return moment >= start and moment < start + FLASH_TIME
	)


func show_item(new_item: Item) -> void:
	item = new_item
	_item_time = 0.0


func start_flashes() -> void:
	has_flashes = true
	_flash_time = 0.0


func _process(delta: float) -> void:
	_time += delta
	_flash_time += delta
	_item_time += delta
	queue_redraw()


func _draw() -> void:
	draw_texture(ROOM, Vector2.ZERO)
	_draw_lights()
	_draw_person(mei, MEI_PLACE, true)
	if is_walking:
		var frame := KimHome.WALK + posmod(floori(kim_x / STRIDE), KimHome.WALK_FRAMES)
		_draw_frame(WALKER, frame, Vector2(kim_x, FLOOR), false)
	else:
		_draw_person(kim, Vector2(kim_x, FLOOR), false)
	if drama <= 0.0:
		_draw_person(hana, HANA_PLACE, true)
	_draw_table()
	_draw_person(bo, BO_PLACE, false)
	if drama > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(DARK, drama * 0.86))
		_draw_person(hana, HANA_PLACE, true)
	if item != Item.NONE:
		_draw_item()


func _draw_person(pose: StringName, feet: Vector2, is_turned: bool) -> void:
	var frames := POSES[pose]
	var speed := FAN_SPEED if pose == &"kim_fan" else POSE_SPEED
	# They do not breathe at the same time.
	var frame: int = frames[posmod(floori(_time * speed + feet.x * 0.37), frames.size())]
	_draw_shadow(feet)
	_draw_frame(PEOPLE, frame, feet, is_turned)


func _draw_shadow(feet: Vector2) -> void:
	for i in 5:
		var half := 24.0 - absf(i - 2.0) * 5.0
		draw_rect(Rect2(feet.x - half, feet.y - 3.0 + i, half * 2.0, 1), Color(DARK, 0.4))


func _draw_frame(sheet: Texture2D, frame: int, feet: Vector2, is_turned: bool) -> void:
	var columns := floori(sheet.get_width() / FRAME.x)
	@warning_ignore("integer_division")
	var part := Rect2(Vector2(frame % columns, frame / columns) * FRAME, FRAME)
	var place := Rect2((feet - FEET).round(), FRAME)
	if is_turned:
		place.position.x = roundf(feet.x - FRAME.x + FEET.x)
		part.size.x = -FRAME.x
	draw_texture_rect_region(sheet, place, part)


func _draw_table() -> void:
	draw_texture(TABLE, TABLE_PLACE)
	var high := 5.0 + floorf(fmod(_time * 7.0, 2.0)) + floorf(1.5 + sin(_time * 3.1))
	var base := TABLE_PLACE + Vector2(92, 0)
	draw_rect(Rect2(base - Vector2(2, high - 1.0), Vector2(5, high - 1.0)), Color("f49038"))
	draw_rect(Rect2(base - Vector2(1, high), Vector2(3, high)), TITLE)
	draw_rect(Rect2(base - Vector2(0, 3), Vector2(1, 3)), PAPER)


func _draw_lights() -> void:
	var glow := 0.05 + 0.012 * sin(_time * 5.0) + 0.008 * sin(_time * 13.0)
	for lamp: Vector2 in LAMPS + [CANDLE]:
		for size: float in [46.0, 32.0, 20.0]:
			draw_circle(lamp, size, Color(1.0, 0.76, 0.36, glow))
	if not has_flashes or not is_flashing(_flash_time):
		return
	draw_circle(LIGHTHOUSE, 11.0, Color(1.0, 0.93, 0.66, 0.2))
	draw_circle(LIGHTHOUSE, 6.0, Color(1.0, 0.93, 0.66, 0.45))
	draw_rect(Rect2(LIGHTHOUSE - Vector2(2, 2), Vector2(4, 4)), PAPER)
	for i in 6:
		# Over the water.
		draw_rect(
			Rect2(LIGHTHOUSE + Vector2(-4 + i % 2 * 3, 24 + i * 3), Vector2(5, 1)),
			Color(1.0, 0.93, 0.66, 0.8 - i * 0.1)
		)


func _draw_item() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(DARK, 0.72 * minf(_item_time * 4.0, 1.0)))
	for i in 12:
		var way := Vector2.from_angle(TAU * i / 12.0 + _time * 0.35)
		var side := way.orthogonal() * 13.0
		var far := way * 110.0 * minf(_item_time * 3.0, 1.0)
		if far.length() > 1.0:
			var ray: PackedVector2Array = [
				ITEM_MIDDLE, ITEM_MIDDLE + far + side, ITEM_MIDDLE + far - side
			]
			draw_colored_polygon(ray, Color(1.0, 0.86, 0.5, 0.13))
	var bob := roundf(sin(_time * 2.6) * 3.0)
	var corner := ITEM_MIDDLE - Vector2.ONE * ITEM_SIZE / 2.0 + Vector2(0, bob - 4.0)
	var part := Rect2((item - 1) * ITEM_SIZE, 0, ITEM_SIZE, ITEM_SIZE)
	draw_texture_rect_region(ITEMS, Rect2(corner, part.size), part)
	var text := TITLES[item]
	var box := Rect2(240, 172, 0, 28).grow_individual(
		MenuText.get_width(text, 1.0) / 2.0 + 18.0, 0, MenuText.get_width(text, 1.0) / 2.0 + 18.0, 0
	)
	draw_rect(box.grow(2.0), GOLD)
	draw_rect(box.grow(1.0), DARK)
	MenuText.draw(self, text, box.get_center() + Vector2(0, 1), 1.0, TITLE)
	AlbumText.draw_centered(self, "OBJETO NUEVO", Vector2(240, 158), PAPER)
	if _item_time > CouncilScreen.ITEM_TIME and fmod(_time, 0.7) < 0.45:
		var tip := Vector2(box.end.x - 9.0, box.end.y - 5.0)
		var arrow: PackedVector2Array = [tip - Vector2(5, 5), tip + Vector2(5, -5), tip]
		draw_colored_polygon(arrow, GOLD)

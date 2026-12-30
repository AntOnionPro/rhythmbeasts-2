class_name ExploredArea
extends RefCounted
## What has already been seen of a town, in big squares. The maps use it as a texture.

const CELL := 40.0
## Almost everything that is around Kim on the screen.
const SIGHT := Vector2(290, 190)

var texture: ImageTexture

var _town := ""
var _image: Image
var _seen := BitMap.new()
var _last_cell := Vector2i(-1, -1)


func _init(town: String, size: Vector2) -> void:
	_town = town
	var cells := Vector2i((size / CELL).ceil())
	_seen.create(cells)
	_image = Image.create_empty(cells.x, cells.y, false, Image.FORMAT_L8)
	_read(Progress.get_explored(town))
	texture = ImageTexture.create_from_image(_image)


## Returns whether there was something new.
func look_around(place: Vector2) -> bool:
	var cell := Vector2i(place / CELL)
	if cell == _last_cell:
		return false
	_last_cell = cell
	var is_new := false
	var reach := Vector2i((SIGHT / CELL).ceil())
	for y in range(cell.y - reach.y, cell.y + reach.y + 1):
		for x in range(cell.x - reach.x, cell.x + reach.x + 1):
			var away := (Vector2(x, y) - Vector2(cell)) * CELL / SIGHT
			if away.length() <= 1.0 and _mark(x, y):
				is_new = true
	if is_new:
		texture.update(_image)
	return is_new


func has_seen(place: Vector2) -> bool:
	var cell := Vector2i(place / CELL)
	return _is_inside(cell) and _seen.get_bitv(cell)


## How much of some places has been seen, from 0 to 1.
func get_part(places: Array[Vector2]) -> float:
	var count := 0
	for place in places:
		if has_seen(place):
			count += 1
	return float(count) / maxi(places.size(), 1)


func save() -> void:
	var bytes: PackedByteArray = []
	bytes.resize(ceili(_image.get_width() * _image.get_height() / 8.0))
	for i in _image.get_width() * _image.get_height():
		if _seen.get_bitv(_get_cell(i)):
			bytes[i >> 3] |= 1 << (i & 7)
	Progress.set_explored(_town, Marshalls.raw_to_base64(bytes))


func _read(saved: String) -> void:
	var bytes := Marshalls.base64_to_raw(saved) if saved else PackedByteArray()
	if bytes.size() != ceili(_image.get_width() * _image.get_height() / 8.0):
		return
	for i in _image.get_width() * _image.get_height():
		if bytes[i >> 3] & (1 << (i & 7)):
			var cell := _get_cell(i)
			_mark(cell.x, cell.y)


func _mark(x: int, y: int) -> bool:
	if not _is_inside(Vector2i(x, y)) or _seen.get_bit(x, y):
		return false
	_seen.set_bit(x, y, true)
	_image.set_pixel(x, y, Color.WHITE)
	return true


func _is_inside(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, _seen.get_size()).has_point(cell)


func _get_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % _image.get_width(), index / _image.get_width())

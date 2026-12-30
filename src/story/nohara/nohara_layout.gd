class_name NoharaLayout
extends RefCounted
## Where everything is in Nohara, and where one can walk. The town has the shape that it has in the
## map of the introduction, ten times bigger. The places are the middle of the base of each thing.

const MAP: NoharaMap = preload("res://data/story/nohara_map.tres")
const WALK := preload("res://assets/story/nohara/walk.png")
const SIZE := Vector2(2360, 1720)
const HOME_DOOR := Vector2(786, 968)
const FIELD := Vector2(310, 752)
const PIER := Vector2(1700, 1440)
const TORII_PLACE := Vector2(430, 1096)
## The way to the swamp is closed.
const BRIDGE_FENCE := Vector2(430, 1122)
const SIGN_THING := 4
## Half of the space that somebody takes on the ground.
const BODY := Vector2(7, 4)
## Side of each square of the drawing of where one can walk.
const WALK_CELL := 4.0

## Parts of the sheet of houses. The first one is the house of Kim, which has the same things as its
## inside.
const HOUSES: Array[Rect2] = [
	Rect2(0, 28, 196, 130),
	Rect2(200, 28, 204, 130),
	Rect2(412, 28, 156, 130),
	Rect2(0, 188, 148, 130),
	Rect2(152, 188, 172, 130),
	Rect2(328, 188, 140, 130),
	Rect2(472, 188, 152, 130),
]
## Space at each side of the front of a house in its part of the sheet, how far to the right its
## side wall goes, and how far up its ground goes.
const HOUSE_MARGIN := 34.0
const HOUSE_SIDE := 20.0
const HOUSE_DEPTH := 38.0
const PAGODA_SIZE := Vector2(230, 291)
const PAGODA_GROUND := Vector2(178, 52)
const BAMBOO := Rect2(606, 0, 64, 129)
## Each cherry tree of the sheet is different. After them comes the bamboo.
const TREE_SIZE := Vector2(136, 131)
const BAMBOO_KIND := 5
## The green trees have their own sheet, and their numbers start here.
const FIRST_GREEN := 10
const GREEN_SIZE := Vector2(96, 109)
const BUSH := 13
const LANTERN := Rect2(100, 36, 24, 58)
const TORII := Rect2(127, 0, 95, 94)
const FENCE := Rect2(222, 64, 52, 30)
## In the order of [member NoharaMap.things]. Each one has its sheet: 0 for the old things, 1 for
## the market and 2 for the sign.
const THINGS: Array[Rect2] = [
	Rect2(0, 0, 112, 101),
	LANTERN,
	FENCE,
	Rect2(273, 50, 47, 44),
	Rect2(108, 50, 41, 43),
	Rect2(112, 0, 112, 101),
	Rect2(224, 0, 112, 101),
	Rect2(336, 0, 112, 101),
	Rect2(448, 0, 112, 101),
	Rect2(0, 114, 57, 51),
	Rect2(62, 114, 56, 51),
	Rect2(119, 134, 45, 31),
	Rect2(168, 134, 43, 31),
	Rect2(214, 142, 16, 23),
	Rect2(231, 142, 17, 23),
	Rect2(248, 140, 17, 25),
	Rect2(264, 140, 16, 25),
	Rect2(294, 118, 20, 47),
]
const THING_SHEETS: Array[int] = [1, 0, 0, 0, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
## They grow where nobody can be, so they take no space.
const CROPS: Array[int] = [13, 14, 15, 16]
const LAMP := 17
## In front of the pagoda of the plaza.
const DOJO_DOOR := Vector2(1060, 1106)
const COUNCIL_DOOR := Vector2(1620, 1298)
const MASTER := Vector2(1060, 1174)
const STUDENTS: Array[Vector2] = [
	Vector2(1004, 1208), Vector2(1116, 1208), Vector2(1030, 1246), Vector2(1090, 1246)
]


## Where one can be, in squares of [constant WALK_CELL].
static func get_walkable(has_master := true) -> BitMap:
	var walkable := BitMap.new()
	walkable.create_from_image_alpha(WALK.get_image())
	var limits := Rect2i(Vector2i.ZERO, walkable.get_size())
	for block in get_blocks(has_master):
		var first := Vector2i((block.position / WALK_CELL).floor())
		var last := Vector2i((block.end / WALK_CELL).ceil())
		walkable.set_bit_rect(Rect2i(first, last - first).intersection(limits), false)
	return walkable


## Solid parts of the things that stand on the ground.
static func get_blocks(has_master := true) -> Array[Rect2]:
	var blocks: Array[Rect2] = [
		Rect2(TORII_PLACE - Vector2(42, 6), Vector2(14, 8)),
		Rect2(TORII_PLACE + Vector2(26, -6), Vector2(14, 8)),
		Rect2(BRIDGE_FENCE - Vector2(40, 8), Vector2(80, 40)),
	]
	for house in MAP.houses:
		var front := get_house_front(house)
		var size := Vector2(front.y - front.x + HOUSE_SIDE - 6.0, HOUSE_DEPTH + 7.0)
		blocks.append(Rect2(Vector2(front.x, house.y - HOUSE_DEPTH - 6.0), size))
	for pagoda in MAP.pagodas:
		var corner := Vector2(pagoda.x - PAGODA_GROUND.x / 2.0, pagoda.y - PAGODA_GROUND.y)
		blocks.append(Rect2(corner, PAGODA_GROUND))
	for tree in MAP.trees:
		blocks.append(Rect2(tree.x - 8.0, tree.y - 7.0, 16, 8))
	for thing in MAP.things:
		var kind := int(thing.z)
		if kind in CROPS:
			continue
		var width := THINGS[kind].size.x - 10.0
		if kind == SIGN_THING or kind == LAMP:
			width = 10.0
		blocks.append(Rect2(thing.x - width / 2.0, thing.y - 12.0, width, 14))
	for one: Vector2 in STUDENTS + ([MASTER] if has_master else []):
		blocks.append(Rect2(one - Vector2(10, 6), Vector2(20, 9)))
	for chest in MAP.chests + MAP.locked_chests:
		blocks.append(Rect2(chest.x - 14.0, chest.y - 12.0, 28, 13))
	return blocks


## Returns where the front wall of a house starts and ends.
static func get_house_front(house: Vector3) -> Vector2:
	var half := HOUSES[int(house.z)].size.x / 2.0 - HOUSE_MARGIN
	return Vector2(house.x - half, house.x + half)


static func can_stand(place: Vector2, walkable: BitMap) -> bool:
	var first := Vector2i(((place - BODY) / WALK_CELL).floor())
	var last := Vector2i(((place + BODY) / WALK_CELL).floor())
	if first.x < 0 or first.y < 0:
		return false
	if last.x >= walkable.get_size().x or last.y >= walkable.get_size().y:
		return false
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			if not walkable.get_bit(x, y):
				return false
	return true


static func get_tree_part(kind: int) -> Rect2:
	if kind == BAMBOO_KIND:
		return BAMBOO
	if kind >= FIRST_GREEN:
		return Rect2(Vector2(GREEN_SIZE.x * (kind - FIRST_GREEN), 0), GREEN_SIZE)
	return Rect2(Vector2(TREE_SIZE.x * kind, 0), TREE_SIZE)
